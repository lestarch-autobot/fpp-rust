#!/usr/bin/env python3
"""Open, edit, close, delete and reopen files in the language server; it must not die.

usage: scripts/lsp-lifecycle-fuzz.py [--seed S] [--count N] [--bin DIR]

Each sequence starts a server on a workspace of a few files that use each
other, then sends it a random series of the events of an editor session:
a file is opened, changed, saved, closed, deleted from the disk (with and
without the notification of the file watcher), written again and reopened,
in any order, also for a file that is open and one that is gone. After every
event the server answers a request about a file that is open, and at the end
it shuts down with status 0. A server that panics or stops answering fails
the run, and the events that led there are printed.

The same seed gives the same sequences.
"""

import argparse
import importlib.util
import queue
import random
import sys
import tempfile
from pathlib import Path

from fprime_model import REPO, Failure

_spec = importlib.util.spec_from_file_location("lsp_smoke", Path(__file__).with_name("lsp-smoke.py"))
lsp_smoke = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(lsp_smoke)
# A server that died does not answer: do not wait long for it
lsp_smoke.TIMEOUT = 20

# Files that define and use each other, one through an include
FILES = {
    "a.fpp": "constant a = b + 1\n",
    "b.fpp": "constant b = 2\n",
    "c.fpp": 'module M {\n  include "d.fppi"\n  constant c = a + M.d\n}\n',
    "d.fppi": "constant d = b\n",
    "sub/e.fpp": "array E = [a] U32\n",
}

# What an edit may leave in a file
TEXTS = [
    "", "constant a = b + 1\n", "constant b = 2\n", "constant b = \n", "constant a = 0x\n",
    "constant d = b\n", 'include "d.fppi"\n', 'include "gone.fppi"\n', "module M {\n",
    'module M { include "d.fppi" }\n', "constant z = a + b + M.c + M.d\n", "array E = [a] U32\n",
]

# Every request of a text document that takes a range
RANGE_METHODS = ["semanticTokens/range", "rangeFormatting", "codeAction"]
INVALID_PARAMS = -32602

# The kinds of file event that a client reports to the server
CREATED, CHANGED, DELETED = 1, 2, 3


class Session:
    """A server, and what the editor and the disk hold of each file."""

    def __init__(self, server, workspace, rng):
        self.workspace, self.rng = workspace, rng
        self.open = {}
        self.events = []
        for name, text in FILES.items():
            (workspace / name).parent.mkdir(parents=True, exist_ok=True)
            (workspace / name).write_text(text)
        (workspace / ".fpp-lsp").write_text("scanWorkspace: true\n")
        self.client = lsp_smoke.Client(server)
        self.client.request("initialize", {
            "processId": None,
            "rootUri": workspace.as_uri(),
            "workspaceFolders": [{"uri": workspace.as_uri(), "name": "fuzz"}],
            "capabilities": {},
        })
        self.client.notify("initialized", {})

    def uri(self, name):
        return (self.workspace / name).as_uri()

    def watch(self, name, kind):
        self.client.notify("workspace/didChangeWatchedFiles", {
            "changes": [{"uri": self.uri(name), "type": kind}],
        })

    def step(self):
        """One event on one file, then a request about an open file."""
        name = self.rng.choice(list(FILES))
        path = self.workspace / name
        text = self.rng.choice(TEXTS)
        event = self.rng.choice(["open", "open", "change", "change", "save", "close", "delete",
                                 "delete", "unlink", "write", "create", "watch"])
        self.events.append(f"{event} {name}")
        document = {"uri": self.uri(name)}
        if event == "open" and name not in self.open:
            # An editor shows the text of the disk, or of a buffer that it kept
            shown = path.read_text() if path.exists() and self.rng.random() < 0.7 else text
            self.open[name] = 0
            self.client.notify("textDocument/didOpen", {
                "textDocument": {**document, "languageId": "fpp", "version": 0, "text": shown},
            })
        elif event == "change" and name in self.open:
            self.open[name] += 1
            self.client.notify("textDocument/didChange", {
                "textDocument": {**document, "version": self.open[name]},
                "contentChanges": [{"text": text}],
            })
        elif event == "save" and name in self.open:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text)
            self.client.notify("textDocument/didSave", {"textDocument": document})
        elif event == "close" and name in self.open:
            del self.open[name]
            self.client.notify("textDocument/didClose", {"textDocument": document})
        elif event == "delete":
            path.unlink(missing_ok=True)
            self.watch(name, DELETED)
        elif event == "unlink":
            # The watcher is late, or the client has none
            path.unlink(missing_ok=True)
        elif event == "write":
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text)
        elif event == "create":
            existed = path.exists()
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text)
            self.watch(name, CHANGED if existed else CREATED)
        elif event == "watch":
            # An event that does not match the disk: watchers are not exact
            self.watch(name, self.rng.choice([CREATED, CHANGED, DELETED]))
        self.ask()

    def ask(self):
        """The server answers for a file that is open, if there is one."""
        if not self.open:
            return
        at = {
            "textDocument": {"uri": self.uri(self.rng.choice(sorted(self.open)))},
            "position": {"line": self.rng.randrange(3), "character": self.rng.randrange(24)},
        }
        method = self.rng.choice(["hover", "definition", "completion", "references"])
        if method == "references":
            at["context"] = {"includeDeclaration": True}
        self.client.request("textDocument/" + method, at)
        self.ask_range(at["textDocument"])

    def ask_range(self, document):
        """A request that takes a range gets a result, or for a range that
        ends before it starts the error "invalid parameters"."""
        point = lambda: {"line": self.rng.randrange(4), "character": self.rng.randrange(24)}
        start, end = point(), point()
        inverted = (start["line"], start["character"]) > (end["line"], end["character"])
        params = {"textDocument": document, "range": {"start": start, "end": end}}
        method = self.rng.choice(RANGE_METHODS)
        if method == "codeAction":
            params["context"] = {"diagnostics": []}
        elif method == "rangeFormatting":
            params["options"] = {"tabSize": 2, "insertSpaces": True}
        self.events.append(f"{method} {start} to {end}")
        client = self.client
        client.next_id += 1
        client._send({"id": client.next_id, "method": "textDocument/" + method, "params": params})
        try:
            response = client.responses.get(timeout=lsp_smoke.TIMEOUT)
        except queue.Empty:
            raise Failure(f"no response to {method}") from None
        code = response.get("error", {}).get("code")
        if code is not None and not (inverted and code == INVALID_PARAMS):
            raise Failure(f"{method} failed: {response}")

    def finish(self):
        """The server still analyses a new file, then shuts down cleanly."""
        probe = {"uri": self.uri("probe.fpp")}
        self.client.notify("textDocument/didOpen", {
            "textDocument": {**probe, "languageId": "fpp", "version": 0, "text": "constant probe = 1\n"},
        })
        hover = self.client.request("textDocument/hover", {
            "textDocument": probe, "position": {"line": 0, "character": 10},
        })
        if not hover or "probe" not in str(hover):
            raise Failure(f"no hover on a new file: {hover}")
        status = self.client.stop()
        if status != 0:
            raise Failure(f"the server exits with status {status}")


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--count", type=int, default=200, help="sequences to try")
    parser.add_argument("--events", type=int, default=40, help="events of a sequence")
    parser.add_argument("--bin", type=Path, default=REPO / "target/release",
                        help="directory of fpp_lsp_server")
    args = parser.parse_args()
    server = args.bin.resolve() / "fpp_lsp_server"
    rng = random.Random(args.seed)
    deaths = []

    for index in range(args.count):
        with tempfile.TemporaryDirectory() as scratch:
            session = Session(server, Path(scratch).resolve(), rng)
            try:
                for _ in range(args.events):
                    session.step()
                session.finish()
            except Failure as failure:
                deaths.append((index, str(failure), session.events))
            finally:
                session.client.kill()

    for index, why, events in deaths[:5]:
        print(f"FAILED seed {args.seed}, sequence {index}: {why[:300]}\n  " + "\n  ".join(events))
    if deaths:
        sys.exit(f"error: {len(deaths)} of {args.count} sequences kill the language server")
    print(f"{args.count} sequences of {args.events} file events: the language server survives")


if __name__ == "__main__":
    main()
