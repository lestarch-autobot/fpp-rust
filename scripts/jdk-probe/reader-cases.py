#!/usr/bin/env python3
"""Write cases for ReaderProbe.java to the standard output.

    scripts/jdk-probe/reader-cases.py [seed [count]]
    scripts/jdk-probe/reader-cases.py utf8
    scripts/jdk-probe/reader-cases.py iso2022cn
    scripts/jdk-probe/reader-cases.py iscii91
    scripts/jdk-probe/reader-cases.py jisautodetect [seed]

Each case is a line `charset plain|buffered hex-bytes chunks zero|real reads`:
text in the character set, damaged in places, with random sizes of the blocks
that the stream hands out and of the reads of the reader. Some cases are as
long as the buffers of the readers (8192 bytes and characters).

With `utf8`, the cases are instead every sequence of up to four bytes that
are the bounds of the byte ranges of UTF-8, as UTF-8 and as CESU-8, in one
block and byte by byte.

With `iso2022cn`, the cases are every pair of bytes in each character set of
ISO-2022-CN (inside a shift, and after each single shift), and every escape
sequence of up to four bytes whose bytes are among those that the standard
uses and their neighbours.

With `iscii91`, the cases are every byte of x-ISCII91 by itself, after a held
character and after a halant, and every sequence of four of the bytes that
depend on their neighbours.

With `jisautodetect`, the cases are for x-JISAutoDetect, which decides from
the bytes that the reader has at hand: every two bytes of which the first is
above 0x7F, in one block and byte by byte; every character of EUC-JP twice,
before a letter; every escape sequence of three bytes, alone and before a
byte above 0x7F; and random text of the bytes that tell Shift_JIS, EUC-JP
and ISO-2022-JP apart, of every length up to that of the buffer of the
reader, in random blocks.
"""
import itertools
import random
import sys

# The name for the probe and for fpp-from-xml, and the codec of Python that
# makes text in the character set.
CHARSETS = [
    ("UTF8", "utf-8"),
    ("UTF-16", "utf-16-be"),
    ("UTF-16LE", "utf-16-le"),
    ("UTF-32", "utf-32-be"),
    ("CESU-8", "utf-8"),
    ("646", "ascii"),
    ("windows-1252", "cp1252"),
    ("IBM037", "cp037"),
    ("Shift_JIS", "shift_jis"),
    ("EUC-JP", "euc_jp"),
    ("GB18030", "gb18030"),
    ("Big5", "big5"),
    ("ISO-2022-JP", "iso2022_jp"),
    ("ISO-2022-KR", "iso2022_kr"),
    ("ISO-2022-CN", None),
    ("x-ISO-2022-CN-GB", None),
    ("x-ISO-2022-CN-CNS", None),
    ("x-ISCII91", "iscii"),
]
ALPHABET = "abz <>&\n\u00e9\u00ff\u0416\u0915\u093f\u3042\u30a2\u4e2d\u6587\ud55c\U0001f600\U00020000"
LENGTHS = [0, 1, 2, 3, 4, 5, 7, 16, 28, 100, 4095, 8191, 8192, 8193, 9000, 20000]


# Pieces of text in ISO-2022-CN: designations, shifts, single shifts, bytes.
PIECES_2022 = [bytes.fromhex(piece) for piece in (
    "1b242941 1b242947 1b242a48 1b242b49 1b2441 1b4e 1b4f 0e 0f 0e 0f 0a 41 3021 4421 2121 7e7e 1b 1b24 1b2429"
).split()]


# The bytes of ISCII that depend on their neighbours, and some that do not.
BYTES_ISCII = bytes.fromhex("a1a6a7aadbdcdfea e8e8e8e9e9e9 efef f0 b3 41 d9 81")


def text(rng, codec, length):
    data = bytearray()
    while len(data) < length:
        if codec is None and rng.random() < 0.85:
            data += rng.choice(PIECES_2022)
        elif codec == "iscii":
            data += bytes([rng.choice(BYTES_ISCII) if rng.random() < 0.7 else rng.randrange(256)])
        elif codec is None or rng.random() < 0.15:
            data += bytes(rng.randrange(256) for _ in range(rng.randint(1, 4)))
        else:
            data += rng.choice(ALPHABET).encode(codec, errors="ignore")
    cut = rng.choice([0, 0, 0, 1, 2])
    return bytes(data[: max(0, len(data) - cut)])


def lengths(rng, zero):
    """Lengths to use in turn: the first at least 1, the others at least `zero`."""
    chosen = [rng.choice(LENGTHS) + rng.randint(-1, 1) for _ in range(rng.randint(1, 3))]
    return ",".join(str(max(zero if place else 1, length)) for place, length in enumerate(chosen))


# The bytes next to the bounds of the ranges of table 3-7 of the Unicode
# Standard, of which every sequence of three is tried, and those of which
# every sequence of four is.
BOUNDS_3 = bytes.fromhex("417f808f909fa0bfc0c1c2dfe0e1ecedeeeff0f1f3f4f5f7f8ff")
BOUNDS_4 = bytes.fromhex("41808f909fa0bfc2e0edeff0f1f4f5ff")


def utf8():
    sequences = [bytes(s) for n in (1, 2, 3) for s in itertools.product(BOUNDS_3, repeat=n)]
    sequences += [bytes(s) for s in itertools.product(BOUNDS_4, repeat=4)]
    for number, sequence in enumerate(sequences):
        name = ("UTF8", "CESU-8")[number % 2] if len(sequence) == 4 else None
        for charset in [name] if name else ["UTF8", "CESU-8"]:
            chunks = ("8192", "1")[number // 2 % 2]
            print(charset, "plain", sequence.hex() + "41", chunks, ("zero", "real")[number % 3 % 2], 100)


def iso2022cn():
    case = lambda data: print("ISO-2022-CN", "plain", data.hex(), 8192, "real", 60000)
    for first in range(256):
        if first in (0x0E, 0x0F, 0x1B):
            continue
        pairs = [bytes([first, second]) for second in range(256)]
        for designation in ("1b242941", "1b242947"):
            case(bytes.fromhex(designation + "0e") + b"".join(pairs))
        for shift in (b"\x1bN", b"\x1bO"):
            case(b"".join(shift + pair for pair in pairs))
    used = bytes.fromhex("000e0f1b2023242528292a2b2c404142474849 4a4e4f50 7f80 a4 ff")
    for length in (1, 2, 3):
        for sequence in itertools.product(used, repeat=length):
            for state in ("", "0e"):
                case(bytes.fromhex(state + "1b") + bytes(sequence) + bytes.fromhex("30217e7e41"))


def iscii91():
    case = lambda data: print("x-ISCII91", "plain", data.hex(), 8192, "real", 60000)
    for byte in range(256):
        for before in ("", "a1", "e8", "a141", "ef"):
            case(bytes.fromhex(before) + bytes([byte, 0x41, 0x42]))
    for sequence in itertools.product(bytes.fromhex("41 81 a1 b3 d9 ea e8 e9 ef f0"), repeat=4):
        case(bytes(sequence) + b"AB")


def jisautodetect(seed):
    case = lambda data, chunks=8192, kind="plain", reads=60000: print(
        "x-JISAutoDetect", kind, data.hex(), chunks, "real", reads
    )
    for first in range(0x80, 0x100):
        for second in range(0x100):
            case(bytes([first, second]))
            case(bytes([first, second, 0x41]), 1)
    for first in [0x8E] + list(range(0xA1, 0xFF)):
        for second in range(0xA1, 0xFF):
            case(bytes([first, second, first, second, 0x41]))
    for first in range(0x20, 0x80):
        for second in range(0x20, 0x80):
            case(bytes([0x1B, first, second, 0x24, 0x22]))
            case(bytes([0x41, 0x1B, first, second, 0x24, 0x22, 0xB1]))
    rng = random.Random(seed)
    marks = bytes.fromhex("41410a1b1b24242842424049 4a220e0f 80828e8e8fa0a1a4a4a4a2a5abb1b5dfe0f3f4fdfeff")
    kana = [bytes.fromhex(pair) for pair in "a4a2 a4f3 a1ab a1b5 8eb1 8edf 8ea1 a5a2 b1b1 e0a1 8fb0a1 41".split()]
    for number in range(60000):
        kind = number % 4
        if kind == 3:
            length = rng.choice([8180, 8190, 8192, 8200, 17000]) if number % 400 == 3 else rng.randrange(1, 12)
            data = b"".join(rng.choice(kana) for _ in range(length))
            if number % 400 == 3:
                data = bytes([0xB1, 0xB1]) * (length // 2) + data[: rng.randrange(12)]
        else:
            data = bytes(
                rng.randrange(256) if rng.random() < 0.2 else rng.choice(marks)
                for _ in range(rng.randrange(1, 14))
            )
            if kind == 0:
                data = bytes(byte & 0x7F for byte in data)
        chunks = 8192 if rng.random() < 0.3 else lengths(rng, 1)
        case(data, chunks, rng.choice(["plain", "buffered"]), lengths(rng, 0))


def main():
    if sys.argv[1:2] == ["jisautodetect"]:
        return jisautodetect(int(sys.argv[2]) if len(sys.argv) > 2 else 1)
    if sys.argv[1:] == ["iscii91"]:
        return iscii91()
    if sys.argv[1:] == ["utf8"]:
        return utf8()
    if sys.argv[1:] == ["iso2022cn"]:
        return iso2022cn()
    seed = int(sys.argv[1]) if len(sys.argv) > 1 else 1
    count = int(sys.argv[2]) if len(sys.argv) > 2 else 700
    rng = random.Random(seed)
    for number in range(count):
        name, codec = CHARSETS[number % len(CHARSETS)]
        length = rng.choice([0, 1, 2, 3, 5, 9, 17, 40]) if rng.random() < 0.96 else rng.choice([8190, 8200, 17000])
        data = text(rng, codec, length)
        print(
            name,
            rng.choice(["plain", "buffered"]),
            data.hex() or "-",
            lengths(rng, 1),
            rng.choice(["zero", "real"]),
            lengths(rng, 0),
        )


if __name__ == "__main__":
    main()
