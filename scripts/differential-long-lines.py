#!/usr/bin/env python3
"""The compiler tools print the source line of a diagnostic whole, however
long, as the reference does: only the developer tools cut it (ninth review
of unit F, finding 5). Runs every compiler tool that reads a model, live
against the reference (scripts/differential.sh), on models whose error is
on a line around and far beyond the length at which the developer tools cut
(240 characters), in ASCII and in characters of two and four bytes, and on
a definition that spans more lines than the developer tools print (64).

usage: scripts/differential-long-lines.py   (after scripts/fetch-reference.sh)
"""

import os
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOOLS = (
    "fpp-check", "fpp-syntax", "fpp-depend", "fpp-filenames", "fpp-to-fpp",
    "fpp-locate-defs", "fpp-locate-uses", "fpp-to-cpp", "fpp-to-dict", "fpp-to-layout",
)
LENGTHS = 239, 240, 241, 300, 5000, 100000
FILL = {"ascii": "a", "two-bytes": "\u00e9", "four-bytes": "\U0001d54f"}


def models():
    for length in LENGTHS:
        for name, fill in FILL.items():
            text = fill * length
            # A semantic error, a syntax error and a lexical error, each
            # after the long text on its line
            yield f"semantic-{name}-{length}", f'constant a = "{text}" + undefined\n'
            yield f"syntax-{name}-{length}", f'constant a = "{text}" constant\n'
            yield f"lexical-{name}-{length}", f'constant a = "{text}" `\n'
            yield f"redefined-{name}-{length}", f'constant a = "{text}"\nconstant a = "{text}"\n'
    # A span of many lines
    members = "".join(f"  m{i}: U32,\n" for i in range(200))
    yield "many-lines", f"struct S {{\n{members}}}\nstruct S {{\n{members}}}\n"
    yield "many-lines-syntax", "constant a = [\n" + "  1,\n" * 200 + "  }\n"


def main():
    differ = runs = 0
    for name, text in models():
        with tempfile.TemporaryDirectory() as tmp:
            with open(os.path.join(tmp, "model.fpp"), "w", encoding="utf-8") as out:
                out.write(text)
            for tool in TOOLS:
                args = ["-d", "out"] if tool in ("fpp-to-cpp", "fpp-to-dict", "fpp-to-layout") else []
                done = subprocess.run(
                    [os.path.join(ROOT, "scripts", "differential.sh"), tool, *args, "model.fpp"],
                    cwd=tmp, capture_output=True, text=True, errors="replace",
                )
                runs += 1
                if done.returncode != 0:
                    differ += 1
                    print(f"DIFFER {name} {tool} (status {done.returncode})")
                    print((done.stdout + done.stderr)[:2000])
    print(f"{runs} commands, {differ} differ")
    return 1 if differ else 0


if __name__ == "__main__":
    sys.exit(main())
