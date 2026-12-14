#!/usr/bin/env python3
"""No developer tool can end with an uncaught exception of the reference.

Where the reference ends with an uncaught exception, a compiler tool ends
as it does: a panic with the payload `fpp_core::ReferenceCrash`
(`ReferenceCrash::raise`), `fpp_core::UncaughtException`
(`require_native_path`) or `InternalError` (`fpp_cpp_writer`), which the
panic hook of the compiler tools prints as the line of the reference. A
developer tool (`fpp-diagram`, `fpp-query`, `fpp-format`, the language
server, the Python bindings) has no such hook: there such a panic is a
crash (ninth review of unit B, finding 3). This script fails unless

1. every `panic_any` and every `.raise()` of the workspace is at a place
   listed below, in a crate of the compiler tools or in `fpp_core`;
2. no developer tool depends on a crate of the compiler tools
   (`cargo metadata`), so it cannot call the places in those;
3. `fpp_core::set_native_paths` is called by the compiler tools only:
   `require_native_path`, the one place of `fpp_core` that raises by
   itself, does nothing until it is called
   (`fpp_core/src/native_path.rs`, test `no_name_is_refused_...`).

The functions of the analysis return the condition as a value
(`Result<_, ReferenceCrash>`); `ReferenceCrash::raise` is the only way to
make a panic of it.
"""

import glob
import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# Crates that only the compiler tools use
COMPILER = {"fpp", "fpp_cpp_writer", "fpp_dict_writer", "fpp_layout_writer"}
DEVELOPER = ["fpp_diagram", "fpp_query", "fpp_format", "fpp_python", "fpp_lsp_server", "fpp_lsp_parser"]
# (file, text of the line) of the places in `fpp_core`
CORE = {
    ("fpp_core/src/error.rs", "std::panic::panic_any(self)"),
    ("fpp_core/src/native_path.rs",
     "std::panic::panic_any(UncaughtException(invalid_path_exception(name)));"),
}
RAISE = re.compile(r"panic_any|\.raise\(\)|set_native_paths\(")


def main():
    failures = []
    for path in sorted(glob.glob(os.path.join(ROOT, "fpp*", "src", "**", "*.rs"), recursive=True)):
        relative = os.path.relpath(path, ROOT)
        crate = relative.split(os.sep)[0]
        with open(path) as source:
            for number, line in enumerate(source, 1):
                text = line.strip()
                if not RAISE.search(text) or text.startswith("//"):
                    continue
                if text.startswith("pub fn set_native_paths("):
                    continue
                if crate in COMPILER or (relative, text) in CORE:
                    continue
                failures.append(f"{relative}:{number}: {text}")
    metadata = json.loads(subprocess.run(
        ["cargo", "metadata", "--format-version", "1", "--locked"],
        cwd=ROOT, capture_output=True, text=True, check=True).stdout)
    names = {package["id"]: package["name"] for package in metadata["packages"]}
    edges = {
        names[node["id"]]: {names[dep["pkg"]] for dep in node["deps"]
                            if any(kind["kind"] is None for kind in dep["dep_kinds"])}
        for node in metadata["resolve"]["nodes"]
    }
    for tool in DEVELOPER:
        if tool not in edges:
            failures.append(f"{tool}: not a crate of the workspace")
            continue
        seen, todo = set(), [tool]
        while todo:
            crate = todo.pop()
            if crate not in seen:
                seen.add(crate)
                todo += edges.get(crate, ())
        for crate in sorted(seen & COMPILER):
            failures.append(f"{tool} depends on {crate}, a crate of the compiler tools")
    for failure in failures:
        print(failure)
    print(f"{len(failures)} places where a developer tool could end with an exception of the reference")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
