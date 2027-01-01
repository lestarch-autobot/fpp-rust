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

### macOS: the server starts itself once more

On macOS the server starts itself again at its start with
`MallocLargeCache=0` in its environment (same process identifier, streams,
arguments and exit status), because the allocator of macOS otherwise keeps
freed blocks of megabytes resident. What a user can see of it:

- `ps` shows the variable in the environment of the server and its worker,
  and the full path of the program as its first argument.
- If the server cannot start itself again (its program was removed or
  replaced while it started), or the editor sets `MallocLargeCache` to
  another value than 0, it runs on without the switch and says so in one
  line on standard error, `fpp_lsp_server: running without
  MallocLargeCache=0: ...`. Its resident memory then grows with the traffic
  (measured: up to 1.7 GiB where it holds 224 MiB); its own count of what
  it holds and the limit of the worker are unchanged.
- Apple does not document the variable. On a macOS that ignores it the
  server says nothing, since it cannot ask the allocator: the soak of CI on
  the macOS runner is what detects that
  ([lsp-robustness.md](lsp-robustness.md)).
- A program that is replaced during an upgrade while the server starts is
  the one that is started again.

## Visualizers

The diagram views of the VS Code extension ask the language server, which
calls `fpp_diagram`. The same diagrams are available on the command line:

```sh
fpp-diagram --locs locs.fpp --kind topology --name Ref.Ref Top/topology.fpp > Ref.json
fpp-diagram --locs locs.fpp --kind state-machine --format mermaid --name M.Sm sm.fpp
fpp-diagram --no-locs --kind topology --name T a.fpp b.fpp   # several files, analyzed together
```

Topologies, components and connection groups are written as a sprotty model
(JSON); state machines as sprotty or Mermaid (`--mode uml` or `flattened`).

### Action labels of a flattened state machine

In `--mode flattened` the entry and exit actions are on the edges alone (not in
the Mermaid state nor in the `detail` of the sprotty node), in the
order in which the generated C++ runs them. An edge ends where its target is
entered; the initial transition of a composite target is the edge
`[*] --> ...` inside it, with its own actions. So the actions of one signal
are read along the path, not from one label. For

```fpp
state machine SM {
  action a1  action a2  action a3
  signal s
  initial do { a1, a2 } enter S
  state S {
    entry do { a3 }
    exit do { a1 }
    initial do { a2 } enter T
    state T
    state U { exit do { a2 } }
    on s enter S
  }
}
```

| | Generated C++ (`fpp-to-cpp`) | Diagram |
| --- | --- | --- |
| start | `initBase`: `a1 a2`, then `enter_S`: `a3` (entry), `a2` (initial transition), `enter_S_T` | `[*] --> S : / a1 a2 a3`, then `[*] --> S_T : / a2` |
| `s` in `S.U` | `sendSignal_s`, case `S_U`: `a2` (exit of U), `a1` (exit of S), then `enter_S`: `a3`, `a2`, `enter_S_T` | `S --> S : s / a1 a3`, then `[*] --> S_T : / a2` |

`scripts/diagram-smoke.py` (`action_order`) compares the two on every run.

One thing the diagram does not show: `on s enter S` is drawn once, from `S`,
for every state below it, so the exit actions of the state the machine is in
below `S` (`a2` of `U` above) are not on that edge.

## Exit status and messages

`fpp-format`, `fpp-diagram`, `fpp-query` and `fpp_lsp_parser` end as the compiler
tools do:

| Status | When |
| --- | --- |
| 0 | the work is done, or the reader of the output is gone |
| 1 | an input cannot be read or is refused, an output cannot be written, `fpp-format --check` finds a file that is not formatted |
| 2 | the arguments are wrong: an unknown option or value, an option that does not apply to the rest, no rules or no file where one is needed |

A message that is not about a place in a model is one line on the standard error,
`<tool>: <message>`; that of a file is `<tool>: cannot read <file>: <reason>` or
`cannot write`.

## Names with `$`

A name that is a keyword is written `$state` in a model. The tools show the
name of the model, without the `$`: hover, document symbols, diagram labels,
`fpp-query` and the Python bindings print `state`. What the tools write into
a model has the `$`: completion (the edit replaces a typed `$` as well), the
omit action, `fpp-to-fpp` and `fpp-locate-defs`. The other declared limits
are listed in [STATUS.md](../STATUS.md#declared-limits-of-the-language-server-and-the-developer-tools).

## What is tested

The `Developer tools` workflow runs on Linux x86_64, Linux aarch64 and macOS,
on the FPP model of the F Prime `Ref` deployment (nasa/fprime `devel`, pinned
in the workflow):

| Check | Command |
| --- | --- |
| The lossless syntax tree that the one parser records is the text parsed and has the syntax error of the compiler tools, message and place, exactly when they report one (reference suites, supplemental tests, F Prime, and random edits of each file) | `cargo test -p fpp_lsp_parser --test corpus -- --ignored` |
| Language server over LSP stdio: diagnostics equal to `fpp-check` (clean model and injected errors), hover, definition, references, completion, formatting equal to `fpp-format` | `python3 scripts/lsp-smoke.py --fprime <fprime>` |
| Go to definition, hover and find references at every token of the models of the reference and of F Prime, against the maps of the analysis ([what each identifier names](lsp-navigation.md)) | `FPP_NAVIGATION_FPRIME=<fprime> cargo test --release -p fpp_lsp_server --bins navigation_sweep_tests -- --include-ignored` |
| Diagrams of every topology, component and state machine | `python3 scripts/diagram-smoke.py --fprime <fprime>` |
| Python bindings | `cd fpp_python && pytest tests` |
| No input hangs, exhausts memory or ends the language server or the Python bindings ([contract](lsp-robustness.md)): expensive shapes, special files and injected faults under `ulimit -v` and small limits | `python3 scripts/robustness-soak.py` |
| VS Code extension in a headless VS Code against the server | `cd editors/code && yarn test && yarn test:e2e` |
