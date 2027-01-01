# Time in the tests of the developer tools

Every place where a test of the developer tools (`fpp_lsp_server`,
`fpp_lsp_parser`, `fpp_format`, `fpp_diagram`, `fpp_query`, `fpp_python`,
`fpp_core`, `fpp_errors`, `editors/`) reads a clock or waits with a limit,
with what the time is for. The rule (sixteenth review, finding 6;
seventeenth, finding 9):

- A **hang guard** ends a test that would otherwise never end. It is
  wall-clock time, far above what the test takes, and no claim of speed.
- A **claim of speed** is not made in seconds of the clock, which a loaded
  machine lengthens. It is a comparison of two sizes or of two
  computations run next to each other, or a bound on processor time that
  is orders of magnitude above the work.
- **The clock of the product** (the time limits of the server, the
  `timeout` of the Python calls) is what some tests are about. They wait
  for the product's limit, so they are wall clock by their nature.

The list was made with a search of the tests for `elapsed`, `Instant`,
`Duration::from_`, `timeout`, `process_time`, `monotonic`, `vim.wait`,
`Date.now`, `setTimeout`, `float-time`, `nanoTime` and `sleep`. A sleep
that only gives something time to happen and is followed by no assertion
on time is not listed.

## Rust

| Place | What | Kind | Seventeenth review |
| --- | --- | --- | --- |
| `fpp_lsp_server/tests/support/mod.rs` `TIMEOUT` | 120 s for the next message of the server | hang guard | kept |
| `fpp_lsp_server/tests/support/mod.rs` `SERVER_LIMIT` | 300 s | hang guard | **changed**: it was a limit on the life of a server, which the sweep of every model passes at a load of 25 (the failure of `--test sweep` seen once by the review; reproduced 3 of 3 with 24 busy processes on 8 processors). Now a limit on the silence of a server |
| `fpp_lsp_server/tests/support/mod.rs` `wait_for`-style loops (20 s) | a file or process appears | hang guard | kept |
| `fpp_lsp_server/tests/robustness.rs` `within_bound` | was 20 s for a response with the worker's limits of 3 s and 0.5 s | was a claim of speed in seconds | **changed**: no bound; the 120 s guard of the client stays, a slow answer is printed |
| `fpp_lsp_server/tests/sweep.rs` `no_request_waits_for_the_hash_of_a_filled_array` | the sweep with an array of 2^31-1 elements against the same with two | claim of speed, two sizes | kept (converted in round sixteen); passed 3 of 3 at a load of 27 to 33 |
| `fpp_lsp_server/tests/error_budget.rs` `SLOWED_AT_LEAST`, `took >= 5 s` | the slowed server took *at least* this long | lower bound that shows the test tested a limit; a loaded machine only helps | kept |
| `fpp_lsp_server/tests/error_budget.rs` `failed < took / 2` | the request failed at the server's limit of 1 s, the analysis took over 5 s | clock of the product, two times compared | kept |
| `fpp_lsp_server/tests/unread_flood.rs` 1,800 s | the session ends | hang guard | kept |
| `fpp_lsp_server/tests/worker_start.rs` 10 s, 30 s | a worker is started; a process is gone | hang guard (10 s gives the case up, it does not fail) | kept |
| `fpp_lsp_server/tests/supervisor_states.rs` `bound()` 300 s (30 s with a planted fault) | the next thing the server owes | hang guard | kept |
| `fpp_lsp_server/tests/supervisor_states.rs` four waits of 3 s and 5 s | a worker is started, a process is gone after its signal | hang guard that was too short to be one | **changed** to 60 s (`SOON`); 3 s stays where macOS drops the signal and the wait is the case |
| `fpp_lsp_server/tests/supervisor_states.rs` 30 s per answer | printed, no failure | none | kept |
| `fpp_lsp_server/tests/workspace.rs`, `src/navigation_sweep_tests.rs` | times printed | none | kept |
| `fpp_lsp_server/src/planted_error_tests.rs`, `unrelated_error_tests.rs`, `navigation_sweep_tests.rs` "bound 45 minutes" | the `timeout-minutes` of the workflow step | hang guard of CI | kept |
| `fpp_lsp_parser/tests/speed.rs` | lexing against scanning, parsing against lexing, same texts | claim of speed, ratio of two computations | kept |
| `fpp_diagram/tests/cli.rs` import chain | `took < unlinked * 40` | claim of speed, two sizes | kept |
| `fpp_query/tests/import_chain.rs` | time printed | none | kept |
| `fpp_core/tests/support/growth.rs` (`many_changes_take_linear_time` of `fpp_lsp_server/src/lsp/utils.rs`, `fpp_lsp_parser/tests/nesting.rs`, `fpp_format/tests/formatter.rs`, `fpp_lsp_server/tests/deep.rs`, `fpp_diagram/tests/cli.rs`) | `run(10 n) < 40 run(n)`, least of three | claim of speed, two sizes | kept in round seventeen as a ratio of two wall-clock times, which failed once at a load of 25 (eighteenth review, finding 6). **Changed** in round eighteen: both times are processor time, of the thread and of the child processes that ended in the run (`clock_gettime`, `getrusage`); wall clock only where there is no such clock (Windows) |

## Python (`fpp_python/tests`)

| Place | What | Kind | Seventeenth review |
| --- | --- | --- | --- |
| `test_binding_sweep.py` `bounded_sweep` (used by `test_model_sizes.py` with 300 s, and with 600 s and 3 s) | time of one process of the sweep | was a claim of speed in seconds of the clock | **changed**: a limit of processor time (`RLIMIT_CPU`); the clock only ends a process that is 20 times as long there (hung). Passed at a load of about 30, where the review saw two models fail |
| `test_model_sizes.py` `test_the_analysis_does_not_wait_for_the_hash_of_a_filled_array` | processor time, two sizes | claim of speed, two sizes | kept |
| `test_api_contracts.py` deep modules | processor time, two sizes | claim of speed, two sizes | kept |
| `test_semantics_types.py` `< 5`, `test_robustness.py` `< 10`, `< 2`, `< 10` (`process_time`) | processor time of work that is milliseconds when right and minutes to never when wrong | claim of speed, processor time | kept |
| `test_robustness.py` `test_timeout_gives_the_call_up` (`timeout=0.05`, `< 5`), `test_isolated_call_ends_at_the_time_limit` (`timeout=1.0`, `< 10`) | the call is given up near its own limit | clock of the product; 100 and 10 times the limit | kept |
| `test_robustness.py` interrupt test | time printed in the failure | none | kept |
| `test_robustness.py` `timeout=120`, `600`, `own_process(within=120)` of `subprocess` | a child process ends | hang guard | kept |
| `test_robustness.py` `timeout=30`, `60`, `0.2` passed to `fpp` calls | arguments of the product's limit | clock of the product | kept |

## Editors

| Place | What | Kind | Seventeenth review |
| --- | --- | --- | --- |
| `editors/nvim/spec/fpp_spec.lua` `vim.wait(30000, ...)` | attach, diagnostics, completion arrive | hang guard | kept |
| `editors/emacs/test/fpp-mode-test.el` `fpp-test--limit`: 60 s loop, `eglot-connect-timeout` and `eglot-sync-connect` 30 s | the same, and that the buffer has its server | hang guard | **changed** (close-out review, part 2, F3): by the factor, and the suite is in the `Load` workflow. The server of the buffer was read once after `eglot--connect`, which returns at any output of a process: under load up to 6 of 18 tests found none. They wait for it (`fpp-test--attached`) |
| `editors/emacs/test/fpp-mode-test.el` `sleep 1` | a server that writes a line and is late with its answer | planted slowness; the test waits for the server, so it passes with any | new |
| `editors/code/test/e2e/suite.js` `TIMEOUT_MS` 60 s | a condition holds | hang guard | **changed** (A3): times `FPP_TEST_TIME_FACTOR`, as every limit of the tests |
| `editors/code/test/e2e/suite.js` `fpp.stateMachine.view-source` | was a loop of 50 waits of 100 ms after the close command (5 s), after which the test closed again and took the panel (eighteenth review, finding 4: 1 of 5 runs at a load of 21 to 39) | was a hang guard that was too short | **changed** in round eighteen: the test waits for an event of the tabs after which the source has no tab, under the 60 s guard; the close command is given again only after 15 s without such an event and with the focus read back on the source (a command that closed nothing was seen once in CI on aarch64, cause not found) |
| `editors/code/test/e2e/suite.js` `pick` (`fpp.select`, `fpp.selectServer`) | was a pause of 1.5 s before keys were sent to a list of the editor, and 5 s for one choice | none | **changed** (review of area 6, A3): the extension asks through `ui` (`editors/code/src/ui.ts`) and the test answers there, by the label of the item; no list is shown. The failure on `main` (`timed out waiting for the setting to be cleared`, twice in 30 pushes) was not reproduced; what the code allows is the dialog of `fpp.stateMachine.export`, which the view opens when its picture arrives, over the list of the next command, and keys sent to a list that is not there. Neither can happen to a question that the editor never shows |
| `editors/code/test/e2e/suite.js` `fpp.open`, `fpp.stateMachine.export` | were pauses of 0.5 to 1.5 s around closing a dialog | none | **changed** (A3): the case waits for the question (`asked`), which is closed unanswered. `fpp.stateMachine.export` gives the export again until the view asks: a view that has not drawn yet has no picture and asks nothing (5 of 5 runs under `scripts/under-load.py` failed on the first export) |
| `editors/code/test/e2e/suite.js` `fpp.diagram.open` | a pause of 1 s before a check that no second panel opened | wait; the case asserts that nothing happened, so a wait that is too short passes | kept |
| `editors/intellij/src/test/kotlin/.../Fpp*Test.kt` 60 s, 120 s | diagnostics, completion arrive | hang guard | kept |

## Scripts that CI runs

Added with the eighteenth review (finding 6): these are not tests of a
crate, but a job fails on them.

| Place | What | Kind | Eighteenth review |
| --- | --- | --- | --- |
| `scripts/depth-bound.py --deadline 60 --strict-time` (`devtools.yml`, sizes `at,over`) | a run of a tool or a server at the depth bound that is still going after 60 s of the clock fails | claim of speed in seconds of the clock, on purpose: the bound exists so that a model at it is answered. | listed; kept. On a machine loaded enough it can fail without a defect |
| `scripts/depth-bound.py --deadline 60` (sizes `limit`, no `--strict-time`) | the same run is reported as slow | none (printed) | listed |
| `scripts/depth-bound.py` `--timeout 20` | the `timeout=` given to the Python calls | clock of the product | listed |
| `scripts/robustness-soak.py` `ANSWER` (the server's own limit plus `SLACK`), also `ANSWER + rounds / 2000` | the server answers, or refuses, within its own time limit and a slack | clock of the product: the script is about that limit | listed; kept |
| `scripts/robustness-soak.py` 1 s, 120 s | a process is gone; a tool ends | hang guard | listed |

## One factor, one place (review of area 6, class A)

Every limit of the tests in Rust is read in
`fpp_lsp_server/tests/support/limits.rs`, every limit of a script in
`scripts/limits.py`, and both multiply it by `FPP_TEST_TIME_FACTOR` of the
environment (1 without it). The `Load` workflow runs the tests of the
developer tools, the self-test of `scripts/lsp-lifecycle-fuzz.py` and the
tests of the Emacs plugin once per pull request under
`scripts/under-load.py` (four busy processes per processor, factor 8).
`scripts/check-timing.py` (CI, with the workflow lint) fails on a file with
a timing site that this document does not name.

| Place | What | Kind | Review of area 6 |
| --- | --- | --- | --- |
| `fpp_lsp_server/tests/support/mod.rs` `spawn_with` | the time and edit limits of the server, ten times the hang guard of the client unless the test sets them | none: a test that is not about the clock of the product does not meet it | **changed** (A1, A1c): `deep_modules` met the 30 s of the server on a busy machine; `every_state_of_a_file_of_the_project` and `no_number_of_a_model_ends_the_worker` met its edit limit of 5 s, after which the supervisor starts a new worker (no hover, one message) |
| `fpp_lsp_server/tests/support/mod.rs` `sync` | was a sleep of 400 ms and a request | none | **changed** (A1c): the request alone; the worker answers it after every event before it |
| `fpp_lsp_server/tests/error_budget.rs` | limits of 1 s and 0.3 s, a planted slowness of 5, 10 and 20 ms | clock of the product | **changed** (A1b): each by the factor, so their proportion holds on a busy machine |
| `fpp_lsp_server/tests/supervisor_states.rs` `bound`, `soon` | 30, 300 and 60 s | hang guard | by the factor |
| `fpp_lsp_server/src/phases_tests.rs` `hover_warns_when_generated_file_is_older_than_source` | sets the modification time of the generated file 3600 s back, and nothing waits | none: a comparison of two times of files an hour apart | new |
| `scripts/lsp-smoke.py` `TIMEOUT`, `next_of` | 120 s for a message; a server whose output has ended is reported as gone at once | hang guard | **changed** (A2): which fault it is, is told by the state of the process |
| `scripts/lsp-lifecycle-fuzz.py` `left`, `TIMEOUT` | 10 s for the processes of a stopped server to be gone (was 1 s); 20 s, and 8 s with a planted fault, for an answer | hang guard | **changed** (A2), by the factor |
| `scripts/lsp-fuzz.py` | 20 s for an answer | hang guard | by the factor |
| `scripts/lsp-attacks.py` | `within` seconds for an answer, 30 and 10 s for a process to end, a pause of 2 s before a look at the processes, times that are printed | hang guard; the pause is a wait that can be too short | listed |
| `scripts/lsp-diagnostics-vs-check.py` `published(quiet=0.5)` | the server has said nothing for 0.5 s after it asked for the tokens again; 60 and 120 s for an answer | a wait that can be too short (a list of diagnostics read early differs from `fpp-check`, which fails); hang guard | listed |
| `scripts/lsp-requests-vs-scala.py` | 300 s for an answer, 60 s for the end, 600 s for a reference tool | hang guard | listed |
| `scripts/lsp-restart.py` | `WAIT` for a tool; 1 s before the look at a tool that waits for its input | hang guard; the 1 s is a wait that cannot be too short (the tool still waits later) | listed |
| `scripts/model-sizes.py` | `seconds` for a tool on a model of a size, after which the run is ended and reported as `no end` | hang guard | listed |
| `scripts/python-fuzz.py` `TIMEOUT` | 600 s for a call | hang guard | listed |
| `scripts/test-each.py` | the time limit of a test it runs, its own self-test with a test that hangs | hang guard (it is one) | listed |
| `scripts/ci-watchdog.py` | `--minutes` of a job step, 10 s for `ps` | hang guard (it is one) | listed |
| `scripts/wheel-smoke.py` | 60 and 600 s for a tool of the wheel | hang guard | listed |
| `scripts/depth-time-vs-reference.py`, `scripts/measure-reference-depth.py` | `--timeout` for a reference tool; times that are printed | hang guard; not run by CI | listed |
| `scripts/check-pipes.py` | none: `timeout` and `sleep` are commands it knows | no clock | listed |
| `scripts/limits.py`, `scripts/under-load.py`, `scripts/check-timing.py` | the factor; the words of the audit | no clock | new |
| `.github/workflows/fprime.yml` `timeout: "600"` | the limit of the integration tests of F Prime | hang guard | listed |
| `.github/workflows/reference.yml`, `.github/workflows/release.yml`, `.github/workflows/typing-prefix-sweep.yml` `sleep` | a pause before a download is tried again; a wait for an index | no assertion on time | listed |
| `.github/workflows/mutants.yml` `--timeout-multiplier 5` | the limit of `cargo mutants` for the tests of one mutant, five times their time without one | hang guard; a mutant over it is neither caught nor a survivor (`scripts/mutation-survivors.py`) | listed |
| `FppClionEngineSmokeTest.kt`, `FppCompletionTest.kt`, `FppServerCommandsTest.kt` | 60 and 120 s for diagnostics and completion | hang guard | listed (the row of the editors above) |
| `fpp_format/tests/array-struct.fpp`, `array-struct.ref.fpp`, `component.fpp`, `component.ref.fpp`, `state-machine.fpp`, `state-machine.ref.fpp`, `fpp_lsp_parser/tests/topology.ref.txt` | none: models with a member or a signal named `timeout` | no clock | listed |

A hang guard can still fail on a machine slow enough; when one does, the
failure names the wait, and the fix is a longer wait, not a faster product.
