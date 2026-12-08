#!/usr/bin/env python3
"""Cases for NativeProbe.java (see scripts/check-native-encodings.sh).

  native-cases.py encode            every character, for every character set
  native-cases.py decode SEED N     N random byte strings per character set
  native-cases.py deltas JAVA RUST  the lines of native_deltas.txt, from the
                                    rows (FPP_PROBE_ROWS) of the two probes
"""
import pathlib
import random
import sys

# The canonical names of the character sets that the Java runtime of the
# reference takes for its native encoding under the locales that `localedef`
# of the GNU C library can make (all its charmaps were tried), less UTF-8.
CHARSETS = (pathlib.Path(__file__).parent / "native-charsets.txt").read_text().split()


def rows(path):
    """charset -> code point -> bytes of a file name, from the output of a probe."""
    result, pending = {}, []
    for line in open(path):
        fields = line.split()
        if len(fields) == 3:
            pending.append(fields)
        else:
            result.setdefault(fields[0], {}).update((f[0], f[1]) for f in pending)
            pending = []
    return result


def main():
    mode = sys.argv[1]
    if mode == "encode":
        for name in CHARSETS:
            for first in range(0, 0x110000, 0x100):
                print(f"{name} {first:X} {first + 0xFF:X}")
    elif mode == "decode":
        generator = random.Random(int(sys.argv[2]))
        for name in CHARSETS:
            for _ in range(int(sys.argv[3])):
                length = generator.randint(1, 12)
                high = generator.random() < 0.7
                text = bytes(generator.randint(0x80 if high and generator.random() < 0.8 else 1, 0xFF)
                             for _ in range(length))
                print(name, text.hex().upper())
    else:
        java, rust = rows(sys.argv[2]), rows(sys.argv[3])
        for name in CHARSETS:
            for point, encoded in java[name].items():
                if rust[name][point] != encoded:
                    print(name, point, encoded)


main()
