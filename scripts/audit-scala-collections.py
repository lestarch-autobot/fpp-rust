#!/usr/bin/env python3
"""Audit of docs/SCALA-COLLECTIONS.md against the reference tools.

usage: scripts/audit-scala-collections.py --static
       scripts/audit-scala-collections.py [--jobs N] [--every N] [--keep DIR]
       scripts/audit-scala-collections.py --trace DIR

Two enumerations of the lines of `fpp.compiler` that operate on a Scala `Set`
or `Map` other than by a lookup or an insertion, whatever names the
collection (a field, a local variable, the result of a helper, a fold or a
`for` comprehension). A line that no row of docs/SCALA-COLLECTIONS.md names
is printed and the exit status is 1: it needs a look at the reference, the
handling in fpp-rust if the order reaches output, and a row. A row covers
the lines it names and no others.

`--static` disassembles the classes of the reference jar (`javap`, any JDK)
and lists each call of a method of a `Set`/`Map` interface or class, or of a
type of the Scala library wide enough to hold one (`Iterable`,
`IterableOnce`, `Iterator`, a view), by the static type of the receiver. A
call on a wide type whose receiver is a sequence is listed with the reason
in scripts/scala-audit/sequences.txt, and a line of that file that names no
such call fails the run. It takes seconds, needs no input, and runs in CI.
It is not a proof of completeness: it does not follow a hashed collection
that was copied into a `List` and iterated later, and it does not list
`exists`, `forall`, `toSet`, `toMap` and the other operations of ORDER_FREE.

Without `--static` the reference tools run under the Java agent
scripts/scala-audit/IterTrace.java on every supplemental test and on every
`.fpp` file of the reference test tree; the agent records the lines that
reach a method of a hashed or small `Set` or `Map` class, with the class of
the receiver. This confirms the static list on the lines the corpus executes
(a call through a helper of the Scala library is charged to the right line)
and tells which lines were never reached with a hashed receiver (five or
more elements): on those the corpus cannot show a difference of order, and
they are printed as `small only`. `--every N` runs one job in N (CI runs a
sample so that the script keeps working); `--trace DIR` reads the traces
that an earlier run kept with `--keep DIR`; `--record` writes the counts and
the `small only` list of a full run to docs/SCALA-COLLECTIONS-RUN.txt.

The trace needs a JDK >= 25 (`java.lang.classfile`): FPP_REF_JAVA, JAVA_HOME
or PATH. A full run takes about an hour on eight cores: run it after moving
the reference pin (AGENTS.md).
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
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
REFERENCE_BIN = pathlib.Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target/reference/bin"))
AGENT_SOURCE = ROOT / "scripts/scala-audit/IterTrace.java"
AGENT_DIR = ROOT / "target/scala-audit"
DOCUMENT = ROOT / "docs/SCALA-COLLECTIONS.md"
RECORD = ROOT / "docs/SCALA-COLLECTIONS-RUN.txt"

# Tools and options run on each file of the reference test tree
CORPUS_TOOLS = [
    ("fpp-check", ["-u", "{out}/unconnected.txt"]),
    ("fpp-to-cpp", ["-d", "{out}", "-p", "."]),
    ("fpp-to-cpp", ["-d", "{out}", "-u", "-a"]),
    ("fpp-to-cpp", ["-d", "{out}", "-t"]),
    ("fpp-to-dict", ["-d", "{out}"]),
    ("fpp-to-layout", ["-d", "{out}"]),
    ("fpp-depend", []),
    ("fpp-locate-defs", []),
    ("fpp-locate-uses", []),
    ("fpp-syntax", ["-a", "-i"]),
    ("fpp-to-fpp", []),
    ("fpp-filenames", []),
    ("fpp-filenames", ["-t"]),
]

# Operations whose result does not depend on the order of the collection. A
# union (`++`, `concat`, `union`) is not one of them: the order of its result
# depends on the order and the history of both operands.
ORDER_FREE = re.compile(
    r"\.(apply|get|contains|\$plus|size|knownSize|getOrElse|updated|isEmpty|nonEmpty|from"
    r"|newBuilder|empty|\$minus|incl|excl|removed|exists|forall|subsetOf|equals|hashCode|lift"
    r"|isDefinedAt|applyOrElse|diff|\$minus\$minus|removedAll|sum|count|toSet|toMap"
    r"|withDefault|withDefaultValue|default|toString|<init>)$"
)

# The receivers of the static enumeration: the unsorted sets and maps and
# their views, and the types of the Scala library wide enough to hold one
# (a value declared `Iterable` may be a `Set`). `TreeMap`/`TreeSet` iterate
# in sorted order; `List`, `Seq` and `Vector` receivers are sequences.
STATIC_OWNER = re.compile(
    r"^(scala/collection/(immutable/)?(Set|Map|HashSet|HashMap|SetOps|MapOps|MapView|ListMap"
    r"|ListSet|Set\$Set\d|Map\$Map\d|IterableOnceOps|IterableOps|Iterable"
    r"|StrictOptimizedIterableOps|IterableOnce|Iterator|View|WithFilter|MapOps\$WithFilter"
    r"|IterableOps\$WithFilter)|scala/collection/mutable/(HashMap|HashSet|Map|Set|LinkedHashMap)"
    r"|java/util/.*(Map|Set))$"
)

# The calls of the static enumeration whose receiver has a wide type and is
# a sequence: one `File.scala:line reason` per line
SEQUENCES = ROOT / "scripts/scala-audit/sequences.txt"

# The classes of the trace that hold five or more elements
HASHED = re.compile(r"^Hash(Set|Map)\.")


def java_tool(name):
    """The path of a tool of the JDK that runs the reference: FPP_REF_JAVA,
    then JAVA_HOME, then the JDK of the `java` on PATH"""
    java = os.environ.get("FPP_REF_JAVA")
    if java:
        return str(pathlib.Path(java).with_name(name))
    home = os.environ.get("JAVA_HOME")
    if home:
        return str(pathlib.Path(home) / "bin" / name)
    java = shutil.which("java")
    sibling = pathlib.Path(java).resolve().with_name(name) if java else None
    return str(sibling) if sibling and sibling.exists() else name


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
    """Run one tool and return whether it ran; the agent writes the trace"""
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
        except (OSError, subprocess.TimeoutExpired) as error:
            print(f"not run: {tool} in {directory}: {error}", file=sys.stderr)
            return False
    return True


def run_reference(trace, every, workers):
    """Run one job in `every` under the agent, which writes into `trace`"""
    missing = sorted({tool for tool, _ in CORPUS_TOOLS if not (REFERENCE_BIN / tool).exists()})
    if missing:
        sys.exit(f"no {', '.join(missing)} in {REFERENCE_BIN}: run scripts/fetch-reference.sh")
    jar = build_agent()
    env = dict(os.environ, ITERTRACE_DIR=str(trace), JAVA_TOOL_OPTIONS=f"-javaagent:{jar}")
    env.pop("JDK_JAVA_OPTIONS", None)
    selected = [job for index, job in enumerate(jobs()) if index % every == 0]
    with concurrent.futures.ThreadPoolExecutor(workers) as pool:
        ran = sum(pool.map(lambda job: run(job, env), selected))
    print(f"{ran} of {len(selected)} runs of the reference", file=sys.stderr)
    if ran != len(selected):
        sys.exit("some runs of the reference failed to start or timed out")


def sequences():
    """The lines listed as sequences: {(file, line)}; each needs a reason"""
    listed = set()
    for line in SEQUENCES.read_text().splitlines():
        if line and not line.startswith("#"):
            site, _, reason = line.partition(" ")
            if not reason.strip():
                sys.exit(f"{SEQUENCES}: no reason for {site}")
            file, number = site.split(":")
            listed.add((file, int(number)))
    return listed


def covered_lines():
    """The lines that the rows of the document name: {(file, line)}"""
    covered = set()
    site = r"`([A-Za-z-]+\.scala):(\d+)(?:-(\d+))?`((?:, `:\d+(?:-\d+)?`)*)"
    for match in re.finditer(site, DOCUMENT.read_text()):
        ranges = [(match.group(2), match.group(3))]
        ranges += re.findall(r":(\d+)(?:-(\d+))?", match.group(4))
        for first, last in ranges:
            for line in range(int(first), int(last or first) + 1):
                covered.add((match.group(1), line))
    return covered


def traced_sites(trace):
    """The order-dependent operations of the trace: (file, line) -> {operation: receivers}"""
    sites = {}
    for path in trace.glob("*.txt"):
        for line in path.read_text().splitlines():
            location, operation, receiver = line.split()
            # A builder fills a new collection: not an iteration
            if receiver.endswith("buildTo") or ORDER_FREE.search(operation):
                continue
            file, line = location.split(":")
            operations = sites.setdefault((file, int(line)), {})
            operations.setdefault(operation.replace("immutable.", ""), set()).add(receiver[1:])
    return sites


def static_sites():
    """The order-dependent calls in the classes of the reference: (file, line) -> {operation}"""
    with tempfile.TemporaryDirectory() as scratch:
        with zipfile.ZipFile(REFERENCE_BIN / "fpp.jar") as jar:
            names = [name for name in jar.namelist() if re.match(r"fpp/.*\.class$", name)]
            jar.extractall(scratch, names)
        listing = subprocess.run(
            [java_tool("javap"), "-c", "-l", "-p", *names],
            cwd=scratch,
            capture_output=True,
            text=True,
            check=True,
        ).stdout
    call = re.compile(
        r"^\s+(\d+): invoke\w+\s+#\d+(?:,\s*\d+)?\s+// (?:Interface)?Method (\S+)\.\"?([^\s\":]+)\"?:",
        re.M,
    )
    sites = {}
    for unit in re.split(r"\n(?=Compiled from )", listing):
        source = re.match(r'Compiled from "(.*?)"', unit)
        for method in re.split(r"\n\n", unit) if source else []:
            # The table of a method: the first instruction of each line, ascending
            table = sorted((int(pc), int(line)) for line, pc in re.findall(r"line (\d+): (\d+)", method))
            for match in call.finditer(method):
                owner, name = match.group(2), match.group(3)
                operation = f"{owner.rsplit('/', 1)[-1]}.{name}"
                if not STATIC_OWNER.match(owner) or ORDER_FREE.search(operation):
                    continue
                lines = [line for pc, line in table if pc <= int(match.group(1))]
                if lines:
                    sites.setdefault((source.group(1), lines[-1]), set()).add(operation)
    return sites


def report(sites, listed=frozenset()):
    """Print the sites without a row and the stale lines of `listed`, the
    sites accounted for otherwise; return the number of both"""
    covered = covered_lines()
    missing = sorted(site for site in sites if site not in covered and site not in listed)
    for file, line in missing:
        print(f"{file}:{line} {' '.join(sorted(sites[file, line]))}")
    stale = sorted(site for site in listed if site not in sites or site in covered)
    for file, line in stale:
        print(f"{SEQUENCES.name}: {file}:{line} is not a call without a row")
    print(f"{len(sites)} sites, {len(listed) - len(stale)} sequences, {len(missing)} without a row")
    return len(missing) + len(stale)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--static", action="store_true", help="enumerate the calls in the jar")
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    parser.add_argument("--every", type=int, default=1, help="run one job in N")
    parser.add_argument("--keep", type=pathlib.Path, help="keep the trace files in this directory")
    parser.add_argument("--trace", type=pathlib.Path, help="read the trace files of this directory")
    parser.add_argument(
        "--record", action="store_true", help=f"write the result of a full run to {RECORD.name}"
    )
    args = parser.parse_args()
    if args.static:
        sites = static_sites()
        sys.exit(1 if report(sites, sequences()) or not sites else 0)
    with tempfile.TemporaryDirectory() as scratch:
        trace = args.trace or args.keep or pathlib.Path(scratch)
        if not args.trace:
            trace.mkdir(parents=True, exist_ok=True)
            run_reference(trace, args.every, args.jobs)
        sites = traced_sites(trace)
    small = []
    for (file, line), operations in sorted(sites.items()):
        receivers = set().union(*operations.values())
        if not any(HASHED.match(receiver) for receiver in receivers):
            small.append(f"small only: {file}:{line} {' '.join(sorted(operations))}")
    print("\n".join(small))
    missing = report(sites)
    if args.record:
        if args.every != 1:
            sys.exit("--record needs a full run")
        commit = (REFERENCE_BIN / "REFERENCE_COMMIT").read_text().strip()
        header = f"# scripts/audit-scala-collections.py --record, reference {commit}\n"
        counts = f"{len(sites)} sites, {missing} without a row\n"
        RECORD.write_text(header + counts + "".join(line + "\n" for line in small))
    sys.exit(1 if missing or not sites else 0)


if __name__ == "__main__":
    main()
