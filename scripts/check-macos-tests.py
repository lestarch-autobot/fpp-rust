#!/usr/bin/env python3
"""The table of docs/macos-tests.md is the tests that are compiled for
Linux only: fails when the two differ. `--self-test` checks the forms of
the gate that it sees."""

import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# A `cfg` attribute that names Linux: `cfg(target_os = "linux")`,
# `cfg(all(test, target_os = "linux"))`, ... An attribute that excludes it
# (`not(target_os = "linux")`) or a `cfg_attr` is none.
ATTRIBUTE = re.compile(r'#!?\[cfg\((.*)\)\]')
LINUX = 'target_os = "linux"'


def is_gate(line, inner=None):
    found = ATTRIBUTE.search(line)
    if not found or (inner is not None and line.lstrip().startswith("#![") != inner):
        return False
    condition = found.group(1)
    return LINUX in condition and "not(" + LINUX not in condition.replace("not( ", "not(")


def gated_lines(lines):
    """The lines inside a module that a gate is on (`#[cfg(...)] mod m { ... }`)"""
    inside = set()
    for at, line in enumerate(lines):
        if not re.match(r"\s*(pub(\([a-z]+\))? )?mod \w+ \{", line):
            continue
        if not any(is_gate(before, inner=False) for before in lines[max(0, at - 3):at]):
            continue
        depth = 0
        for end in range(at, len(lines)):
            depth += lines[end].count("{") - lines[end].count("}")
            inside.add(end)
            if depth <= 0:
                break
    return inside


def gated():
    files = subprocess.run(["git", "ls-files", "*.rs"], cwd=ROOT, capture_output=True, text=True, check=True)
    found = set()
    for path in files.stdout.split():
        if path.startswith("reference/"):
            continue
        lines = open(os.path.join(ROOT, path), encoding="utf-8").read().splitlines()
        whole = any(is_gate(line, inner=True) for line in lines)
        inside = gated_lines(lines)
        for at, line in enumerate(lines):
            if line.strip() != "#[test]":
                continue
            around = lines[max(0, at - 3):at] + "\n".join(lines[at + 1:at + 4]).split("fn ")[0].splitlines()
            name = re.search(r"fn (\w+)", "\n".join(lines[at + 1:at + 4]))
            if name and (whole or at in inside or any(is_gate(l, inner=False) for l in around)):
                found.add((path, name.group(1)))
    return found


def self_test():
    """Each form of the gate is seen, and what is no gate is not"""
    gates = ['#[cfg(target_os = "linux")]', '#[cfg(all(test, target_os = "linux"))]',
             '#[cfg(any(target_os = "linux", target_os = "android"))]', '#![cfg(target_os = "linux")]',
             '#![cfg(all(unix, target_os = "linux"))]']
    others = ['#[cfg(not(target_os = "linux"))]', '#[cfg(target_os = "macos")]', '#[cfg(test)]',
              '#[cfg_attr(target_os = "linux", ignore)]', '// cfg(target_os = "linux")']
    module = ['#[cfg(all(test, target_os = "linux"))]', "mod probe_tests {", "    #[test]", "    fn a() {",
              "    }", "}", "#[test]", "fn b() {}"]
    ok = (all(is_gate(g) for g in gates) and not any(is_gate(o) for o in others)
          and gated_lines(module) == {1, 2, 3, 4, 5})
    print("self-test: %s" % ("ok" if ok else "FAILED"))
    return 0 if ok else 1


def listed():
    text = open(os.path.join(ROOT, "docs", "macos-tests.md"), encoding="utf-8").read()
    # The table of architectures below it is not this list
    text, _, _ = text.partition(ARCHITECTURES)
    return set(re.findall(r"^\| `([^`]+)` \| `(\w+)` \|", text, re.M))


def main():
    if sys.argv[1:] == ["--self-test"]:
        return self_test()
    have, said = gated(), listed()
    for path, name in sorted(have - said):
        print("not in docs/macos-tests.md: %s %s" % (path, name))
    for path, name in sorted(said - have):
        print("in docs/macos-tests.md and not compiled for Linux only: %s %s" % (path, name))
    print("%d tests are compiled for Linux only" % len(have))
    return (1 if have != said else 0) | architectures()


# The tests of one architecture (tenth review of the analysis): the second
# table of docs/macos-tests.md. Functions of their own, below the rest.
ARCHITECTURE = "target_arch"
ARCHITECTURES = "## Tests that do not run on Linux aarch64"


def architecture_gated():
    """(path, test) of every test with a `cfg` of `target_arch` on it or on
    its file"""
    files = subprocess.run(["git", "ls-files", "*.rs"], cwd=ROOT, capture_output=True, text=True, check=True)
    found = set()
    for path in files.stdout.split():
        if path.startswith("reference/"):
            continue
        lines = open(os.path.join(ROOT, path), encoding="utf-8").read().splitlines()
        whole = any(line.startswith("#![cfg(") and ARCHITECTURE in line for line in lines)
        for at, line in enumerate(lines):
            if line.strip() != "#[test]":
                continue
            # The attributes of the test: above `#[test]` and down to `fn`
            first = at
            while first > 0 and lines[first - 1].strip().startswith(("#[", "//")):
                first -= 1
            last = at
            while last + 1 < len(lines) and not re.search(r"\bfn \w+", lines[last]):
                last += 1
            name = re.search(r"\bfn (\w+)", lines[last])
            attributes = [text for text in lines[first:last + 1] if text.strip().startswith("#[cfg(")]
            if name and (whole or any(ARCHITECTURE in text for text in attributes)):
                found.add((path, name.group(1)))
    return found


def architecture_listed():
    text = open(os.path.join(ROOT, "docs", "macos-tests.md"), encoding="utf-8").read()
    _, _, section = text.partition(ARCHITECTURES)
    return set(re.findall(r"^\| `([^`]+)` \| `(\w+)` \|", section, re.M))


def architectures():
    have, said = architecture_gated(), architecture_listed()
    for path, name in sorted(have - said):
        print("not in the table of architectures of docs/macos-tests.md: %s %s" % (path, name))
    for path, name in sorted(said - have):
        print("in the table of architectures of docs/macos-tests.md and compiled for every one: %s %s"
              % (path, name))
    print("%d tests are compiled for one architecture only" % len(have))
    return 1 if have != said else 0


if __name__ == "__main__":
    sys.exit(main())
