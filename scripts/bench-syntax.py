#!/usr/bin/env python3
"""Time lexing and parsing (`fpp-syntax`) of fpp-rust against the reference
native-image build of the Scala tools.

usage: scripts/bench-syntax.py [--runs N] [--native FPP] [--markdown]
           [--accepted-only] [--min-speedup X] [--min-parser-speedup Y]
           <directory> ...

  pip install fprime-fpp==4.0.0a2          # the native-image `fpp` of nasa/fpp
  scripts/bench-syntax.py ~/fprime         # nasa/fprime, branch devel

A directory stands for every *.fpp file below it (build directories,
virtual environments and templates are skipped). Three workloads are timed, each as the
best wall-clock time of N runs:

  per file   one process per model file, as a build system runs the tool
  all files  one process parsing every model file
  x20        one process parsing every model file twenty times, so that
             process start-up no longer matters

--accepted-only leaves out the files that fpp-rust rejects (a tree of tests
has files with errors). The tools are timed in turn, run after run, so that a
slow moment of the machine meets both.

--min-speedup X fails the run unless fpp-rust is at least X times as fast as
the reference per file and on all files; process start-up dominates those, so
X is a coarse floor. --min-parser-speedup Y is the floor of x20, where the
time is that of the lexer and the parser: CI sets it so that a parser three
times slower fails on each platform. The test `speed` of fpp_lsp_parser is
the guard that does not depend on the reference.

The reference native build is the `fpp` executable of the `fprime-fpp` Python
package (found next to the `fprime_fpp` module), or the one given by --native
or FPP_NATIVE. The Rust tools are those in FPP_RUST_BIN (default
target/release).
"""

import argparse
import importlib.util
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKIPPED = ("build-", "venv", "site-packages", "cookiecutter", ".git")


def models(directories):
    """The model files below `directories`, in a stable order."""
    files = []
    for directory in directories:
        for file in sorted(Path(directory).resolve().rglob("*.fpp")):
            if not any(skipped in part for part in file.parts for skipped in SKIPPED):
                files.append(str(file))
    return files


def native_tool(given):
    """The command line of the reference native-image `fpp syntax`."""
    path = given or os.environ.get("FPP_NATIVE")
    if not path:
        spec = importlib.util.find_spec("fprime_fpp")
        if spec is None:
            sys.exit("no native fpp: install fprime-fpp or pass --native")
        path = Path(spec.origin).parent / "fpp"
    return [str(path), "syntax"]


def run(command, files):
    """Seconds one run of `command` on `files` takes; the run must succeed."""
    start = time.perf_counter()
    done = subprocess.run(
        [*command, *files], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, check=False
    )
    elapsed = time.perf_counter() - start
    if done.returncode != 0:
        sys.exit(f"{command[0]} failed: {done.stderr.decode()[:500]}")
    return elapsed


def accepts(tool, file):
    """Whether `tool` accepts `file`."""
    done = subprocess.run([tool, file], capture_output=True, check=False)
    return done.returncode == 0


def main():
    parser = argparse.ArgumentParser(usage=__doc__)
    parser.add_argument("--runs", type=int, default=5)
    parser.add_argument("--native")
    parser.add_argument("--markdown", action="store_true")
    parser.add_argument("--accepted-only", action="store_true")
    parser.add_argument("--min-speedup", type=float)
    parser.add_argument("--min-parser-speedup", type=float)
    parser.add_argument("directories", nargs="+")
    args = parser.parse_args()

    files = models(args.directories)
    rust_bin = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target" / "release"))
    if args.accepted_only:
        files = [file for file in files if accepts(str(rust_bin / "fpp-syntax"), file)]
    size = sum(os.path.getsize(file) for file in files)
    tools = {"reference": native_tool(args.native), "fpp-rust": [str(rust_bin / "fpp-syntax")]}
    workloads = {
        "per file": lambda tool: sum(run(tool, [file]) for file in files),
        "all files": lambda tool: run(tool, files),
        "x20": lambda tool: run(tool, files * 20),
    }

    print(f"{len(files)} files, {size / 1e6:.2f} MB, best of {args.runs} runs\n")
    rows = []
    for name, workload in workloads.items():
        # The tools are run in turn, so that a slow moment of the machine
        # meets both; the best time of each is the one least disturbed
        times = dict.fromkeys(tools, float("inf"))
        for _ in range(args.runs):
            for tool, command in tools.items():
                times[tool] = min(times[tool], workload(command))
        rows.append((name, times["reference"], times["fpp-rust"]))
    if args.markdown:
        print("| Workload | Reference native (ms) | fpp-rust (ms) | Speed-up |")
        print("| --- | ---: | ---: | ---: |")
        row = "| {} | {:.1f} | {:.1f} | {:.1f}x |"
    else:
        print(f"{'workload':<10} {'reference ms':>13} {'fpp-rust ms':>12} {'speed-up':>9}")
        row = "{:<10} {:>13.1f} {:>12.1f} {:>8.1f}x"
    for name, reference, rust in rows:
        print(row.format(name, reference * 1e3, rust * 1e3, reference / rust))
    floors = {"per file": args.min_speedup, "all files": args.min_speedup, "x20": args.min_parser_speedup}
    slow = [
        f"{name} (below {floors[name]}x)"
        for name, reference, rust in rows
        if floors[name] is not None and reference / rust < floors[name]
    ]
    if slow:
        sys.exit(f"speed-up too small: {', '.join(slow)}")


if __name__ == "__main__":
    main()
