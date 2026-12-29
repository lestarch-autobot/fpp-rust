<!-- Plugin description -->
**FPP** is a modeling language for the F Prime Flight Software Framework.

This plugin provides language integration with Intellij plugins for FPP

## Getting Started

This extension needs the `fpp_lsp_server` executable (see below) and a valid F´ build cache.

### Opening a Project

CLion may not automatically detect the venv in your F´ project.
You can manually set the Python interpreter in **CLion > Settings > Build, Execution, Deployment > Python Interpreter**
to point to the venv in your F´ project.

### Language Server

When you open a `.fpp` file, the extension locates `fpp_lsp_server` automatically:

1. the FPP LSP override in the plugin settings, if you set it explicitly;
2. the workspace Python venv, discovered via the [Python core plugin](https://plugins.jetbrains.com/plugin/7322-python-community-edition)

The server of fpp-rust comes from `cargo install --locked --path fpp_lsp_server` in a checkout of
[fpp-rust](https://github.com/lestarch-autobot/fpp-rust) (name it in the plugin settings), or from the wheel
`fprime_fpp_lsp-*.whl` of a release of that repository, installed into the venv by its file name.

If a venv is found but `fprime-fpp-lsp` is not installed, the extension offers to run
`pip install fprime-fpp-lsp` for you and then starts the server. **That is another server:** PyPI has the one of
fpp-tools. The extension works with it and says that it is not the fpp-rust build.

The **FPP Language Service** widget item (in the status bar on the bottom right)
shows the current LSP binary and several actions. Click **Open Settings** to provide a custom executable.

For venv installs, the extension will prompt to update the `fprime-fpp-lsp` package when a new version is available on PyPI.

<!-- Plugin description end -->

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
