"""The time limits of the tests and scripts of the developer tools.

Every limit of a script is `seconds(n)`: `n` seconds on an idle machine,
times the factor `FPP_TEST_TIME_FACTOR` of the environment (a whole number,
1 without the variable). The tests in Rust read the same variable
(`fpp_lsp_server/tests/support/limits.rs`), and the `Load` workflow runs the
required tests once on a machine that is kept busy, with the factor set.

A limit is a hang guard: it ends a run that would not end. No check passes
or fails by how long a step took (`docs/test-timing.md`).
"""

import os
import sys

VARIABLE = "FPP_TEST_TIME_FACTOR"


def factor(environment=None):
    """The factor of the environment; an error for what is no whole number
    of 1 at least."""
    text = (os.environ if environment is None else environment).get(VARIABLE, "1")
    if not text.isascii() or not text.isdigit() or int(text) < 1:
        sys.exit(f"error: {VARIABLE} is {text!r}: a whole number of 1 at least is needed")
    return int(text)


def seconds(idle):
    """`idle` seconds, times the factor."""
    return idle * factor()
