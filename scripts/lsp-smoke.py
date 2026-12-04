#!/usr/bin/env python3
"""End-to-end smoke test of the language server on the F Prime Ref deployment.

Drives `fpp_lsp_server` over LSP stdio the way an editor does: initialize,
index the project from a locs file, open documents, and exercise diagnostics,
hover, go-to-definition, references, completion and formatting. Diagnostics
are compared with `fpp-check` on the same files: a clean model gives none,
and for each injected error the server reports the error `fpp-check` reports
(same file, line, column and message) over the text that is wrong. A file
that changes on disk without being open is analyzed again.

    cargo build --release -p fpp -p fpp_lsp_server -p fpp_format
    python3 scripts/lsp-smoke.py --fprime path/to/fprime

The model is copied to a scratch directory; the F Prime checkout is not
modified.
"""

import argparse
import json
import queue
import re
import subprocess
import sys
import tempfile
import threading
from pathlib import Path

from fprime_model import REPO, Failure, check, copy_model

# Seconds to wait for any single answer of the server.
TIMEOUT = 120

SIGNAL_GEN = "TestDeploymentsProject/Ref/SignalGen/SignalGen.fpp"
INSTANCES = "TestDeploymentsProject/Ref/Top/instances.fpp"

PING_RECEIVER = "TestDeploymentsProject/Ref/PingReceiver/PingReceiver.fpp"

# Errors to inject: (name, file, text to replace, replacement, text that the
# range of the diagnostic covers).
MUTATIONS = [
    ("undefined type", SIGNAL_GEN, "$type: Ref.SignalType", "$type: Ref.NoSuchType",
     "NoSuchType"),
    ("syntax error", SIGNAL_GEN, "array SignalSet = [4] F32", "array SignalSet = [4 F32", "F32"),
    # The reference reports the whole definition
    ("duplicate definition", SIGNAL_GEN, "enum SignalType {", "enum SignalInfo {",
     "enum SignalInfo {\n    TRIANGLE\n    SQUARE\n    SINE\n    NOISE\n  }"),
    ("undefined component", INSTANCES, "instance SG1: Ref.SignalGen",
     "instance SG1: Ref.NoSuchComponent", "NoSuchComponent"),
]


class Client:
    """A minimal LSP client speaking JSON-RPC over the stdio of the server."""

    def __init__(self, server):
        self.process = subprocess.Popen(
            [str(server), "--stdio"], stdin=subprocess.PIPE, stdout=subprocess.PIPE
        )
        self.next_id = 0
        self.responses = queue.Queue()
        self.notifications = queue.Queue()
        threading.Thread(target=self._read, daemon=True).start()

    def _send(self, message):
        body = json.dumps({"jsonrpc": "2.0", **message}).encode()
        self.process.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
        self.process.stdin.flush()

    def _read(self):
        out = self.process.stdout
        while True:
            length = None
            while True:
                line = out.readline()
                if not line:
                    return
                if not line.strip():
                    break
                name, _, value = line.decode().partition(":")
                if name.lower() == "content-length":
                    length = int(value)
            message = json.loads(out.read(length))
            if "method" not in message:
                self.responses.put(message)
            elif "id" in message:
                # A request of the server (progress token, refresh): accept it
                self._send({"id": message["id"], "result": None})
            else:
                self.notifications.put(message)

    def notify(self, method, params):
        self._send({"method": method, "params": params})

    def request(self, method, params):
        self.next_id += 1
        self._send({"id": self.next_id, "method": method, "params": params})
        try:
            response = self.responses.get(timeout=TIMEOUT)
        except queue.Empty:
            raise Failure(f"no response to {method}") from None
        if response.get("id") != self.next_id or "error" in response:
            raise Failure(f"{method} failed: {response}")
        return response["result"]

    def wait_for(self, method, accept):
        """The next notification `method` whose parameters satisfy `accept`."""
        while True:
            try:
                message = self.notifications.get(timeout=TIMEOUT)
            except queue.Empty:
                raise Failure(f"no matching {method} notification") from None
            if message["method"] == method and accept(message["params"]):
                return message["params"]

    def kill(self):
        """End a server that is still running, e.g. after a failed check."""
        if self.process.poll() is None:
            self.process.kill()
            self.process.wait()

    def stop(self):
        """Shut the server down; its exit status."""
        self.request("shutdown", None)
        self.notify("exit", None)
        return self.process.wait(timeout=TIMEOUT)


def fpp_check(bin_dir, workspace, files):
    """Run fpp-check; `None` if the model is valid, else (file, line, column, message)."""
    result = subprocess.run(
        [str(bin_dir / "fpp-check"), *files], cwd=workspace, capture_output=True, text=True
    )
    if result.returncode == 0:
        return None
    lines = result.stderr.splitlines()
    location = re.fullmatch(r"(.*):(\d+)\.(\d+)", lines[1])
    message = next(l for l in lines if l.startswith("error: "))
    return (
        Path(location[1]).resolve().as_uri(),
        int(location[2]),
        int(location[3]),
        message.removeprefix("error: "),
    )


def covered(text, range_):
    """The text of a document that an LSP range covers."""
    lines = text.split("\n")
    start, end = range_["start"], range_["end"]
    if start["line"] == end["line"]:
        return lines[start["line"]][start["character"]:end["character"]]
    middle = lines[start["line"] + 1:end["line"]]
    return "\n".join(
        [lines[start["line"]][start["character"]:], *middle, lines[end["line"]][:end["character"]]]
    )


def position_of(text, needle, offset=0):
    """The LSP position `offset` characters into the first occurrence of `needle`."""
    index = text.index(needle) + offset
    line = text.count("\n", 0, index)
    return {"line": line, "character": index - (text.rfind("\n", 0, index) + 1)}


def run(args, workspace):
    """Run the checks in `workspace`, and leave no server behind."""
    clients = []
    try:
        checks(args, workspace, clients)
    finally:
        for client in clients:
            client.kill()


def checks(args, workspace, clients):
    bin_dir = args.bin.resolve()
    files = copy_model(args.fprime.resolve(), workspace, bin_dir)
    (workspace / ".fpp-lsp").write_text("locs: locs.fpp\n")
    check(fpp_check(bin_dir, workspace, files) is None, f"fpp-check accepts the {len(files)} model files")

    uri = lambda file: (workspace / file).as_uri()
    text = {file: (workspace / file).read_text() for file in (SIGNAL_GEN, INSTANCES)}
    document = lambda file: {"textDocument": {"uri": uri(file)}}
    at = lambda file, needle, offset=0: {
        **document(file), "position": position_of(text[file], needle, offset),
    }

    client = Client(bin_dir / "fpp_lsp_server")
    clients.append(client)
    capabilities = client.request("initialize", {
        "processId": None,
        "rootUri": workspace.as_uri(),
        "workspaceFolders": [{"uri": workspace.as_uri(), "name": "fprime"}],
        "capabilities": {"window": {"workDoneProgress": True}},
    })["capabilities"]
    for provider in ("hover", "definition", "references", "completion", "documentFormatting"):
        check(capabilities.get(provider + "Provider"), f"server offers {provider}")
    client.notify("initialized", {})
    client.wait_for("$/progress", lambda p: p["value"]["kind"] == "end")
    print("ok   project indexed from locs.fpp")

    for file in text:
        client.notify("textDocument/didOpen", {"textDocument": {
            "uri": uri(file), "languageId": "fpp", "version": 1, "text": text[file],
        }})

    # Diagnostics: the server pushes them after each analysis. An injected
    # error must be reported as fpp-check reports it; undoing it must clear it.
    version = 1
    for name, file, old, new, culprit in MUTATIONS:
        if old not in text[file]:
            raise Failure(f"{file} no longer contains {old!r}: update MUTATIONS")
        mutated = text[file].replace(old, new, 1)
        (workspace / file).write_text(mutated)
        expected = fpp_check(bin_dir, workspace, files)
        (workspace / file).write_text(text[file])
        check(expected is not None, f"fpp-check rejects: {name}")

        version += 1
        client.notify("textDocument/didChange", {
            "textDocument": {"uri": uri(file), "version": version},
            "contentChanges": [{"text": mutated}],
        })
        published = client.wait_for(
            "textDocument/publishDiagnostics",
            lambda p: p["uri"] == expected[0] and p["diagnostics"],
        )
        reported = [
            (published["uri"], d["range"]["start"]["line"] + 1,
             d["range"]["start"]["character"] + 1, d["message"])
            for d in published["diagnostics"]
        ]
        check(expected in reported, f"server reports the error of fpp-check: {name}",
              f"fpp-check {expected}, server {reported}")
        ranges = [covered(mutated, d["range"]) for d in published["diagnostics"]
                  if d["message"] == expected[3]]
        check(ranges == [culprit], f"the diagnostic covers {culprit!r}", ranges)

        version += 1
        client.notify("textDocument/didChange", {
            "textDocument": {"uri": uri(file), "version": version},
            "contentChanges": [{"text": text[file]}],
        })
        client.wait_for(
            "textDocument/publishDiagnostics",
            lambda p: p["uri"] == published["uri"] and not p["diagnostics"],
        )
        print(f"ok   diagnostics cleared after undoing: {name}")

    # A file that is not open changes on disk (a checkout, a generator): the
    # editor reports it, and the open files that use it are analyzed again.
    unopened = (workspace / PING_RECEIVER).read_text()
    if "component PingReceiver" not in unopened:
        raise Failure(f"{PING_RECEIVER} no longer defines PingReceiver: update the smoke test")
    (workspace / PING_RECEIVER).write_text(
        unopened.replace("component PingReceiver", "component PingSender", 1))
    expected = fpp_check(bin_dir, workspace, files)
    check(expected is not None and expected[0] == uri(INSTANCES),
          "fpp-check rejects: a change on disk of a file that is not open", expected)
    for content, accept, outcome in (
        (None, lambda p: expected[3] in [d["message"] for d in p["diagnostics"]],
         "a change on disk of a file that is not open is reported as fpp-check reports it"),
        (unopened, lambda p: not p["diagnostics"], "undoing the change on disk clears it"),
    ):
        if content is not None:
            (workspace / PING_RECEIVER).write_text(content)
        client.notify("workspace/didChangeWatchedFiles", {
            "changes": [{"uri": uri(PING_RECEIVER), "type": 2}],
        })
        client.wait_for("textDocument/publishDiagnostics",
                        lambda p: p["uri"] == uri(INSTANCES) and accept(p))
        print(f"ok   {outcome}")

    # Navigation, from the use of the component in the instance definition
    use = at(INSTANCES, "instance SG1: Ref.SignalGen", len("instance SG1: Ref."))
    definition = position_of(text[SIGNAL_GEN], "queued component SignalGen", len("queued component "))

    hover = client.request("textDocument/hover", use)
    check(hover and "SignalGen" in json.dumps(hover), "hover describes the component", hover)

    target = client.request("textDocument/definition", use)
    targets = target if isinstance(target, list) else [target]
    locations = [(t.get("uri") or t.get("targetUri"),
                  (t.get("range") or t.get("targetSelectionRange"))["start"]) for t in targets if t]
    check((uri(SIGNAL_GEN), definition) in locations, "go-to-definition finds the component", target)

    references = client.request("textDocument/references", {
        **document(SIGNAL_GEN), "position": definition,
        "context": {"includeDeclaration": False},
    })
    uses = [r for r in references or [] if r["uri"] == uri(INSTANCES)]
    check(len(uses) == text[INSTANCES].count(": Ref.SignalGen "),
          "references finds every instance of the component", references)

    completion = client.request("textDocument/completion", at(SIGNAL_GEN, "Svc.Sched", len("Svc.")))
    items = completion["items"] if isinstance(completion, dict) else completion or []
    check("Sched" in [item["label"] for item in items], "completion offers Svc.Sched",
          [item["label"] for item in items][:20])

    edits = client.request("textDocument/formatting", {
        **document(SIGNAL_GEN), "options": {"tabSize": 2, "insertSpaces": True},
    })
    formatted = subprocess.run(
        [str(bin_dir / "fpp-format"), "--stdin"],
        input=text[SIGNAL_GEN], cwd=workspace, capture_output=True, text=True, check=True,
    ).stdout
    check(edits and len(edits) == 1 and edits[0]["newText"] == formatted,
          "formatting agrees with fpp-format")

    check(client.stop() == 0, "server exits cleanly")


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--fprime", type=Path, required=True, help="a checkout of nasa/fprime")
    parser.add_argument("--bin", type=Path, default=REPO / "target/release",
                        help="directory of fpp_lsp_server, fpp-check, fpp-locate-defs and fpp-format")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as scratch:
        try:
            run(args, Path(scratch).resolve())
        except Failure as failure:
            sys.exit(f"FAIL {failure}")
    print("LSP smoke test passed")


if __name__ == "__main__":
    main()
