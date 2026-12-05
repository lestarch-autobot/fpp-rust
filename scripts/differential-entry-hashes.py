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

A model that the reference rejects, or that has no telemetry channel entry,
is skipped. The inputs that differ are printed; the exit status is 1 if there
are any, or if no model was compared.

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
EXAMPLE = ROOT / "target/release/examples/entry-hashes"


def java_tool(name):
    """The path of a JDK tool: FPP_REF_JAVA, then JAVA_HOME, then PATH"""
    java = os.environ.get("FPP_REF_JAVA")
    if java:
        return str(pathlib.Path(java).with_name(name))
    home = os.environ.get("JAVA_HOME")
    return str(pathlib.Path(home) / "bin" / name) if home else name


def build():
    """Compile the oracles and build the example"""
    jar = REFERENCE_BIN / "fpp.jar"
    if not jar.exists():
        sys.exit(f"{jar} not found: run scripts/fetch-reference.sh")
    sources = sorted(str(p) for p in ORACLE_SOURCES.glob("*.java"))
    subprocess.run(
        [java_tool("javac"), "-nowarn", "-cp", str(jar), "-d", str(ORACLE_CLASSES), *sources],
        check=True,
    )
    subprocess.run(
        ["cargo", "build", "--release", "-p", "fpp", "--example", "entry-hashes"],
        cwd=ROOT,
        check=True,
    )


def model_files(test):
    """The `.fpp` files of the command line of a test: imported files first"""
    args = shlex.split((test / "args").read_text())
    imported = [f for i, arg in enumerate(args[1:]) if args[i] == "-i" for f in arg.split(",")]
    options = {i + 1 for i, arg in enumerate(args) if arg.startswith("-") and len(arg) == 2}
    files = [arg for i, arg in enumerate(args) if i not in options and arg.endswith(".fpp")]
    return imported + files


def entries(command, cwd):
    """The identifier and hash of each entry that a command prints, sorted"""
    env = {k: v for k, v in os.environ.items() if k != "JDK_JAVA_OPTIONS"}
    done = subprocess.run(command, cwd=cwd, env=env, capture_output=True, text=True)
    lines = [line.split() for line in done.stdout.splitlines() if line.startswith("ENTRY ")]
    return sorted((line[1], line[-1]) for line in lines)


def compare(test):
    """same, differs or skipped for the model of a test"""
    files = model_files(test)
    classpath = f"{REFERENCE_BIN / 'fpp.jar'}:{ORACLE_CLASSES}"
    reference = entries([java_tool("java"), "-cp", classpath, "HashTree", "0", "", *files], test)
    if not reference:
        return test, "skipped"
    return test, "same" if reference == entries([str(EXAMPLE), *files], test) else "differs"


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("paths", nargs="+", type=pathlib.Path)
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    args = parser.parse_args()
    build()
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
    if not counts.get("same"):
        print("entry-hashes: no model was compared")
    sys.exit(1 if counts.get("differs") or not counts.get("same") else 0)


if __name__ == "__main__":
    main()
