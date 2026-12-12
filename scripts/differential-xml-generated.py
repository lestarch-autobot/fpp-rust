#!/usr/bin/env python3
"""`fpp-from-xml` against the reference on the documents of the generators
of scripts/xml-generators (XML syntax, F Prime XML semantics, malformed
multi-byte input, white space in attribute values).

usage: scripts/differential-xml-generated.py [--seed N] [--syntax N]
           [--semantics N] [--charsets N] [--attributes N] [--identifiers N] [--keep DIR]

Runs each generator with the seed, then both tools on every case, each in a
fresh copy of the case at the same path. The exit status, the standard
output, the standard error and the files in the directory afterwards must be
identical; where the reference ends with a JVM stack trace, ours must be its
first line and nothing else (the one rule of scripts/supplemental.py).

Needs the reference tools (scripts/fetch-reference.sh) and a release build.
Exit status: 0 if every case agrees, 1 otherwise.
"""

import argparse
import os
import shlex
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from scratch import remove_tree
import supplemental

ROOT = Path(__file__).resolve().parent.parent
RUST = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target" / "release")) / "fpp-from-xml"
SCALA = Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target" / "reference" / "bin")) / "fpp-from-xml"
GENERATORS = ROOT / "scripts" / "xml-generators"


def snapshot(directory):
    return {path.relative_to(directory).as_posix(): path.read_bytes() if path.is_file() else None
            for path in sorted(directory.rglob("*"))}


def run(tool, case, work):
    """Status, output, error and files of `tool` on a copy of `case`."""
    if work.exists():
        remove_tree(work)
    shutil.copytree(case, work, ignore=shutil.ignore_patterns("args"))
    environment = dict(os.environ, LC_ALL="C.UTF-8")
    environment.pop("JDK_JAVA_OPTIONS", None)
    arguments = shlex.split((case / "args").read_text())
    try:
        result = subprocess.run([str(tool), *arguments], cwd=work, env=environment,
                                stdin=subprocess.DEVNULL, capture_output=True, timeout=600, check=False)
    except subprocess.TimeoutExpired:
        return "timeout", b"", b"", {}
    return result.returncode, result.stdout, result.stderr, snapshot(work)


def agree(scala, rust):
    if scala == rust:
        return True
    message = supplemental.jvm_trace_message(scala[2])
    expected = (scala[0], scala[1], supplemental.JVM_TRACE + message + b"\n", scala[3]) if message else None
    return rust == expected


def compare(arguments):
    case, scratch = arguments
    work = scratch / case.name
    scala = run(SCALA, case, work)
    rust = run(RUST, case, work)
    remove_tree(work, ignore_errors=True)
    return case, scala, rust


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--syntax", type=int, default=300, help="documents of the syntax generator")
    parser.add_argument("--semantics", type=int, default=300, help="documents of the semantics generator")
    parser.add_argument("--charsets", type=int, default=2, help="documents for each charset")
    parser.add_argument("--attributes", type=int, default=300, help="documents of the attributes generator")
    parser.add_argument("--identifiers", type=int, default=300, help="documents of the identifiers generator")
    parser.add_argument("--keep", help="directory to write the cases to (default: temporary)")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as temporary:
        cases_dir = Path(args.keep or temporary) / "cases"
        scratch = Path(temporary) / "work"
        scratch.mkdir()
        for name, count in (("syntax", args.syntax), ("semantics", args.semantics), ("charsets", args.charsets),
                            ("attributes", args.attributes), ("identifiers", args.identifiers)):
            if count:
                subprocess.run([sys.executable, str(GENERATORS / f"{name}.py"), str(args.seed), str(count),
                                str(cases_dir / name)], check=True)
        cases = sorted(case for case in cases_dir.glob("*/*") if (case / "args").is_file())
        different = 0
        with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
            for case, scala, rust in pool.map(compare, [(case, scratch) for case in cases]):
                if not agree(scala, rust):
                    different += 1
                    print(f"DIFFERENT {case.relative_to(cases_dir)}")
                    for what, first, second in zip(("status", "stdout", "stderr", "files"), scala, rust):
                        if first != second:
                            print(f"  {what}: reference {str(first)[:400]}\n  {what}: ours      {str(second)[:400]}")
        print(f"seed {args.seed}: {len(cases)} cases, {different} differences")
        sys.exit(1 if different else 0)


if __name__ == "__main__":
    main()
