#!/usr/bin/env python3
"""Generate the diagrams of the F Prime Ref deployment with `fpp-diagram`.

Every topology, component and state machine of the model is rendered the way
the visualizers request it: sprotty JSON for all of them, and Mermaid text in
both action modes for state machines. Each output must be well formed and
show the element; the Ref topology must show its instances and connections.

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


def run(args, workspace):
    bin_dir = args.bin.resolve()
    copy_model(args.fprime.resolve(), workspace, bin_dir)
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
    counts = collections.Counter()
    for kind, name, file in located:
        text = diagram(kind, name, file, "--format", "sprotty")
        (out / f"{name}.json").write_text(text)
        model = json.loads(text)
        types = element_types(model)
        if kind == "component":
            shown = name in ids(model) and types["node:component"] == 1
        elif kind == "topology":
            shown = types["node:component"] > 0
        else:
            shown = types["node:initial"] > 0 and types["edge:transition"] > 0
            for mode in ("uml", "flattened"):
                text = diagram(kind, name, file, "--format", "mermaid", "--mode", mode)
                (out / f"{name}.{mode}.mmd").write_text(text)
                shown = shown and "\nstateDiagram-v2\n" in text
        if not shown:
            raise Failure(f"the diagram of {kind} {name} does not show it")
        counts[kind] += 1
    for kind in KINDS:
        check(counts[kind] > 0, f"{counts[kind]} {kind} diagrams")

    ref = json.loads((out / "Ref.Ref.json").read_text())
    instances = {f"Ref.SG{n}" for n in range(1, 6)} | {"CdhCore.cmdDisp"}
    check(instances <= ids(ref), "the Ref topology shows its instances", sorted(ids(ref)))
    check(element_types(ref)["edge"] > 100, "the Ref topology shows its connections")


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--fprime", type=Path, required=True, help="a checkout of nasa/fprime")
    parser.add_argument("--bin", type=Path, default=REPO / "target/release",
                        help="directory of fpp-diagram and fpp-locate-defs")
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
