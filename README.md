# fpp-rust

A native Rust implementation of [FPP (F Prime Prime)](https://github.com/nasa/fpp),
the modeling language of NASA's [F Prime](https://github.com/nasa/fprime) flight
software framework. The goal is a drop-in replacement for the `nasa/fpp` tools
that produces byte-identical output and runs much faster. Where it stands
against that goal, at nasa/fpp `6bad79f` (the branch `range-types-default`, on the way to
v4.0.0; [docs/V4.md](docs/V4.md)):

- In an F Prime build (framework, Ref, FppTest and their unit-test builds at
  nasa/fprime `93b672bac7`, the one pin of `scripts/fprime/pins.sh`) every
  generated file is byte-identical to that of the reference tools. See
  [docs/FPRIME.md](docs/FPRIME.md).
- The tool test suites of nasa/fpp pass as written (1,093 tests), and no
  test is a known failure
  ([conformance/known-failures.txt](conformance/known-failures.txt) is
  empty); `python3 scripts/conformance.py` prints the current counts.
- **Declared deviations.** On input that the reference handles, the output,
  the exit status and the files are those of the reference. Where the
  reference crashes or runs out of a resource of the Java runtime, fpp-rust
  differs on purpose: JVM stack frames are not reproduced, input that
  overflows the JVM stack is accepted, heap exhaustion gives the outcome of
  a reference with enough heap, the messages of the XML parser are English
  only, and the run-time options of the native image (`-Xmx`, `-XX:`, `-D`)
  are accepted and ignored. **[docs/DEVIATIONS.md](docs/DEVIATIONS.md)
  lists every one of them with its exact condition**; a difference that is
  not listed there is a defect.

The repository contains one implementation of the FPP front end (lexer, parser,
AST, semantic analysis) that serves both

- the **compiler tools**: `fpp-check`, `fpp-depend`, `fpp-filenames`,
  `fpp-from-xml`, `fpp-locate-defs`, `fpp-locate-uses`, `fpp-syntax`,
  `fpp-to-cpp`, `fpp-to-dict`, `fpp-to-fpp`, `fpp-to-layout` and the `fpp`
  multi-tool; and
- the **developer tools** of
  [fprime-community/fpp-tools](https://github.com/fprime-community/fpp-tools),
  from which this repository is forked: the language server used by the VS
  Code, IntelliJ, Neovim and Emacs plugins, the diagram generator behind the
  visualizers, the formatter, the query tool and the Python bindings. See
  [docs/fpp-tools.md](docs/fpp-tools.md), and
  [docs/developer-tools.md](docs/developer-tools.md) for installing them in
  editors and visualizers. The presets of `fpp-query` give the output of
  `fpp-filenames` except on a model with a template expansion: there they
  also name the files of the definitions the expansion contributes (which
  `fpp-to-cpp` writes), e.g. `AArrayAc.cpp`; see
  [fpp_query/README.md](fpp_query/README.md).

**Status:** every tool of nasa/fpp is implemented. [STATUS.md](STATUS.md)
has the current state: what is verified on which platform, what is open and
what was not run.

## Use in an F Prime project

fpp-rust installs as the pip package that F Prime pins (`fprime-fpp`), with
the same executables, and passes the tools version check of the F Prime
build. Take the wheel for your platform (Linux x86-64, Linux aarch64, macOS
arm64, macOS x86-64) from the artifacts of the latest
[F Prime workflow run](https://github.com/lestarch-autobot/fpp-rust/actions/workflows/fprime.yml)
on `main`, or build it with `scripts/fprime/wheel.sh`, then, in the virtual
environment of the project:

```sh
pip install -r fprime/requirements.txt       # as usual
pip install fprime_fpp-4.0.0a3+rust.*.whl     # replaces the nasa/fpp tools
fprime-fpp-implementation fpp-rust           # fails unless these tools are first on PATH
fprime-util generate && fprime-util build
```

**The wheel is numbered 4.0.0a3 and generates the code of nasa/fpp
`8677d76`**, the commit of that release (the local version label
`+rust.<n>` tells it from the nasa/fpp package; F Prime's pin
`fprime-fpp==4.0.0a3` accepts it). With it, `fprime-util` prints on each
build, and then builds:

```text
[WARNING] fprime-fpp has unexpected version. Expected: 4.0.0a3 found 4.0.0a3+rust.1
```

The nasa/fpp wheel does not cause that line; it is how a build says that it
runs fpp-rust. F Prime at `devel` builds with the wheel as it is, and the
generated files are those of the published 4.0.0a3 wheel.

The generated files of the F Prime framework, the Ref deployment and the unit
test builds are byte-identical to those of the reference tools at the pinned
nasa/fpp commit; CI checks it on every pull request (the framework and Ref
on Linux x86-64 and Linux aarch64, the unit-test builds on Linux
x86-64). The macOS jobs of CI are kept and turned off, because hosted macOS
runners are not reliably available to this account: macOS arm64 is checked
for each merge on a macOS machine instead
([docs/macos-ci.md](docs/macos-ci.md)). See
[docs/FPRIME.md](docs/FPRIME.md). Timings are in
[docs/BENCHMARKS.md](docs/BENCHMARKS.md).

## Build and test

```sh
git clone --recurse-submodules https://github.com/lestarch-autobot/fpp-rust
cd fpp-rust
cargo build --release          # the tools are in target/release
cargo test --workspace         # unit tests
python3 scripts/conformance.py # the nasa/fpp test suites, run against target/release
```

## Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md): the compiler pipeline, the crates, how
  the Scala implementation maps to Rust, and who owns which files.
- [AGENTS.md](AGENTS.md): how to build, test, compare against the reference
  tools, and the conventions for contributions.
- [STATUS.md](STATUS.md): the current state, open items and what was not run.
- [docs/DEVIATIONS.md](docs/DEVIATIONS.md): every declared deviation from
  the reference.
- [HISTORY.md](HISTORY.md): the record by unit and external review, with the
  measurements.
- [docs/FPRIME.md](docs/FPRIME.md): the drop-in package for F Prime builds,
  what it was verified on, and platform notes.
- [docs/BENCHMARKS.md](docs/BENCHMARKS.md) and
  [docs/PERFORMANCE.md](docs/PERFORMANCE.md): timings against the Scala tools.

Platform note: on macOS the tools read the user's and the managed global
preferences (`AppleLanguages`) for the preferred language, as the JVM of the
reference tools does; it decides the upper case of `i` (Turkish,
Azerbaijani). On Linux the locale of the environment decides. See
[HISTORY.md](HISTORY.md), "The locale".

## Reference

The behavior to match is `nasa/fpp` at commit
`6bad79fb99ee5ffa432bcd2df2404a53e35cda5c` (the `reference/fpp` submodule).

## License

Apache-2.0, as fpp-tools and FPP. See [LICENSE](LICENSE). The crates imported
from fpp-tools keep their history and authorship. [NOTICE](NOTICE) attributes the
works this one derives from (FPP, fpp-tools, the Scala library, Apache
Xerces-J in the copy of the JDK, scopt, scala-xml);
[docs/PROVENANCE.md](docs/PROVENANCE.md) names the files that were ported and
states that no source under the GNU General Public License was.
