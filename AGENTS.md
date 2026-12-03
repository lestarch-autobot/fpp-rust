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
reference tools.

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
`target/conformance`. It prints passed/total per tool and fails if a test
listed in `conformance/baseline.txt` no longer passes.

```sh
python3 scripts/conformance.py                    # everything (a few seconds)
python3 scripts/conformance.py --tool fpp-check   # one tool
python3 scripts/conformance.py --update-baseline  # after making more tests pass
```

- The status of every test is in `target/conformance/results.txt`; the diff of
  a failing test is next to the test in the scratch copy, e.g.
  `target/conformance/fpp/compiler/tools/fpp-check/test/array/default_error.diff.txt`.
- When your change makes more tests pass, run `--update-baseline` and commit
  `conformance/baseline.txt` together with the new numbers in `STATUS.md`. The
  baseline only grows: never remove a test from it.
- Never edit the reference tests or their expected output, and never
  special-case a test input. If the reference looks wrong, match it and say so
  in `STATUS.md`.

## Differential testing against the reference tools

"Identical" means byte for byte: standard output, standard error, exit status
and generated files.

```sh
scripts/fetch-reference.sh       # pre-built fpp.jar -> target/reference/bin
scripts/differential.sh fpp-check model.fpp
scripts/differential.sh fpp-to-cpp -d out model.fpp
scripts/differential-cli.sh      # usage text and option errors of every tool
```

`fetch-reference.sh` downloads the jar built from the pinned commit (a release
asset of this repository, checksum-verified). To rebuild it from source instead
(JDK >= 23 and sbt), run `scripts/build-reference.sh`; if Maven Central
rate-limits the machine, point `~/.sbt/repositories` at a mirror and set
`FPP_SBT_FLAGS=-Dsbt.override.build.repos=true`. The wrappers pick the JVM from
`FPP_REF_JAVA`, then `JAVA_HOME`, then `PATH`.

To move the pin: update the submodule, `scripts/reference.sh`, rebuild and
publish the jar as a new release, and re-measure the baseline.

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
- Small focused modules, doc comments on public items, no dead code, no
  `unsafe`, tests next to the code (`#[cfg(test)]`).
- Stay inside the files of your unit (ownership map in ARCHITECTURE.md). A
  change to a shared file goes in a small PR of its own.
- Synchronize with fpp-tools by merging (`scripts/sync-fpp-tools.sh`), and land
  that PR with a merge commit so the upstream history stays reachable.
