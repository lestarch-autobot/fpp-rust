#!/usr/bin/env python3
"""Compare the generated files of the FPP release that F Prime pins with ours.

usage: compare-release.py <release-dir> <actual-dir> [build ...]

The directories are outputs of build.sh: <release-dir> of the tools of the
`fprime-fpp` release (v4.0.0a2), <actual-dir> of fpp-rust or of the reference
tools at the pinned nasa/fpp commit. Between that release and the pinned
commit, one commit changes generated code: nasa/fpp 46fd4cdc4 names the
enumerations Opcode, EventId, ChannelId and ParamId of a component base class.
Every difference must be that change: a line `enum {` that became
`enum <name> {`, where <name> is the one that the enumerators after the line
call for (`OPCODE_...` in `enum Opcode`). Prints the differing files and
fails on any other difference, and when there is no file to compare.
"""

import difflib
import filecmp
import re
import sys
from pathlib import Path

ANONYMOUS = re.compile(r"\s*enum \{")
NAMED = re.compile(r"\s*enum (Opcode|EventId|ChannelId|ParamId) \{")
ENUMERATOR = re.compile(r"\s*([A-Z]+)_\w+\s*=")
PREFIXES = {"OPCODE": "Opcode", "EVENTID": "EventId", "CHANNELID": "ChannelId", "PARAMID": "ParamId"}


def files(root):
    return {p.relative_to(root) for p in root.rglob("*") if p.is_file()}


def named_enums(release, actual):
    """The enumeration names that explain the difference of two files, or
    None if a line differs in another way."""
    try:
        old = release.read_text().splitlines()
        new = actual.read_text().splitlines()
    except UnicodeDecodeError:
        return None
    names = []
    matcher = difflib.SequenceMatcher(None, old, new, autojunk=False)
    for tag, i1, i2, j1, j2 in matcher.get_opcodes():
        if tag == "equal":
            continue
        if tag != "replace" or i2 - i1 != j2 - j1:
            return None
        for before, after in zip(old[i1:i2], new[j1:j2]):
            match = NAMED.fullmatch(after)
            if not ANONYMOUS.fullmatch(before) or not match:
                return None
            if before.replace("enum {", f"enum {match[1]} {{") != after:
                return None
            names.append(match[1])
        if names[i1 - i2:] != [enumerators(new, j) for j in range(j1, j2)]:
            return None
    return names


def enumerators(lines, start):
    """The name of the enumeration that the enumerators after line `start`
    belong to (`Opcode` for `OPCODE_...`), or None."""
    for line in lines[start + 1:]:
        match = ENUMERATOR.match(line)
        if match:
            return PREFIXES.get(match[1])
        if "}" in line:
            break
    return None


def compare(release, actual):
    """Print the comparison of one build; true if every difference is the
    naming of an enumeration."""
    ok = True
    ours, theirs = files(actual), files(release)
    for path in sorted(ours ^ theirs):
        print(f"  only in {'ours' if path in ours else 'the release'}: {path}")
        ok = False
    lines = 0
    differing = 0
    for path in sorted(ours & theirs):
        if filecmp.cmp(release / path, actual / path, shallow=False):
            continue
        differing += 1
        names = named_enums(release / path, actual / path)
        if names is None:
            print(f"  UNEXPLAINED: {path}")
            ok = False
        else:
            lines += len(names)
            print(f"  {path}: {', '.join(names)}")
    if not ours & theirs:
        print("  no file to compare")
        ok = False
    print(f"{release.name}: {differing} of {len(ours & theirs)} files differ, "
          f"{lines} lines, {'all' if ok else 'NOT all'} named enumerations")
    return ok


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    release, actual = Path(sys.argv[1]), Path(sys.argv[2])
    builds = sys.argv[3:] or sorted(p.name for p in release.iterdir() if p.is_dir())
    if not builds:
        sys.exit(f"error: no build in {release}")
    results = [compare(release / build, actual / build) for build in builds]
    sys.exit(0 if all(results) else 1)


if __name__ == "__main__":
    main()
