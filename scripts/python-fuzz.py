#!/usr/bin/env python3
"""Parse, analyze, visit and drop half-finished and very long FPP in the Python bindings.

usage: scripts/python-fuzz.py [--seed S] [--count N]

The inputs are the mutants of `lsp-fuzz.py` (a source file of the test suites
after the edits of an editor session) and chains of operators, selections,
brackets and nested definitions of 1,000 to 300,000 elements. For each one
an interpreter with the `fpp` package parses and analyzes it, walks the tree
with an `AstVisitor`, takes the `repr` of its first member and drops every
object. A Python exception is an answer; an interpreter that is killed by a
signal (a stack overflow in the extension), a Rust panic or no answer within
the time limit fails the run, and the input is printed.

The same seed gives the same inputs.
"""

import argparse
import importlib.util
import json
import random
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
# Seconds for the inputs of one interpreter
TIMEOUT = 600

# What the interpreter under test runs: the inputs are in the file `argv[1]`,
# and it reports the index of each input before and after it handles it
WORKER = r"""
import gc, json, sys
import fpp

class Visitor(fpp.AstVisitor):
    pass

def handle(text):
    tree = fpp.parse(source=text)
    for unit in tree.units:
        Visitor().visit(unit)
        for member in unit.members[:1]:
            repr(member)
    model = fpp.analyze(source=text)
    model.has_errors, len(model.diagnostics)
    del tree, model
    gc.collect()

for index, text in enumerate(json.load(open(sys.argv[1]))):
    print("begin", index, flush=True)
    try:
        handle(text)
    except Exception as error:
        # A Rust panic is not an `Exception`: it ends the interpreter
        print("raised", index, type(error).__name__, flush=True)
    print("end", index, flush=True)
"""


def chains(rng):
    """Long inputs of every shape that nests or repeats."""
    texts = []
    for length in [1_000, 1_100, 20_000, rng.randrange(2_000, 100_000), 300_000]:
        texts += [
            "constant a = 1" + " + 1" * length + "\n",
            "constant a = 1" + " * 1" * length + "\n",
            "constant a = a" + ".b" * length + "\n",
            "constant a = a" + "[0]" * length + "\n",
            "constant a = " + "-" * length + "1\n",
            "type T = A" + ".B" * length + "\n",
        ]
    for depth in [1_000, 20_000]:
        texts += [
            "constant a = " + "(" * depth + "1" + ")" * depth + "\n",
            "constant a = " + "[" * depth + "1" + "]" * depth + "\n",
            "module M {" * depth + "}" * depth + "\n",
            "constant a = " + "(" * depth + "\n",
        ]
    return texts


def run(inputs, scratch):
    """The inputs that the interpreter did not survive, with the reason."""
    deaths = []
    path = Path(scratch) / "inputs.json"
    first = 0
    while first < len(inputs):
        path.write_text(json.dumps(inputs[first:]))
        try:
            worker = subprocess.run([sys.executable, "-c", WORKER, str(path)], cwd=scratch,
                                    capture_output=True, text=True, timeout=TIMEOUT)
            why = f"exit status {worker.returncode}: {worker.stderr[-300:]}"
            lines = worker.stdout.split("\n")
            status = worker.returncode
        except subprocess.TimeoutExpired as expired:
            why = f"no answer in {TIMEOUT} seconds"
            lines = (expired.stdout or b"").decode().split("\n")
            status = None
        done = sum(line.startswith("end ") for line in lines)
        if status == 0 and done == len(inputs) - first:
            break
        # The input that was begun and not ended killed the interpreter
        deaths.append((first + done, why))
        first += done + 1
    return deaths


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--count", type=int, default=1500, help="mutants to try")
    args = parser.parse_args()

    spec = importlib.util.spec_from_file_location("lsp_fuzz", Path(__file__).with_name("lsp-fuzz.py"))
    lsp_fuzz = importlib.util.module_from_spec(spec)
    sys.path.insert(0, str(Path(__file__).parent))
    spec.loader.exec_module(lsp_fuzz)

    corpus = sorted((REPO / "fpp_analysis/tests").rglob("*.fpp"))
    corpus += sorted((REPO / "reference/fpp/compiler/tools").glob("fpp-*/test/**/*.fpp"))
    if not corpus:
        sys.exit("error: no .fpp files to mutate")
    rng = random.Random(args.seed)
    inputs = chains(rng)
    inputs += [lsp_fuzz.mutate(rng, rng.choice(corpus).read_text(errors="replace"))
               for _ in range(args.count)]

    with tempfile.TemporaryDirectory() as scratch:
        deaths = run(inputs, scratch)
    for index, why in deaths[:5]:
        print(f"FAILED seed {args.seed}, input {index}: {why}\n{inputs[index][:2000]}\n----")
    if deaths:
        sys.exit(f"error: {len(deaths)} of {len(inputs)} inputs kill the interpreter")
    print(f"{len(inputs)} inputs: the Python bindings survive")


if __name__ == "__main__":
    main()
