#!/usr/bin/env python3
"""Count the panic sites of production code, per crate.

A site is `panic!`, `unreachable!`, `.expect(` or `.unwrap()` outside tests:
outside a `#[cfg(test)]` item, a module file that its parent declares under
`#[cfg(test)]`, a `tests` directory, an example and a benchmark.

    scripts/panic-audit.py [crate ...]          the table of HISTORY.md
    scripts/panic-audit.py --sites crate        every site with its message
    scripts/panic-audit.py --check crate ...    fail on a site without a message

A site has a message when it names the invariant that rules it out: the string
of `expect`, `panic!` or `unreachable!`. `.unwrap()` has none.
"""
import os
import re
import sys

PATTERNS = {
    "panic!": re.compile(r"\bpanic!\s*\("),
    "unreachable!": re.compile(r"\bunreachable!\s*\("),
    ".expect(": re.compile(r"\.expect\s*\("),
    ".unwrap()": re.compile(r"\.unwrap\(\)"),
}
TEST_MOD = re.compile(
    r"#\[cfg\((?:any\()?test[^\]]*\]\s*(?:#\[[^\]]*\]\s*)*(?:pub(?:\([a-z]+\))?\s+)?mod\s+(\w+)\s*;"
)
TEST_ITEM = re.compile(r"#\[cfg\((?:any\()?test[^\]]*\]")


def strip(text):
    """`text` without comments, with the content of strings kept"""
    out = []
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        if text.startswith("//", i):
            j = text.find("\n", i)
            i = n if j < 0 else j
        elif text.startswith("/*", i):
            j = text.find("*/", i + 2)
            i = n if j < 0 else j + 2
        elif c == '"':
            j = i + 1
            while j < n and text[j] != '"':
                j += 2 if text[j] == "\\" else 1
            out.append(text[i : j + 1])
            i = j + 1
        else:
            out.append(c)
            i += 1
    return "".join(out)


def without_test_items(text):
    """`text` without the items that follow `#[cfg(test)]`"""
    while True:
        m = TEST_ITEM.search(text)
        if not m:
            return text
        i = m.end()
        depth = 0
        while i < len(text):
            c = text[i]
            if c == '"':
                i += 1
                while i < len(text) and text[i] != '"':
                    i += 2 if text[i] == "\\" else 1
            elif c == "{":
                depth += 1
            elif c == "}":
                depth -= 1
                if depth == 0:
                    i += 1
                    break
            elif c == ";" and depth == 0:
                i += 1
                break
            i += 1
        text = text[: m.start()] + text[i:]


def test_files(src):
    """The module files and directories that a parent declares under test"""
    found = set()
    for d, _, files in os.walk(src):
        for f in files:
            if not f.endswith(".rs"):
                continue
            path = os.path.join(d, f)
            base = d if f in ("lib.rs", "mod.rs", "main.rs") else path[:-3]
            for name in TEST_MOD.findall(strip(open(path).read())):
                direct = [os.path.join(base, name + ".rs"), os.path.join(base, name)]
                if any(os.path.exists(p) for p in direct):
                    found.update(direct)
                    continue
                # Declared inside an inline module: find the file by name
                for d2, dirs, files2 in os.walk(src):
                    if name + ".rs" in files2:
                        found.add(os.path.join(d2, name + ".rs"))
                    if name in dirs:
                        found.add(os.path.join(d2, name))
    return found


def sites(crate):
    src = os.path.join(crate, "src")
    excluded = test_files(src)
    for d, _, files in sorted(os.walk(src)):
        if any(d == e or d.startswith(e + os.sep) for e in excluded):
            continue
        for f in sorted(files):
            path = os.path.join(d, f)
            if not f.endswith(".rs") or path in excluded:
                continue
            text = without_test_items(strip(open(path).read()))
            for kind, pattern in PATTERNS.items():
                for m in pattern.finditer(text):
                    rest = text[m.end() : m.end() + 400].lstrip()
                    message = re.match(r'"((?:[^"\\]|\\.)*)"', rest)
                    yield kind, path, message.group(1) if message else None


def main():
    args = sys.argv[1:]
    mode = args.pop(0) if args and args[0].startswith("--") else None
    crates = args or sorted(
        d for d in os.listdir(".") if os.path.isdir(os.path.join(d, "src"))
    )
    failed = False
    if mode is None:
        print("| Crate | `panic!` | `unreachable!` | `.expect(` | `.unwrap()` |")
        print("| --- | ---: | ---: | ---: | ---: |")
    for crate in crates:
        found = list(sites(crate))
        if mode == "--sites":
            for kind, path, message in found:
                print(f"{path}\t{kind}\t{message or ''}")
        elif mode == "--check":
            for kind, path, message in found:
                if not message:
                    print(f"{path}: {kind} without a message", file=sys.stderr)
                    failed = True
        else:
            count = {k: sum(1 for s in found if s[0] == k) for k in PATTERNS}
            print(f"| `{crate}` | " + " | ".join(str(count[k]) for k in PATTERNS) + " |")
    sys.exit(1 if failed else 0)


main()
