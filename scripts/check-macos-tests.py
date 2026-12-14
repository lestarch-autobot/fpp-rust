#!/usr/bin/env python3
"""The table of docs/macos-tests.md is the tests that are compiled for
Linux only: fails when the two differ."""

import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GATE = 'cfg(target_os = "linux")]'


def gated():
    files = subprocess.run(["git", "ls-files", "*.rs"], cwd=ROOT, capture_output=True, text=True, check=True)
    found = set()
    for path in files.stdout.split():
        if "/tests/" not in path or path.startswith("reference/"):
            continue
        lines = open(os.path.join(ROOT, path), encoding="utf-8").read().splitlines()
        whole = any(line.startswith("#![") and GATE in line for line in lines)
        for at, line in enumerate(lines):
            if line.strip() != "#[test]":
                continue
            before = "\n".join(lines[max(0, at - 3):at])
            after = "\n".join(lines[at + 1:at + 4])
            name = re.search(r"fn (\w+)", after)
            if name and (whole or GATE in before or GATE in after.split("fn ")[0]):
                found.add((path, name.group(1)))
    return found


def listed():
    text = open(os.path.join(ROOT, "docs", "macos-tests.md"), encoding="utf-8").read()
    return set(re.findall(r"^\| `([^`]+)` \| `(\w+)` \|", text, re.M))


def main():
    have, said = gated(), listed()
    for path, name in sorted(have - said):
        print("not in docs/macos-tests.md: %s %s" % (path, name))
    for path, name in sorted(said - have):
        print("in docs/macos-tests.md and not compiled for Linux only: %s %s" % (path, name))
    print("%d tests are compiled for Linux only" % len(have))
    return 1 if have != said else 0


if __name__ == "__main__":
    sys.exit(main())
