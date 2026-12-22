#!/usr/bin/env python3
"""Every stop of the semantic check protects something a user sees: remove
each one alone and require that the test of its effect fails.

A compiler tool prints its first error only, so its output does not show
whether the analysis stopped (`scripts/differential-pass-boundaries.py`).
What a stop protects is the time and the memory that the tool takes on an
erroneous model, and the diagnostics of the language server, which stops
at the same places once its budget of work after the first error is spent.
The stops are the calls of `Analysis::stop_after_error` anywhere in the
crate `fpp_analysis`, whatever the receiver is called; `STOPS` below names,
for each, the tests of its effect (`HISTORY.md`, "Stops").

This script first runs those tests on the tree as it is, which must pass;
then, for each stop in turn, it takes the call out of the source, runs the
tests of that stop, each of which must fail by name (`test <name> ...
FAILED` in the output of cargo: another failure, of the build or of
another test, does not count), and puts the source back. It fails when a
stop is not in `STOPS` or `STOPS` names one that is not in the source, so
a stop cannot be added without the test of its effect.

    scripts/mutate-stops.py              # all stops
    scripts/mutate-stops.py --list       # print them and exit
"""

import argparse
import glob
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CRATE = os.path.join(ROOT, "fpp_analysis")
#: A call with its receiver: `a.stop_after_error()`, `self.analysis.stop_after_error()`
CALL = re.compile(r"[\w.]*\bstop_after_error\(\)")
# The file of each stop (one per file, its path in the crate) with the tests
# of its effect: (package, test target, name of the test)
STOPS = {
    "src/passes/check_interface_defs.rs": [
        # Time and memory of fpp-check
        ("fpp", "growth_rate", "an_interface_diamond_ends_at_its_first_error"),
    ],
    "src/passes/check_topology_defs.rs": [
        ("fpp", "growth_rate", "a_topology_diamond_ends_at_its_first_error"),
    ],
}


def stops():
    """(path, index of the line) of every stop, in the order of the files"""
    found = []
    for path in sorted(glob.glob(os.path.join(CRATE, "**", "*.rs"), recursive=True)):
        with open(path) as source:
            for index, line in enumerate(source.read().split("\n")):
                if CALL.search(line) and not line.strip().startswith("//"):
                    found.append((path, index))
    return found


def without(line):
    """The line with its stop taken out: nothing for a statement, a pass that
    goes on for a value"""
    if CALL.fullmatch(line.strip().removesuffix("?;")) and line.strip().endswith("?;"):
        return ""
    return CALL.sub("std::ops::ControlFlow::Continue(())", line)


def test(package, target, name):
    """Whether the test passes; None when it did not run (no build, or
    no such test)"""
    run = subprocess.run(
        ["cargo", "test", "-p", package, "--test", target, "--", "--exact", name],
        cwd=ROOT, capture_output=True, text=True)
    if f"test {name} ... ok" in run.stdout:
        return True
    if f"test {name} ... FAILED" in run.stdout:
        return False
    sys.stderr.write(run.stdout[-2000:] + run.stderr[-4000:])
    return None


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--list", action="store_true", help="print the stops and exit")
    args = parser.parse_args()
    found = stops()
    if args.list:
        for path, index in found:
            print(f"{os.path.relpath(path, ROOT)}:{index + 1}")
        return 0
    files = sorted(os.path.relpath(path, CRATE) for path, _ in found)
    if files != sorted(STOPS):
        print(f"the stops are in {files}, STOPS of this script has {sorted(STOPS)}: "
              "name the test of the effect of each stop, one stop per file")
        return 1
    for tests in STOPS.values():
        for package, target, name in tests:
            if test(package, target, name) is not True:
                print(f"{name} does not pass on the tree as it is")
                return 1
    not_needed = []
    for path, index in found:
        with open(path) as source:
            original = source.read()
        lines = original.split("\n")
        lines[index] = without(lines[index])
        place = f"{os.path.relpath(path, ROOT)}:{index + 1}"
        try:
            with open(path, "w") as source:
                source.write("\n".join(lines))
            for package, target, name in STOPS[os.path.relpath(path, CRATE)]:
                passed = test(package, target, name)
                if passed is None:
                    print(f"{place}: {name} did not run without this stop")
                    return 1
                print(f"{place}: {name}: "
                      f"{'PASSES without the stop' if passed else 'fails without the stop'}")
                if passed:
                    not_needed.append((place, name))
        finally:
            with open(path, "w") as source:
                source.write(original)
    print(f"{len(found)} stops, {len(not_needed)} tests that pass without their stop")
    return 1 if not_needed else 0


if __name__ == "__main__":
    sys.exit(main())
