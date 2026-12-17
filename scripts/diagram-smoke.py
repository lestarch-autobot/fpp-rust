#!/usr/bin/env python3
"""Generate the diagrams of the F Prime Ref deployment with `fpp-diagram`.

Every topology, component and state machine of the model is rendered the way
the visualizers request it: sprotty JSON for all of them, and Mermaid text in
both action modes for state machines. Each output must be well formed and
show the element. The connections of each topology diagram must be exactly
those that `fpp-to-layout` of this repository writes for the topology (graph,
instance, port and index of both ends); `fpp-to-layout` itself is compared
with the reference tool by the conformance and differential tests.

    cargo build --release -p fpp -p fpp_diagram
    python3 scripts/diagram-smoke.py --fprime path/to/fprime [--out DIR]
"""

import argparse
import collections
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

import fpp_text_model
from fprime_model import REPO, Failure, check, copy_model

# The Ref topology and the subtopologies it instantiates (a locs file does not
# locate topologies).
TOPOLOGIES = [
    ("Ref.Ref", "TestDeploymentsProject/Ref/Top/topology.fpp"),
    ("CdhCore.Subtopology", "Svc/Subtopologies/CdhCore/CdhCore.fpp"),
    ("ComCcsds.Subtopology", "Svc/Subtopologies/ComCcsds/ComCcsds.fpp"),
    ("DataProducts.Subtopology", "Svc/Subtopologies/DataProducts/DataProducts.fpp"),
    ("FileHandling.Subtopology", "Svc/Subtopologies/FileHandling/FileHandling.fpp"),
]

KINDS = {"topology": "topology", "component": "component", "state machine": "state-machine"}


def element_types(model):
    """How many elements of each type a sprotty model contains."""
    counts = collections.Counter()
    pending = [model]
    while pending:
        element = pending.pop()
        counts[element["type"]] += 1
        pending.extend(element.get("children", []))
    return counts


def ids(model):
    """The ids of the top-level elements of a sprotty model."""
    return {element["id"] for element in model["children"]}


def endpoint(port_id):
    """`instance.port.index` of a port, without the qualifier of the instance.
    The id is `<qualified instance>#<port>#<index>`: `#` is in no FPP name."""
    instance, port, index = port_id.split("#")
    return ".".join([instance.split(".")[-1], port, index])


def declared_ports(name, components, interfaces):
    """The ports of component `name` as the model text declares them: its
    own and, through `import`, those of interfaces. An interface is named
    relative to any module around the use."""
    names, pending, modules = set(), [components[name]], name.split(".")[:-1]
    while pending:
        own, imports = fpp_text_model.ports(pending.pop())
        names |= own
        for imported in imports:
            candidates = [".".join([*modules[:depth], imported]) for depth in range(len(modules), -1, -1)]
            found = [candidate for candidate in candidates if candidate in interfaces]
            if not found:
                raise Failure(f"component {name} imports {imported}, which the model does not define")
            pending.append(interfaces[found[0]])
    return names


def state_machine_edges(model):
    """The transitions of a state-machine diagram, as
    `fpp_text_model.transitions`: (source, target), named without qualifier."""
    edges, pending = [], [model]
    while pending:
        element = pending.pop()
        if element["type"] == "edge:transition":
            source, target = (element[end].split(".")[-1] for end in ("sourceId", "targetId"))
            edges.append(("initial" if source == "#initial" else source, target))
        pending.extend(element.get("children", []))
    return sorted(edges)


def layout_connections(directory):
    """The connections `fpp-to-layout` wrote: (graph, source, target), counted.

    A file is one connection graph; a connection is six lines (instance, port
    and index of each end) and connections are separated by an empty line. A
    topology without connections has no directory.
    """
    connections = collections.Counter()
    for file in sorted(directory.iterdir()) if directory.is_dir() else []:
        for block in file.read_text().strip().split("\n\n"):
            lines = [line.strip() for line in block.strip().splitlines()]
            if len(lines) != 6:
                raise Failure(f"{file}: a connection of {len(lines)} lines")
            connections[(file.stem, ".".join(lines[:3]), ".".join(lines[3:]))] += 1
    return connections


def diagram_connections(model):
    """The edges of a diagram, as `layout_connections`, and its ports."""
    connections, ports = collections.Counter(), set()
    pending = [model]
    while pending:
        element = pending.pop()
        if element["type"] == "edge":
            graph = element["id"].split("#connection#")[0].replace(".", "_")
            connections[(graph, endpoint(element["sourceId"]), endpoint(element["targetId"]))] += 1
        elif element["type"] == "port":
            ports.add(endpoint(element["id"]))
        pending.extend(element.get("children", []))
    return connections, ports


# The state machine of the fifth external review of unit F (`adv/diag/sm.fpp`):
# a state with substates, entry and exit actions and a transition to itself.
ACTION_ORDER_MODEL = """\
state machine SM {
  action a1
  action a2
  action a3
  guard g
  signal s
  signal t
  initial do { a1, a2 } enter S
  state S {
    entry do { a3 }
    exit do { a1 }
    initial do { a2 } enter T
    state T { on s if g do { a1 } enter C }
    state U { exit do { a2 } }
    choice C { if g do { a1 } enter T else do { a2, a3 } enter U }
    on t do { a3 }
    on s enter S
  }
}
"""


def generated_actions(cpp, function, case=None):
    """Every action the generated C++ runs in `function` (in the `case` of
    its switch), in order, through the entry functions it calls, down to the
    function that sets the state."""
    body = re.search(r"^  %s\(.*?\)\n\{\n(.*?)^\}" % function, cpp, re.MULTILINE | re.DOTALL).group(1)
    if case:
        body = re.search(r"case State::%s:\n(.*?)break;" % case, body, re.DOTALL).group(1)
    actions = []
    for action, entered in re.findall(r"this->(?:action_(\w+)|enter_(\w+))\(", body):
        actions += [action] if action else generated_actions(cpp, "enter_" + entered)
    return actions


def action_order(bin_dir, workspace):
    """The labels of the flattened diagram are the actions of the generated C++, in order."""
    directory = workspace / "action-order"
    directory.mkdir()
    (directory / "sm.fpp").write_text(ACTION_ORDER_MODEL)
    outputs = []
    for tool in (["fpp-to-cpp", "-d", "."],
                 ["fpp-diagram", "--name", "SM", "--mode", "flattened", "--format", "mermaid"]):
        done = subprocess.run([str(bin_dir / tool[0]), *tool[1:], "sm.fpp"], cwd=directory,
                              capture_output=True, text=True)
        if done.returncode != 0:
            raise Failure(f"{tool[0]} on the action order model: {done.stderr}")
        outputs.append(done.stdout)
    cpp = (directory / "SMStateMachineAc.cpp").read_text()
    labels = dict(re.findall(r"^ +(\S+ --> \S+) : (?:s<br/>)?/ (.*)$", outputs[1], re.MULTILINE))
    label = lambda edge: labels.get(edge, "").split()  # noqa: E731
    # What the generated C++ runs, in order, against the labels along the
    # path of the diagram: the edge, then the initial transition inside the
    # composite state it enters, which is an edge of its own.
    want = {
        "start": generated_actions(cpp, "initBase"),
        "s in S.U": generated_actions(cpp, "sendSignal_s", "S_U"),
    }
    # `on s enter S` is drawn once, from S; the exit action of the state the
    # machine is in below S (here `a2` of U) is not on that edge.
    exit_of_u = ["a2"]
    got = {
        "start": label("[*] --> n_S") + label("[*] --> n_S_dT"),
        "s in S.U": exit_of_u + label("n_S --> n_S") + label("[*] --> n_S_dT"),
    }
    check(got == want and label("n_S --> n_S") == ["a1", "a3"] and label("[*] --> n_S_dT") == ["a2"],
          "the flattened labels of a state machine are the actions of the generated C++, in order",
          f"diagram {got}, generated C++ {want}")


def run(args, workspace):
    bin_dir = args.bin.resolve()
    files = copy_model(args.fprime.resolve(), workspace, bin_dir)
    out = args.out.resolve() if args.out else workspace / "diagrams"
    out.mkdir(parents=True, exist_ok=True)

    def diagram(kind, name, file, *options):
        result = subprocess.run(
            [str(bin_dir / "fpp-diagram"), "--kind", KINDS[kind], "--name", name,
             "--locs", "locs.fpp", *options, file],
            cwd=workspace, capture_output=True, text=True,
        )
        if result.returncode != 0:
            raise Failure(f"fpp-diagram {kind} {name} {options}: {result.stderr}")
        return result.stdout

    located = [("topology", *topology) for topology in TOPOLOGIES] + re.findall(
        r'^locate (component|state machine) \.(\S+) at "(.*)"$',
        (workspace / "locs.fpp").read_text(), re.MULTILINE,
    )
    # What the text of the model declares
    components, interfaces, machines = {}, {}, {}
    for file in files:
        file_tokens = fpp_text_model.tokens(workspace / file)
        components.update(fpp_text_model.definitions(file_tokens, ["component"]))
        interfaces.update(fpp_text_model.definitions(file_tokens, ["interface"]))
        machines.update(fpp_text_model.definitions(file_tokens, ["state", "machine"]))

    counts = collections.Counter()
    for kind, name, file in located:
        text = diagram(kind, name, file, "--format", "sprotty")
        (out / f"{name}.json").write_text(text)
        model = json.loads(text)
        types = element_types(model)
        if kind == "component":
            shown = name in ids(model) and types["node:component"] == 1
            drawn = {port_id.split(".")[-2] for port_id in diagram_connections(model)[1]}
            declared = declared_ports(name, components, interfaces)
            if drawn != declared:
                raise Failure(f"component {name}: the diagram has ports {sorted(drawn)}, "
                              f"the model {sorted(declared)}")
            counts["port"] += len(drawn)
        elif kind == "topology":
            shown = types["node:component"] > 0
        else:
            shown = types["node:initial"] > 0 and types["edge:transition"] > 0
            declared, nodes = fpp_text_model.transitions(machines[name])
            drawn = state_machine_edges(model)
            if drawn != declared:
                raise Failure(f"state machine {name}: the diagram has transitions {drawn}, "
                              f"the model {declared}")
            if types["node:state"] + types["node:choice"] != len(nodes):
                raise Failure(f"state machine {name}: the diagram has "
                              f"{types['node:state'] + types['node:choice']} states and choices, "
                              f"the model {sorted(nodes)}")
            counts["transition"] += len(drawn)
            for mode in ("uml", "flattened"):
                text = diagram(kind, name, file, "--format", "mermaid", "--mode", mode)
                (out / f"{name}.{mode}.mmd").write_text(text)
                shown = shown and "\nstateDiagram-v2\n" in text
        if not shown:
            raise Failure(f"the diagram of {kind} {name} does not show it")
        counts[kind] += 1
    for kind in KINDS:
        check(counts[kind] > 0, f"{counts[kind]} {kind} diagrams")
    check(counts["port"] > 0, f"the component diagrams show exactly the {counts['port']} ports "
          "that the text of the model declares")
    check(counts["transition"] > 0, f"the state machine diagrams show exactly the "
          f"{counts['transition']} transitions that the text of the model declares")

    action_order(bin_dir, workspace)

    layout = subprocess.run(
        [str(bin_dir / "fpp-to-layout"), "-d", "layout", *files],
        cwd=workspace, capture_output=True, text=True,
    )
    check(layout.returncode == 0, "fpp-to-layout accepts the model", layout.stderr)
    for name, _ in TOPOLOGIES:
        want = layout_connections(workspace / "layout" / f"{name.replace('.', '_')}Layout")
        model = json.loads((out / f"{name}.json").read_text())
        got, ports = diagram_connections(model)
        check(
            got == want,
            f"the diagram of {name} has the {sum(want.values())} connections of fpp-to-layout",
            f"missing {sorted((want - got).elements())[:5]}, extra {sorted((got - want).elements())[:5]}",
        )
        ends = {end for _, source, target in got for end in (source, target)}
        check(ends <= ports, f"every connection of {name} ends at a port of the diagram",
              sorted(ends - ports)[:5])
    check(layout_connections(workspace / "layout" / "Ref_RefLayout"),
          "the Ref topology has connections")


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--fprime", type=Path, required=True, help="a checkout of nasa/fprime")
    parser.add_argument("--bin", type=Path, default=REPO / "target/release",
                        help="directory of fpp-diagram, fpp-to-layout and fpp-locate-defs")
    parser.add_argument("--out", type=Path, help="keep the diagrams in this directory")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as scratch:
        try:
            run(args, Path(scratch).resolve())
        except Failure as failure:
            sys.exit(f"FAIL {failure}")
    print("diagram smoke test passed")


if __name__ == "__main__":
    main()
