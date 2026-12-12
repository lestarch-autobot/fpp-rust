"""Run the reference test suites of nasa/fpp against a set of tools.

The suites are the `run` scripts under `compiler/tools/<tool>/test` of the
pinned checkout (`reference/fpp`). They run unmodified in a scratch copy whose
`compiler/bin` points at the tools under test.
"""

import concurrent.futures
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

from scratch import remove_tree

ROOT = Path(__file__).resolve().parent.parent
SUBMODULE = ROOT / "reference" / "fpp"
REFERENCE = SUBMODULE / "compiler"
SCRATCH = ROOT / "target" / "conformance" / "fpp"
ANSI_ESCAPE = re.compile(r"\x1b\[[0-9;]*m")
# `run` in test-utils.sh prints the test name padded to 74 columns, runs the
# test, then prints PASSED or FAILED. Output of the test may come in between.
TEST_START = re.compile(r"^(\S+) +(?=\S|$)")
TEST_NAME_WIDTH = 74
VERDICT = re.compile(r"(PASSED|FAILED)$")
SUITE_TIMEOUT_SECONDS = 1800


def tool_names():
    """The executables the reference suites call: `fpp` and `fpp-<name>`."""
    return ["fpp"] + ["fpp-" + name for name in (REFERENCE / "tools.txt").read_text().split()]


def check_submodule():
    """Fail unless the reference checkout is present and unmodified."""
    if not (REFERENCE / "tools.txt").exists():
        sys.exit(f"error: {REFERENCE} is empty; run: git submodule update --init")
    status = subprocess.run(
        ["git", "-C", str(SUBMODULE), "status", "--porcelain", "--ignored"],
        capture_output=True, text=True, check=True,
    ).stdout
    if status:
        sys.exit(f"error: {SUBMODULE} is modified; the reference tests must run as written:\n{status}")


def export_reference(commit, directory):
    """Write the `compiler` tree of the nasa/fpp commit `commit` below
    `directory` (emptied first); return it. None if the reference checkout
    does not have the commit."""
    remove_tree(directory, ignore_errors=True)
    directory.mkdir(parents=True)
    archive = subprocess.run(["git", "-C", str(SUBMODULE), "archive", commit, "--", "compiler"],
                             capture_output=True, check=False)
    if archive.returncode != 0:
        return None
    subprocess.run(["tar", "-x", "-C", str(directory)], input=archive.stdout, check=True)
    return directory / "compiler"


def prepare_scratch(bin_dir, reference=None):
    """Copy the reference compiler tree (the checkout, or the tree `reference`
    of another commit) and install the tools under test in it."""
    if reference is None:
        check_submodule()
    if SCRATCH.exists():
        remove_tree(SCRATCH)
    compiler = SCRATCH / "compiler"
    shutil.copytree(reference or REFERENCE, compiler, symlinks=True)
    (compiler / "bin").mkdir()
    for tool in tool_names():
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


def parse_results(output):
    """The {test name: passed} that the output of a `run` script reports."""
    results = {}
    current = None
    for line in output.splitlines():
        line = ANSI_ESCAPE.sub("", line)
        start = TEST_START.match(line)
        if start and start.end() >= TEST_NAME_WIDTH:
            current = start.group(1)
            line = line[start.end():]
        verdict = VERDICT.search(line)
        if current and verdict:
            results[current] = verdict.group(1) == "PASSED"
            current = None
    return results


def run_suite(compiler, tool, script):
    """Run one suite; return {test id: passed} for the tests that reported."""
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
    return {prefix + name: passed for name, passed in parse_results(output).items()}


def run_all(bin_dir, tools=(), jobs=None, reference=None):
    """Run the suites of `tools` (all by default); return {test id: passed}.
    The suites are those of the reference checkout, or of the compiler tree
    `reference` of another commit.

    Only tests that printed a verdict are in the result: a suite that dies
    part-way reports fewer tests. Compare with the manifest to find them.
    """
    compiler = prepare_scratch(bin_dir, reference)
    suites = find_suites(compiler, tools)
    results = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=jobs or os.cpu_count()) as pool:
        for suite_results in pool.map(lambda suite: run_suite(compiler, *suite), suites):
            results.update(suite_results)
    return results
