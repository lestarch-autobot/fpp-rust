#!/usr/bin/env python3
"""Run a command of CI under a watch on the machine; end it before the machine is lost.

usage: scripts/ci-watchdog.py [--minutes M] [--log FILE] [--min-free-mb N]
                              [--max-servers N] -- COMMAND...

A hosted runner that runs out of memory or of processes is lost with its
log ("the hosted runner lost communication"), and nothing says which test
did it (HISTORY.md, "the loss of the macOS runner"). This runs COMMAND in a
process group of its own, looks at the machine every two seconds and writes
each look to `--log`:

    time, processes, fpp_lsp_server processes, stopped processes, load,
    available memory (MiB), memory pressure (macOS), the three largest
    fpp processes (pid, resident MiB, state, command)

It ends COMMAND and all it started, prints why, the last looks and the
process table, and exits with 124, when

- COMMAND has run for more than `--minutes`;
- the memory is nearly gone for five looks in a row: less than
  `--min-free-mb` available (Linux), or the critical memory pressure level
  (macOS);
- more than `--max-servers` fpp_lsp_server processes run at once.

One look in fifteen, and every look when memory is scarce, is also printed,
since the log of a job is all that is left of a machine that is lost.

Otherwise it exits with the status of COMMAND and prints the look with the
least memory, so that every log says how close the run came.

`--self-test` checks that each of the three ends a command that does it.
"""

import argparse
import os
import signal
import subprocess
import sys
import time

LOOK = 2.0
CRITICAL = 4


def output(*command):
    try:
        return subprocess.run(command, capture_output=True, text=True, timeout=10).stdout
    except (OSError, subprocess.TimeoutExpired):
        return ""


def memory():
    """`(available MiB, pressure level or None)`"""
    if sys.platform == "darwin":
        pages = {}
        for line in output("vm_stat").splitlines():
            name, _, value = line.partition(":")
            if value.strip().rstrip(".").isdigit():
                pages[name] = int(value.strip().rstrip("."))
        size = int(output("sysctl", "-n", "hw.pagesize") or 16384)
        free = sum(pages.get(name, 0) for name in ["Pages free", "Pages inactive", "Pages speculative", "Pages purgeable"])
        level = output("sysctl", "-n", "kern.memorystatus_vm_pressure_level").strip()
        return free * size >> 20, int(level) if level.isdigit() else None
    try:
        with open("/proc/meminfo") as meminfo:
            fields = dict(line.split(":") for line in meminfo)
        return int(fields["MemAvailable"].split()[0]) >> 10, None
    except (OSError, KeyError, ValueError):
        return None, None


def look():
    """One look at the machine: `(text, available MiB, pressure, servers)`"""
    rows = [line.split(None, 3) for line in output("ps", "-axo", "pid=,rss=,stat=,command=").splitlines()]
    rows = [row for row in rows if len(row) == 4 and row[1].isdigit()]
    servers = [row for row in rows if "fpp_lsp_server" in row[3].split()[0]]
    stopped = sum(row[2].startswith("T") for row in rows)
    ours = sorted((row for row in rows if "fpp" in row[3]), key=lambda row: -int(row[1]))[:3]
    largest = "; ".join(f"{row[0]} {int(row[1]) >> 10}M {row[2]} {row[3][-60:]}" for row in ours)
    available, pressure = memory()
    try:
        load = "%.1f" % os.getloadavg()[0]
    except OSError:
        load = "?"
    text = (f"{time.strftime('%H:%M:%S')} procs {len(rows)} lsp {len(servers)} stopped {stopped} load {load} "
            f"available {available} MiB pressure {pressure} | {largest}")
    return text, available, pressure, len(servers)


def scarce_now(available, pressure, min_free_mb):
    if pressure is not None:
        return pressure == CRITICAL
    return available is not None and available < min_free_mb


def watch(command, minutes, log, min_free_mb, max_servers):
    child = subprocess.Popen(command, start_new_session=True)
    start, low, looks, least = time.monotonic(), 0, [], None
    why = None
    with open(log, "a") as kept:
        while child.poll() is None:
            text, available, pressure, servers = look()
            looks.append(text)
            kept.write(text + "\n")
            kept.flush()
            # A machine that is lost uploads nothing: the job log, which is
            # streamed, is what is left of it
            if len(looks) % 15 == 1 or scarce_now(available, pressure, 2 * min_free_mb):
                print("watchdog: " + text.splitlines()[0][:300], flush=True)
            if available is not None and (least is None or available < least[0]):
                least = (available, text)
            scarce = scarce_now(available, pressure, min_free_mb)
            low = low + 1 if scarce else 0
            if time.monotonic() - start > minutes * 60:
                why = f"it ran for more than {minutes} minutes"
            elif low >= 5:
                why = f"the memory is nearly gone ({available} MiB available, pressure level {pressure})"
            elif servers > max_servers:
                why = f"{servers} fpp_lsp_server processes run at once"
            if why:
                break
            try:
                child.wait(LOOK)
            except subprocess.TimeoutExpired:
                pass
    if why:
        table = output("ps", "-axo", "pid=,ppid=,rss=,stat=,etime=,command=")
        try:
            os.killpg(child.pid, signal.SIGKILL)
        except OSError:
            pass
        child.wait()
        print(f"\nerror: ci-watchdog ended the command: {why}\nthe last looks:\n  " + "\n  ".join(looks[-30:]))
        print("the processes then:\n" + "\n".join(line[:200] for line in table.splitlines()), flush=True)
        return 124
    # What the command left behind does not outlive it
    try:
        os.killpg(child.pid, signal.SIGKILL)
    except OSError:
        pass
    if least:
        print(f"ci-watchdog: {len(looks)} looks; the least memory: {least[1]}", flush=True)
    return child.returncode


def self_test():
    """Each bound ends a command that passes it."""
    python = sys.executable
    cases = [
        ("time", ["--minutes", "0.05"], [python, "-c", "import time; time.sleep(600)"], 124, "minutes"),
        ("memory", ["--min-free-mb", str(1 << 40)], [python, "-c", "import time; time.sleep(600)"], 124, "memory is nearly gone"),
        ("status", [], [python, "-c", "import sys; sys.exit(3)"], 3, ""),
    ]
    if sys.platform == "darwin":
        # The pressure level is the bound there, and nothing sets it here
        cases = [case for case in cases if case[0] != "memory"]
    wrong = []
    for name, options, command, status, said in cases:
        log = os.path.join(os.environ.get("TMPDIR", "/tmp"), f"ci-watchdog-self-test-{os.getpid()}.log")
        done = subprocess.run([python, __file__, "--log", log, *options, "--", *command], capture_output=True, text=True)
        os.unlink(log)
        if done.returncode != status or said not in done.stdout:
            wrong.append(name)
            print(done.stdout + done.stderr)
    if wrong:
        sys.exit(f"error: ci-watchdog does not do these: {wrong}")
    print("ci-watchdog ends a command at each bound and passes on the status of one that ends")


def main():
    if sys.argv[1:] == ["--self-test"]:
        return self_test()
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--minutes", type=float, default=25.0)
    parser.add_argument("--log", default="ci-watchdog.log")
    parser.add_argument("--min-free-mb", type=int, default=200)
    parser.add_argument("--max-servers", type=int, default=120)
    parser.add_argument("command", nargs="+")
    args = parser.parse_args()
    sys.exit(watch(args.command, args.minutes, args.log, args.min_free_mb, args.max_servers))


if __name__ == "__main__":
    main()
