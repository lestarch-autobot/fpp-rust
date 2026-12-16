#!/usr/bin/env python3
"""The greatest nesting depth that the reference accepts, per construct.

usage: measure-reference-depth.py [--only SHAPE ...] [--jobs N] [--timeout S]

For each shape of scripts/depth_shapes.py, runs `fpp-check` of the reference
(the native image of the pin, and the jar with -Xss1g, the stack of the
native image) on the shape nested n deep, and searches for the greatest n at
which the tool gives its ordinary answer: exit status 0 or 1, no stack
overflow, no exception of the Java runtime, within the timeout. Files are
at most 16 MiB, the limit of the Python bindings. Prints one line per shape
and tool: the greatest depth accepted, the least depth seen to fail (or `-`
if the file limit was reached first), and how it failed.

docs/depth-bound.md has the table, next to the depth bound of the developer
tools (`fpp_core::stack::DEPTH_BOUND`).
"""
import argparse
import concurrent.futures
import importlib.util
import os
import signal
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
spec = importlib.util.spec_from_file_location("depth_shapes", os.path.join(ROOT, "scripts", "depth_shapes.py"))
shapes = importlib.util.module_from_spec(spec)
spec.loader.exec_module(shapes)

LIMIT = 16 * 1024 * 1024


def text(shape, n):
    for name, model in shapes.cases(n):
        if name == shape:
            return model
    raise KeyError(shape)


def tools():
    native = os.path.join(ROOT, "target", "reference", "native", "fpp-check")
    jar = os.path.join(ROOT, "target", "reference", "bin", "fpp.jar")
    java = os.environ.get("FPP_REF_JAVA", "java")
    return {
        "native": [native],
        "jar-Xss1g": [java, "-Xss1g", "--sun-misc-unsafe-memory-access=allow",
                      "--enable-native-access=ALL-UNNAMED", "-jar", jar, "check"],
    }


def run(command, shape, n, timeout):
    """None if the tool answers ordinarily, else how it failed."""
    model = text(shape, n).encode("utf-8")
    if len(model) > LIMIT:
        return "file limit"
    with tempfile.NamedTemporaryFile(suffix=".fpp") as f:
        f.write(model)
        f.flush()
        env = {k: v for k, v in os.environ.items() if k != "JDK_JAVA_OPTIONS"}
        # In a group of its own: the tool of the native image is a script
        # that starts the program, and the timeout must end both
        child = subprocess.Popen(command + [f.name], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE,
                                 env=env, start_new_session=True)
        try:
            _, stderr = child.communicate(timeout=timeout)
        except subprocess.TimeoutExpired:
            return "timeout"
        finally:
            try:
                os.killpg(child.pid, signal.SIGKILL)
            except OSError:
                pass
            child.wait()
    r = child
    err = stderr.decode("utf-8", "replace")
    if "StackOverflowError" in err:
        return "stack overflow"
    if "OutOfMemoryError" in err:
        return "out of memory"
    if r.returncode not in (0, 1) or "Exception in thread" in err:
        return "status %d: %s" % (r.returncode, err.strip().split("\n")[0][:80])
    return None


def measure(tool, command, shape, timeout):
    good, bad, why = 0, None, "-"
    n = 64
    while True:
        failure = run(command, shape, n, timeout)
        if failure == "file limit":
            break
        if failure:
            bad, why = n, failure
            break
        good = n
        n *= 2
    if bad is None:
        # The file limit ends the search: the greatest depth below it
        low, high = good, n
        while high - low > max(1, low // 64):
            middle = (low + high) // 2
            failure = run(command, shape, middle, timeout)
            if failure == "file limit":
                high = middle
            elif failure:
                bad, why = middle, failure
                break
            else:
                low = middle
        good = low
    if bad is not None:
        while bad - good > max(1, good // 64):
            middle = (good + bad) // 2
            failure = run(command, shape, middle, timeout)
            if failure:
                bad, why = middle, failure
            else:
                good = middle
    return shape, tool, good, bad, why


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--only", nargs="*")
    parser.add_argument("--jobs", type=int, default=2)
    parser.add_argument("--timeout", type=float, default=120)
    args = parser.parse_args()
    # Measurements of an image of another commit are not those of the pin
    if subprocess.run([os.path.join(ROOT, "scripts", "check-reference-native.sh")], check=False).returncode != 0:
        return 1
    names = [name for name, _ in shapes.cases(1)]
    if args.only:
        names = [name for name in names if name in args.only]
    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        jobs = [pool.submit(measure, tool, command, shape, args.timeout)
                for shape in names for tool, command in tools().items()]
        for job in jobs:
            shape, tool, good, bad, why = job.result()
            print("%-26s %-10s accepted %-8d failed %-8s %s" % (shape, tool, good, bad if bad else "-", why), flush=True)


if __name__ == "__main__":
    sys.exit(main())
