#!/usr/bin/env python3
"""Run fpp-to-cpp of the reference and of fpp-rust on every .fpp file below
the given directories and compare standard output, standard error, the exit
status and the generated files, byte for byte.

usage: scripts/differential-cpp-corpus.py [--imports] [--jobs N] <directory> ...

Each file is translated on its own, from its own directory, with
`-d <scratch> -p <directory of the file>`. With --imports, all other files
of the corpus are imported (`-i`), which is what a model that is spread
over many files needs (F Prime).

A file for which fpp-rust reports "not implemented yet" is counted as
skipped. Exit status: 0 if no file differs, 1 otherwise.

Environment: FPP_REFERENCE_BIN, FPP_RUST_BIN as in differential.sh.
"""

import argparse
import concurrent.futures
import filecmp
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REFERENCE_BIN = Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target/reference/bin"))
RUST_BIN = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target/release"))
TOOL = "fpp-to-cpp"


def run(bin_dir, out_dir, fpp_file, imports):
    """Run the tool; return (status, stdout, stderr)."""
    command = [str(bin_dir / TOOL), "-d", str(out_dir), "-p", str(fpp_file.parent)]
    if imports:
        command += ["-i", ",".join(str(f) for f in imports)]
    command.append(fpp_file.name)
    result = subprocess.run(command, cwd=fpp_file.parent, capture_output=True)
    return result.returncode, result.stdout, result.stderr


def same_files(left, right):
    """Whether two directories hold the same files with the same content."""
    names = sorted(p.name for p in left.iterdir())
    if names != sorted(p.name for p in right.iterdir()):
        return False
    _, mismatch, errors = filecmp.cmpfiles(left, right, names, shallow=False)
    return not mismatch and not errors


def compare(fpp_file, imports, scratch):
    """Return "same", "skipped" or a description of the difference."""
    with tempfile.TemporaryDirectory(dir=scratch) as work:
        # Both runs write to the same path, so that it cannot show up as a
        # difference in the output.
        out_dir = Path(work) / "out"
        reference_dir = Path(work) / "reference"
        out_dir.mkdir()
        reference = run(REFERENCE_BIN, out_dir, fpp_file, imports)
        out_dir.rename(reference_dir)
        out_dir.mkdir()
        rust = run(RUST_BIN, out_dir, fpp_file, imports)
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


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--imports", action="store_true")
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    parser.add_argument("directories", nargs="+", type=Path)
    args = parser.parse_args()
    for bin_dir in (REFERENCE_BIN, RUST_BIN):
        if not (bin_dir / TOOL).exists():
            sys.exit(f"error: {bin_dir / TOOL} does not exist (see AGENTS.md)")

    files = sorted(f.resolve() for d in args.directories for f in d.rglob("*.fpp"))
    scratch = ROOT / "target/differential-corpus"
    shutil.rmtree(scratch, ignore_errors=True)
    scratch.mkdir(parents=True)

    def job(fpp_file):
        imports = [f for f in files if f != fpp_file] if args.imports else []
        return compare(fpp_file, imports, scratch)

    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        results = list(pool.map(job, files))
    for fpp_file, result in zip(files, results):
        if result not in ("same", "skipped"):
            print(f"{fpp_file}: {result}")
    different = sum(r not in ("same", "skipped") for r in results)
    print(
        f"{len(files)} files: {results.count('same')} identical, "
        f"{different} different, {results.count('skipped')} skipped (not implemented)"
    )
    sys.exit(1 if different else 0)


if __name__ == "__main__":
    main()
