# Changelog

What changed, by unit, newest first. [STATUS.md](../STATUS.md) describes the
present state and lists the open items; history goes here and, with the
measurements, to [HISTORY.md](../HISTORY.md), so that an open item is not
buried in it.

## Developer tools (unit F)

| Pull request | What it did |
| --- | --- |
| close-out review, F1 and F6 | A member in error is left out alone: what imports an interface with a port in error keeps the other ports (`Analysis::takes_the_members_of`, which no longer leaves the importer out), and a topology with a port or a connection in error keeps its other ports and connections, with their direction and type (`Analysis::keeps_in_topology`). An enclosure without definitions that the parser closes (`ENABLE(`, `[2`) no longer makes the rest of the file text not read (`TextNotRead::elements`): the ports of the component keep their type in hover. `scripts/typing-prefix-sweep.py` requires the whole hover of a definition that the text not read does not touch. The bounds of lost answers are 1,054 (reference models, was 1,416) and 311 (F Prime, was 661). |
| close-out WP-4 | One rule for the errors a tool reports, `fpp_core::ReportedErrors`: the first error, or every invalid token of the first file that has one, as the reference. `fpp-check` and the other compiler tools, `fpp-diagram`, `fpp-query`, the language server and the Python bindings all ask it; `fpp-query` and the bindings reported what followed from the first error. `Diagnostic.display` of the bindings has the line and column of `fpp-check`. `Analysis.errors_outside_the_rule` is no longer in the bindings (it counted for the editor). `scripts/reported-errors.py` and `fpp_python/tests/test_reported_errors.py`: 418 models against `fpp-check`, `fpp-syntax` and `fpp-syntax -e` of the reference. |
| close-out WP-9, macOS run | The path identity never opens what is not a regular file or a directory (a FIFO in the workspace stopped the server on macOS); a path that `realpath` does not resolve and that exists (`/.vol/<device>/<number>`) is asked of the system; what a directory folds is asked per property, letter case and form of Unicode (`uri::Folds`: a case-sensitive volume of APFS folds the form only). `scripts/in-folding-directory.sh` runs on macOS too, on the volume of the checkout. |
| close-out WP-9 | Path identity of the language server, `uri::Paths`, owned by the server and not the process: a path is resolved name by name as its directory stores it (case and normalization), so a file that is replaced or gone keeps one identity, and so does a name that was never on disk below a directory that folds names; `..` of a URI is taken after links; a file that is itself a link resolves `include` and locations against the directory of the link first, as `fpp-check`; a hard link that only the client names is the file found on disk; `/.vol` paths of macOS are resolved. Every member of type `Uri`, `DocumentLink.target` included, is answered in the spelling of the client, byte for byte, and a closed document keeps its name. Emacs names a project by its true name, so a project behind a link has one server. |

## Language server, formatter, editors (unit F)

| Pull request | What it did |
| --- | --- |
| close-out review, editors | VS Code: the views of the diagrams answer Fit and Center with where they look, and the end-to-end test looks there (a command that did nothing passed). A change from one diagram to another is not animated any more: the animation of sprotty could stop the view of components and topologies for good (`No such child`), about once in 150 changes at 60 frames per second. An included file (`.fppi`) is opened in the tests of VS Code and IntelliJ. The Emacs tests wait until Eglot has registered the server, and run in the `Load` workflow. |
| close-out, a name that is a keyword so far | `instance typeDemo` typed as far as `instance type` took definition, references and hover from every identifier of the topology around it (335 in topology Ref of F Prime). The recovery of the parser for the editor (`parse_with_missing_name`) now reads a keyword at a syntax error as the name when that repairs the error; the diagnostic stays. |
| close-out WP-8 (project configuration) | A locs file that `.fpp-lsp` names and that cannot be read is one stated state: no project, nothing reported, one message, read when it is there (it was a project without files: `symbol Fw is not defined` in every open file). `scanWorkspace` reads the files that an ignore file names (not hidden ones, as before). `--generate-config` finds `settings.ini` in a directory above. `fpp/reloadWorkspace` refuses parameters other than none, `null` and `{}`. |

## Reference pin (unit P)

| Pull request | What it did |
| --- | --- |
| pin at `3dc4831` | The reference moved from nasa/fpp `55fe3cc` to `3dc48312f` (annotations on the connections of a direct graph, nasa/fpp #1190): parser, syntax tree, Scala hashes and the FPP writers follow; jar release `reference-3dc4831`; every supplemental `expected/` regenerated; 489 supplemental tests `connann_*` for the new syntax; CI runs `compiler/test` of nasa/fpp unmodified (`scripts/upstream-tests.sh`), compares the examples of the user's guide and the specification with the reference (`scripts/differential-docs.py`), and a scheduled workflow fails when `main` of nasa/fpp is ahead of the pin. |
| review follow-up (harness) | `scripts/upstream-tests.sh` fails unless every test of `conformance/manifest.txt` prints `PASSED`, per tool, and on a group that skips its tests (allowed: `lib/test/codegen/CppWriter`, which needs `scalac`); `scripts/test-upstream-tests.sh` tests it. `scripts/differential-docs.py` also compares the three listings of the guide headed `[source.fpp]`. `conformance/vacuity-floor.txt`: half of the new supplemental tests of a family must be real passes. The stale-pin workflow opens or updates an issue, and tells an unreadable head (exit 2) from a moved pin. docs/BENCHMARKS.md measured again at `3dc48312f`, with peak memory. |
| pin at `8677d76` | The reference moved from nasa/fpp `3dc4831` to `8677d76` (`v4.0.0a3`: the section `componentInstances` of the dictionary, nasa/fpp #1205): `fpp-to-dict` writes it and the Python bindings expose it; jar release `reference-8677d76`; every supplemental `expected/` regenerated (609 tests changed: 125 versions, 484 dictionaries with the new section); 15 supplemental tests `fpp-to-dict/compinst_*`. The wheel is `4.0.0a3+rust.1` and the pinned nasa/fprime commit `93b672bac7`, which pins that release: the patch of `Svc/CmdDispatcher` and `scripts/fprime/compare-release.py` are gone, and the F Prime workflow compares with the release byte for byte. First real firing of the stale-pin workflow (issue #148). |
| review follow-up (tests) | 9 supplemental tests `fpp-to-dict/connanndict_*`: the models of the 7 vacuous `connann_*` tests as deployment topologies, for which the reference writes a dictionary, and two errors of a deployment with a template. |

## `fpp-to-dict` and `fpp-to-layout` (unit D)

| Pull request | What it did |
| --- | --- |
| sixth external review | The locale findings were closed by #121's shared locale layer (`fpp_core/src/native_path.rs`) but for one case, fixed here: a locale whose character set cannot be asked for (no `locale` utility on `PATH`) is read from `LOCPATH` or its name, else taken for US-ASCII, so no directory is made that the user did not name. `scripts/differential-dict-layout-locales.py` (19 cases in 19 locales) replaces `differential-layout-locale.sh`. The launchers of the reference tools refuse a JDK other than the pinned one. `pyflakes` on every Python file. Workflow `differential-oversized.yml`, on request. 103 `r6_*` supplemental tests. |
| #118 (fifth external review) | Oversized dictionaries end as the native image of the reference does; the JDK of the reference pinned to 25.0.5.1; `-XX:-UsePerfData` on every reference JVM; validity of generated models judged by Scala; typed errors in the encoder and the layout writer. |
| #107 (fourth external review) | Arrays as runs of an element; the generated differential repaired; path cases run live in a throw-away root. |

## F Prime integration, packaging, benchmarks, conformance ratchet (unit E)

| Pull request | What it did |
| --- | --- |
| fifth external review | The wheel is `4.0.0a2+rust.1`: a plain `pip install` replaces the nasa/fpp package and the pin of F Prime keeps it; it has the command `fprime-fpp-implementation`. The Conformance job applies the ratchet of the base commit to the tree of the pull request. Weekly, the unit-test builds are compared on Linux aarch64 and macOS arm64 too. `Reference provenance` regenerates the supplemental tests in six shards. Every panic ends in one function of the tool layer. |
| fourth external review | Ratchet: a test that is a JVM stack-trace deviation on the base branch can no longer be deleted or made a known failure. `python3 -m pyflakes scripts` and a self-test of the workflow lint in CI. `scripts/fprime/check-implementation.sh` tells the wheel from the nasa/fpp package; the F Prime builds of CI require the right one. `fpp_core` hands out its context without `unsafe`, and a run inside a run no longer panics. Integration tests with the GDS on every push to `main`. Benchmarks against the native binary of the nasa/fpp 4.0.0a2 package as well. This file; open items first in `HISTORY.md`. |
| #111 | The F Prime comparison leaves out `DartConfiguration.tcl`, which names the host. |
| #109 (third external review) | Vacuity of reference tests measured against the old pin when the pin moves; new known failures shown in the CI summary; shellcheck and pyflakes on in the workflow lint; `scripts/README.md` as a checked index. Benchmarks against a native image of `55fe3cc`. One executable with launchers, a source distribution, `fprime_fpp.IMPLEMENTATION` and `FPP_COMMIT`. A project outside the F Prime repository built in CI; weekly integration tests with the GDS. The model patch is needed only under `-Wshadow -Werror`. |
| #96 (second external review) | The ratchet rejects a real pass that turns vacuous; the base commit defaults to the merge base. Unit-test builds compared in CI on Linux x86-64. The wheel compiles in `target/wheel`. `bench.py --replay` and alternating end-to-end runs. |
| #91 | The ratchet is `conformance/known-failures.txt`; passing tests are not listed, so pull requests that add tests do not conflict. |
| #80 (first external review) | `fpp-to-json` stub, `python -m fprime_fpp`, licence files; F Prime unit tests in CI; `compare.sh` fails on empty builds and compares permissions; reproducible wheel; shellcheck in CI. |
| #76 | Generated files compared with the reference on Linux aarch64 and macOS arm64; the macOS x86-64 wheel installed and run; the wheel reports `4.0.0a2`, which F Prime accepts without a warning. |
| #75 | The pass matrix is derived by every run, not checked in. |
| #61 | Supplemental test for names that shadow the named enumerations of component base classes. |
| #55 | The `fprime-fpp` wheel, the F Prime build and comparison scripts, the F Prime workflow, the benchmarks. |

Workflow runs made by hand after a merge, for jobs that pull requests do not
run, are linked in `HISTORY.md` ("F Prime builds").
