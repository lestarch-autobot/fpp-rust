#!/usr/bin/env python3
"""Every relative link of a Markdown file that git tracks names a file.

A link to a document that does not exist (`docs/fpp-lsp-config.md`, linked
by three editor READMEs and never written) is otherwise seen by a reader
only. Links with a scheme (`https:`), anchors of the same file and links
inside fenced code are not checked; the anchor of a link is not checked.

    python3 scripts/check-doc-links.py            # the repository
    python3 scripts/check-doc-links.py --self-test
"""

import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
LINK = re.compile(r"!?\[[^\]\[]*\]\(\s*<?([^)\s>]+)>?(?:\s+\"[^\"]*\")?\s*\)")
SCHEME = re.compile(r"^[a-zA-Z][a-zA-Z0-9+.-]*:")


def links(text):
    """The targets of the links of `text`, with their line numbers."""
    fenced = False
    for number, line in enumerate(text.splitlines(), 1):
        if line.lstrip().startswith(("```", "~~~")):
            fenced = not fenced
            continue
        if fenced:
            continue
        for match in LINK.finditer(re.sub(r"`[^`]*`(?!\])", "", line)):
            yield number, match.group(1)


def dead(root, files):
    """`file:line: target` of every relative link that names no file."""
    found = []
    for file in files:
        path = root / file
        try:
            text = path.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        for number, target in links(text):
            if SCHEME.match(target) or target.startswith("#"):
                continue
            name = target.split("#", 1)[0].split("?", 1)[0]
            if not name:
                continue
            base = root if name.startswith("/") else path.parent
            if not (base / name.lstrip("/")).exists():
                found.append(f"{file}:{number}: {target}")
    return found


def tracked():
    out = subprocess.run(
        ["git", "ls-files", "-z", "--", "*.md"],
        cwd=ROOT, check=True, capture_output=True, text=True,
    ).stdout
    # The reference is a submodule: its files are not ours, and git does
    # not list them
    return [f for f in out.split("\0") if f]


def self_test():
    with tempfile.TemporaryDirectory() as scratch:
        root = pathlib.Path(scratch)
        (root / "docs").mkdir()
        (root / "docs" / "there.md").write_text("x\n")
        (root / "a.md").write_text(
            "[ok](docs/there.md) [ok](docs/there.md#part) [web](https://x.invalid/a.md)\n"
            "[same](#here) see [`docs/gone.md`](docs/gone.md)\n"
            "```\n[code](nowhere.md)\n```\n"
            "`[inline](nowhere.md)` ![image](docs/none.png)\n"
        )
        (root / "docs" / "b.md").write_text("[up](../a.md) [bad](../docs/b2.md)\n")
        got = dead(root, ["a.md", "docs/b.md"])
        want = [
            "a.md:2: docs/gone.md",
            "a.md:6: docs/none.png",
            "docs/b.md:1: ../docs/b2.md",
        ]
        if got != want:
            sys.exit(f"self-test failed:\n  got  {got}\n  want {want}")
    print("self-test passed: 3 dead links reported, 6 others accepted")


def main():
    if sys.argv[1:] == ["--self-test"]:
        return self_test()
    if sys.argv[1:]:
        sys.exit(__doc__)
    files = tracked()
    found = dead(ROOT, files)
    for line in found:
        print(line)
    if found:
        sys.exit(f"{len(found)} dead link(s) in {len(files)} Markdown files")
    print(f"no dead relative link in {len(files)} Markdown files")


if __name__ == "__main__":
    main()
