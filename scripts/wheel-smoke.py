#!/usr/bin/env python3
"""Install a built wheel into a fresh virtual environment and run what it ships.

    scripts/wheel-smoke.py fprime-fpp-format fpp_format/dist

The wheels are what `pip install` gives a user, so the check runs the
installed entry point, not the build tree: a wheel that is built but cannot be
installed or started fails here.
"""

import json
import lsp_answers
import pathlib
import platform
import subprocess
import sys
import tempfile
import venv

MODEL = "constant a = 1\n"

# What the tools are run on: a component with a port, and a use of a constant
# that is not defined (line 4, columns 15 to 17).
UNFORMATTED = """\
module M {
port P
  passive component C { sync input port p: P }
constant b = zz
}
"""
FORMATTED = """\
module M {
    port P
    passive component C {
        sync input port p: P
    }
    constant b = zz
}
"""
UNDEFINED = "symbol zz is not defined"

RULES = """\
[[group]]
node = "DefComponent"
generate = ["ComponentAc.hpp"]
"""


def frames(directory, *messages):
    """LSP messages with their headers, with `$URI` the document of the test."""
    uri = (directory / "model.fpp").as_uri()
    text = ""
    for message in messages:
        content = json.dumps({"jsonrpc": "2.0", **message}).replace("$URI", uri)
        text += f"Content-Length: {len(content.encode())}\r\n\r\n{content}"
    return text.encode()


def answers(output):
    """The messages of the server: (answers by id, notifications by method)."""
    by_id, by_method = {}, {}
    while output:
        header, _, output = output.partition(b"\r\n\r\n")
        length = int(header.split(b"Content-Length: ")[1].split(b"\r\n")[0])
        message, output = json.loads(output[:length]), output[length:]
        if "method" in message:
            by_method.setdefault(message["method"], []).append(message.get("params"))
        else:
            by_id[message["id"]] = lsp_answers.checked(message, "request %r" % message["id"])
    return by_id, by_method


def lsp(binary, directory):
    """The server reports the error of the model, formats it and draws the
    component, each as the tool of the build tree does."""
    document = {"textDocument": {"uri": "$URI"}}
    (directory / ".fpp-lsp").write_text("scanWorkspace: true\n")
    (directory / "model.fpp").write_text(UNFORMATTED)
    messages = frames(
        directory,
        {"id": 1, "method": "initialize", "params": {
            "capabilities": {}, "rootUri": directory.as_uri(),
            "workspaceFolders": [{"uri": directory.as_uri(), "name": "model"}],
        }},
        {"method": "initialized", "params": {}},
        {"method": "textDocument/didOpen", "params": {"textDocument": {
            "uri": "$URI", "languageId": "fpp", "version": 1, "text": UNFORMATTED,
        }}},
        {"id": 2, "method": "textDocument/formatting", "params": {
            **document, "options": {"tabSize": 2, "insertSpaces": True},
        }},
        # The component is drawn once the model is correct
        {"method": "textDocument/didChange", "params": {
            "textDocument": {"uri": "$URI", "version": 2},
            "contentChanges": [{"text": UNFORMATTED.replace("zz", "1")}],
        }},
        {"id": 3, "method": "fpp/diagram", "params": {"kind": "component", "name": "M.C"}},
        {"id": 4, "method": "shutdown"},
        {"method": "exit"},
    )
    done = subprocess.run([binary], input=messages, capture_output=True, timeout=60, cwd=directory)
    assert done.returncode == 0, done
    by_id, by_method = answers(done.stdout)
    assert "capabilities" in by_id[1]["result"], by_id[1]
    reported = [
        (d["message"], *((d["range"][end]["line"], d["range"][end]["character"]) for end in ("start", "end")))
        for published in by_method["textDocument/publishDiagnostics"]
        for d in published["diagnostics"]
    ]
    at = lambda character: (3, character)
    assert set(reported) == {(UNDEFINED, at(13), at(15))}, reported
    assert [edit["newText"] for edit in by_id[2]["result"]] == [FORMATTED], by_id[2]
    assert '"M.C"' in json.dumps(by_id[3]["result"]), by_id[3]
    assert '"p"' in json.dumps(by_id[3]["result"]), by_id[3]
    # The installed entry point is the same process however it is started
    # (on macOS the server starts itself once more: lsp-restart.py, which
    # reads the processes as POSIX systems show them)
    if platform.system() == "Windows":
        return
    restart = pathlib.Path(__file__).resolve().parent / "lsp-restart.py"
    subprocess.run([sys.executable, str(restart), "--server", str(binary)], check=True, timeout=600)


def formatter(binary, directory):
    """The formatter formats a model, and keeps a formatted model as it is."""
    model = directory / "model.fpp"
    for text in (UNFORMATTED, FORMATTED):
        model.write_text(text)
        subprocess.run([binary, str(model)], check=True, timeout=60)
        assert model.read_text() == FORMATTED, model.read_text()


def query(binary, directory):
    """The query tool lists the file of the component of the model."""
    (directory / "model.fpp").write_text(UNFORMATTED)
    (directory / "rules.toml").write_text(RULES)
    done = subprocess.run(
        [binary, "--rules", "rules.toml", "-d", "out", "--", "model.fpp"],
        capture_output=True, check=True, timeout=60, cwd=directory, text=True,
    )
    assert pathlib.Path(done.stdout.strip()) == directory / "out" / "CComponentAc.hpp", done


def bindings(python, _directory):
    """The module loads, analyzes a model and reports its error."""
    code = f"""
import fpp
assert len(fpp.analyze(source={MODEL!r}, uri='model.fpp').ast) == 1
model = fpp.analyze(source={UNFORMATTED!r}, uri='model.fpp')
found = [(d.message, d.location.line, d.location.column) for d in model.diagnostics]
assert found == [({UNDEFINED!r}, 3, 13)], found
"""
    subprocess.run([python, "-c", code], check=True, timeout=60)


# Package: (the installed program, or None for the interpreter; its check)
PACKAGES = {
    "fprime-fpp-lsp": ("fpp_lsp_server", lsp),
    "fprime-fpp-format": ("fpp-format", formatter),
    "fprime-fpp-query": ("fpp-query", query),
    "fprime-fpp-python": (None, bindings),
}


def translated(wheel):
    """Whether `wheel` is an x86_64 wheel on an arm64 Mac, where it runs under Rosetta."""
    return (
        sys.platform == "darwin"
        and platform.machine() == "arm64"
        and wheel.name.endswith("_x86_64.whl")
    )


def x86_64_python(python, scratch):
    """A command that runs `python`, a universal interpreter, as x86_64.

    An arm64 Mac starts a universal interpreter as arm64, and pip then
    refuses an x86_64 wheel.
    """
    wrapper = scratch / "python-x86_64"
    wrapper.write_text(f'#!/bin/sh\nexec arch -x86_64 "{python}" "$@"\n')
    wrapper.chmod(0o755)
    return wrapper


def main():
    package, dist = sys.argv[1], pathlib.Path(sys.argv[2])
    wheels = sorted(dist.glob("*.whl"))
    assert len(wheels) == 1, f"one wheel expected in {dist}: {wheels}"
    program, check = PACKAGES[package]
    with tempfile.TemporaryDirectory() as scratch:
        scratch = pathlib.Path(scratch).resolve()
        venv.create(scratch / "venv", with_pip=True)
        scripts = scratch / "venv" / ("Scripts" if sys.platform == "win32" else "bin")
        python = scripts / ("python.exe" if sys.platform == "win32" else "python")
        if translated(wheels[0]):
            python = x86_64_python(python, scratch)
        subprocess.run([python, "-m", "pip", "install", "--quiet", wheels[0]], check=True)
        suffix = ".exe" if sys.platform == "win32" else ""
        check(scripts / (program + suffix) if program else python, scratch)
    print(f"{package}: {wheels[0].name} installs and runs")


if __name__ == "__main__":
    main()
