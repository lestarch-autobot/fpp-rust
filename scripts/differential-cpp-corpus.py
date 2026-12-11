#!/usr/bin/env python3
"""Run fpp-to-cpp of the reference and of fpp-rust on every .fpp file below
the given directories and compare standard output, standard error, the exit
status and the generated files, byte for byte.

usage: scripts/differential-cpp-corpus.py [--imports | --per-directory]
           [--exclude PREFIX] ... [--known FILE] [--jobs N] <directory> ...

Each file is translated on its own, from its own directory, with
`-d <scratch> -p <directory of the file>`. With --imports, all other files
of the corpus are imported (`-i`). With --per-directory, which is what a
model that is spread over many files needs (F Prime), the files of one
directory are translated together, from the corpus directory, importing the
files of all other directories. --exclude leaves out the files below a path
relative to the corpus directory.

--known names a file that lists the cases known to differ, relative to the
repository. The cases that differ must then be exactly those: a new
difference fails, and so does a listed case that no longer differs.

A file for which fpp-rust reports "not implemented yet" is counted as
skipped. Exit status: 0 if no file differs, 1 otherwise.

Environment: FPP_REFERENCE_BIN, FPP_RUST_BIN as in differential.sh.
"""

import argparse
import concurrent.futures
import filecmp
import os
import subprocess
import sys
import tempfile
from pathlib import Path

from scratch import remove_tree

ROOT = Path(__file__).resolve().parent.parent
REFERENCE_BIN = Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target/reference/bin"))
RUST_BIN = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target/release"))
TOOL = "fpp-to-cpp"


class Case:
    """One run of the tool: the files to translate, the files to import and
    the directory to run in, which is also the path prefix (`-p`)."""

    def __init__(self, name, cwd, inputs, imports):
        self.name = name
        self.cwd = cwd
        self.inputs = inputs
        self.imports = imports


def run(bin_dir, out_dir, case):
    """Run the tool; return (status, stdout, stderr)."""
    command = [str(bin_dir / TOOL), "-d", str(out_dir), "-p", str(case.cwd)]
    if case.imports:
        command += ["-i", ",".join(str(f) for f in case.imports)]
    command += [os.path.relpath(f, case.cwd) for f in case.inputs]
    # JDK_JAVA_OPTIONS makes the JVM of the reference print to standard error
    env = {k: v for k, v in os.environ.items() if k != "JDK_JAVA_OPTIONS"}
    result = subprocess.run(command, cwd=case.cwd, env=env, capture_output=True)
    return result.returncode, result.stdout, result.stderr


def same_files(left, right):
    """Whether two directories hold the same files with the same content."""
    names = sorted(p.name for p in left.iterdir())
    if names != sorted(p.name for p in right.iterdir()):
        return False
    if any((left / name).is_dir() for name in names):
        return False
    _, mismatch, errors = filecmp.cmpfiles(left, right, names, shallow=False)
    return not mismatch and not errors


def compare(case, scratch):
    """Return "same", "skipped" or a description of the difference."""
    with tempfile.TemporaryDirectory(dir=scratch) as work:
        # Both runs write to the same path, so that it cannot show up as a
        # difference in the output.
        out_dir = Path(work) / "out"
        reference_dir = Path(work) / "reference"
        out_dir.mkdir()
        reference = run(REFERENCE_BIN, out_dir, case)
        out_dir.rename(reference_dir)
        out_dir.mkdir()
        rust = run(RUST_BIN, out_dir, case)
        if b"is not implemented yet in fpp-rust" in rust[2]:
            return "skipped"
        # A difference on a model that the reference rejects is a difference
        # in the analysis, not in the generator
        suffix = " (the reference reports an error)" if reference[0] != 0 else ""
        for index, what in enumerate(("exit status", "standard output", "standard error")):
            if reference[index] != rust[index]:
                return f"{what} differs{suffix}"
        if not same_files(reference_dir, out_dir):
            return f"generated files differ{suffix}"
        return "same"


def corpus(directory, excludes):
    """The .fpp files below a directory, without the excluded ones."""
    directory = directory.resolve()
    excluded = [directory / e for e in excludes]
    files = sorted(directory.rglob("*.fpp"))
    return [f for f in files if not any(e in f.parents for e in excluded)]


def cases_of(directory, args):
    """The runs of the tool for one corpus directory."""
    files = corpus(directory, args.exclude)
    if args.per_directory:
        root = directory.resolve()
        return [
            Case(
                str(d),
                root,
                [f for f in files if f.parent == d],
                [f for f in files if f.parent != d],
            )
            for d in sorted({f.parent for f in files})
        ]
    return [
        Case(str(f), f.parent, [f], [g for g in files if g != f] if args.imports else [])
        for f in files
    ]


def relative(name):
    """The name of a case as --known lists it."""
    return os.path.relpath(name, ROOT)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--imports", action="store_true")
    mode.add_argument("--per-directory", action="store_true")
    parser.add_argument("--exclude", action="append", default=[], metavar="PREFIX")
    parser.add_argument("--known", type=Path, metavar="FILE")
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    parser.add_argument("directories", nargs="+", type=Path)
    args = parser.parse_args()
    for bin_dir in (REFERENCE_BIN, RUST_BIN):
        if not (bin_dir / TOOL).exists():
            sys.exit(f"error: {bin_dir / TOOL} does not exist (see AGENTS.md)")

    cases = [case for d in args.directories for case in cases_of(d, args)]
    if not cases:
        sys.exit("error: no .fpp file found")
    scratch = ROOT / "target/differential-corpus"
    remove_tree(scratch, ignore_errors=True)
    scratch.mkdir(parents=True)

    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        results = list(pool.map(lambda case: compare(case, scratch), cases))
    differing = set()
    for case, result in zip(cases, results):
        if result not in ("same", "skipped"):
            differing.add(relative(case.name))
            print(f"{case.name}: {result}")
    print(
        f"{len(cases)} cases: {results.count('same')} identical, "
        f"{len(differing)} different, {results.count('skipped')} skipped (not implemented)"
    )
    if args.known is None:
        sys.exit(1 if differing else 0)
    lines = args.known.read_text().splitlines()
    known = {line for line in lines if line and not line.startswith("#")}
    for name in sorted(differing - known):
        print(f"error: {name} differs and is not in {args.known}")
    for name in sorted(known - differing):
        print(f"error: {name} is in {args.known} and does not differ: remove it")
    sys.exit(0 if differing == known else 1)


if __name__ == "__main__":
    main()
