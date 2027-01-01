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

The supervisor stops the worker when it has not caught up with an edit or a
`shutdown` within rule 2, when its memory passes rule 3, when it exits, or
when it is over the time of rule 1 in `initialize` or in the handler of a
request. It then

1. answers each open request: `ContentModified` (`-32801`) after an edit,
   `RequestFailed` (`-32803`) otherwise, success for `shutdown`; a request
   that was made after the last edit is asked again of the new worker;
2. clears the diagnostics the stopped worker published;
3. starts a new worker and replays `initialize` and the open documents.
   After a stop for memory or an exit the new worker does no semantic
   analysis until the next edit (syntax services stay), and the editor is
   told why in a `window/showMessage`. A stop for time or for an edit does
   not turn the analysis off.

### The diagnostics are a function of the text

A request that is over the time of rule 1 **while the worker is in a task**
(reading the project, parsing, the analysis; the worker says when it enters
and leaves one, `$/fpp/working`) fails: the supervisor answers it
`RequestFailed`. The worker is not stopped, nothing it published is
cleared, and the analysis stays on. What waited for the task has its time
anew when the task ends. The analysis of a text is ended only by counted
work (`WORK_AFTER_FIRST_ERROR`, `fpp_lsp_server/src/diagnostics.rs`), by
counted memory (rule 3), or by a change of the text.
`fpp_lsp_server/tests/error_budget.rs` slows the analysis to many times the
limit with a request waiting and requires the diagnostics of the unslowed
server, the same worker and no message.

The diagnostics of a document are kept up to a count (`DIAGNOSTICS_LIMIT`,
10,000, in `fpp_core/src/stack.rs` next to the other bounds of the
developer tools; `fpp-query` uses the same constant): the first 10,000 in the
order they are reported, then one that says that the rest is not shown.
The refusal of a file that is nested too deep is never among those left
out. `fpp-query` prints up to the same count (`fpp_query/src/diag.rs`). A
16 MiB file of stray characters has 3 million diagnostics;
`fpp_query/tests/long_lines.rs` tests one below the count, at it, one
above and three times it. The server does not reach the count since it
publishes one syntax error of a file and one error of the analysis
(`lsp-navigation.md`): `fpp_lsp_server/tests/line_ends.rs` requires the
one diagnostic for the same four numbers of errors, and the count stays
as the bound of the list.

A document that is opened with the text that was read from disk, and that
includes no file, is not parsed and analyzed again
(`unit_is_current`, `fpp_lsp_server/src/analysis.rs`): the server no longer
holds two analyses of it while it opens. While an analysis runs, the one it
replaces is released first.

The clocks that remain between a text and what is published for it:

| Clock | What it does | Why the content does not depend on it |
| --- | --- | --- |
| Edit limit (rule 2), after an edit or `shutdown`, for what was asked before it and for the task the worker was in (whether or not a request waits) | stops the worker, clears its diagnostics, starts one on the new text | the diagnostics cleared are those of the text before the edit; the new worker analyses the new text to the end. It does not turn the analysis off |
| Time limit (rule 1) in `initialize` | stops the worker and starts another | no document is read yet and nothing is published |
| Time limit (rule 1) in the handler of a request, outside every task | stops the worker, clears its diagnostics, starts another, which analyses the same text | a handler computes an answer, no diagnostics; the new worker publishes those of the same text again. The diagnostics are absent in between. It does not turn the analysis off |
| Debounce of 150 ms before the analysis (`ANALYSIS_DEBOUNCE`) | delays the analysis | when, not what |
| Grace for `shutdown` and `exit` | ends the session | the client asked for the end |
| A client that reads nothing for the edit limit (`Stalled`) | decides what is said to the client and when a session that is ending gives up on it (`supervisor/state.rs`) | it selects no diagnostics; what is published is the latest of the worker for each document |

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
- **One rule for the memory of the supervisor: the allocator counts it.**
  The queues above weigh what they were written to weigh, and six reviews
  each found a part that was not weighed (the URI, the `languageId`, the
  table of open requests, the overhead of a small message). So the bound is
  no longer the sum of the weights: the allocator of the process
  (`fpp_lsp_server/src/memory.rs`) counts every byte the supervisor has
  allocated, whatever holds it, and the loop reads that count in one place
  on every turn. At 768 MiB the flow is held: nothing more is taken from
  the worker or asked of it, and requests of the client are refused. The
  hold is not a cap: the client is always read, and a refusal to a client
  that does not read waits in the queue. The cap is the end of the
  session, at 1 GiB counted, or before, when 256 MiB of the supervisor's
  own answers wait for the client. On top comes only what the two reading
  threads are reading, one message each of at most 64 MiB. Measured (Linux
  x86_64, release build): 1.56 million requests for semantic tokens in
  22 s that are never read end the session by the queue with 836 MiB
  counted and a resident set of 783 MiB; the ninth review saw 785 MiB
  resident and read it against the 768 MiB of the hold.
  `fpp_lsp_server/tests/unread_flood.rs` runs that flood and holds the
  count and the resident set to the cap. Not counted: allocator
  fragmentation and the stacks of the threads. Two lengths are bounded
  before anything is kept: the URI of a document (12,352 bytes, a path of
  4096 bytes with every byte percent-encoded; a longer one is not opened,
  which the server says on its standard error, and the worker is not told
  of the document) and its `languageId` (256 bytes are kept). What is kept
  per open document beyond its text (the URI, the `languageId`, the
  tables) is charged, 64 MiB in all; a document beyond that is not opened. The soak attacks the bound
  with many small messages, few huge ones and messages that are all
  metadata (long URIs, long `languageId`, many open requests), with a
  client that reads and one that does not, and fails on a supervisor whose
  allocator counted more than 384 MiB at any time (exact: the supervisor
  says the most it counted when it ends, under `--fault-injection`) or
  whose resident memory is seen above 384 MiB on Linux and above 460 MiB
  on macOS (the macOS figure, from the runs below). For
  four of the shapes (few huge messages, huge documents, long
  `languageId`, long URIs) the soak also sends ten times the messages and
  fails if the resident memory, at the end or at its highest, is more than
  64 MiB above what it is after one time: memory that grows with the
  traffic is a leak, counted or not.
- **macOS: freed memory goes back to the system.** The allocator of macOS
  keeps freed blocks of megabytes in a cache; they stay written and are
  part of the physical footprint. A supervisor that had passed 64 MiB
  messages on held at most 224 MiB by its own count and 1693 MiB resident
  (`vmmap`: 312 to 480 MiB of `MALLOC_LARGE (empty)`, dirty, in 14 to 21
  regions after one time the messages; stacks 208 KiB, nothing swapped,
  nothing mapped by a dependency), and that grew with the traffic (659 MiB
  after one time, 1299 to 1669 MiB after ten). The allocator reads
  `MallocLargeCache` when a process starts, so on macOS the server starts
  itself once more with `MallocLargeCache=0` (`memory::give_freed_memory_back`;
  same process, same streams; a client that sets the variable is left its
  value), and its workers inherit it. Measured in CI with that, over 14
  runs of the soak on the macOS runner: the first two read 338 and 364 MiB
  resident at most (297 and 331 MiB counted), the twelve that followed
  332, 338, 341, 358, 359, 361, 362, 363, 365, 369, 380 and 381 MiB (290
  to 337 MiB counted): 332 to 381 MiB, median 362. The four shapes end at
  10 to 131 MiB after one and after ten times the messages. (Linux:
  269 MiB on aarch64 and 295 MiB on x86_64, 224 MiB counted.) The bounds
  that the soak enforces: 384 MiB counted on every platform; resident
  384 MiB on Linux and 460 MiB on macOS, which is the highest of the 14
  runs and about 20% more (two of them were within 4 MiB of 384); 64 MiB
  of growth at ten times the messages on every platform. The highest
  figure after one time is that of ten sessions, since it is one of
  readings every 50 ms and the long session is read ten times as often:
  against one short session it was 67 MiB higher once in six runs (34 MiB
  where the others read 58 to 90), with nothing that grew.
- **What the restart changes, and what tells that it works.** Nothing but
  the variable: `scripts/lsp-restart.py` (CI, three platforms, and on the
  entry point of the installed wheel) checks that the server keeps its
  process identifier, streams, arguments and exit status and is ended by a
  signal as before, started by absolute or relative path, through a
  symbolic link, by name from `PATH` and by Node as the VS Code extension
  starts it; that on macOS the supervisor and its worker have the
  variable; that a client's own value is kept; and that the compiler
  tools, which never name the variable, do not get it. The variable is its
  own guard, so the server starts itself once; a start that fails leaves
  the server running as it was. A server that runs without the value 0
  says so in one line on standard error (`fpp_lsp_server: running without
  MallocLargeCache=0: ...`): when the client set another value, and when
  it could not start itself again. With `RUST_BACKTRACE` set the server
  also starts itself again without that variable; it does so first and
  adds the value 0 to that start, so it starts once and says the line
  once (`scripts/lsp-restart.py` runs with the variable set, without
  `MallocLargeCache` and with 0 and 1). The second is checked end to end on
  the macOS runner by `scripts/lsp-restart.py`, which starts the server
  suspended and removes its program before it runs: the server stays the
  process it was, says the line, answers `initialize` (with an error,
  since it cannot start a worker without its program either) and ends on
  `exit`. A program that was replaced meanwhile is the one that is
  started. The server cannot ask the allocator whether the setting took
  effect without `unsafe`, so it does not check: **the soak is the
  detector.** `MallocLargeCache` is not an interface that Apple documents;
  on a macOS that ignores it the resident bound and the growth rule fail
  on the macOS runner, and until then nothing in the product says so. The
  consequence for a user is in `docs/developer-tools.md`.
- **The clock is the worker's.** While the worker waits because the client
  does not read, its clock stands still: a client that reads slowly does not
  get its worker stopped, and a worker that is slow is stopped whether or
  not the client reads.

### Memory: counted by the allocator of the worker, on every platform

**First line, every platform: the allocator.** The worker process counts
every byte its allocator hands out (the `cap` crate around the system
allocator, `fpp_lsp_server/src/memory.rs`; no `unsafe` in this crate). The
allocation that would take the count beyond the memory limit is refused, and
a process whose allocation is refused ends at once. The worker therefore
never holds more allocated memory than its limit, however fast it allocates
and however late the supervisor gets its turn (a worker fills about 6 GiB
per second; on a starved macOS runner the supervisor once looked 0.4 s
late). The supervisor reads "memory allocation of N bytes failed" on the
standard error of the worker (it never reaches the client), answers the
open requests with "the worker was stopped: it reached the memory limit of
N MiB" and starts one new worker, as after any other end
(`a_worker_at_its_memory_limit_ends_cleanly`, on Linux and macOS).

The allocator is in the `fpp_lsp_server` binary only. The compiler tools
(`fpp-*`), the other developer tools and the Python package do not depend
on `cap` (`cargo tree -i cap` names `fpp_lsp_server` alone) and keep the
system allocator.

**What the count leaves out.**

| Not counted | Bound on it |
| --- | --- |
| Fragmentation and bookkeeping of the system allocator (memory it has from the system and has not handed out) | none from the count; Linux: the second line |
| Stacks of the threads | their sizes: the analysis runs on a stack of 1 GiB of which it touches what it needs (`fpp_core::stack`), the other threads have the default of the platform |
| Memory mapped outside the allocator (the program and its libraries, mappings of the system) | fixed by the program; the server maps no file |

**Second line, Linux only.** `RLIMIT_AS` on the worker: the memory limit
plus 3 GiB of address space that the worker reserves and does not use (the
stack of the analysis, allocator arenas). It bounds what the count leaves
out. In addition the supervisor reads the resident memory of the worker
(`VmRSS`, every 50 ms) and stops a worker above the limit ("it held N MiB,
more than the memory limit of M MiB"). macOS has no second line: it accepts
`RLIMIT_AS` and does not enforce it, and the supervisor reads nothing there
(reading the footprint of another process needs `libproc`, which is
`unsafe` or generated by `bindgen`; both were removed).

**Measured gap between the count and the resident memory** (the planted
fault that grows as fast as it can, default limit of 4096 MiB; the soak
prints it on every CI run, these are single measurements and no bound):

| Platform | At the refusal |
| --- | --- |
| Linux x86_64 | resident 4121 MiB, 25 MiB above the count (3 of 3 runs on the development machine): the program, the stacks touched and the allocator's bookkeeping. The supervisor's reading of the resident memory is what stops this worker there, since resident memory passes the limit just before the count does. |
| Linux aarch64 | resident 4119 MiB, 23 MiB above the count (one CI run) |
| macOS (arm64) | resident memory is far below the count when the memory compresses (measured before the allocator: footprint 4396 MiB, resident 2641 MiB; with it, one CI run: 2765 MiB resident at a count of 4096 MiB); the soak prints what it sees |

### Counted work: two budgets of the analysis, no clock

The analysis of the worker has two bounds on work that it counts itself.
Both count things of the model, never time, so the diagnostics of a model
are the same on every machine. Both use the number
`WORK_AFTER_FIRST_ERROR` = 1,000,000 (`fpp_lsp_server/src/diagnostics.rs`).

| Budget | Counts | Starts | When it is spent |
| --- | --- | --- | --- |
| Work after the first error (`Analysis::spend`, `stop_after_error`) | resolved members of topologies and interfaces (instances, connections, ports, definitions) | at the first error | the analysis ends; the errors found so far are shown (`tests/error_budget.rs`) |
| Hash work (`Analysis::bound_hash_work`, `spend_on_hash`) | elements of arrays filled with one element that are hashed, 1,024 per unit (`HASHED_ELEMENTS_PER_UNIT`) | at the start of the analysis | two or more unmatched connections at a matched port are not ordered: one error at the port matching says how many there are and that `fpp-check` names the first (`SemanticError::MissingConnectionsNotOrdered`) |

They are two counters because they bound different things at different
times. The first bounds what the editor does beyond `fpp-check`, which
stops at its first error; before that error it counts nothing. The hashing
orders the instances at a matched port to find which unmatched connection
is the first error, so it comes before the first error, where the first
budget does not apply; and `fpp-check` does this work too. One counter for
both would make the errors shown after the first depend on how much was
hashed before it. The compiler tools, `fpp-diagram` and the Python
bindings set neither bound (`docs/MODEL-SIZES.md`).

### No worker outlives the supervisor (rule 11)

| The supervisor ends by | What stops the worker |
| --- | --- |
| `exit`, the end of its input | the supervisor stops it before it leaves |
| SIGTERM, SIGHUP, SIGINT | the supervisor catches the signal, kills the worker and ends by the same signal (`parent.rs`); if it was started to ignore the signal (`nohup`) it ends all the same on Linux, with the status 128 plus the signal (the kernel keeps the signal for the thread that waits for it); macOS drops an ignored signal, so there the supervisor and its worker go on, as `nohup` asks (both measured in CI: `scripts/lsp-restart.py` prints which). Tested with SIGHUP and with SIGINT ignored (`no_worker_outlives_a_supervisor_that_ignores_the_signal`), and the tests pass under `nohup` and as a background job of a shell without job control (SIGINT ignored): a server that inherits the ignored signal from the tests is held to the same rule (`no_worker_outlives_the_supervisor`), and the scripts (`lsp-restart.py`, `robustness-soak.py`) start their servers with the default disposition |
| SIGKILL, a crash | Linux: the kernel sends the worker SIGKILL (`PR_SET_PDEATHSIG`). Every platform: a thread of the worker looks every 200 ms whether its parent is still the supervisor and ends the process if not |

A worker in which the program does not run yet is a case of its own on
Linux: the system makes the process first, and the thread that starts it
waits until the program runs. Stopped just then (`SIGSTOP`), the process
is not yet the supervisor's worker and has not yet asked to end with its
parent. A supervisor that gives such a worker up, or ends by its input or
by a signal it catches, ends the children of that thread
(`/proc/self/task/<thread>/children`, `supervisor/worker.rs`
`end_starting`; `tests/worker_start.rs`). Not covered: SIGKILL of the
supervisor at that moment. The process stays, stopped, until it is
continued; it then finds its parent gone and ends.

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
  orphan, a planted crash, an answer sent twice and an answer dropped
  (`FPP_LSP_FAULT_PLANT`, read only with `--fault-injection`), and must fail
  on each for that reason. The soak counts the answers of every request id:
  none twice, none missing, none to an id it did not use.
- `scripts/lsp-lifecycle-fuzz.py`: random ranges, inverted ones included, on
  every request that takes a range; `--self-test` plants the same six
  faults. `supervisor_states.rs` has them too (`planted_faults_are_found`).
- `scripts/lsp-attacks.py` (same job, three platforms): the attacks below.
- `scripts/ci-watchdog.py`: the `Test` step of CI runs under it. It looks at
  the machine every 2 s, keeps the looks as an artifact, and ends the tests
  with the process table when memory is nearly gone, when more than 120
  servers run, or after 20 minutes.
- `scripts/test-each.py`: under the watchdog, every test of the workspace
  runs in a process group of its own. The job log has `start` and `end`
  lines with the peak memory of each test, so the tests that started and
  did not end are those that ran when a runner was lost. A test whose
  processes hold more than 3 GiB together (looked at every 0.25 s), or that
  runs for more than 10 minutes, is ended and fails by name. This is the
  memory bound of the tests on macOS, where `RLIMIT_AS` is not enforced.

### Time in the tests

No test of this unit says that a computation is fast enough by a bound in
seconds; a loaded runner failed one (`many_changes_take_linear_time`, 20 s).
What a test may do with a clock:

- **Compare two sizes.** The tests of how a time grows
  (`fpp_core/tests/support/growth.rs`) take the least of three runs at one
  size and at ten times it and fail above 40 times the time: the changes of
  a document, the long sum of the formatter, the long chains of the lossless
  parser and of the server, the nested modules of the Python binding. The
  refused import chain of `fpp-diagram`, the hash of a filled array in the
  sweep of the server and in `test_model_sizes.py` are compared with the
  same input at its small size. `fpp_lsp_parser/tests/speed.rs` compares
  the parser with the lexer and the lexer with a scan of the bytes.
- **Bound processor time where the work without the guard is thousands of
  times the work with it** (`test_robustness.py`, `test_semantics_types.py`:
  2^30 members, 2^100 steps, five million digits). Processor time is not
  lengthened by a loaded machine.
- **Test a limit of time of the product**, which is a time on the wall by
  its nature: the limits of the supervisor (`robustness.rs`,
  `supervisor_states.rs`, `worker_start.rs`, `error_budget.rs`, which
  asserts that the slowed server took at least a time), the `timeout` of
  the Python calls (`test_timeout_gives_the_call_up`,
  `test_isolated_call_ends_at_the_time_limit`). Their bounds are many times
  the limit under test.
- **End a test that hangs**: the waits of the test clients
  (`tests/support/mod.rs`), the 30 minutes of `unread_flood.rs`, the stated
  45 minutes of the sweeps.

Not of this unit and not changed: five tests of
`fpp_analysis/tests/semantics.rs` bound an analysis at 30 s.

### Attacks of the seventh review's "Not done" list

Measured on the development machine (Linux x86_64, 8 processors) at the
commit that added this section; CI prints its own figures on each platform.

| Attack | Result |
| --- | --- |
| 3,000 workers ended one after the other (`lsp-attacks.py`) | each replaced and serving in 3 ms; supervisor 6 file descriptors, 8 threads, 5 to 6 MiB after 50 and after 3,000 |
| The program of the server removed while it runs, then the worker ended | every request answered with an error ("it did not start", then "the language server keeps failing on this project"), no restart loop, `exit` ends the supervisor with status 0 |
| `RLIMIT_AS` of 64 MiB, 512 MiB, 2 GiB on server and worker (below the 3 GiB a worker reserves; its own `setrlimit` then keeps the lower limit) | hover answered, exit status 0 |
| 32 busy processes, server at `nice 19` | first hover after 1.1 s; a growing worker stopped at 516 MiB against a limit of 512 MiB (on the 4 processors of the CI runner it is the time limit of 20 s that stops it) |
| Python: `fork` (child uses the parent's model, analyses anew, with a thread of the parent compiling at the fork, with `timeout=`) | 41 of 41 children end with status 0 (`test_a_forked_child_can_use_the_package`) |
| Python: subinterpreters | an interpreter with its own GIL is refused with `ImportError` (PyO3); one that shares the GIL is served; the first interpreter is not affected (`test_a_subinterpreter_is_refused_or_served`) |
| Python: Ctrl-C | `KeyboardInterrupt` is raised within the call (`test_a_call_can_be_interrupted`); the compiler thread runs to its end, as documented |
| Compiler mode against recording mode of the parser (`fpp_lsp_parser/tests/corpus.rs`, `FPP_SYNTAX_MUTATIONS=300`) | 5,021,700 mutated files (1,065,071 accepted): the same verdict and the same first error in both modes, the tree lossless; CI runs 10 mutations per file |
| `fpp-check` on 1,000,000 levels against the reference (jar, default stack and `-Xss1g`) | a chain of 1,000,000 alias types: both accept, no output (16 s against 30 s). A struct value and parentheses nested 1,000,000 deep: fpp-rust accepts (15 s, 7 s); the reference ends with `StackOverflowError`, as it does from a few thousand levels (HISTORY.md), so there is no output to be identical to. Time and memory are those of before #123 |
| Node identifiers, `fpp-check` and `fpp-syntax` before #123 (b36ddd77) and now, on every `.fpp` file under 200 KB of the reference and of `tests/` | 17,479 files, 7.9 GiB of output: no difference in output or exit status |
| Speed of the compiler tools before #123 and now (`scripts/fprime/bench.py`, 15 runs, Ref model) | the same within the spread of the runs: `fpp-check` 131.1 against 131.6 ms, `fpp-to-cpp` 383.4 against 375.1 ms |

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

## Requests the server does not support

The server advertises a capability exactly for what it answers; every other
request of the protocol is answered with `MethodNotFound` (-32601), and the
server stays up. `fpp_lsp_server/tests/capabilities.rs` holds both tables and
tests each row against the capabilities of `initialize` and against the answer.

`textDocument/foldingRange` is supported since the port of the visualizer
work of fpp-tools: the init specifiers of an instance fold, and nothing else.

| Not supported (deliberately) | Capability, not advertised |
| --- | --- |
| `textDocument/documentSymbol` (outline) | `documentSymbolProvider` |
| `textDocument/selectionRange` | `selectionRangeProvider` |
| `workspace/symbol`, `workspaceSymbol/resolve` | `workspaceSymbolProvider` |
| `textDocument/rename`, `textDocument/prepareRename` | `renameProvider` |
| `textDocument/documentHighlight` | `documentHighlightProvider` |
| `textDocument/signatureHelp` | `signatureHelpProvider` |
| `textDocument/declaration`, `typeDefinition`, `implementation` | `declarationProvider`, `typeDefinitionProvider`, `implementationProvider` |
| `textDocument/codeLens`, `codeLens/resolve` | `codeLensProvider` |
| `codeAction/resolve`, `completionItem/resolve` | `resolveProvider` of each |
| `textDocument/documentColor`, `colorPresentation` | `colorProvider` |
| `textDocument/rangeFormatting`: the formatter lays out a whole document, and an edit of a range may not change text outside it (eleventh review, finding 9; before, the answer replaced the whole document). Format the document instead. | `documentRangeFormattingProvider` |
| `textDocument/onTypeFormatting` | `documentOnTypeFormattingProvider` |
| `textDocument/prepareCallHierarchy`, `prepareTypeHierarchy` | `callHierarchyProvider`, `typeHierarchyProvider` |
| `textDocument/linkedEditingRange`, `moniker`, `inlayHint`, `inlineValue` | the provider of each |
| `workspace/diagnostic` | `diagnosticProvider` |
| `workspace/executeCommand` | `executeCommandProvider` |
| `workspace/willRenameFiles`, `willCreateFiles`, `willDeleteFiles` | `workspace.fileOperations` |
| `workspace/didChangeWorkspaceFolders` (notification, ignored) | `workspace.workspaceFolders.changeNotifications` |

Up to the ninth review the server advertised `willRename` file operations
and changes of the workspace folders and handled neither; it advertises
neither now. The folders are those of `initialize`.

`textDocument/diagnostic` is answered for a client that pulls, and is not
advertised: the server pushes diagnostics, so that a client never reads them
in the middle of an analysis.

## One file, one URI

A file is one document to the server however the client writes its URI
(sixteenth review, finding 2: under `c%2B%2B/a.fpp` a file that the scan
had found as `c++/a.fpp` was a second file, and each of its definitions a
`redefinition of symbol`).

- **One place.** Every URI of a message of the client is replaced by the
  URI under which the server keeps the file where the server proper reads
  the message (`uri::Names::real_message`), and written back in the
  spelling of the client where a message leaves
  (`uri::Names::client_message`). The members are those of type `Uri` of
  the protocol types, not a list of names: `uri`, every `...Uri`,
  `target` of a document link, `href`, `document`, and the keys of
  `changes` and `relatedDocuments`
  (`uri::tests::every_uri_member_of_the_protocol` reads the fields from
  the source of `lsp-types` and from `lsp_ext.rs`; Unit F review, area 2
  F-D: `DocumentLink.target` went out as the real path). Nothing between
  the two places compares two spellings. Up to the Unit F review the
  transport rewrote every URI to one form first, so the spelling of the
  client was lost before it could be kept (area 2 F-O).
- **The form of the server.** For a `file:` URI: the real path (below),
  the characters of a path of RFC 3986 (`A-Z a-z 0-9 - . _ ~ ! $ & ' ( ) *
  + , ; = : @ /`) as they are and every other byte as `%XX` with
  upper-case hex, the scheme `file`, no authority. A URI of another
  scheme is kept as received.
- **The file system is asked: a document is the file of its real path**
  (seventeenth review, finding 2: a project opened through a link to it
  lost the framework, because the `../../` paths of the `locs.fpp` of its
  build cache were joined as text to the name of the link, and reported
  `symbol Sched is not defined`; a file opened through a link while the
  scan had found it under its target was a second file with
  `redefinition of symbol`). The rule, in the two places where a name of
  a file enters:
  - *A URI of the client* (`uri::Paths::real`): the path is decoded and
    replaced by the path the system resolves it to: links followed, `..`
    after a link is the directory above the target of the link (macOS
    run of the Unit F review, M5; it was removed as text before, which
    names another file), and each name as its directory stores it. Of a
    path that does not exist the longest part that exists is resolved
    and the rest kept, in the spelling the server knew it by where the
    directory folds names.
  - *A path read from disk* (the scan of the workspace, `.fpp-lsp`,
    `locs.fpp` and its location specifiers, `include`;
    `uri::Paths::real_path`). A relative specifier is joined to the
    directory of the file that holds it, its `.` and `..` are removed as
    text (as the reference does with `Path.normalize`: `lnk/../x.fpp` is
    `x.fpp` beside the specifier), and the result is resolved. The
    directory is the real one where the file is reached through a linked
    directory (the server is right there and `fpp-check` given the link
    fails), and the directory of the link first where the file itself is
    a link, as `fpp-check` given the link joins it (Unit F review, area 2
    F-L; `a_linked_file_includes_as_fpp_check`, the layout
    `inputs/linked-file` of that review, on which the reference exits
    with 0). A link to a file is known once a path through it was
    resolved (the scan, a location, a document).
- **The client is answered in its own spelling** (`uri::client_message`,
  where a message is written): a document that is or was open is named
  by the URI the client opened it by, byte for byte (escapes in either
  case, `file://localhost/`, `file:/`, `//`, `.` and `..` segments:
  `a_uri_is_answered_as_the_client_wrote_it`; area 2 F-O, macOS M6), and
  keeps that name after `didClose` until a name of it is another file,
  so a document closed and opened again by another name gets no list
  under a name the client did not open
  (`a_document_opened_again_by_another_name`; macOS M2); a file below a folder of the
  workspace by the name of the folder as the client gave it and the path
  below it. The keys of `changes` of a workspace edit are URIs and are
  written the same way. The text of a diagnostic names a file by its path
  below the folder as the client names it too, as `fpp-check` names the
  path it is given and not the real one (`Paths::path_in_a_message`,
  `a_message_names_a_file_below_the_folder_of_the_client`). Limit: a
  URI with the bytes of UTF-8 written out (`é` for `%C3%A9`) is no URI
  (RFC 3986): a request that names a document by one is answered with
  the error `-32602`, a `didOpen` with one opens nothing, and the file
  is named with the escapes in what the server sends
  (`a_uri_with_bytes_of_utf8_is_no_uri`; macOS run of the close-out, one
  of seven forms). A document that is opened by another name than
  the client knew it by (the scan found it below the linked folder, the
  client opens it by its real path) takes its diagnostics along: nothing
  is published under the earlier name and they are published under the
  new one, also when the text opened is the text of the file and nothing
  is analyzed again (`uri::take_renamed`). An empty list is sent only
  for a URI that has a list in the editor (`GlobalState::send` keeps
  the URIs it sent a list that is not empty for): a file that the scan
  found by one name and the client opens by another gets no message
  under the name the client did not open. Remaining:
  - A file that was never opened and is not below a folder of the
    workspace (the framework, for a project opened alone) is named by its
    real path.
  - A file that the client has open under two names at once is one
    document: the text of the later `didOpen` is its text, and it is
    named by the later name.
  - A message text names a file by the path its specifier wrote
    (`cannot open file`), otherwise by its real path.
- **A located file that does not exist is said.** `fpp-check` accepts a
  location specifier for a file that is not there while the symbol is not
  used; the server reads the files of `locs.fpp` and puts the warning
  `cannot read the located file <path>` at the specifier.
- **Case and normalization.** On a file system that takes `A.fpp` and
  `a.fpp`, or the composed and decomposed spelling of one name, for one
  file, they are one document, named as the directory stores the name.
  The server asks the file system and folds nothing itself for a name
  that exists: on macOS the system gives the stored path (`F_GETPATH`,
  which also resolves `/.vol/<device>/<number>`;
  `a_path_of_the_volume_file_system`, macOS only); elsewhere `realpath`
  gives a name back as it was written in a directory that folds (ext4
  with `chattr +F`, measured), so each directory is asked for the entry
  (`uri::Paths::stored`). The identity is the path, per component, not
  the device and number of the file: a file that is replaced by a new
  one (how editors and git save) is the same document, and a file that
  is gone keeps the spelling it was known by, compared decomposed and in
  lower case (Unit F review, area 2 F-N; macOS M4: a file renamed to
  another spelling is named by the new one;
  `another_spelling_of_a_file_that_is_new_or_gone`). Limit: a file that
  is not open and is renamed to another spelling of its name (case or
  form only) with no event of a watched file and no
  `fpp/reloadWorkspace` keeps the old spelling in the answers, since
  nothing tells the server and the old name still opens the file; the
  event gives the new one
  (`a_file_renamed_to_another_spelling_without_an_event`). A name that was
  never on disk, below a directory that folds, is one file in every
  spelling too, under the spelling that came first, so a new server
  and one that saw the file agree
  (`a_file_that_was_never_on_disk_by_another_case`; whether a directory
  folds is asked of one of its entries, or of the directory above:
  `uri::folds_names`). The letter case and the form of Unicode are
  asked apart: a case-sensitive volume of APFS folds the form only, so
  `é.fpp` composed and decomposed are one file there and `A.fpp` and
  `a.fpp` two (`a_file_that_was_never_on_disk_by_another_case_or_form`,
  which asks the file system of its run what it folds). Where no name
  on the volume says it, macOS says the case (`pathconf`) and folds the
  form; elsewhere such a directory does not fold. The server opens a
  file to ask its path (macOS, `F_GETPATH`) only when it is a regular
  file or a directory: a FIFO or a device is asked about by name
  (`a_fifo_is_not_opened`, `a_fifo_does_not_block_the_server`). Limit:
  a name that does not exist below `/.vol/<device>/<number>` of a
  directory is kept as written. What the server
  remembers of paths belongs to the server, not to the process
  (`uri::Paths`). A hard link: two links found on disk are two files, as
  to `fpp-check`; a link that only the client names is the file found on
  disk (`a_hard_link_from_outside_the_workspace`; macOS M5).
  `the_other_names_of_a_file` (`tests/real_paths.rs`) opens a file and a
  directory in the other case, a file and a directory in the other
  normalization, `/tmp` and `/var/tmp` beside `/private/...`, and a
  `locs.fpp` in the other case: it runs on macOS, and on Linux in CI in
  a folding directory (`FPP_TEST_TREES`; eight of the ten cases, the two
  of `/private` are of macOS). **Not run**: Windows; a macOS volume
  made case-sensitive fails the test rather than pass it empty.
  **Limits.** The supervisor keeps the open documents by the URI as
  written: a client that changes or closes a document under another
  spelling than it opened it by is answered, but the text replayed to a
  restarted server is the one of the spelling it opened. An editor that
  names a linked folder by its real path (Neovim, Eglot of Emacs) shows
  the server no link: a link that is given another target is seen only
  when the editor names the folder again (a restart of its client;
  `editors/nvim/README.md`, `editors/emacs/README.md`; macOS M8).
- **Tests.** `tests/uri_forms.rs`: 19 directory names (`c++`, `a&b`,
  `a,b`, `a=b`, `a@b`, `a(b)`, `a'b`, `a!b`, `a$b`, `a;b`, a space,
  non-ASCII, brackets, `#`, `%`, `~`, `:`, `*`, plain), each opened with
  every byte encoded in upper-case hex, in lower-case hex, and with
  nothing encoded; `.` and `..` segments; `FILE:` and `localhost`; a
  linked directory; a workspace below a link. `tests/real_paths.rs`: the
  layout of F Prime with a linked project, a linked framework, a linked
  build cache, two names of one tree (`/tmp` and `/private/tmp`), a
  document opened by another name than the scan found it by, `..` after a
  link in a specifier, a located file that does not exist, the error of
  the scan and the edit of a code action under the name the document is
  opened by; and, in the
  `F Prime` workflow, the tree of nasa/fprime after `fprime-util
  generate`, opened by its real path, below a link, and through a link to
  the project alone. Each asks for no diagnostic, for a definition in the
  file the scan found, and for the diagnostics of a document under the
  name the client opened it by.
- **A name that becomes another file** (eighteenth review, findings 1 to
  3). The names of the client (folders, open documents) belong to the
  workspace of the server, not to the process. Every message of the client
  asks the file system for the folders and for the URIs it names; every
  name is resolved again at `fpp/reloadWorkspace`, at
  `workspace/didChangeWatchedFiles` and when a message shows a name that
  is another file by now; a document that is closed keeps its name until then. When a name is another file, what was
  published is taken back, the files of the old path are forgotten, and
  the workspace is read again from disk. The text of an open document
  belongs to the client. The server keeps with it whether it was the text
  of its file on disk when the client last sent it (`didOpen`,
  `didChange`) or when the file was last looked at with the same text
  (the client saved it). A document with nothing unsaved takes the text
  of the file that its name is now, read from disk, and the text of the
  client stays the one its next change applies to; one with a change that
  is not saved, and one whose name is no file now, keeps the text of the
  client and stays open
  (`a_document_with_no_file_under_a_moved_link_stays_open`;
  `a_change_that_is_not_saved_is_kept`: after a reload, after events,
  after an event for the link and after a request only;
  `a_change_is_of_the_text_of_the_client`). The same rule holds where
  **a directory is put in the place of another under the same path** (a
  rename; no link, no name with another real path): the server keeps the
  device and file number of the directories of the folders and of the
  open documents and sees another one at any message; a file replaced
  alone is seen at the next reload or event of a watched file. Where
  there are no such numbers (Windows) a replaced directory is seen at
  the next reload or event only. Nine `replaced_then_*` tests against a
  fresh server; without the numbers `replaced_then_a_request_only`
  fails, and without the rule at a reload and an event those two fail
  as well; the other six pass either way (the client sends the text).
  An event of a watched file for a directory is one for every file
  below it (`an_event_for_a_directory_is_for_the_files_below`: a file
  written in place and a directory put in the place of another below
  the folder, each event kind, for the directory and for the folder; 12
  of 12 cases fail without it). `fpp/reloadWorkspace` is accepted with
  `null`, `{}` and no parameters (`a_reload_is_asked_without_parameters`);
  it was refused with `{}` (-32602), which the reload tests here sent
  and did not look at. `Client::request` of the test support now fails
  on an error answer (`Client::answer` is for a test about the error),
  and each reload case writes a file that only the reload reads: with
  the reload doing nothing, the six `*_then_reload*` tests fail. The scan follows linked
  directories, reads each real file once and ends at a directory linked
  into itself. A `Changed` event for a file that cannot be read is its
  deletion. `tests/moved_paths.rs`: a linked workspace folder whose
  target changes, then each of nine things a client may do (events,
  changes, both, reopening, a request only, a reload, and their pairs),
  each compared with a server started afterwards; a document closed and
  its name given to another file; a linked directory below the folder
  and one linked into itself; a changed file that is gone.
  Not claimed: a link that changes is seen at the next message of the
  client, not before; a link below a folder that changes (not the folder
  and not the path of an open document) is seen at the next reload or
  notification of changed files; `didSave` reads nothing from disk.

## State, not history

Which files have a translation unit in the analysis, with which text, and
which diagnostics are published follow from the state: the files that the
project names (the locations file, or the scan) as they are on disk, and
the documents that are open with the text of the client. They do not
follow from the messages that led there. One pass, `reconcile`
(`fpp_lsp_server/src/analysis.rs`), runs after every update of a file and
after every read of the project, and makes it so:

- the diagnostics of a parse are held by the unit of that parse, and go
  when the unit is replaced or removed: a text that was replaced before it
  was analyzed leaves nothing;
- every open document has a unit with the text of the client, unless a
  unit includes it (then that unit is read with the text of the client);
  this holds for a document whose file is not on disk, was deleted, or is
  no longer named by the project, and after a reload;
- every unit is of a file that the project names or of an open document;
  any other is removed and what was published for it is taken back (a
  document beside the project that is closed);
- a unit is read again when the text of its file or of a file that it
  asked for (an `include`, found or not) is another one.

`didOpen` always publishes the diagnostics of the document as they are, so
a client that drops them when it closes a document (Neovim, Eglot) has
them again.

An event of `workspace/didChangeWatchedFiles` is a hint that a file is to
be looked at. Its type is not read: what happens follows from whether the
file is there now, whether the project or a unit names it, and whether its
text is another one. `Changed` for a new file, `Created` for a deleted
one and a number that is no type do what the right type does.

The test is `fpp_lsp_server/tests/state_matrix.rs`. Its oracle is a server
started on the files as they are at the end with the same documents open:
the diagnostics and the hover and definition at six places are equal. It
has one named case for each finding, with the workspace scanned and with a
locations file, and 60 sequences of up to 14 events drawn from a seed
(open, change, close, write and delete with a right, a wrong or no event,
reload, another configuration). With the server of before this pass, each
of the eight named tests fails, and three of the four sequence tests; the
fourth (`sequences_2`) passes on that server too.

Not claimed: a file that is replaced with no event, no reload and no
message for it is read at the next of those; the oracle is the server
itself, started fresh, so an error that a fresh server makes is not seen
by this test (the differential tests against `fpp-check` are for that).

## The states of a project

Each review found a state that no sweep had put the server in. These are
the states of one file of a project, and the test that puts the server in
each. "Another file" is one that does not use the file in that state.

| File | Text | Open document | On the disk only | Deleted |
| --- | --- | --- | --- | --- |
| Model | valid | navigation sweeps, Scala request oracle | `every_state_of_a_file_…` (two tests), `lsp-lifecycle-fuzz.py` | the same two |
| Model | syntax error | name-removed sweep (every use of the corpus), `lsp-diagnostics-vs-check.py` | `every_state…`; `unrelated_error_tests` (kind `syntax-error`) | n/a |
| Model | semantic error, by pass | `every_state…` (one error for each of seven passes) | `unrelated_error_tests` (eight kinds, every identifier of every other file), Scala oracle `--planted`, `lsp-diagnostics-vs-check.py` (first error equal to `fpp-check`) | n/a |
| Included file | valid, syntax error, each pass | `every_state…` | `every_state…`; sweep kind "in an included file" (valid) | `every_state…` |
| Locations file (project, build cache) | valid | `configuration_files_are_opened_edited_and_closed` | navigation sweep of F Prime | `every_state…` |
| Locations file | syntax error, missing file, two locations, not a text | `every_state…` | `every_state…` | n/a |
| `.fpp-lsp` | valid | `configuration_files_are_opened…` | every test with a workspace | `every_state…` |
| `.fpp-lsp` | syntax error, unknown key, missing locations file, empty | `every_state…` | `every_state…` | n/a |
| `settings.ini` | valid | `configuration_files_are_opened…` | the same | not covered: read only to find the build cache |

`every_state_of_a_file_of_a_project_with_locations` and
`every_state_of_a_file_of_a_scanned_project`
(`fpp_lsp_server/tests/workspace.rs`) go through 128 states, 64 in each
project. In each state, a hover in another file is answered, with the answer
of the valid project when the state is of a model or an included file; the
project is read at most twice and then no more; and back in the valid state
the answer and the diagnostics are those of the start.

Not covered: two files in a state that is not valid at once, other than by
the lifecycle fuzzer (random) and the reference tests that are invalid in
several files.

### The tasks of the worker cannot go round

The queue of the worker (`fpp_lsp_server/src/analysis.rs`) has six tasks.
What each may queue:

| Task | Queues | Why it ends |
| --- | --- | --- |
| `ReloadWorkspace` | `LoadLocsFile` or `LoadFullWorkspace` | one of the two, once |
| `LoadLocsFile` | `Analysis` | the units are reconciled in the task itself |
| `LoadFullWorkspace` | `Analysis` | |
| `Update` | `ReloadWorkspace` for the locations file of the project, and where a file that the locations name can be read now and could not before, or the reverse; nothing for a configuration file; else `Analysis` (debounced) | see below |
| `Analysis` | nothing | |
| `Response` | nothing | |

The only path back to a task already seen is `Update` → `ReloadWorkspace`.
A reload queues no `Update`, and reconciling after it finds every unit as
the reload left it, so it asks for no further reload. `Update` of a
configuration file (`.fpp-lsp`, `settings.ini`) returns at once. Both tests
above count the `$/progress` notifications and fail when the project is
read again at rest.

## Open

The cost in `fpp_analysis` itself: sharing the visits
there would let the bound go.
