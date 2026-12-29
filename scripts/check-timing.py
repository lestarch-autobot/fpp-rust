#!/usr/bin/env python3
"""Every file of the tests, scripts and workflows of the developer tools
that reads a clock or waits is named by `docs/test-timing.md`.

    scripts/check-timing.py [--self-test] [ROOT]

A file is looked at when it is a test of `fpp_lsp_server`, `fpp_lsp_parser`,
`fpp_format`, `fpp_diagram`, `fpp_query`, `fpp_python` or `fpp_errors`, a
test of an editor plugin, a script of `scripts/` for those, or a workflow.
A line of it is a timing site when it holds one of the words of `WORDS`
outside a comment (`timeout-minutes` of a workflow is not one). The check
fails on a file with a site that the document names neither by its path nor
by its file name, so a new clock cannot land without a line that says what
kind it is (hang guard, clock of the product, comparison). It is the audit
of the review of area 6 (finding A4), which lists the same files.

The check reads words, not meaning: a file that only holds such a word (a
model with a parameter `timeout`) is named in the document as that.
"""

import pathlib
import re
import subprocess
import sys
import tempfile

WORDS = re.compile(
    r"elapsed|Instant|Duration::from_|timeout|process_time|monotonic|vim\.wait|Date\.now|setTimeout"
    r"|float-time|nanoTime|sleep|deadline|perf_counter|time\.time\("
)
CRATES = ("fpp_lsp_server/", "fpp_lsp_parser/", "fpp_format/", "fpp_diagram/", "fpp_query/", "fpp_python", "fpp_errors/")
SCRIPTS = re.compile(
    r"lsp|python|wheel|editor|depth|soak|model-sizes|vscode|intellij|pip|diagram|format|query|omit"
    r"|test-each|watchdog|fuzz|limits|under-load|timing"
)
COMMENT = ("//", "#", "--", ";;")


def looked_at(path):
    if path.startswith(CRATES):
        return "/tests/" in path or path.endswith("_tests.rs") or "/test" in path
    if path.startswith("editors/"):
        return ("/test" in path or "/spec/" in path) and "node_modules" not in path
    if path.startswith("scripts/"):
        return SCRIPTS.search(path) is not None
    if path.startswith(".github/"):
        return path.endswith((".yml", ".yaml"))
    return False


def sites(path, text):
    found = []
    for number, line in enumerate(text.split("\n"), 1):
        line = line.strip()
        if not WORDS.search(line) or line.startswith(COMMENT):
            continue
        if path.startswith(".github/") and "timeout-minutes" in line:
            continue
        found.append((number, line))
    return found


def unnamed(root):
    """(path, sites) of every file with a site that the document does not name"""
    document = (root / "docs/test-timing.md").read_text()
    listed = subprocess.run(["git", "ls-files"], cwd=root, capture_output=True, text=True, check=True).stdout
    missing, files = [], 0
    for path in listed.split("\n"):
        if not path or not looked_at(path) or not (root / path).is_file():
            continue
        try:
            text = (root / path).read_text()
        except UnicodeDecodeError:
            continue
        found = sites(path, text)
        if not found:
            continue
        files += 1
        if path not in document and pathlib.PurePosixPath(path).name not in document:
            missing.append((path, found))
    return missing, files


def self_test():
    wrong = []
    with tempfile.TemporaryDirectory() as scratch:
        root = pathlib.Path(scratch)
        subprocess.run(["git", "init", "-q", str(root)], check=True)
        files = {
            "docs/test-timing.md": "`scripts/lsp-named.py` and `named.rs`\n",
            "scripts/lsp-named.py": "time.sleep(1)\n",
            "scripts/lsp-new.py": "x = time.monotonic()\n",
            "scripts/lsp-comment.py": "# sleep is not used here\n",
            "scripts/other.py": "time.sleep(1)\n",
            "fpp_format/tests/named.rs": "let t = Instant::now();\n",
            "fpp_format/tests/new.rs": "std::thread::sleep(d);\n",
            "fpp_format/src/lib.rs": "std::thread::sleep(d);\n",
            ".github/workflows/a.yml": "    timeout-minutes: 5\n",
            ".github/workflows/b.yml": "    run: sleep 5\n",
        }
        for name, text in files.items():
            (root / name).parent.mkdir(parents=True, exist_ok=True)
            (root / name).write_text(text)
        subprocess.run(["git", "add", "-A"], cwd=root, check=True)
        found = sorted(path for path, _ in unnamed(root)[0])
        expected = [".github/workflows/b.yml", "fpp_format/tests/new.rs", "scripts/lsp-new.py"]
        if found != expected:
            wrong.append(f"reported {found}, not {expected}")
    for line in wrong:
        print(f"FAILED {line}")
    print(f"10 files, {len(wrong)} failed")
    return 1 if wrong else 0


def main():
    arguments = sys.argv[1:]
    if arguments == ["--self-test"]:
        return self_test()
    root = pathlib.Path(arguments[0] if arguments else pathlib.Path(__file__).resolve().parent.parent)
    missing, files = unnamed(root)
    for path, found in missing:
        print(f"{path}: {len(found)} timing sites, and docs/test-timing.md does not name the file")
        for number, line in found[:6]:
            print(f"    {number}: {line[:120]}")
    print(f"# {files} files with a timing site, {len(missing)} not named by docs/test-timing.md")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
