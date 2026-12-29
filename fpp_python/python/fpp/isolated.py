"""Diagnostics of a model that is not trusted, from a process of its own.

`fpp.parse` and `fpp.analyze` build their result in the calling process, where
a compiler that is running cannot be stopped. Here the compiler runs in a
child process with a memory limit, which is killed when the time is up. A
call of `fpp.parse` or `fpp.analyze` with `timeout=` asks here first, and
compiles in the calling process only what the child process has finished in
time.

    import fpp.isolated
    errors = fpp.isolated.diagnostics(source=text, timeout=10.0)

The syntax tree and the model cannot cross the process boundary; only the
rendered diagnostics come back.
"""

import json
import os
import subprocess
import sys

_CHILD = """
import json, sys
request = json.load(sys.stdin)
try:
    import resource
    limit = request["memory_limit"]
    resource.setrlimit(resource.RLIMIT_AS, (limit, limit))
except (ImportError, ValueError, OSError):
    pass  # no such limit on this platform: the time limit still holds
import fpp
call = fpp.analyze if request["analyze"] else fpp.parse
try:
    result = call(request["paths"], **request["options"])
    answer = {"diagnostics": [str(diagnostic) for diagnostic in result.diagnostics]}
except (ValueError, OSError, RecursionError) as error:
    answer = {"error": type(error).__name__, "message": str(error)}
json.dump(answer, sys.stdout)
"""

_ERRORS = {"ValueError": ValueError, "OSError": OSError, "RecursionError": RecursionError}

# The least address space a Python process with the compiler loaded starts in
_MIN_MEMORY_LIMIT = 64 << 20
_MAX_MEMORY_LIMIT = 1 << 62
_MAX_TIMEOUT = 1e9


def _text(name, value, optional=False):
    """`value` as a string that can be sent to the child"""
    if value is None and optional:
        return None
    if not isinstance(value, str):
        raise TypeError(f"{name} must be a str, not {type(value).__name__}")
    try:
        value.encode()
    except UnicodeEncodeError:
        raise ValueError(f"{name} is not valid Unicode text") from None
    return value


def _paths(name, value):
    """`value` as a list of paths: `None`, one path or an iterable of paths"""
    if value is None:
        return None
    if isinstance(value, (str, bytes, os.PathLike)):
        return [_text(name, os.fspath(value))]
    try:
        items = list(value)
    except TypeError:
        raise ValueError("expected a file path (str or os.PathLike) or an iterable of file paths") from None
    return [_text(name, os.fspath(item) if isinstance(item, os.PathLike) else item) for item in items]


def _number(name, value, least, most, kinds):
    if isinstance(value, bool) or not isinstance(value, kinds):
        raise TypeError(f"{name} must be a number, not {type(value).__name__}")
    # A NaN fails both comparisons
    if not least <= value <= most:
        raise ValueError(f"{name} must be a number from {least} to {most}")
    return value


def diagnostics(paths=None, *, source=None, uri="<string>", imports=None, analyze=True,
                timeout=30.0, memory_limit=4 << 30):
    """The diagnostics of `fpp.analyze` (or of `fpp.parse` with
    `analyze=False`) on the same arguments, as strings.

    `timeout` is in seconds, from 0 to 1e9; `memory_limit` is in bytes of
    address space, from 64 MiB, and is enforced where the platform has
    `RLIMIT_AS` (Linux; not macOS). Arguments are checked here, before the
    child process starts: `TypeError` or `ValueError` as for `fpp.analyze`.

    Raises `TimeoutError` if the compiler is not done after `timeout`
    seconds (the process is killed), `MemoryError` if the process ends
    otherwise, which is what reaching `memory_limit` does, and the
    `ValueError` or `OSError` of the call itself.
    """
    options = {"source": _text("source", source, optional=True), "uri": _text("uri", uri)}
    if analyze:
        options["imports"] = _paths("imports", imports)
    elif imports is not None:
        raise TypeError("imports is an argument of analyze only")
    timeout = _number("timeout", timeout, 0, _MAX_TIMEOUT, (int, float))
    memory_limit = _number("memory_limit", memory_limit, _MIN_MEMORY_LIMIT, _MAX_MEMORY_LIMIT, int)
    request = {"paths": _paths("paths", paths), "options": options, "analyze": bool(analyze),
               "memory_limit": memory_limit}
    try:
        done = subprocess.run([sys.executable, "-c", _CHILD], input=json.dumps(request).encode(),
                              capture_output=True, timeout=timeout)
    except subprocess.TimeoutExpired:
        raise TimeoutError(f"the FPP compiler is not done after {timeout} s") from None
    if done.returncode != 0:
        last = done.stderr.decode(errors="replace").strip().splitlines()[-1:]
        raise MemoryError(f"the FPP compiler process ended with status {done.returncode}: {' '.join(last)}")
    answer = json.loads(done.stdout)
    if "error" in answer:
        raise _ERRORS[answer["error"]](answer["message"])
    return answer["diagnostics"]
