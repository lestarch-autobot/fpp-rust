#!/usr/bin/env python3
"""What the reference says of the fixtures of the tests of the language server

    scripts/server-fixtures.py [--reference DIR] [--update]

The tests of the server compare its answers with files of the fixtures;
that those files are what the reference `fpp-check` says is checked here,
and not taken from the server.

fpp_lsp_server/tests/models/edits/<case>
    `before` is refused; `after` (with the code action applied) and
    `formatted` (each file of `after` formatted) are accepted.
fpp_lsp_server/tests/models/independent/<case>
    `a.fpp` and `b.fpp` each have one error and share nothing. `each` has
    the error of the model with one and with the other, `expected` the one
    of the model with both: `file:line: message`, the line from 0.
    `--update` writes the two files; without it they are compared.

DIR has the reference `fpp-check` (default: target/reference/native, of
scripts/build-reference-native.sh).
"""
import argparse
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MODELS = ROOT / "fpp_lsp_server/tests/models"


def check(reference, directory, files):
    """None if the reference accepts the files of the directory, else
    `file:line: message`"""
    done = subprocess.run([str(reference / "fpp-check"), *files], cwd=directory,
                          capture_output=True, text=True, errors="replace")
    if done.returncode == 0:
        return None
    error = re.search(r"(?m)^error: (.*)$", done.stderr)
    place = re.search(r"(?m)^(.*):(\d+)\.(\d+)$", done.stderr)
    if not error or not place:
        sys.exit(f"{directory}: the reference ends without an error and its place:\n{done.stderr}")
    file = Path(place.group(1)).name
    return f"{file}:{int(place.group(2)) - 1}: {error.group(1)}"


def models(directory):
    return sorted(p.name for p in directory.glob("*.fpp"))


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--reference", default=str(ROOT / "target/reference/native"))
    parser.add_argument("--update", action="store_true")
    args = parser.parse_args()
    reference = Path(args.reference)
    if not (reference / "fpp-check").exists():
        sys.exit(f"no fpp-check in {reference}: scripts/build-reference-native.sh")
    failures = []
    cases = sorted(p for p in (MODELS / "edits").iterdir() if p.is_dir())
    for case in cases:
        for state, accepted in (("before", False), ("after", True), ("formatted", True)):
            said = check(reference, case / state, models(case / state))
            if (said is None) != accepted:
                failures.append(f"{case.name}/{state}: the reference says {said or 'nothing'}")
    independent = sorted(p for p in (MODELS / "independent").iterdir() if p.is_dir())
    for case in independent:
        each = [check(reference, case, ["fw.fpp", one]) for one in ("a.fpp", "b.fpp")]
        both = check(reference, case, ["a.fpp", "b.fpp", "fw.fpp"])
        if None in each or not each[0].startswith("a.fpp:") or not each[1].startswith("b.fpp:"):
            failures.append(f"{case.name}: not one error in each of a.fpp and b.fpp: {each}")
            continue
        if both not in each:
            failures.append(f"{case.name}: the error of both, {both}, is of neither")
            continue
        for name, text in (("each", "".join(e + "\n" for e in each)), ("expected", both + "\n")):
            if args.update:
                (case / name).write_text(text)
            elif not (case / name).exists() or (case / name).read_text() != text:
                failures.append(f"{case.name}/{name} is not what the reference says: {text!r}")
    if failures:
        sys.exit("\n".join(failures))
    print(f"{len(cases)} cases of edits and {len(independent)} of independent errors are as the reference says")


if __name__ == "__main__":
    main()
