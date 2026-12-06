#!/usr/bin/env python3
"""Differential test of the node identifiers and structural hashes that the
order of the Scala hash collections depends on.

usage: scripts/differential-node-ids.py [--jobs N] [--every N [--offset K]] <dir or file> ...

For every `.fpp` file found, and for the files of every directory that holds
several taken together in both orders (the identifiers count across the files
of a command line), two oracles that run inside the reference (Scala)
implementation are compared with the examples of the `fpp` crate that print
the same from fpp-rust:

  node-ids    NodeIds.java    the identifier and location of every syntax node
                              the parser kept (fpp_core::Node::reference_id)
  ast-hashes  AstHashes.java  the Scala hash code of every syntax node and of
                              its data (fpp_ast/src/scala_hash.rs)

The files that the inputs include are parsed too, as the tools do. An input
that both implementations reject is counted as rejected, and one that only
one of them rejects differs. The identifiers of a rejected input are not
compared: a tool stops at the error and nothing it prints depends on them,
and the two parsers do not abandon a failed parse at the same point (the
oracles print what they have at the error, for inspection). Its syntax-tree
hashes are compared when it parses and does not check. For node-ids, fpp-rust must have allocated
as many identifiers as the reference, and every node it prints must be one
that the reference prints. The inputs
that differ are printed; the exit status is 1 if there are any, or if there
is no input. An input whose identifiers agree and whose locations differ is
reported as such. `--every N` takes one input in N,
starting at the input `--offset K`: each costs two starts of the JVM, and a
caller that varies the offset covers every input over N runs.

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
ORACLE_ATTEMPTS = 3
KEPT = ROOT / "target/differential-corpus"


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
    """A command that was run: its status, sorted output lines and standard error"""
    env = {k: v for k, v in os.environ.items() if k != "JDK_JAVA_OPTIONS"}
    return subprocess.run(command, cwd=cwd, env=env, capture_output=True, text=True)


def run_oracle(command, cwd):
    """Run an oracle of the reference. It ends with status 0, or with status 1
    and nothing on standard error when the reference rejects the input.
    Anything else is the Java runtime failing (killed, out of memory, an
    exception of the oracle), which says nothing about the input: it is run
    again, and reported with its standard error if it fails three times."""
    for _ in range(ORACLE_ATTEMPTS):
        done = run(command, cwd)
        if done.returncode == 0 or (done.returncode == 1 and not done.stderr):
            return done
        print(
            f"oracle failed with status {done.returncode}, run again: {' '.join(command)}\n"
            f"{done.stderr}",
            file=sys.stderr,
        )
    sys.exit(f"the oracle failed {ORACLE_ATTEMPTS} times: {' '.join(command)}")


def keep(example, files, reference, rust):
    """Leave what both sides printed for an input that differs in
    target/differential-corpus/<example>/<file name>"""
    directory = KEPT / example / files[0].name
    directory.mkdir(parents=True, exist_ok=True)
    for side, done in (("reference", reference), ("rust", rust)):
        (directory / f"{side}.stdout").write_text(done.stdout)
        (directory / f"{side}.stderr").write_text(done.stderr)
        (directory / f"{side}.status").write_text(f"{done.returncode}\n")


def compare(files):
    """The result of each comparison on the files of one command line: same,
    rejected, locations or differs"""
    classpath = f"{REFERENCE_BIN / 'fpp.jar'}:{ORACLE_CLASSES}"
    cwd, names = files[0].parent, [path.name for path in files]
    results = {}
    for example, oracle in COMPARISONS.items():
        reference_run = run_oracle([java_tool("java"), "-cp", classpath, oracle, *names], cwd)
        rust_run = run([str(EXAMPLES / example), *names], cwd)
        accepted, reference = reference_run.returncode == 0, sorted(reference_run.stdout.splitlines())
        rust_accepted, rust = rust_run.returncode == 0, sorted(rust_run.stdout.splitlines())
        same = "same" if accepted else "rejected"
        if accepted != rust_accepted:
            results[example] = "differs"
        elif example == "node-ids" and not accepted:
            results[example] = "rejected"
        elif example == "ast-hashes":
            # The oracle names the class of the data after the two hashes
            reference = [" ".join(line.split(" ")[:3]) for line in reference]
            results[example] = same if reference == rust else "differs"
        else:
            # The reference prints every identifier it allocated; fpp-rust
            # prints those of the nodes that it did not number again, then
            # how many it allocated. So each line of fpp-rust must be one of
            # the reference, and the counts must be equal: fpp-rust neither
            # allocates an identifier that the reference does not nor misses
            # one. The identifiers of the nodes of the tree are compared for
            # equality by ast-hashes.
            count = [line for line in rust if line.startswith("count ")]
            rust = [line for line in rust if not line.startswith("count ")]
            identifiers = {line.split(" ", 1)[0] for line in reference}
            extra = set(rust) - set(reference)
            if count != [f"count {len(reference)}"]:
                results[example] = "differs"
            elif not extra:
                results[example] = same
            elif all(line.split(" ", 1)[0] in identifiers for line in extra):
                results[example] = "locations"
            else:
                results[example] = "differs"
        if results[example] in ("differs", "locations"):
            keep(example, files, reference_run, rust_run)
    return files, results


def inputs(paths):
    """The command lines to compare: each file alone, then the files of each
    directory that has two to eight of them, in both orders"""
    files = []
    for path in paths:
        path = path.resolve()
        files += sorted(path.rglob("*.fpp")) if path.is_dir() else [path]
    lines = [[path] for path in files]
    directories = {}
    for path in files:
        directories.setdefault(path.parent, []).append(path)
    for group in directories.values():
        if 2 <= len(group) <= 8:
            lines += [group, group[::-1]]
    return lines


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("paths", nargs="+", type=pathlib.Path)
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    parser.add_argument("--every", type=int, default=1)
    parser.add_argument("--offset", type=int, default=0)
    args = parser.parse_args()
    build()
    lines = inputs(args.paths)[args.offset % args.every :: args.every]
    counts = {example: {} for example in COMPARISONS}
    failed = False
    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        for files, results in pool.map(compare, lines):
            for example, result in results.items():
                counts[example][result] = counts[example].get(result, 0) + 1
                if result in ("differs", "locations"):
                    print(f"{example}: {result}: {' '.join(str(path) for path in files)}")
                    failed = True
    for example, count in counts.items():
        summary = ", ".join(f"{n} {result}" for result, n in sorted(count.items()))
        print(f"{example}: {len(lines)} inputs: {summary}")
        if not lines:
            print(f"{example}: no input was compared")
            failed = True
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
