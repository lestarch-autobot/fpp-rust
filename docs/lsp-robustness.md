# Robustness contract of the language server and the Python bindings

This is what `fpp_lsp_server` and the Python package `fpp` guarantee on any
file, text or request, and where each guarantee stops. The guarantees of the
server are enforced around the analysis, by a process that does not run it,
so they hold whatever the analysis of a model costs. The Python package runs
the analysis in the calling process; what it guarantees there is narrower and
is stated under "Python bindings".

Known limits, each explained below:

- The memory limit of the worker is a limit of the system on Linux only. On
  macOS the supervisor measures the worker, and the worker can pass the
  limit between two measurements.
- A Python call without `timeout=` is not bounded in time or memory.
- Four methods of the analysis that the Python package forwards cost
  exponential time or memory on a type or value that is shared
  ("Open", at the end).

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
| 8 | A message with an `id` that is not a request, a notification or a response (an `id` that is `null`, a fraction, an object, an array, a boolean or out of range; no `method`) is answered `-32600` with the `id` `null` | |
| 9 | Before the `initialized` of the client, only `initialize` and `shutdown` are served; other requests are `-32002`, and what is said of documents is kept for later | |
| 10 | The memory of the supervisor is bounded, whatever the client and the worker do | below |
| 11 | No worker outlives its supervisor, however that ends | 1 s |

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

### The supervisor obeys the contract itself

- **Its loop never waits** (rules 1 to 3). The loop that looks at the clock
  and at the memory of the worker every 50 ms reads no file, applies no edit,
  writes to no one and starts no process: a thread starts the worker (the
  system holds that thread until the worker runs its program, which a
  process stopped just then never does). Reading the memory of the worker
  asks the system and runs no program (only where the system does not
  answer, a thread runs `ps` once in 100 ms). A worker that does not start in time is one that does not
  answer in time. Threads read the client, apply its edits
  (`supervisor/documents.rs`; a `didChange` costs the length of the document
  plus the logarithm of it for each of its changes, not their product), and
  write to the client and to the worker; the
  loop hands each one message when it is ready for it.
- **Back-pressure instead of queues without end** (rule 10). What the client
  or the worker has not taken waits in a queue that knows its weight in bytes
  (`supervisor/queue.rs`), with a budget of 64 MiB:

  | Held by the supervisor | Bound | When it is reached |
  | --- | --- | --- |
  | Messages for the client | 64 MiB (128 MiB with the supervisor's own answers) | nothing more is read from the worker (then from the client) |
  | Messages for the worker | 64 MiB | nothing more is read from the client |
  | Requests the worker has not answered | 64 MiB | nothing more is read from the client |
  | Requests of the worker the client has not answered | 1,024 | the worker's request is refused |
  | Text of open documents | 128 MiB (8 times the largest file) | the document that does not fit is not analysed and has a diagnostic that says so |

  Each bound can be passed by the one message that reaches it. A message of
  the client is at most 64 MiB and 2^20 JSON values (a value costs memory
  whatever the length of its text; the text of a document is one value); a
  longer one is answered `-32600` and not read. A message of the worker is
  at most 64 MiB and is passed on as the bytes the worker wrote
  (`supervisor/wire.rs`): the supervisor reads its `id` and `method` and
  never holds it as a JSON value, which would be many times its text. A
  worker that writes a longer one, or something that is no message, is
  stopped like one that ended.
- **The clock is the worker's.** While the worker waits because the client
  does not read, its clock stands still: a client that reads slowly does not
  get its worker stopped, and a worker that is slow is stopped whether or
  not the client reads.

### Memory: a limit of the system on Linux, a measurement elsewhere

| Platform | How rule 3 is enforced | How far a worker gets past the limit |
| --- | --- | --- |
| Linux | `RLIMIT_AS` on the worker: the memory limit plus 3 GiB of address space that the worker reserves and does not use (the 1 GiB stack of the analysis, allocator arenas). An allocation beyond it fails and the worker ends at once. In addition the supervisor reads the resident memory (see below how often) and stops the worker at the limit. | Resident memory: what it allocates between two readings, and never more than 3 GiB |
| macOS | No limit of the system holds a process there (`RLIMIT_AS` is accepted and not enforced). The supervisor reads the physical footprint of the worker (`proc_pid_rusage`, through the `libproc` crate) and stops the worker at the limit. The footprint counts the memory the system has compressed; the resident memory that `ps` prints leaves it out, so a worker whose memory compresses well never reaches a limit on it. If the system does not tell the footprint, the supervisor says so on standard error and reads the resident memory with `ps` every 100 ms instead. | What it allocates between two readings; no limit of the system is behind it. The error of the refused requests says what the supervisor read when it stopped the worker ("it held 4173 MiB, more than the memory limit of 4096 MiB"); on every CI run the soak grows a worker with memory that compresses well under the default limit, requires that the memory limit is what stops it, prints that reading, and fails beyond 3 GiB over the limit. |

**How far past the limit: measured, not guaranteed.** The supervisor reads
the memory of the worker every 50 ms, and every 5 ms once the worker holds
more than half of its limit. A worker is stopped at the first reading above
the limit, so it gets past the limit by what it allocates between two
readings: the interval times its allocation rate, plus what it allocates
until the signal arrives. Nothing bounds the allocation rate, so the figures
are measurements of one fault (a worker that grows as fast as it can under
the default limit of 4096 MiB) on the CI machines, not a bound:

| Platform | Reading every 50 ms | Every 5 ms above half of the limit |
| --- | --- | --- |
| Linux x86_64 | 77 to 86 MiB over | 3 MiB over in CI (2 to 6 MiB on the development machine) |
| Linux aarch64 | 55 to 162 MiB over | 11 MiB over |
| macOS (arm64) | 300 MiB over (footprint 4396 MiB, resident 2641 MiB) | 5 MiB over |

On Linux the address-space limit is the guarantee behind the measurement; on
macOS there is none, and a machine that is too busy to run the supervisor
lets the worker grow for as long as the supervisor does not run. The `ps`
fallback is read every 100 ms and is that much coarser.

### No worker outlives the supervisor (rule 11)

| The supervisor ends by | What stops the worker |
| --- | --- |
| `exit`, the end of its input | the supervisor stops it before it leaves |
| SIGTERM, SIGHUP, SIGINT | the supervisor catches the signal, kills the worker and ends by the same signal (`parent.rs`); if it was started to ignore the signal (`nohup`) it ends all the same, with the status 128 plus the signal |
| SIGKILL, a crash | Linux: the kernel sends the worker SIGKILL (`PR_SET_PDEATHSIG`). Every platform: a thread of the worker looks every 200 ms whether its parent is still the supervisor and ends the process if not |

`Drop` of the worker handle covers none of these: it runs only when the
supervisor unwinds.

## Python bindings

`fpp.parse` and `fpp.analyze` read regular files of at most 16 MiB and refuse
a `source` larger than that (`ValueError`). A panic of the compiler is a
Python exception, and Ctrl-C interrupts the call.

| Call | Time | Memory | What is left after it is given up |
| --- | --- | --- | --- |
| `fpp.analyze(...)`, `fpp.parse(...)` | not bounded | not bounded: a failed allocation ends the interpreter | after Ctrl-C the compiler thread runs to its end |
| the same with `timeout=seconds` | `TimeoutError` at the timeout | 4 GiB in the child process on Linux (`MemoryError`); the time limit only on macOS | nothing |
| `fpp.isolated.diagnostics(...)` | `timeout=` (30 s) | `memory_limit=` (4 GiB) on Linux | nothing |

- **`timeout=` is the safe call.** The compiler first runs on the same input
  in a child process (`fpp.isolated.diagnostics`), which is killed at the
  timeout or ends at its memory limit; only an input the child has finished
  is then compiled in the calling process. Nothing is left behind, at the
  price of compiling twice. A thread cannot be stopped, so there is no way to
  give up a compilation in the calling process itself. The second compilation
  is not timed: it repeats one that ended in time. A file that changes
  between the two is the one case where it can cost more.
  Measured on the model of the F Prime Ref deployment (225 files, 540 KB,
  F Prime `83221ba82a`, Linux x86-64, median of 10): `fpp.analyze` takes
  0.17 s, with `timeout=` 0.37 s. The difference is the second compilation
  and the start of a Python process that imports the package.
- **`fpp.isolated.diagnostics`** returns the rendered diagnostics only; the
  syntax tree and the model cannot cross the process boundary. Its arguments
  are checked in the calling process, as those of `fpp.analyze` are:
  `TypeError` or `ValueError`, before any process starts.
- **`repr` and `str`** of every object of the package are at most 4 KiB and
  end in `...` when cut (`fpp_python/src/text.rs`). The formatting stops at
  the cut, so a value that is shared (a struct of two members of one type,
  thirty levels deep, is 2^30 values of text) costs what is shown. A value
  of more than 4,096 values, or with an integer of more than 4,096 digits,
  is `...` without being walked or formatted.
- **Allocation failure.** Rust ends the process when an allocation fails,
  and a library cannot turn that into `MemoryError`. So the guarantee is by
  construction: no text is built without a bound, and input whose cost is
  not known goes through `timeout=`, where the process that fails is the
  child and the caller gets `MemoryError`.

## Tests

- `fpp_lsp_server/tests/supervisor_states.rs`: the supervisor as a state
  machine. Every kind of client message (14) in every state of the session
  (before `initialize`, before `initialized`, serving, after a restart,
  without a worker, shutting down) with every way a worker ends (none, hang,
  grow, panic, exit, killed, stopped): each request has exactly one answer
  in time, nothing but `initialize` reaches a worker before `initialized`,
  and no process is left. And every signal that ends the supervisor, with a
  worker that is idle, hangs or grows.
- `fpp_lsp_server/tests/robustness.rs`: each rule on the inputs of the fifth
  external review (FIFO, `/dev/zero`, inverted ranges, choice chain, nested
  structure types) and on injected faults (`--fault-injection` and the
  request `$/fpp/fault`: hang, grow, panic, exit).
- `fpp_python/tests/test_robustness.py`: the same for the bindings, the
  bounded texts, the timeout that leaves no thread, and the arguments of
  `fpp.isolated.diagnostics`.
- `scripts/robustness-soak.py` (CI job `Developer tools`, three platforms):
  the generators of the fifth and sixth review (`robustness_shapes.py`) at
  several sizes through the server and through Python, where the result is
  walked attribute by attribute; special files in every position a file name
  can take; the faults; the signals; 60 s of random incremental edits; and
  the documented default limits (30 s, 5 s, 4 GiB) on a server that is given
  none. It reads the memory of the supervisor and of the workers and counts
  the processes every 50 ms, and fails on a supervisor above 384 MiB, a
  worker above its bound, a process left behind, or a supervisor that grows
  during the edits.
- `scripts/robustness-soak.py --self-test` (same job): the soak is run on a
  server with a planted leak, a planted hang of the supervisor, a planted
  orphan and a planted crash, and must fail on each for that reason.
- `scripts/lsp-lifecycle-fuzz.py`: random ranges, inverted ones included, on
  every request that takes a range.

## Methods of the analysis in Python

The methods of `fpp_analysis` that the Python package forwards visit a
shared type or value once per use: on a struct diamond thirty levels deep
that is 2^30 visits, minutes or all memory. The bindings therefore refuse
(`ValueError`) what is too large instead of calling the method
(`fpp_python/src/text.rs`):

| Rule | Bound | Applies to |
| --- | --- | --- |
| `within_reach` | 65,536 parts of the type or value the method is called on | all 35 methods of `Type` (23) and `Value` (12) |
| `argument_within_reach` | the same, for each type or value that is passed | the 14 methods that take one: 11 of those 35, `type_scala_hash`, and two of `StateMachineAnalysis` |
| `within_reach_as_text` | 65,536 bytes | `StringValue.value`: the analysis keeps the result of `c = b + b` as its operands, so a string of a gigabyte costs nothing until its text is asked for; `repr()` and `str()` show `...` for a string of more than 4 KiB |
| `within_reach_as_list` | 65,536 elements | `AnonArrayValue.elements`: the default of `array A = [2147483647] U8` is one element and a size, and its list is not |
| `bounded` | 4 KiB | the text of `TypeConversionError`, `SerializedSizeError`, `MathError` (their `Debug` form repeats shared types) |

A part is a value or a type, counted as a tree, a byte of an integer
(arithmetic costs the product of the lengths), or a byte of a string (a
method that reads its text writes all of it out). The count stops at the bound.
The methods recurse once per level of nesting, and the thread of the
interpreter has a stack of 8 MiB or less (`common_type` on structs nested
4,000 deep ended it with a segmentation fault). A method on a type or value
of more than 64 parts, and every method that takes a type or value, therefore
runs on a stack of its own (`with_stack`): 8 KiB per part, at most 512 MiB
of address space, which is memory only where it is used.
The other 221 forwarded methods are accessors of the parts of an array
value, a struct type or an enumeration constant (8), and methods of the
entities of the model (components, topologies, state machines, ports),
which read what the compiler has already built. The list of all 256 is the
declaration file `fpp_python/src/sem/defs.rs`.

The bound is on memory. The time of a call below it is what the analysis
takes: `Value.convert` on a struct nested 5,000 deep (5,000 parts) takes
2.5 s. The Python soak calls every attribute of every object it reaches,
and every method that takes a type or value on pairs of them for 10 s.

## Open

The cost in `fpp_analysis` itself: sharing the visits
there would let the bound go.
