#!/usr/bin/env python3
"""Write the cases of the differential test of fpp_scala::collections.

    python3 scripts/scala-oracle/collection-cases.py > fpp_scala/tests/collection_order.cases
    java -cp target/reference/bin/fpp.jar:target/oracle CollectionOrder \\
        < fpp_scala/tests/collection_order.cases > fpp_scala/tests/collection_order.expected

Each case is a sequence of operations on a Scala immutable set or map (see
CollectionOrder.java); a `concat` case is two such sequences on maps with
disjoint keys, whose results are concatenated. Adding a key that a map holds is `updated` with a new
value. The sizes cover the specialized small collections, the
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


# Sets and maps that also shrink: `--`, `filter`, `map` and `collect`
for kind in ("set", "map"):
    for style in ("random", "small", "colliding", "prefix"):
        for size in SIZES:
            for _ in range(4):
                live, ops, next_id = [], [], 0
                while next_id < size or not ops:
                    action = random.random()
                    if action < 0.5:
                        live.append((next_id, hash_code(style)))
                        ops.append("+%d:%d" % live[-1])
                        next_id += 1
                    elif action < 0.65:
                        gone = random.sample(live, min(len(live), random.choice([0, 1, 2, 5])))
                        absent = [(10000 + i, hash_code(style)) for i in range(random.randint(0, 5))]
                        ops.append("--" + ",".join("%d:%d" % key for key in gone + absent))
                        live = [key for key in live if key not in gone]
                    elif action < 0.9:
                        divisor = random.choice([2, 3, 5])
                        ops.append(random.choice(["filter", "collect"]) + str(divisor))
                        live = [key for key in live if key[0] % divisor]
                    else:
                        ops.append("map")
                print(" ".join([kind] + ops))

# Unions of sets: `++` with a second set, small or hashed by its size
for style in ("random", "small", "colliding", "prefix"):
    for size in SIZES:
        for _ in range(8):
            live, ops, next_id = [], [], 0
            while next_id < size or not ops:
                if random.random() < 0.6:
                    live.append((next_id, hash_code(style)))
                    ops.append("+%d:%d" % live[-1])
                    next_id += 1
                else:
                    count = random.choice([0, 1, 2, 4, 5, 9])
                    fresh = [(next_id + i, hash_code(style)) for i in range(count)]
                    next_id += count
                    other = fresh + random.sample(live, min(len(live), random.randint(0, 3)))
                    random.shuffle(other)
                    ops.append("++" + ",".join("%d:%d" % key for key in other))
                    live += fresh
            print(" ".join(["union"] + ops))


# Concatenations of maps with disjoint keys: `left ++ right`, each side grown
# and filtered, small or hashed by its history
def map_side(style, size, first_id):
    ops = ["+%d:%d" % (first_id + i, hash_code(style)) for i in range(size)]
    if random.random() < 0.5:
        ops.append("filter" + str(random.choice([2, 3, 5])))
    return ops


for style in ("random", "small", "colliding", "prefix"):
    for left in (0, 1, 3, 4, 5, 6, 9, 33):
        for right in (0, 1, 4, 5, 6, 9, 33):
            for _ in range(3):
                sides = map_side(style, left, 0) + ["|"] + map_side(style, right, 1000)
                print(" ".join(["concat"] + sides))


# An empty left side: `Map.empty ++ right` is `right` itself, with its
# history (a map that was hashed and shrank stays hashed), which shows
# in a further concatenation
for style in ("random", "small", "colliding", "prefix"):
    for right in (5, 6, 7, 9):
        for _ in range(8):
            ops = ["+%d:%d" % (2000 + i, hash_code(style)) for i in range(right)]
            ops.append("filter" + str(random.choice([2, 3, 5])))
            left = random.choice([[], ["+0:%d" % hash_code(style), "filter1"]])
            more = ["+%d:%d" % (3000 + i, hash_code(style)) for i in range(random.randint(1, 2))]
            print(" ".join(["concat"] + left + ["|"] + ops + ["|"] + more))
