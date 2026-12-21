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
