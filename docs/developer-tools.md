# Editors and visualizers on the fpp-rust build

The language server, the diagram generator, the formatter, the query tool and
the Python bindings are built from this workspace, on the same lexer, parser,
AST and analysis crates as the compiler tools (`fpp-check`, `fpp-to-cpp`, ...).
A model that `fpp-check` accepts shows no diagnostics in the editor, and an
error is reported with the same message at the same place. The server analyzes
the files of a project in the order of their paths, so where the order of the
files matters (which of two definitions of one name is the redefinition), its
answer is that of `fpp-check` given the sorted list of files.

## Build and install

```sh
cargo install --path fpp_lsp_server   # fpp_lsp_server: the language server
cargo install --path fpp_diagram      # fpp-diagram: topology, component and state-machine diagrams
cargo install --path fpp_format       # fpp-format
cargo install --path fpp_query        # fpp-query
python3 -m pip install ./fpp_python   # the `fpp` Python package
```

`cargo install` puts the executables in `~/.cargo/bin`. To try a build without
installing it, use `cargo build --release -p fpp_lsp_server` and point the
editor at `target/release/fpp_lsp_server`.

## Editors

All plugins start `fpp_lsp_server --stdio`. `fpp_lsp_server --version` ends in
`(fpp-rust)`, which tells this build from the upstream fpp-tools server of the
same name. Each plugin's README has the
details; the setting that selects this build is:

| Editor | Plugin | Server setting |
| --- | --- | --- |
| VS Code | [editors/code](../editors/code/README.md): `scripts/package-vsix.sh` builds `fpp-<platform>.vsix` with the server inside (also an artifact of the `Developer tools` workflow), then "Install from VSIX" | none needed. Order: `fpp.serverPath`, the bundled server, then an fpp-rust build in the workspace venv or on `PATH`; the upstream `fprime-fpp-lsp` server is never used |
| Neovim | [editors/nvim](../editors/nvim/README.md) | `server_path` |
| Emacs | [editors/emacs](../editors/emacs/README.md) | see the README |
| IntelliJ | [editors/intellij](../editors/intellij/README.md) | see the README |

A project tells the server which files belong to the model with a `.fpp-lsp`
file at its root (`fpp_lsp_server --generate-config` writes one): either
`locs: <locs file>`, the locs file of an F Prime build or the output of
`fpp-locate-defs`, or `scanWorkspace: true`.

## Visualizers

The diagram views of the VS Code extension ask the language server, which
calls `fpp_diagram`. The same diagrams are available on the command line:

```sh
fpp-diagram --locs locs.fpp --kind topology --name Ref.Ref Top/topology.fpp > Ref.json
fpp-diagram --locs locs.fpp --kind state-machine --format mermaid --name M.Sm sm.fpp
```

Topologies, components and connection groups are written as a sprotty model
(JSON); state machines as sprotty or Mermaid (`--mode uml` or `flattened`).

## What is tested

The `Developer tools` workflow runs on Linux x86_64, Linux aarch64 and macOS,
on the FPP model of the F Prime `Ref` deployment (nasa/fprime `devel`, pinned
in the workflow):

| Check | Command |
| --- | --- |
| The lossless syntax tree that the one parser records is the text parsed and has the syntax error of the compiler tools, message and place, exactly when they report one (reference suites, supplemental tests, F Prime, and random edits of each file) | `cargo test -p fpp_lsp_parser --test corpus -- --ignored` |
| Language server over LSP stdio: diagnostics equal to `fpp-check` (clean model and injected errors), hover, definition, references, completion, formatting equal to `fpp-format` | `python3 scripts/lsp-smoke.py --fprime <fprime>` |
| Diagrams of every topology, component and state machine | `python3 scripts/diagram-smoke.py --fprime <fprime>` |
| Python bindings | `cd fpp_python && pytest tests` |
| No input hangs, exhausts memory or ends the language server or the Python bindings ([contract](lsp-robustness.md)): expensive shapes, special files and injected faults under `ulimit -v` and small limits | `python3 scripts/robustness-soak.py` |
| VS Code extension in a headless VS Code against the server | `cd editors/code && yarn test && yarn test:e2e` |
