# Scripts

Every script says what it does and how to call it in its first lines; this
is the index (CI fails when a script is missing from it). Run them from the root of the repository. [AGENTS.md](../AGENTS.md)
describes the workflows that use them.

## The reference (Scala) tools

| Script | Purpose |
| --- | --- |
| `reference.sh` | the pinned nasa/fpp commit and version, the pinned release of the JDK, and the launchers of the reference tools, which refuse another release (sourced by the others) |
| `check-reference-jdk.sh` | fail unless the Java runtime of the reference tools is the pinned release; called by every script that compares with the reference or generates expected output |
| `fetch-reference.sh` | download `fpp.jar` of the pinned commit into `target/reference/bin` |
| `build-reference.sh` | build that jar from `reference/fpp` (JDK >= 23, sbt) |
| `fetch-reference-jdk.sh` | download Temurin of the pinned JDK release from its GitHub release, checksum-verified; the workflows install the JDK of the reference jar with it |
| `fetch-reference-graalvm.sh` | download the GraalVM of the pinned JDK release, which builds the native image |
| `build-reference-native.sh` | build the native image of the jar (GraalVM), the baseline of the benchmarks |
| `check-charsets.sh` | regenerate the table of Java character sets of `fpp-from-xml` |
| `check-jdk-probes.sh`, `charset-provenance.py` | `fpp-from-xml` against what the Java runtime does (`jdk-probe/`) and against public mapping tables |
| `check-native-encodings.sh` | the character sets of the locale (`fpp/src/native_encoding.rs`) against the Java runtime: the bytes of every character as a file name and on a stream, and what random bytes decode to |

## Conformance

| Script | Purpose |
| --- | --- |
| `conformance.py` | run the reference suites and the supplemental tests; the ratchet |
| `upstream-tests.sh` | `compiler/test` of nasa/fpp, unmodified, with the fpp-rust tools in `compiler/bin`; fails unless the lines `PASSED` are as many as the tests of `conformance/manifest.txt`, per tool, and on a group that skips its tests (but `lib/test/codegen/CppWriter`, which needs `scalac` and tests no tool) |
| `test-upstream-tests.sh` | `upstream-tests.sh` itself: it fails with a tool that does nothing and without the Python package `jsonschema` |
| `check-reference-current.sh` | exit 1 when `main` of nasa/fpp is ahead of the reference pin, 2 when its head cannot be read (scheduled: `.github/workflows/reference-current.yml`, which opens or updates an issue of this repository; GitHub disables the schedule after 60 days without activity in the repository) |
| `reference_suites.py` | run the `run` scripts of the reference in a scratch copy (module) |
| `supplemental.py` | run the supplemental tests, or regenerate their expected output from the reference tools |
| `native-options.py` | run the tests of the run-time options of the native image (`tests/native-options`), or regenerate their expected output from the native executable of the pinned `fprime-fpp` release; `--self-test` |
| `vacuous.py` | find the tests that a tool doing nothing passes (module) |
| `ratchet.py` | the list of known failures and the rules on it (module) |
| `base-ratchet.sh` | run the conformance check of this tree with the Python modules of the base commit, so that one change cannot weaken the ratchet and lose a test |
| `test-ratchet.py` | mutate a test and require that the ratchet reports it |
| `check-case-collisions.py` | fail if two paths differ only in case or in the normal form of Unicode (one vanishes on macOS and Windows) |
| `check-recursive-deletes.py` | fail on a recursive delete (`rm -r`, `find -delete`, `git clean`, `shutil.rmtree`, `remove_dir_all`) outside the two helpers below and the counted test code of `recursive-deletes.txt`; `--self-test` plants each kind (CI) |
| `in-folding-directory.sh` | run a command with `FPP_TEST_TREES` in a directory of ext4 that folds the case and the Unicode form of names (Linux, `sudo` for the mount): the tests of `fpp_lsp_server/tests/real_paths.rs` that need one file under two spellings |
| `reported-errors.py` | `fpp-query` and the Python bindings report the one error that the reference reports, at its place, on the planted cases of the server tests and on `tests/reported-errors/extra`; `--scala` checks `tests/reported-errors/expected.tsv` against the reference tools, `--update` writes it from them |
| `remove-tree.sh`, `scratch.py` | the only recursive deletes of the shell and Python scripts: a path is removed only below the directory of temporary files, `target/`, or a directory the caller names or marked; never an empty path, the current directory, the repository or a checkout |
| `coverage.sh`, `coverage-summary.py` | line coverage per crate under the tests, and its floor; removes its profiles (`target/*.profraw`, tens of gigabytes) and its instrumented builds when it ends, fails or is interrupted |

## Differential tests against the reference tools

| Script | Purpose |
| --- | --- |
| `differential.sh` | one command line through both implementations, everything compared |
| `test-differential.sh` | tests of `differential.sh` itself |
| `test-differential-corpus.sh` | tests of `differential-corpus.py` itself |
| `test-workflow-lint.sh` | tests of the workflow lint: planted invalid workflows (`tests/workflow-lint`) fail, with shellcheck and pyflakes at work |
| `differential-cli.sh` | usage text and option errors of every tool |
| `ci-differential.sh` | one part of the Differential check of CI: which of these scripts it runs, on what |
| `differential-errors.sh` | the error paths of `fpp-check` and `fpp-to-cpp` on generated invalid models |
| `differential-wrong-kinds.py` | `fpp-check`, `fpp-locate-defs`, `fpp-locate-uses` and `fpp-depend` against the reference on every use written with the name of a definition of every kind, state machine members included (2,868 models; in the `errors` part of the Differential check with 500 mutants) and on seeded token mutants of the reference models (`--mutants N`); fails also when the reference throws at a site that `docs/scala-crash-sites.tsv` does not list as reached |
| `differential-pass-boundaries.py` | `fpp-check` against the reference on an error of each pass of the semantic check, alone and before an error of each later pass (325 models) |
| `mutate-stops.py` | Removes each call of `Analysis::stop_after_error` in the crate `fpp_analysis` alone and requires that the test of its effect named in the script fails by name without it; fails when a stop has no such test |
| `check-no-raise.py` | fails when a crate of the developer tools (`fpp_diagram`, `fpp_query`, `fpp_format`, `fpp_python`, `fpp_lsp_server`) can end with an exception of the reference: a `ReferenceCrash` of the analysis is raised by the compiler tools only (in the `errors` part of the Differential check) |
| `model-sizes.py` | generates valid models with every number that the user writes at 0, 1, 2^16, 2^31 - 1 and beyond (`--generate`, `--check tests/model-sizes`); `--developer-tools` runs `fpp-diagram`, `fpp-query` and `fpp-format` on each within a limit of memory and time; `--reference` compares the compiler tools with the jar and the native image of the reference and fails when the reference runs out of memory on a model that `tests/model-sizes/reference-out-of-memory.txt` does not name (`--shard I/N`; scheduled: `.github/workflows/model-sizes.yml`; `docs/MODEL-SIZES.md`) |
| `differential-long-lines.py` | every compiler tool that reads a model against the reference on an error on a source line of 239 to 100,000 characters and in a definition of 200 lines: the compiler tools print the line whole, only the developer tools cut it. In the `errors` part of the Differential check |
| `differential-xml-buffers.py`, `differential-xml-charsets.py`, `differential-xml-charset-names.py` | `fpp-from-xml` around the read buffers of Xerces, in multi-byte character sets, and under every character set name and alias of the Java runtime |
| `differential-xml-charset-names.py` | one document for every charset name and alias that the Java runtime lists (and the names that only Xerces knows), declared in `encoding="..."`: which names `fpp-from-xml` accepts and what it reads must be what the reference does |
| `differential-xml-generated.py` | `fpp-from-xml` on the seeded documents of `xml-generators/` (XML syntax, F Prime XML semantics, malformed multi-byte input: the generators of the fifth review; `attributes.py`: tabs and line ends in attribute values of XML 1.0 and 1.1, of the sixth; `identifiers.py`: line ends and `|` in the attributes that become names of FPP, of the seventh) |
| `test-differential-xml.sh` | the scripts of the `xml` part themselves: each must fail on a planted defect (a tool that prints nothing; the real tool with one more line feed) |
| `ci-locales.sh` | in CI on Linux, installs what `localedef` makes the locales of the tests from, and the locales of the supplemental tests `locale_case_*` |
| `differential-locales.py` | every tool in locales made with `localedef` (ISO-8859-1, EUC-JP, German in UTF-8; Turkish, Azerbaijani and Lithuanian, whose upper case differs) and in `C`, with a category or a locale that is not installed and with another `locale` first on `PATH`; `--system`: in the locales that the system ships (macOS), on the inputs of `locale-cases/`: arguments, file names and output in the character set of the locale, names in the case of its language, and the environments from which the Java runtime takes the language; both forms also run the supplemental tests of `conformance/platform-differentials.txt` against the reference on the platform of the run; the cases of the declared deviation (messages of the XML parser, HISTORY.md) are known beforehand and counted: each must differ in the text of the message only, with ours the message that the reference prints with `-Duser.language=en`, and no other case may differ; `--self-test` shows that a tool that ignores the locale or its language is reported, that the deviation admits nothing else, and that the comparison, run as CI runs it on tools that print one word, reports every case and every listed test |
| `differential-no-locale-utility.py` | every tool on a system without `/usr/bin/locale`, made in a mount namespace (`sudo unshare -m`) with an archive of two locales and one locale in a directory: a locale of the archive, of the directory, hidden by `LOCPATH`, not installed and named UTF-8, one category not installed; `--self-test` shows that a tool that trusts the name of a locale is reported |
| `differential-locale-lookup.py` | the lookup of locales of the tools (`fpp/src/locale/glibc.rs`, through the example `locale-probe`) against the utility `locale` of the C library, in a mount namespace: seeded directories of locales (names with and without territory, character set and modifier; categories missing, cut short or of another locale), an archive, and environments that name locales in every spelling, with aliases and with `/`; `--self-test` requires that a lookup that trusts the name is reported |
| `macos-languages.sh` | on macOS: sets the preferred languages (`AppleLanguages`) and the region (`AppleLocale`) of the user in turn, records the default locale of the Java runtime and its upper case in each (`jdk-probe/LanguageProbe.java`) and compares `fpp-check` of the reference and ours on a model whose error depends on the upper case; puts every file of settings that it touches back byte for byte and fails if one is not as it was (`macos-settings.sh`); fails where they differ (job `Locales (macos)`) |
| `macos-in-state.sh` | on macOS: runs a command with `AppleLanguages` absent, an empty list or one language, and puts every file of settings back byte for byte (`macos-settings.sh`); exit status of the command, 1 if the settings are not as they were, 2 inside another script that changes the settings (refused, nothing changed) |
| `test-macos-settings.sh` | on any system, with stand-ins for the utilities of macOS: `macos-in-state.sh` makes a state and restores the start, refuses to run inside itself, and `settings_remove` does not take a recording that another run left (`settings_copies` of the environment); in the part `cli` of the Differential check |
| `macos-streams.sh` | on macOS: for each state of `AppleLocale` and `AppleLanguages` (absent, an empty list, values, a text in the file) and each environment (none, `C`, `POSIX`, a locale of every character set of the system, names without a character set, not installed; by `LC_ALL`, `LANG` and `LC_CTYPE`) records the character sets that the Java runtime starts with, the language of its default locale and the bytes that it writes (`jdk-probe/StreamProbe.java`) and compares the bytes that the reference tools and ours write for names that are not ASCII (three environments with an empty list are declared to differ and must: `declared`); `--record` measures the runtime alone, and its `record.txt` is the expected data of `fpp/tests/macos-streams`; puts the settings back as above (job `Locales (macos)`) |
| `differential-corpus.py`, `differential-syntax.py`, `differential-cpp-corpus.py` | the analysis tools, the syntax tools and `fpp-to-cpp` on every file of a corpus |
| `differential-docs.py` | the FPP examples of the user's guide and the specification of the reference: the rule of the guide's `check.do`, and every block against the reference tools |
| `differential-supplemental.sh`, `differential-generated.sh` | `fpp-to-dict` and `fpp-to-layout` on the supplemental tests and on generated models |
| `differential-dict-layout-locales.py` | `fpp-to-dict` and `fpp-to-layout` on directory names, file names and text outside the character set of the locale, in 19 locales (UTF-8, `C`, none, not installed, ISO-8859-1, ISO-8859-15, EUC-JP, GB18030, no `locale` utility): what is written, created and deleted; `--self-test` shows that a tool that ignores the locale is reported |
| `differential-input-shapes.sh` | the tools on standard input that is closed, write-only, a directory or the null device, on `/dev/zero` and on a valid model of more than 16 MiB (job "Conformance", every platform) |
| `differential-oversized.sh` | `fpp-to-dict` at the lengths where the reference cannot print a dictionary (needs 26 GB; not run by CI) |
| `differential-node-ids.py`, `differential-entry-hashes.py`, `differential-semantic-oracles.py` | the Scala hash codes that decide the order of output (`scala-oracle/`) |
| `scala_oracle.py` | what these share: running an oracle, telling a rejected model from a failed run, retrying and keeping the evidence |
| `fuzz-syntax.py` | syntax errors on mutated sources: random, each token deleted, the file cut at each token, each token changed, sequences of lexer errors (`--lexer-errors`), pairs of included files (`--lexer-includes`), every character class (`--code-points`); `--productions` takes the sources of `syntax-productions.txt` |
| `java-identifier-part.py` | writes the table of the characters Java takes as part of an identifier (`fpp_lexer/src/identifier_part.rs`); `--check` compares it with the Java runtime |
| `production-coverage.py` | those sources, `tests/corpus/syntax-productions-vectors` (vectors, which the pinned reference does not have) and their mutants run every call of the grammar and tell every commit from its absence, but those of `conformance/unobservable-commits.txt` |
| `test-syntax-differential.sh` | plant a defect in the error selection of the parser, in each grammar area, and require that the check above reports it |
| `audit-scala-collections.py` | the hashed collections of the reference against `docs/SCALA-COLLECTIONS.md` (`scala-audit/`) |
| `scala-crash-sites.py` | the partial operations of the reference (from its bytecode) against `docs/scala-crash-sites.tsv` and `docs/SCALA-CRASH-SITES.md`; generates `docs/CRASH-REACHABILITY.md` (`--write`) |
| `panic-audit.py` | count the `panic!`, `unreachable!`, `.expect(` and `.unwrap()` sites of production code per crate (the table of `HISTORY.md`); `--check` fails on a site without a message |

## F Prime (`fprime/`, see [docs/FPRIME.md](../docs/FPRIME.md))

| Script | Purpose |
| --- | --- |
| `fprime/pins.sh` | the pinned nasa/fprime commit and `fprime-fpp` version |
| `fprime/checkout.sh` | check out F Prime at the pin and apply `fprime/patches` |
| `fprime/wheel.sh`, `fprime/wheel-version.sh` | build the `fprime-fpp` wheel; the version its tools report |
| `fprime/check-implementation.sh` | which `fprime-fpp` an environment builds with: fpp-rust or nasa/fpp (pip cannot tell) |
| `fprime/check-junit.py` | fails unless the JUnit report of the Ref integration tests has tests and none failed or was skipped (`--self-test`) |
| `fprime/failures.py` | the compiler errors of a build log, in a form that builds with two tool sets share (`--self-test`) |
| `fprime/compare-failures.sh` | a build of F Prime may fail to compile only as it does with the reference tools (`FPRIME_KEEP_GOING=1` of `build.sh`; `--self-test`) |
| `fprime/v4-types.sh` | compile the C++ of vector and range types with the headers of F Prime and run a program on the types ([docs/V4.md](../docs/V4.md)) |
| `fprime/build.sh` | build F Prime with the tools on `PATH`; collect generated files and tool runs |
| `fprime/project.sh` | make a project outside the F Prime repository (the build `project`) |
| `fprime/compare.sh` | compare two collections byte for byte (fpp-rust with the reference, and with the `fprime-fpp` release) |
| `fprime/bench.py`, `bench-syntax.py`, `gen-ring-topology.py` | timings ([docs/BENCHMARKS.md](../docs/BENCHMARKS.md)) |
| `bench-from-xml.py` | time and peak memory of `fpp-from-xml` on three large documents (valid, mostly comments, rejected at its end), against the reference on the JVM (`--gate`) and its native image (`--native DIR --gate-native`), within the limits of the script for each document; a tool that cannot be started is an error |

## Developer tools and maintenance

| Script | Purpose |
| --- | --- |
| `lsp-smoke.py`, `lsp-fuzz.py`, `lsp-lifecycle-fuzz.py` | the language server on the Ref deployment; on half-typed input; on files opened, edited, deleted and reopened (`--self-test`: it fails on planted faults) |
| `python-fuzz.py` | the Python bindings on half-finished and very long input |
| `lsp-attacks.py` | the supervisor of the language server under thousands of worker restarts (descriptors, threads, memory), a removed program, an address-space limit and a starved processor |
| `lsp-restart.py` | the language server is the same process (identifier, streams, arguments, status, signals) however it is started: by absolute or relative path, through a link, from `PATH`, by Node, as the entry point of a wheel (`--server`); on macOS the supervisor and its worker have `MallocLargeCache=0` and the compiler tools do not |
| `lsp_answers.py` | the answer of the language server to a request of a script: an error ends the script, unless the request is one that the server must refuse; `--self-test` (CI) requires every script that frames a message to call it |
| `lsp-wrong-answers.py` | the scripts that drive the language server (`lsp-smoke.py`, `lsp-fuzz.py`, `lsp-lifecycle-fuzz.py`, `lsp-attacks.py`, `lsp-restart.py`, `lsp-diagnostics-vs-check.py`), each on a server that is a proxy which changes the answers (eight plants: hover, definition, references, completion, document symbols, semantic tokens, a diagnostic dropped, a diagnostic added): a script passes on the real answers and fails on every plant that changed a message. Each script asks the server a known model first (`lsp_answers.known_model`, answers written by hand); `--self-test` (CI) checks the proxy |
| `mutation-survivors.py` | the mutants of `fpp_format` and `fpp_lsp_parser` that no test of their crate sees (`cargo mutants`, every week: the workflow `Mutants`), against `conformance/mutation-survivors.txt`: a survivor that is not listed fails, and so does a listed mutant that is caught; `--base REF` (the Conformance job) fails on a line that the base has not, so the list only shrinks |
| `lsp-diagnostics-vs-check.py` | the first error that `fpp-check` reports is the first diagnostic the language server publishes for the same model, on every model of the supplemental tests and the reference suite; `--known FILE` lists the models that cannot be checked, `--unexpanded FILE` those in which the server alone reports an error, in a template that is never expanded |
| `check-large-modules.py` | every Rust module over 1,500 lines is named in the known technical debt of `STATUS.md`; `--self-test` |
| `lsp-diagnostics-vs-check.py` | the first error that `fpp-check` reports is the first diagnostic the language server publishes for the same model, at the same line and column, on every model of the supplemental tests and the reference suite; `--known FILE` lists the models that cannot be checked, `--unexpanded FILE` those in which the server alone reports an error, in a template that is never expanded |
| `lsp-requests-vs-scala.py`, `scala-oracle/UseDefs.java` | every request that the language server advertises, on every model of the reference and supplemental tests and of F Prime (`--fprime`), against what the reference resolves (`docs/lsp-oracles.md`) |
| `planted-errors.py` | writes the cases of the planted-error sweep of the language server (`fpp_lsp_server/tests/models/planted/cases.tsv`) from what the reference reports for each error class of its `fpp-check` tests and of the supplemental ones; `--check` (CI) fails when the file is not what the reference gives |
| `typing-prefix-sweep.py` | the errors that the language server publishes while a text is being typed, against the reference: the unfinished definitions of `tests/typing-prefix/shapes.json` (`--shapes`; `--update` writes their expected errors from the reference), units of F Prime typed token by token (`--fprime`), and models that end at each of their tokens (`--files`). CI: workflow `typing-prefix-sweep.yml`, a sample on every pull request and all of it weekly |
| `server-fixtures.py` | checks the fixtures of the tests of the language server against the reference `fpp-check`: of `tests/models/edits`, `before` is refused, `after` and `formatted` are accepted; of `tests/models/independent`, `each` and `expected` are what the reference reports. of `tests/models/syntax-and-analysis` and `tests/models/lost-name`, `expected` is what `fpp-syntax` and `fpp-check` report, and the valid model of `lost-name` is accepted. `--update` writes the files of `independent`, `syntax-and-analysis` and `lost-name` |
| `mermaid-parse.sh` | Mermaid, at the version of `editors/code`, parses the state-machine diagram of every model and of every word of its state grammar |
| `check-merge-head.py` | the checks of a head before a merge: a cancelled job is no run, and a job is named by its runner; macOS is required only with the repository variable `MACOS_CI` (`docs/macos-ci.md`); a skipped job passes only when it is in the script's list of jobs skipped by design, and `--self-test` (CI, with the workflow lint) fails unless that list is the jobs of the workflows that have a condition (other than "not in `fprime-community/fpp-tools`", which holds here); both ways (every listed name is such a job, every such job is listed); `--event pull_request` (the head of a pull request) or `--event push` (the merged commit) is required: every job of every workflow that starts for that event and the changed files must have a check, and a job whose condition holds for the event must have run, not been skipped; run it from a checkout of the commit; by hand, never pipe it: its exit status is the verdict; `--post` (workflow `Merge head`, at the end of every workflow of a commit) writes the verdict as the commit status `Merge head`, which `main` requires, so every job of every workflow gates a merge |
| `check-platform-legs.py` | the weekly legs of Linux aarch64 that STATUS.md states (editor requests against the reference, editor sweeps of the supplemental models) are in `devtools.yml`; `--self-test` (CI) removes each and requires the refusal |
| `check-reference-native.sh` | fails unless the native image of the reference in a directory (default `target/reference/native`) was built from the pinned commit; called by every script that builds or takes that image, so an image left in `target/` when the pin moves is refused |
| `check-macos-tests.py` | the table of `docs/macos-tests.md` is the tests that are compiled for Linux only (any `cfg` that names Linux, on the test, its module or its file); fails when the two differ; `--self-test` checks the forms of the gate |
| `depth-bound.py` | every developer tool refuses input nested deeper than the bound with an ordinary error and accepts it at the bound, for each construct of `depth_shapes.py` (`--sizes at,over,limit`: at the bound, one over, a file of 16 MiB); see `docs/depth-bound.md` |
| `depth_shapes.py` | the nestable constructs that `depth-bound.py` and the two scripts below generate (a module, not a command) |
| `measure-reference-depth.py` | the greatest depth of each construct that the reference accepts (native image, jar with `-Xss1g`); needs the reference tools |
| `depth-time-vs-reference.py` | time of the native image of the reference and of the Rust `fpp-check` at the same depth, per construct; needs the native image |
| `cargo-test-named.py` | runs a `cargo test` command and fails unless each test named with `--expect` printed `ok` (a filter that matches no test passes `cargo test` with "0 passed"), or fewer than `--min-passed` tests passed; `--lint` fails when a workflow runs `cargo test` any other way (`--no-run` apart); `--self-test` plants outputs and workflows (CI, with the workflow lint) |
| `check-path-filters.py` | fails when a `paths:` pattern of a workflow matches no tracked file, when `push` and `pull_request` have different patterns, or when a tracked file that the jobs name (directly or through the scripts and actions they name) starts the workflow under no pattern; what it does not find is in its text; `--self-test` plants six workflows (CI, with the workflow lint) |
| `plants.py` | puts each defect of `tests/plants/<group>/<name>.toml` back into the work tree, one at a time, runs the test named for it and restores the file; fails when a plant does not apply, does not build, when its test fails without it, when a required plant is not caught, or when the selection is empty (a group that is no directory of `tests/plants`, a shard outside `1/N` to `N/N` or with no plant); `--check-jobs` (CI) fails unless every directory of `tests/plants` is the `--group` of a job of `plants.yml` that the check `Plants` needs, with all its shards; a pending plant (no test yet, with its owner) that is caught is a warning; `--self-test` (CI, with the workflow lint); the `Plants` workflow runs every group |
| `check-pipes.py` | fails when a workflow, an action or a shell script that sets `pipefail` pipes into a reader that ends before its input (`head`, the `grep` family with `-q`/`-m`/`-l` or their long forms, `sed` that quits, `awk` that exits, `read`): SIGPIPE under `pipefail`; its text lists the forms it finds and those it does not, and it tests each form on every run (CI, with the workflow lint) |
| `test-reference-launcher.sh` | the launcher of the reference tools unsets `JDK_JAVA_OPTIONS`, `JAVA_TOOL_OPTIONS` and `_JAVA_OPTIONS` and passes `FPP_REF_JAVA_OPTIONS`; with a `java` that prints what it gets, so it needs no JDK (CI, with the workflow lint) |
| `fetch-actionlint.sh` | download the pinned `actionlint` for this platform (Linux and macOS, x86-64 and arm64) from its GitHub release, checksum-verified (CI, for the workflow lint) |
| `test-fetch-actionlint.sh` | `fetch-actionlint.sh` asks for the archive of each platform and refuses a wrong checksum; with a `uname` and a `curl` that stand in, so it downloads nothing |
| `check-job-timeouts.py` | fails unless every job of every workflow has `timeout-minutes` (CI, with the workflow lint) |
| `check-doc-links.py` | fails when a relative link of a tracked Markdown file names no file (CI, with the workflow lint); `--self-test` checks it on planted links |
| `test-each.py` | run every test of the workspace in a process of its own, as the `Test` step of CI does: a line when each starts and ends, its peak memory, and an end to a test that passes its time or memory bound (`--self-test`) |
| `limits.py`, `under-load.py`, `check-timing.py` | every limit of a script times `FPP_TEST_TIME_FACTOR`; run a command on a machine kept busy, with that factor (the `Load` workflow; `--self-test`); fail on a file with a clock that `docs/test-timing.md` does not name (`--self-test`) |
| `ci-watchdog.py` | run a command of CI under a watch on memory, processes and time, and end it with a log before the runner is lost (`--self-test`) |
| `robustness-soak.py`, `robustness_shapes.py` | the language server and the Python bindings on hostile input (the shapes of the reviews, special files, injected faults) under memory and time limits |
| `diagram-smoke.py`, `fpp_text_model.py`, `fprime_model.py` | diagrams of the Ref deployment, checked against an independent reading of the model |
| `wheel-smoke.py` | install a built wheel of a developer tool and run it |
| `package-vsix.sh` | build the VS Code extension with the language server |
| `release/binaries.sh` | build the executables of a release for this platform (on Linux for glibc 2.28) and pack them with LICENSE and NOTICE |
| `release/check-install.sh` | install the files of a release in a container that has nothing of this repository and run them (`release-artifacts.yml`) |
| `sync-fpp-tools.sh` | merge upstream fprime-community/fpp-tools |
