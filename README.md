# fpp-rust

A native Rust implementation of [FPP (F Prime Prime)](https://github.com/nasa/fpp),
the modeling language of NASA's [F Prime](https://github.com/nasa/fprime) flight
software framework. The goal is a drop-in replacement for the `nasa/fpp` tools
that produces byte-identical output and runs much faster. Where it stands
against that goal, at nasa/fpp `8677d76` (`v4.0.0a3`):

- In an F Prime build (framework, Ref, FppTest and their unit-test builds at
  the pinned nasa/fprime commit) every generated file is byte-identical to
  that of the reference tools. See [docs/FPRIME.md](docs/FPRIME.md).
- Of the tool test suites, the tests listed in
  [conformance/known-failures.txt](conformance/known-failures.txt) do not
  pass yet; `python3 scripts/conformance.py` prints the current counts.
- Deliberate differences: where the reference dies with a JVM
  `StackOverflowError` (deep nesting, long expressions) fpp-rust succeeds or
  reports an error, and JVM stack traces are not reproduced. The messages
  of the XML parser (`fpp-from-xml` on a document that is not
  well-formed) are English, where the Java runtime has them in ten other
  languages; nothing else of the output differs. On Linux that is in a
  locale of such a language (`LC_ALL=de_DE.UTF-8`, or `LC_MESSAGES`
  alone: `Content ist nicht zulässig in Prolog.` for `Content is not
  allowed in prolog.`). On macOS (measured on 26.6.2) it is where the
  first language of the user's setting `AppleLanguages` is such a
  language (`de-DE`, `fr-FR`, `ja-JP` measured), in every environment,
  `LC_ALL=C` included, and never without that setting, whatever the
  locale. Only where the setting is an empty list, a state that only the
  test scripts of this repository were seen to make: the language is that
  of the locale as on Linux, and the bytes written differ in three
  environments with an `@` in `LANG` (`LANG=de_DE@euro LC_CTYPE=POSIX`:
  the reference writes `é` as the byte E9, fpp-rust `?`;
  `LANG=xx_YY.UTF-8@euro` and `LANG=de_DE.utf8@euro`: the reference
  writes `?` for `€`, fpp-rust UTF-8). See [STATUS.md](STATUS.md).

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

**Status:** work in progress. [STATUS.md](STATUS.md) lists what each tool
passes of the reference test suites; a tool that is not implemented yet exits
with an error, it never silently succeeds.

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
- [STATUS.md](STATUS.md): conformance matrix and known gaps.
- [docs/FPRIME.md](docs/FPRIME.md): the drop-in package for F Prime builds,
  what it was verified on, and platform notes.
- [docs/BENCHMARKS.md](docs/BENCHMARKS.md) and
  [docs/PERFORMANCE.md](docs/PERFORMANCE.md): timings against the Scala tools.

Platform note: on macOS the tools read the user's and the managed global
preferences (`AppleLanguages`) for the preferred language, as the JVM of the
reference tools does; it decides the upper case of `i` (Turkish,
Azerbaijani). On Linux the locale of the environment decides. See
[STATUS.md](STATUS.md).

## Reference

The behavior to match is `nasa/fpp` at commit
`8677d76b3ae48669e0c698349f4e3f838b1e9595` (the `reference/fpp` submodule).

## License

Apache-2.0, as fpp-tools and FPP. See [LICENSE](LICENSE). The crates imported
from fpp-tools keep their history and authorship. [NOTICE](NOTICE) attributes the
works this one derives from (FPP, fpp-tools, the Scala library, Apache
Xerces-J in the copy of the JDK, scopt, scala-xml);
[docs/PROVENANCE.md](docs/PROVENANCE.md) names the files that were ported and
states that no source under the GNU General Public License was.
