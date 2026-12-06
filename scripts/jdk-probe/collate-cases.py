#!/usr/bin/env python3
"""Cases for CollateProbe: pairs of strings for the collator to order.

    scripts/jdk-probe/collate-cases.py SEED COUNT

Half of the pairs are a string and a variation of it by one character, so
that the lower orders decide often. The characters are mostly those that the
collator treats apart: letters and their cases, accented letters, accents,
punctuation, spaces, control characters, and the same in the planes whose
characters the collator takes for those of the first.
"""

import random
import sys

POOL = (
    list(range(0x00, 0x30))
    + list(range(0x30, 0x250))
    + list(range(0x2B0, 0x370))
    + list(range(0x2000, 0x2070))
    + [0x3042, 0x4E00, 0xFEFF, 0xFFFD, 0xFFFE, 0xFFFF, 0x1F600, 0x10FFFF]
)
COMMON = [ord(c) for c in "aAbBeEoOsSzZ -_,.'\"01"] + [0xE9, 0xC9, 0xDF, 0xE6, 0xAD, 0x301, 0x300, 0x308, 0x1, 0x7F]


def character(rng):
    kind = rng.randrange(10)
    if kind < 5:
        return rng.choice(COMMON)
    if kind < 8:
        return rng.choice(POOL)
    if kind == 8:
        return 0x40000 * rng.randrange(1, 5) + rng.choice(COMMON + POOL) % 0x10000
    point = rng.randrange(0x110000)
    return point if not 0xD800 <= point < 0xE000 else 0x61


def text(rng):
    return [character(rng) for _ in range(rng.randrange(7))]


def vary(points, rng):
    points = list(points)
    if not points:
        return [character(rng)]
    place = rng.randrange(len(points))
    kind = rng.randrange(3)
    if kind == 0:
        points.insert(place, character(rng))
    elif kind == 1:
        points[place] = character(rng)
    else:
        del points[place]
    return points


def show(points):
    return ",".join(f"{point:x}" for point in points) or "-"


def main():
    rng = random.Random(int(sys.argv[1]))
    for _ in range(int(sys.argv[2])):
        first = text(rng)
        second = vary(first, rng) if rng.randrange(2) else text(rng)
        print(show(first), show(second))


if __name__ == "__main__":
    main()
