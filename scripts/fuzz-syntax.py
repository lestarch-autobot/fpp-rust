#!/usr/bin/env python3
"""Compare the syntax errors of fpp-rust with the ones of the reference
(Scala) implementation on mutated FPP sources.

usage: scripts/fuzz-syntax.py [--seed S] [--count N] [-j N] [-v] <file or directory> ...

Each mutant is a source file of the corpus with one token deleted, replaced,
duplicated or inserted, or with the file cut off at a token. The mutants are
written to target/fuzz-syntax and compared with
scripts/differential-syntax.py (fpp-syntax, standard output, standard error
and exit status). The same seed gives the same mutants.
"""

import argparse
import random
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "target" / "fuzz-syntax"

# Comments and annotations to the end of the line, strings, words, numbers,
# newlines, arrows and single symbols
TOKEN = re.compile(
    r'#[^\n]*|@<?[^\n]*|"""(?:.|\n)*?"""|"(?:\\.|[^"\\\n])*"|[A-Za-z_$][A-Za-z_0-9]*'
    r"|0[xX][0-9a-fA-F]+|[0-9]+(?:\.[0-9]+)?|\n|->|[^\sA-Za-z_0-9]"
)


def tokens(text):
    """The spans of the tokens of `text`."""
    return [match.span() for match in TOKEN.finditer(text)]


def mutate(rng, text, pool):
    """`text` with one random change at a token."""
    spans = tokens(text)
    if not spans:
        return text
    start, end = rng.choice(spans)
    kind = rng.choice(["delete", "replace", "duplicate", "insert", "cut", "cut after"])
    if kind == "delete":
        return text[:start] + text[end:]
    if kind == "replace":
        return text[:start] + rng.choice(pool) + text[end:]
    if kind == "duplicate":
        return text[:end] + " " + text[start:end] + text[end:]
    if kind == "insert":
        return text[:start] + rng.choice(pool) + " " + text[start:]
    if kind == "cut":
        return text[:start]
    return text[:end]


def main():
    parser = argparse.ArgumentParser(usage=__doc__)
    parser.add_argument("--seed", type=int, default=0)
    parser.add_argument("--count", type=int, default=500)
    parser.add_argument("-j", type=int)
    parser.add_argument("-v", action="store_true")
    parser.add_argument(
        "--allow-reference-crashes", action="store_true",
        help="see scripts/differential-syntax.py",
    )
    parser.add_argument("corpus", nargs="+", type=Path)
    args = parser.parse_args()

    files = []
    for path in args.corpus:
        files.extend(sorted(path.rglob("*.fpp")) if path.is_dir() else [path])
    texts = [file.read_text(errors="replace") for file in files]
    texts = [text for text in texts if text.strip()]
    if not texts:
        sys.exit("no FPP source in the corpus")
    pool = sorted({text[start:end] for text in texts for start, end in tokens(text)})

    rng = random.Random(args.seed)
    shutil.rmtree(OUT, ignore_errors=True)
    OUT.mkdir(parents=True)
    for i in range(args.count):
        mutant = mutate(rng, rng.choice(texts), pool)
        (OUT / f"{args.seed}-{i:05}.fpp").write_text(mutant)

    command = [sys.executable, str(ROOT / "scripts" / "differential-syntax.py")]
    if args.j:
        command += ["-j", str(args.j)]
    if args.v:
        command.append("-v")
    if args.allow_reference_crashes:
        command.append("--allow-reference-crashes")
    command += ["fpp-syntax", "--", str(OUT)]
    sys.exit(subprocess.run(command, check=False).returncode)


if __name__ == "__main__":
    main()
