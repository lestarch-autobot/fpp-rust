#!/usr/bin/env python3
"""Run every test of the workspace in a process of its own; say when each starts and ends, and its memory.

usage: scripts/test-each.py [--jobs N] [--minutes M] [--max-mb N] [--log FILE]
                            [--only TEXT] [-- CARGO OPTIONS...]

`cargo test --workspace` says the name of a test when it has ended, and of
a test program only the whole memory. A hosted runner that is lost
(HISTORY.md, "the loss of the macOS runner") therefore leaves a log that
names no test. This builds the test programs as `cargo test` does
(`cargo test --no-run`, with the CARGO OPTIONS), lists their tests, and
runs each test alone, `--jobs` at a time (default: the processors), in a
process group of its own, in the directory and with the variables that
`cargo test` gives it. It prints, at once and unbuffered,

    start PROGRAM TEST
    end   PROGRAM TEST: ok|FAILED|TIME|MEMORY, seconds, peak MiB

so that the lines of the tests that started and did not end are the tests
that ran when the machine was lost. The peak is the larger of what the
system reports for the largest process of the test (`wait4`) and the most
that the processes of its group held together at one look (`ps`, every
quarter of a second).

A test is ended, with all it started, and fails

- TIME: when it runs for more than `--minutes` (default 10);
- MEMORY: when its processes hold more than `--max-mb` together (default
  3072). A look comes every quarter of a second, so a test that fills
  memory faster than that passes the bound by what it fills meanwhile.

The output of a test that fails is printed. The documentation tests run
last, as one (`cargo test --doc`). `--log` also writes the lines to a file;
`--only` runs the tests whose `PROGRAM TEST` contains the text.
`--self-test` checks on programs of its own that a test that hangs, one
that fills memory and one that fails are each reported as such.
"""

import argparse
import json
import os
import signal
import subprocess
import sys
import tempfile
import threading
import time

LOOK = 0.25
LINES = threading.Lock()


def say(line, log=None):
    with LINES:
        print(line, flush=True)
        if log:
            log.write(line + "\n")
            log.flush()


def programs(options):
    """The test programs of the workspace: `(name, executable, directory of its package)`"""
    cargo = ["cargo", "test", "--workspace", "--no-run", "--message-format=json", *options]
    built = subprocess.run(cargo, stdout=subprocess.PIPE, text=True)
    if built.returncode:
        sys.exit(f"error: `{' '.join(cargo)}` failed")
    found = []
    for line in built.stdout.splitlines():
        try:
            message = json.loads(line)
        except ValueError:
            continue
        if message.get("reason") == "compiler-artifact" and message.get("profile", {}).get("test") and message.get("executable"):
            package = os.path.dirname(message["manifest_path"])
            name = f"{os.path.basename(package)}/{message['target']['name']}"
            found.append((name, message["executable"], package))
    return sorted(set(found))


def environment(package):
    """What `cargo test` sets for a test program of the package"""
    env = dict(os.environ, CARGO_MANIFEST_DIR=package)
    libraries = subprocess.run(["rustc", "--print", "target-libdir"], capture_output=True, text=True).stdout.strip()
    name = "DYLD_FALLBACK_LIBRARY_PATH" if sys.platform == "darwin" else "LD_LIBRARY_PATH"
    paths = [libraries] + [path for path in [env.get(name)] if path]
    env[name] = os.pathsep.join(paths)
    return env


def tests_of(executable, package, env):
    """The tests of a program that `cargo test` runs: those that are not ignored"""
    def listed(*more):
        done = subprocess.run([executable, "--list", "--format", "terse", *more], cwd=package, env=env, capture_output=True, text=True)
        if done.returncode:
            sys.exit(f"error: {executable} --list failed:\n{done.stderr}")
        return [line[: -len(": test")] for line in done.stdout.splitlines() if line.endswith(": test")]
    ignored = set(listed("--ignored"))
    return [test for test in listed() if test not in ignored]


class Looks:
    """The memory of every process group, looked at every quarter of a second"""

    def __init__(self):
        self.peak, self.lock, self.over = {}, threading.Lock(), {}
        threading.Thread(target=self.run, daemon=True).start()

    def run(self):
        while True:
            try:
                table = subprocess.run(["ps", "-axo", "pgid=,rss="], capture_output=True, text=True, timeout=20).stdout
            except (OSError, subprocess.TimeoutExpired):
                table = ""
            held = {}
            for row in table.splitlines():
                fields = row.split()
                if len(fields) == 2 and fields[0].isdigit() and fields[1].isdigit():
                    held[int(fields[0])] = held.get(int(fields[0]), 0) + int(fields[1])
            with self.lock:
                for group in self.peak:
                    self.peak[group] = max(self.peak[group], held.get(group, 0) >> 10)
                    if self.peak[group] > self.over[group]:
                        # At once: the test that waits for it looks less often
                        try:
                            os.killpg(group, signal.SIGKILL)
                        except OSError:
                            pass
            time.sleep(LOOK)

    def watch(self, group, max_mb):
        with self.lock:
            self.peak[group], self.over[group] = 0, max_mb

    def done(self, group):
        with self.lock:
            del self.over[group]
            return self.peak.pop(group)


ONE_PASSED = "test result: ok. 1 passed"


def run_one(command, cwd, env, minutes, max_mb, looks, needs=None):
    """`(verdict, seconds, peak MiB, output)` of one command in a group of its own.

    The verdict is `ok` only if the status is 0, the output has `needs` (a
    program that is asked for a test it does not have runs none and ends
    with 0), and the memory is within the limit. The memory is the greater
    of what was looked at every quarter of a second, summed over the group,
    and the largest resident size the system recorded for one process of
    it, which has the peaks between two looks."""
    start = time.monotonic()
    with tempfile.TemporaryFile() as output:
        child = subprocess.Popen(command, cwd=cwd, env=env, stdin=subprocess.DEVNULL, stdout=output, stderr=subprocess.STDOUT, start_new_session=True)
        looks.watch(child.pid, max_mb)
        late = threading.Timer(minutes * 60, lambda: os.killpg(child.pid, signal.SIGKILL))
        late.start()
        _, status, usage = os.wait4(child.pid, 0)
        timed = not late.is_alive()
        late.cancel()
        # What the test left behind does not outlive it
        try:
            os.killpg(child.pid, signal.SIGKILL)
        except OSError:
            pass
        looked = looks.done(child.pid)
        # Kilobytes on Linux, bytes on macOS
        largest = usage.ru_maxrss >> (20 if sys.platform == "darwin" else 10)
        peak = max(looked, largest)
        output.seek(0)
        text = output.read().decode(errors="replace")
        if peak > max_mb:
            verdict = "MEMORY"
        elif timed:
            verdict = "TIME"
        elif status != 0:
            verdict = "FAILED"
        elif needs is not None and needs not in text:
            verdict = "NOT RUN"
        else:
            verdict = "ok"
    return verdict, time.monotonic() - start, peak, text


def run_all(units, jobs, minutes, max_mb, log):
    """Runs `(label, command, directory, environment, needed output)`; the labels that did not pass"""
    looks, failed, todo = Looks(), [], list(reversed(units))
    lock = threading.Lock()

    def work():
        while True:
            with lock:
                if not todo:
                    return
                label, command, cwd, env, needs = todo.pop()
            say(f"start {label}", log)
            verdict, seconds, peak, text = run_one(command, cwd, env, minutes, max_mb, looks, needs)
            say(f"end   {label}: {verdict}, {seconds:.1f} s, {peak} MiB", log)
            if verdict != "ok":
                why = {
                    "TIME": f"it ran for more than {minutes} minutes",
                    "MEMORY": f"its processes held more than {max_mb} MiB",
                    "NOT RUN": f"its output does not have `{needs}`: the test was not run",
                }
                say(f"---- {label}: {why.get(verdict, 'it failed')} ----\n{text[-20000:]}\n----", log)
                with lock:
                    failed.append(label)

    threads = [threading.Thread(target=work) for _ in range(jobs)]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()
    return failed


def self_test():
    """A test that hangs, one that fills memory and one that fails are each reported as such."""
    python = sys.executable
    fill = "import time\nheld = []\nwhile True:\n    held.append(bytearray(8 << 20)); time.sleep(0.02)"
    spike = "held = b'x' * (400 << 20)"
    cases = [
        ("passes", [python, "-c", f"print('{ONE_PASSED}; 0 failed')"], "ok"),
        # A program that has no test of the name runs none and ends with 0
        ("runs no test", [python, "-c", "print('test result: ok. 0 passed; 0 failed')"], "NOT RUN"),
        ("fails", [python, "-c", "import sys; sys.exit(3)"], "FAILED"),
        ("hangs", [python, "-c", "import time; time.sleep(600)"], "TIME"),
        ("fills", [python, "-c", fill], "MEMORY"),
        # Between two looks: only the system has seen it
        ("fills for a moment", [python, "-c", spike], "MEMORY"),
        # The memory is that of all the processes of the test
        ("child fills", [python, "-c", f"import subprocess, sys; subprocess.run([sys.executable, '-c', {fill!r}])"], "MEMORY"),
    ]
    looks, wrong = Looks(), []
    for name, command, expected in cases:
        verdict, seconds, peak, _ = run_one(command, None, None, 0.05, 200, looks, ONE_PASSED)
        print(f"  {name}: {verdict}, {seconds:.1f} s, {peak} MiB")
        if verdict != expected or (expected == "MEMORY" and peak > 1024) or seconds > 30:
            wrong.append(name)
    # The test binaries of Rust themselves: a name that is no test
    for name, executable, package in programs([])[:1]:
        command = [executable, "--exact", "there_is_no_test_of_this_name"]
        verdict, _, _, _ = run_one(command, package, environment(package), 1, 3072, looks, ONE_PASSED)
        print(f"  a name that is no test of {name}: {verdict}")
        if verdict != "NOT RUN":
            wrong.append(name)
    if wrong:
        sys.exit(f"error: test-each.py does not report these as it should: {wrong}")
    print("test-each.py reports a test that passes, fails, hangs, fills memory or is not run as such")


def main():
    if sys.argv[1:] == ["--self-test"]:
        return self_test()
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--jobs", type=int, default=os.cpu_count() or 2)
    parser.add_argument("--minutes", type=float, default=10.0)
    parser.add_argument("--max-mb", type=int, default=3072)
    parser.add_argument("--log")
    parser.add_argument("--only", default="")
    parser.add_argument("options", nargs="*")
    args = parser.parse_args()
    log = open(args.log, "a") if args.log else None
    units = []
    for name, executable, package in programs(args.options):
        env = environment(package)
        for test in tests_of(executable, package, env):
            if args.only in f"{name} {test}":
                units.append((f"{name} {test}", [executable, "--exact", test], package, env, ONE_PASSED))
    doc = "documentation tests"
    if args.only in doc:
        units.append((doc, ["cargo", "test", "--workspace", "--doc", *args.options], os.getcwd(), None, None))
    start = time.monotonic()
    failed = run_all(units, args.jobs, args.minutes, args.max_mb, log)
    say(f"{len(units) - len(failed)} of {len(units)} tests passed in {time.monotonic() - start:.0f} s", log)
    if failed:
        say("error: these did not pass:\n  " + "\n  ".join(failed), log)
        sys.exit(1)


if __name__ == "__main__":
    main()
