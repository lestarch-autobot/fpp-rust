#!/usr/bin/env python3
"""Differential test of the semantic objects whose Scala hash codes decide an
order of the output: symbols, implied uses, used symbols of dictionaries and
the node identifiers after all transformations.

usage: scripts/differential-semantic-oracles.py [--jobs N] [--every N] <directory of supplemental tests> ...

For the model of every test below the directories (the `.fpp` files of its
`args`, imported files first), each oracle of scripts/scala-oracle, which runs
inside the reference (Scala) implementation, is compared with the example of
the `fpp` crate that prints the same from fpp-rust:

  SymbolIds    symbol-ids    name and node identifier of every symbol
  TreeIds      tree-ids      identifier and location of every node of the
                             checked model (fpp-rust prints the abandoned
                             nodes too: the lines of the oracle must be among
                             its lines)
  ImpliedUses  implied-uses  implied uses of every node, in the order of their
                             sets, with their hashes
  UsedSymbols  used-symbols  used symbols of every dictionary, in the order of
                             their set, with their hashes

The telemetry channel entries have their own script
(scripts/differential-entry-hashes.py). A model that the reference rejects
must be rejected by fpp-rust, and is counted as rejected (so is a model on
which the reference throws an exception). A run of an oracle
in which the Java runtime fails is run again and stops the script if it keeps
failing: it is never a model to skip (scripts/scala_oracle.py). The inputs
that differ are printed; the exit status is 1 if there are any, or if an
oracle found fewer models the same than `--at-least Oracle=N,...` asks for
(one, if it does not name the oracle). `--every N` takes one model in N.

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


def exact(reference, ours):
    """Whether the lines are the same"""
    return reference == ours


def among(reference, ours):
    """Whether every line of the reference is a line of ours"""
    return set(reference) <= set(ours)


def without_kind(reference, ours):
    """Whether the lines are the same, less the kind that starts a symbol of the reference"""
    return [line if line.startswith("SET ") else line.split(" ", 1)[1] for line in reference] == ours


# Oracle, example and comparison of their lines
PAIRS = [
    ("SymbolIds", "symbol-ids", exact),
    ("TreeIds", "tree-ids", among),
    ("ImpliedUses", "implied-uses", exact),
    ("UsedSymbols", "used-symbols", without_kind),
]

# (oracle, test) that the oracle cannot run, with the reason: listed here, a
# run that the Java runtime fails is not hidden among the rejected models
OUT_OF_REACH = {
    # 457 kB on one line: the oracle prints the location of each of its
    # nodes, which the reference builds from a copy of the line
    # (java.lang.OutOfMemoryError with a heap of 8 GB)
    ("TreeIds", "fpp-check/rev5s_anon_big"),
}


def model_files(test):
    """The `.fpp` files of the command line of a test: imported files first"""
    args = shlex.split((test / "args").read_text())
    imported = [f for i, arg in enumerate(args[1:]) if args[i] == "-i" for f in arg.split(",")]
    options = {i + 1 for i, arg in enumerate(args) if arg.startswith("-") and len(arg) == 2}
    files = [arg for i, arg in enumerate(args) if i not in options and arg.endswith(".fpp")]
    return imported + files


def compare(test):
    """For each oracle: same, differs, empty (nothing to compare), rejected
    (the reference rejects the model, and so must fpp-rust) or out of reach
    (`OUT_OF_REACH`)"""
    files = model_files(test)
    results = {}
    for oracle, example, same in PAIRS:
        if (oracle, f"{test.parent.name}/{test.name}") in OUT_OF_REACH:
            results[oracle] = "out of reach"
            continue
        reference_run = run_oracle(oracle, files, test)
        command = [str(EXAMPLES / example), *files]
        ours_run = run(command, test)
        reference, ours = reference_run.stdout.splitlines(), ours_run.stdout.splitlines()
        if reference_run.returncode in (REJECTED, DIED):
            rejected = ours_run.returncode != 0 or ours == ["error"]
            results[oracle] = "rejected" if rejected else "differs"
        elif ours_run.returncode != 0 or not same(reference, ours):
            results[oracle] = "differs"
        else:
            results[oracle] = "same" if reference else "empty"
        if results[oracle] == "differs":
            kept = scala_oracle.keep(oracle, command, test, {"reference": reference_run, "rust": ours_run})
            print(f"{oracle}: both outputs kept in {kept}", file=sys.stderr)
    return test, results


def floors(text):
    """The least number of models that each oracle must find the same: `Oracle=N,...`"""
    return {oracle: int(n) for oracle, n in (item.split("=") for item in text.split(","))}


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("paths", nargs="+", type=pathlib.Path)
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    parser.add_argument("--every", type=int, default=1)
    parser.add_argument("--at-least", type=floors, default={}, metavar="Oracle=N,...")
    args = parser.parse_args()
    scala_oracle.build([example for _, example, _ in PAIRS])
    tests = sorted(
        path.parent
        for directory in args.paths
        for path in directory.resolve().rglob("args")
        if model_files(path.parent)
    )[:: args.every]
    counts = {oracle: {} for oracle, _, _ in PAIRS}
    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        for test, results in pool.map(compare, tests):
            for oracle, result in results.items():
                counts[oracle][result] = counts[oracle].get(result, 0) + 1
                if result == "differs":
                    print(f"differs: {oracle} {test}")
    failed = False
    for oracle, count in counts.items():
        summary = ", ".join(f"{n} {result}" for result, n in sorted(count.items()))
        print(f"{oracle}: {len(tests)} models: {summary}")
        least = max(1, args.at_least.get(oracle, 1))
        if count.get("same", 0) < least:
            print(f"{oracle}: fewer than {least} models were compared and found the same")
            failed = True
        failed = failed or bool(count.get("differs"))
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
