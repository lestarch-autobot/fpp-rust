# Scripts

Every script says what it does and how to call it in its first lines; this
is the index. Run them from the root of the repository. [AGENTS.md](../AGENTS.md)
describes the workflows that use them.

## The reference (Scala) tools

| Script | Purpose |
| --- | --- |
| `reference.sh` | the pinned nasa/fpp commit and version (sourced by the others) |
| `fetch-reference.sh` | download `fpp.jar` of the pinned commit into `target/reference/bin` |
| `build-reference.sh` | build that jar from `reference/fpp` (JDK >= 23, sbt) |
| `build-reference-native.sh` | build the native image of the jar (GraalVM), the baseline of the benchmarks |
| `check-charsets.sh` | regenerate the table of Java character sets of `fpp-from-xml` |

## Conformance

| Script | Purpose |
| --- | --- |
| `conformance.py` | run the reference suites and the supplemental tests; the ratchet |
| `reference_suites.py` | run the `run` scripts of the reference in a scratch copy (module) |
| `supplemental.py` | run the supplemental tests, or regenerate their expected output from the reference tools |
| `vacuous.py` | find the tests that a tool doing nothing passes (module) |
| `ratchet.py` | the list of known failures and the rules on it (module) |
| `test-ratchet.py` | mutate a test and require that the ratchet reports it |
| `coverage.sh`, `coverage-summary.py` | line coverage per crate under the tests, and its floor |

## Differential tests against the reference tools

| Script | Purpose |
| --- | --- |
| `differential.sh` | one command line through both implementations, everything compared |
| `test-differential.sh` | tests of `differential.sh` itself |
| `differential-cli.sh` | usage text and option errors of every tool |
| `differential-corpus.py`, `differential-syntax.py`, `differential-cpp-corpus.py` | the analysis tools, the syntax tools and `fpp-to-cpp` on every file of a corpus |
| `differential-supplemental.sh`, `differential-generated.sh` | `fpp-to-dict` and `fpp-to-layout` on the supplemental tests and on generated models |
| `differential-node-ids.py`, `differential-entry-hashes.py`, `differential-semantic-oracles.py` | the Scala hash codes that decide the order of output (`scala-oracle/`) |
| `fuzz-syntax.py` | syntax errors on mutated sources |
| `audit-scala-collections.py` | the hashed collections of the reference against `docs/SCALA-COLLECTIONS.md` (`scala-audit/`) |

## F Prime (`fprime/`, see [docs/FPRIME.md](../docs/FPRIME.md))

| Script | Purpose |
| --- | --- |
| `fprime/pins.sh` | the pinned nasa/fprime commit and `fprime-fpp` version |
| `fprime/checkout.sh` | check out F Prime at the pin and apply `fprime/patches` |
| `fprime/wheel.sh`, `fprime/wheel-version.sh` | build the `fprime-fpp` wheel; the version its tools report |
| `fprime/build.sh` | build F Prime with the tools on `PATH`; collect generated files and tool runs |
| `fprime/project.sh` | make a project outside the F Prime repository (the build `project`) |
| `fprime/compare.sh` | compare two collections byte for byte |
| `fprime/compare-release.py` | explain the differences from the `fprime-fpp` release |
| `fprime/bench.py`, `bench-syntax.py`, `gen-ring-topology.py` | timings ([docs/BENCHMARKS.md](../docs/BENCHMARKS.md)) |

## Developer tools and maintenance

| Script | Purpose |
| --- | --- |
| `lsp-smoke.py`, `lsp-fuzz.py` | the language server on the Ref deployment; on half-typed input |
| `diagram-smoke.py`, `fpp_text_model.py`, `fprime_model.py` | diagrams of the Ref deployment, checked against an independent reading of the model |
| `wheel-smoke.py` | install a built wheel of a developer tool and run it |
| `package-vsix.sh` | build the VS Code extension with the language server |
| `sync-fpp-tools.sh` | merge upstream fprime-community/fpp-tools |
