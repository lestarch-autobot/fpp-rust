# Status

Measured with `python3 scripts/conformance.py` (the reference test suites of
nasa/fpp `55fe3cc`, run as written against `target/release`). Update this file
together with `conformance/baseline.txt` whenever the numbers change.

## Conformance matrix

| Tool | Passing | Total | State |
| --- | ---: | ---: | --- |
| `fpp-check` | 578 | 732 | wired to `fpp_analysis`; failures are listed under "Gaps" |
| `fpp-depend` | 0 | 76 | command line only (unit B) |
| `fpp-filenames` | 0 | 15 | command line only (unit B) |
| `fpp-from-xml` | 0 | 25 | command line only (unit D) |
| `fpp-locate-defs` | 0 | 5 | command line only (unit B) |
| `fpp-locate-uses` | 0 | 3 | command line only (unit B) |
| `fpp-syntax` | 5 | 28 | parses and expands; `--ast` output not implemented (unit A) |
| `fpp-to-cpp` | 0 | 138 | command line only (units C1–C3) |
| `fpp-to-dict` | 0 | 14 | command line only (unit D) |
| `fpp-to-fpp` | 0 | 15 | command line only (unit A) |
| `fpp-to-layout` | 5 | 29 | command line only (unit D); see the note below |
| **all** | **588** | **1080** | |

"Command line only" means: options, usage text, version and option errors match
the reference (checked by `scripts/differential-cli.sh` in CI), and running the
tool fails with `error: <tool> is not implemented yet in fpp-rust`, exit
status 1.

Notes on the numbers:

- A "test" is one PASSED/FAILED line printed by a reference `run` script.
- The 5 passing `fpp-to-layout` tests (`top_pattern/*`) pass for any tool: in
  those directories the reference `run.sh` defines functions under names that
  are not in `tests.sh`, so the default test runs the tool and compares
  nothing. This is the reference test suite as written; the tests carry no
  information until unit D makes the real ones pass.
- The reference `compiler/test` script also runs the Scala unit tests of the
  library (`sbt test`). They test Scala internals and have no counterpart here.
- Compiling the generated C++ against F Prime (the `check-cpp` scripts of the
  reference `fpp-to-cpp` tests) is not part of this matrix; it belongs to
  units C and E.

## Gaps of the fpp-tools crates versus the reference

Found while wiring `fpp-check` and `fpp-syntax`; each is work for the unit
named. The diff of every failing test is in
`target/conformance/fpp/compiler/tools/<tool>/test/**/<test>.diff.txt` after a
conformance run.

### Diagnostics (units A and B, with the foundation's `reference_emitter`)

fpp-tools diagnostics were designed for editors (primary message plus notes
and labelled spans); the reference prints a fixed text per error. The generic
rendering in `fpp/src/reference_emitter.rs` is right for the common cases (578
`fpp-check` tests) and wrong where the message structure differs:

- **Extra notes.** fpp-tools adds explanatory notes that the reference does
  not print, e.g. `note: array sizes do not match 2 != 3` after
  `cannot convert [2] Integer to array B`. There is no way yet to tell an
  editor-only note from a reference note.
- **Bare continuation lines.** The reference prints some second lines without
  `note: `, e.g. `value may not be negative`, or
  `try configuring your editor to convert tabs to spaces` after the tab note.
- **Inline locations.** For location-specifier errors (`spec_loc`, 18 tests)
  the reference prints `actual location is <path>` on one line; fpp-tools
  attaches a span.
- **Use-def cycles** (`cycle`, 9 tests; also `tlm_packets`): the reference
  prints `encountered a use-def cycle:` followed by one location block per use;
  fpp-tools reports a different structure.
- **Non-displayable types** (`array`, `struct`, `event`, `tlm_channel`, ...):
  wording, capitalization and order of the `because this type is not
  displayable` / `Type is defined here` blocks differ.
- **Different or missing errors.** In `interface/conflict_name`,
  `template/interfaces_arg_*` and `top_ports/implements_port_*` the reference
  reports an error where fpp-tools reports none or a different one. The
  `state_machine` directory (30 failures, the largest group) has not been
  categorized.
- Failing `fpp-check` tests per directory: state_machine 30, spec_loc 18,
  array 13, event 12, tlm_packets 10, cycle 9, struct 8, component 7,
  template 6, tlm_channel 5, param 5, component_instance_def 5, top_ports 3,
  interface 3, and 1–2 each in top_import, record, port_numbering,
  framework_defs, expr, enum, container, constant, command, type,
  instance_spec.

### Lexer and parser (unit A)

- **Syntax error text.** The reference prints the parser-combinator message
  (`unexpected token`, `identifier expected`, ...); fpp-tools prints
  `syntax error: ...` with `expected`/`got` notes.
- **Location of an error at the end of input.** The reference reports the
  position after the last token (`stdin:2.0` with an empty source line);
  fpp-tools reports `end of input`.
- **Lexer errors.** The reference reports every illegal character of a file
  (one error block each) before failing; fpp-tools stops at the first.
- **No AST writer.** `fpp-syntax --ast` and `fpp-to-fpp` need `AstWriter` and
  `FppWriter` (`fpp_fpp_writer`), which fpp-tools does not have (`fpp_format`
  formats the lossless tree; it is a different output).
- Include handling and template expansion exist (`fpp-syntax -e` runs
  `ExpandSyntaxAndEnterSymbols`); most of their tests need the AST writer, so
  their conformance is unmeasured.

### Analysis (unit B)

- `fpp_analysis` has dependency computation (`passes/compute_dependencies`)
  and used-symbol analysis, not yet connected to `fpp-depend`,
  `fpp-locate-uses`, `fpp-locate-defs` and `fpp-filenames`.
- The output of `fpp-check -u` (unconnected ports) is wired but unverified
  against the reference.

### Code generation (units C1–C3, D)

- fpp-tools has no code generators. `fpp_codegen` provides the shared line
  infrastructure; the generator crates are skeletons.

### Developer tools (unit F)

- `fpp_lsp_parser` is a second, lossless parser (shared lexer, separate
  grammar) used by the formatter and the language server. It must be kept in
  step with `fpp_parser`; there is no test yet that both accept the same
  inputs.
- The fpp-tools workflows (`python.yml`, `pip.yml`, the editor workflows,
  `release.yml`) are imported unchanged and still refer to upstream names
  (PyPI project, VS Code publisher, `master` branch filters).

### Command-line layer (foundation)

- `fpp::scopt` reproduces the scopt behavior that the differential CLI check
  exercises (help, version, unknown and repeated options, missing values,
  option groups, `--`). Combinations beyond that are unverified.
- The version string is the reference version (`v4.0.0a2-9-g55fe3cc69`) unless
  `FPP_VERSION` is set at build time; unit E decides the release value.
