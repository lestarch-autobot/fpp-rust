#!/usr/bin/env python3
"""Attribute values with tabs and line ends, in XML 1.0 and 1.1 documents.

usage: attributes.py SEED N DIR

Writes N cases to DIR. Each document is an enumeration whose constants
carry the values in `comment`, which `fpp-from-xml` prints, so that what
the parser makes of a tab, LF, CR, CRLF, NEL or LINE SEPARATOR in a value
is in the output. The characters are written raw, as character references
and next to entity references; line ends also stand between the elements
and inside the tags; and padding puts some values across the bounds of the
buffer of the parser (8192 code units), where it loads the next block.
"""

import random
import sys
from pathlib import Path

BUFFER = 8192
RAW = ["\t", "\n", "\r", "\r\n", "\u0085", "\u2028", "\r\u0085", " "]
REFERENCES = ["&#9;", "&#10;", "&#13;", "&#x85;", "&#x2028;", "&#32;", "&amp;", "&lt;", "&quot;"]
TEXT = ["a", "bc", "x", "%", "]", "é", "\U0001F600"]
BETWEEN = ["", "", "\n", "\r\n", "\r", "\t", " ", "\n\t", "<!--\n-->", "<?p\n?>"]
INSIDE = [" ", " ", "\t", "\n", "\r\n", " \t "]


def value(rng):
    """The text of an attribute value: mostly tabs and line ends."""
    return "".join(rng.choice(rng.choice((RAW, RAW, REFERENCES, TEXT))) for _ in range(rng.randint(1, 6)))


def document(rng):
    version = rng.choice(("1.0", "1.1", "1.1", "1.1"))
    between = BETWEEN + (["\u0085", "\u2028"] if version == "1.1" else [])
    quote = rng.choice("\"'")
    text = f"<?xml version={quote}{version}{quote}?>" + rng.choice(between)
    text += "<enum" + rng.choice(INSIDE) + f"name={quote}E{quote}>"
    for index in range(rng.randint(1, 5)):
        text += rng.choice(between)
        if rng.random() < 0.3:
            # put the next value at a bound of the buffer
            units = len(text.encode("utf-16-le")) // 2
            bound = (units // BUFFER + 1) * BUFFER
            text += "<!--" + "p" * max(0, bound - units - 7 - rng.randint(0, 40)) + "-->"
        quote = rng.choice("\"'")
        text += "<item" + rng.choice(INSIDE) + f"name={quote}c{index}{quote}" + rng.choice(INSIDE)
        if rng.random() < 0.9:
            text += f"value={quote}{index}{quote}" + rng.choice(INSIDE)
        text += f"comment={quote}{value(rng)}{quote}" + rng.choice(["", " ", "\n"]) + "/>"
    return text + rng.choice(between) + "</enum>" + rng.choice(["", "\n"])


def main():
    seed, count, directory = int(sys.argv[1]), int(sys.argv[2]), Path(sys.argv[3])
    rng = random.Random(seed)
    for number in range(count):
        case = directory / f"attributes_{seed}_{number:05}"
        case.mkdir(parents=True)
        (case / "E.xml").write_bytes(document(rng).encode("utf-8"))
        (case / "args").write_text("E.xml\n")


if __name__ == "__main__":
    main()
