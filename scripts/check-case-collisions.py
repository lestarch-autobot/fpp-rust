#!/usr/bin/env python3
"""Fail if two paths of the repository differ only in case.

A case-insensitive file system (the default on macOS and Windows) checks out
only one of two such paths, so a test or a source file silently vanishes
there. The paths are read from the index of git, which lists both whatever the
file system did with them; directories count as paths.

    scripts/check-case-collisions.py
"""

import collections
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def collisions(files):
    """The groups of paths (files of `files` and their directories) that are
    equal when case is ignored, each group sorted."""
    spellings = collections.defaultdict(set)
    for file in files:
        parts = file.split("/")
        for length in range(1, len(parts) + 1):
            path = "/".join(parts[:length])
            spellings[path.casefold()].add(path)
    return sorted(sorted(group) for group in spellings.values() if len(group) > 1)


def main():
    listed = subprocess.run(["git", "-C", str(ROOT), "ls-files", "-z"],
                            capture_output=True, text=True, check=True)
    found = collisions(path for path in listed.stdout.split("\0") if path)
    for group in found:
        print("paths differ only in case: " + "  ".join(group), file=sys.stderr)
    if found:
        sys.exit(f"error: {len(found)} groups of paths differ only in case; rename all but "
                 "one of each (see AGENTS.md for renaming a test)")
    print("No two paths differ only in case.")


if __name__ == "__main__":
    main()
