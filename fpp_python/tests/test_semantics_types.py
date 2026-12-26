"""Type-resolution tests over the `Type` union mirror of
`fpp_analysis::semantics::Type`.

Entities are located by qualified name via `Model.lookup`; their resolved type
is read through `symbol.definition.resolved_type`. `Type` is the base class, each
variant is a nested subclass of it (`Type.Array`), and `Type.Variant` is the
closed union over them. Public native fields are getters (`Type.Array.anon_array`,
`Type.Enum.rep_type`) and `&self`/`&Arc<Self>` methods are getters too
(`is_int`, `underlying_type`).
"""

import pytest

import fpp as f
from fpp import (
    Symbol,
    Type,
)
from fpp.ast import IntegerKind

SRC = """
module M {
  array Arr = [4] U32
  enum E: I32 { A, B }
  struct S { x: U32, y: F32 }
  type Alias = U16
  type A2 = Arr
}
"""


@pytest.fixture(scope="module")
def m():
    model = f.analyze(source=SRC, uri="types.fpp")
    assert not model.has_errors, [d.message for d in model.diagnostics]
    return model


def rtype(m, qn):
    return m.lookup(qn).definition.resolved_type


def test_array_type(m):
    t = rtype(m, "M.Arr")
    assert isinstance(t, Type.Array)
    assert isinstance(t, Type)
    # `Type.Array.anon_array` rewraps into the structural anonymous-array type.
    aa = t.anon_array
    assert isinstance(aa, Type.AnonArray)
    assert aa.size == 4
    assert isinstance(aa.elt_type, Type.PrimitiveInt)
    assert aa.elt_type.value == IntegerKind.U32
    # The `node` field bridges to the defining AST wrapper; a symbol's `node_id`
    # is that node's id.
    assert t.node.node_id == m.lookup("M.Arr").node_id


def test_enum_type(m):
    t = rtype(m, "M.E")
    assert isinstance(t, Type.Enum)
    assert t.rep_type == IntegerKind.I32
    assert t.is_displayable is True


def test_struct_type(m: f.Model):
    t = rtype(m, "M.S")
    assert isinstance(t, Type.Struct)
    anon = t.anon_struct
    assert [name for name, _ in anon.members] == ["x", "y"]
    assert isinstance(anon.get_member("x"), Type.PrimitiveInt)
    assert isinstance(anon.get_member("y"), Type.Float)


def test_alias_type(m):
    t = rtype(m, "M.Alias")
    assert isinstance(t, Type.Alias)
    # `alias_type` is the immediate aliased type; `underlying_type` (a base method
    # getter) follows the alias chain. Both resolve to U16 here.
    assert isinstance(t.alias_type, Type.PrimitiveInt)
    assert t.alias_type.value == IntegerKind.U16
    assert isinstance(t.underlying_type, Type.PrimitiveInt)
    assert t.underlying_type.value == IntegerKind.U16


def test_type_predicates(m):
    # An alias type is not an integer type; its underlying type is
    assert rtype(m, "M.Alias").is_int is False
    assert rtype(m, "M.Alias").underlying_type.is_int is True
    assert rtype(m, "M.E").is_int is False
    assert rtype(m, "M.Arr").is_numeric is False


def test_symbols_are_union_subclasses(m):
    arr = m.lookup("M.Arr")
    assert isinstance(arr, Symbol.ArrayType)
    assert isinstance(arr, Symbol)
    assert isinstance(m.lookup("M.E"), Symbol.EnumType)


def test_type_map_is_populated(m):
    tm = m.analysis.type_map
    assert tm  # node-id-keyed dict of resolved types
    assert all(isinstance(k, int) for k in tm)
    assert all(isinstance(v, Type) for v in tm.values())
    # The array's resolved type is registered under its def node id.
    arr_node = m.lookup("M.Arr").node_id
    assert isinstance(tm[arr_node], Type.Array)


def test_symbol_value_equality(m):
    assert m.lookup("M.Arr") == m.lookup("M.Arr")


def test_a_type_is_equal_to_itself():
    """`==` is reflexive for every type and value; `identical()` is the
    relation of the analysis, which is false for a type without a definition"""
    import fpp

    model = fpp.analyze(source=(
        "array A = [3] U32\nstruct S { x: A, y: string size 4 }\n"
        'constant c = { a = [1, 2], s = "x" }\nconstant d = { a = [1, 2], s = "x" }\n'
    ))
    types = list(model.analysis.type_map.values())
    kinds = {type(ty) for ty in types}
    assert {Type.AnonArray, Type.AnonStruct, Type.String, Type.Array} <= kinds
    for ty in types:
        assert ty == ty, ty
        assert not ty != ty, ty
        assert hash(ty) == hash(ty)
        assert ty != 5
    for again, ty in zip(model.analysis.type_map.values(), types):
        # Two objects for one type of the model
        assert again == ty and hash(again) == hash(ty)
    anon = next(ty for ty in types if isinstance(ty, Type.AnonArray))
    assert anon.identical(anon) is False
    named = next(ty for ty in types if isinstance(ty, Type.Array))
    assert named.identical(named) is True


def test_model_objects_are_not_copied_or_pickled():
    import copy
    import pickle

    import fpp

    model = fpp.analyze(source="constant c = { a = [1, 2] }\n")
    for obj in [model, *model.analysis.type_map.values(), *model.analysis.value_map.values()]:
        for call in (copy.copy, copy.deepcopy, pickle.dumps):
            with pytest.raises(TypeError):
                call(obj)


def test_equality_is_reflexive_and_agrees_with_hash_for_every_class():
    """For every class that a model with a topology gives (the classes are
    found by the walk, not listed): `==` is reflexive and symmetric, and
    equal objects hash alike, whether the class compares by handle, by
    value or by the relation of the analysis"""
    import os
    import sys

    import fpp

    sys.path.insert(0, os.path.dirname(__file__))
    try:
        import deep_walk
    finally:
        sys.path.pop(0)
    model = fpp.analyze(source=(
        "type FwSizeStoreType = U16\nport P\nenum E { A, B }\narray R = [2] E\nstruct S { x: R, s: string size 4 }\n"
        "passive component C { sync input port i: [4] P\n output port o: [4] P\n"
        " }\n"
        "instance a: C base id 0x100\ninstance b: C base id 0x200\n"
        "topology T { instance a\n instance b\n"
        " connections K {\n  b.o -> a.i[0]\n  a.o[0] -> b.i\n } }\n"
        'constant c = { a = [1, 2], s = "x", f = 1.5, e = E.A }\n'
    ), uri="x.fpp")
    assert not model.has_errors
    panics = []
    classes, _, _ = deep_walk.walk(model, panics)
    assert not panics, panics
    assert len(classes) > 30, classes
    assert {"Connection", "Type.AnonArray", "Value.AnonStruct"} <= set(classes), classes
    # The check finds a class that is not equal to itself
    class Odd:
        def __eq__(self, other):
            return False
    assert deep_walk.equality_defects([Odd()]) == [
        "test_equality_is_reflexive_and_agrees_with_hash_for_every_class.<locals>.Odd: not equal to itself"
    ]


@pytest.mark.parametrize(
    "definition",
    [
        "struct T{k} {{ x: T{n} }}",
        "array T{k} = [2] T{n}",
        "type T{k} = T{n}",
    ],
)
def test_the_scala_hash_of_a_chain_of_types_is_taken_once_per_type(definition):
    """A type holds its default value, which holds the types of its members:
    hashed where they are met, a chain of 100 takes 2^100 steps."""
    import time

    source = "".join(definition.format(k=k, n=k + 1) + "\n" for k in range(100))
    model = f.analyze(source=source + "type T100 = U32\n", uri="chain.fpp")
    assert not model.has_errors, [d.message for d in model.diagnostics]
    # Processor time, which a loaded machine does not lengthen: 300 steps
    # or 2^100, no bound between them is narrow
    start = time.process_time()
    first = model.analysis.type_scala_hash(rtype(model, "T0"))
    assert model.analysis.type_scala_hash(rtype(model, "T0")) == first
    assert model.analysis.type_scala_hash(rtype(model, "T1")) != first
    assert time.process_time() - start < 5


def test_a_symbol_that_opens_no_scope_has_no_scope():
    """`Analysis.get_symbol_scope` gives `None` for a symbol that opens no
    scope (it panicked), and a scope for one that does. `get_scope` takes a
    `ScopeOwner`, which Python cannot construct and no object hands out, so
    its test is the Rust one (`fpp_analysis/tests/scopes.rs`)"""
    model = f.analyze(source=(
        "module M { constant d = 1 }\nconstant c = M.d\n"
        "passive component C {}\ninstance i: C base id 0x100\n"
        "topology T { instance i }\n"
    ))
    assert not model.has_errors, [d.message for d in model.diagnostics]
    a = model.analysis
    assert a.get_symbol_scope(None) is not None
    for name, opens in (("i", False), ("c", False), ("M.d", False), ("M", True), ("C", True), ("T", False)):
        symbol = model.lookup(name)
        assert symbol is not None, name
        assert (a.get_symbol_scope(symbol) is not None) == opens, name
        assert (a.lookup_scope(symbol) is not None) == opens, name
