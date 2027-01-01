# Status

The current state of fpp-rust: what is done, on what it was verified, what
is open and what was not run. Three other documents hold the rest:

- [docs/DEVIATIONS.md](docs/DEVIATIONS.md): every declared deviation from
  the reference, with its exact condition.
- [HISTORY.md](HISTORY.md): the record by unit and external review, with the
  measurements. A statement there holds for the commit it names.
- [docs/CHANGELOG.md](docs/CHANGELOG.md): what changed and when.

## Pins

| What | Pin | Where |
| --- | --- | --- |
| Reference: nasa/fpp | `6bad79fb99ee5ffa432bcd2df2404a53e35cda5c` (branch `range-types-default`, not merged upstream; [docs/V4.md](docs/V4.md)) | `reference/fpp` (submodule), `scripts/reference.sh` |
| Native reference | `fprime-fpp==4.0.0a3`, and the native image built from the pin | `scripts/build-reference-native.sh`, `scripts/native-options.py` |
| Java runtime of the reference | JDK 25.0.5.1 | `scripts/reference.sh`, `scripts/check-reference-jdk.sh` |
| nasa/fprime (builds, per-directory differential, developer-tool tests, benchmarks) | `93b672bac7ebe329a6776f6053aedeb52f9cdd70` | `scripts/fprime/pins.sh`, the only pin of nasa/fprime |

The workflow `reference-current.yml` fails and opens an issue when nasa/fpp
`main` moves past the pin; AGENTS.md, "To move the pin", is the procedure.

## State per tool

| Tool | State |
| --- | --- |
| `fpp-check`, `fpp-depend`, `fpp-filenames`, `fpp-locate-defs`, `fpp-locate-uses` | complete |
| `fpp-syntax`, `fpp-to-fpp` | complete |
| `fpp-to-cpp` | complete |
| `fpp-to-dict`, `fpp-to-layout` | complete |
| `fpp-from-xml` | complete |
| `fpp` (the multi-tool), `fpp-to-json` (the migration message of nasa/fpp, status 215) | complete |
| Language server, `fpp-format`, `fpp-query`, `fpp-diagram`, Python bindings (fpp-tools) | on the same lexer, parser, AST and analysis; no reference to compare with |

## What is verified, and by what

The numbers are printed by the command named; they are not kept here.
`python3 scripts/conformance.py` prints the pass matrix per tool and writes
`target/conformance/summary.txt`; the Conformance jobs of CI show it.

| Claim | Check | Runs |
| --- | --- | --- |
| The test suites of nasa/fpp pass as written (1,093 tests) | `scripts/conformance.py`; `scripts/upstream-tests.sh` runs the `test` scripts of nasa/fpp themselves | every pull request: Linux x86-64, Linux aarch64 |
| No test is a known failure | `conformance/known-failures.txt` is empty; the ratchet of the base commit is applied to each pull request (`scripts/base-ratchet.sh`) | every pull request |
| Supplemental tests (expected output from the Scala tools at the pin; 785 of them compared without the frames of a JVM stack trace, `conformance/jvm-stack-traces.txt`) | `scripts/conformance.py`; the expected output is regenerated from the reference built from source | every pull request; regeneration weekly (`reference.yml`) |
| The run-time options of the native image (414 cases, expected output from the `fprime-fpp` executable) | `scripts/native-options.py` | every pull request, Linux x86-64 |
| Generated files of F Prime are byte-identical: framework and Ref with fpp-rust, the reference built from the pin and the `fprime-fpp` release | `fprime.yml`, `scripts/fprime/compare.sh` | every pull request: Linux x86-64, Linux aarch64; unit-test builds on Linux x86-64, on aarch64 weekly |
| F Prime unit tests and the Ref integration tests with the GDS pass with the fpp-rust tools (30 tests, none skipped) | `fprime.yml` | unit tests: every pull request; GDS: every push to `main`, weekly |
| No difference from the reference on the corpora, generated models, locales, command lines | the twelve parts of the Differential check (`scripts/ci-differential.sh`) | every pull request |
| The writers are correct | **the Conformance and Differential checks, not `cargo test`**: the unit tests of the writer crates do not see a wrong byte of output | every pull request |
| Faster than the native image | [docs/BENCHMARKS.md](docs/BENCHMARKS.md), [docs/PERFORMANCE.md](docs/PERFORMANCE.md); floors in `conformance/speed-floors.txt` | floors: every pull request; tables: by hand, Linux x86-64 |
| Dependencies have no open advisory, no yanked version and only allowed licences | `cargo deny` (`deny.toml`, `deny.yml`) | every pull request, weekly |

## Platforms

| Platform | State |
| --- | --- |
| Linux x86-64 | every check of CI |
| Linux aarch64 | on every pull request: build and tests, conformance, F Prime framework and Ref, the end-to-end checks of the developer tools, the diagnostics against `fpp-check`, the omit action against the reference, the depth shapes below the file limit, the wheels. Weekly (`devtools.yml`, `schedule`): the editor requests against the reference with the planted errors, the three editor sweeps of the supplemental models, the unit-test builds of F Prime. **Not run there**: Neovim, Emacs, IntelliJ, the static checks of VS Code, codegen drift, Mypy, coverage, the depth shapes at the file limit, the differential checks against the reference other than conformance. nasa/fprime itself does not compile one unit there (below) |
| macOS arm64 | **not run in CI**: the macOS jobs are kept and turned off behind the repository variable `MACOS_CI` ([docs/macos-ci.md](docs/macos-ci.md)). macOS is qualified by running these jobs on a macOS machine by hand, on the head of a pull request or the merged commit; such a run is a local run, never CI |
| macOS x86-64 | the wheel is built, installed and run under Rosetta when `MACOS_CI` is on; no F Prime build |
| Windows | the fpp-tools wheels (language server, formatter, query tool, Python bindings) are built, installed and run; the compiler tools are not built or tested there |

## Open items

Defects and work that is not done. A deviation that is declared and kept is
not here but in [docs/DEVIATIONS.md](docs/DEVIATIONS.md).

- **No release has been made.** The workflow `release-artifacts.yml`
  builds, checks and attaches the files of a release on a tag `v*`; run by
  hand it builds the same files as an artifact, without a tag or a release.
  The first tag waits for the owner.
- **nasa/fprime does not compile one unit of its unit-test builds on Linux
  aarch64** with GCC 13.3 (`Svc/Ccsds/CfdpManager/Engine.cpp:1220:61`,
  `-Werror=maybe-uninitialized`), with fpp-rust and with the reference
  alike. The weekly job compares the failures of the two and passes when
  they are the same ([docs/FPRIME.md](docs/FPRIME.md)). Not reported to
  nasa/fprime.
- **`test_dp_delete` of the Ref integration tests fails now and then**,
  with the reference tools as well (HISTORY.md, "F Prime integration").
  No retry is added.
- **The workflow files are not protected from the pull request that edits
  them**: `main` requires no review, so a pull request can change the step
  that applies the ratchet.
- **`Merge head` is reported, not required.** Every head gets the commit
  status `Merge head`: the verdict of `scripts/check-merge-head.py` on all
  its checks (`.github/workflows/merge-head.yml`). `main` requires the
  Conformance and Differential checks only, so a red job of the developer
  tools, the editors or the bindings does not block a merge.
  `scripts/check-merge-head.py` run by hand on the head is the gate before
  a release.
- **Oversized dictionaries are not compared in CI** (they need 26 GB;
  `differential-oversized.yml` is declared and has never run in CI; last
  run by hand in docs/DEVIATIONS.md).
- **The external review of the editor unit** (language server and plugins)
  is not closed.

## Declared limits of the language server and the developer tools

Kept on purpose; each is stated here because a user or a maintainer meets
it. The behaviour is in [docs/lsp-navigation.md](docs/lsp-navigation.md) and
[docs/lsp-robustness.md](docs/lsp-robustness.md).

- **Names are shown without `$`.** Hover, document symbols, diagram labels
  and ids, the output of `fpp-query` and the names of the Python bindings
  are the names of the model: a definition written `$state` is shown as
  `state`. Text that is written into a model is escaped: completion, the
  omit action, `fpp-to-fpp`, `fpp-locate-defs`; `fpp-format` and LSP
  formatting keep the tokens as written.
- **A definition that holds a member left out for its error has no
  diagram** (and no other answer made from the whole definition): the
  editor says nothing rather than draw a part. The diagram returns when the
  member is repaired. An error that leaves no member out (a parameter
  defined twice, a choice that no transition reaches) leaves the diagram:
  it is of the whole text.
  The definition is still named: completion offers it, hover describes
  it without what the error makes unknown (a value), and an instance has
  the ports of its component; a name that is half typed silences nothing
  else (`docs/lsp-navigation.md`, "An error somewhere else in the project").
  Not so through a topology: a topology with an instance that is left
  out is left out, and its ports (`port p = instance.port`) are unknown
  where another topology names them, until the error is repaired.
  A port in error of an interface, and a port or a connection in error
  of a topology, is left out alone:
  the other ports of what imports the interface, and of the topology,
  answer; and a member that is half typed (`async command ENABLE(`)
  takes no type from the hover of another port of its component.
  What one name cut in half still takes away on other lines, measured
  and bounded by `typing_tests.rs`: 1,054 answers at 816 places of the
  reference models (was 1,416) and 311 at 196 places of F Prime (was
  661); all are references on the other lines of the member that holds
  the cut, uses of the member in error itself, or ports reached through
  the definition in error (the ports of an instance whose definition
  holds the cut, those of a topology whose import is cut) (`docs/lsp-navigation.md`, "What a name that is half
  typed takes away").
- **Some text with two wrong brackets loses more answers than it has to**:
  an unclosed `(` in a range that is closed (`param R: U8 in [lo, (5]`) takes
  names of the rest of its component; a `[` closed by `)` in a size of several
  lines, before a default of several lines, takes those of the file; the
  parameters of a port after an unclosed `[` have no hover. 5,000 lines of
  `vector Z = <(1` take 7 s. All while the text is invalid.
- **A file included at n places answers for each inclusion**: references
  at a definition in it are those of every inclusion, hover names each.
- **One syntax error for each file and one analysis error are published**,
  the first of each, as `fpp-syntax` and `fpp-check` report them.
- **Files are identified by their real path.** The limits that remain (a
  file never opened outside the workspace folders, one file open under two
  names, case and NFC/NFD not tested on Windows) are in
  [docs/fpp-lsp-config.md](docs/fpp-lsp-config.md) and the plugin READMEs.
- **A link that changes while the server runs is seen at the next message
  of the editor** for a workspace folder and an open document, and at the
  next reload or notification of changed files for a link below a folder.
  An open document whose name is another file then takes the text of that
  file from disk when nothing in it was unsaved (its text was the text of
  its file when the editor last sent it, or was saved since); one with an
  unsaved change keeps the text of the editor. A directory put in the
  place of another under the same path follows the same rule; it is seen
  at the next message on Linux and macOS, at the next reload or
  notification of changed files on Windows.
- **The CLion smoke test of CI is run again, up to three times, only when
  Gradle reports its transform cache as modified** (`immutable workspace`
  in the log; the cache is removed first). Any other failure fails the
  job at once, and the log and results of every attempt are kept with the
  run.
- **The generators of the Python bindings have no measured coverage**:
  `fpp_python_bindgen` and `fpp_python_macros` run when `fpp_python` is
  built and are tested by pytest on the wheel, outside the instrumented
  run of `scripts/coverage.sh`; their floor in
  `conformance/coverage-floor.txt` is 0 (0 of 4,565 lines measured).
- **`scripts/check-pipes.py` does not find every reader that ends early**:
  its `NOT_FOUND` list names the forms it does not see (a reader inside
  `python -c`, `xargs`, a function, a variable, a command substitution).
- **The sweep of the supplemental models asks completion at one identifier
  in eight** (`SUPPLEMENTAL_COMPLETIONS` of
  `fpp_lsp_server/src/unrelated_error_tests.rs`; the choice is by a hash,
  the same on every run): 23 minutes instead of 154. Definition, hover and
  references are asked at every identifier, and the reference and F Prime
  sweeps ask completion at every identifier.
- **Three lower bounds of the sweeps were lowered** when the server began
  to publish only the first error and to draw no diagram of a definition
  with a failed member:

  | Bound | Was | Is | Where |
  | --- | --- | --- | --- |
  | diagnostics published over the models with a supplied name | 20 | 5 | `navigation_sweep_tests.rs`: one for each model |
  | diagrams answered over the reference models | 1,000 | 650 | `unrelated_error_tests.rs`, `the_reference_models` |
  | files of F Prime Ref with a diagram element | 101 | 97 | `unrelated_error_tests.rs`: the pin left out four components of Ref |

- **Tests bound processor time or compare two sizes, not wall-clock
  time**; the waits that remain end a hung test
  ([docs/test-timing.md](docs/test-timing.md)).

## Known technical debt

Not defects of output; found by the reviews and not changed.

- **`Analysis` has 30 public fields** (`fpp_analysis/src/analysis.rs`):
  every pass and every tool can write any of them. Making them
  `pub(crate)` with accessors touches the C++ writer, the bindings, the
  language server and the diagram generator.
- **Two binding tables are maintained by hand and are long**:
  `fpp_python_macros/src/sem_bindings.rs` (about 3,350 lines) and
  `fpp_python_bindgen/src/sem.rs` (about 2,750 lines); they should be split
  by area of the AST.
- **Three more modules are over 1,500 lines** (`scripts/check-large-modules.py`
  fails on one that is not named here):
  `fpp_lsp_server/src/navigation_sweep_tests.rs` (about 3,050 lines: three
  sweeps, their models and their helpers in one file),
  `fpp_python_macros/src/ast_bindings.rs` (about 1,650 lines) and
  `fpp_xml_fpp_writer/src/xml/charsets.rs` (about 2,500 lines, tables of
  character sets).
- **The oracle of `fpp_analysis/tests/integration.rs` is the
  implementation**: its `.ref.txt` files are written by `FPP_UPDATE_REF`,
  so these tests guard against change, not against error. The reference
  and supplemental suites cover the same analysis against the reference.
- **475 supplemental `fpp-check` tests are passed by a tool that does
  nothing** (valid models: empty output, status 0); they are counted as
  vacuous by every conformance run.
- **Panic sites**: about 400 `panic!`, `unreachable!`, `expect` and
  `unwrap` sites in production code. [docs/CRASH-REACHABILITY.md](docs/CRASH-REACHABILITY.md)
  classifies them; the whole-repository review reached none in 123,000
  model runs and did not audit that classification.
- **Parser unit tests that only check "parses"** test what the reference
  suites test as well.

## Not run, not verified

- macOS in CI (above); oversized dictionaries on macOS or aarch64.
- Benchmarks on any machine but one Linux x86-64 machine; no macOS or
  aarch64 numbers. A whole F Prime build is not measurably faster: C++
  compilation dominates it (docs/BENCHMARKS.md).
- In F Prime: FppTest with direct port calls (by hand only), the
  cross-compilation and embedded-platform jobs, the RHEL 8 build, the
  fprime-community reference projects, `fprime-bootstrap`, a build on
  macOS x86-64 or Windows.
- Codesets outside `fpp/src/native_codesets.txt`; a reference built with a
  JDK other than 25.0.5.1.
- The release workflow on a tag (only by hand, without a release).
