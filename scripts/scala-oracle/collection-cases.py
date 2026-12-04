#!/usr/bin/env python3
"""Write the cases of the differential test of fpp_scala::collections.

    python3 scripts/scala-oracle/collection-cases.py > fpp_scala/tests/collection_order.cases
    java -cp target/reference/bin/fpp.jar:target/oracle CollectionOrder \\
        < fpp_scala/tests/collection_order.cases > fpp_scala/tests/collection_order.expected

Each case is a sequence of operations on a Scala immutable set or map (see
CollectionOrder.java). The sizes cover the specialized small collections, the
first hashed sizes, a full root node and deep trees; the hash codes cover
random ones, ones that share prefixes at every level, and equal ones.
"""
import random

random.seed(20261204)
SIZES = [0, 1, 2, 3, 4, 5, 6, 8, 9, 16, 31, 32, 33, 64, 200, 257]


def hash_code(style):
    if style == "random":
        return random.randint(-(2**31), 2**31 - 1)
    if style == "small":
        return random.randint(0, 40)
    if style == "colliding":
        return random.choice([0, 1, -1, 7, 2**31 - 1, -(2**31), 123456789])
    # hashes that differ in few bits share long prefixes in the tree
    bits = random.choice([0, 0x5555AAAA]) ^ (1 << random.randint(0, 31))
    return bits - 2**32 if bits >= 2**31 else bits


for kind in ("set", "map"):
    for style in ("random", "small", "colliding", "prefix"):
        for size in SIZES:
            for _ in range(3):
                keys = [(i, hash_code(style)) for i in range(size)]
                live, ops = [], []
                for key in keys:
                    ops.append("+%d:%d" % key)
                    live.append(key)
                    action = random.random()
                    if action < 0.15:
                        gone = live.pop(random.randrange(len(live)))
                        ops.append("-%d:%d" % gone)
                    elif action < 0.25:
                        ops.append("+%d:%d" % random.choice(live))
                    elif action < 0.27:
                        ops.append("hashed")
                    elif action < 0.35 and len(live) > 1:
                        # remove and add again: the element moves to the end
                        again = live.pop(random.randrange(len(live)))
                        ops += ["-%d:%d" % again, "+%d:%d" % again]
                        live.append(again)
                print(" ".join([kind] + ops))
