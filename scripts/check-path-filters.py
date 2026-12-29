#!/usr/bin/env python3
"""The path filters of the workflows start them for the files they use.

A workflow with `paths:` under `pull_request` runs only for a pull request
that touches a matching file. Two things make such a filter a gap, and each
fails this check:

  1. a pattern that matches no tracked file (a misspelt directory: the
     workflow then never starts for what the pattern was written for);
  2. a tracked file that the jobs of the workflow name (`scripts/...`,
     `tests/...`, `conformance/...`, `editors/...`, `docs/...`, a crate, a
     composite action, and what the scripts and actions so named name in
     turn) and that no pattern matches: a change of it alone is not tested
     by the workflow that uses it.

Comments are not read. `push` filters must equal the `pull_request` ones.
What is not found: a file that a step reaches without naming its path
(a glob built at run time, a build tool that reads the tree).

usage: scripts/check-path-filters.py [--self-test] [ROOT]
"""

import pathlib
import re
import subprocess
import sys
import tempfile

REF = re.compile(
    r"(?<![\w/.-])((?:scripts|tests|conformance|editors|\.github/actions|fpp_[a-z_]+|docs)/[\w./-]*[\w-])"
)


def match(pattern, path):
    rx = re.escape(pattern).replace(r"\*\*", "\0").replace(r"\*", "[^/]*").replace("\0", ".*")
    return re.fullmatch(rx, path) is not None


def starts(patterns, path):
    """Whether a change of the path alone starts a workflow with the patterns."""
    ok = False
    for pattern in patterns:
        if pattern.startswith("!"):
            ok = ok and not match(pattern[1:], path)
        elif match(pattern, path):
            ok = True
    return ok


def code(text):
    """The text without its comments (`#` at the start of a line or after a space)."""
    return "\n".join(re.sub(r"(^|\s)#.*", "", line) for line in text.splitlines())


def filters(text):
    """{event: [pattern]} of the `paths:` under `on:` of a workflow."""
    found = {}
    event = None
    inside = False
    in_paths = False
    for line in code(text).splitlines():
        if not line.strip():
            continue
        indent = len(line) - len(line.lstrip())
        if indent == 0:
            inside = line.startswith(("on:", '"on":', "'on':"))
            continue
        if not inside:
            continue
        if indent == 2:
            event = line.strip().rstrip(":")
            in_paths = False
        elif indent == 4:
            in_paths = line.strip() == "paths:"
            if in_paths:
                found[event] = []
            elif line.strip().startswith("paths:"):
                found[event] = [p.strip().strip("\"'") for p in line.split(":", 1)[1].strip(" []").split(",")]
        elif in_paths and line.strip().startswith("- "):
            found[event].append(line.strip()[2:].strip().strip("\"'"))
    return found


def named(root, text, seen):
    """The paths a text names, and those the scripts and actions among them name."""
    for ref in REF.findall(code(text)):
        ref = ref.rstrip("/.")
        if ref in seen:
            continue
        seen.add(ref)
        for candidate in (ref, ref + "/action.yml"):
            path = root / candidate
            if path.is_file() and candidate.endswith((".sh", ".py", ".yml")):
                try:
                    named(root, path.read_text(), seen)
                except UnicodeDecodeError:
                    pass
    return seen


def check(root):
    tracked = subprocess.run(
        ["git", "ls-files"], cwd=root, capture_output=True, text=True, check=True
    ).stdout.splitlines()
    problems = []
    for workflow in sorted((root / ".github" / "workflows").glob("*.yml")):
        text = workflow.read_text()
        found = filters(text)
        if "pull_request" not in found:
            continue
        patterns = found["pull_request"]
        if "push" in found and found["push"] != patterns:
            problems.append(f"{workflow.name}: the paths of push and of pull_request differ")
        for pattern in patterns:
            if not any(match(pattern.lstrip("!"), path) for path in tracked):
                problems.append(f"{workflow.name}: the pattern {pattern} matches no tracked file")
        jobs = text[text.find("\njobs:") :]
        for ref in sorted(named(root, jobs, set())):
            files = [t for t in tracked if t == ref or t.startswith(ref + "/")]
            missed = [t for t in files if not starts(patterns, t)]
            if missed:
                problems.append(
                    f"{workflow.name}: uses {ref} ({len(files)} files), "
                    f"{len(missed)} do not start it, e.g. {missed[0]}"
                )
    return problems


# ----------------------------------------------------------- the self-test

WORKFLOW = """name: W
on:
  push:
    branches: [ main ]
    paths:
%(paths)s
  pull_request:
    paths:
%(paths)s
jobs:
  a:
    steps:
      # docs/unused.md is named by a comment only
      - run: scripts/a.sh
"""

CASES = [
    # (name, patterns, problems expected)
    ("the files it uses", ["scripts/a.sh", "scripts/b.py", "editors/syntaxes/**"], []),
    ("a misspelt directory", ["scripts/**", "editors/syntax/**"], ["editors/syntax/** matches no tracked file", "uses editors/syntaxes"]),
    ("a script left out", ["scripts/b.py", "editors/**"], ["uses scripts/a.sh"]),
    ("what a script names in turn", ["scripts/a.sh", "editors/**"], ["uses scripts/b.py"]),
    ("a negation", ["scripts/**", "editors/**", "!scripts/b.py"], ["uses scripts/b.py"]),
]


def self_test():
    failures = 0
    for name, patterns, expected in CASES:
        with tempfile.TemporaryDirectory() as scratch:
            root = pathlib.Path(scratch)
            for path, text in (
                ("scripts/a.sh", "python3 scripts/b.py\n"),
                ("scripts/b.py", "open('editors/syntaxes/x.json')\n"),
                ("editors/syntaxes/x.json", "{}\n"),
                ("docs/unused.md", "\n"),
                (".github/workflows/w.yml", WORKFLOW % {"paths": "\n".join(f'      - "{p}"' for p in patterns)}),
            ):
                (root / path).parent.mkdir(parents=True, exist_ok=True)
                (root / path).write_text(text)
            subprocess.run(["git", "init", "-q"], cwd=root, check=True)
            subprocess.run(["git", "add", "-A"], cwd=root, check=True)
            problems = check(root)
            if len(problems) != len(expected) or any(
                not any(e in p for p in problems) for e in expected
            ):
                print(f"FAILED {name}: {problems}")
                failures += 1
    with tempfile.TemporaryDirectory() as scratch:
        root = pathlib.Path(scratch)
        (root / ".github/workflows").mkdir(parents=True)
        (root / "a").write_text("")
        (root / ".github/workflows/w.yml").write_text(
            "on:\n  push:\n    paths:\n      - a\n  pull_request:\n    paths:\n      - a\n      - .github/**\njobs:\n"
        )
        subprocess.run(["git", "init", "-q"], cwd=root, check=True)
        subprocess.run(["git", "add", "-A"], cwd=root, check=True)
        if not any("differ" in p for p in check(root)):
            print("FAILED push and pull_request that differ: accepted")
            failures += 1
    print(f"{len(CASES) + 1} cases, {failures} failed")
    return 1 if failures else 0


def main():
    arguments = sys.argv[1:]
    if "--self-test" in arguments:
        return self_test()
    root = pathlib.Path(arguments[0] if arguments else pathlib.Path(__file__).resolve().parent.parent)
    problems = check(root)
    for problem in problems:
        print(problem, file=sys.stderr)
    print(f"# {len(problems)} gaps")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
