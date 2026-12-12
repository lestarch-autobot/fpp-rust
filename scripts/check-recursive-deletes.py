#!/usr/bin/env python3
"""Fail on a recursive delete that is not guarded.

`rm -rf "$work"` once removed a contributor's checkout: `mktemp` had failed
on a full disk, the variable was empty, and `cd "" && pwd` made it the
current directory. So in every file that git tracks:

  shell (scripts, workflows, package.json)
      `rm -r`, `find -delete`, `find -exec rm`, `git clean` and `rsync
      --delete` occur only in scripts/remove-tree.sh, which refuses a path
      that is empty, the current directory, this repository, or outside a
      directory of temporary files and `target/`. A script that calls it
      has `set -u`. The few deletes of a literal path below a directory
      that a build tool owns are listed in ALLOWED, each with its reason.
  Python
      `shutil.rmtree` and the like occur only in scripts/scratch.py, which
      has the same rules.
  Rust, JavaScript
      `remove_dir_all`, `rmSync` and the like occur only in test code, and
      only as often per file as scripts/recursive-deletes.txt lists: every
      site there was read and removes a directory that the test made below
      the directory of temporary files or `target/`. A new site fails until
      it is read and counted.

usage: check-recursive-deletes.py [--self-test]

`--self-test` plants one delete of each kind and requires that each is
reported, and requires both helpers to refuse the paths they must refuse
and to remove the ones they may.
"""

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SHELL_HELPER = "scripts/remove-tree.sh"
PYTHON_HELPER = "scripts/scratch.py"
LISTED = "scripts/recursive-deletes.txt"

# Inputs of tests, never run: models, expected output, planted workflows
DATA = ("tests/", "conformance/", "reference/")

# (file, line as written): a delete of a literal relative path, and why it
# is left alone
ALLOWED = {
    # yarn runs it in editors/code: the output directory of webpack
    ("editors/code/package.json", '"vscode:prepublish": "rm -rf dist && yarn package",'),
    # in the checkout of the runner: the directory the step unpacks into
    (".github/workflows/intellij.yml", "rm -rf build/plugin-artifact"),
    # the template of JetBrains, as it came; it runs only in a repository
    # made from that template, and its paths are literal
    ("editors/intellij/.github/workflows/template-cleanup.yml", "rm -rf \\"),
}

SHELL = [
    (re.compile(r"(^|[\s;&|(`'\"])rm\s+(-[A-Za-z-]+\s+)*(-[A-Za-z]*[rR][A-Za-z]*|--recursive)\b"), "rm -r"),
    (re.compile(r"\bfind\b.*\s-delete\b"), "find -delete"),
    (re.compile(r"\bfind\b.*-exec(dir)?\s+rm\b"), "find -exec rm"),
    (re.compile(r"\bxargs\b.*\brm\b"), "xargs rm"),
    (re.compile(r"\bgit\s+clean\b"), "git clean"),
    (re.compile(r"\brsync\b.*\s--delete"), "rsync --delete"),
]
PYTHON = [
    (re.compile(r"\brmtree\b"), "rmtree"),
    (re.compile(r"\bremovedirs\b"), "removedirs"),
    (re.compile(r"""["']rm["']\s*,"""), "a process `rm`"),
    (re.compile(r"""(system|run|call|check_call|check_output|Popen)\(\s*f?["'][^"']*\brm\s+-[A-Za-z]*[rR]"""), "a shell `rm -r`"),
    (re.compile(r"""["']git["']\s*,\s*["']clean["']"""), "git clean"),
]
COUNTED = {
    ".rs": [(re.compile(r"\bremove_dir_all\b"), "remove_dir_all")],
    ".js": [(re.compile(r"\b(rmSync|rmdirSync|rimraf)\b|\bfs\.(rm|rmdir)\("), "rmSync")],
}
COUNTED[".ts"] = COUNTED[".tsx"] = COUNTED[".mjs"] = COUNTED[".cjs"] = COUNTED[".js"]
SET_U = re.compile(r"^\s*set\s+-[a-z]*u", re.M)
CALLS_HELPER = re.compile(r"remove-tree\.sh")
TEST_MODULE = re.compile(r"#\[cfg\((all\()?test\b")


def is_shell(path, text):
    return (path.endswith((".sh", ".yml", ".yaml", ".bash")) or path.endswith("package.json")
            or Path(path).name in ("Makefile", "gradlew") or text.startswith("#!/bin/sh")
            or text.startswith("#!/bin/bash") or text.startswith("#!/usr/bin/env bash"))


def is_test_code(path, text, offset):
    """Whether the byte `offset` of the Rust or JavaScript file is test code."""
    parts = Path(path).parts
    name = parts[-1]
    if "tests" in parts or "test" in parts or name in ("tests.rs", "test_support.rs") or name.endswith("_tests.rs"):
        return True
    module = TEST_MODULE.search(text)
    return module is not None and module.start() < offset


def findings(files, listed):
    """The (path, line number, message) of every unguarded delete in
    `files` ({path: text}), with the counts `listed` ({path: count})."""
    found = []
    counts = {}
    for path, text in sorted(files.items()):
        lines = text.split("\n")
        suffix = Path(path).suffix
        if is_shell(path, text):
            if CALLS_HELPER.search(text) and path.endswith((".sh", ".bash")) and not SET_U.search(text) \
                    and path != SHELL_HELPER:
                found.append((path, 1, "calls remove-tree.sh without `set -u`"))
            if path != SHELL_HELPER:
                for number, line in enumerate(lines, 1):
                    if line.lstrip().startswith("#") or (path, line.strip()) in ALLOWED:
                        continue
                    for pattern, name in SHELL:
                        if pattern.search(line):
                            found.append((path, number, f"`{name}`: use {SHELL_HELPER}"))
        elif suffix == ".py" and path not in (PYTHON_HELPER, "scripts/check-recursive-deletes.py"):
            for number, line in enumerate(lines, 1):
                if line.lstrip().startswith("#"):
                    continue
                for pattern, name in PYTHON:
                    if pattern.search(line):
                        found.append((path, number, f"{name}: use remove_tree of {PYTHON_HELPER}"))
        elif suffix in COUNTED:
            for pattern, name in COUNTED[suffix]:
                for match in pattern.finditer(text):
                    number = text.count("\n", 0, match.start()) + 1
                    if lines[number - 1].lstrip().startswith("//"):
                        continue
                    if not is_test_code(path, text, match.start()):
                        found.append((path, number, f"{name} outside test code"))
                    counts[path] = counts.get(path, 0) + 1
    for path in sorted(set(counts) | set(listed)):
        have, want = counts.get(path, 0), listed.get(path, 0)
        if have != want:
            found.append((path, 1, f"{have} recursive deletes, {LISTED} lists {want}: "
                                   "read each site (a directory the test made, below the directory of "
                                   "temporary files or target/), then correct the count"))
    return found


def tracked():
    names = subprocess.run(["git", "ls-files", "-z"], cwd=ROOT, check=True, capture_output=True).stdout
    files = {}
    for name in names.decode().split("\0"):
        if not name or name.startswith(DATA) or name == LISTED:
            continue
        path = ROOT / name
        if path.is_symlink() or not path.is_file():
            continue
        try:
            files[name] = path.read_text()
        except UnicodeDecodeError:
            pass
    return files


def read_listed():
    listed = {}
    for line in (ROOT / LISTED).read_text().splitlines():
        if line and not line.startswith("#"):
            count, path = line.split(maxsplit=1)
            listed[path] = int(count)
    return listed


PLANTS = [
    ("scripts/x.sh", 'set -u\nrm -rf "$work"\n', "rm -r"),
    ("scripts/x.sh", "set -u\nrm -fr $work/..\n", "rm -r"),
    ("scripts/x.sh", "set -u\ncd x && rm -R -- *\n", "rm -r"),
    ("scripts/x.sh", "set -u\nrm --recursive x\n", "rm -r"),
    ("scripts/x.sh", "set -u\ntrap 'rm -rf \"$work\"' EXIT\n", "rm -r"),
    ("scripts/x.sh", "set -u\nfind . -name '*.o' -delete\n", "find -delete"),
    ("scripts/x.sh", "set -u\nfind . -exec rm {} +\n", "find -exec rm"),
    ("scripts/x.sh", "set -u\ngit clean -fdx\n", "git clean"),
    ("scripts/x.sh", "set -u\nrsync -a --delete a/ b/\n", "rsync --delete"),
    ("scripts/x.sh", 'set -e\n"$root/scripts/remove-tree.sh" "$work"\n', "without `set -u`"),
    (".github/workflows/x.yml", "      - run: rm -rf out\n", "rm -r"),
    ("editors/code/package.json", '"clean": "rm -rf out"\n', "rm -r"),
    ("scripts/x.py", "import shutil\nshutil.rmtree(work)\n", "rmtree"),
    ("scripts/x.py", "from shutil import rmtree\n", "rmtree"),
    ("scripts/x.py", 'subprocess.run(["rm", "-rf", work])\n', "a process `rm`"),
    ("scripts/x.py", 'os.system(f"rm -rf {work}")\n', "a shell `rm -r`"),
    ("scripts/x.py", 'subprocess.run(["git", "clean", "-fdx"])\n', "git clean"),
    ("fpp/src/x.rs", "fn f() { std::fs::remove_dir_all(dir).unwrap(); }\n", "outside test code"),
    ("fpp/tests/x.rs", "fn f() { std::fs::remove_dir_all(dir).unwrap(); }\n", "lists 0"),
    ("editors/code/src/x.ts", "fs.rmSync(dir, { recursive: true });\n", "outside test code"),
]


def helper_cases(scratch):
    """(what, path, options, removed) for both helpers, in the directory
    `scratch`: `temporary` there is the directory of temporary files."""
    return [
        ("a directory of temporary files", scratch / "temporary/made", {}, True),
        ("the directory of temporary files itself", scratch / "temporary", {}, False),
        ("a directory elsewhere", scratch / "elsewhere/made", {}, False),
        ("a directory elsewhere, below the one named", scratch / "elsewhere/made", {"below": scratch / "elsewhere"}, True),
        ("the directory named itself", scratch / "elsewhere", {"below": scratch / "elsewhere"}, False),
        ("a path with ..", scratch / "temporary/made/../made", {}, False),
        ("the current directory", scratch / "temporary/current", {}, False),
        ("a directory that holds the current one", scratch / "temporary/current/..", {}, False),
        ("a checkout", scratch / "temporary/checkout", {}, False),
        ("this repository", ROOT, {"below": ROOT.parent}, False),
        ("the scripts of this repository", ROOT / "scripts", {}, False),
    ]


def self_test():
    failures = 0

    def report(passed, what):
        nonlocal failures
        print(f"{'PASSED' if passed else 'FAILED'} {what}")
        failures += 0 if passed else 1

    for path, text, message in PLANTS:
        found = findings({path: text}, {})
        report(any(message in line for _, _, line in found), f"reported: {text.splitlines()[-1].strip()} ({path})")
    clean = {"scripts/x.sh": 'set -eu\n# rm -rf "$work"\n"$root/scripts/remove-tree.sh" "$work"\nrm -f "$log"\n',
             "scripts/x.py": "remove_tree(work)\nform.remove(item)\n",
             "fpp/tests/x.rs": "fn f() { std::fs::remove_dir_all(dir).unwrap(); }\n"}
    report(findings(clean, {"fpp/tests/x.rs": 1}) == [], "guarded deletes are not reported")

    sys.path.insert(0, str(ROOT / "scripts"))
    import scratch as helper
    with tempfile.TemporaryDirectory() as directory:
        scratch = Path(directory).resolve() / "self-test"
        environment = dict(os.environ, TMPDIR=str(scratch / "temporary"))
        saved = tempfile.tempdir
        for what, path, options, removed in helper_cases(scratch):
            for kind in ("shell", "python"):
                if path == ROOT or path == ROOT / "scripts":
                    target = path  # refused before anything is looked at; see the checks
                else:
                    for name in ("temporary/made/file", "temporary/current/file", "elsewhere/made/file",
                                 "temporary/checkout/.git/HEAD"):
                        (scratch / name).parent.mkdir(parents=True, exist_ok=True)
                        (scratch / name).write_text("")
                    target = scratch / path.relative_to(scratch) if ".." not in path.parts else path
                current = scratch / "temporary/current"
                if kind == "shell":
                    arguments = ["--below", str(options["below"])] if options else []
                    status = subprocess.run([ROOT / SHELL_HELPER, *arguments, str(target)], cwd=current,
                                            env=environment, capture_output=True).returncode
                    refused = status == 2
                else:
                    here = os.getcwd()
                    os.chdir(current)
                    tempfile.tempdir = str(scratch / "temporary")
                    try:
                        helper.checked(str(target), **options)
                        refused = False
                    except helper.Refused:
                        refused = True
                    finally:
                        tempfile.tempdir = saved
                        os.chdir(here)
                    if not refused:
                        tempfile.tempdir = str(scratch / "temporary")
                        os.chdir(current)
                        try:
                            helper.remove_tree(str(target), **options)
                        finally:
                            tempfile.tempdir = saved
                            os.chdir(here)
                gone = not Path(os.path.normpath(target)).exists()
                report(refused != removed and gone == removed,
                       f"{kind}: {what} is {'removed' if removed else 'refused'}")
        for kind, run in (
            ("shell", lambda: subprocess.run([ROOT / SHELL_HELPER, ""], cwd=scratch, env=environment,
                                             capture_output=True).returncode == 2),
            ("python", lambda: refuses(helper, "")),
        ):
            report(run() and scratch.exists(), f"{kind}: an empty path is refused")
    return failures


def refuses(helper, path):
    try:
        helper.checked(path)
    except helper.Refused:
        return True
    return False


def main():
    if sys.argv[1:] == ["--self-test"]:
        failures = self_test()
        if failures:
            sys.exit(f"{failures} checks of the self-test failed")
        return
    if sys.argv[1:]:
        sys.exit(__doc__)
    found = findings(tracked(), read_listed())
    for path, number, message in found:
        print(f"{path}:{number}: {message}")
    if found:
        sys.exit(f"{len(found)} unguarded recursive deletes")
    print("no unguarded recursive delete")


if __name__ == "__main__":
    main()
