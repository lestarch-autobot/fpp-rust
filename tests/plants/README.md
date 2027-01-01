# Plants: defects put back, one at a time

Each file `<group>/<name>.toml` is one defect that a review planted and the
test that must fail with it (`scripts/plants.py` has the format and the
rules). The `Plants` workflow runs every group on each pull request:

| Group | From | Runs |
| --- | --- | --- |
| `continuation` | review of area 1, finding 4 | Linux x86-64 and aarch64 |
| `paths` | review of area 2, section 5 (M01 to M20) | Linux x86-64 and aarch64 |
| `requests` | review of area 3, test strength | Linux x86-64 and aarch64 |
| `tools` | review of area 4, finding 5; review of area 6, E3 | Linux x86-64 and aarch64 |
| `grammar` | review of area 6, E1 | Linux x86-64 |
| `nvim` | reviews of area 5 and area 6 (E2) | Linux x86-64 |
| `emacs` | review of area 5 | Linux x86-64 |
| `vscode`, `intellij` | review of area 5; port of the fpp-tools visualizer work (buses) | Linux x86-64 (a run of the whole suite per plant) |

`status = "pending"` is a plant that no shipped test catches yet; `owner`
names the work package whose test will. When that test lands, the same pull
request sets `test` and `expect` to it and `status = "required"`. A pending
plant that is caught is a warning of the job.

To add a plant: one file, `old` a text that occurs exactly once in `file`.

```sh
python3 scripts/plants.py --list                 # every plant, its status and owner
python3 scripts/plants.py tools/q-le-as-lt       # one plant
python3 scripts/plants.py --group paths --shard 1/2
```

## Wrong answers of the server

The eight wrong answers of the review of area 6 (section 4.3) are not
mutations of a source file, so they are no descriptors here:
`scripts/lsp-wrong-answers.py` puts a proxy before the built server and runs
the six scripts that drive it (the Developer tools workflow, step "The
scripts that drive the language server fail on a server that answers
wrongly"). `symbols-empty` changes no message: the server has no
`textDocument/documentSymbol`.
