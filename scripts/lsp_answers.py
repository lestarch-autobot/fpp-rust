#!/usr/bin/env python3
"""The answer of a language server to a request of a script: an error is a failure.

usage: scripts/lsp_answers.py --self-test

Every script that speaks to `fpp_lsp_server` takes each answer through
`checked`: an answer that is an error ends the script, unless the caller
says that the request is one that the server must refuse (`error=True`:
then an answer that is no error ends it). Five scripts read only the
answers they compare and took an error for `initialize` or `shutdown` as
an answer (eighteenth review; plan of the close-out of unit F, WP-19).

A script that only requires that the server lives (the fuzzers, the
attacks, the restarts) passed on a server that answers wrongly (review of
area 6, section 4.3: eight planted answers, `lsp-fuzz.py` failed on none).
So every script of PROBED first calls `known_model` on the server it is
about to use: a model of five lines whose answers are written here, by
hand, and compared in full. `scripts/lsp-wrong-answers.py` runs each
script on each planted answer.

`--self-test` (CI, with the workflow lint): `checked` on planted answers,
and every script of this directory that frames a message
(`Content-Length`) calls it, or is one of OWN, which fail on an error
answer in their own client; every script of PROBED calls `known_model`.
"""

import json
import pathlib
import re
import subprocess
import sys
import tempfile
import threading

import limits

# The scripts whose client fails on an error answer by itself, and the text
# of that check
OWN = {
    "lsp-smoke.py": '"error" in response',
    "lsp-requests-vs-scala.py": 'if "error" in answer',
    "robustness-soak.py": 'if "error" in response',
    # The proxy between a script and its server: it asks nothing, and passes
    # every answer on, changed or not
    "lsp-wrong-answers.py": "def change(plant, message, method):",
}


# The scripts that start a language server of a directory of tools, and
# ask it the known model first
PROBED = [
    "lsp-smoke.py", "lsp-fuzz.py", "lsp-lifecycle-fuzz.py", "lsp-attacks.py", "lsp-restart.py",
    "lsp-diagnostics-vs-check.py",
]

# The known model: `known.fpp`, and `bad.fpp` with one error
KNOWN = "module M {\n  constant a = 1\n  constant b = a + a\n}\n"
BAD = "constant c = nope\n"


def _range(line, start, end):
    return {"start": {"line": line, "character": start}, "end": {"line": line, "character": end}}


def expected_answers(uri):
    """What the server must say of the known model at `uri` (of `known.fpp`):
    asked at the first `a` of `a + a`, the references at the definition."""
    place = lambda line, start: {"uri": uri, "range": _range(line, start, start + 1)}
    return {
        "hover": {"contents": {"kind": "markdown", "value": "(Constant) M.a = 1"}, "range": _range(2, 15, 16)},
        "definition": place(1, 11),
        "references": [place(1, 11), place(2, 15), place(2, 19)],
        # Not `b`, which may not be used in its own value; `c` is the
        # constant of `bad.fpp`, of the same workspace
        "completion": ["M", "a", "c"],
        # Five numbers a token: line and column after the one before, length,
        # kind (0 a module, 8 a constant, 38 a number), no modifier
        "semantic tokens": [0, 7, 1, 0, 0, 1, 11, 1, 8, 0, 0, 4, 1, 38, 0, 1, 11, 1, 8, 0, 0, 4, 1, 8, 0, 0, 4, 1, 8, 0],
        "diagnostics of known.fpp": [],
        "diagnostics of bad.fpp": [("symbol nope is not defined", _range(0, 13, 17))],
    }


class WrongAnswer(RuntimeError):
    """The server answered the known model with something else"""


def known_model(command):
    """Fails unless the server `command` (a list) gives the answers of
    `expected_answers` for the known model. Called by a script before it
    trusts that server."""
    with tempfile.TemporaryDirectory() as scratch:
        root = pathlib.Path(scratch).resolve()
        (root / ".fpp-lsp").write_text("scanWorkspace: true\n")
        (root / "known.fpp").write_text(KNOWN)
        (root / "bad.fpp").write_text(BAD)
        server = subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        # A hang guard: a server that does not answer is ended, and the read
        # below then sees the end of its output
        guard = threading.Timer(limits.seconds(120), server.kill)
        guard.start()
        try:
            found = _ask(server, root)
        finally:
            guard.cancel()
            server.kill()
            server.wait()
    expected = expected_answers((root / "known.fpp").as_uri())
    wrong = [f"{what}: expected {expected[what]}, found {found.get(what)}" for what in expected
             if found.get(what) != expected[what]]
    if wrong:
        raise WrongAnswer("the server answers the known model wrongly:\n  " + "\n  ".join(wrong))


def _ask(server, root):
    published, ident = {}, 0

    def send(message):
        body = json.dumps({"jsonrpc": "2.0", **message}).encode()
        server.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
        server.stdin.flush()

    def read():
        length = None
        while True:
            line = server.stdout.readline()
            if not line:
                raise WrongAnswer("the server ended, or did not answer the known model")
            if not line.strip():
                break
            name, _, value = line.decode().partition(":")
            if name.lower() == "content-length":
                length = int(value)
        return json.loads(server.stdout.read(length))

    def take():
        """One message of the server that is no answer"""
        message = read()
        if "method" not in message:
            return message
        if "id" in message:
            send({"id": message["id"], "result": None})
        elif message["method"] == "textDocument/publishDiagnostics":
            published[message["params"]["uri"]] = [
                (found["message"], found["range"]) for found in message["params"]["diagnostics"]]
        return None

    def request(method, params):
        nonlocal ident
        ident += 1
        send({"id": ident, "method": method, "params": params})
        while True:
            message = take()
            if message is not None and message.get("id") == ident:
                return checked(message, method)["result"]

    uri = {name: (root / name).as_uri() for name in ("known.fpp", "bad.fpp")}
    request("initialize", {
        "processId": None, "rootUri": root.as_uri(),
        "workspaceFolders": [{"uri": root.as_uri(), "name": "known"}], "capabilities": {},
    })
    send({"method": "initialized", "params": {}})
    for name, text in (("known.fpp", KNOWN), ("bad.fpp", BAD)):
        send({"method": "textDocument/didOpen", "params": {
            "textDocument": {"uri": uri[name], "languageId": "fpp", "version": 1, "text": text}}})
    document = {"textDocument": {"uri": uri["known.fpp"]}}
    use = {**document, "position": {"line": 2, "character": 15}}
    definition = {**document, "position": {"line": 1, "character": 11}, "context": {"includeDeclaration": True}}
    found = {
        "hover": request("textDocument/hover", use),
        "definition": request("textDocument/definition", use),
        "references": request("textDocument/references", definition),
        "completion": sorted(item["label"] for item in request("textDocument/completion", use)),
        "semantic tokens": request("textDocument/semanticTokens/full", document)["data"],
    }
    # The error of bad.fpp is published when the analysis has ended: the
    # server says nothing more by itself, so each wait is a request
    while not published.get(uri["bad.fpp"]) and ident < 200:
        request("textDocument/hover", use)
    request("shutdown", None)
    for name in uri:
        found[f"diagnostics of {name}"] = published.get(uri[name]) or []
    return found


class ErrorAnswer(RuntimeError):
    """The server answered a request with an error, or with a result where
    an error was due"""


def checked(answer, what, error=False):
    """`answer`, the response of the server to the request `what`."""
    if ("error" in answer) != error:
        wanted = "no error" if error else "an error"
        raise ErrorAnswer(f"the server answered {what} with {wanted}: {str(answer)[:300]}")
    if not error and "result" not in answer:
        raise ErrorAnswer(f"the answer of the server to {what} has no result: {str(answer)[:300]}")
    return answer


def unchecked(directory):
    """The scripts of `directory` that frame a message and do not check
    the answers"""
    problems = []
    for path in sorted(directory.glob("*.py")):
        text = path.read_text()
        if path.name in PROBED and "lsp_answers.known_model(" not in text:
            problems.append(f"{path.name}: starts a server and does not ask it the known model")
        if path.name == "lsp_answers.py" or "Content-Length" not in text:
            continue
        if path.name in OWN:
            if OWN[path.name] not in text:
                problems.append(f"{path.name}: its check `{OWN[path.name]}` is gone")
        elif not re.search(r"^import lsp_answers( +#.*)?$", text, re.M) or "lsp_answers.checked(" not in text:
            problems.append(f"{path.name}: frames a message and does not call lsp_answers.checked")
    return problems


def self_test():
    import tempfile
    result, error = {"id": 1, "result": None}, {"id": 1, "error": {"code": -32603, "message": "x"}}
    assert checked(result, "shutdown") is result
    assert checked(error, "a fault", error=True) is error
    planted = {
        "an error for a result": (error, False),
        "a result for an error": (result, True),
        "neither a result nor an error": ({"id": 1}, False),
    }
    for what, (answer, expected) in planted.items():
        try:
            checked(answer, "a request", error=expected)
        except ErrorAnswer:
            continue
        sys.exit(f"error: not refused: {what}")
    with tempfile.TemporaryDirectory() as scratch:
        scratch = pathlib.Path(scratch)
        frame = 'b"Content-Length: %d"\n'
        (scratch / "good.py").write_text("import lsp_answers\n" + frame + "lsp_answers.checked(a, 'x')\n")
        (scratch / "other.py").write_text("print(1)\n")
        for name, check in OWN.items():
            (scratch / name).write_text(frame + check + "\nlsp_answers.known_model(x)\n")
        assert unchecked(scratch) == [], unchecked(scratch)
        scripts = {
            "a client that does not check": ("bad.py", frame),
            "a client that imports and does not check": ("bad.py", "import lsp_answers\n" + frame),
            "a client whose own check is gone": ("lsp-smoke.py", frame + "lsp_answers.known_model(x)\n"),
            "a client that does not ask the known model": ("lsp-smoke.py", frame + OWN["lsp-smoke.py"] + "\n"),
        }
        for what, (name, text) in scripts.items():
            saved = (scratch / name).read_text() if (scratch / name).exists() else None
            (scratch / name).write_text(text)
            if not unchecked(scratch):
                sys.exit(f"error: not refused: {what}")
            if saved is None:
                (scratch / name).unlink()
            else:
                (scratch / name).write_text(saved)
    here = pathlib.Path(__file__).resolve().parent
    problems = unchecked(here) + [f"{name}: is not there" for name in PROBED if not (here / name).exists()]
    if problems:
        sys.exit("error: " + "\n  ".join(problems))
    print(f"self-test passed: {len(planted) + len(scripts)} planted answers and clients refused; "
          "every client of the scripts fails on an error answer, "
          f"and the {len(PROBED)} that start a server ask it the known model")


if __name__ == "__main__":
    if sys.argv[1:] != ["--self-test"]:
        sys.exit(__doc__.split("\n\n")[1])
    self_test()
