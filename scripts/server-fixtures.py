#!/usr/bin/env python3
"""What the reference says of the fixtures of the tests of the language server

    scripts/server-fixtures.py [--reference DIR] [--models DIR] [--update]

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
fpp_lsp_server/tests/models/syntax-and-analysis/<case>
    Models with more than one error, a syntax error among them (sixteenth
    review of unit F, finding 4). `args` has the files in the order of the
    command line. `expected` has a line `syntax file:line.column: message`
    for each file that `fpp-syntax` refuses, and a line
    `check file:line.column: message` for what `fpp-check` says of the
    files in the order of `args` and, if that differs, in sorted order:
    line and column as the reference prints them, `0.0` for its
    `end of input`. `--update` writes it.

fpp_lsp_server/tests/models/lost-name/<case>
    A valid model (`repaired/a.fpp`, `b.fpp`, `fw.fpp`) and one edit of it
    that is one syntax error (`a.fpp`), many of them a name that is not
    written (seventeenth review of unit F, finding 4). `expected` is
    `line.column: message` of `fpp-syntax` on `a.fpp`, as in
    syntax-and-analysis. The reference must accept the valid model.
    `--update` writes `expected`.

fpp_lsp_server/tests/models/completion-insert
    One valid model (`a.fpp`, `b.fpp`, `fw.fpp`) with names that are
    keywords (seventeenth review of unit F, finding 3): what a completion
    that is accepted must give again. The reference must accept it.

DIR of `--models` has the fixtures (default: fpp_lsp_server/tests/models).

DIR has the reference `fpp-check` (default: target/reference/native, of
scripts/build-reference-native.sh).
"""
import argparse
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def said(reference, tool, directory, files):
    """None if the tool of the reference accepts the files of the
    directory, else the file, line and column (from 1) and the message of
    its error"""
    done = subprocess.run([str(reference / tool), *files], cwd=directory,
                          capture_output=True, text=True, errors="replace")
    if done.returncode == 0:
        return None
    error = re.search(r"(?m)^error: (.*)$", done.stderr)
    place = re.search(r"(?m)^(.*):(\d+)\.(\d+)$", done.stderr)
    end = re.search(r"(?m)^(.*): end of input$", done.stderr)
    if error and end:
        # No line and column: both 0 here
        return Path(end.group(1)).name, 0, 0, error.group(1)
    if not error or not place:
        sys.exit(f"{directory}: {tool} ends without an error and its place:\n{done.stderr}")
    return Path(place.group(1)).name, int(place.group(2)), int(place.group(3)), error.group(1)


def check(reference, directory, files):
    """None if the reference accepts the files of the directory, else
    `file:line: message`"""
    error = said(reference, "fpp-check", directory, files)
    if error is None:
        return None
    file, line, _, message = error
    return f"{file}:{line - 1}: {message}"


def syntax_and_analysis(reference, case):
    """The text of `expected` of a case of syntax-and-analysis"""
    files = (case / "args").read_text().split()
    if sorted(files) != models(case):
        sys.exit(f"{case}: args does not name the models")
    lines = []
    for file in sorted(files):
        error = said(reference, "fpp-syntax", case, [file])
        if error is not None:
            lines.append("syntax {}:{}.{}: {}".format(*error))
    checks = []
    for order in (files, sorted(files)):
        error = said(reference, "fpp-check", case, order)
        if error is None:
            sys.exit(f"{case}: the reference accepts the model")
        line = "check {}:{}.{}: {}".format(*error)
        if line not in checks:
            checks.append(line)
    if not lines:
        sys.exit(f"{case}: no file has a syntax error")
    return "".join(line + "\n" for line in lines + checks)


def models(directory):
    return sorted(p.name for p in directory.glob("*.fpp"))


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--reference", default=str(ROOT / "target/reference/native"))
    parser.add_argument("--models", default=str(ROOT / "fpp_lsp_server/tests/models"))
    parser.add_argument("--update", action="store_true")
    args = parser.parse_args()
    MODELS = Path(args.models)
    reference = Path(args.reference)
    if not (reference / "fpp-check").exists():
        sys.exit(f"no fpp-check in {reference}: scripts/build-reference-native.sh")
    failures = []
    cases = sorted(p for p in (MODELS / "edits").iterdir() if p.is_dir())
    for case in cases:
        for state, accepted in (("before", False), ("after", True), ("formatted", True)):
            answer = check(reference, case / state, models(case / state))
            if (answer is None) != accepted:
                failures.append(f"{case.name}/{state}: the reference says {answer or 'nothing'}")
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
    mixed = MODELS / "syntax-and-analysis"
    mixed = sorted(p for p in mixed.iterdir() if p.is_dir()) if mixed.is_dir() else []
    for case in mixed:
        text = syntax_and_analysis(reference, case)
        if args.update:
            (case / "expected").write_text(text)
        elif not (case / "expected").exists() or (case / "expected").read_text() != text:
            failures.append(f"{case.name}/expected is not what the reference says: {text!r}")
    lost = MODELS / "lost-name"
    lost = sorted(p for p in lost.iterdir() if p.is_dir()) if lost.is_dir() else []
    for case in lost:
        (case / "repaired/b.fpp").write_text((case / "b.fpp").read_text())
        (case / "repaired/fw.fpp").write_text((case / "fw.fpp").read_text())
        try:
            valid = said(reference, "fpp-check", case / "repaired", ["a.fpp", "b.fpp", "fw.fpp"])
        finally:
            (case / "repaired/b.fpp").unlink()
            (case / "repaired/fw.fpp").unlink()
        if valid is not None:
            failures.append(f"{case.name}: the reference refuses the valid model: {valid}")
        error = said(reference, "fpp-syntax", case, ["a.fpp"])
        if error is None:
            failures.append(f"{case.name}: fpp-syntax accepts a.fpp")
            continue
        text = "{}.{}: {}\n".format(*error[1:])
        if args.update:
            (case / "expected").write_text(text)
        elif not (case / "expected").exists() or (case / "expected").read_text() != text:
            failures.append(f"{case.name}/expected is not what the reference says: {text!r}")
    names = MODELS / "completion-insert"
    if names.is_dir():
        valid = said(reference, "fpp-check", names, ["a.fpp", "b.fpp", "fw.fpp"])
        if valid is not None:
            failures.append(f"{names.name}: the reference refuses the model: {valid}")
    if failures:
        sys.exit("\n".join(failures))
    print(f"{len(cases)} cases of edits, {len(independent)} of independent errors, "
          f"{len(mixed)} of syntax and analysis errors and {len(lost)} of a syntax error "
          f"alone are as the reference says")


if __name__ == "__main__":
    main()
