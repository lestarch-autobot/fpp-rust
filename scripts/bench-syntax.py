#!/usr/bin/env python3
"""Time lexing and parsing (`fpp-syntax`) of fpp-rust against the reference
native-image build of the Scala tools.

usage: scripts/bench-syntax.py [--runs N] [--native FPP] [--markdown]
           [--accepted-only] [--min-speedup X] [--min-parser-speedup Y]
           [--min-traced-speedup Z] [--floors FILE] <directory> ...

  scripts/fetch-reference.sh               # the jar of the pinned commit
  FPP_GRAALVM_JAVA_HOME=$(scripts/fetch-reference-graalvm.sh) scripts/build-reference-native.sh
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
times slower fails on each platform. --floors FILE takes the floors from
the line of FILE for this platform (conformance/speed-floors.txt, which says
how they were set). The tests of `speed` in fpp_lsp_parser are the guards
that do not depend on the reference.

The tools are timed without RUST_BACKTRACE in the environment, whatever the
caller has set (the workflows of CI set it): a tool of fpp-rust that finds
the variable starts itself again without it (HISTORY.md, "Limited address
space"), which a build does not pay unless the user has set the variable. A
fourth workload, "per file, RUST_BACKTRACE=1", measures that case; its floor
is --min-traced-speedup Z, the third of the file of floors.

The reference native build is the native image of the pinned commit of
nasa/fpp, target/reference/native/fpp (scripts/build-reference-native.sh), or
the one given by --native or FPP_NATIVE. A release of the `fprime-fpp` Python
package is another commit, so it is not looked for. The first line of the
output names the build measured against. The Rust tools are those in
FPP_RUST_BIN (default target/release).
"""

import argparse
import os
import platform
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
    """The command line of the reference native-image `fpp syntax`, and what
    build it is."""
    path = given or os.environ.get("FPP_NATIVE")
    path = Path(path) if path else ROOT / "target" / "reference" / "native" / "fpp"
    if not path.is_file():
        sys.exit(f"no native fpp at {path}: run scripts/build-reference-native.sh or pass --native")
    # Measurements of an image of another commit are not those of the pin
    # (a build that is given is measured as what it is, and named)
    if not given and not os.environ.get("FPP_NATIVE") and subprocess.run([str(ROOT / "scripts" / "check-reference-native.sh"), str(path.parent)],
                      check=False).returncode != 0:
        sys.exit(1)
    version = subprocess.run([str(path), "--version"], capture_output=True, text=True, check=False)
    commit = path.parent / "REFERENCE_COMMIT"
    commit = f"commit {commit.read_text().strip()}" if commit.is_file() else "of an unrecorded commit"
    return [str(path), "syntax"], f"{path} ({version.stdout.strip()}, {commit})"


def this_platform():
    """The name of this platform in the file of floors."""
    return f"{platform.system().lower()}-{platform.machine().lower()}"


def floors_of(file):
    """The floors (per process, x20, per process with RUST_BACKTRACE) of
    this platform in `file`."""
    for line in Path(file).read_text().splitlines():
        fields = line.split("#")[0].split()
        if fields and fields[0] == this_platform():
            return float(fields[1]), float(fields[2]), float(fields[3])
    sys.exit(f"{file} has no floors for {this_platform()}")


BACKTRACE = "RUST_BACKTRACE"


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


# One process per file with RUST_BACKTRACE set: the tool starts twice
TRACED = "per file, RUST_BACKTRACE=1"


def main():
    parser = argparse.ArgumentParser(usage=__doc__)
    parser.add_argument("--runs", type=int, default=5)
    parser.add_argument("--native")
    parser.add_argument("--markdown", action="store_true")
    parser.add_argument("--accepted-only", action="store_true")
    parser.add_argument("--min-speedup", type=float)
    parser.add_argument("--min-parser-speedup", type=float)
    parser.add_argument("--min-traced-speedup", type=float)
    parser.add_argument("--floors")
    parser.add_argument("directories", nargs="+")
    args = parser.parse_args()
    if args.floors:
        args.min_speedup, args.min_parser_speedup, args.min_traced_speedup = floors_of(
            args.floors
        )

    files = models(args.directories)
    rust_bin = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target" / "release"))
    if args.accepted_only:
        files = [file for file in files if accepts(str(rust_bin / "fpp-syntax"), file)]
    size = sum(os.path.getsize(file) for file in files)
    reference, build = native_tool(args.native)
    tools = {"reference": reference, "fpp-rust": [str(rust_bin / "fpp-syntax")]}
    workloads = {
        "per file": lambda tool: sum(run(tool, [file]) for file in files),
        "all files": lambda tool: run(tool, files),
        "x20": lambda tool: run(tool, files * 20),
        TRACED: lambda tool: sum(run(tool, [file]) for file in files),
    }

    print(f"reference native build: {build}")
    print(f"{this_platform()}: {len(files)} files, {size / 1e6:.2f} MB, best of {args.runs} runs\n")
    rows = []
    for name, workload in workloads.items():
        # The tools are run in turn, so that a slow moment of the machine
        # meets both; the best time of each is the one least disturbed
        # The variable is set or removed in this process, which the tools
        # inherit: an environment given to each run costs both tools the
        # same time per process, and so lowers the ratio
        os.environ.pop(BACKTRACE, None)
        if name == TRACED:
            os.environ[BACKTRACE] = "1"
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
        print(f"{'workload':<27} {'reference ms':>13} {'fpp-rust ms':>12} {'speed-up':>9}")
        row = "{:<27} {:>13.1f} {:>12.1f} {:>8.1f}x"
    for name, reference, rust in rows:
        print(row.format(name, reference * 1e3, rust * 1e3, reference / rust))
    floors = {
        "per file": args.min_speedup,
        "all files": args.min_speedup,
        "x20": args.min_parser_speedup,
        TRACED: args.min_traced_speedup,
    }
    slow = [
        f"{name} (below {floors[name]}x)"
        for name, reference, rust in rows
        if floors[name] is not None and reference / rust < floors[name]
    ]
    if slow:
        sys.exit(f"speed-up too small: {', '.join(slow)}")


if __name__ == "__main__":
    main()
