#!/usr/bin/env python3
"""Every Rust module over 1,500 lines is named in the section "Known
technical debt" of STATUS.md (review of area 6, H2): a module that grows
past the limit is split or declared there, not left unsaid.

usage: scripts/check-large-modules.py [--self-test]
"""

import os
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIMIT = 1500
SECTION = "## Known technical debt"


def problems(root, files):
    with open(os.path.join(root, "STATUS.md"), encoding="utf-8") as status:
        text = status.read()
    start = text.find(SECTION)
    if start < 0:
        return ["STATUS.md has no section %r" % SECTION]
    end = text.find("\n## ", start + 1)
    debt = text[start:end if end > 0 else len(text)]
    found = []
    for path in sorted(files):
        with open(os.path.join(root, path), "rb") as module:
            lines = module.read().count(b"\n")
        if lines > LIMIT and "`%s`" % path not in debt:
            found.append("%s has %d lines and is not named in %r of STATUS.md" % (path, lines, SECTION))
    return found


def self_test():
    failed = 0
    with tempfile.TemporaryDirectory() as root:
        def write(path, text):
            with open(os.path.join(root, path), "w", encoding="utf-8") as out:
                out.write(text)
        write("long.rs", "\n" * (LIMIT + 1))
        write("named.rs", "\n" * (LIMIT + 1))
        write("short.rs", "\n" * LIMIT)
        files = ["long.rs", "named.rs", "short.rs"]
        cases = [
            ("# S\n%s\n- `named.rs`\n" % SECTION, 1),
            ("# S\n%s\n- `named.rs` and `long.rs`\n" % SECTION, 0),
            # Named in another section
            ("# S\n%s\n- `named.rs`\n## Other\n`long.rs`\n" % SECTION, 1),
            ("# S\n`named.rs` `long.rs`\n", 1),
        ]
        for status, expected in cases:
            write("STATUS.md", status)
            found = problems(root, files)
            if len(found) != expected:
                failed += 1
                print("FAIL %r: %r" % (status, found))
    print("%d cases, %d failed" % (len(cases), failed))
    return 1 if failed else 0


def main():
    if sys.argv[1:] == ["--self-test"]:
        return self_test()
    if sys.argv[1:]:
        print(__doc__.strip().split("\n")[-1], file=sys.stderr)
        return 2
    listed = subprocess.run(["git", "ls-files", "-z", "*.rs"], cwd=ROOT, capture_output=True, check=True)
    files = [path for path in listed.stdout.decode().split("\0") if path]
    if not files:
        print("error: no Rust module found", file=sys.stderr)
        return 1
    found = problems(ROOT, files)
    for problem in found:
        print("error: " + problem, file=sys.stderr)
    print("%d modules, %d over %d lines and not declared" % (len(files), len(found), LIMIT))
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
