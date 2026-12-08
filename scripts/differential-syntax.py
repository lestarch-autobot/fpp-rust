#!/usr/bin/env python3
"""Run a tool of the reference (Scala) implementation and of fpp-rust on every
file of a corpus and compare standard output, standard error and exit status.

usage: scripts/differential-syntax.py [-j N] [-v] <tool> [tool options ...] -- <file or directory> ...

  scripts/differential-syntax.py fpp-syntax -a -- reference/fpp/compiler/tools
  scripts/differential-syntax.py fpp-to-fpp -- ~/fprime

A directory stands for every *.fpp file below it. Each file is processed in
its own directory, so includes resolve. Prints the files on which the two
implementations differ (with -v, the first lines of the difference) and exits
with status 1 if there are any.

Environment:
  FPP_REFERENCE_BIN  reference tools  (default: target/reference/bin)
  FPP_RUST_BIN       fpp-rust tools   (default: target/release)
"""

import argparse
import difflib
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
from supplemental import jvm_trace_message, reported_exception  # noqa: E402


def run(binary, options, file):
    """The observable result of running `binary` on `file`."""
    env = {k: v for k, v in os.environ.items() if k != "JDK_JAVA_OPTIONS"}
    done = subprocess.run(
        [str(binary), *options, file.name],
        cwd=file.parent,
        env=env,
        stdin=subprocess.DEVNULL,
        capture_output=True,
        check=False,
    )
    return done.returncode, done.stdout, done.stderr


def describe(result):
    status, stdout, stderr = result
    text = f"status {status}\n--- stdout\n{stdout.decode(errors='replace')}--- stderr\n{stderr.decode(errors='replace')}"
    return text.splitlines()


def main():
    parser = argparse.ArgumentParser(usage=__doc__)
    parser.add_argument("-j", type=int, default=os.cpu_count())
    parser.add_argument("-v", action="store_true")
    parser.add_argument(
        "--allow-reference-crashes", action="store_true",
        help="an input on which the reference dies of a Java exception is not a difference "
        "if fpp-rust agrees on everything but the frames of the JVM (the rule of "
        "matches_jvm_trace in scripts/supplemental.py)",
    )
    parser.add_argument("tool")
    parser.add_argument("options", nargs=argparse.REMAINDER)
    # argparse would drop a `--` that directly follows the tool
    if "--" not in sys.argv:
        parser.error("expected -- before the files")
    split = sys.argv.index("--")
    args = parser.parse_args(sys.argv[1:split])
    options, inputs = args.options, sys.argv[split + 1 :]

    reference = Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target/reference/bin")) / args.tool
    rust = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target/release")) / args.tool
    files = []
    for name in inputs:
        path = Path(name).resolve()
        files.extend(sorted(path.rglob("*.fpp")) if path.is_dir() else [path])

    def compare(file):
        return file, run(reference, options, file), run(rust, options, file)

    def reference_crashed(expected, actual):
        """The rule of the repository for a JVM stack trace: the status, the
        standard output and the message of the exception are the same; the
        frames of the JVM are not reproduced."""
        (status, stdout, trace), (rust_status, rust_stdout, rust_stderr) = expected, actual
        message = jvm_trace_message(trace)
        if message is None:
            return False
        reported = rust_stderr in reported_exception(b"fpp-syntax", [], message)
        return (status, stdout) == (rust_status, rust_stdout) and reported

    differing = crashes = 0
    with ThreadPoolExecutor(max_workers=args.j) as pool:
        for file, expected, actual in pool.map(compare, files):
            if expected == actual:
                continue
            if args.allow_reference_crashes and reference_crashed(expected, actual):
                crashes += 1
                continue
            # A JVM that the machine starved differs by chance: a difference
            # counts if it is there a second time
            first = describe(expected)
            _, expected, actual = compare(file)
            if args.allow_reference_crashes and reference_crashed(expected, actual):
                crashes += 1
                continue
            if expected == actual:
                print(f"UNSTABLE {file}: the reference gave at first")
                print("\n".join(first[:20]))
                continue
            differing += 1
            print(f"DIFFERENT {file}")
            if args.v:
                diff = difflib.unified_diff(describe(expected), describe(actual), "reference", "rust", lineterm="", n=1)
                print("\n".join(list(diff)[:20]))
    print(f"{len(files) - differing - crashes} of {len(files)} files identical")
    if crashes:
        print(f"{crashes} files on which the reference dies of a Java exception")
    sys.exit(1 if differing else 0)


if __name__ == "__main__":
    main()
