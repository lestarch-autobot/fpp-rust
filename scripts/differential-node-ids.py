#!/usr/bin/env python3
"""Differential test of the node identifiers and structural hashes that the
order of the Scala hash collections depends on.

usage: scripts/differential-node-ids.py [--jobs N] [--every N] [--allow-locations] <dir or file> ...

For every `.fpp` file found, two oracles that run inside the reference (Scala)
implementation are compared with the examples of the `fpp` crate that print
the same from fpp-rust:

  node-ids    NodeIds.java    the identifier and location of every syntax node
                              the parser kept (fpp_core::Node::reference_id)
  ast-hashes  AstHashes.java  the Scala hash code of every syntax node and of
                              its data (fpp_ast/src/scala_hash.rs)

A file that either implementation rejects is skipped for that comparison (the
conformance suites compare the errors). The files that differ are printed; the
exit status is 1 if there are any. With `--allow-locations`, a file whose
identifiers agree and whose locations differ is reported but is not a failure
(STATUS.md: the node of a qualifier of several parts). `--every N` takes one
file in N: each file costs two starts of the JVM.

The oracles are compiled into target/oracle with `javac` and the examples are
built with cargo. Environment: FPP_REFERENCE_BIN (default target/reference/bin)
and FPP_REF_JAVA / JAVA_HOME for the JVM, as for scripts/differential.sh.
"""

import argparse
import concurrent.futures
import os
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
REFERENCE_BIN = pathlib.Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target/reference/bin"))
ORACLE_SOURCES = ROOT / "scripts/scala-oracle"
ORACLE_CLASSES = ROOT / "target/oracle"
EXAMPLES = ROOT / "target/release/examples"
# Example of the fpp crate -> oracle class that prints the same
COMPARISONS = {"node-ids": "NodeIds", "ast-hashes": "AstHashes"}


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
    examples = [arg for name in COMPARISONS for arg in ("--example", name)]
    subprocess.run(["cargo", "build", "--release", "-p", "fpp", *examples], cwd=ROOT, check=True)


def run(command, cwd):
    """The sorted output lines of a command, or None if it failed"""
    env = {k: v for k, v in os.environ.items() if k != "JDK_JAVA_OPTIONS"}
    done = subprocess.run(command, cwd=cwd, env=env, capture_output=True, text=True)
    return sorted(done.stdout.splitlines()) if done.returncode == 0 else None


def compare(path):
    """The result of each comparison on one file: same, skipped, locations or differs"""
    classpath = f"{REFERENCE_BIN / 'fpp.jar'}:{ORACLE_CLASSES}"
    results = {}
    for example, oracle in COMPARISONS.items():
        reference = run([java_tool("java"), "-cp", classpath, oracle, path.name], path.parent)
        rust = run([str(EXAMPLES / example), path.name], path.parent)
        if reference is None or rust is None:
            results[example] = "skipped"
        elif example == "ast-hashes":
            # The oracle names the class of the data after the two hashes
            reference = [" ".join(line.split(" ")[:3]) for line in reference]
            results[example] = "same" if reference == rust else "differs"
        else:
            # The reference prints every identifier it allocated; fpp-rust
            # prints those of the nodes it kept
            reference = set(reference)
            extra = [line for line in rust if line not in reference]
            identifiers = {line.split(" ", 1)[0] for line in reference}
            if not extra:
                results[example] = "same"
            elif all(line.split(" ", 1)[0] in identifiers for line in extra):
                results[example] = "locations"
            else:
                results[example] = "differs"
    return path, results


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("paths", nargs="+", type=pathlib.Path)
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    parser.add_argument("--allow-locations", action="store_true")
    parser.add_argument("--every", type=int, default=1)
    args = parser.parse_args()
    build()
    files = []
    for path in args.paths:
        path = path.resolve()
        files += sorted(path.rglob("*.fpp")) if path.is_dir() else [path]
    files = files[:: args.every]
    counts = {example: {} for example in COMPARISONS}
    failed = False
    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        for path, results in pool.map(compare, files):
            for example, result in results.items():
                counts[example][result] = counts[example].get(result, 0) + 1
                if result in ("differs", "locations"):
                    print(f"{example}: {result}: {path}")
                if result == "differs" or (result == "locations" and not args.allow_locations):
                    failed = True
    for example, count in counts.items():
        summary = ", ".join(f"{n} {result}" for result, n in sorted(count.items()))
        print(f"{example}: {len(files)} files: {summary}")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
