"""Vector types and range types (docs/V4.md): syntax, types and values."""

import pytest

import fpp as f
from fpp import AstVisitor, Type, Value
from fpp.ast import DefVector, Expr, IntegerKind, TypeName

SRC = """
type FwSizeStoreType = U16
vector V = <3> U8 in [1, 9] default < 1, 2 > format "{x}"
vector W = <2: U32> V
type R = F32 in (--, 2.5)
constant c = < 1, 2 >
constant none = < >
"""


@pytest.fixture(scope="module")
def m():
    model = f.analyze(source=SRC, uri="vectors.fpp")
    assert not model.has_errors, [d.message for d in model.diagnostics]
    return model


def test_a_visitor_reaches_vectors(m):
    names = []

    class Names(AstVisitor):
        def visit_DefVector(self, node):
            names.append(node.name)
            super().visit_DefVector(node)

    for unit in m.ast:
        Names().visit(unit)
    assert names == ["V", "W"]


def test_the_type_of_a_vector(m):
    node = m.lookup("V").definition
    assert isinstance(node, DefVector)
    v = node.resolved_type
    assert isinstance(v, Type.Vector)
    assert v.max_size == 3
    assert v.length_rep_type is None
    assert isinstance(v.default, Value.Vector)
    w = m.lookup("W").definition.resolved_type
    assert w.length_rep_type.value == IntegerKind.U32
    assert w.anon_vector.elt_type == v


def test_the_type_of_a_range(m):
    r = m.lookup("R").definition.resolved_type.underlying_type
    assert isinstance(r, Type.Range)
    assert r.lower is None
    assert r.upper.value.value == 2.5
    assert isinstance(m.lookup("V").definition.resolved_type.anon_vector.elt_type, Type.Range)
