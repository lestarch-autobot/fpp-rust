# An error planted in an unrelated file

`valid.fpp` is a model of its own module that `fpp-check` accepts (with
`fw.fpp`, when the workspace has no module `Fw`). Each line of `kinds.tsv`
names an error and the text of `valid.fpp` that is replaced to make it
(name, text, replacement, separated by tabs; `\n` in the replacement is a
line end).

`fpp_lsp_server/src/unrelated_error_tests.rs` adds the file to every
workspace of its corpus and requires every answer in the other files to be
the answer with `valid.fpp`. `scripts/lsp-requests-vs-scala.py --planted`
adds it for the server only and compares with the reference, which never
sees it.

`cases.tsv` is written by `scripts/planted-errors.py` from the `fpp-check`
tests of the reference and of `tests/supplemental`: one row for each error
class in a new file and, where the reference accepts the model without the
planted lines, one in a definition that other files use.
`fpp_lsp_server/src/planted_error_tests.rs` applies them. `written/` holds
the models written for the classes of which no model of the tests has such a
twin (one directory for each class: the generator refuses a model there that
gives no row in a used definition). The classes left without one are the
`cannot open file` errors of a command line (reason `command line` in
`cases.tsv`); `docs/lsp-navigation.md` has the counts.
