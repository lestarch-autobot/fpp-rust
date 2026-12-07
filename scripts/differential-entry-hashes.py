#!/usr/bin/env python3
"""Differential test of the Scala hash codes of the telemetry channel entries,
which decide the order of the omitted channels that `fpp-to-cpp` writes.

usage: scripts/differential-entry-hashes.py [--jobs N] <directory of supplemental tests> ...

For every test below the directories whose `args` name several `.fpp` files,
the hash code of each telemetry channel entry of the model, computed inside
the reference (Scala) implementation (scripts/scala-oracle/HashTree.java), is
compared with the one that fpp-rust computes (fpp/examples/entry-hashes.rs,
fpp_analysis/src/semantics/scala_hash.rs). The files are given in the order of
`args`, with the imported files (`-i`) first: the hash of a type depends on
the files that define and use it and on their order (FinalizeTypeDefs.scala).

A model that the reference rejects (or on which it throws an exception)
must be rejected by fpp-rust; it and a
model without a telemetry channel entry are counted apart. A run of the oracle
in which the Java runtime fails is run again and stops the script if it keeps
failing: it is never a model to skip (scripts/scala_oracle.py). The inputs
that differ are printed; the exit status is 1 if there are any, or if fewer
than `--at-least N` models (default 1) were compared and found the same.

Environment: FPP_REFERENCE_BIN (default target/reference/bin) and FPP_REF_JAVA
/ JAVA_HOME for the JVM, as for scripts/differential.sh.
"""

import argparse
import concurrent.futures
import os
import pathlib
import shlex
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import scala_oracle
from scala_oracle import DIED, EXAMPLES, REJECTED, run, run_oracle


def model_files(test):
    """The `.fpp` files of the command line of a test: imported files first"""
    args = shlex.split((test / "args").read_text())
    imported = [f for i, arg in enumerate(args[1:]) if args[i] == "-i" for f in arg.split(",")]
    options = {i + 1 for i, arg in enumerate(args) if arg.startswith("-") and len(arg) == 2}
    files = [arg for i, arg in enumerate(args) if i not in options and arg.endswith(".fpp")]
    return imported + files


def entries(done):
    """The identifier and hash of each entry that a finished command printed, sorted"""
    lines = [line.split() for line in done.stdout.splitlines() if line.startswith("ENTRY ")]
    return sorted((line[1], line[-1]) for line in lines)


def compare(test):
    """same, differs, rejected (by the reference, and so it must be by
    fpp-rust) or empty (no telemetry channel entry) for the model of a test"""
    files = model_files(test)
    reference_run = run_oracle("HashTree", ["0", "", *files], test)
    command = [str(EXAMPLES / "entry-hashes"), *files]
    ours_run = run(command, test)
    reference, ours = entries(reference_run), entries(ours_run)
    if reference_run.returncode in (REJECTED, DIED):
        rejected = ours_run.returncode != 0 or ours_run.stdout.splitlines() == ["error"]
        result = "rejected" if rejected else "differs"
    elif ours_run.returncode != 0 or reference != ours:
        result = "differs"
    else:
        result = "same" if reference else "empty"
    if result == "differs":
        kept = scala_oracle.keep("entry-hashes", command, test, {"reference": reference_run, "rust": ours_run})
        print(f"entry-hashes: both outputs kept in {kept}", file=sys.stderr)
    return test, result


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("paths", nargs="+", type=pathlib.Path)
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    parser.add_argument("--at-least", type=int, default=1)
    args = parser.parse_args()
    scala_oracle.build(["entry-hashes"])
    tests = sorted(
        path.parent
        for directory in args.paths
        for path in directory.resolve().rglob("args")
        if len(model_files(path.parent)) > 1
    )
    counts = {}
    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        for test, result in pool.map(compare, tests):
            counts[result] = counts.get(result, 0) + 1
            if result == "differs":
                print(f"differs: {test}")
    summary = ", ".join(f"{n} {result}" for result, n in sorted(counts.items()))
    print(f"entry-hashes: {len(tests)} models: {summary}")
    few = counts.get("same", 0) < max(1, args.at_least)
    if few:
        print(f"entry-hashes: fewer than {max(1, args.at_least)} models were compared and found the same")
    sys.exit(1 if counts.get("differs") or few else 0)


if __name__ == "__main__":
    main()
