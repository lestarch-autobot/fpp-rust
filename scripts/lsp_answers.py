#!/usr/bin/env python3
"""The answer of a language server to a request of a script: an error is a failure.

usage: scripts/lsp_answers.py --self-test

Every script that speaks to `fpp_lsp_server` takes each answer through
`checked`: an answer that is an error ends the script, unless the caller
says that the request is one that the server must refuse (`error=True`:
then an answer that is no error ends it). Five scripts read only the
answers they compare and took an error for `initialize` or `shutdown` as
an answer (eighteenth review; plan of the close-out of unit F, WP-19).

`--self-test` (CI, with the workflow lint): `checked` on planted answers,
and every script of this directory that frames a message
(`Content-Length`) calls it, or is one of OWN, which fail on an error
answer in their own client.
"""

import pathlib
import re
import sys

# The scripts whose client fails on an error answer by itself, and the text
# of that check
OWN = {
    "lsp-smoke.py": '"error" in response',
    "lsp-requests-vs-scala.py": 'if "error" in answer',
    "robustness-soak.py": 'if "error" in response',
}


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
        if path.name == "lsp_answers.py" or "Content-Length" not in text:
            continue
        if path.name in OWN:
            if OWN[path.name] not in text:
                problems.append(f"{path.name}: its check `{OWN[path.name]}` is gone")
        elif not re.search(r"^import lsp_answers$", text, re.M) or "lsp_answers.checked(" not in text:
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
            (scratch / name).write_text(frame + check + "\n")
        assert unchecked(scratch) == [], unchecked(scratch)
        scripts = {
            "a client that does not check": ("bad.py", frame),
            "a client that imports and does not check": ("bad.py", "import lsp_answers\n" + frame),
            "a client whose own check is gone": ("lsp-smoke.py", frame),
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
    problems = unchecked(pathlib.Path(__file__).resolve().parent)
    if problems:
        sys.exit("error: " + "\n  ".join(problems))
    print(f"self-test passed: {len(planted) + len(scripts)} planted answers and clients refused; "
          "every client of the scripts fails on an error answer")


if __name__ == "__main__":
    if sys.argv[1:] != ["--self-test"]:
        sys.exit(__doc__.split("\n\n")[1])
    self_test()
