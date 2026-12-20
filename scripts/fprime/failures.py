#!/usr/bin/env python3
"""The compiler errors of a build log of F Prime, in a form that two builds
of the same sources share.

    scripts/fprime/failures.py <fprime-checkout> <build-log>...
    scripts/fprime/failures.py --self-test

Prints, sorted, one line `FAILED <object>` per translation unit that did not
compile and one line `<file>:<line>:<column>: error: <message>` per compiler
error of the logs together, with paths relative to the checkout or its
parent. Status 1 when the logs have no such failure (the build failed elsewhere: say so, do not pass).
"""

import re
import sys
import tempfile
from pathlib import Path

FAILED = re.compile(r"^FAILED: (\S+\.o)\s*$")
ERROR = re.compile(r"^(\S+?):(\d+):(\d+): (?:fatal )?error: (.*)$")
ESCAPES = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")


def failures(fprime: Path, logs: list[Path]) -> list[str]:
    """The failed objects and the compiler errors of the logs."""
    roots = [str(fprime) + "/", str(fprime.parent) + "/"]
    found = set()
    lines = [line for log in logs for line in log.read_text(encoding="utf-8", errors="replace").splitlines()]
    for raw in lines:
        line = ESCAPES.sub("", raw)
        if match := FAILED.match(line):
            found.add(f"FAILED {match[1]}")
        elif match := ERROR.match(line):
            path = match[1]
            for root in roots:
                if path.startswith(root):
                    path = path[len(root):]
                    break
            found.add(f"{path}:{match[2]}:{match[3]}: error: {match[4]}")
    if not any(line.startswith("FAILED ") for line in found):
        return []
    return sorted(found)


def self_test() -> int:
    """Logs with and without a compiler failure."""
    with tempfile.TemporaryDirectory() as scratch:
        root = Path(scratch, "fprime")
        log = Path(scratch, "log")
        log.write_text(
            "[1/3] Building CXX object a.o\n"
            "FAILED: Svc/A/CMakeFiles/A.dir/A.cpp.o \n"
            f"\x1b[1m{root}/Svc/A/A.cpp:12:3: error: \u2018x\u2019 may be used uninitialized [-Werror=maybe-uninitialized]\n"
            f"{root}/Svc/A/A.cpp:12:3: note: declared here\n"
            "ninja: build stopped: subcommand failed.\n",
            encoding="utf-8",
        )
        expected = [
            "FAILED Svc/A/CMakeFiles/A.dir/A.cpp.o",
            "Svc/A/A.cpp:12:3: error: \u2018x\u2019 may be used uninitialized [-Werror=maybe-uninitialized]",
        ]
        bad = failures(root, [log]) != expected
        other = Path(scratch, "other")
        other.write_text("FAILED: Svc/B/CMakeFiles/B.dir/B.cpp.o \n", encoding="utf-8")
        bad = bad or failures(root, [log, other]) != sorted(expected + ["FAILED Svc/B/CMakeFiles/B.dir/B.cpp.o"])
        log.write_text("CMake Error at CMakeLists.txt:1 (message):\n  x.cpp:1:1: error: no\n", encoding="utf-8")
        bad = bad or failures(root, [log]) != []
    print("self-test:", "FAILED" if bad else "3 sets of logs as expected")
    return 1 if bad else 0


def main() -> int:
    if sys.argv[1:] == ["--self-test"]:
        return self_test()
    if len(sys.argv) < 3:
        print(__doc__, file=sys.stderr)
        return 2
    found = failures(Path(sys.argv[1]).resolve(), [Path(log) for log in sys.argv[2:]])
    for line in found:
        print(line)
    return 0 if found else 1


if __name__ == "__main__":
    sys.exit(main())
