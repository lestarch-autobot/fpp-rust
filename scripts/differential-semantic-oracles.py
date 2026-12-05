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
(scripts/differential-entry-hashes.py). A model that the reference rejects is
skipped. The inputs that differ are printed; the exit status is 1 if there are
any, or if an oracle compared no model with output. `--every N` takes one
model in N.

Environment: FPP_REFERENCE_BIN (default target/reference/bin) and FPP_REF_JAVA
/ JAVA_HOME for the JVM, as for scripts/differential.sh.
"""

import argparse
import concurrent.futures
import os
import pathlib
import shlex
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
REFERENCE_BIN = pathlib.Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target/reference/bin"))
ORACLE_SOURCES = ROOT / "scripts/scala-oracle"
ORACLE_CLASSES = ROOT / "target/oracle"
EXAMPLES = ROOT / "target/release/examples"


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


def java_tool(name):
    """The path of a JDK tool: FPP_REF_JAVA, then JAVA_HOME, then PATH"""
    java = os.environ.get("FPP_REF_JAVA")
    if java:
        return str(pathlib.Path(java).with_name(name))
    home = os.environ.get("JAVA_HOME")
    return str(pathlib.Path(home) / "bin" / name) if home else name


def build():
    """Compile the oracles and build the examples"""
    jar = REFERENCE_BIN / "fpp.jar"
    if not jar.exists():
        sys.exit(f"{jar} not found: run scripts/fetch-reference.sh")
    sources = sorted(str(p) for p in ORACLE_SOURCES.glob("*.java"))
    subprocess.run(
        [java_tool("javac"), "-nowarn", "-cp", str(jar), "-d", str(ORACLE_CLASSES), *sources],
        check=True,
    )
    examples = [arg for _, example, _ in PAIRS for arg in ("--example", example)]
    subprocess.run(["cargo", "build", "--release", "-p", "fpp", *examples], cwd=ROOT, check=True)


def model_files(test):
    """The `.fpp` files of the command line of a test: imported files first"""
    args = shlex.split((test / "args").read_text())
    imported = [f for i, arg in enumerate(args[1:]) if args[i] == "-i" for f in arg.split(",")]
    options = {i + 1 for i, arg in enumerate(args) if arg.startswith("-") and len(arg) == 2}
    files = [arg for i, arg in enumerate(args) if i not in options and arg.endswith(".fpp")]
    return imported + files


def lines(command, cwd):
    """The lines that a command prints, or None if it fails"""
    env = {k: v for k, v in os.environ.items() if k != "JDK_JAVA_OPTIONS"}
    done = subprocess.run(command, cwd=cwd, env=env, capture_output=True, text=True)
    return done.stdout.splitlines() if done.returncode == 0 else None


def compare(test):
    """For each oracle: same, differs, empty (nothing to compare) or skipped"""
    files = model_files(test)
    classpath = f"{REFERENCE_BIN / 'fpp.jar'}:{ORACLE_CLASSES}"
    results = {}
    for oracle, example, same in PAIRS:
        reference = lines([java_tool("java"), "-cp", classpath, oracle, *files], test)
        if reference is None:
            # The reference rejects the model: so does every other oracle
            return test, {oracle: "skipped" for oracle, _, _ in PAIRS}
        ours = lines([str(EXAMPLES / example), *files], test)
        if ours is None or not same(reference, ours):
            results[oracle] = "differs"
        else:
            results[oracle] = "same" if reference else "empty"
    return test, results


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("paths", nargs="+", type=pathlib.Path)
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    parser.add_argument("--every", type=int, default=1)
    args = parser.parse_args()
    build()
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
        if not count.get("same"):
            print(f"{oracle}: no model was compared")
        failed = failed or bool(count.get("differs")) or not count.get("same")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
