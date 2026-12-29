#!/usr/bin/env python3
"""One error, one report: `fpp-query` and the Python bindings against Scala.

usage: reported-errors.py [--update] [--scala] [--python] [--jobs N] [NAME ...]

The models: the `used` rows of
`fpp_lsp_server/tests/models/planted/cases.tsv` (a planted file with one
error and a file of users) and `tests/reported-errors/extra/*.case`, of
which `more-*` are texts where a tool that reads on finds more errors than
the reference reports. What the reference says
of each is in `tests/reported-errors/expected.tsv`, written by `--update`
from `fpp-check` and `fpp-syntax -e` of the reference tools
(`scripts/fetch-reference.sh`) and from nothing else: the file, line and
column of the error, its message and the number of errors printed (one,
but for the invalid tokens of a file, which the lexer of the reference
reports all), or nothing when the tool accepts the model.

Checked for every model (`fpp_core::ReportedErrors` decides the set):

  query   `fpp-query --json` fails when `fpp-syntax -e` does (both read
          the included files), and its standard error has then the error
          of `fpp-syntax -e`, at its place
  py      (`--python`: needs the package `fpp`) `fpp.analyze` has the error
          of `fpp-check` and no other; `display` is at its line and
          column
  pyp     (`--python`) `fpp.parse` raises or reports the error of
          `fpp-syntax -e` (it reads the included files, as `-i` does)
  scala   (`--scala`: needs the reference tools) `expected.tsv` is what the
          reference prints now

`fpp-query` draws the text at the token. Where the reference has another
place (it counts an error after the end of a line as column 0 of the next),
a note of the error says the place of the reference; `display` of the
bindings has it.

`fpp_python/tests/test_reported_errors.py` runs `py` and `pyp` from the same
file.
"""
import argparse
import concurrent.futures
import importlib
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
DATA = ROOT / "tests/reported-errors"
EXPECTED = DATA / "expected.tsv"
CASES = ROOT / "fpp_lsp_server/tests/models/planted/cases.tsv"
PLANTED = "zz-planted.fpp"
USERS = "zz-users.fpp"
FILES = [PLANTED, USERS]
ANSI = re.compile(r"\x1b\[[0-9;]*m")


def unescape(text):
    out = []
    i = 0
    while i < len(text):
        if text[i] == "\\" and i + 1 < len(text):
            out.append({"n": "\n", "t": "\t", "\\": "\\"}.get(text[i + 1], text[i + 1]))
            i += 2
        else:
            out.append(text[i])
            i += 1
    return "".join(out)


def cases():
    """(name, model, users) of every model, in the order of `expected.tsv`."""
    found = []
    with open(CASES, encoding="utf-8") as rows:
        for number, row in enumerate(rows):
            row = row.rstrip("\n").split("\t")
            if row[0] != "used":
                continue
            row += [""] * (12 - len(row))
            model = (ROOT / row[2]).read_text(encoding="utf-8")
            if row[10]:
                model = "%s\n%s\n}\n" % (row[10], model.rstrip("\n"))
            found.append(("u%04d" % number, model, unescape(row[5])))
    for path in sorted((DATA / "extra").glob("*.case")):
        case = json.loads(path.read_text(encoding="utf-8"))
        found.append(("x-" + path.stem, case["model"], case["users"]))
    return found


def write_model(directory, case):
    _, model, users = case
    for name, text in ((PLANTED, model), (USERS, users)):
        with open(os.path.join(directory, name), "w", encoding="utf-8", newline="") as out:
            out.write(text)


def scala(tool, directory, *options):
    """What the reference tool reports: `` or
    `file\\tline\\tcolumn\\tmessage\\terrors`, the place and the message
    of its first error and how many it prints (the lexer of the reference
    reports every invalid token of a file). The directory of the model is
    `$PWD` in a message."""
    env = dict(os.environ, LC_ALL="C.UTF-8")
    env.pop("JDK_JAVA_OPTIONS", None)
    done = subprocess.run([str(ROOT / "target/reference/bin" / tool), *options, *FILES],
                          cwd=directory,
                          capture_output=True, env=env, timeout=600)
    if done.returncode == 0:
        return ""
    lines = done.stderr.decode("utf-8", "replace").split("\n")
    place = ("", "", "")
    for line in lines:
        match = re.fullmatch(r"(.*):(\d+)\.(\d+)", line.strip())
        if match:
            place = (pathlib.Path(match[1]).name, match[2], match[3])
            break
    message = next((line[7:] for line in lines if line.startswith("error: ")), None)
    if message is None:
        # No error of the tool: the JVM died, and the first line says how.
        # Anything else is a run that told nothing (an option the tool does
        # not have), which must not be written down as what it reports
        if not lines[0].startswith("Exception in thread "):
            raise SystemExit("%s %s: status %d and no error: %r"
                             % (tool, " ".join(options), done.returncode, lines[:3]))
        message = "!" + lines[0]
    count = sum(1 for line in lines if line.startswith("error: invalid token: ")) or 1
    message = message.replace(os.path.realpath(directory), "$PWD").replace("\t", "\\t")
    return "\t".join((*place, message, str(count)))


def reference(case):
    with tempfile.TemporaryDirectory() as directory:
        write_model(directory, case)
        directory = os.path.realpath(directory)
        return (case[0], scala("fpp-check", directory),
                scala("fpp-syntax", directory),
                scala("fpp-syntax", directory, "-e"))


def read_expected():
    expected = {}
    for line in EXPECTED.read_text(encoding="utf-8").split("\n"):
        if line and not line.startswith("#"):
            name, *cells = line.split("\t|\t")
            expected[name] = tuple(parse(cell) for cell in cells)
    return expected


def parse(cell):
    """`None` when the tool accepts; else (file, line, column, message,
    errors), the place `None` where the reference prints none."""
    if cell == "-":
        return None
    file, line, column, message, errors = cell.split("\t")
    message = message.replace("\\t", "\t")
    if not file:
        return (None, None, None, message, int(errors))
    return (file, int(line), int(column), message, int(errors))


def at_place(text, want):
    """Whether `text` names the place of `want`."""
    file, line, column = want[:3]
    if file is None:
        return True
    return re.search(re.escape(file) + r":%d:%d\b" % (line, column), text) is not None


def of_the_parse(name, expected):
    """What a tool that parses the files and reads their included files
    reports, as a list of the answers allowed. No tool of the reference does
    exactly that: `fpp-syntax` does not open an included file, and
    `fpp-syntax -e` also expands templates and enters the symbols. So: the
    error of `fpp-syntax` where it has one; else nothing, or the error of
    `fpp-syntax -e`; and in the models `x-include-*`, whose error is that of
    an included file, the error of `fpp-syntax -e` only."""
    _, syntax, expand = expected
    if syntax is not None:
        return [syntax]
    if name.startswith("x-include-"):
        if expand is None:
            raise SystemExit("%s: fpp-syntax -e reports no error" % name)
        return [expand]
    return [None, expand] if expand is not None else [None]


def is_crash(want):
    """The reference died with no error of its own: nothing to compare."""
    return want is not None and want[3].startswith("!")


def check_query(case, expected, query):
    with tempfile.TemporaryDirectory() as directory:
        write_model(directory, case)
        done = subprocess.run([query, "--json", *FILES], cwd=directory, capture_output=True,
                              timeout=600)
    allowed = of_the_parse(case[0], expected)
    if any(is_crash(want) for want in allowed):
        return None
    text = ANSI.sub("", done.stderr.decode("utf-8", "replace"))
    if "panicked" in text:
        return "panic: " + text[-300:]
    errors = len(re.findall(r"^\s*--> ", text, re.M))
    first = text.split("\n\n")[0]
    for want in allowed:
        if want is None:
            if done.returncode == 0:
                return None
        elif done.returncode != 0:
            message = want[3].replace("$PWD", os.path.realpath(directory))
            if errors == want[4] and message in first and at_place(first, want):
                return None
    return "status %d, %d errors %r, the reference reports %r" % (
        done.returncode, errors, text[:400], allowed)


def check_python(case, expected, fpp):
    """The failures of `py` and `pyp`, as (cell, text)."""
    failures = []
    check = expected[0]
    allowed = of_the_parse(case[0], expected)
    with tempfile.TemporaryDirectory() as directory:
        directory = os.path.realpath(directory)
        write_model(directory, case)
        paths = [os.path.join(directory, name) for name in FILES]
        if check is not None and not is_crash(check):
            model = fpp.analyze(paths)
            errors = [d for d in model.diagnostics if d.level is fpp.DiagnosticLevel.Error]
            shown = [d.display for d in errors]
            message = check[3].replace("$PWD", directory)
            if not (model.has_errors and len(errors) == check[4]
                    and errors[0].message == message and at_place(shown[0], check)):
                failures.append(("py", "%r, the reference reports %r" % (shown[:4], check)))
        if not any(is_crash(want) for want in allowed):
            try:
                tree = fpp.parse(paths)
                shown = [d.display for d in getattr(tree, "diagnostics", [])
                         if d.level is fpp.DiagnosticLevel.Error]
            except Exception as error:  # pylint: disable=broad-except
                shown = [str(error)]
            fine = any((not shown) if want is None else (
                len(shown) == want[4]
                and want[3].replace("$PWD", directory) in shown[0]
                and at_place(shown[0], want)) for want in allowed)
            if not fine:
                failures.append(("pyp", "%r, the reference reports %r" % (shown[:4], allowed)))
    return failures


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--update", action="store_true")
    parser.add_argument("--scala", action="store_true")
    parser.add_argument("--python", action="store_true")
    parser.add_argument("--jobs", type=int, default=os.cpu_count() or 2)
    parser.add_argument("--query", default=str(ROOT / "target/release/fpp-query"))
    parser.add_argument("names", nargs="*")
    args = parser.parse_args()
    every = cases()
    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        if args.update or args.scala:
            subprocess.run([str(ROOT / "scripts/check-reference-jdk.sh")], check=True)
            lines = ["\t|\t".join((name, *(cell or "-" for cell in cells)))
                     for name, *cells in pool.map(reference, every)]
            text = ("# name | fpp-check | fpp-syntax | fpp-syntax -e of the reference: file,"
                    " line, column, message, errors printed (- when accepted)\n"
                    + "\n".join(lines) + "\n")
            if args.update:
                EXPECTED.write_text(text, encoding="utf-8")
                print("wrote %d models to %s" % (len(lines), EXPECTED.relative_to(ROOT)))
                return 0
            if text != EXPECTED.read_text(encoding="utf-8"):
                print("FAIL scala: expected.tsv is not what the reference prints (--update)")
                return 1
        expected = read_expected()
        if [name for name, _, _ in every] != list(expected):
            print("FAIL: expected.tsv does not list the models (--update)")
            return 1
        chosen = [case for case in every if not args.names or case[0] in args.names]
        failed = 0
        results = pool.map(lambda case: check_query(case, expected[case[0]], args.query), chosen)
        for case, failure in zip(chosen, results):
            if failure:
                failed += 1
                print("FAIL query %s: %s" % (case[0], failure))
        cells = "query"
        if args.python:
            fpp = importlib.import_module("fpp")
            cells += ", py, pyp"
            for case in chosen:
                for cell, failure in check_python(case, expected[case[0]], fpp):
                    failed += 1
                    print("FAIL %s %s: %s" % (cell, case[0], failure))
    with_error = sum(1 for case in chosen if expected[case[0]][0] is not None)
    print("%d models (%d with an error of fpp-check), cells %s: %d failed"
          % (len(chosen), with_error, cells, failed))
    if not chosen or with_error == 0 and not args.names:
        print("FAIL: nothing was compared")
        return 1
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
