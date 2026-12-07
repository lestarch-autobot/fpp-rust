# Robustness contract of the language server and the Python bindings

No file, text or request makes `fpp_lsp_server` hang, grow without bound or
exit. This holds whatever the analysis of a model costs: the contract is
enforced around the analysis, not by it.

## The contract

| # | Rule | Bound (default) |
| --- | --- | --- |
| 1 | Every request has a response: a result or an error | 30 s (`FPP_LSP_TIME_LIMIT_MS`) |
| 2 | An edit or `shutdown` ends an analysis that is under way | 5 s (`FPP_LSP_EDIT_LIMIT_MS`) |
| 3 | The memory of the analysis is bounded | 4 GiB (`FPP_LSP_MEMORY_LIMIT_MB`) |
| 4 | A panic is an LSP error (`-32603`), never the end of the server | |
| 5 | Only regular files are read, and at most 16 MiB of each | `fpp_fs::MAX_FILE_BYTES` |
| 6 | A document over 16 MiB is not analysed; it has one diagnostic that says so | |
| 7 | A parameter that is not valid (a range that ends before it starts) is `-32602` | |

## How it is enforced

`fpp_lsp_server` is two processes of the same executable.

- **Supervisor** (`fpp_lsp_server/src/supervisor.rs`): the process the editor
  talks to. It reads no file and parses no model. It keeps the text of the
  open documents, passes messages on, and watches the worker.
- **Worker** (`fpp_lsp_server --worker`): the language server proper. Each
  handler runs inside a panic boundary (`dispatcher::contained`), and all
  files are read through `fpp_fs::read_text`.

The supervisor stops the worker when it is silent with a request open for
longer than rule 1, when it has not caught up with an edit or a `shutdown`
within rule 2, when its memory passes rule 3, or when it exits. It then

1. answers each open request: `ContentModified` (`-32801`) after an edit,
   `RequestFailed` (`-32803`) otherwise, success for `shutdown`; a request
   that was made after the last edit is asked again of the new worker;
2. clears the diagnostics the stopped worker published;
3. starts a new worker and replays `initialize` and the open documents.
   After a stop for time, memory or an exit the new worker does no semantic
   analysis until the next edit (syntax services stay), and the editor is
   told why in a `window/showMessage`.

A thread instead of a process would not do: a thread cannot be stopped from
outside, and a failed allocation ends the whole process.

## Python bindings

`fpp.parse` and `fpp.analyze` read regular files of at most 16 MiB and refuse
a `source` larger than that (`ValueError`). The compiler runs on a thread of
its own with the GIL released: Ctrl-C interrupts the call, `timeout=seconds`
raises `TimeoutError`, and a panic is a Python exception. The thread itself
cannot be stopped: after a timeout or an interrupt it runs to its end in the
background. So a call that was given up still costs processor time and
memory until its thread ends, and a failed allocation there ends the
interpreter.

For a model that is not trusted, `fpp.isolated.diagnostics` runs the same
call in a child process with a memory limit (`RLIMIT_AS`, enforced on Linux)
and kills it at the time limit: `TimeoutError` or `MemoryError`, nothing left
behind. Only the rendered diagnostics come back; the syntax tree and the model
cannot cross the process boundary, so the pattern is to ask there first and
call `fpp.analyze` when the answer came in time.

## Tests

- `fpp_lsp_server/tests/robustness.rs`: each rule on the inputs of the fifth
  external review (FIFO, `/dev/zero`, inverted ranges, choice chain, nested
  structure types) and on injected faults (`--fault-injection` and the
  request `$/fpp/fault`: hang, grow, panic, exit).
- `fpp_python/tests/test_robustness.py`: the same for the bindings.
- `scripts/robustness-soak.py` (CI, three platforms): every shape of
  `scripts/robustness_shapes.py` (the reviewer's generator) at three sizes,
  special files in every position a file name can take, and the faults,
  under `ulimit -v` and small limits.
- `scripts/lsp-lifecycle-fuzz.py`: random ranges, inverted ones included, on
  every request that takes a range.
