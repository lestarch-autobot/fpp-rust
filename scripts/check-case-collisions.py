#!/usr/bin/env python3
"""Fail if two paths of the repository differ only in case or in Unicode
normalization.

A case-insensitive file system (the default on macOS and Windows) checks out
only one of two such paths, so a test or a source file silently vanishes
there. The file systems of macOS also take a precomposed character (`é`) and
its decomposition (`e` and a combining accent) for the same name. The paths
are read from the index of git, which lists both whatever the file system did
with them; directories count as paths. A path that is not UTF-8 is compared
by its bytes.

    scripts/check-case-collisions.py              # check the repository
    scripts/check-case-collisions.py --self-test  # check that the check works
"""

import collections
import os
import subprocess
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def key(path):
    """What a case-insensitive, normalization-insensitive file system takes
    `path` for: decomposed, case folded, and decomposed again (folding can
    compose)."""
    decomposed = unicodedata.normalize("NFD", path)
    return unicodedata.normalize("NFD", decomposed.casefold())


def collisions(files):
    """The groups of paths (files of `files` and their directories) that such
    a file system takes for one path, each group sorted."""
    spellings = collections.defaultdict(set)
    for file in files:
        parts = file.split("/")
        for length in range(1, len(parts) + 1):
            path = "/".join(parts[:length])
            spellings[key(path)].add(path)
    return sorted(sorted(group) for group in spellings.values() if len(group) > 1)


def tracked_paths():
    """The paths in the index of git; bytes that are not UTF-8 are kept as
    surrogates, so that such a path is listed and not an error."""
    listed = subprocess.run(["git", "-C", str(ROOT), "ls-files", "-z"],
                            capture_output=True, check=True)
    return [os.fsdecode(path) for path in listed.stdout.split(b"\0") if path]


def self_test():
    """Check `collisions` on paths that collide and paths that do not."""
    invalid = os.fsdecode(b"bad\xff.xml")
    cases = [
        (["a/Test/x", "a/test/y"], [["a/Test", "a/test"]]),
        (["README", "readme"], [["README", "readme"]]),
        (["caf\u00e9.xml", "cafe\u0301.xml"], [["cafe\u0301.xml", "caf\u00e9.xml"]]),
        (["CAF\u00c9", "cafe\u0301"], [["CAF\u00c9", "cafe\u0301"]]),
        (["stra\u00dfe", "STRASSE"], [["STRASSE", "stra\u00dfe"]]),
        ([invalid, invalid.upper()], [[invalid.upper(), invalid]]),
        ([invalid, "bad.xml", "a/b", "a/c", "ab"], []),
    ]
    failed = [(files, found) for files, expected in cases
              if (found := collisions(files)) != expected]
    for files, found in failed:
        print(f"self-test: {files!a} gives {found!a}", file=sys.stderr)
    if failed:
        sys.exit(f"error: {len(failed)} of {len(cases)} cases of the self-test fail")
    print(f"Self-test: {len(cases)} cases pass.")


def main():
    if sys.argv[1:] == ["--self-test"]:
        return self_test()
    found = collisions(tracked_paths())
    for group in found:
        print("paths differ only in case or normalization: "
              + "  ".join(ascii(path) for path in group), file=sys.stderr)
    if found:
        sys.exit(f"error: {len(found)} groups of paths differ only in case or normalization; "
                 "rename all but one of each (see AGENTS.md for renaming a test)")
    print("No two paths differ only in case or normalization.")


if __name__ == "__main__":
    main()
