#!/usr/bin/env python3
"""Write the cases of the differential test of fpp_scala::hash.

    python3 scripts/scala-oracle/hash-cases.py > fpp_scala/tests/hashes.cases
    java -cp target/reference/bin/fpp.jar:target/oracle Hashes \\
        < fpp_scala/tests/hashes.cases > fpp_scala/tests/hashes.expected

Each case is the name of a hash and its arguments (see Hashes.java). Every
public function of fpp_scala::hash has cases: edge values, then random ones.
"""
import random
import struct

random.seed(20261204)
INT_EDGES = [0, 1, -1, 2, 31, 2**31 - 1, -(2**31), 0x7FFF, -0x8000]


def integer():
    return random.choice(INT_EDGES) if random.random() < 0.3 else random.randint(-(2**31), 2**31 - 1)


def integers(count):
    return " ".join(str(integer()) for _ in range(count))


def progression(count):
    """Integers with a constant difference: sequences hash them as a range"""
    first, step = integer(), random.choice([0, 1, -1, 7, 2**31 - 1, integer()])
    wrap = lambda v: (v + 2**31) % 2**32 - 2**31
    return " ".join(str(wrap(first + i * step)) for i in range(count))


def double_bits(value):
    return struct.pack(">d", value).hex()


for name in ("mix", "mixLast", "finalize"):
    for _ in range(12):
        print(name, integers(2))

for text in ["", "a", "Seq", "Map", "Tuple2", "FW_FIXED_LENGTH_STRING_SIZE", "é", "\u2603 snow",
             "\U0001f600 smile", "tab\tnl\n", "\0\x7f\x80", "a" * 300]:
    print(("string " + text.encode().hex()).strip())

for prefix in ("AstNode", "Some", "Tuple2", "DefConstant", "X"):
    for count in (0, 1, 2, 3, 7, 23):
        print(("product %s %s" % (prefix, integers(count))).strip())

for count in (1, 2, 3, 4, 5):
    for _ in range(4):
        print("tuple", integers(count))

for _ in range(6):
    print("some", integer())
print("none")

for name in ("list", "vector"):
    for count in (0, 1, 2, 3, 4, 5, 8, 33, 200):
        print((name + " " + integers(count)).strip())
        print((name + " " + progression(count)).strip())
    # A progression that breaks at its last, at its third and at a middle element
    print(name, "1 2 3 4 6")
    print(name, "1 2 4 5 6")
    print(name, "5 5 5 5")
    print(name, "0 10 20 30 31 32 33")

for count in (0, 1, 2, 3, 4, 5, 8, 33, 200):
    keys = random.sample(range(-1000, 1000), count)
    print(("map " + " ".join("%d:%d" % (key, integer()) for key in keys)).strip())

LONG_EDGES = [0, 1, -1, 2**31 - 1, 2**31, -(2**31), -(2**31) - 1, 2**32, 2**63 - 1, -(2**63)]
for value in LONG_EDGES + [random.randint(-(2**63), 2**63 - 1) for _ in range(12)]:
    print("long", value)

DOUBLE_EDGES = [0.0, -0.0, 1.0, -1.0, 0.5, 0.1, 1e10, -1e10, 2.0**31, 2.0**31 - 1, -(2.0**31), 2.0**53,
                2.0**63, -(2.0**63), 1e300, -1e300, 5e-324, 1.5, 3.4028234663852886e38, 16777217.0,
                float("inf"), float("-inf"), float("nan")]
for value in DOUBLE_EDGES:
    print("double", double_bits(value))
# A NaN with a payload and a negative NaN
print("double", "7ff0000000000001")
print("double", "fff8000000000000")
for _ in range(20):
    print("double", "%016x" % random.getrandbits(64))
for _ in range(10):
    print("double", double_bits(float(random.randint(-(2**40), 2**40))))

print("boolean true")
print("boolean false")

BIG_EDGES = [0, 1, -1, 2**31 - 1, 2**31, -(2**31), -(2**31) - 1, 2**32 - 1, 2**63 - 1, 2**63, -(2**63),
             -(2**63) - 1, 2**64 - 1, 2**127 - 1, -(2**127), 2**128, -(2**200) + 12345, 10**60]
for name in ("bigint", "biginteger"):
    for value in BIG_EDGES + [random.randint(-(2**150), 2**150) for _ in range(8)]:
        print(name, value)

# BigInteger.hashCode is not specified: fpp_scala follows what the runtime
# answers on these (docs/PROVENANCE.md). Around every power of 2^32, where a
# digit of the magnitude begins; one digit set; the powers of ten; and random
# integers of every length up to 40 digits of 32 bits.
for name in ("bigint", "biginteger"):
    for words in range(1, 13):
        for delta in (-2, -1, 0, 1, 2):
            for sign in (1, -1):
                print(name, sign * (2 ** (32 * words) + delta))
                print(name, sign * (2 ** (32 * words - 1) + delta))
    for bit in range(0, 200, 7):
        print(name, 2**bit)
        print(name, -(2**bit) * 0xFFFFFFFF)
    for power in range(1, 80, 3):
        print(name, 10**power)
        print(name, -(10**power) + 1)
    for _ in range(1500):
        bits = random.randint(1, 32 * random.randint(1, 40))
        value = random.getrandbits(bits)
        print(name, -value if random.random() < 0.5 else value)
