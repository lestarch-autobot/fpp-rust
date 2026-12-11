#!/usr/bin/env python3
"""Line ends and `|` in the attributes and elements that hold identifiers.

usage: identifiers.py SEED N DIR

Writes N cases to DIR. Each document is one of the kinds of F Prime XML
(array, enumeration, struct, port, component, topology, packet set) in
which every name, namespace and type is a slot. The generator fills some
slots with a text that has a line end, with or without a `|` after it:
the writer of FPP splits some texts into lines and strips a margin from
them (Scala's `stripMargin`), and writes others as one line.
"""

import random
import sys
from pathlib import Path

ENDS = ["&#10;", "&#13;", "&#13;&#10;", "&#x85;", "&#x2028;", "\n", "\r\n", "&#9;"]
MARGINS = ["", "", "|", " |", "  |", "\t|", "| ", "||", " | |"]
WORDS = ["A", "b", "N", "x1", "U32", "::", "A::B", "", " "]

# `{}` is a slot; the plain text of a slot follows it in SLOTS, in order
DOCUMENTS = {
    "array": '<array namespace="{}" name="{}"><type>{}</type><size>{}</size><format>{}</format>'
             "<default><value>{}</value></default></array>",
    "enum": '<enum namespace="{}" name="{}" serialize_type="{}"><item name="{}" value="{}" comment="{}"/>'
            '<item name="{}"/></enum>',
    "serializable": '<serializable namespace="{}" name="{}"><members><member name="{}" type="{}"/>'
                    '<member name="{}" type="string" size="{}"/><member name="{}" type="ENUM">'
                    '<enum name="{}"><item name="{}"/></enum></member></members></serializable>',
    "interface": '<interface namespace="{}" name="{}"><args><arg name="{}" type="{}" pass_by="{}"/></args>'
                 '<return type="{}"/></interface>',
    "component": '<component namespace="{}" name="{}" kind="{}"><ports><port name="{}" data_type="{}" '
                 'kind="{}" max_number="{}"/></ports><commands opcode_base="{}"><command kind="sync" '
                 'opcode="{}" mnemonic="{}"><args><arg name="{}" type="{}"/></args></command></commands>'
                 '<events><event id="{}" name="{}" severity="{}" format_string="{}"/></events>'
                 '<telemetry><channel id="{}" name="{}" data_type="{}"/></telemetry>'
                 '<parameters><parameter id="{}" name="{}" data_type="{}" set_opcode="1" save_opcode="2"/>'
                 '</parameters><internal_interfaces><internal_interface name="{}"/></internal_interfaces>'
                 "</component>",
    "assembly": '<assembly namespace="{}" name="{}"><import_component_type>{}</import_component_type>'
                '<instance namespace="{}" name="{}" type="{}" base_id="{}"/><connection name="{}">'
                '<source component="{}" port="{}" type="{}" num="{}"/>'
                '<target component="{}" port="{}" type="{}" num="{}"/></connection></assembly>',
    "packets": '<packets namespace="{}" name="{}" size="{}"><import_topology>{}</import_topology>'
               '<packet name="{}" id="{}" level="{}"><channel name="{}"/></packet>'
               '<ignore><channel name="{}"/></ignore></packets>',
}
SLOTS = {
    "array": ["N", "A", "U32", "3", "%d", "1"],
    "enum": ["N", "E", "U8", "a", "1", "c", "b"],
    "serializable": ["N", "S", "m", "U32", "s", "8", "e", "E", "a"],
    "interface": ["N", "P", "a", "U32", "reference", "U32"],
    "component": ["N", "C", "passive", "p", "A::P", "sync_input", "2", "0x10", "1", "M", "a", "U32",
                  "1", "Ev", "ACTIVITY_HI", "%d", "1", "Ch", "U32", "1", "Pr", "U32", "ip"],
    "assembly": ["N", "T", "x", "M", "i", "C", "0x100", "c", "i", "p", "t", "0", "i", "q", "t", "1"],
    "packets": ["N", "Ps", "100", "T", "p", "1", "1", "i.c", "i.d"],
}


def hostile(rng, plain):
    """`plain` with a line end, and often a `|` after it, at some place."""
    parts = [rng.choice(WORDS + [plain, plain]) for _ in range(rng.randint(1, 3))]
    return (rng.choice(ENDS) + rng.choice(MARGINS)).join(parts + [rng.choice(WORDS)])


def document(rng):
    kind = rng.choice(sorted(DOCUMENTS))
    slots = [hostile(rng, plain) if rng.random() < 0.35 else plain for plain in SLOTS[kind]]
    # the heads of modules, components and topologies: the first two slots
    for slot in range(2):
        if rng.random() < 0.5:
            slots[slot] = hostile(rng, SLOTS[kind][slot])
    version = rng.choice(('<?xml version="1.1"?>', '<?xml version="1.0"?>\n', "", ""))
    return kind, version + DOCUMENTS[kind].format(*slots)


def main():
    seed, count, directory = int(sys.argv[1]), int(sys.argv[2]), Path(sys.argv[3])
    rng = random.Random(seed)
    for number in range(count):
        case = directory / f"identifiers_{seed}_{number:05}"
        case.mkdir(parents=True)
        kind, text = document(rng)
        (case / f"{kind}.xml").write_bytes(text.encode("utf-8"))
        (case / "args").write_text(f"{kind}.xml\n")


if __name__ == "__main__":
    main()
