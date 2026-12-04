#!/usr/bin/env python3
"""Time the FPP tools of several tool sets on the model of F Prime.

usage: scripts/fprime/bench.py [--runs N] [--end-to-end] [--markdown]
                               --tools NAME=SPEC [--tools NAME=SPEC ...] <fprime>

A tool set SPEC is either a directory that holds the `fpp-*` executables, or
`multicall:<fpp>`: the single `fpp` executable of the nasa/fpp tools, run as
`fpp check ...` (the native image inside the `fprime-fpp` package), which
leaves out the Python launcher that the package puts in front of it.

  cargo build --release -p fpp
  scripts/fetch-reference.sh                      # the reference jar
  pip install fprime-fpp==4.0.0a2                 # the reference native image
  native=$(python3 -c 'import fprime_fpp, os; print(os.path.dirname(fprime_fpp.__file__))')/fpp
  scripts/fprime/bench.py --markdown \\
      --tools fpp-rust=target/release \\
      --tools scala-native=multicall:$native \\
      --tools scala-jvm=target/reference/bin \\
      ~/fprime

Tool workloads. The model of the Ref deployment (the framework and Ref,
without unit-test models) is copied to a scratch directory and every tool
reads all of its files in one process, the located definitions included:

  fpp-syntax        lex and parse
  fpp-check         lex, parse and analyze
  fpp-depend        compute the dependencies of the topology
  fpp-locate-defs   locate the definitions
  fpp-to-cpp        generate the C++ of every definition outside Svc/Subtopologies
  fpp-to-dict       generate the dictionary of the Ref topology
  fpp-to-layout     generate the layouts of the Ref topology
  start-up          `fpp-syntax` of one empty file: the cost of a process

Each number is the best wall-clock time of N runs. A tool set that fails a
workload reports `failed`; a note on standard error says when the tool sets
do not write the same files (tool sets of different FPP versions).

With --end-to-end, `fprime-util generate` and `fprime-util build` of the Ref
deployment are timed as well, once per tool set, with the tools of the set
first on PATH (a `multicall:` set cannot be timed this way: give the
directory that the package installs its launchers in instead). The build
compiles the generated C++, which costs the same for every tool set; the
difference between two tool sets is the time of the FPP tools.
FPRIME_GENERATE_ARGS holds extra arguments of `fprime-util generate`
(-DFPRIME_SKIP_TOOLS_VERSION_CHECK=ON for tools that do not report the
version that F Prime pins).
"""

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from fprime_model import copy_model  # noqa: E402

REF_TOPOLOGY = "TestDeploymentsProject/Ref/Top/topology.fpp"
SUBTOPOLOGIES = "Svc/Subtopologies/"


class ToolSet:
    """A named set of FPP tools."""

    def __init__(self, spec):
        self.name, _, location = spec.partition("=")
        if not location:
            sys.exit(f"error: --tools {spec}: expected NAME=SPEC")
        self.multicall = location.startswith("multicall:")
        self.path = Path(location.removeprefix("multicall:")).resolve()
        if not self.path.exists():
            sys.exit(f"error: --tools {spec}: {self.path} does not exist")

    def command(self, tool, arguments):
        """The command line that runs `tool` with `arguments`."""
        if self.multicall:
            return [str(self.path), tool.removeprefix("fpp-"), *arguments]
        return [str(self.path / tool), *arguments]


def workloads(files, scratch):
    """The (name, tool, arguments) of every tool workload."""
    empty = scratch / "empty.fpp"
    empty.write_text("")
    out = str(scratch / "out")
    # The subtopologies define C++ files of the same name: they are imported.
    imported = [file for file in files if file.startswith(SUBTOPOLOGIES)]
    translated = [file for file in files if not file.startswith(SUBTOPOLOGIES)]
    return [
        ("fpp-syntax", "fpp-syntax", files),
        ("fpp-check", "fpp-check", files),
        ("fpp-depend", "fpp-depend", ["locs.fpp", REF_TOPOLOGY]),
        ("fpp-locate-defs", "fpp-locate-defs", files),
        ("fpp-to-cpp", "fpp-to-cpp", ["-d", out, "-p", ".", "-i", ",".join(imported), *translated]),
        ("fpp-to-dict", "fpp-to-dict", ["-d", out, *files]),
        ("fpp-to-layout", "fpp-to-layout", ["-d", out, *files]),
        ("start-up", "fpp-syntax", [str(empty)]),
    ]


def written(directory):
    """The files below `directory` and their content."""
    return {
        str(path.relative_to(directory)): path.read_bytes()
        for path in sorted(directory.rglob("*")) if path.is_file()
    }


def time_workload(tool_set, tool, arguments, model, out, runs):
    """The best time in seconds and the output, or None if the tool fails."""
    best = None
    for _ in range(runs):
        shutil.rmtree(out, ignore_errors=True)
        out.mkdir()
        start = time.perf_counter()
        result = subprocess.run(
            tool_set.command(tool, arguments), cwd=model, capture_output=True, check=False
        )
        elapsed = time.perf_counter() - start
        if result.returncode != 0:
            sys.stderr.write(
                f"{tool_set.name}: {tool} failed:\n{result.stderr.decode()[:2000]}\n"
            )
            return None, None
        best = elapsed if best is None else min(best, elapsed)
    return best, (result.stdout, written(out))


def time_tools(tool_sets, fprime, runs):
    """Rows of (workload, [seconds or None per tool set])."""
    rows = []
    with tempfile.TemporaryDirectory(prefix="fpp-bench-") as scratch:
        scratch = Path(scratch)
        model = scratch / "model"
        model.mkdir()
        locator = tool_sets[0]
        files = copy_model(fprime, model, _launchers(locator, scratch))
        print(f"model: {len(files)} files, "
              f"{sum((model / file).stat().st_size for file in files) / 1e6:.2f} MB",
              file=sys.stderr)
        files = ["locs.fpp", *files]
        for name, tool, arguments in workloads(files, scratch):
            times, outputs = [], []
            for tool_set in tool_sets:
                seconds, output = time_workload(
                    tool_set, tool, arguments, model, scratch / "out", runs
                )
                times.append(seconds)
                outputs.append(output)
            produced = [output for output in outputs if output is not None]
            if any(output != produced[0] for output in produced):
                print(f"note: {name}: the tool sets do not produce the same output",
                      file=sys.stderr)
            rows.append((name, times))
            print(f"timed {name}", file=sys.stderr)
    return rows


def _launchers(tool_set, scratch):
    """A directory that holds `fpp-locate-defs` of `tool_set`."""
    if not tool_set.multicall:
        return tool_set.path
    directory = scratch / "bin"
    directory.mkdir()
    launcher = directory / "fpp-locate-defs"
    launcher.write_text(f'#!/bin/sh\nexec "{tool_set.path}" locate-defs "$@"\n')
    launcher.chmod(0o755)
    return directory


def time_end_to_end(tool_sets, fprime):
    """Rows of (step, [seconds or None per tool set]) for the Ref deployment."""
    project = fprime / "TestDeploymentsProject"
    cache = project / "build-fprime-automatic-native"
    steps = [
        ("fprime-util generate",
         ["fprime-util", "generate", *os.environ.get("FPRIME_GENERATE_ARGS", "").split()]),
        ("fprime-util build", ["fprime-util", "build", "--all", "-j", str(os.cpu_count())]),
    ]
    rows = [(name, []) for name, _ in steps]
    for tool_set in tool_sets:
        if tool_set.multicall:
            sys.exit(f"error: --end-to-end: {tool_set.name} must be a directory")
        shutil.rmtree(cache, ignore_errors=True)
        environment = dict(os.environ, PATH=f"{tool_set.path}{os.pathsep}{os.environ['PATH']}")
        failed = False
        for (name, command), (_, times) in zip(steps, rows):
            if failed:
                times.append(None)
                continue
            start = time.perf_counter()
            result = subprocess.run(
                command, cwd=project, env=environment, capture_output=True, check=False
            )
            times.append(time.perf_counter() - start)
            if result.returncode != 0:
                sys.stderr.write(
                    f"{tool_set.name}: {name} failed:\n{result.stdout.decode()[-2000:]}\n"
                )
                times[-1] = None
                failed = True
            print(f"timed {name} with {tool_set.name}", file=sys.stderr)
        shutil.rmtree(cache, ignore_errors=True)
    return rows


def print_table(title, unit, scale, rows, tool_sets, markdown):
    """Print `rows` with the speed-up of the first tool set over the others."""
    names = [tool_set.name for tool_set in tool_sets]
    header = [title, *(f"{name} ({unit})" for name in names),
              *(f"{names[0]} vs {name}" for name in names[1:])]
    table = []
    for name, times in rows:
        cells = [name, *("failed" if t is None else f"{t * scale:.1f}" for t in times)]
        for other in times[1:]:
            known = times[0] is not None and other is not None
            cells.append(f"{other / times[0]:.1f}x" if known else "-")
        table.append(cells)
    if markdown:
        print("| " + " | ".join(header) + " |")
        print("| --- |" + " ---: |" * (len(header) - 1))
        for cells in table:
            print("| " + " | ".join(cells) + " |")
    else:
        widths = [max(len(row[i]) for row in [header, *table]) for i in range(len(header))]
        for cells in [header, *table]:
            print("  ".join(cell.ljust(width) for cell, width in zip(cells, widths)).rstrip())
    print()


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--runs", type=int, default=5, help="runs per tool workload")
    parser.add_argument("--tools", action="append", required=True, metavar="NAME=SPEC")
    parser.add_argument("--end-to-end", action="store_true",
                        help="also time fprime-util generate and build of Ref")
    parser.add_argument("--markdown", action="store_true", help="print Markdown tables")
    parser.add_argument("fprime", type=Path, help="a checkout of nasa/fprime")
    arguments = parser.parse_args()
    tool_sets = [ToolSet(spec) for spec in arguments.tools]
    fprime = arguments.fprime.resolve()
    rows = time_tools(tool_sets, fprime, arguments.runs)
    print_table("Tool", "ms", 1e3, rows, tool_sets, arguments.markdown)
    if arguments.end_to_end:
        rows = time_end_to_end(tool_sets, fprime)
        print_table("Ref deployment", "s", 1, rows, tool_sets, arguments.markdown)


if __name__ == "__main__":
    main()
