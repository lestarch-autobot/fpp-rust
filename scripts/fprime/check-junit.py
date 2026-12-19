#!/usr/bin/env python3
"""Fails unless a JUnit report of pytest has tests and all of them passed.

    scripts/fprime/check-junit.py report.xml
    scripts/fprime/check-junit.py --self-test

A skipped test is a failure: the Ref integration tests skip, and say so only
in a letter of the log, when `fprime-wasm` is not installed.
"""

import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path


def problems(report: Path) -> list[str]:
    """What keeps the report from being a full pass, test by test."""
    try:
        cases = list(ET.parse(report).getroot().iter("testcase"))
    except (OSError, ET.ParseError) as error:
        return [f"{report}: {error}"]
    found = [
        f"{child.tag}: {case.get('classname')}::{case.get('name')}"
        for case in cases
        for child in case
        if child.tag in ("skipped", "failure", "error")
    ]
    if not cases:
        found.append(f"{report}: no test ran")
    if not found:
        print(f"{len(cases)} tests passed, none skipped")
    return found


def self_test() -> int:
    """Plants each kind of defect and requires that it is reported."""
    case = '<testcase classname="c" name="n">{}</testcase>'
    plants = {
        "pass": (case.format(""), 0),
        "skipped": (case.format("") + case.format('<skipped message="m"/>'), 1),
        "failure": (case.format('<failure message="m"/>'), 1),
        "error": (case.format('<error message="m"/>'), 1),
        "no test": ("", 1),
        "not XML": (None, 1),
    }
    bad = 0
    with tempfile.TemporaryDirectory() as scratch:
        for name, (body, expected) in plants.items():
            report = Path(scratch, "report.xml")
            text = "<" if body is None else f"<testsuites><testsuite>{body}</testsuite></testsuites>"
            report.write_text(text, encoding="utf-8")
            if len(problems(report)) != expected:
                print(f"self-test: {name}: expected {expected} problem(s)")
                bad += 1
    print("self-test:", "FAILED" if bad else f"{len(plants)} plants as expected")
    return 1 if bad else 0


def main() -> int:
    if sys.argv[1:] == ["--self-test"]:
        return self_test()
    if len(sys.argv) != 2:
        print(__doc__, file=sys.stderr)
        return 2
    found = problems(Path(sys.argv[1]))
    for line in found:
        print(line)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
