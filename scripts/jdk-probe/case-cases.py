#!/usr/bin/env python3
"""Cases for CaseProbe.java: strings whose upper case depends on the
language of the locale. Only upper case, which is what the tools convert to
(fpp_core/src/jvm_case.rs); in Lithuanian only ASCII.

usage: case-cases.py SEED COUNT   random strings of the characters below
       case-cases.py all          every code point alone, in the root locale
"""

import random
import sys

LANGUAGES = ["root", "tr", "az", "lt"]
# letters that the languages convert, the marks that the conditions look
# at (above: 300, 301, 303, 307; below: 323; a letter between), the soft
# dotted letters, and letters with a special case of their own
ALPHABET = [
    0x49, 0x69, 0x4A, 0x6A, 0x12E, 0x12F, 0xCC, 0xCD, 0x128, 0x130, 0x131,
    0x307, 0x300, 0x301, 0x303, 0x323, 0x345, 0x61, 0x5A, 0x5F, 0x39, 0x20,
    0x268, 0x456, 0x458, 0x1D62, 0x1E2D, 0x1ECB, 0x2071, 0x1D4D2,
    0xDF, 0x3A3, 0x3C3, 0x3C2, 0x1C5, 0x149, 0xFB01, 0x10400,
]
ASCII = [point for point in ALPHABET if point < 0x80]


def points(text):
    return ",".join(f"{point:x}" for point in text) or "-"


def main():
    if sys.argv[1] == "all":
        for point in range(0x110000):
            if not 0xD800 <= point < 0xE000:
                print("root", "upper", f"{point:x}")
        return
    rng = random.Random(int(sys.argv[1]))
    for _ in range(int(sys.argv[2])):
        language = rng.choice(LANGUAGES)
        # what the tools convert is ASCII, where Lithuanian changes nothing;
        # outside ASCII fpp_core/src/jvm_case.rs does not have its rules
        alphabet = ASCII if language == "lt" else ALPHABET
        text = [rng.choice(alphabet) for _ in range(rng.randint(0, 5))]
        print(language, "upper", points(text))

main()
