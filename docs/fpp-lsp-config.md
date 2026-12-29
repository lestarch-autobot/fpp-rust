# The project configuration file `.fpp-lsp`

The language server (`fpp_lsp_server`) analyzes one project. A YAML file
named `.fpp-lsp` at the root of a workspace folder says which files are that
project. Every editor plugin of this repository uses it; none has settings
of its own for the project. `fpp_lsp_server --generate-config` writes one in
the current directory; its `buildCache` is the build cache of the F Prime
project whose `settings.ini` is in that directory or the nearest one above
it (a deployment below the project: `../build-fprime-automatic-native`).

```yaml
# All keys are optional.
locs: build-fprime-automatic-native/locs.fpp   # a locs file
buildCache: build-fprime-automatic-native      # a directory that has `locs.fpp`
scanWorkspace: false                           # true: every .fpp below the folders
```

| Key | Meaning |
| --- | --- |
| `locs` | Path of a locs file: the one of an F Prime build, or the output of `fpp-locate-defs`. The project is the files that its location specifiers name. |
| `buildCache` | Path of a build cache of F Prime. Stands for `locs: <buildCache>/locs.fpp`. |
| `scanWorkspace` | `true`: the project is every `.fpp` file below the workspace folders, also below a directory that `.gitignore`, `.ignore` or `.git/info/exclude` names; not a file or directory whose name starts with a dot. |

Paths are relative to the directory of the `.fpp-lsp` file. The first of
`locs`, `buildCache`, `scanWorkspace: true` that is set decides. A file with
none of them (`{}`), no file, or a file that is not YAML means **no
project**: the server analyzes nothing, reports no error, answers no
navigation request, and says so once in a message.

A locs file that `locs` or `buildCache` names and that cannot be read (not
there before `fprime-util generate`, a directory, no permission) is **no
project** as well, not an empty one: the server analyzes nothing, takes
back what it reported, and names the file in one warning message
(`window/showMessage`; again only after the file was read in between). It
does not fall back to another key. The project is read when the file is
there and the server reads the configuration again (below).

A document that is open in the editor and that the locs file does not name
is analyzed with the project.

The server reads the file when it starts, when the editor reports that the
file changed (`workspace/didChangeWatchedFiles`; the VS Code extension
watches it, the server asks no other editor to), and on the request
`fpp/reloadWorkspace` (VS Code `FPP: Reload`, Neovim `:FppReloadWorkspace`).
In Emacs, restart the server (`M-x eglot-reconnect`).

## Workspaces of several folders

The server analyzes one project, not one per folder. It reads `.fpp-lsp` of
the folders in the order in which the editor lists them, and the first
folder that has a readable one decides. A `.fpp-lsp` in a later folder is
**not used**; the server names each such file in one warning message
(`window/showMessage`), again only when the set of them changes. With
`scanWorkspace: true` the files of every folder are the project.

The VS Code commands that write the file (`fpp.select`, `fpp.open`,
`fpp.load`, `fpp.close`) read and write the one of the first folder.

To work on two projects, open each in its own window.

## Links and names of files

A file is one file to the server by whatever path it is reached: a
project opened through a symbolic link, a framework or a build cache
behind one, `/tmp` and `/private/tmp`. Relative paths of `.fpp-lsp`, of
`locs.fpp` and of `include` are resolved by the file system from the real
directory of the file that holds them, as `fpp-check` run there finds
them. The server answers with the name the editor used for a document.

A link may change while the server runs (a link to the build of now, a
checkout moved): the names of the workspace folders and of the open
documents are resolved again at `fpp/reloadWorkspace`, at every
notification of changed files, and when a message of the editor shows a
folder or a document whose name is another file by now. The files of the old target are then
forgotten and the workspace is read again; an open document whose name
is another file takes the text of that file from disk, as a server
started then would read it, when nothing in it was unsaved: its text was
the text of its file when the editor last sent it, or the editor saved
it since. A document with an unsaved change keeps the text of the
editor. The same holds when a directory is put in the place of a
workspace folder, or of the directory of an open document, under the
same path (a rename, no link): on Linux and macOS the server sees it at
the next message, on Windows at the next reload or notification of
changed files. A link below a folder that changes is seen at
the next reload or notification of changed files.

A notification of changed files that names a directory stands for every
file below it: the texts read from there are forgotten and the workspace
is read again. `fpp/reloadWorkspace` takes no parameters; the server
accepts it with `null`, with `{}` and with none, and refuses anything
else (`-32602`, invalid parameters) without reading anything again.

A scan of the workspace (`scanWorkspace`) follows the linked directories
below a folder (`lib/fprime -> ...`). Each file is read once, under its
real path, and a directory linked into itself ends the walk there.

What remains:

- A file of the scan that is reached through a linked directory and was
  never opened is named by its real path, as a file outside the folders.
- A file that was never opened and is outside the folders of the
  workspace (a framework beside a project opened alone) is named by its
  real path, so "go to definition" may open it under another path than
  the link you came through.
- One file open under two names at once is one document, named by the
  name opened last.
- A file that `locs.fpp` locates and that does not exist is a warning at
  its specifier (`cannot read the located file`); `fpp-check` says
  nothing while the symbol is not used.
- Names that differ by case or by Unicode normalization on a file system
  that takes them for one (macOS; a folding directory of ext4 on Linux)
  are one file by the same rule, tested on both. Not tested on Windows.
  A file with a second hard link stays two files, as to `fpp-check`.
