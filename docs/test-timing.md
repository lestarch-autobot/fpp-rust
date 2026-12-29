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
| `editors/emacs/test/fpp-mode-test.el` 60 s loop, `eglot-connect-timeout 30` | the same | hang guard | kept |
| `editors/code/test/e2e/suite.js` `TIMEOUT_MS` 60 s | a condition holds | hang guard | kept |
| `editors/code/test/e2e/suite.js` `fpp.stateMachine.view-source` | was a loop of 50 waits of 100 ms after the close command (5 s), after which the test closed again and took the panel (eighteenth review, finding 4: 1 of 5 runs at a load of 21 to 39) | was a hang guard that was too short | **changed** in round eighteen: the test waits for an event of the tabs after which the source has no tab, under the 60 s guard; the close command is given again only after 15 s without such an event and with the focus read back on the source (a command that closed nothing was seen once in CI on aarch64, cause not found) |
| `editors/code/test/e2e/suite.js` `pick` (`fpp.select`, `fpp.selectServer`) | a pause of 1.5 s before a list of the editor is answered, and 5 s for one choice | a wait that can be too short: the editor does not say when its list is open | **changed** in round eighteen for `fpp.select`, as in round sixteen for `fpp.selectServer`: the choice is made again until its effect shows, under the 60 s guard. With 40 and 60 busy loops the old case hung 2 times and timed out once in 6 runs (the list opened after the pause and stayed open) |
| `editors/code/test/e2e/suite.js` `fpp.open`, `fpp.diagram.open`, `fpp.stateMachine.export` | pauses of 0.5 to 1.5 s before a check that nothing changed, or around closing a dialog | wait; the case asserts that nothing changed, so a late dialog cannot fail it (and cannot be seen by it) | listed; kept |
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

A hang guard can still fail on a machine slow enough; when one does, the
failure names the wait, and the fix is a longer wait, not a faster product.
