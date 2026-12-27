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
| `fpp_core/tests/support/growth.rs` | `run(10 n) < 40 run(n)`, least of three | claim of speed, two sizes | kept |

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
| `editors/intellij/src/test/kotlin/.../Fpp*Test.kt` 60 s, 120 s | diagnostics, completion arrive | hang guard | kept |

A hang guard can still fail on a machine slow enough; when one does, the
failure names the wait, and the fix is a longer wait, not a faster product.
