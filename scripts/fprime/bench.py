#!/usr/bin/env python3
"""Time the FPP tools of several tool sets on the model of F Prime.

usage: scripts/fprime/bench.py [--runs N] [--replay DIR] [--end-to-end] [--markdown]
                               --tools NAME=SPEC [--tools NAME=SPEC ...] <fprime>

A tool set SPEC is either a directory that holds the `fpp-*` executables, or
`multicall:<fpp>`: the single `fpp` executable of the nasa/fpp tools, run as
`fpp check ...` (the native image inside the `fprime-fpp` package), which
leaves out the Python launcher that the package puts in front of it.

  cargo build --release -p fpp
  scripts/fetch-reference.sh                      # the reference jar
  pip install fprime-fpp==4.0.0a3                 # the reference native image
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

Each number is the median wall-clock time of N runs (default 20), with the
fastest and the slowest run in parentheses; a speed-up is a ratio of medians.
The runs of the tool sets alternate (one run of each set, N times), so that a
change of the load of the machine reaches all of them. With --cold, the page
cache of the operating system is dropped before every run (Linux, and macOS
with `purge`; refused elsewhere; needs
`sudo` without a password). A tool set that fails a
workload reports `failed`; a note on standard error says when the tool sets
do not write the same files (tool sets of different FPP versions).

With --replay DIR, the tool runs that an F Prime build made are run again,
one process per run as in the build: DIR is the output of
`FPRIME_KEEP_CACHE=1 scripts/fprime/build.sh <fprime> <out> ref`, that is
<out>/ref, whose `fpp-invocations` hold the directory and the arguments of
every run (the build cache must still exist: the runs read its files). The
output options are pointed at a scratch directory. A row is the total time
of all recorded runs of one tool.

With --end-to-end, `fprime-util generate` and `fprime-util build` of the Ref
deployment are timed as well, --end-to-end-runs times (default 5) per tool
set, the tool sets alternating, with the tools of the set
first on PATH (a `multicall:` set cannot be timed this way: give the
directory that the package installs its launchers in instead). The build
compiles the generated C++, which costs the same for every tool set; the
difference between two tool sets is the time of the FPP tools.
FPRIME_GENERATE_ARGS holds extra arguments of `fprime-util generate`
(-DFPRIME_SKIP_TOOLS_VERSION_CHECK=ON for tools that do not report the
version that F Prime pins).
"""

import argparse
import platform
import os
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from statistics import median

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from scratch import remove_tree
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


# By `sys.platform`; `--cold` is refused elsewhere
DROP_PAGE_CACHE = {
    "linux": ["sh", "-c", "sync; echo 3 > /proc/sys/vm/drop_caches"],
    "darwin": ["sh", "-c", "sync; purge"],
}


def drop_page_cache():
    """Make the next process read its executable and its input from disk."""
    subprocess.run(["sudo", "-n", *DROP_PAGE_CACHE[sys.platform]], check=True)


def time_workload(tool_sets, tool, arguments, model, out, runs, cold):
    """Per tool set, the times in seconds of `runs` runs (None if the tool
    fails) and the output. The runs of the tool sets alternate."""
    times = [[] for _ in tool_sets]
    outputs = [None for _ in tool_sets]
    for _ in range(runs):
        for index, tool_set in enumerate(tool_sets):
            if times[index] is None:
                continue
            remove_tree(out, ignore_errors=True)
            out.mkdir()
            if cold:
                drop_page_cache()
            start = time.perf_counter()
            result = subprocess.run(
                tool_set.command(tool, arguments), cwd=model, capture_output=True, check=False
            )
            elapsed = time.perf_counter() - start
            if result.returncode != 0:
                sys.stderr.write(
                    f"{tool_set.name}: {tool} failed:\n{result.stderr.decode()[:2000]}\n"
                )
                times[index] = None
                continue
            times[index].append(elapsed)
            outputs[index] = (result.stdout, written(out))
    return times, outputs


def time_tools(tool_sets, fprime, runs, cold):
    """Rows of (workload, [times in seconds or None per tool set])."""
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
            times, outputs = time_workload(
                tool_sets, tool, arguments, model, scratch / "out", runs, cold
            )
            produced = [output for output in outputs if output is not None]
            if any(output != produced[0] for output in produced):
                print(f"note: {name}: the tool sets do not produce the same output",
                      file=sys.stderr)
            rows.append((name, times))
            print(f"timed {name}", file=sys.stderr)
    return rows


def recorded_runs(record, tool, scratch):
    """The (directory, arguments) of the runs of `tool` recorded below
    `record`, writing to `scratch` instead of the build cache."""
    files = "dmfgiu" if tool == "fpp-depend" else "n"
    runs = []
    for run in sorted((record / "fpp-invocations" / tool).glob("*/arguments")):
        directory, *arguments = run.read_text().split("\n")[:-1]
        if not Path(directory).is_dir():
            sys.exit(f"error: --replay: {directory} does not exist: build with FPRIME_KEEP_CACHE=1")
        for index, argument in enumerate(arguments[:-1]):
            if len(argument) == 2 and argument[0] == "-" and argument[1] in files:
                arguments[index + 1] = str(scratch / argument[1])
            elif argument == "-d":
                arguments[index + 1] = str(scratch)
        runs.append((directory, arguments))
    return runs


def time_replay(tool_sets, record, runs):
    """Rows of (tool and number of runs, [total times per tool set]): every
    recorded run of a tool, one process each."""
    rows = []
    with tempfile.TemporaryDirectory(prefix="fpp-bench-") as scratch:
        for tool in sorted(path.name for path in (record / "fpp-invocations").iterdir()):
            recorded = recorded_runs(record, tool, Path(scratch))
            times = [[] for _ in tool_sets]
            for _ in range(runs):
                for index, tool_set in enumerate(tool_sets):
                    start = time.perf_counter()
                    statuses = [
                        subprocess.run(tool_set.command(tool, arguments), cwd=directory,
                                       capture_output=True, check=False).returncode
                        for directory, arguments in recorded
                    ]
                    if any(statuses):
                        times[index] = None
                    elif times[index] is not None:
                        times[index].append(time.perf_counter() - start)
            rows.append((f"{tool}, {len(recorded)} runs", times))
            print(f"replayed {tool}", file=sys.stderr)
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


def time_end_to_end(tool_sets, fprime, runs):
    """Rows of (step, [times in seconds or None per tool set]) for the Ref
    deployment. The runs of the tool sets alternate."""
    project = fprime / "TestDeploymentsProject"
    cache = project / "build-fprime-automatic-native"
    steps = [
        ("fprime-util generate",
         ["fprime-util", "generate", *os.environ.get("FPRIME_GENERATE_ARGS", "").split()]),
        ("fprime-util build", ["fprime-util", "build", "--all", "-j", str(os.cpu_count())]),
    ]
    rows = [(name, [[] for _ in tool_sets]) for name, _ in steps]
    for tool_set in tool_sets:
        if tool_set.multicall:
            sys.exit(f"error: --end-to-end: {tool_set.name} must be a directory")
    for _ in range(runs):
        for index, tool_set in enumerate(tool_sets):
            remove_tree(cache, below=project, ignore_errors=True)
            environment = dict(os.environ, PATH=f"{tool_set.path}{os.pathsep}{os.environ['PATH']}")
            for (name, command), (_, times) in zip(steps, rows):
                if times[index] is None:
                    break
                start = time.perf_counter()
                result = subprocess.run(
                    command, cwd=project, env=environment, capture_output=True, check=False
                )
                times[index].append(time.perf_counter() - start)
                if result.returncode != 0:
                    sys.stderr.write(
                        f"{tool_set.name}: {name} failed:\n{result.stdout.decode()[-2000:]}\n"
                    )
                    for _, failed in rows[[n for n, _ in steps].index(name):]:
                        failed[index] = None
                print(f"timed {name} with {tool_set.name}", file=sys.stderr)
            remove_tree(cache, below=project, ignore_errors=True)
    return rows


def spread(times, scale):
    """`median (fastest-slowest)` of the times, or the one time."""
    if times is None:
        return "failed"
    if len(times) == 1:
        return f"{times[0] * scale:.1f}"
    return f"{median(times) * scale:.1f} ({min(times) * scale:.1f}-{max(times) * scale:.1f})"


def print_table(title, unit, scale, rows, tool_sets, markdown):
    """Print `rows` with the speed-up of the first tool set over the others."""
    names = [tool_set.name for tool_set in tool_sets]
    header = [title, *(f"{name} ({unit})" for name in names),
              *(f"{names[0]} vs {name}" for name in names[1:])]
    table = []
    for name, times in rows:
        cells = [name, *(spread(t, scale) for t in times)]
        for other in times[1:]:
            known = times[0] is not None and other is not None
            cells.append(f"{median(other) / median(times[0]):.1f}x" if known else "-")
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


def machine():
    """The processor and the operating system of this machine."""
    model = platform.processor() or platform.machine()
    cpuinfo = Path("/proc/cpuinfo")
    if cpuinfo.exists():
        names = [line.split(":", 1)[1].strip() for line in cpuinfo.read_text().splitlines()
                 if line.startswith("model name")]
        model = names[0] if names else model
    return f"{model}, {os.cpu_count()} CPUs, {platform.system()} {platform.release()}"


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--runs", type=int, default=20, help="runs per tool workload")
    parser.add_argument("--cold", action="store_true",
                        help="drop the page cache before every run")
    parser.add_argument("--tools", action="append", required=True, metavar="NAME=SPEC")
    parser.add_argument("--end-to-end", action="store_true",
                        help="also time fprime-util generate and build of Ref")
    parser.add_argument("--end-to-end-runs", type=int, default=5,
                        help="runs of generate and build per tool set")
    parser.add_argument("--replay", type=Path, metavar="DIR",
                        help="also run again every tool run recorded in this build.sh output")
    parser.add_argument("--markdown", action="store_true", help="print Markdown tables")
    parser.add_argument("fprime", type=Path, help="a checkout of nasa/fprime")
    arguments = parser.parse_args()
    if arguments.cold and sys.platform not in DROP_PAGE_CACHE:
        parser.error(f"--cold: no way known to drop the page cache on {sys.platform}")
    tool_sets = [ToolSet(spec) for spec in arguments.tools]
    fprime = arguments.fprime.resolve()
    print(f"machine: {machine()}; {arguments.runs} runs, "
          f"{'cold' if arguments.cold else 'warm'} page cache", file=sys.stderr)
    rows = time_tools(tool_sets, fprime, arguments.runs, arguments.cold)
    print_table("Tool", "ms", 1e3, rows, tool_sets, arguments.markdown)
    if arguments.replay:
        rows = time_replay(tool_sets, arguments.replay.resolve(), arguments.runs)
        print_table("Tool runs of the Ref build", "ms", 1e3, rows, tool_sets,
                    arguments.markdown)
    if arguments.end_to_end:
        rows = time_end_to_end(tool_sets, fprime, arguments.end_to_end_runs)
        print_table("Ref deployment", "s", 1, rows, tool_sets, arguments.markdown)


if __name__ == "__main__":
    main()
