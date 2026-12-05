#!/usr/bin/env python3
"""Audit of docs/SCALA-COLLECTIONS.md against a run of the reference tools.

usage: scripts/audit-scala-collections.py [--jobs N] [--keep DIR]

Runs the reference (Scala) tools under the Java agent
scripts/scala-audit/IterTrace.java on every supplemental test and on every
`.fpp` file of the reference test tree. The agent records each line of
`fpp.compiler` that calls a method of a Scala hashed or small `Set` or `Map`
other than a lookup or an insertion, whatever names the collection: a field,
a local variable, the result of a helper, a fold or a `for` comprehension.
The lines that iterate over, or derive a collection from, such a collection
and that no row of docs/SCALA-COLLECTIONS.md covers are printed; the exit
status is 1 if there are any. A new line needs a look at the reference, the
handling in fpp-rust if the order reaches output, and a row.

Needs a JDK >= 25 (`java.lang.classfile`): FPP_REF_JAVA, JAVA_HOME or PATH.
It takes about an hour on eight cores and is not part of CI: run it after
moving the reference pin (AGENTS.md).
"""

import argparse
import concurrent.futures
import os
import pathlib
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
REFERENCE_BIN = pathlib.Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target/reference/bin"))
AGENT_SOURCE = ROOT / "scripts/scala-audit/IterTrace.java"
AGENT_DIR = ROOT / "target/scala-audit"
DOCUMENT = ROOT / "docs/SCALA-COLLECTIONS.md"

# Tools and options run on each file of the reference test tree
CORPUS_TOOLS = [
    ("fpp-check", ["-u", "{out}/unconnected.txt"]),
    ("fpp-to-cpp", ["-d", "{out}", "-p", "."]),
    ("fpp-to-cpp", ["-d", "{out}", "-u", "-a"]),
    ("fpp-to-cpp", ["-d", "{out}", "-t"]),
    ("fpp-to-dict", ["-d", "{out}"]),
    ("fpp-to-layout", ["-d", "{out}"]),
    ("fpp-to-json", ["-d", "{out}", "-a"]),
    ("fpp-depend", []),
    ("fpp-locate-defs", []),
]

# Operations whose result does not depend on the order of the collection
ORDER_FREE = re.compile(
    r"\.(apply|get|contains|\$plus|size|getOrElse|updated|isEmpty|nonEmpty|from|newBuilder"
    r"|\$minus|incl|excl|removed|exists|forall|subsetOf|equals|hashCode|\$plus\$plus|lift"
    r"|isDefinedAt|applyOrElse|concat|union|diff|\$minus\$minus|removedAll|sum|count|toSet"
    r"|toMap)$"
)


def java_tool(name):
    """The path of a JDK tool: FPP_REF_JAVA, then JAVA_HOME, then PATH"""
    java = os.environ.get("FPP_REF_JAVA")
    if java:
        return str(pathlib.Path(java).with_name(name))
    home = os.environ.get("JAVA_HOME")
    return str(pathlib.Path(home) / "bin" / name) if home else name


def build_agent():
    """Compile the agent into a jar and return its path"""
    AGENT_DIR.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [java_tool("javac"), "-nowarn", "-d", str(AGENT_DIR), str(AGENT_SOURCE)], check=True
    )
    manifest = AGENT_DIR / "manifest.txt"
    manifest.write_text("Premain-Class: IterTrace\n")
    jar = AGENT_DIR / "itertrace.jar"
    classes = [path.name for path in AGENT_DIR.glob("IterTrace*.class")]
    subprocess.run(
        [java_tool("jar"), "cfm", str(jar), str(manifest), *classes], cwd=AGENT_DIR, check=True
    )
    return jar


def jobs():
    """The runs: (tool, arguments, directory, whether to run in a copy)"""
    for test in sorted((ROOT / "tests/supplemental").glob("*/*/")):
        if (test / "expected").exists():
            args = test / "args"
            yield test.parent.name, shlex.split(args.read_text()) if args.exists() else [], test, True
    for file in sorted((ROOT / "reference/fpp/compiler/tools").rglob("*.fpp")):
        for tool, options in CORPUS_TOOLS:
            yield tool, [*options, file.name], file.parent, False


def run(job, env):
    """Run one tool; its output does not matter, the agent writes the trace"""
    tool, args, directory, copy = job
    with tempfile.TemporaryDirectory() as scratch:
        cwd = directory
        if copy:
            cwd = pathlib.Path(scratch) / "test"
            shutil.copytree(directory, cwd, symlinks=True)
        args = [arg.replace("{out}", scratch) for arg in args]
        stdin = cwd / "stdin"
        try:
            subprocess.run(
                [str(REFERENCE_BIN / tool), *args],
                cwd=cwd,
                env=env,
                stdin=stdin.open() if stdin.exists() else subprocess.DEVNULL,
                capture_output=True,
                timeout=300,
                check=False,
            )
        except subprocess.TimeoutExpired:
            print(f"timeout: {tool} in {directory}", file=sys.stderr)


def covered_lines():
    """The lines that the rows of the document name: file -> [(first, last)]"""
    covered = {}
    site = r"`([A-Za-z-]+\.scala):(\d+)(?:-(\d+))?`((?:, `:\d+(?:-\d+)?`)*)"
    for match in re.finditer(site, DOCUMENT.read_text()):
        ranges = covered.setdefault(match.group(1), [])
        ranges.append((int(match.group(2)), int(match.group(3) or match.group(2))))
        for more in re.finditer(r":(\d+)(?:-(\d+))?", match.group(4)):
            ranges.append((int(more.group(1)), int(more.group(2) or more.group(1))))
    return covered


def traced_sites(trace):
    """The order-dependent operations of the trace: `File.scala:line` -> operations"""
    sites = {}
    for path in trace.glob("*.txt"):
        for line in path.read_text().splitlines():
            fields = line.split()
            # A line of another version of the agent (a kept directory)
            if len(fields) != 3:
                continue
            location, operation, method = fields
            # A builder fills a new collection: not an iteration
            if not method.endswith("buildTo") and not ORDER_FREE.search(operation):
                sites.setdefault(location, set()).add(operation.replace("immutable.", ""))
    return sites


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    parser.add_argument("--keep", type=pathlib.Path, help="keep the trace files in this directory")
    args = parser.parse_args()
    jar = build_agent()
    with tempfile.TemporaryDirectory() as scratch:
        trace = args.keep or pathlib.Path(scratch)
        trace.mkdir(parents=True, exist_ok=True)
        env = dict(os.environ, ITERTRACE_DIR=str(trace), JAVA_TOOL_OPTIONS=f"-javaagent:{jar}")
        env.pop("JDK_JAVA_OPTIONS", None)
        with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
            list(pool.map(lambda job: run(job, env), jobs()))
        sites = traced_sites(trace)
    covered = covered_lines()
    missing = []
    for location, operations in sites.items():
        file, line = location.split(":")
        # A statement of several lines is recorded at any of its lines
        ranges = covered.get(file, [])
        if not any(first - 1 <= int(line) <= last + 3 for first, last in ranges):
            missing.append((file, int(line), " ".join(sorted(operations))))
    for file, line, operations in sorted(missing):
        print(f"{file}:{line} {operations}")
    print(f"{len(sites)} sites, {len(missing)} without a row")
    sys.exit(1 if missing or not sites else 0)


if __name__ == "__main__":
    main()
