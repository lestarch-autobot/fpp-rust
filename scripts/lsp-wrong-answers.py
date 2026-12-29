#!/usr/bin/env python3
"""The scripts that drive the language server fail on a server that answers wrongly.

usage: scripts/lsp-wrong-answers.py --fprime DIR [--bin DIR] [--only SCRIPT]
       scripts/lsp-wrong-answers.py --self-test

Runs each script of SCRIPTS on a directory of tools whose `fpp_lsp_server`
is this file as a proxy (`--proxy`): it runs the real server and changes
what it answers, by PLANTS (review of area 6, section 4.3; the proxy is
the one of that review). The proxy counts the messages it changed. The
rule, for every script:

- on `none` (the proxy changes nothing) the script passes;
- on a plant that changed a message, the script fails;
- on a plant that changed nothing, the script passes. That is
  `symbols-empty` everywhere: the server has no `textDocument/documentSymbol`
  and answers it with an error, which the plant leaves as it is.

`lsp-restart.py` tests the process of the server (signals, environment,
options), and the proxy is another process: it runs on the real tools for
`none`, and is not judged on a plant that changes nothing.

What makes each script fail is `lsp_answers.known_model`, which each calls
first; `lsp-smoke.py` and `lsp-diagnostics-vs-check.py` also fail on some
plants by their own comparisons, which this run does not tell apart. The
answers of the fuzzers to their random requests are not compared with
anything: there is nothing to compare them with.

`--self-test` (CI, with the workflow lint, needs no server): the proxy
changes a planted message of each kind and no other.
"""

import argparse
import json
import os
import pathlib
import shlex
import subprocess
import sys
import tempfile
import threading

ROOT = pathlib.Path(__file__).resolve().parent.parent

PLANTS = {
    "hover-null": "every hover answer is null",
    "def-shift": "every location of a definition answer is one line lower",
    "refs-drop": "the last location of every references answer of two or more is dropped",
    "diag-drop": "the first diagnostic of every publishDiagnostics that has one is dropped",
    "diag-extra": "every publishDiagnostics of an fpp file gets one more error",
    "completion-drop": "the last item of every completion answer is dropped",
    "symbols-empty": "every documentSymbol answer is empty",
    "tokens-empty": "every semantic tokens answer has no data",
}

# The scripts and their arguments, as the Developer tools workflow gives
# them but for the counts ($BIN, $FPRIME, $ROOT are replaced)
SCRIPTS = {
    "lsp-smoke.py": "--fprime $FPRIME --bin $BIN",
    "lsp-fuzz.py": "--count 40 --seed 1 --bin $BIN",
    "lsp-lifecycle-fuzz.py": "--count 5 --seed 1 --bin $BIN",
    "lsp-attacks.py": "--restarts 60 --bin $BIN",
    "lsp-restart.py": "--bin $BIN",
    "lsp-diagnostics-vs-check.py":
        "--bin $BIN --known $ROOT/conformance/lsp-diagnostics-known.txt $ROOT/reference/fpp/compiler/tools/fpp-check/test/array",
}

# The scripts that test the process of the server (its signals, its
# environment, its options), which the proxy is not: on `none` they run on
# the real tools, and a plant that changes nothing is not judged
PROCESS = {"lsp-restart.py"}


# ------------------------------------------------------------------ the proxy

def change(plant, message, method):
    """Changes `message` of the server (the answer to a request `method`, or
    a notification) by `plant`; whether it did."""
    if message.get("method") == "textDocument/publishDiagnostics":
        found = message["params"]["diagnostics"]
        if plant == "diag-drop" and found:
            del found[0]
            return True
        if plant == "diag-extra" and message["params"]["uri"].endswith((".fpp", ".fppi")):
            found.append({"range": {"start": {"line": 0, "character": 0}, "end": {"line": 0, "character": 1}},
                          "severity": 1, "source": "fpp", "message": "planted"})
            return True
        return False
    if "id" not in message or "method" in message or "result" not in message or not method:
        return False
    result = message["result"]
    if plant == "hover-null" and method == "textDocument/hover" and result is not None:
        message["result"] = None
        return True
    if plant == "def-shift" and method == "textDocument/definition" and result:
        for place in result if isinstance(result, list) else [result]:
            for key in ("range", "targetRange", "targetSelectionRange"):
                if key in place:
                    place[key]["start"]["line"] += 1
                    place[key]["end"]["line"] += 1
        return True
    if plant == "refs-drop" and method == "textDocument/references" and isinstance(result, list) and len(result) > 1:
        result.pop()
        return True
    if plant == "completion-drop" and method == "textDocument/completion" and result:
        items = result if isinstance(result, list) else result.get("items", [])
        if items:
            items.pop()
            return True
    if plant == "symbols-empty" and method == "textDocument/documentSymbol" and result:
        message["result"] = []
        return True
    if (plant == "tokens-empty" and method.startswith("textDocument/semanticTokens")
            and isinstance(result, dict) and result.get("data")):
        result["data"] = []
        return True
    return False


def frames(stream):
    while True:
        length = None
        while True:
            line = stream.readline()
            if not line:
                return
            if line in (b"\r\n", b"\n"):
                break
            if line.lower().startswith(b"content-length:"):
                length = int(line.split(b":")[1])
        if length is None:
            return
        yield stream.read(length)


def proxy(real, arguments):
    """The server `real` with the plant FPP_WRONG_ANSWER; a line in the file
    FPP_WRONG_ANSWER_CHANGED for each message changed."""
    plant = os.environ.get("FPP_WRONG_ANSWER", "none")
    server = subprocess.Popen([real, *arguments], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    methods, lock = {}, threading.Lock()

    def to_server():
        for body in frames(sys.stdin.buffer):
            try:
                message = json.loads(body)
                if "id" in message and "method" in message:
                    with lock:
                        methods[json.dumps(message["id"])] = message["method"]
            except ValueError:
                pass
            try:
                server.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
                server.stdin.flush()
            except OSError:
                return
        try:
            server.stdin.close()
        except OSError:
            pass

    threading.Thread(target=to_server, daemon=True).start()
    out = sys.stdout.buffer
    for body in frames(server.stdout):
        if plant != "none":
            try:
                message = json.loads(body)
                with lock:
                    method = methods.pop(json.dumps(message.get("id")), None) if "method" not in message else None
                if change(plant, message, method):
                    body = json.dumps(message, separators=(",", ":")).encode()
                    with open(os.environ["FPP_WRONG_ANSWER_CHANGED"], "a") as changed:
                        changed.write(f"{method or message.get('method')}\n")
            except ValueError:
                pass
        try:
            out.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
            out.flush()
        except OSError:
            break
    status = server.wait()
    out.flush()
    os._exit(status if status >= 0 else 1)


# ------------------------------------------------------------------- the run

def tools(real, scratch):
    """A directory with the tools of `real`, and the proxy as the server."""
    directory = scratch / "bin"
    directory.mkdir()
    for tool in real.iterdir():
        if tool.is_file() and os.access(tool, os.X_OK) and tool.name != "fpp_lsp_server":
            (directory / tool.name).symlink_to(tool)
    wrapper = directory / "fpp_lsp_server"
    wrapper.write_text("#!/bin/sh\nexec %s %s --proxy %s \"$@\"\n" % (
        shlex.quote(sys.executable), shlex.quote(str(pathlib.Path(__file__).resolve())),
        shlex.quote(str(real / "fpp_lsp_server"))))
    wrapper.chmod(0o755)
    return directory


def verdict(plant, status, changed):
    """What is wrong with a script that ended with `status` on `plant`,
    which changed `changed` messages; None when nothing is."""
    if plant == "none" or not changed:
        return None if status == 0 else f"fails (status {status}) on a server that answered as the real one"
    return None if status != 0 else f"passes on a server that answered {changed} messages wrongly"


def run(args):
    real = args.bin.resolve()
    wrong = []
    with tempfile.TemporaryDirectory() as scratch:
        scratch = pathlib.Path(scratch).resolve()
        directory = tools(real, scratch)
        for script, arguments in SCRIPTS.items():
            if args.only and script != args.only:
                continue
            words = arguments.split()
            for plant in ["none", *PLANTS]:
                changed = scratch / "changed"
                changed.write_text("")
                tools_of = real if plant == "none" and script in PROCESS else directory
                command = [sys.executable, str(ROOT / "scripts" / script)] + [
                    word.replace("$BIN", str(tools_of)).replace("$FPRIME", str(args.fprime.resolve()))
                    .replace("$ROOT", str(ROOT)) for word in words]
                done = subprocess.run(command, capture_output=True, text=True, cwd=ROOT, env={
                    **os.environ, "FPP_WRONG_ANSWER": plant, "FPP_WRONG_ANSWER_CHANGED": str(changed)})
                count = len(changed.read_text().splitlines())
                if script in PROCESS and plant != "none" and not count:
                    print(f"       {script} on {plant}: no message changed, not judged", flush=True)
                    continue
                problem = verdict(plant, done.returncode, count)
                print(f"{'FAILED' if problem else 'ok    '} {script} on {plant}: status {done.returncode}, "
                      f"{count} messages changed", flush=True)
                if problem:
                    wrong.append(f"{script} {problem} ({plant})")
                    print((done.stdout + done.stderr)[-1500:])
    if wrong:
        sys.exit("error: " + "\n  ".join(wrong))
    print(f"{len(SCRIPTS) if not args.only else 1} scripts: each passes on the real answers and fails on "
          f"every one of the {len(PLANTS)} plants that changes a message")


def self_test():
    place = {"uri": "file:///a.fpp", "range": {"start": {"line": 1, "character": 0}, "end": {"line": 1, "character": 1}}}
    answers = {
        "hover-null": ("textDocument/hover", {"contents": "x"}, None),
        "def-shift": ("textDocument/definition", dict(place),
                      {**place, "range": {"start": {"line": 2, "character": 0}, "end": {"line": 2, "character": 1}}}),
        "refs-drop": ("textDocument/references", [1, 2], [1]),
        "completion-drop": ("textDocument/completion", [{"label": "a"}, {"label": "b"}], [{"label": "a"}]),
        "symbols-empty": ("textDocument/documentSymbol", [{"name": "a"}], []),
        "tokens-empty": ("textDocument/semanticTokens/full", {"data": [0, 1, 2, 3, 4]}, {"data": []}),
    }
    cases = 0
    for plant, (method, result, expected) in answers.items():
        message = {"id": 1, "result": json.loads(json.dumps(result))}
        assert change(plant, message, method) and message["result"] == expected, (plant, message)
        # The answer to another request, an error, and an answer that is
        # already what the plant makes: not changed
        for other, kept in [("textDocument/other", {"id": 1, "result": result}),
                            (method, {"id": 1, "error": {"code": 1}}), (method, {"id": 1, "result": expected})]:
            if plant in ("def-shift", "completion-drop") and kept.get("result") == expected and other == method:
                # These two change any answer that has something
                continue
            before = json.dumps(kept)
            assert not change(plant, kept, other) and json.dumps(kept) == before, (plant, other, kept)
        cases += 1
    publish = lambda found: {"method": "textDocument/publishDiagnostics",
                             "params": {"uri": "file:///a.fpp", "diagnostics": list(found)}}
    message = publish(["x", "y"])
    assert change("diag-drop", message, None) and message["params"]["diagnostics"] == ["y"]
    assert not change("diag-drop", publish([]), None)
    message = publish([])
    assert change("diag-extra", message, None) and len(message["params"]["diagnostics"]) == 1
    assert not change("hover-null", publish(["x"]), None)
    assert set(answers) | {"diag-drop", "diag-extra"} == set(PLANTS)
    assert verdict("none", 0, 0) is None and verdict("none", 1, 0)
    assert verdict("hover-null", 1, 3) is None and verdict("hover-null", 0, 3)
    assert verdict("symbols-empty", 0, 0) is None and verdict("symbols-empty", 1, 0)
    for script in SCRIPTS:
        assert (ROOT / "scripts" / script).exists(), script
    print(f"self-test passed: {cases + 2} plants change their message and no other; "
          "a script that passes on a changed message is refused")


def main():
    if sys.argv[1:2] == ["--proxy"]:
        return proxy(sys.argv[2], sys.argv[3:])
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--fprime", type=pathlib.Path, help="a checkout of nasa/fprime (for lsp-smoke.py)")
    parser.add_argument("--bin", type=pathlib.Path, default=ROOT / "target/release", help="directory of the tools")
    parser.add_argument("--only", choices=list(SCRIPTS))
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    if not args.fprime:
        parser.error("--fprime is required")
    run(args)


if __name__ == "__main__":
    main()
