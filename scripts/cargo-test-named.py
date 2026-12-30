#!/usr/bin/env python3
"""Run a `cargo test` command and fail unless the tests it is for have passed.

`cargo test <filter>` ends with status 0 when the filter matches no test
("0 passed"): a renamed or deleted test turns its step of CI into nothing,
without a word. This wrapper runs the command, shows its output, and then
requires, from the lines libtest printed:

  --expect NAME    a test whose name is NAME, or ends with `::NAME`, has the
                   result `ok` (not `ignored`, not `FAILED`); repeatable
  --min-passed N   the runs of the command passed N tests at least in total

One of the two is required. The status of the command is kept when it fails.

usage: scripts/cargo-test-named.py --expect NAME ... [--min-passed N] -- cargo test ...
       scripts/cargo-test-named.py --lint        every `cargo test` of the workflows goes through this script
       scripts/cargo-test-named.py --self-test   the checks above refuse planted outputs and workflows
"""

import argparse
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
ME = "scripts/cargo-test-named.py"

# `test path::name ... ` starts the record of a test; with one thread and
# --nocapture the output of the test comes between it and the result.
START = re.compile(r"^test (\S+)(?: - should panic)? \.\.\. ", re.MULTILINE)
SUMMARY = re.compile(r"^test result: \S+ (\d+) passed; (\d+) failed;", re.MULTILINE)


def results(output):
    """The result of every test of a libtest output: {name: text}."""
    found = {}
    starts = list(START.finditer(output))
    for index, match in enumerate(starts):
        end = starts[index + 1].start() if index + 1 < len(starts) else len(output)
        summary = output.find("\ntest result:", match.end(), end)
        text = output[match.end() : summary if summary != -1 else end].rstrip()
        lines = text.splitlines()
        # The result is the rest of the line of the test, or, where the test
        # wrote something first, the last line before the next test. What
        # another process writes after the result (a test that runs cargo)
        # is not the result
        if lines and lines[0] in ("ok", "FAILED", "ignored"):
            result = lines[0]
        else:
            result = "ok" if text.endswith("ok") else lines[-1] if lines else "nothing"
        found.setdefault(match.group(1), []).append(result)
    return found


def problems(output, expect, min_passed):
    """What the output lacks of the tests asked for."""
    found = results(output)
    lacking = []
    for name in expect:
        matching = {n: r for n, r in found.items() if n == name or n.endswith("::" + name)}
        if not matching:
            lacking.append(f"no test named {name} ran")
        for full, outcomes in matching.items():
            for outcome in outcomes:
                if outcome != "ok":
                    lacking.append(f"test {full}: {outcome[-60:]}, not ok")
    passed = sum(int(m.group(1)) for m in SUMMARY.finditer(output))
    if min_passed is not None and passed < min_passed:
        lacking.append(f"{passed} tests passed, {min_passed} required")
    return lacking


def run(command, expect, min_passed):
    process = subprocess.Popen(
        command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace"
    )
    lines = []
    for line in process.stdout:
        sys.stdout.write(line)
        sys.stdout.flush()
        lines.append(line)
    status = process.wait()
    if status != 0:
        return status
    lacking = problems("".join(lines), expect, min_passed)
    for line in lacking:
        print(f"error: {ME}: {line}", file=sys.stderr)
    return 1 if lacking else 0


# ---------------------------------------------------------------- the lint

def lint(directory):
    """The `cargo test` commands of the workflows that can pass without a test."""
    bad = []
    for path in sorted(directory.glob("*.yml")):
        # A continued line is one command, at the number of its first line
        text = re.sub(r"(?:\\\n[^\n]*)+", lambda m: m.group().replace("\\\n", " ") + "\n" * m.group().count("\n"), path.read_text())
        for number, line in enumerate(text.splitlines(), 1):
            code = line.split(" #")[0]
            if line.lstrip().startswith("#") or not re.search(r"\bcargo\s+test\b", code):
                continue
            if "--no-run" in code:
                continue
            wrapped = re.search(
                re.escape(ME) + r"\s.*(--expect|--min-passed)\s.*--\s+cargo\s+test\b", code
            )
            if not wrapped:
                bad.append(f"{path.name}:{number}: `cargo test` not through {ME}")
    return bad


# ----------------------------------------------------------- the self-test

PLANTED = [
    # (name of the case, output, --expect, --min-passed, refused)
    ("one test passed", "running 1 test\ntest a::b ... ok\n\ntest result: ok. 1 passed; 0 failed;\n", ["b"], None, False),
    ("the full name", "test a::b ... ok\ntest result: ok. 1 passed; 0 failed;\n", ["a::b"], None, False),
    ("a filter that matches nothing", "running 0 tests\n\ntest result: ok. 0 passed; 0 failed; 0 ignored; 0 measured; 9 filtered out;\n", ["b"], None, True),
    ("a misspelt name", "test a::b ... ok\ntest result: ok. 1 passed; 0 failed;\n", ["c"], None, True),
    ("the end of another name", "test a::not_b ... ok\ntest result: ok. 1 passed; 0 failed;\n", ["b"], None, True),
    ("an ignored test", "test a::b ... ignored\ntest result: ok. 0 passed; 0 failed; 1 ignored;\n", ["b"], None, True),
    ("a failed test", "test a::b ... FAILED\ntest result: FAILED. 0 passed; 1 failed;\n", ["b"], None, True),
    ("output before the result", "test a::b ... some output\nmore\nok\n\ntest result: ok. 1 passed; 0 failed;\n", ["b"], None, False),
    ("output that ends in ok, then a failure", "test a::b ... look\nFAILED\n\ntest result: FAILED. 0 passed; 1 failed;\n", ["b"], None, True),
    ("output of another process after the result", "test a::b ... ok\n   Compiling syn v2.0.119\ntest a::c ... ok\n\ntest result: ok. 2 passed; 0 failed;\n", ["b"], None, False),
    ("output of another process after a failure", "test a::b ... FAILED\nlook\nok\ntest a::c ... ok\n\ntest result: FAILED. 1 passed; 1 failed;\n", ["b"], None, True),
    ("one of two names", "test a::b ... ok\ntest result: ok. 1 passed; 0 failed;\n", ["b", "c"], None, True),
    ("no test at all", "running 0 tests\n\ntest result: ok. 0 passed; 0 failed;\n", [], 1, True),
    ("fewer tests than required", "test a ... ok\ntest result: ok. 1 passed; 0 failed;\n", [], 2, True),
    ("two binaries add up", "test a ... ok\ntest result: ok. 1 passed; 0 failed;\ntest b ... ok\ntest result: ok. 1 passed; 0 failed;\n", [], 2, False),
]

WORKFLOWS = [
    ("run: cargo test --release -p x --bins some_name -- --ignored --exact\n", True),
    ("run: cargo test -p x --test nesting\n", True),
    ("run: |\n  cargo test \\\n    -p x name\n", True),
    ("run: echo --expect -- && cargo test -p x name\n", True),
    (f"run: {ME} -- cargo test -p x name\n", True),
    (f"run: {ME} --expect some_name -- cargo test -p x --bins some_name -- --exact\n", False),
    (f"run: {ME} --min-passed 3 -- cargo test -p x --test nesting 2>&1 | tee log\n", False),
    ("run: cargo test --release -p x --bins --no-run\n", False),
    ("# run: cargo test -p x name\n", False),
]


def self_test():
    failures = 0
    for name, output, expect, min_passed, refused in PLANTED:
        if bool(problems(output, expect, min_passed)) != refused:
            print(f"FAILED {name}: {'accepted' if refused else 'refused'}")
            failures += 1
    # The whole path once: a command that prints, its status and ours
    for output, expect, status in (
        (PLANTED[0][1], ["b"], 0),
        (PLANTED[2][1], ["b"], 1),
    ):
        command = [sys.executable, __file__, "--expect", *expect, "--",
                   sys.executable, "-c", f"print({output!r})"]
        got = subprocess.run(command, capture_output=True).returncode
        if got != status:
            print(f"FAILED the command for {expect}: status {got}, expected {status}")
            failures += 1
    command = [sys.executable, __file__, "--expect", "b", "--", sys.executable, "-c", "raise SystemExit(7)"]
    if subprocess.run(command, capture_output=True).returncode != 7:
        print("FAILED the status of a failing command is not kept")
        failures += 1
    with tempfile.TemporaryDirectory() as scratch:
        for index, (text, refused) in enumerate(WORKFLOWS):
            for old in pathlib.Path(scratch).glob("*.yml"):
                old.unlink()
            (pathlib.Path(scratch) / f"w{index}.yml").write_text(text)
            if bool(lint(pathlib.Path(scratch))) != refused:
                print(f"FAILED workflow {text!r}: {'accepted' if refused else 'refused'}")
                failures += 1
    print(f"{len(PLANTED) + 3 + len(WORKFLOWS)} cases, {failures} failed")
    return 1 if failures else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--expect", action="append", default=[], metavar="NAME")
    parser.add_argument("--min-passed", type=int, metavar="N")
    parser.add_argument("--lint", action="store_true")
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("command", nargs=argparse.REMAINDER)
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    if args.lint:
        bad = lint(ROOT / ".github" / "workflows")
        for line in bad:
            print(line, file=sys.stderr)
        return 1 if bad else 0
    command = args.command[1:] if args.command[:1] == ["--"] else args.command
    if not command or (not args.expect and args.min_passed is None):
        parser.error("a command and --expect or --min-passed are required")
    return run(command, args.expect, args.min_passed)


if __name__ == "__main__":
    sys.exit(main())
