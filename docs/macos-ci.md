# macOS in CI: kept, and off

Every macOS job of every workflow is still defined, and none runs: hosted
macOS runners are not reliably available to the account that owns this
repository. A job waited up to an hour for a runner and was then cancelled
by GitHub without running a step, which blocked merges through the required
checks (pull request 149). The jobs are kept so that an account with macOS
runners can turn them on again.

## The mechanism

One repository variable, `MACOS_CI`. A macOS job runs only when it is
`true`; the variable is not set.

| Kind of job | How it is turned off |
| --- | --- |
| A job of a matrix (`Build & Test`, `Conformance`, `End to end`, `Editor diagnostics against fpp-check`, `Depth bound of the developer tools`, `Generated models`, `F Prime`, `Pytest`, `Wheel fprime-fpp-*`) | the matrix is built with `fromJSON`, and its macOS entries are added only with the variable: without it there is no such job, so nothing waits in a queue or is cancelled |
| A job of its own (`Wheel (macos-x86_64)`, `Locales (macos, reference jar vs fpp-rust)`) | `if: vars.MACOS_CI == 'true'`: the job is shown as skipped |

`Differential (reference jar vs fpp-rust)` needs `Locales (macos, ...)` and
tests its result: `success` with the variable, `skipped` without it.
`scripts/ratchet.py` accepts that condition on a macOS job and no other,
and only with that test in the required job (`scripts/test-ratchet.py` has
the workflows that must be refused).

`scripts/check-merge-head.py` reads the variable: with it, macOS must have
`Build & Test`, `Conformance` and `End to end` like the other platforms;
without it, the two jobs above are skipped by design.

## Until it is on again

macOS is qualified for each merge by running the macOS jobs on a macOS
machine, on the head of the pull request or on the merged commit. Such a
run is reported as a local run on that machine, with its system version,
never as CI. The tests that are compiled for Linux only are in
[macos-tests.md](macos-tests.md); the supplemental tests whose expected
output is not for macOS (`conformance/platform-differentials.txt`) are
compared with the reference there by `scripts/differential-locales.py
--system`, which CI does not run while the variable is not set.

## To turn it on again

1. Set the repository variable (Settings, Secrets and variables, Actions,
   Variables): `gh variable set MACOS_CI --body true`.
2. Add these four checks to the required status checks of `main`, named
   exactly:
   - `Build & Test (macos)`
   - `Conformance (macos)`
   - `End to end (macos)`
   - `F Prime (macos-arm64)`
3. Run `scripts/check-merge-head.py` on the next head: it then requires
   the macOS checks.
