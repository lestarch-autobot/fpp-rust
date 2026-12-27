#!/usr/bin/env python3
"""Fails when a workflow or action pipes into a command that ends early.

usage: scripts/check-pipes.py [FILE.yml ...]

The steps run under `bash -eo pipefail`. `grep -q`, `grep -m` and `head`
end before their input does; the command before the pipe then writes to a
closed pipe, ends on SIGPIPE with status 141, and the step fails although
the text was found (`unzip -l ... | grep -q ...`: 75 of 200 runs on macOS).
The text is captured first and searched afterwards, or read by a command
that reads to the end (`sed -n 1p`). A pipe written over two lines is
found too. The scripts of `scripts/` are not read: none of them sets
both `-e` and `pipefail`.
"""

import glob
import re
import sys

EARLY = re.compile(r"\|\s*(?:\\\s*\n\s*)?(grep\s+(?:-\w+\s+)*-\w*[qm]\w*|head)\b")


def early_ends(text):
    lines = [re.sub(r"(^|\s)#.*$", "", line) for line in text.splitlines()]
    text = "\n".join(lines)
    return [(text.count("\n", 0, m.start()) + 1, m.group(1)) for m in EARLY.finditer(text)]


def main():
    files = sys.argv[1:] or sorted(
        glob.glob(".github/workflows/*.yml") + glob.glob(".github/actions/*/action.yml")
    )
    assert early_ends("a | grep -q b\n") == [(1, "grep -q")]
    assert early_ends("a |\n  grep -Eq b\n") == [(1, "grep -Eq")]
    assert early_ends("a | \\\n  head -n 1\n") == [(1, "head")]
    assert early_ends("a | grep -c -m1 b\n") == [(1, "grep -c -m1")]
    assert early_ends("# a | grep -q b\ngrep -q b <<< \"$a\"\na | grep b | sed -n 1p\n") == []
    found = 0
    for path in files:
        with open(path) as workflow:
            for line, command in early_ends(workflow.read()):
                print(f"{path}:{line}: a pipe into `{command}`, which ends before its input")
                found += 1
    if found:
        sys.exit(1)
    print(f"{len(files)} workflows and actions: no pipe into a command that ends early")


if __name__ == "__main__":
    main()
