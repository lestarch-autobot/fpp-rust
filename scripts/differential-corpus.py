#!/usr/bin/env python3
"""Differential test of the analysis tools on a corpus of FPP files.

usage: scripts/differential-corpus.py [--tools t1,t2] [--jobs N] <dir or file> ...
       scripts/differential-corpus.py --xml <dir or file> ...

For every `.fpp` file found (with `--xml`: for fpp-from-xml and every `.xml`
file), each tool runs once with the reference (Scala)
implementation and once with fpp-rust, in the directory of the file, and
standard output, standard error, the exit status and the files written are
compared byte for byte, the stack frames of a JVM exception apart (the lines
`<tab>at ...` and `<tab>... N more`, and no other line). A command that
either implementation does not finish in time differs. The command lines that
differ are printed, and what both implementations produced is kept below
target/differential-corpus; the exit status is 1 if there are any, or if no
command was compared.

Environment: FPP_REFERENCE_BIN (default target/reference/bin),
FPP_RUST_BIN (default target/release) and FPP_CORPUS_TIMEOUT (seconds that a
command may take, default 300).
"""

import argparse
import concurrent.futures
import hashlib
import os
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
REFERENCE_BIN = pathlib.Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target/reference/bin"))
RUST_BIN = pathlib.Path(os.environ.get("FPP_RUST_BIN", ROOT / "target/release"))
KEEP = ROOT / "target/differential-corpus"
TIMEOUT = float(os.environ.get("FPP_CORPUS_TIMEOUT", "300"))

# Tool name -> arguments before the input file. `@OUT@` is a scratch
# directory for the files the tool writes.
COMMANDS = {
    "fpp-check": [[], ["-u", "@OUT@/unconnected.txt"]],
    "fpp-depend": [
        [],
        [
            "-d", "@OUT@/direct.txt",
            "-f", "@OUT@/framework.txt",
            "-g", "@OUT@/generated.txt",
            "-i", "@OUT@/included.txt",
            "-m", "@OUT@/missing.txt",
            "-u", "@OUT@/unit-test.txt",
        ],
        ["-a", "-u", "@OUT@/unit-test.txt"],
    ],
    "fpp-filenames": [[], ["-u"], ["-u", "-a"], ["-t"], ["-t", "-u"]],
    "fpp-locate-defs": [[], ["-d", "/"]],
    "fpp-locate-uses": [[]],
    "fpp-to-cpp": [["-d", "@OUT@"]],
}
XML_COMMANDS = {"fpp-from-xml": [[]]}
FRAME = re.compile(rb"\tat |\t\.\.\. \d+ more$")


def run(binary, args, file, out, frames):
    """Run one implementation; return everything observable, with the stack
    frames of a JVM exception (the reference) or without them."""
    args = [arg.replace("@OUT@", out) for arg in args]
    env = {k: v for k, v in os.environ.items() if k != "JDK_JAVA_OPTIONS"}
    try:
        result = subprocess.run(
            [str(binary), *args, file.name],
            cwd=file.parent,
            env=env,
            capture_output=True,
            timeout=TIMEOUT,
        )
        status, stdout, stderr = result.returncode, result.stdout, result.stderr
    except subprocess.TimeoutExpired:
        status, stdout, stderr = "timeout", b"", b""
    files = {p.name: p.read_bytes() for p in sorted(pathlib.Path(out).iterdir())}
    stderr = stderr.replace(out.encode(), b"@OUT@")
    return status, stdout, stderr if frames else without_frames(stderr), files


def without_frames(stderr):
    """Drop the stack frames of a JVM exception: fpp-rust reproduces the
    exit status and the line with the exception message, not the frames."""
    lines = stderr.splitlines(keepends=True)
    return b"".join(line for line in lines if not FRAME.match(line.rstrip(b"\r\n")))


def compare(job):
    """Return a description of the difference for one command, or None."""
    tool, args, file = job
    with tempfile.TemporaryDirectory() as ref_out, tempfile.TemporaryDirectory() as rust_out:
        reference = run(REFERENCE_BIN / tool, args, file, ref_out, frames=False)
        rust = run(RUST_BIN / tool, args, file, rust_out, frames=True)
    if reference == rust and "timeout" not in (reference[0], rust[0]):
        return None
    parts = ["status", "stdout", "stderr", "files"]
    what = ", ".join(p for p, a, b in zip(parts, reference, rust) if a != b or a == "timeout")
    kept = keep(job, {"reference": reference, "rust": rust})
    return f"{tool} {' '.join(args)} {file}: {what} differ (kept in {kept})"


def keep(job, results):
    """Save what both implementations produced for `job`, so that a difference
    that does not reproduce can still be examined; return the directory."""
    tool, args, file = job
    digest = hashlib.sha256(repr((tool, args, str(file))).encode()).hexdigest()[:12]
    directory = KEEP / f"{tool}-{file.stem}-{digest}"
    for name, (status, stdout, stderr, files) in results.items():
        target = directory / name
        (target / "files").mkdir(parents=True, exist_ok=True)
        (target / "status").write_text(f"{status}\n")
        (target / "stdout").write_bytes(stdout)
        (target / "stderr").write_bytes(stderr)
        for file_name, content in files.items():
            (target / "files" / file_name).write_bytes(content)
    (directory / "command").write_text(f"{tool} {' '.join(args)} {file}\n")
    return directory.relative_to(ROOT)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("paths", nargs="+", type=pathlib.Path)
    parser.add_argument("--tools", default=",".join(COMMANDS))
    parser.add_argument("--xml", action="store_true", help="fpp-from-xml on .xml files")
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    options = parser.parse_args()
    commands, suffix = (XML_COMMANDS, "*.xml") if options.xml else (COMMANDS, "*.fpp")
    tools = commands if options.xml else options.tools.split(",")
    files = []
    for path in options.paths:
        path = path.resolve()
        files += sorted(path.rglob(suffix)) if path.is_dir() else [path]
    jobs = [
        (tool, args, file)
        for tool in tools
        for args in commands[tool]
        for file in files
    ]
    with concurrent.futures.ThreadPoolExecutor(options.jobs) as pool:
        differences = [d for d in pool.map(compare, jobs) if d]
    for difference in differences:
        print(difference)
    print(f"{len(jobs)} commands on {len(files)} files, {len(differences)} differ")
    if not jobs:
        print("no command was compared")
    return 1 if differences or not jobs else 0


if __name__ == "__main__":
    sys.exit(main())
