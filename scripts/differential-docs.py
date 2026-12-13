#!/usr/bin/env python3
"""Check fpp-rust on the FPP examples of the documentation of the reference:
the user's guide (reference/fpp/docs/users-guide) and the specification
(reference/fpp/docs/spec).

usage: scripts/differential-docs.py [-j N] [-v] [--no-reference]

The examples of the user's guide are extracted with the script of the guide
itself (docs/users-guide/scripts/extract.awk), as its `check.do` does: a
block `[source,fpp]` between lines of four dashes is a model that
`fpp-check built-in.fpp <block>` must accept, one between longer lines of
dashes is a model that it must reject. The blocks of the specification
(`[source,fpp]` in either case, between lines of dashes) are fragments of
models and have no such rule.

Three examples of the guide are headed `[source.fpp]` (a typo of the
reference: a period for the comma), so `extract.awk` and `check.do` leave
them out. They are extracted here and compared with the reference like the
others; the rule of `check.do` is not applied to them, as the guide itself
does not apply it.

Then fpp-check, fpp-syntax, fpp-syntax -a and fpp-to-fpp run on every block
with the reference (Scala) tools and with fpp-rust, and standard output,
standard error and the exit status are compared byte for byte
(--no-reference: only the rule of `check.do`, which needs no Java runtime).

Prints the number of blocks of each kind and the blocks that break a rule or
differ (with -v, the first lines of each difference); the exit status is 1 if
there are any, or if a kind has no block (the extraction found nothing).

Environment:
  FPP_REFERENCE_BIN  reference tools  (default: target/reference/bin)
  FPP_RUST_BIN       fpp-rust tools   (default: target/release)
"""

import argparse
import difflib
import os
import re
import shutil
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from scratch import remove_tree

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "reference" / "fpp" / "docs"
OUT = ROOT / "target" / "differential-docs"
REFERENCE_BIN = Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target/reference/bin"))
RUST_BIN = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target/release"))

# The definitions that `check.do` gives to every example of the guide
BUILT_IN = "built-in.fpp"
SPEC_BLOCK = re.compile(r"\[source,fpp\]", re.IGNORECASE)
# The header that extract.awk does not match
MISSPELLED_BLOCK = re.compile(r"\[source\.fpp\]")
DASHES = re.compile(r"-{4,}\s*$")


def extract_guide(mode):
    """The blocks of the guide that `check.do` extracts in `mode` (ok or
    err), as files below OUT/guide-<mode>."""
    directory = OUT / f"guide-{mode}"
    directory.mkdir(parents=True)
    guide = DOCS / "users-guide"
    for source in sorted(guide.glob("*.adoc")):
        subprocess.run(
            ["awk", "-f", str(guide / "scripts" / "extract.awk"), "-v", f"mode={mode}",
             "-v", f"path_prefix={directory}/{source.stem}_{mode}_", str(source)],
            check=True,
        )
    return sorted(directory.glob("*.fpp"))


def blocks_of(text, header):
    """The blocks of a source that follow a line matching `header`: (line,
    text) of each."""
    blocks = []
    lines = text.splitlines()
    index = 0
    while index < len(lines):
        if header.search(lines[index]) and index + 1 < len(lines) and DASHES.match(lines[index + 1]):
            start = index + 1
            end = start + 1
            while end < len(lines) and lines[end].strip() != lines[start].strip():
                end += 1
            blocks.append((start, "".join(line + "\n" for line in lines[start + 1:end])))
            index = end
        index += 1
    return blocks


def extract(kind, sources, header):
    """The blocks below the directory `sources` that `header` heads, as
    files below OUT/<kind>."""
    directory = OUT / kind
    directory.mkdir(parents=True)
    for source in sorted(sources.rglob("*.adoc")):
        name = "_".join(source.relative_to(sources).with_suffix("").parts)
        for line, text in blocks_of(source.read_text(encoding="utf-8"), header):
            (directory / f"{name}_{line}.fpp").write_text(text, encoding="utf-8")
    return sorted(directory.glob("*.fpp"))


def run(binary, arguments, directory):
    """The observable result of a tool: status, standard output and error."""
    env = {k: v for k, v in os.environ.items() if k != "JDK_JAVA_OPTIONS"}
    done = subprocess.run(
        [str(binary), *arguments], cwd=directory, env=env,
        stdin=subprocess.DEVNULL, capture_output=True, check=False,
    )
    return done.returncode, done.stdout, done.stderr


def describe(result):
    status, stdout, stderr = result
    return (f"status {status}\n--- stdout\n{stdout.decode(errors='replace')}"
            f"--- stderr\n{stderr.decode(errors='replace')}").splitlines()


def commands(file, guide):
    """The command lines compared on a block."""
    check = ["fpp-check", f"../{BUILT_IN}", file.name] if guide else ["fpp-check", file.name]
    return [check, ["fpp-syntax", file.name], ["fpp-syntax", "-a", file.name], ["fpp-to-fpp", file.name]]


def main():
    parser = argparse.ArgumentParser(usage=__doc__)
    parser.add_argument("-j", type=int, default=os.cpu_count())
    parser.add_argument("-v", action="store_true")
    parser.add_argument("--no-reference", action="store_true")
    options = parser.parse_args()

    if OUT.exists():
        remove_tree(OUT)
    OUT.mkdir(parents=True)
    shutil.copy(DOCS / "users-guide" / BUILT_IN, OUT / BUILT_IN)
    kinds = {"ok": extract_guide("ok"), "err": extract_guide("err"), "spec": extract("spec", DOCS / "spec", SPEC_BLOCK),
             "misspelled": extract("guide-misspelled", DOCS / "users-guide", MISSPELLED_BLOCK)}
    # The reference may correct the header: then extract.awk has the blocks
    failures = [f"no {kind} block was extracted" for kind, files in kinds.items()
                if not files and kind != "misspelled"]

    def check(job):
        kind, file = job
        status = run(RUST_BIN / "fpp-check", [f"../{BUILT_IN}", file.name], file.parent)[0]
        if kind == "ok" and status != 0:
            return [f"{file.relative_to(OUT)}: fpp-check rejects a block that the guide says is correct"]
        if kind == "err" and status == 0:
            return [f"{file.relative_to(OUT)}: fpp-check accepts a block that the guide says is in error"]
        return []

    def compare(job):
        kind, file, command = job
        ours = run(RUST_BIN / command[0], command[1:], file.parent)
        theirs = run(REFERENCE_BIN / command[0], command[1:], file.parent)
        if ours == theirs:
            return []
        text = [f"{file.relative_to(OUT)}: {' '.join(command)} differs from the reference"]
        if options.v:
            diff = difflib.unified_diff(describe(theirs), describe(ours), "reference", "fpp-rust", lineterm="")
            text.extend(list(diff)[:40])
        return text

    with ThreadPoolExecutor(options.j) as pool:
        ruled = [(kind, file) for kind in ("ok", "err") for file in kinds[kind]]
        for result in pool.map(check, ruled):
            failures.extend(result)
        compared = 0
        if not options.no_reference:
            jobs = [
                (kind, file, command)
                for kind, files in kinds.items() for file in files
                for command in commands(file, kind != "spec")
            ]
            compared = len(jobs)
            for result in pool.map(compare, jobs):
                failures.extend(result)

    print(f"user's guide: {len(kinds['ok'])} blocks that must pass, {len(kinds['err'])} that must fail, "
          f"{len(kinds['misspelled'])} headed [source.fpp]; "
          f"specification: {len(kinds['spec'])} blocks; {compared} command lines compared with the reference")
    for failure in failures:
        print(failure)
    if failures:
        sys.exit(1)
    print("no block breaks the rule of the guide" + ("" if options.no_reference else " or differs from the reference"))


if __name__ == "__main__":
    main()
