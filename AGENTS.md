# Working in this repository

Read [ARCHITECTURE.md](ARCHITECTURE.md) first: it says where code belongs and
which unit owns which files.

## Setup

```sh
git submodule update --init      # reference/fpp: nasa/fpp at the pinned commit
cargo build --release -p fpp     # the compiler tools, in target/release
```

Rust stable (edition 2024) is the only requirement for building. Python 3 runs
the conformance harness. A Java runtime >= 23 is needed only to run the
reference tools. The `fpp-to-dict` reference tests need the Python package
`jsonschema` (`python3 -m pip install jsonschema`) to be counted.

## Checks (CI runs all of them)

```sh
cargo fmt --all -- --check
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace
cargo build --release -p fpp && python3 scripts/conformance.py
```

## Conformance: the reference test suites

`scripts/conformance.py` runs the test scripts of the reference
(`reference/fpp/compiler/tools/*/test/**/run`) exactly as written, with
`compiler/bin` pointing at our binaries, in a scratch copy under
`target/conformance`, then the supplemental tests. It prints the tests passed
per tool and fails unless the passing tests are exactly those listed in
`conformance/baseline.txt`.

```sh
python3 scripts/conformance.py                    # everything (a few seconds)
python3 scripts/conformance.py --tool fpp-check   # one tool
python3 scripts/conformance.py --update-baseline  # after making more tests pass
```

The files in `conformance/` make the numbers a ratchet (CI enforces each):

| File | Content | Rule |
| --- | --- | --- |
| `manifest.txt` | every test of the reference suites | a test that reports no result (its suite died) has failed; regenerated from a run of the reference tools, which must pass all of them |
| `baseline.txt` | the tests that pass | a regression fails, a pass that is not recorded fails, and a PR may not remove a test that the base branch lists |
| `vacuous.txt` | tests that a tool doing nothing passes (`scripts/vacuous.py`) | counted apart from the real passes; a test that no tool can fail is not in the baseline |

- When your change makes more tests pass, run `--update-baseline` and commit
  `conformance/baseline.txt`. The command refuses to drop a test; a test that
  is not in the baseline is a known failure.
- The pass matrix (tests passed per tool, real and vacuous apart) is derived:
  every run prints it and writes it to `target/conformance/summary.txt`, and
  the Conformance jobs of CI show it in their summary. It is not checked in,
  so do not copy its numbers into documents; name the commit when you quote
  them.
- Pull requests that add tests do not conflict: the lists hold one test per
  line, sorted, and `.gitattributes` merges them as a union (both sides' lines
  are kept). After a rebase or merge that touched `baseline.txt`, run
  `--update-baseline` again; it rewrites the file sorted and without
  duplicates. CI runs on the merge with `main`, so the ratchet is checked
  against the union.
- The status of every test is in `target/conformance/results.txt`; the diff of
  a failing test is next to the test in the scratch copy, e.g.
  `target/conformance/fpp/compiler/tools/fpp-check/test/array/default_error.diff.txt`.
- Never edit the reference tests or their expected output, and never
  special-case a test input. If the reference looks wrong, match it and say so
  in `STATUS.md`.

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
baseline (ids start with `supplemental/`). A supplemental test may be committed
before the Rust tool passes it; it then is not in the baseline: a known failure.
After moving the reference pin, run `--update` for all tests and review the
diff.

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
of a crate is below its floor in `conformance/coverage-floor.txt`. Use the report to find code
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
scripts/differential-supplemental.sh   # supplemental tests of fpp-to-dict and fpp-to-layout, live
scripts/differential-generated.sh      # fpp-to-dict and fpp-to-layout on seeded generated models
scripts/differential-corpus.py reference/fpp   # analysis tools on every .fpp below a directory
scripts/differential-cpp-corpus.py reference/fpp/compiler/tools   # fpp-to-cpp on every .fpp file
scripts/differential-node-ids.py reference/fpp   # node identifiers and Scala hashes of the syntax tree
scripts/differential-semantic-oracles.py tests/supplemental/fpp-to-dict   # symbols, implied uses, used symbols and their Scala hashes
scripts/audit-scala-collections.py --static      # calls of the reference that iterate over a Set or Map, against docs/SCALA-COLLECTIONS.md
```

`fetch-reference.sh` downloads the jar built from the pinned commit (a release
asset of this repository, checksum-verified). To rebuild it from source instead
(JDK >= 23 and sbt), run `scripts/build-reference.sh`; if Maven Central
rate-limits the machine, point `~/.sbt/repositories` at a mirror and set
`FPP_SBT_FLAGS=-Dsbt.override.build.repos=true`. The wrappers pick the JVM from
`FPP_REF_JAVA`, then `JAVA_HOME`, then `PATH`.

To move the pin: update the submodule, `scripts/reference.sh`, rebuild and
publish the jar as a new release, and re-measure the baseline. Then run
`scripts/audit-scala-collections.py` (JDK >= 25): it lists the lines of the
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
