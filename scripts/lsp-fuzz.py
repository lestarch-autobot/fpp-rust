#!/usr/bin/env python3
"""Type half-finished FPP into the developer tools and require that none dies.

usage: scripts/lsp-fuzz.py [--seed S] [--count N] [--bin DIR]

Each mutant is a source file of the test suites after one to three edits of
the kind an editor session produces: an inserted fragment (`0x`, `1e`, an
open string, a bracket), a few deleted characters, a cut-off file, a swapped
word. The language server receives every mutant as a change of one open
document, followed by a request to each of its providers; `fpp-diagram` and
`fpp-format` read every tenth mutant. A tool that panics, is killed by a
signal or stops answering fails the run, and its input is printed.

The same seed gives the same mutants.
"""

import argparse
import importlib.util
import random
import re
import subprocess
import sys
import tempfile
from pathlib import Path

import limits
import lsp_answers
from fprime_model import REPO, Failure

_spec = importlib.util.spec_from_file_location("lsp_smoke", Path(__file__).with_name("lsp-smoke.py"))
lsp_smoke = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(lsp_smoke)
# A server that died does not answer: do not wait long for it
lsp_smoke.TIMEOUT = limits.seconds(20)

# Text that an editor holds while a token is being typed
FRAGMENTS = [
    "0x", "0X", "0xg", "1e", "1.", "1.5e+", ".5", '"', '"""', "\\", "$", "@", "@<", "#", "\t",
    "\r", "é", "\U0001F600", ";", ",", "\n", "{", "}", "(", ")", "[", "]", ".", "-", "->", "=",
    ":", " ", "0", "99999999999999999999999999", "/", "*", "+", "state", "instance", "import",
    'include "x.fppi"', "locate", "constant", "module", "topology", "component",
]

# Exit statuses of a tool that reports an error in its input
REPORTED = (0, 1, 2)


def mutate(rng, text):
    """`text` after one to three edits."""
    for _ in range(rng.choice([1, 1, 2, 3])):
        at = rng.randrange(len(text) + 1)
        edit = rng.randrange(4)
        if edit == 0:
            text = text[:at] + rng.choice(FRAGMENTS) + text[at:]
        elif edit == 1:
            text = text[:at] + text[at + rng.randrange(1, 6):]
        elif edit == 2:
            text = text[:at]
        else:
            words = re.findall(r"\w+", text)
            if words:
                text = text.replace(rng.choice(words), rng.choice(words), 1)
    return text


def start(server, workspace, document):
    """A server with `document` open and empty."""
    client = lsp_smoke.Client(server)
    client.request("initialize", {
        "processId": None,
        "rootUri": workspace.as_uri(),
        "workspaceFolders": [{"uri": workspace.as_uri(), "name": "fuzz"}],
        "capabilities": {},
    })
    client.notify("initialized", {})
    client.notify("textDocument/didOpen", {
        "textDocument": {"uri": document.as_uri(), "languageId": "fpp", "version": 0, "text": ""},
    })
    return client


def ask_providers(client, rng, document, text):
    """One request to each provider of the server, at a random position."""
    uri = {"textDocument": {"uri": document.as_uri()}}
    position = {"line": rng.randrange(text.count("\n") + 1), "character": rng.randrange(40)}
    at = {**uri, "position": position}
    whole = {"start": {"line": 0, "character": 0}, "end": position}
    options = {"tabSize": 2, "insertSpaces": True}
    for method, params in [
        ("hover", at),
        ("definition", at),
        ("completion", at),
        ("references", {**at, "context": {"includeDeclaration": True}}),
        ("codeAction", {**uri, "range": whole, "context": {"diagnostics": []}}),
        ("documentLink", uri),
        ("semanticTokens/full", uri),
        ("formatting", {**uri, "options": options}),
    ]:
        client.request("textDocument/" + method, params)


def run_tool(command, text, path):
    """Whether `command` reports on the file `path` holding `text` without dying."""
    path.write_text(text)
    status = subprocess.run(command + [str(path)], capture_output=True).returncode
    return status in REPORTED


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--count", type=int, default=1500, help="mutants to try")
    parser.add_argument("--bin", type=Path, default=REPO / "target/release",
                        help="directory of fpp_lsp_server, fpp-diagram and fpp-format")
    args = parser.parse_args()
    bin_dir = args.bin.resolve()
    # Before anything else: a server that answers a known model wrongly
    # is not one whose survival means anything
    lsp_answers.known_model([str(bin_dir / "fpp_lsp_server"), "--stdio"])

    corpus = sorted((REPO / "fpp_analysis/tests").rglob("*.fpp"))
    corpus += sorted((REPO / "reference/fpp/compiler/tools").glob("fpp-*/test/**/*.fpp"))
    if not corpus:
        sys.exit("error: no .fpp files to mutate")
    rng = random.Random(args.seed)
    deaths = []

    with tempfile.TemporaryDirectory() as scratch:
        workspace = Path(scratch).resolve()
        (workspace / ".fpp-lsp").write_text("scanWorkspace: true\n")
        document = workspace / "a.fpp"
        document.write_text("")
        other = Path(tempfile.mkdtemp(dir=scratch)) / "tool.fpp"
        client = start(bin_dir / "fpp_lsp_server", workspace, document)
        try:
            for index in range(args.count):
                text = mutate(rng, rng.choice(corpus).read_text(errors="replace"))
                client.notify("textDocument/didChange", {
                    "textDocument": {"uri": document.as_uri(), "version": index + 1},
                    "contentChanges": [{"text": text}],
                })
                try:
                    ask_providers(client, rng, document, text)
                except Failure as failure:
                    deaths.append(("fpp_lsp_server", index, str(failure), text))
                    client.kill()
                    client = start(bin_dir / "fpp_lsp_server", workspace, document)
                if index % 10 == 0:
                    for tool, command in [
                        ("fpp-diagram", [str(bin_dir / "fpp-diagram"), "--kind", "topology", "--name", "T"]),
                        ("fpp-format", [str(bin_dir / "fpp-format"), "--check"]),
                    ]:
                        if not run_tool(command, text, other):
                            deaths.append((tool, index, "died", text))
            status = client.stop()
        finally:
            client.kill()

    for tool, index, why, text in deaths[:5]:
        print(f"FAILED {tool}, seed {args.seed}, mutant {index}: {why[:300]}\n{text}\n----")
    if deaths or status != 0:
        sys.exit(f"error: {len(deaths)} of {args.count} mutants kill a tool (server exit status {status})")
    print(f"{args.count} mutants: the language server, fpp-diagram and fpp-format survive")


if __name__ == "__main__":
    main()
