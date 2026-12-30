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
import time
from pathlib import Path

import fpp_text_model
import lsp_answers
import limits
from fprime_model import REPO, Failure, check, copy_model

# Seconds to wait for any single answer of the server.
TIMEOUT = limits.seconds(120)

SIGNAL_GEN = "TestDeploymentsProject/Ref/SignalGen/SignalGen.fpp"
INSTANCES = "TestDeploymentsProject/Ref/Top/instances.fpp"

# A component that an instance of INSTANCES uses, in a file the test does not open
UNOPENED = "TestDeploymentsProject/Ref/DpDemo/DpDemo.fpp"

TELEMETRY = "TestDeploymentsProject/Ref/SignalGen/Telemetry.fppi"
COMMANDS = "TestDeploymentsProject/Ref/SignalGen/Commands.fppi"
EVENTS = "TestDeploymentsProject/Ref/SignalGen/Events.fppi"

PACKETS = "TestDeploymentsProject/Ref/Top/RefPackets.fppi"
# A telemetry channel of a packet in PACKETS, as written there
CHANNEL_IN_PACKET = "    SG1.Info\n"

# What the server must offer (the `...Provider` capabilities).
PROVIDERS = [
    "codeAction", "completion", "definition", "documentFormatting", "documentLink",
    "hover", "references", "semanticTokens",
]

# Errors to inject: (name, file, text to replace, replacement, text that the
# range of the diagnostic covers, errors that follow from it). fpp-check stops
# at the first error; the server goes on for its answers and publishes that
# first error only (docs/lsp-navigation.md): nothing follows, neither what
# depends on the error (a record "not displayable" after its undefined type)
# nor a second error of the model (the uses of a symbol renamed away).
MUTATIONS = [
    ("undefined type", SIGNAL_GEN, "$type: Ref.SignalType", "$type: Ref.NoSuchType",
     "NoSuchType", []),
    ("syntax error", SIGNAL_GEN, "array SignalSet = [4] F32", "array SignalSet = [4 F32", "F32",
     # The definitions around the one in error are read and analyzed
     []),
    # The reference reports the whole definition
    ("duplicate definition", SIGNAL_GEN, "enum SignalType {", "enum SignalInfo {",
     "enum SignalInfo {\n    TRIANGLE\n    SQUARE\n    SINE\n    NOISE\n  }",
     []),
    ("undefined component", INSTANCES, "instance SG1: Ref.SignalGen",
     "instance SG1: Ref.NoSuchComponent", "NoSuchComponent", []),
    # Columns count UTF-16 code units: the rocket is two of them, four bytes
    # and one character.
    ("undefined type after a character outside the BMP", SIGNAL_GEN,
     '$time: F32 format "{f}"', '$time: F32 format "\U0001F680{f}", extra: Ref.NoSuchMember',
     "NoSuchMember", []),
]


class Client:
    """A minimal LSP client speaking JSON-RPC over the stdio of the server."""

    def __init__(self, server, command=None):
        self.process = subprocess.Popen(
            command or [str(server), "--stdio"], stdin=subprocess.PIPE, stdout=subprocess.PIPE
        )
        self.next_id = 0
        # The diagnostics last published for each document
        self.diagnostics = {}
        self.responses = queue.Queue()
        self.notifications = queue.Queue()
        self.ended = threading.Event()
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
                    # The server is gone, and nothing more will come
                    self.ended.set()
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
        response = self.answer(method)
        if response.get("id") != self.next_id or "error" in response:
            raise Failure(f"{method} failed: {response}")
        return response["result"]

    def next_of(self, messages, awaited):
        """The next message of the queue `messages`. What is wrong when none
        comes is told by the state of the server, not by how long the wait
        was: a server whose output has ended is gone, one that is there and
        silent does not answer."""
        deadline = time.monotonic() + TIMEOUT
        while True:
            # Read before the look at the queue: what the server wrote
            # before it ended is in the queue by then
            ended = self.ended.is_set()
            try:
                return messages.get(timeout=0.05)
            except queue.Empty:
                if ended:
                    raise Failure(f"the server is gone; it owes a {awaited}") from None
                if time.monotonic() > deadline:
                    raise Failure(f"no {awaited}") from None

    def answer(self, method):
        """The next answer of the server."""
        return self.next_of(self.responses, f"response to {method}")

    def wait_for(self, method, accept):
        """The next notification `method` whose parameters satisfy `accept`."""
        while True:
            message = self.next_of(self.notifications, f"matching {method} notification")
            self._note(message)
            if message["method"] == method and accept(message["params"]):
                return message["params"]

    def _note(self, message):
        if message["method"] == "textDocument/publishDiagnostics":
            self.diagnostics[message["params"]["uri"]] = message["params"]["diagnostics"]

    def settled_diagnostics(self, document):
        """Every diagnostic in force once the server has answered a request.

        The server answers a request after the analysis of the edits before
        it, and publishes the diagnostics of an analysis before it answers.
        """
        self.request("textDocument/hover", {**document, "position": {"line": 0, "character": 0}})
        while not self.notifications.empty():
            self._note(self.notifications.get())
        return [(uri, d) for uri, found in sorted(self.diagnostics.items()) for d in found]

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
    """The text of a document that an LSP range covers (UTF-16 columns)."""
    lines = [line.encode("utf-16-le") for line in text.split("\n")]
    start, end = range_["start"], range_["end"]
    first, last = 2 * start["character"], 2 * end["character"]
    if start["line"] == end["line"]:
        parts = [lines[start["line"]][first:last]]
    else:
        middle = lines[start["line"] + 1:end["line"]]
        parts = [lines[start["line"]][first:], *middle, lines[end["line"]][:last]]
    return "\n".join(part.decode("utf-16-le") for part in parts)


def position_of(text, needle, offset=0):
    """The LSP position `offset` characters into the first occurrence of `needle`."""
    index = text.index(needle) + offset
    line = text.count("\n", 0, index)
    return {"line": line, "character": index - (text.rfind("\n", 0, index) + 1)}


DIAGRAM_KINDS = {
    "topology": ("topology", "topology"),
    "component": ("component", "component"),
    "state machine": ("stateMachine", "state-machine"),
}


def diagrams(client, bin_dir, workspace, files):
    """`fpp/diagramElements` against `fpp-locate-defs` and the text of the
    model; `fpp/diagram` of each element is the output of `fpp-diagram`."""
    located = {
        (DIAGRAM_KINDS[kind][0], name): file
        for kind, name, file in re.findall(
            r'^locate (component|state machine) \.?(\S+) at "(.*)"$',
            (workspace / "locs.fpp").read_text(), re.MULTILINE,
        )
    }
    # `fpp-locate-defs` locates no topology: those are the ones that the
    # text of the model declares
    for file in files:
        tokens = fpp_text_model.tokens(workspace / file)
        for name in fpp_text_model.definitions(tokens, ["topology"]):
            located[("topology", name)] = file
    # A definition may be in a file that a model file includes: the server
    # lists it there
    listed = set()
    for path in sorted(workspace.rglob("*.fpp*")):
        if path.name != "locs.fpp" and path.suffix in (".fpp", ".fppi"):
            elements = client.request("fpp/diagramElements", {"uri": path.as_uri()})
            listed |= {(e["kind"], e["name"]) for e in elements if e["kind"] != "connectionGroup"}
    check(listed == set(located) and len(located) > 90,
          f"fpp/diagramElements lists the {len(located)} topologies, components and state machines "
          "that fpp-locate-defs locates and the text declares",
          (sorted(listed - set(located))[:5], sorted(set(located) - listed)[:5]))
    kinds = {kind: sum(1 for element in located if element[0] == kind)
             for kind, _ in DIAGRAM_KINDS.values()}
    check(all(kinds.values()), "some of each kind", kinds)
    cli = {kind: option for kind, option in DIAGRAM_KINDS.values()}
    different = []
    for (kind, name), file in sorted(located.items()):
        ours = client.request("fpp/diagram", {"kind": kind, "name": name})
        # The server answers a state machine as Mermaid text
        mermaid = kind == "stateMachine"
        result = subprocess.run(
            [str(bin_dir / "fpp-diagram"), "--kind", cli[kind], "--name", name,
             "--locs", "locs.fpp", "--format", "mermaid" if mermaid else "sprotty", file],
            cwd=workspace, capture_output=True, text=True,
        )
        # The tool ends its output with a line end
        theirs = (result.stdout.removesuffix("\n") if mermaid or result.returncode
                  else json.loads(result.stdout))
        if result.returncode != 0 or ours != theirs:
            different.append((kind, name, result.stderr[:200]))
    check(not different,
          f"fpp/diagram is the output of fpp-diagram for each of them ({len(located)})",
          different[:5])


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
    # Before anything else: a server that answers a known model wrongly
    # is not one whose survival means anything
    lsp_answers.known_model([str(bin_dir / "fpp_lsp_server"), "--stdio"])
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
    missing = [provider for provider in PROVIDERS if not capabilities.get(provider + "Provider")]
    check(not missing, f"server offers {', '.join(PROVIDERS)}", missing)
    check(capabilities.get("positionEncoding") == "utf-16", "positions are UTF-16",
          capabilities.get("positionEncoding"))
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
    for name, file, old, new, culprit, consequences in MUTATIONS:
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
        diagnostics = client.settled_diagnostics(document(file))
        reported = [
            (at, d["range"]["start"]["line"] + 1, d["range"]["start"]["character"] + 1,
             d["message"])
            for at, d in diagnostics
        ]
        check(expected in reported, f"server reports the error of fpp-check: {name}",
              f"fpp-check {expected}, server {reported}")
        others = sorted(set(reported) - {expected})
        check(len(reported) == len(set(reported))
              and [(at, message) for at, _, _, message in others]
              == sorted((uri(at), message) for at, message in consequences),
              f"and only the {len(consequences)} errors that follow from it", reported)
        check(all(d.get("severity") == 1 and d.get("source") == "fpp" for _, d in diagnostics),
              "every diagnostic is an error of fpp", diagnostics)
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
        check(not client.settled_diagnostics(document(file)),
              f"diagnostics cleared after undoing: {name}", client.diagnostics)

    # A file that is not open changes on disk (a checkout, a generator): the
    # editor reports it, and the open files that use it are analyzed again.
    unopened = (workspace / UNOPENED).read_text()
    if "component DpDemo" not in unopened:
        raise Failure(f"{UNOPENED} no longer defines DpDemo: update the smoke test")
    (workspace / UNOPENED).write_text(
        unopened.replace("component DpDemo", "component DpDemoRenamed", 1))
    expected = fpp_check(bin_dir, workspace, files)
    check(expected is not None and expected[0] == uri(INSTANCES),
          "fpp-check rejects: a change on disk of a file that is not open", expected)
    for content, accept, outcome in (
        (None, lambda p: expected[3] in [d["message"] for d in p["diagnostics"]],
         "a change on disk of a file that is not open is reported as fpp-check reports it"),
        (unopened, lambda p: not p["diagnostics"], "undoing the change on disk clears it"),
    ):
        if content is not None:
            (workspace / UNOPENED).write_text(content)
        client.notify("workspace/didChangeWatchedFiles", {
            "changes": [{"uri": uri(UNOPENED), "type": 2}],
        })
        client.wait_for("textDocument/publishDiagnostics",
                        lambda p: p["uri"] == uri(INSTANCES) and accept(p))
        print(f"ok   {outcome}")

    # Navigation, from the use of the component in the instance definition
    use = at(INSTANCES, "instance SG1: Ref.SignalGen", len("instance SG1: Ref."))
    definition = position_of(text[SIGNAL_GEN], "queued component SignalGen", len("queued component "))

    hover = client.request("textDocument/hover", use)
    name = {"start": use["position"], "end": {
        "line": use["position"]["line"], "character": use["position"]["character"] + len("SignalGen"),
    }}
    check(hover == {
        "contents": {
            "kind": "markdown",
            "value": "A component for generating periodic signals\n\n(Component) Ref.SignalGen",
        },
        "range": name,
    }, "hover describes the component", hover)

    target = client.request("textDocument/definition", use)
    targets = target if isinstance(target, list) else [target]
    locations = [(t.get("uri") or t.get("targetUri"),
                  (t.get("range") or t.get("targetSelectionRange"))["start"]) for t in targets if t]
    check((uri(SIGNAL_GEN), definition) in locations, "go-to-definition finds the component", target)

    references = client.request("textDocument/references", {
        **document(SIGNAL_GEN), "position": definition,
        "context": {"includeDeclaration": False},
    })
    found = sorted((r["uri"], r["range"]["start"]["line"], r["range"]["start"]["character"],
                    covered(text[INSTANCES], r["range"])) for r in references or [])
    uses = sorted(
        (uri(INSTANCES), number, line.index(": Ref.SignalGen ") + len(": Ref."), "SignalGen")
        for number, line in enumerate(text[INSTANCES].split("\n")) if ": Ref.SignalGen " in line
    )
    check(uses and found == uses, "references finds exactly the instances of the component",
          references)

    # After `Ref.`, where a component is expected: the components of module
    # Ref and the modules inside it, which the index of the model (locs.fpp)
    # lists.
    completion = client.request("textDocument/completion", use)
    items = completion["items"] if isinstance(completion, dict) else completion or []
    locs = (workspace / "locs.fpp").read_text()
    members = sorted(set(
        re.findall(r"^locate component \.Ref\.(\w+) at ", locs, re.MULTILINE)
        + re.findall(r"^locate \w+(?: \w+)? \.Ref\.(\w+)\.", locs, re.MULTILINE)
    ))
    check(sorted(item["label"] for item in items) == members,
          f"completion offers exactly the {len(members)} components and modules of module Ref",
          (sorted(item["label"] for item in items), members))

    edits = client.request("textDocument/formatting", {
        **document(SIGNAL_GEN), "options": {"tabSize": 2, "insertSpaces": True},
    })
    formatted = subprocess.run(
        [str(bin_dir / "fpp-format"), "--stdin"],
        input=text[SIGNAL_GEN], cwd=workspace, capture_output=True, text=True, check=True,
    ).stdout
    check(edits and len(edits) == 1 and edits[0]["newText"] == formatted,
          "formatting agrees with fpp-format")

    # Each `include` is a link to the file it names
    lines = text[SIGNAL_GEN].split("\n")
    includes = sorted(
        (number, match.group(1))
        for number, line in enumerate(lines)
        for match in [re.search(r'^\s*include "([^"]+)"', line)] if match
    )
    links = client.request("textDocument/documentLink", document(SIGNAL_GEN)) or []
    found = sorted((link["range"]["start"]["line"], covered(text[SIGNAL_GEN], link["range"]).strip('"'))
                   for link in links)
    check(includes and found == includes,
          f"document links are exactly the {len(includes)} include specifiers", (found, includes))
    targets = sorted(client.request("documentLink/resolve", link).get("target") for link in links)
    expected = sorted((workspace / SIGNAL_GEN).with_name(name).as_uri() for _, name in includes)
    check(targets == expected, "each link resolves to the included file", targets)

    # Semantic tokens: five numbers per token, positions relative to the
    # token before
    legend = capabilities["semanticTokensProvider"]["legend"]["tokenTypes"]
    data = client.request("textDocument/semanticTokens/full", document(SIGNAL_GEN))["data"]
    tokens, line, column = {}, 0, 0
    for index in range(0, len(data), 5):
        delta_line, delta_column, length, kind, _ = data[index:index + 5]
        line, column = line + delta_line, (column if delta_line == 0 else 0) + delta_column
        tokens.setdefault(line, []).append((lines[line][column:column + length], legend[kind]))
    number = next(n for n, line in enumerate(lines) if "queued component SignalGen" in line)
    # Keywords are left to the grammar of the editor
    check(tokens.get(number) == [("SignalGen", "component")],
          "semantic tokens classify the definition of the component", tokens.get(number))
    number = next(n for n, line in enumerate(lines) if "struct SignalInfo" in line)
    check([tokens.get(n) for n in range(number, number + 3)] == [
        [("SignalInfo", "structType")],
        [("$type", "structMember"), ("Ref", "module"), ("SignalType", "enumType")],
        [("history", "structMember"), ("Ref", "module"), ("SignalSet", "arrayType")],
    ], "semantic tokens classify a struct, its members and their types",
        [tokens.get(n) for n in range(number, number + 3)])
    untyped = [(n, token) for n, line in tokens.items() for token in line if not token[0].strip()]
    check(not untyped, "every semantic token covers text", untyped[:5])

    diagrams(client, bin_dir, workspace, files)

    # Code action: a telemetry channel that no packet holds is an error, and
    # the quick fix omits it from the packet set
    packets = (workspace / PACKETS).read_text()
    if CHANNEL_IN_PACKET not in packets:
        raise Failure(f"{PACKETS} no longer contains {CHANNEL_IN_PACKET!r}")
    uncovered = packets.replace(CHANNEL_IN_PACKET, "", 1)
    client.notify("textDocument/didOpen", {"textDocument": {
        "uri": uri(PACKETS), "languageId": "fpp", "version": 1, "text": uncovered,
    }})
    omit = position_of(uncovered, "} omit {", 3)
    actions = client.request("textDocument/codeAction", {
        **document(PACKETS), "range": {"start": omit, "end": omit}, "context": {"diagnostics": []},
    }) or []
    summary = [(action.get("title"), action.get("kind"),
                [(file, edit["newText"].strip(), edit["range"]["start"]["line"] > omit["line"])
                 for file, edits in action["edit"]["changes"].items() for edit in edits])
               for action in actions]
    check(summary == [("Omit 1 telemetry channel", "quickfix", [(uri(PACKETS), "SG1.Info", True)])],
          "the code action omits the uncovered telemetry channel", actions)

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
