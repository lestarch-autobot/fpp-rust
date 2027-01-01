# VSCode-FPP

VSCode extension for FPP Language Support.

[FPP](https://github.com/nasa/fpp) is a modeling language for the [F Prime flight software framework](https://github.com/nasa/fprime).

## Get Started

The extension needs the `fpp_lsp_server` executable and a valid F´ build cache.

### Language server

The extension runs the language server of [fpp-rust][fpp-rust], the same
implementation as the `fpp-check` and `fpp-to-cpp` of that repository. A platform
build of the extension (`fpp-<platform>.vsix`, built by `scripts/package-vsix.sh`)
carries the server; nothing else needs to be installed.

When you open a `.fpp` file, the extension picks `fpp_lsp_server` in this order:

1. the `fpp.serverPath` setting, if you set it explicitly;
2. the server bundled with the extension;
3. the workspace Python venv, discovered via the [Python extension][py-ext] or by
   scanning for a `fprime-venv`/`.venv`/`venv`/`env` directory (override with `fpp.pythonVenv`);
4. `fpp_lsp_server` on your `PATH`, e.g. after `cargo install --path fpp_lsp_server`.

A server found in step 3 or 4 is used only if `fpp_lsp_server --version` reports the
fpp-rust build. The upstream fpp-tools server (`pip install fprime-fpp-lsp`) has the
same name; it is skipped, and the extension never installs or updates it.

The **FPP Language Server** status item (in the language status menu, next to the FPP
Project item) shows which binary was detected, its version, and where it came from. Click
**Change** (or run **FPP: Select Language Server**) to browse for a specific executable or
return to auto-discovery.

[fpp-rust]: https://github.com/lestarch-autobot/fpp-rust
[py-ext]: https://marketplace.visualstudio.com/items?itemName=ms-python.python

### Build cache

1. Run `fprime-util generate`
2. Open a `.fpp` file. The project should start indexing and references should resolve.


### Troubleshooting
When first loading up your F Prime project, you may notice errors. This is because the compiler doesn't know
where to search for FPP declarations.

The language server reads project configuration from a **`.fpp-lsp`** file at the
workspace root (see [`docs/fpp-lsp-config.md`](../../docs/fpp-lsp-config.md)). It
tells the server which `locs.fpp` to index — this file is generated during build
time in the cmake build folder, e.g. `build-fprime-automatic-native/locs.fpp`. If
you do not have a `build-fprime-automatic-native/` folder, run `fprime-util generate`.

You can create/update `.fpp-lsp` from the editor: run **FPP: Select Locs file inside
workspace** (`fpp.select`) and pick the discovered `locs.fpp` (or choose to scan the
whole workspace). The extension writes your choice into `.fpp-lsp` and the server
re-indexes automatically. You can also edit `.fpp-lsp` by hand — the server picks up
changes on save.

An example `.fpp-lsp`:

```yaml
# Point the server at the locs file inside your F´ build cache.
buildCache: build-fprime-automatic-native
```

It's recommended to 'pin' the FPP project status item so it's easy to reload/reindex
the project.

### Links and names of files

A project opened through a symbolic link is the project of its real path:
the server resolves paths by the file system and answers with the name
the editor used. A file outside the workspace folders that was never
opened is named by its real path; one file open under two names is named
by the later one; names that differ only by case or Unicode normalization
are one file on macOS and Linux (tested), and not tested on Windows. A scan of the
workspace follows linked directories; a link that changes while the
server runs is seen at the next message for a workspace folder or an open
document, and at the next reload or change notification otherwise. See
`docs/fpp-lsp-config.md`, "Links and names of files".

## Features

- Syntax highlighting
- Code completion
  - Syntax level completion
  - Semantic specific identifier lookup
    - When searching for a type, only types will be shown. Same goes for ports, components etc.
- Syntax Signature Display
  - This should pop up while you are typing but can be manually triggered, see [VSCode Docs](https://code.visualstudio.com/docs/typescript/typescript-editing#_signature-help)
  ![Screenshot from 2023-06-20 15-28-08](https://github.com/user-attachments/assets/250a4c93-ed79-41df-9fe1-14aec397f133)
  - Includes descriptions on what each field does
- Hover information
  - Shows what references resolved to
- Go-to Reference (`Ctrl-Click`)
- Init phase navigation (`phase Fpp.ToCpp.Phases.<phase> """ ... """`)
  - `Ctrl-Click` on the `phase` keyword or inside the code string opens the line where the
    snippet landed in the generated `<Top>TopologyAc.cpp`/`.hpp` of every topology that
    includes the instance (requires `buildCache` or `locs` in `.fpp-lsp` so the server knows
    the build cache)
  - Hover shows the phase description, ordinal, generated C++ signature, and links to the
    generated code, with a warning when the build cache is older than the source
  - Phase blocks can be folded
- Diagrams
  - A topology diagram draws the parallel connections between the same two elements as
    one thick line with a slash and a `/N` count (a bus); `FPP: Toggle Bus Wires` in the
    title of the diagram draws every wire instead, and back
  - `FPP: Toggle Collapsed Subtopologies` draws each imported topology as one node
  - `fpp-diagram-render` ([cli/README.md](cli/README.md)) writes the same diagrams as SVG
    files and as a stand-alone viewer page, with the same defaults
- Document Links
  - Used when referencing a file directly in FPP (for example the `instance` `at` specifier).

## Technical Description

The extension is a client of the FPP language server of this repository
(`fpp_lsp_server`), which parses and analyzes the project; the extension itself
holds no parser. It adds the commands, the choice of the project and the
diagram views.

## Development instructions

To set up dependencies you will need NodeJS and a package manager like `npm` or `yarn`:

```
$ yarn install
```

To build the extension into bundled JavaScript:

```
$ yarn build
```

Once the extension is built, there should be an `out/` directory at the project root.
You can then test the extension by clicking "Run and Debug" and then clicking the run button on "Run Extension"
to launch an development VSCode environment.

To package the extension into a VSIX file you can use:
```
$ yarn package
```

This will generate a `.vsix` file, from which an extension can be installed in VSCode following instructions: [Install from a VSIX](https://code.visualstudio.com/docs/editor/extension-marketplace#_install-from-a-vsix)

To clean the build artifacts, you can use:
```
$ yarn clean
```
