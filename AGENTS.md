# Working in this repository

Read [ARCHITECTURE.md](ARCHITECTURE.md) first: it says where code belongs and
which unit owns which files.

## Setup

```sh
git submodule update --init      # reference/fpp: nasa/fpp at the pinned commit
cargo build --release -p fpp     # the compiler tools, in target/release
```

Rust stable (edition 2024) is the only requirement for building. Python 3.12 or later
runs the conformance harness, the scripts and the generators (they nest
quotes in f-strings, which older releases reject). A Java runtime is needed only to run the
reference tools: JDK 25.0.5.1 exactly (see "Differential testing"). The `fpp-to-dict` reference tests need the Python package
`jsonschema` (`python3 -m pip install jsonschema`) to be counted.

## Checks (CI runs all of them)

```sh
cargo fmt --all -- --check
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace
cargo build --release -p fpp && python3 scripts/conformance.py
```

**The conformance run, not `cargo test`, is what checks the writers.** The
unit tests of the writer crates (`fpp_cpp_writer`, `fpp_fpp_writer`,
`fpp_dict_writer`, `fpp_layout_writer`, `fpp_xml_fpp_writer`,
`fpp_codegen`) do not compare whole output with the reference: a writer
that prints a wrong byte passes `cargo test` and fails
`scripts/conformance.py` (and the Differential check). Never report a change
of a writer as tested on `cargo test` alone.

## Conformance: the reference test suites

`scripts/conformance.py` runs the test scripts of the reference
(`reference/fpp/compiler/tools/*/test/**/run`) exactly as written, with
`compiler/bin` pointing at our binaries, in a scratch copy under
`target/conformance`, then the supplemental tests. It prints the tests passed
per tool and fails unless the failing tests are exactly those listed in
`conformance/known-failures.txt`.

```sh
python3 scripts/conformance.py                    # everything (under a minute)
python3 scripts/conformance.py --tool fpp-check   # one tool
python3 scripts/conformance.py --update-known-failures  # after making more tests pass
```

The files in `conformance/` make the numbers a ratchet (CI enforces each):

| File | Content | Rule |
| --- | --- | --- |
| `manifest.txt` | every test of the reference suites | a test that reports no result (its suite died) has failed; regenerated from a run of the reference tools, which must pass all of them |
| `known-failures.txt` | the tests that do not pass | every other test must pass (a regression fails); a listed test that passes fails until its line is removed; a PR may not delete or list a test that passes on the base branch, nor turn it into a vacuous pass |
| `renamed-tests.txt` | `old-id new-id` of every renamed test | the new id must pass where the base branch required the old one, and the new test must be the old one, file for file |
| `jvm-stack-traces.txt` | supplemental tests on which the reference dies with a JVM stack trace and we reproduce all but the frames (status, standard output, written files, exception message) | neither passes nor known failures; a listed test that differs in more is a regression, and one that is not listed fails the run (`--update-known-failures` rewrites the list); a PR may not delete a test that is listed on the base branch nor make it a known failure: it must still exist, listed or passing |
| `emptied-tests.txt` | `test-id commit new-id`: a supplemental test that became vacuous because the reference, since the pin moved to that commit, accepts its model and prints nothing | the only way for a real pass to become vacuous: the base branch must pin another commit, `expected/` must be empty and generated at the new one (the Differential check compares it with the reference), and the new test must be a real pass of the same tool that the base does not have, on what the reference still reports |
| `platform-differentials.txt` | `test-id platform script` of every supplemental test whose `expected/` is not for a platform (its file `platforms`) | Linux is never left out; a test that leaves out another platform without a line fails the run, and so does a line whose script is not one that runs the listed tests against the reference in a job of CI on that platform (`scripts/differential-locales.py`). That job is `Locales (macos)` (`locales-macos`): it must have the step `run: python3 scripts/differential-locales.py --system` with no condition and no `continue-on-error`, the job itself may have one condition only, `if: vars.MACOS_CI == 'true'` (macOS CI is off without that repository variable, `docs/macos-ci.md`), and the required check `Differential` must need it and test its result (a pass with the variable, `skipped` without), so it gates merges without a branch-protection context of its own (`scripts/ratchet.py`, `runs_on`; `scripts/test-ratchet.py` has the workflows that must be refused) |
| `mutation-survivors.txt` | the mutants of `fpp_format` and `fpp_lsp_parser` that no test of their crate sees (`cargo mutants`, the weekly workflow `Mutants`) | the list only shrinks: a line that the base commit does not have fails the Conformance job; in the weekly run a survivor that is not listed fails, and so does a listed mutant that is caught (remove its line: `scripts/mutation-survivors.py --update`) |

- A test that passes or is a deviation on the base branch **keeps its
  inputs and arguments**: with others it is another test under the same id,
  which deletes the old one. Add the new test under a new id. Its
  `expected/` may change (a moved pin); the run prints such tests, the
  Conformance job shows them in its summary, and the Differential check
  regenerates every `expected/` from the reference.
- In CI (`GITHUB_ACTIONS` set) a base commit that cannot be used is a
  failure, not a notice: without it these rules are off. `main` requires
  the Conformance and Differential checks, for administrators too. There is
  no `CODEOWNERS` file: the branch requires no review, and every pull
  request is opened and merged by the same account, so it would have no
  effect.
- **The status `Merge head` is not a required status.** After every run of
  a workflow on a head, `.github/workflows/merge-head.yml` posts the verdict
  of `scripts/check-merge-head.py` on all its checks as the commit status
  `Merge head`. The branch protection of `main` does not name it, so a red
  job of the developer tools, the editors or the bindings does not block a
  merge. Read the status before you merge, and run
  `python3 scripts/check-merge-head.py` on the head by hand before a
  release: it is the gate.
- **A PR that adds passing tests edits no file in `conformance/`**, so such
  PRs do not conflict with each other. (The earlier list of passing tests
  conflicted on every merge: GitHub does not apply `merge=union`.)
- When your change makes a known failure pass, run `--update-known-failures`
  and commit the shorter list. A new test that the Rust tools do not pass yet
  may be committed: the same command lists it. The command refuses to list a
  test that passes on `origin/main` (`--base REF` to name another commit).
- A passing test is renamed, never deleted: move its directory, unchanged,
  and add the line `old-id new-id` to `conformance/renamed-tests.txt`. The
  ratchet then requires the new id to pass wherever the base branch required
  the old one, and it fails the run unless the rename is one: the new id is
  not a test of the base, no other test is renamed to it, the old directory
  is gone, and every file of the new test (inputs, `args`, `expected/`) is
  byte for byte the file of the old test on the base. So the expected output
  stays the one that Scala generated; change a test in a later PR.
- Two paths may not differ only in case or in Unicode normalization (macOS
  checkouts are case-insensitive and normalization-insensitive, so one of
  the two would vanish): `scripts/check-case-collisions.py`, run by CI on
  every platform with its self-test (`--self-test`).
- Vacuous passes are measured, not listed: every run first runs the suites
  against two stub tool sets that do nothing (`scripts/vacuous.py`). A test
  that a stub passes is counted apart from the real passes; a test that both
  stubs pass is no evidence either way and is ignored by the ratchet.
  A supplemental test that is a real pass on the base branch must stay one
  (`emptied-tests.txt` has the only exception, a moved pin):
  the run also puts the stubs through the base's copy of each test that a
  stub passes now, and fails if the base's copy rejected the stubs.
- The base branch is the commit where your branch left `origin/main`, or
  `--base REF` (CI names the base commit of the pull request, the previous tip
  for a push, the parent commit for a run by hand). Without `origin/main` the
  run says that the rules about the base are not checked.
- New tests must be evidence: of the supplemental tests that the base
  branch does not have, grouped by family (the tool and the name up to the
  first `_`: `fpp-to-dict/connann_*`), at least the share in
  `conformance/vacuity-floor.txt` (half) must be real passes, or the run
  fails and names the vacuous ones. Give such a test a model on which the
  tool writes or prints something.
- `scripts/test-ratchet.py` checks the ratchet itself (CI runs it): it breaks,
  deletes, lists and empties one test in turn and expects each to be reported.
- A test that passed for real on the base branch and that a stub passes now
  fails the run. Supplemental tests are compared with their copy on the base;
  when the reference pin moved, the stubs also run the reference suites of
  the pin of the base.
- Known failures that a change adds are allowed but never silent: the run
  prints them, writes them to `target/conformance/new-known-failures.txt`,
  and the Conformance job shows them in its summary. Say why in the PR.
- `scripts/test-ratchet.py` mutates tests and requires that each mutation is
  reported; add a mutation there when you change a rule.
- **A change of the harness and the tests that need it are two pull
  requests.** The Conformance job first runs `scripts/base-ratchet.sh`: the
  Python modules of `scripts` as they are on the base commit, on the tree of
  the pull request. So a pull request cannot weaken the ratchet and lose a
  test in one commit; and a test that only a changed harness passes fails
  there until the harness is on `main`.
  Its limits: the step is in `.github/workflows/ci.yml` of the pull request
  itself, so a pull request that removes the step is not caught (`main`
  requires no review, and only a required review would protect the workflow
  files); it covers the Python modules of `scripts`, not the shell scripts
  nor the jar checksum in `scripts/reference.sh`; and the Conformance job on
  Linux x86-64 runs the suites twice (about five minutes more).
- The pass matrix (tests passed per tool, real and vacuous apart) is derived:
  every run prints it and writes it to `target/conformance/summary.txt` (the
  vacuous tests to `target/conformance/vacuous.txt`), and the Conformance jobs
  of CI show it in their summary. It is not checked in, so do not copy its
  numbers into documents; name the commit when you quote them.
- The status of every test is in `target/conformance/results.txt`; the diff of
  a failing test is next to the test in the scratch copy, e.g.
  `target/conformance/fpp/compiler/tools/fpp-check/test/array/default_error.diff.txt`.
- Never edit the reference tests or their expected output, and never
  special-case a test input. If the reference looks wrong, match it and say so
  in `HISTORY.md`.
- Where the documents go: `STATUS.md` is the current state and the open
  items, and stays short; every declared deviation from the reference is a
  row of `docs/DEVIATIONS.md` (the README links it; nowhere else declares
  one); measurements and the record of a review go to `HISTORY.md`; what
  changed goes to `docs/CHANGELOG.md`.

## Supplemental tests: coverage the reference suites miss

When behavior of the reference tools is not covered by a reference test, add a
supplemental test. It ships with this repository in `tests/supplemental`, in
the style of the reference suites (input plus expected output), and is kept
apart from them. **The expected output always comes from the original Scala
tools**, never from the Rust tools and never from an editor.

```text
tests/supplemental/<tool>/<test>/
  args        arguments of the tool, split as a shell would (optional); `$PWD`
              is the directory the tool runs in, `$F` the F Prime models of
              the reference tests of fpp-to-cpp
  stdin       standard input (optional)
  env         environment variables to set, `NAME=value` per line (optional):
              `LC_ALL` and `LOCPATH` only, the ratchet refuses any other name;
              the tools run in a locale of UTF-8 unless it sets another
              (`LC_ALL=C`: the Java runtime then writes `?` for non-ASCII)
              `LOCPATH=$LOCALES` with `LC_ALL=tr_TR.UTF-8` makes that
              locale with `localedef` (few systems have it installed)
  dirs        empty directories to make before the tool runs, one per line
              (optional; git does not track them)
  platforms     the platforms on which `expected/` holds, one per line (`linux`,
              `macos`; optional: every platform). Elsewhere the test is not
              run and is counted apart, never as passed. For a test on which
              the Java runtime differs between platforms, or that names a
              device that only Linux has (`/dev/full`), only; see
              `conformance/platform-differentials.txt`
  java-options  JVM options for the reference tool (optional): `-Xss<n>` of
              1m at least and `-Xmx<n>` of 256m at least, nothing else
              (the ratchet refuses it); `-Xss1g` gives
              it the stack of the reference's native image, for deep nesting.
              A test whose reference run needs more than half the JVM's
              default stack (1 MB) has it: near the default, whether the
              run overflows depends on which JIT compiler has compiled the
              frames (`fpp-to-fpp/rev4e_384` on a CI runner). To find such
              tests: `FPP_REF_JAVA_OPTIONS="-Xss512k -XX:TieredStopAtLevel=1"
              scripts/supplemental.py --update` must change nothing in a
              test without the file
  *.fpp ...   input files
  expected/   generated: stdout, stderr, status, files/ (files the tool wrote),
              written (permissions and paths of what it created or wrote to)
tests/supplemental/REFERENCE_COMMIT   the nasa/fpp commit that generated expected/
tests/supplemental/option-errors.txt  the tests that are about an unknown option; any
                                      other test that expects that error fails the run
```

```sh
mkdir -p tests/supplemental/fpp-check/my_case      # 1. write args and inputs
scripts/fetch-reference.sh                         # 2. reference tools (once)
python3 scripts/supplemental.py --update fpp-check/my_case   # 3. expected/ from Scala
python3 scripts/supplemental.py                    # run them against target/release
```

`scripts/conformance.py` runs the supplemental tests after the reference
suites, reports them in a separate table, and ratchets them through the same
list of known failures (ids start with `supplemental/`). A supplemental test
may be committed before the Rust tool passes it, as a known failure.
After moving the reference pin, run `--update` for all tests and review the
diff.

## Native-option tests: what the native image does with run-time options

The drop-in target is the native executable of `fprime-fpp`, whose runtime
takes `-D...`, `-Xmx...`, `-XX:...` out of the arguments. The jar on a JVM
does not, so these tests are kept apart from the supplemental tests:
`tests/native-options`, with expected output from the native executable of
the pinned release and from nothing else (never the jar, never fpp-rust).

```sh
pip download --no-deps -d /tmp/w "fprime-fpp==$(. scripts/fprime/pins.sh; echo $FPRIME_FPP_VERSION)" && unzip -q /tmp/w/*.whl -d /tmp/w
python3 scripts/native-options.py --update --native /tmp/w/fprime_fpp/fpp   # refuses another executable
python3 scripts/native-options.py                                           # run against target/release
```

Add a case as a line of `tests/native-options/cases.txt`. Do not add a
supplemental test that passes one of these options to a tool. What the tools
do not reproduce is in [docs/DEVIATIONS.md](docs/DEVIATIONS.md).

## Coverage

```sh
cargo install cargo-llvm-cov --locked && rustup component add llvm-tools-preview
scripts/coverage.sh                  # unit tests + reference and supplemental suites
scripts/coverage.sh --no-unit-tests  # what the suites alone cover
```

This prints line, function and region coverage per crate
(`target/coverage/summary.txt`) and writes a line-by-line HTML report
(`target/coverage/html/index.html`) and `lcov.info`. Branch coverage needs a
nightly toolchain (`RUSTUP_TOOLCHAIN=nightly FPP_COVERAGE_BRANCH=1`). CI runs
the script on every PR and attaches the reports; it fails if the line coverage
of a crate is below its floor in `conformance/coverage-floor.txt`. A floor is
the measured coverage minus 2: the run also fails when a crate has no floor
or one more than 5 points below the measurement, and says what to write. Use the report to find code
that no test reaches, then add a supplemental test (for tool behavior) or a
unit test (for internals).

## Differential testing against the reference tools

"Identical" means byte for byte: standard output, standard error, exit status
and generated files.

```sh
scripts/fetch-reference.sh       # pre-built fpp.jar -> target/reference/bin
scripts/differential.sh fpp-check model.fpp
scripts/differential.sh fpp-to-cpp -d out model.fpp
scripts/differential-cli.sh      # usage text and option errors of every tool
scripts/test-differential.sh     # differential.sh itself: paths with spaces, paths it refuses, -f
scripts/test-differential-corpus.sh   # differential-corpus.py itself: only the frames of the reference are ignored
scripts/differential-supplemental.sh   # supplemental tests of fpp-to-dict and fpp-to-layout, live
scripts/differential-generated.sh      # fpp-to-dict and fpp-to-layout on seeded generated models
scripts/differential-dict-layout-locales.py   # fpp-to-dict and fpp-to-layout in locales that are not UTF-8
scripts/differential-xml-buffers.py    # fpp-from-xml on generated documents around the buffer bounds of Xerces
scripts/differential-xml-charsets.py   # fpp-from-xml on generated documents in the multi-byte charsets of Java
scripts/differential-xml-charset-names.py   # fpp-from-xml on every charset name and alias that the Java runtime lists
scripts/differential-xml-generated.py       # fpp-from-xml on the seeded documents of scripts/xml-generators
scripts/test-differential-xml.sh            # the scripts of the xml part fail on a planted defect
scripts/differential-locales.py             # every tool in ISO-8859-1, EUC-JP, German and C locales made with localedef (--system: the locales of macOS)
scripts/differential-no-locale-utility.py   # every tool on a system without /usr/bin/locale (a mount namespace; needs sudo): locales of the archive, of a directory, hidden by LOCPATH, not installed, named with `/`; character set and upper case
scripts/differential-locale-lookup.py       # the lookup of locales (fpp/src/locale) against the C library on generated directories of locales and names, and with `--archives` on damaged archives (a mount namespace; needs sudo)
scripts/bench-from-xml.py --gate --native target/reference/native --gate-native   # time and peak memory of fpp-from-xml on three large documents, within its limits against the reference on the JVM and its native image
scripts/differential-corpus.py reference/fpp   # analysis tools and fpp-to-cpp on every .fpp below a directory
scripts/differential-errors.sh         # error paths of fpp-check and fpp-to-cpp on seeded invalid models
scripts/differential-long-lines.py     # every compiler tool on errors in source lines of up to 100,000 characters: printed whole
scripts/ci-differential.sh <part>      # one part of the Differential check of CI
scripts/differential-docs.py           # the FPP examples of the user's guide and the specification of the reference
scripts/upstream-tests.sh              # compiler/test of nasa/fpp, unmodified, with the fpp-rust tools
scripts/check-reference-current.sh     # fails when main of nasa/fpp is ahead of the pin (scheduled in CI)
scripts/differential-cpp-corpus.py reference/fpp/compiler/tools   # fpp-to-cpp on every .fpp file
scripts/differential-node-ids.py reference/fpp   # node identifiers and Scala hashes of the syntax tree
scripts/differential-semantic-oracles.py tests/supplemental/fpp-to-dict   # symbols, implied uses, used symbols and their Scala hashes
scripts/audit-scala-collections.py --static      # calls of the reference that iterate over a Set or Map, against docs/SCALA-COLLECTIONS.md
```

CI runs the last one with `--known conformance/differential-cpp-known.txt`
(the cases that differ must be exactly those listed), and runs it with
`--per-directory` on nasa/fprime at the commit in
`scripts/fprime/pins.sh` (the one pin of nasa/fprime), where no case may differ.

`fetch-reference.sh` downloads the jar built from the pinned commit (a release
asset of this repository, checksum-verified). To rebuild it from source instead
(JDK >= 23 and sbt), run `scripts/build-reference.sh`; if Maven Central
rate-limits the machine, point `~/.sbt/repositories` at a mirror and set
`FPP_SBT_FLAGS=-Dsbt.override.build.repos=true`. The wrappers pick the JVM from
`FPP_REF_JAVA`, then `JAVA_HOME`; the launcher of the reference tools
never takes the `java` of `PATH`.

The reference toolchain is pinned exactly, the JDK included: messages of the
Java runtime are part of the output of the reference tools and change
between patch releases (HISTORY.md, "Huge arrays"). `FPP_REFERENCE_JDK` in
`scripts/reference.sh` is the release (25.0.5.1). `scripts/fetch-reference-jdk.sh`
downloads it (Temurin, checksum-verified; the workflows use it, not
`actions/setup-java`, whose download service has been offline for a day). `fetch-reference.sh`,
`build-reference.sh`, `supplemental.py --update` and every script that
compares with the reference fail on any other
(`scripts/check-reference-jdk.sh`; `FPP_REF_JAVA_UNPINNED=1` turns that into
a warning, for which no expected output may be committed). The launchers in
`target/reference/bin` check it themselves, so a script that only calls them
is covered: they refuse to start another release, and keep the answer for a
runtime that passed in `target/reference/jdk-checked`. The workflows
install Temurin of that release, and the native image is built with GraalVM
Community of that release (`scripts/fetch-reference-graalvm.sh`, by
checksum). To move the pin, change `scripts/reference.sh` and the
`java-version` of the workflows together, then regenerate the manifest and
the supplemental expected output and re-measure
`scripts/differential-oversized.sh`.

To move the pin: update the submodule, `scripts/reference.sh`, rebuild and
publish the jar as a new release, and re-measure the known failures. Then run
`scripts/audit-scala-collections.py --static --rekey`, which moves the line
numbers of `docs/SCALA-COLLECTIONS.md` to the new lines of the same calls
and prints the calls to read, and `scripts/audit-scala-collections.py`
(JDK >= 25): it lists the lines of the
reference that iterate over a hashed collection and have no row in
`docs/SCALA-COLLECTIONS.md`. Then check the
port of the Scala hashes, which mirrors the case classes of the reference
field by field (`fpp_ast/src/scala_hash.rs`,
`fpp_analysis/src/semantics/scala_hash.rs`): run
`scripts/differential-node-ids.py` on the reference tree, regenerate the
tables of `fpp_scala/tests` (commands in `fpp_scala/src/lib.rs`; the Scala
library may have changed), and compare the semantic hashes with the other
oracles of `scripts/scala-oracle` (each names the example of the `fpp` crate
that prints the same).

## Scripts and workflows

[scripts/README.md](scripts/README.md) is the index of the scripts. CI runs
`actionlint` on every workflow file: a workflow that GitHub cannot parse
never runs and reports nothing. It also runs `shellcheck` (warnings and
errors) and `pyflakes` on the scripts in the workflows, and `pyflakes` on every Python file of the repository
(`git ls-files '*.py'`, but for `fpp_python/python/fpp/__init__.py`, a star
import of the native module). `actionlint` leaves out the checks
of a tool that is not installed, without a word, so
`scripts/test-workflow-lint.sh` requires both tools and requires the lint to
reject the planted workflows of `tests/workflow-lint`. Check a new workflow
with `SHELLCHECK_OPTS='-S warning' actionlint` before pushing.

No step and no script that sets `pipefail` pipes into `head`, a `grep` that stops
at a match (`-q`, `-m`, `-l`), a `sed` that quits, an `awk` that exits or `read`
(`scripts/check-pipes.py`, run by CI): they end before their input, and under `pipefail` the step then fails on
SIGPIPE now and then. Capture the text and search it, or use `sed -n 1p`.

Every job of every workflow has `timeout-minutes` (`scripts/check-job-timeouts.py`,
run by CI); give a new job one, of about twice its slowest successful run on
`main` (measure it; do not guess). The
`Test` step of CI runs under `scripts/ci-watchdog.py`, which ends the tests
with a log before they take the memory of the runner (a runner that is lost
keeps no log). Under it, `scripts/test-each.py` runs every test in a process
of its own and prints when it starts and ends and its peak memory; a test
whose processes hold more than 3 GiB together, or that runs for more than
10 minutes, is ended and fails. Tests of one program therefore share no
state: do not serialise tests through a `static`.

The checks that branch protection of `main` requires (read them with
`GET /repos/{owner}/{repo}/branches/main/protection`): Rustfmt; Clippy;
Build & Test, Conformance, End to end (the Developer tools workflow, which
runs the robustness soak, the lifecycle fuzz and their `--self-test`) and
F Prime, each on Linux x86_64 and Linux aarch64; Differential; Coverage.
The macOS jobs of every workflow are kept and off: they run only when the
repository variable `MACOS_CI` is `true`, which it is not, because hosted
macOS runners are not reliably available to this account. Until then macOS
is qualified for each merge by running those jobs on a macOS machine,
reported as such and never as CI. [docs/macos-ci.md](docs/macos-ci.md) has
the mechanism (use it for every new macOS job) and how to turn it on again. A harness that looks for defects has a `--self-test` that plants
each kind of defect and fails unless it is found; CI runs it next to the
harness. Add the plant when you add a check.

No script deletes recursively by itself. A shell script calls
`scripts/remove-tree.sh` (and has `set -u`), a Python script `remove_tree`
of `scripts/scratch.py`: both remove a path only below the directory of
temporary files or `target/`, or below a directory the caller names, and
never an empty path, the current directory, this repository or a checkout.
`rm -rf "$work"` with `work` empty after a failed `mktemp` (a full disk)
once removed a checkout. Rust and JavaScript delete recursively in test code
only, as often per file as `scripts/recursive-deletes.txt` lists; read a new
site before counting it. `scripts/check-recursive-deletes.py` (CI, with its
`--self-test`) fails on anything else.

## Conventions

- **One implementation.** The compiler tools and the developer tools (LSP,
  diagrams, formatter, Python bindings) share the lexer, parser, AST and
  analysis crates. Fix the shared crate; do not fork or copy it.
- **Port, don't reinvent.** Generators follow the structure and names of the
  Scala sources (snake case), so that a reader can put both side by side. Name
  the Scala file a module ports in its module doc comment.
- **Output goes through `fpp_codegen`.** Generators build `Line`s and write
  them once; no ad-hoc string concatenation of indentation.
- **Errors** are diagnostics (`fpp_core::Diagnostic`) with the message text of
  the reference; the tool layer renders them in the reference format and stops
  at the first one. See "Errors and locations" in ARCHITECTURE.md.
- **Unimplemented means an error.** Return `ToolError::NotImplemented`; never
  succeed without doing the work.
- **Scala collections.** Where the reference iterates over a `Set` or `Map`
  and the order reaches the output, order the elements with `fpp_scala` and
  cite the Scala site; add the site to
  [docs/SCALA-COLLECTIONS.md](docs/SCALA-COLLECTIONS.md), which lists them all.
- Small focused modules, doc comments on public items, no dead code, no
  `unsafe`, tests next to the code (`#[cfg(test)]`). The one exception to "no
  `unsafe`" is `fpp_python` (`noderef.rs`, `ir_core.rs`): a Python object
  holds a pointer into the immutable AST that it keeps alive, which PyO3
  cannot express as a borrow. Each use there has a `SAFETY` comment; do not
  add `unsafe` anywhere else.
- Stay inside the files of your unit (ownership map in ARCHITECTURE.md). A
  change to a shared file goes in a small PR of its own.
- Synchronize with fpp-tools by merging (`scripts/sync-fpp-tools.sh`), and land
  that PR with a merge commit so the upstream history stays reachable.
