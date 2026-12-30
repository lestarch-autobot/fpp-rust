#!/usr/bin/env python3
"""The mutants of the product that no test sees: a list that only shrinks.

usage: scripts/mutation-survivors.py --check OUT --crate CRATE   after `cargo mutants -p CRATE -o OUT`
       scripts/mutation-survivors.py --update OUT --crate CRATE  drop the lines of CRATE that no longer survive
       scripts/mutation-survivors.py --base REF                  the list has no line that REF has not
       scripts/mutation-survivors.py --self-test

`cargo mutants` changes the product in one place at a time and runs the
tests of the crate: a mutant that every test passes (a survivor, the file
`mutants.out/missed.txt`) is behaviour that no test of the crate checks
(review of area 6, E3). The workflow `Mutants` runs it every week on the
crates of CRATES; `conformance/mutation-survivors.txt` lists the survivors.

- `--check`: a survivor that the list does not have fails the run (write
  the test that sees it), and so does a line whose mutant is caught or is
  gone (remove the line: `--update`).
- `--base` (the Conformance job, on every pull request): a line that the
  list of the base commit does not have fails. So the list only shrinks.
  A base without the list checks nothing: that is the commit that adds it.

A line is a line of `missed.txt` without its line and column, which move
with every edit: `fpp_format/src/doc.rs: replace += with -= in render`.
Two mutants of one function that read the same are two lines.
"""

import argparse
import collections
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
LIST = "conformance/mutation-survivors.txt"

# The crates of the weekly run (the matrix of .github/workflows/mutants.yml)
CRATES = ["fpp_format", "fpp_lsp_parser"]

HEADER = """\
# The mutants that no test of their crate sees (scripts/mutation-survivors.py).
# This list only shrinks: write a test that sees a mutant, then remove its line.
"""


def key(line):
    """A line of `missed.txt` without its line and column."""
    found = re.fullmatch(r"([^:]+):\d+:\d+: (.+)", line.strip())
    if not found:
        sys.exit(f"error: not a line of cargo mutants: {line!r}")
    return f"{found[1]}: {found[2]}"


def listed(text):
    return collections.Counter(line for line in text.splitlines() if line.strip() and not line.startswith("#"))


def of_crate(lines, crate):
    return collections.Counter({line: count for line, count in lines.items() if line.startswith(crate + "/")})


def survivors(out):
    """The survivors of a finished run in `out`; an error for a run that
    tested nothing."""
    directory = out / "mutants.out" if (out / "mutants.out").is_dir() else out
    names = ["missed.txt", "caught.txt", "timeout.txt", "unviable.txt"]
    if not all((directory / name).is_file() for name in names):
        sys.exit(f"error: {directory} is not the output of a finished run of cargo mutants")
    count = {name: len((directory / name).read_text().splitlines()) for name in names}
    if not count["caught.txt"]:
        sys.exit(f"error: the run in {directory} caught no mutant: it tested nothing")
    return collections.Counter(key(line) for line in (directory / "missed.txt").read_text().splitlines()), count


def compare(found, expected):
    """What is wrong: survivors that are not listed, lines that did not survive."""
    wrong = [f"not in {LIST}, and no test sees it: {line}" for line in sorted((found - expected).elements())]
    wrong += [f"listed in {LIST}, and it is caught or gone (remove the line): {line}"
              for line in sorted((expected - found).elements())]
    return wrong


def grown(head, base):
    """The lines of `head` that `base` does not have."""
    return sorted((head - base).elements())


def write(path, lines):
    path.write_text(HEADER + "".join(f"{line}\n" for line in sorted(lines.elements())))


def self_test():
    assert key("fpp_format/src/doc.rs:183:25: replace += with -= in render\n") == \
        "fpp_format/src/doc.rs: replace += with -= in render"
    a, b, c = "p/src/a.rs: replace + with - in f", "p/src/a.rs: replace f with ()", "q/src/b.rs: replace g with ()"
    both = collections.Counter([a, a, b, c])
    assert listed(HEADER + f"{a}\n{a}\n\n{b}\n{c}\n") == both
    assert of_crate(both, "p") == collections.Counter([a, a, b])
    cases = {
        "the same": (both, both, 0),
        "a new survivor": (both, collections.Counter([a, a, c]), 1),
        "the second of two that read the same": (both, collections.Counter([a, b, c]), 1),
        "a listed mutant that is caught": (collections.Counter([a, b, c]), both, 1),
        "one new and one caught": (collections.Counter([a, a, b]), collections.Counter([a, a, c]), 2),
    }
    for name, (found, expected, problems) in cases.items():
        assert len(compare(found, expected)) == problems, (name, compare(found, expected))
    assert grown(collections.Counter([a, b]), both) == []
    assert grown(both, collections.Counter([a, b, c])) == [a]
    assert grown(both, collections.Counter()) == [a, a, b, c]
    with tempfile.TemporaryDirectory() as scratch:
        out = pathlib.Path(scratch)
        for name, text in [("missed.txt", "p/src/a.rs:1:2: replace f with ()\n"), ("caught.txt", "x\n"),
                           ("timeout.txt", ""), ("unviable.txt", "")]:
            (out / name).write_text(text)
        assert survivors(out)[0] == collections.Counter([b])
        path = out / "list"
        write(path, both)
        assert listed(path.read_text()) == both and path.read_text().startswith(HEADER)
        # A run that caught nothing, and one that did not finish
        (out / "caught.txt").write_text("")
        for remove in [None, "timeout.txt"]:
            if remove:
                (out / remove).unlink()
            try:
                survivors(out)
            except SystemExit as refused:
                assert "error" in str(refused)
            else:
                raise AssertionError(remove)
    print(f"self-test passed: {len(cases)} runs compared with a list, 3 lists with a base, 2 runs refused")


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", type=pathlib.Path, metavar="OUT")
    parser.add_argument("--update", type=pathlib.Path, metavar="OUT")
    parser.add_argument("--crate", choices=CRATES)
    parser.add_argument("--base", metavar="REF")
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    path = ROOT / LIST
    lines = listed(path.read_text())
    stray = sorted(line for line in lines if line.split("/")[0] not in CRATES)
    if stray:
        sys.exit(f"error: {LIST} has lines of no crate of the run:\n  " + "\n  ".join(stray))
    if args.base:
        base = subprocess.run(["git", "show", f"{args.base}:{LIST}"], cwd=ROOT, capture_output=True, text=True)
        if base.returncode:
            subprocess.run(["git", "cat-file", "-e", f"{args.base}^{{commit}}"], cwd=ROOT, check=True)
            print(f"{args.base} has no {LIST}: nothing to compare")
            return
        new = grown(lines, listed(base.stdout))
        if new:
            sys.exit(f"error: {LIST} has lines that {args.base} has not; the list only shrinks:\n  " + "\n  ".join(new))
        print(f"{LIST}: {sum(lines.values())} survivors, none that {args.base} has not "
              f"({sum(listed(base.stdout).values())} there)")
        return
    out = args.check or args.update
    if not out or not args.crate:
        parser.error("--check OUT or --update OUT, with --crate")
    found, count = survivors(out)
    print(f"{args.crate}: {count['caught.txt']} mutants caught, {count['missed.txt']} survive, "
          f"{count['timeout.txt']} ended by the time limit, {count['unviable.txt']} do not build")
    expected = of_crate(lines, args.crate)
    if args.update:
        new = grown(found, expected)
        if new:
            sys.exit("error: survivors that the list has not; the list only shrinks:\n  " + "\n  ".join(new))
        write(path, lines - expected + found)
        print(f"{LIST}: {sum(expected.values())} lines of {args.crate} before, {sum(found.values())} now")
        return
    wrong = compare(found, expected)
    if wrong:
        sys.exit("error: " + "\n  ".join(wrong))
    print(f"the {sum(found.values())} survivors are the ones of {LIST}")


if __name__ == "__main__":
    main()
