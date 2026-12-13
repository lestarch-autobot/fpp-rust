#!/usr/bin/env python3
"""Every stop of the semantic check is needed: remove each one alone and
require that `fpp_analysis/tests/stop_boundaries.rs` fails.

A compiler tool prints its first error only, so its output does not show
whether the analysis stopped (`scripts/differential-pass-boundaries.py`).
The stops are the calls of `Analysis::stop_after_error` in
`fpp_analysis/src/passes`. This script first runs the test on the tree as
it is, which must pass; then, for each call in turn, it takes the call out
of the source, runs the test, which must fail, and puts the source back.
It fails when a stop can be removed without a failure (the stop is not
needed, or no test shows that it is: delete it or add the test), and when
the number of stops is not the one it expects (`--expect`, so that a stop
added without thought is seen).

    scripts/mutate-stops.py              # all stops
    scripts/mutate-stops.py --list       # print them and exit
"""

import argparse
import glob
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PASSES = os.path.join(ROOT, "fpp_analysis", "src", "passes")
CALL = "a.stop_after_error()"
TEST = ["cargo", "test", "-q", "-p", "fpp_analysis", "--test", "stop_boundaries"]
# The stops between the passes and inside them
EXPECTED = 22


def stops():
    """(path, index of the line) of every stop, in the order of the files"""
    found = []
    for path in sorted(glob.glob(os.path.join(PASSES, "**", "*.rs"), recursive=True)):
        with open(path) as source:
            for index, line in enumerate(source.read().split("\n")):
                if CALL in line and not line.strip().startswith("//"):
                    found.append((path, index))
    return found


def without(line):
    """The line with its stop taken out: nothing for a statement, a pass that
    goes on for a value"""
    if line.strip() == CALL + "?;":
        return ""
    return line.replace(CALL, "std::ops::ControlFlow::Continue(())")


def test():
    """Whether the test passes; None when it was not built"""
    run = subprocess.run(TEST, cwd=ROOT, capture_output=True, text=True)
    if "test result:" not in run.stdout:
        sys.stderr.write(run.stdout[-2000:] + run.stderr[-4000:])
        return None
    return run.returncode == 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--list", action="store_true", help="print the stops and exit")
    parser.add_argument("--expect", type=int, default=EXPECTED, help="the number of stops")
    args = parser.parse_args()
    found = stops()
    if args.list:
        for path, index in found:
            print(f"{os.path.relpath(path, ROOT)}:{index + 1}")
        return 0
    if len(found) != args.expect:
        print(f"{len(found)} stops, {args.expect} expected: say in EXPECTED of this script "
              "how many there are, with the test that needs each new one")
        return 1
    if test() is not True:
        print("stop_boundaries does not pass on the tree as it is")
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
            passed = test()
        finally:
            with open(path, "w") as source:
                source.write(original)
        if passed is None:
            print(f"{place}: the tree without this stop does not build")
            return 1
        print(f"{place}: {'NOT NEEDED, the test passes without it' if passed else 'needed'}")
        if passed:
            not_needed.append(place)
    print(f"{len(found) - len(not_needed)} of {len(found)} stops fail the test when removed")
    return 1 if not_needed else 0


if __name__ == "__main__":
    sys.exit(main())
