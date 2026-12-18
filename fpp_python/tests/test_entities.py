"""Analysis-entity navigation: components, instances, topology, connections.

Everything is reached through the `model.analysis` mirror of
`fpp_analysis::Analysis` — its public maps and query methods — rather than any
curated `Model` accessor.
"""

import pytest

import fpp as f
from fpp import (
    Direction,
    InterfaceInstance,
    Loc,
    PortInstance,
    Span,
    Symbol,
)
from fpp.ast import ComponentKind

SRC = """
port P
passive component C {
  sync input port pIn: P
  output port pOut: P
}
instance a: C base id 0x100
instance b: C base id 0x200
topology T {
  instance a
  instance b
  connections C1 { a.pOut -> b.pIn }
}
"""


@pytest.fixture(scope="module")
def m():
    model = f.analyze(source=SRC, uri="entities.fpp")
    assert not model.has_errors, [d.message for d in model.diagnostics]
    return model


def test_component_map(m):
    a = m.analysis
    (sym, comp) = next(iter(a.component_map.items()))
    assert isinstance(sym, Symbol.Component)
    # Symbol keys support value lookup.
    assert a.component_map[sym] is not None
    assert a.get_qualified_name(sym) == "C"
    assert comp.node.name == "C"
    # The component kind lives on the definition node, not on the semantic entity.
    assert comp.node.kind == ComponentKind.Passive
    assert isinstance(comp.node.location, Loc)
    assert comp.node.location.uri == "entities.fpp"


def test_component_ports(m):
    (comp,) = m.analysis.component_map.values()
    ports = comp.port_interface.port_map
    assert set(ports) == {"pIn", "pOut"}
    # Both are general (non-special) ports, so they land on the same union member.
    assert all(isinstance(p, PortInstance) for p in ports.values())
    assert all(isinstance(p, PortInstance.General) for p in ports.values())
    dirs = {n: p.direction for n, p in ports.items()}
    assert dirs == {"pIn": Direction.Input, "pOut": Direction.Output}
    # `Component.port_map` mirrors the interface's map (fresh wrappers, so compare
    # by name rather than by identity).
    assert {n: p.unqualified_name for n, p in comp.port_map.items()} == {
        n: p.unqualified_name for n, p in ports.items()
    }


def test_component_instances(m):
    a = m.analysis
    insts = {ci.qualified_name: ci for ci in a.component_instance_map.values()}
    assert set(insts) == {"a", "b"}
    assert insts["a"].base_id == 0x100
    assert insts["b"].base_id == 0x200
    # The instance's component symbol keys back into the component map.
    csym = insts["a"].component_symbol
    assert a.component_map[csym].node.name == "C"


def test_component_instance_get_port_instance_identifier(m):
    a = m.analysis
    insts = {ci.qualified_name: ci for ci in a.component_instance_map.values()}
    inst_a = insts["a"]

    pii = inst_a.get_port_instance_identifier("pOut")
    assert pii.qualified_name == "a.pOut"
    assert pii.interface_instance.qualified_name == "a"
    assert pii.port_instance.unqualified_name == "pOut"

    # A name that isn't a port on the instance's component raises a
    # `DiagnosticError` (it throws a `SemanticError`) rather than returning
    # some placeholder.
    with pytest.raises(f.DiagnosticError) as excinfo:
        inst_a.get_port_instance_identifier("nonexistent")
    assert "nonexistent" in excinfo.value.diagnostic.message


def test_topology_connections(m: f.Model):
    a = m.analysis
    (tsym, top) = next(iter(a.topology_map.items()))
    assert isinstance(tsym, Symbol.Topology)
    assert top.name == "T"
    # `connection_map` is keyed by connection-graph name.
    assert set(top.connection_map) == {"C1"}
    (conn,) = top.connection_map["C1"]
    src = conn.from_
    assert src.port.qualified_name == "a.pOut"
    assert conn.to.port.qualified_name == "b.pIn"
    assert conn.is_unmatched is False


def test_span_resolves(m):
    # `Endpoint.loc` is a lazy `Span`; the node getters hand back resolved `Loc`s.
    (top,) = m.analysis.topology_map.values()
    (conn,) = top.connection_map["C1"]
    span = conn.from_.loc
    assert isinstance(span, Span)
    loc = span.resolve()
    assert loc.uri == span.uri == "entities.fpp"
    # `a.pOut` is on the 12th source line (0-indexed 11).
    assert span.line == loc.line == 11
    # Spans are hashable, handle-equal values.
    assert span == conn.from_.loc and hash(span) == hash(conn.from_.loc)


def test_component_location(m):
    (comp,) = m.analysis.component_map.values()
    loc = comp.node.location
    assert loc.uri == "entities.fpp"
    # `passive component C` is on the 3rd source line (0-indexed 2).
    assert loc.line == 2
    assert loc.column == 0


NESTED_TOPOLOGY_SRC = """
port P
passive component C {
  sync input port pIn: P
  output port pOut: P
}
instance c1: C base id 0x100
instance c2: C base id 0x200
topology Inner {
  instance c1
  port innerPort = c1.pOut
}
topology Outer {
  import Inner
  instance c2
  connections C1 { Inner.innerPort -> c2.pIn }
}
"""


@pytest.fixture(scope="module")
def nested_m():
    model = f.analyze(source=NESTED_TOPOLOGY_SRC, uri="nested.fpp")
    assert not model.has_errors, [d.message for d in model.diagnostics]
    return model


def test_topology_instance_get_port_instance_identifier(nested_m):
    a = nested_m.analysis
    outer = next(top for top in a.topology_map.values() if top.unqualified_name == "Outer")
    (inst,) = (k for k in outer.instance_map if isinstance(k, InterfaceInstance.Topology))
    assert inst.qualified_name == "Inner"

    pii = inst.get_port_instance_identifier("innerPort")
    assert pii.qualified_name == "Inner.innerPort"
    assert pii.interface_instance.qualified_name == "Inner"
    assert pii.port_instance.unqualified_name == "innerPort"

    # A name that isn't a top port of the imported topology raises a
    # `DiagnosticError` — "pIn" is a port on the underlying component, not a
    # top port of Inner itself.
    with pytest.raises(f.DiagnosticError) as excinfo:
        inst.get_port_instance_identifier("pIn")
    assert "pIn" in excinfo.value.diagnostic.message


def test_connection_value_identity():
    """Two handles of one connection are equal and hash alike, so the maps
    keyed by `Connection` can be indexed with the connections of the other
    accessors (sixth review of the analysis, finding 5)."""
    source = (
        "port P\n"
        "passive component C { sync input port i: [20] P\n output port o: [20] P }\n"
        "instance a: C base id 0x100\n"
        "instance b0: C base id 0x200\n"
        "instance b1: C base id 0x300\n"
        "topology T { instance a\n instance b0\n instance b1\n"
        " connections K {\n  b0.o -> a.i[0]\n  b1.o -> a.i[0]\n  a.o[0] -> b0.i\n } }\n"
    )
    model = f.analyze(source=source, uri="x.fpp")
    assert not model.has_errors
    (top,) = model.analysis.topology_map.values()
    connections = top.connection_map["K"]
    assert len(connections) == 3
    for c in connections:
        assert c in top.from_port_number_map
        assert c == c
        assert hash(c) == hash(c)
    assert connections[0] != connections[1]
    assert len(set(connections) | set(top.connection_map["K"])) == 3
    for key, value in top.input_connection_map.items():
        payload = (
            [value.connection]
            if isinstance(value, f.ConnectionSet.One)
            else value.value
        )
        assert sorted(payload, key=repr) == sorted(
            top.get_connections_to(key), key=repr
        )
        assert set(payload) == set(top.get_connections_to(key))


_DUPLICATE_CONNECTIONS = (
    "module Fw { port Tlm\n port Time }\n"
    "port P\n"
    "passive component C { sync input port i: [20] P\n output port o: [20] P\n"
    " telemetry port tlmOut\n time get port timeGetOut\n"
    " telemetry t: U32\n telemetry u: U32 }\n"
    "instance a: C base id 0x100\ninstance b0: C base id 0x200\n"
    "deployment topology T { instance a\n instance b0\n"
    " connections K {\n  b0.o -> a.i[0]\n }\n"
    " connections L {\n  b0.o -> a.i[0]\n }\n}\n"
    "system Sys: T\n"
    "state machine S { initial enter A\n signal s\n state A { on s enter B }\n state B }\n"
)


def _two_models():
    return (
        f.analyze(source=_DUPLICATE_CONNECTIONS, uri="x.fpp"),
        f.analyze(source=_DUPLICATE_CONNECTIONS, uri="x.fpp"),
    )


def _topology(model):
    (top,) = model.analysis.topology_map.values()
    return top


def test_duplicate_connections_in_two_graphs_are_two_connections():
    """The same connection written in two graphs of one model: two
    connections (the location is part of the identity), and comparing them
    raises nothing (seventh review of the analysis, finding 2)."""
    model, _ = _two_models()
    assert not model.has_errors
    top = _topology(model)
    k, l = top.connection_map["K"][0], top.connection_map["L"][0]
    assert repr(k) == repr(l)
    assert k != l
    assert not (k == l)
    assert len({k, l}) == 2
    assert k in {k: 1} and k not in {l: 1}
    assert {k: "K", l: "L"}[top.connection_map["L"][0]] == "L"
    # The endpoints carry no location: they are equal
    assert k.from_ == l.from_ and k.to == l.to
    assert hash(k.from_) == hash(l.from_)
    assert len({k.from_, l.from_, k.to, l.to}) == 2


def test_connections_of_two_models_compare_by_value():
    """Handles of two models of the same sources are equal: same endpoints
    at the same file, line and column."""
    m1, m2 = _two_models()
    t1, t2 = _topology(m1), _topology(m2)
    for graph in ("K", "L"):
        c1, c2 = t1.connection_map[graph][0], t2.connection_map[graph][0]
        assert c1 == c2 and hash(c1) == hash(c2)
        assert len({c1, c2}) == 1
        assert c1 in t2.from_port_number_map or not t2.from_port_number_map
    assert t1.connection_map["K"][0] != t2.connection_map["L"][0]
    # A model of the same text under another file name: another location
    other = f.analyze(source=_DUPLICATE_CONNECTIONS, uri="y.fpp")
    c1, c3 = t1.connection_map["K"][0], _topology(other).connection_map["K"][0]
    assert c1 != c3
    assert len({c1, c3}) == 2
    assert c1.from_ == c3.from_
    # A handle outlives the variables of its model
    del other
    assert c3 == c3 and c3 != c1 and hash(c3) == hash(c3)


def test_other_value_identities_across_handles_and_models():
    """`Endpoint`, `QualifiedName`, `TlmChannelEntry` and
    `TransitionGraphNode` compare by value between handles of one model and
    of two models, in sets and as dictionary keys."""
    m1, m2 = _two_models()
    t1, t2 = _topology(m1), _topology(m2)

    # Endpoint
    e1, e2 = t1.connection_map["K"][0].to, t2.connection_map["L"][0].to
    assert e1 == e2 and hash(e1) == hash(e2) and len({e1, e2}) == 1
    assert e1 != t1.connection_map["K"][0].from_
    assert {e1: 1}[e2] == 1

    # QualifiedName
    def names(model):
        return [
            use.name
            for uses in model.analysis.implied_use_map.values()
            for use in uses.constants + uses.ports + uses.types
        ]

    n1, n2 = names(m1), names(m2)
    assert n1 and len(n1) == len(n2)
    for x, y in zip(n1, n2):
        assert x == y and hash(x) == hash(y) and {x: 1}[y] == 1
    assert len(set(n1)) == len(set(n1) | set(n2)) == len({str(n) for n in n1})

    # TlmChannelEntry
    (d1,) = m1.analysis.dictionary_map.values()
    (d2,) = m2.analysis.dictionary_map.values()
    entries1 = d1.tlm_channel_entry_map
    entries2 = d2.tlm_channel_entry_map
    assert len(entries1) == 4
    for ident, entry in entries1.items():
        assert d1.reverse_tlm_channel_entry_map[entry] == ident
        assert d2.reverse_tlm_channel_entry_map[entry] == ident
        assert entry == entries2[ident] and hash(entry) == hash(entries2[ident])
    assert len(set(entries1.values()) | set(entries2.values())) == 4

    # The component instances of a dictionary are those of its topology
    instances = sorted(i.qualified_name for i in d1.component_instance_set)
    assert instances and instances == sorted(i.qualified_name for i in t1.component_instance_map)

    # TransitionGraphNode
    def graph(model):
        (sm,) = model.analysis.state_machine_map.values()
        return sm.sma.transition_graph

    g1, g2 = graph(m1), graph(m2)
    assert len(g1.nodes) == len(g2.nodes) >= 2
    assert len(set(g1.nodes)) == len(g1.nodes)
    for node in g1.nodes:
        assert node in g1.arc_map or not g1.arcs(node)
        assert node == node and hash(node) == hash(node)
    assert g1.initial_node == g1.initial_node
    assert g1.initial_node in set(g1.nodes)
    # Nodes of two models: the result is defined (no exception) and agrees
    # with the hash
    for n1 in g1.nodes:
        for n2 in g2.nodes:
            if n1 == n2:
                assert hash(n1) == hash(n2)
    assert len(set(g1.nodes) | set(g2.nodes)) in (len(g1.nodes), 2 * len(g1.nodes))
