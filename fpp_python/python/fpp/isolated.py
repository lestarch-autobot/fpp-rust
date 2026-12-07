"""Diagnostics of a model that is not trusted, from a process of its own.

`fpp.parse` and `fpp.analyze` run in the calling process: a `timeout` ends the
wait but not the compiler thread, and nothing bounds the memory. For a model
whose cost is not known, ask here first: the compiler runs in a child process
with a memory limit, which is killed when the time is up.

    import fpp.isolated
    errors = fpp.isolated.diagnostics(source=text, timeout=10.0)

The syntax tree and the model cannot cross the process boundary; only the
rendered diagnostics come back.
"""

import json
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


def diagnostics(paths=None, *, source=None, uri="<string>", imports=None, analyze=True,
                timeout=30.0, memory_limit=4 << 30):
    """The diagnostics of `fpp.analyze` (or of `fpp.parse` with
    `analyze=False`) on the same arguments, as strings.

    Raises `TimeoutError` if the compiler is not done after `timeout`
    seconds (the process is killed), `MemoryError` if the process ends
    otherwise, which is what reaching `memory_limit` (bytes of address space;
    enforced where the platform has `RLIMIT_AS`) does, and the `ValueError`
    or `OSError` of the call itself.
    """
    options = {"source": source, "uri": uri}
    if analyze:
        options["imports"] = imports
    request = {"paths": paths, "options": options, "analyze": analyze, "memory_limit": memory_limit}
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
