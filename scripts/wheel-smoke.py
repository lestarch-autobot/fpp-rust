#!/usr/bin/env python3
"""Install a built wheel into a fresh virtual environment and run what it ships.

    scripts/wheel-smoke.py fprime-fpp-format fpp_format/dist

The wheels are what `pip install` gives a user, so the check runs the
installed entry point, not the build tree: a wheel that is built but cannot be
installed or started fails here.
"""

import pathlib
import subprocess
import sys
import tempfile
import venv

MODEL = "constant a = 1\n"

INITIALIZE = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"capabilities":{}}}'
INITIALIZED = '{"jsonrpc":"2.0","method":"initialized","params":{}}'


def frame(message):
    """An LSP message with its header."""
    return f"Content-Length: {len(message)}\r\n\r\n{message}".encode()


def lsp(binary, _directory):
    """The server answers `initialize` and ends when its input ends."""
    messages = frame(INITIALIZE) + frame(INITIALIZED)
    done = subprocess.run([binary], input=messages, capture_output=True, timeout=60)
    assert b'"capabilities"' in done.stdout, done


def formatter(binary, directory):
    """The formatter keeps a formatted model as it is."""
    model = directory / "model.fpp"
    model.write_text(MODEL)
    subprocess.run([binary, str(model)], check=True, timeout=60)
    assert model.read_text() == MODEL, model.read_text()


def query(binary, _directory):
    """The query tool starts and describes itself."""
    done = subprocess.run([binary, "--help"], capture_output=True, check=True, timeout=60)
    assert b"fpp-query" in done.stdout, done


def bindings(python, _directory):
    """The module loads and analyzes a model."""
    code = f"import fpp; assert len(fpp.analyze(source={MODEL!r}, uri='model.fpp').ast) == 1"
    subprocess.run([python, "-c", code], check=True, timeout=60)


# Package: (the installed program, or None for the interpreter; its check)
PACKAGES = {
    "fprime-fpp-lsp": ("fpp_lsp_server", lsp),
    "fprime-fpp-format": ("fpp-format", formatter),
    "fprime-fpp-query": ("fpp-query", query),
    "fprime-fpp-python": (None, bindings),
}


def main():
    package, dist = sys.argv[1], pathlib.Path(sys.argv[2])
    wheels = sorted(dist.glob("*.whl"))
    assert len(wheels) == 1, f"one wheel expected in {dist}: {wheels}"
    program, check = PACKAGES[package]
    with tempfile.TemporaryDirectory() as scratch:
        scratch = pathlib.Path(scratch)
        venv.create(scratch / "venv", with_pip=True)
        scripts = scratch / "venv" / ("Scripts" if sys.platform == "win32" else "bin")
        python = scripts / ("python.exe" if sys.platform == "win32" else "python")
        subprocess.run([python, "-m", "pip", "install", "--quiet", wheels[0]], check=True)
        suffix = ".exe" if sys.platform == "win32" else ""
        check(scripts / (program + suffix) if program else python, scratch)
    print(f"{package}: {wheels[0].name} installs and runs")


if __name__ == "__main__":
    main()
