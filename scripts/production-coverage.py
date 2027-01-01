#!/usr/bin/env python3
"""Check that the inputs of the deletion and truncation checks of the syntax
differential (scripts/fuzz-syntax.py) exercise every production of the
grammar and every commit in it.

usage: scripts/production-coverage.py [-v] [--allow FILE] [<file or directory> ...]

-v prints every call with what was seen of it and, for a commit, an input
whose errors change without it (below target/production-coverage).

The calls of the grammar (fpp_parser/src/parser/grammar/*.rs) that accept a
token, commit to a result (`~!` in Parser.scala) or end a part of a sequence
are read from its source. The parser, built with the feature
`production-coverage`, then parses the corpus (default: the sources named in
scripts/syntax-productions.txt, and tests/corpus/syntax-productions-vectors,
which the differential leaves out: the pinned reference has no vectors), each
source with one token deleted and each source cut off before and after each
token: but for the vectors, the mutants that the differential compares with
the reference. The check fails unless

- every call succeeded in some input: the production is exercised;
- every commit failed in some input, and the errors of some input change
  when that one commit is left out: a production that loses the commit is
  reported by the differential.

A commit that no input can tell from its absence is listed in the file of
--allow (default conformance/unobservable-commits.txt) as `<file>:<production>
<text of the line>` (`<production>#2` for the second such line of a
production), with the reason in a comment. A listed commit that is observable
fails the check.
"""

import argparse
import importlib.util
import re
import subprocess
import sys
from pathlib import Path

from scratch import remove_tree

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "target" / "production-coverage"
VECTORS = ROOT / "tests" / "corpus" / "syntax-productions-vectors"
GRAMMAR = ROOT / "fpp_parser" / "src" / "parser" / "grammar"

# The calls that are recorded (fpp_parser/src/parser/coverage.rs)
COMMITS = r"commit|enclosed|list|after|after_keyword|opt_after|opt_after_keyword|opt_clause|name_after"
CALL = re.compile(rf"\balt!\(|\.(accept|keyword|scope|opt|rep|group|{COMMITS})\(")
COMMIT = re.compile(rf"\.({COMMITS})\(")
# The calls that commit twice: to what is between the brackets, which is a
# sequence wherever the grammar uses these (it cannot fail, so that commit is
# not checked), and to the closing bracket
TWICE = re.compile(r"\.(enclosed|list)\(")
LIST = re.compile(r"\.list\(")
FUNCTION = re.compile(r"^(    )(?:pub\(super\) )?fn (\w+)")


def load_fuzz():
    spec = importlib.util.spec_from_file_location("fuzz_syntax", ROOT / "scripts" / "fuzz-syntax.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def static_sites():
    """The calls of the grammar: site -> (production, text of the line, is a commit).

    The body of a helper that acts for its caller (`#[track_caller]`) has no
    calls of its own: they are recorded at the line of the caller.
    """
    sites = {}
    for path in sorted(GRAMMAR.glob("*.rs")):
        if path.name.endswith("_spec.rs"):
            continue
        name = str(path.relative_to(ROOT))
        production, helper, attribute = None, None, False
        for number, line in enumerate(path.read_text().splitlines(), 1):
            code = line.split("//")[0]
            if "track_caller" in code:
                attribute = True
                continue
            function = FUNCTION.match(code)
            if function:
                production = function.group(2)
                if attribute:
                    helper = function.group(1)
                attribute = False
            if helper is not None:
                if code.rstrip() == helper + "}":
                    helper = None
                continue
            if not CALL.search(code):
                continue
            commit = bool(COMMIT.search(code))
            sites[f"{name}:{number}"] = (production, code.strip(), commit and not LIST.search(code))
            if TWICE.search(code):
                sites[f"{name}:{number}:2"] = (production, code.strip(), True)
    return sites


def main():
    parser = argparse.ArgumentParser(usage=__doc__)
    parser.add_argument("-v", action="store_true")
    parser.add_argument("--allow", type=Path, default=ROOT / "conformance" / "unobservable-commits.txt")
    parser.add_argument("corpus", nargs="*", type=Path)
    args = parser.parse_args()

    fuzz = load_fuzz()
    files = []
    for path in args.corpus or [*fuzz.listed_sources(), VECTORS]:
        files.extend(sorted(path.rglob("*.fpp")) if path.is_dir() else [path])
    texts = [file.read_text(errors="replace") for file in files]
    remove_tree(OUT, ignore_errors=True)
    OUT.mkdir(parents=True)
    paths = []
    for mutant in fuzz.corpus_mutants(texts):
        paths.append(OUT / f"{len(paths):06}.fpp")
        paths[-1].write_text(mutant)

    subprocess.run(
        ["cargo", "build", "--release", "--quiet", "-p", "fpp_parser",
         "--features", "production-coverage", "--example", "production_coverage"],
        cwd=ROOT, check=True,
    )
    output = subprocess.run(
        [ROOT / "target" / "release" / "examples" / "production_coverage"],
        input="".join(f"{path}\n" for path in paths),
        capture_output=True, text=True, check=True,
    ).stdout
    seen, witnesses = {}, {}
    for line in output.splitlines():
        site, *flags = line.split()
        seen[site] = {flag for flag in flags if "/" not in flag}
        witnesses[site] = " ".join(flag for flag in flags if "/" in flag)

    sites = static_sites()
    allowed = set()
    if args.allow.exists():
        for line in args.allow.read_text().splitlines():
            if line.strip() and not line.startswith("#"):
                allowed.add(tuple(line.split(None, 1)))

    keys, count = {}, {}
    for site, (production, text, _) in sites.items():
        name = f"{Path(site.split(':')[0]).name}:{production}"
        if site.endswith(":2"):
            text = f"{text} closing"
        count[name, text] = count.get((name, text), 0) + 1
        nth = count[name, text]
        keys[site] = (name if nth == 1 else f"{name}#{nth}", text)

    def key(site):
        return keys[site]

    problems = []
    for site in seen:
        if site.startswith(str(GRAMMAR.relative_to(ROOT))) and site not in sites:
            problems.append(f"{site}: a recorded call that this script does not find in the source")
    used = set()
    for site, (_, text, commit) in sites.items():
        flags = seen.get(site, set())
        if "succeeded" not in flags:
            problems.append(f"{site}: not exercised: {text}")
        if not commit:
            continue
        if key(site) in allowed:
            used.add(key(site))
            if "observable" in flags:
                problems.append(f"{site}: listed in {args.allow.name}, but observable: {text}")
        elif "failed" not in flags:
            problems.append(f"{site}: the commit never fails: {' '.join(key(site))}")
        elif "observable" not in flags:
            problems.append(f"{site}: no input tells the commit from its absence: {' '.join(key(site))}")
    for file, text in sorted(allowed - used):
        problems.append(f"{args.allow.name}: no such commit in {file}: {text}")

    commits = sum(1 for _, _, commit in sites.values() if commit)
    print(
        f"production-coverage: {len(files)} sources, {len(paths)} inputs, "
        f"{len(sites)} calls, {commits} commits ({len(used)} listed as unobservable)"
    )
    if args.v:
        for site in sorted(sites):
            print(f"  {site} {' '.join(sorted(seen.get(site, set())))} {witnesses.get(site, '')}")
    for problem in problems:
        print(problem, file=sys.stderr)
    sys.exit(1 if problems else 0)


if __name__ == "__main__":
    main()
