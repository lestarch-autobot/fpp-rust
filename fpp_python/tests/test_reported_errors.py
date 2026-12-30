"""The bindings report the errors that `fpp-check` reports, where it does.

The models and what the Scala tools say of them are those of
`scripts/reported-errors.py` (`tests/reported-errors/expected.tsv`, written
from the reference tools): one error each. A diagnostic that follows from the
first error, one more syntax error after it, or a place other than that of
`fpp-check` fails here.
"""

import importlib.util
import pathlib

import pytest

import fpp

SCRIPT = pathlib.Path(__file__).resolve().parents[2] / "scripts/reported-errors.py"

spec = importlib.util.spec_from_file_location("reported_errors", SCRIPT)
reported = importlib.util.module_from_spec(spec)
spec.loader.exec_module(reported)

EXPECTED = reported.read_expected()
CASES = reported.cases()


def test_the_models_are_those_of_the_reference():
    assert [name for name, _, _ in CASES] == list(EXPECTED)
    assert len(CASES) >= 418
    assert all(cells[0] is not None for cells in EXPECTED.values())
    # No cell is a run of the reference that told nothing
    assert not any(cell and "Unknown option" in cell[3] for cells in EXPECTED.values() for cell in cells)
    assert sum(1 for cells in EXPECTED.values() if cells[1] is not None) >= 36


@pytest.mark.parametrize("shard", range(8))
def test_one_error_and_its_place(shard):
    failures = [
        f"{cell} {case[0]}: {text}"
        for case in CASES[shard::8]
        for cell, text in reported.check_python(case, EXPECTED[case[0]], fpp)
    ]
    assert not failures, "\n".join(failures)


def test_no_error_that_follows_from_the_first():
    # The module has no `x`: `M` is not then "not a constant"
    model = fpp.analyze(source="module M {}\nconstant d = M.x\n", uri="m.fpp")
    assert [d.display for d in model.diagnostics] == ["m.fpp:2:16: error: symbol x is not defined"]
    # The parser reads on after the brace that is not written
    model = fpp.analyze(source="struct S { x: U32 \nconstant e = 1\nconstant f = e\n", uri="m.fpp")
    assert [d.display for d in model.diagnostics] == ["m.fpp:2:1: error: } expected"]
    model = fpp.analyze(source="constant a = 1\nconstant a = 2\nconstant b = c\n", uri="m.fpp")
    assert [d.message for d in model.diagnostics] == ["redefinition of symbol a"]


def test_display_has_the_place_of_fpp_check():
    # `fpp-check` prints `m.fpp:2.0`: the break that ends line 1
    model = fpp.analyze(source="instance c\nconstant a = 1\n", uri="m.fpp")
    (error,) = model.diagnostics
    assert error.display == "m.fpp:2:0: error: : expected"
    # The token that is not there is after the end of line 1
    assert (error.location.line, error.location.column) == (0, 10)
    # `fpp-check` prints `m.fpp: end of input`
    model = fpp.analyze(source="constant a = \n", uri="m.fpp")
    (error,) = model.diagnostics
    assert error.display == "m.fpp: end of input: error: expression expected"


def test_the_rule_of_the_editor_is_not_of_the_bindings():
    assert not hasattr(fpp.Analysis, "errors_outside_the_rule")
