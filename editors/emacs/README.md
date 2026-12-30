# FPP for Emacs

Emacs integration for the [F Prime Prime (FPP)](https://github.com/fprime-community/fpp-tools)
language server. Provides a `fpp-mode` major mode and connects it to
`fpp_lsp_server` over stdio using the built-in [`eglot`](https://www.gnu.org/software/emacs/manual/html_mono/eglot.html)
client — no external packages required.

The mode highlights keywords, types, strings, comments and annotations without
the server.

## Requirements

- Emacs >= 29.1 (ships with `eglot`)
- The FPP language server of this repository, `fpp_lsp_server`. In a checkout,
  with Rust stable:

  ```sh
  cargo install --locked --path fpp_lsp_server   # ~/.cargo/bin/fpp_lsp_server
  ```

  A release of this repository also has it as a wheel
  (`fprime_fpp_lsp-*.whl`), to install into a virtual environment by its file
  name. `pip install fprime-fpp-lsp` is **not** this server: PyPI has the one of
  fpp-tools, which has the same name. `fpp_lsp_server --version` ends with
  `(fpp-rust)`, and the plugin warns about a server that does not.

## Installation

### use-package (Emacs 30+, or with a recent `use-package`)

```elisp
(use-package fpp-mode
  :load-path "/path/to/fpp-tools/editors/emacs"
  :custom
  (fpp-lsp-server-path "/home/me/.cargo/bin/fpp_lsp_server")
  :hook
  (fpp-mode . eglot-ensure))
```

### From a release tarball

Each GitHub release attaches an `fpp-emacs-<tag>.tar.gz`. Extract it somewhere on
your `load-path`, e.g.:

```sh
mkdir -p ~/.emacs.d/site-lisp
tar -xzf fpp-emacs-<tag>.tar.gz -C ~/.emacs.d/site-lisp
```

```elisp
(add-to-list 'load-path "~/.emacs.d/site-lisp/emacs")
(require 'fpp-mode)
(setq fpp-lsp-server-path "/home/me/.cargo/bin/fpp_lsp_server")
(add-hook 'fpp-mode-hook #'eglot-ensure)
```

### Manual

```elisp
(add-to-list 'load-path "/path/to/fpp-tools/editors/emacs")
(require 'fpp-mode)
(setq fpp-lsp-server-path "/home/me/.cargo/bin/fpp_lsp_server")

;; Optionally start the language server automatically.
(add-hook 'fpp-mode-hook #'eglot-ensure)
```

Opening a `.fpp` or `.fppi` file activates `fpp-mode`. Run `M-x eglot` (or rely
on the `eglot-ensure` hook) to connect the language server.

## Configuration

| Variable              | Default            | Description                                                |
| --------------------- | ------------------ | ---------------------------------------------------------- |
| `fpp-lsp-server-path` | `"fpp_lsp_server"` | Path to the `fpp_lsp_server` executable.                   |
| `fpp-lsp-log-level`   | `"error"`          | Server log level: `debug`, `info`, `warn`, `error`, `off`. |

### LSP executable path

Every FPP editor plugin follows the same convention: the language server is
launched as `fpp_lsp_server --stdio`, resolved from a single user-configured
absolute path (see "Requirements"). Automatic discovery (walking up for a venv,
`$VIRTUAL_ENV`, `$PATH`) is a possible future enhancement; for now set
`fpp-lsp-server-path` explicitly.

Eglot does not start a server again that died: `M-x eglot` does.

## Project configuration (`.fpp-lsp`)

Project setup — which `locs.fpp` to index, or whether to scan the whole workspace
— lives in a `.clangd`-style `.fpp-lsp` YAML file at your workspace root. The
language server discovers and loads it when it starts, so there is nothing
editor-specific to configure. After changing the file, restart the server with `M-x eglot-reconnect`: the
server reads it again when the editor reports the change, and Eglot is not asked
to watch it. When the change moves the root (a `.fpp-lsp` above or
below the root so far, which is the repository, or the directory of the file),
use `M-x eglot` instead: it starts the server of the new root. Example:

```yaml
# .fpp-lsp
buildCache: build-fprime-automatic-native   # server resolves <buildCache>/locs.fpp
```

See [`docs/fpp-lsp-config.md`](../../docs/fpp-lsp-config.md) for the full schema.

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

**Limit.** Eglot names a project that is opened through a symbolic link
by its real path, so the server sees no link: when the link is given
another target, the server stays on the old one until the client is
started again (`M-x eglot-reconnect`) from a buffer of the new target.
