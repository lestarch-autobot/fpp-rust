#!/usr/bin/env python3
"""Compare the syntax errors of fpp-rust with the ones of the reference
(Scala) implementation on mutated FPP sources.

usage: scripts/fuzz-syntax.py [--seed S] [--count N] [--deletions | --truncations | --changes | --lexer-errors | --lexer-includes | --code-points] [-j N] [-v] [--productions] [<file or directory> ...]

Each mutant is a source file of the corpus with one token deleted, replaced,
duplicated or inserted, or with the file cut off at a token. The mutants are
written to target/fuzz-syntax and compared with
scripts/differential-syntax.py (fpp-syntax, standard output, standard error
and exit status). The same seed gives the same mutants.

With --deletions the mutants are not random: each token of each source file,
and of the file without its annotations, is deleted in turn. A production that commits where the reference does not
(or the reverse) then reports a different error for the token after the
commit, so this is the check of the error selection of every production the
corpus uses (scripts/test-syntax-differential.sh plants such a defect).
With --truncations each source file is cut off before and after each of its
tokens: the errors at the end of the input. With --changes each token is in
turn duplicated, replaced by a token of the corpus, preceded by one, and
swapped with the next token (the tokens chosen by the seed), and each
space, comma and semicolon is replaced by a newline, each newline by a space.

With --lexer-errors the inputs are not mutants and need no corpus: every
sequence of up to three of the pieces of text that the lexer treats apart
(each of its errors, a token, a newline, a comment, a space, a line
continuation), and --count longer sequences chosen by the seed. The lexer of
the reference stops at some errors when it has read no token yet, so which
errors it reports depends on the pieces before them.

With --lexer-includes each input includes two files, and the tool is
fpp-check: every pair of the pieces and of a few longer texts (two errors of
the lexer, an error of the parser, a definition), included one after the
other, the first inside a module, and the first through a third file. The
reference stops at the first file that fails, so no error of the second file
is reported after one of the first. The included files are *.fppi, which
scripts/differential-syntax.py does not run on.

With --code-points the inputs hold every character of the Basic Multilingual
Plane, and one in 257 of the others, after a floating-point, an integer and
a hexadecimal number, inside an identifier and in place of one: the
character classes of the Java runtime, which the lexer of the reference asks
for the parts of an identifier (fpp_lexer/src/identifier_part.rs).

scripts/production-coverage.py checks that these three sets of mutants of
the sources named in scripts/syntax-productions.txt (--productions) exercise
every production of the grammar and every commit in it.
"""

import argparse
import itertools
import random
import re
import subprocess
import sys
from pathlib import Path

from scratch import remove_tree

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


def listed_sources():
    """The sources named in scripts/syntax-productions.txt."""
    lines = (ROOT / "scripts" / "syntax-productions.txt").read_text().splitlines()
    return [ROOT / line for line in lines if line.strip() and not line.startswith("#")]


def unannotated(texts):
    """The texts, and each annotated one without its annotations. An
    annotation commits to the element that follows it, which hides the
    commits at the start of that element."""
    plain = ("".join(re.split(r"@<?[^\n]*", text)) for text in texts)
    return list(dict.fromkeys([*texts, *plain]))


def deletions(texts):
    """Each text with each of its tokens deleted in turn."""
    return (text[:start] + text[end:] for text in texts for start, end in tokens(text))


def truncations(texts):
    """Each text cut off before and after each of its tokens."""
    return (text[:cut] for text in texts for span in tokens(text) for cut in span)


def token_pool(texts):
    """The different tokens of the texts."""
    return sorted({text[start:end] for text in texts for start, end in tokens(text)})


def changes(texts, seed=0):
    """Each text with each of its tokens in turn duplicated, replaced by a
    token of the texts, preceded by one, and swapped with the next token."""
    rng = random.Random(seed)
    pool = token_pool(texts)
    for text in texts:
        spans = tokens(text)
        for (start, end), (next_start, next_end) in zip(spans, spans[1:] + [(len(text),) * 2]):
            yield text[:end] + " " + text[start:end] + text[end:]
            yield text[:start] + rng.choice(pool) + text[end:]
            yield text[:start] + rng.choice(pool) + " " + text[start:]
            yield (
                text[:start] + text[next_start:next_end] + text[end:next_start]
                + text[start:end] + text[next_end:]
            )
        # The separators of elements: a newline for a space, and the reverse;
        # a newline for a comma or a semicolon
        for match in re.finditer(r"[ \n,;]", text):
            other = " " if match.group() == "\n" else "\n"
            yield text[: match.start()] + other + text[match.end() :]


# An error after which the lexer of the reference has no token (the first
# three), its other errors, and what may come before an error
PIECES = [
    "<", ">", '"a', "$", "~", "\t", "\\ x", "0x",
    "\\\n", "\n", "# c\n", " ", "a", "@ a\n",
]
MORE_PIECES = ["<<", "$a", "1", "}", "\f", '"a"', "\r\n", '"""a', "1a", "@< a\n"]


def lexer_errors(rng, count):
    """Sequences of the pieces: all of up to three, and `count` longer ones"""
    for length in (1, 2, 3):
        for pieces in itertools.product(PIECES, repeat=length):
            yield "".join(pieces)
    for _ in range(count):
        yield "".join(rng.choices(PIECES + MORE_PIECES, k=rng.randint(4, 8)))


# The texts of an included file: the pieces, two errors of the lexer, an
# error of the parser, and a definition
INCLUDED = PIECES + ["~ ~", "a <", "<\n~", "constant = 1", "constant a = 1", ""]


def lexer_includes(out):
    """Write the included files to `out` and return the inputs: each pair
    of them included in three ways"""
    for i, text in enumerate(INCLUDED):
        (out / f"{i:02}.fppi").write_text(text, newline="")
        (out / f"{i:02}-nested.fppi").write_text(f'include "{i:02}.fppi"\n', newline="")
    for first, second in itertools.product(range(len(INCLUDED)), repeat=2):
        a, b = f'include "{first:02}.fppi"', f'include "{second:02}.fppi"'
        yield f"{a}\n{b}\n"
        yield f"module M {{\n  {a}\n}}\n{b}\n"
        yield f'include "{first:02}-nested.fppi"\n{b}\n'


def code_points():
    """One input for every 256 characters of the Basic Multilingual Plane
    (but the surrogates), and for one in 257 of the other planes"""
    def lines(points):
        return "".join(
            f"constant a = 1.0{c}\nconstant a = 1{c}\nconstant a = 0x1{c}\n"
            f"constant a{c} = 1\nconstant {c} = 1\n"
            for c in map(chr, points)
        )

    for block in range(0, 0x10000, 0x100):
        if not 0xD800 <= block < 0xE000:
            yield lines(range(block, block + 0x100))
    others = list(range(0x10000, 0x110000, 257))
    for i in range(0, len(others), 0x100):
        yield lines(others[i : i + 0x100])


def corpus_mutants(texts):
    """The inputs of --deletions, --truncations and --changes (seed 0), and
    the texts themselves."""
    texts = unannotated(texts)
    yield from texts
    yield from deletions(texts)
    yield from truncations(texts)
    yield from changes(texts)


def main():
    parser = argparse.ArgumentParser(usage=__doc__)
    parser.add_argument("--seed", type=int, default=0)
    parser.add_argument("--count", type=int, default=500)
    parser.add_argument("--deletions", action="store_true")
    parser.add_argument("--truncations", action="store_true")
    parser.add_argument("--changes", action="store_true")
    parser.add_argument("--lexer-errors", action="store_true")
    parser.add_argument("--lexer-includes", action="store_true")
    parser.add_argument("--code-points", action="store_true")
    parser.add_argument("-j", type=int)
    parser.add_argument("-v", action="store_true")
    parser.add_argument(
        "--allow-reference-crashes", action="store_true",
        help="see scripts/differential-syntax.py",
    )
    parser.add_argument(
        "--productions", action="store_true",
        help="the corpus is the sources named in scripts/syntax-productions.txt",
    )
    parser.add_argument("corpus", nargs="*", type=Path)
    args = parser.parse_args()
    if args.productions:
        args.corpus += listed_sources()

    files = []
    for path in args.corpus:
        files.extend(sorted(path.rglob("*.fpp")) if path.is_dir() else [path])
    texts = [file.read_text(errors="replace") for file in files]
    texts = [text for text in texts if text.strip()]
    if not texts and not (args.lexer_errors or args.lexer_includes or args.code_points):
        sys.exit("no FPP source in the corpus")
    pool = token_pool(texts)

    rng = random.Random(args.seed)
    remove_tree(OUT, ignore_errors=True)
    OUT.mkdir(parents=True)
    if args.deletions or args.truncations or args.changes:
        texts = unannotated(texts)
    if args.code_points:
        mutants = code_points()
    elif args.lexer_includes:
        mutants = lexer_includes(OUT)
    elif args.lexer_errors:
        mutants = lexer_errors(rng, args.count)
    elif args.deletions:
        mutants = deletions(texts)
    elif args.truncations:
        mutants = truncations(texts)
    elif args.changes:
        mutants = changes(texts, args.seed)
    else:
        mutants = (mutate(rng, rng.choice(texts), pool) for _ in range(args.count))
    for i, mutant in enumerate(dict.fromkeys(mutants)):
        (OUT / f"{args.seed}-{i:05}.fpp").write_text(mutant, encoding="utf-8", newline="")

    command = [sys.executable, str(ROOT / "scripts" / "differential-syntax.py")]
    if args.j:
        command += ["-j", str(args.j)]
    if args.v:
        command.append("-v")
    if args.allow_reference_crashes:
        command.append("--allow-reference-crashes")
    command += ["fpp-check" if args.lexer_includes else "fpp-syntax", "--", str(OUT)]
    sys.exit(subprocess.run(command, check=False).returncode)


if __name__ == "__main__":
    main()
