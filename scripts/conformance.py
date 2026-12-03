#!/usr/bin/env python3
"""Run the reference FPP test suites, as written, against the Rust tools.

The reference tests live in the pinned nasa/fpp checkout (the `reference/fpp`
submodule) under `compiler/tools/<tool>/test`. Each suite is a `run` shell
script that calls the tools in `compiler/bin` and diffs their output against
checked-in reference output. This script

1. copies the reference `compiler` tree to a scratch directory, so that the
   submodule stays pristine;
2. links `compiler/bin/<tool>` to the Rust binaries;
3. executes every `run` script unmodified and collects the PASSED / FAILED
   line of each test;
4. runs the supplemental tests of this repository (`tests/supplemental`, see
   `scripts/supplemental.py`), whose ids start with `supplemental/`;
5. prints one pass matrix per tool for the reference suites and one for the
   supplemental tests, and compares the results with the checked-in baseline
   (`conformance/baseline.txt`): a test listed there must still pass.

Usage:
  scripts/conformance.py [--bin-dir DIR] [--tool TOOL ...] [--update-baseline]
"""

import argparse
import concurrent.futures
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

import supplemental

ROOT = Path(__file__).resolve().parent.parent
REFERENCE = ROOT / "reference" / "fpp" / "compiler"
BASELINE = ROOT / "conformance" / "baseline.txt"
SCRATCH = ROOT / "target" / "conformance" / "fpp"
ANSI_ESCAPE = re.compile(r"\x1b\[[0-9;]*m")
SUPPLEMENTAL = "supplemental/"
RESULT_LINE = re.compile(r"^(\S+)\s+(PASSED|FAILED)$")
SUITE_TIMEOUT_SECONDS = 1800


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--bin-dir", type=Path, default=ROOT / "target" / "release",
                        help="directory holding the tools under test (default: target/release)")
    parser.add_argument("--tool", action="append", default=[],
                        help="run only the suites of this tool, e.g. fpp-check (repeatable)")
    parser.add_argument("--update-baseline", action="store_true",
                        help="rewrite the baseline with the tests that pass now")
    parser.add_argument("--no-baseline", action="store_true",
                        help="only report; do not compare with the baseline (coverage runs)")
    parser.add_argument("--jobs", type=int, default=os.cpu_count(),
                        help="number of suites to run in parallel")
    parser.add_argument("--results", type=Path, default=ROOT / "target" / "conformance" / "results.txt",
                        help="where to write the status of every test")
    return parser.parse_args()


def prepare_scratch(bin_dir):
    """Copy the reference compiler tree and install the tools under test in it."""
    if not (REFERENCE / "tools.txt").exists():
        sys.exit(f"error: {REFERENCE} is empty; run: git submodule update --init")
    if SCRATCH.exists():
        shutil.rmtree(SCRATCH)
    compiler = SCRATCH / "compiler"
    shutil.copytree(REFERENCE, compiler, symlinks=True)
    tools = ["fpp"] + ["fpp-" + name for name in (REFERENCE / "tools.txt").read_text().split()]
    (compiler / "bin").mkdir()
    for tool in tools:
        binary = (bin_dir / tool).resolve()
        if not binary.exists():
            sys.exit(f"error: {binary} does not exist; build the tools first (cargo build --release)")
        (compiler / "bin" / tool).symlink_to(binary)
    return compiler


def find_suites(compiler, tools):
    """The `run` scripts of the reference tests, as (tool, script) pairs."""
    suites = []
    for script in sorted((compiler / "tools").glob("*/test/**/run")):
        tool = script.relative_to(compiler / "tools").parts[0]
        if not tools or tool in tools:
            suites.append((tool, script))
    return suites


def run_suite(compiler, tool, script):
    """Run one suite; return {test id: passed}."""
    suite = script.parent.relative_to(compiler / "tools" / tool / "test").as_posix()
    prefix = f"{tool}/{suite}/" if suite != "." else f"{tool}/"
    env = dict(os.environ, COMPILER_ROOT=str(compiler))
    env.pop("LOCAL_PATH_PREFIX", None)
    try:
        output = subprocess.run(
            ["./run"], cwd=script.parent, env=env, stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace",
            timeout=SUITE_TIMEOUT_SECONDS,
        ).stdout
    except subprocess.TimeoutExpired as timeout:
        output = timeout.stdout or ""
        if isinstance(output, bytes):
            output = output.decode(errors="replace")
    results = {}
    for line in output.splitlines():
        match = RESULT_LINE.match(ANSI_ESCAPE.sub("", line))
        if match:
            results[prefix + match.group(1)] = match.group(2) == "PASSED"
    if not results:
        # A suite that printed no test line (crash, timeout) counts as one failure
        results[prefix + "<suite>"] = False
    return results


def read_baseline():
    if not BASELINE.exists():
        return set()
    lines = BASELINE.read_text().splitlines()
    return {line for line in lines if line and not line.startswith("#")}


def write_baseline(results):
    passing = sorted(test for test, passed in results.items() if passed)
    header = [
        "# Reference tests that pass. Generated by scripts/conformance.py --update-baseline.",
        "# CI fails if a test listed here stops passing; add tests, never remove them.",
    ]
    BASELINE.write_text("\n".join(header + passing) + "\n")


def tool_of(test):
    """The tool that the test with id `test` exercises."""
    return test.removeprefix(SUPPLEMENTAL).split("/")[0]


def print_matrix(title, results):
    print(f"{title:<18}{'passed':>8}{'total':>8}")
    for tool in sorted({tool_of(test) for test in results}):
        statuses = [passed for test, passed in results.items() if tool_of(test) == tool]
        print(f"{tool:<18}{sum(statuses):>8}{len(statuses):>8}")
    print(f"{'all':<18}{sum(results.values()):>8}{len(results):>8}\n")


def main():
    args = parse_args()
    compiler = prepare_scratch(args.bin_dir)
    suites = find_suites(compiler, args.tool)
    results = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        for suite_results in pool.map(lambda suite: run_suite(compiler, *suite), suites):
            results.update(suite_results)

    print_matrix("reference tests", results)
    extra = {
        SUPPLEMENTAL + test: passed
        for test, passed in supplemental.run_all(args.bin_dir.resolve()).items()
        if not args.tool or tool_of(test) in args.tool
    }
    print_matrix("supplemental tests", extra)
    results.update(extra)

    args.results.parent.mkdir(parents=True, exist_ok=True)
    args.results.write_text("".join(
        f"{'PASSED' if passed else 'FAILED'} {test}\n" for test, passed in sorted(results.items())))
    print(f"Status of every test: {args.results}")


    if args.update_baseline:
        if args.tool:
            sys.exit("error: --update-baseline needs a full run (no --tool)")
        write_baseline(results)
        print(f"Baseline updated: {BASELINE}")
        return

    if args.no_baseline:
        return
    baseline = read_baseline()
    if args.tool:
        baseline = {test for test in baseline if tool_of(test) in args.tool}
    regressions = sorted(test for test in baseline if not results.get(test, False))
    new_passes = sorted(test for test, passed in results.items() if passed and test not in baseline)
    if new_passes:
        print(f"\n{len(new_passes)} tests pass that are not in the baseline; "
              "run with --update-baseline and commit the result.")
    if regressions:
        print(f"\n{len(regressions)} REGRESSIONS against the baseline:")
        for test in regressions:
            print(f"  {test}")
        sys.exit(1)
    print("\nNo regressions against the baseline.")


if __name__ == "__main__":
    main()
