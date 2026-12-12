"""Annotations on the connections of a direct connection graph (nasa/fpp 3dc4831).

A `Connection` has `pre_annotation` and `post_annotation` like every annotated
node, from `fpp.parse` and from `fpp.analyze`, and the analysis of the
connections is that of the same connections without annotations.
"""

import fpp

HEAD = """\
port P
passive component C {
  output port p: [4] P
  sync input port q: [4] P
}
instance a: C base id 0x100
instance b: C base id 0x200
@ The topology
topology T {
  instance a
  instance b
  @ The graph
  connections C {
"""

WITH = """\
      @ Pre
    a.p -> b.q @< Post
  @ Pre 1
        @ Pre 2
    a.p[1]->b.q[1] @< Post 1
        @< Post 2
    b.p -> a.q, @ Pre after a comma
    b.p -> a.q # A comment
    @ Pre of the last connection
    b.p -> b.q
    @< Post of the last connection
"""

WITHOUT = """\
    a.p -> b.q
    a.p[1]->b.q[1]
    b.p -> a.q
    b.p -> a.q
    b.p -> b.q
"""

TAIL = "  } @< After the graph\n}\n"

EXPECTED = [
    (["Pre"], ["Post"], 14),
    (["Pre 1", "Pre 2"], ["Post 1", "Post 2"], 17),
    ([], [], 19),
    (["Pre after a comma"], [], 20),
    (["Pre of the last connection"], ["Post of the last connection"], 22),
]


class Connections(fpp.AstVisitor):
    def __init__(self):
        self.connections = []
        self.graphs = []

    def visit_Connection(self, node):
        self.connections.append(node)
        super().visit_Connection(node)

    def visit_SpecDirectConnectionGraph(self, node):
        self.graphs.append(node)
        super().visit_SpecDirectConnectionGraph(node)


def visited(tree):
    visitor = Connections()
    visitor.visit(tree)
    return visitor


def test_parse_and_analyze_expose_the_annotations_of_a_connection():
    source = HEAD + WITH + TAIL
    for tree in (fpp.parse(source=source), fpp.analyze(source=source)):
        assert not tree.has_errors, tree.diagnostics
        found = visited(tree)
        assert [
            (c.pre_annotation, c.post_annotation, c.location.line) for c in found.connections
        ] == EXPECTED
        # The annotations of the graph are its own, not those of a connection
        (graph,) = found.graphs
        assert graph.pre_annotation == ["The graph"]
        assert graph.post_annotation == ["After the graph"]
        assert [c.node_id for c in graph.connections] == [c.node_id for c in found.connections]
        # A port and an index of a connection have none
        for connection in found.connections:
            for child in connection.children:
                assert child.pre_annotation == [] and child.post_annotation == []


def test_the_analysis_of_annotated_connections_is_that_of_the_connections():
    def connections(source):
        model = fpp.analyze(source=source)
        assert not model.has_errors, model.diagnostics
        topology = model.analysis.topology_map[model.lookup("T", kind=fpp.Symbol.Topology)]
        return [str(c) for c in topology.connection_map["C"]], [
            (c.is_unmatched, c.from_index is not None) for c in visited(model).connections
        ]

    with_annotations = connections(HEAD + WITH + TAIL)
    assert with_annotations == connections(HEAD + WITHOUT + TAIL)
    assert len(with_annotations[0]) == 5


def test_a_post_annotation_follows_the_comma_of_its_connection():
    tree = fpp.parse(source=HEAD + "a.p -> b.q, @< Post\n b.p -> a.q\n" + TAIL)
    assert not tree.has_errors, tree.diagnostics
    assert [(c.pre_annotation, c.post_annotation) for c in visited(tree).connections] == [
        ([], ["Post"]),
        ([], []),
    ]


def test_annotations_without_a_connection_are_a_syntax_error():
    for body in ("@< Post\n", "@ Pre\n", "a.p -> b.q\n, @ Pre\n b.p -> a.q\n"):
        tree = fpp.parse(source=HEAD + body + TAIL)
        assert tree.has_errors, body
