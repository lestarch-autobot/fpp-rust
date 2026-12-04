# fpp-rust

A native Rust implementation of [FPP (F Prime Prime)](https://github.com/nasa/fpp),
the modeling language of NASA's [F Prime](https://github.com/nasa/fprime) flight
software framework. The goal is a drop-in replacement for the `nasa/fpp` tools
that produces byte-identical output and runs much faster.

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
  editors and visualizers.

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
pip install --force-reinstall --no-deps fprime_fpp-4.0.0a2+rust-*.whl
fprime-util generate && fprime-util build
```

The generated files of the F Prime framework, the Ref deployment and the unit
test builds are byte-identical to those of the reference tools at the pinned
nasa/fpp commit; CI checks it on every pull request. That commit is newer
than the FPP release that F Prime `devel` pins, which matters for one module:
read [docs/FPRIME.md](docs/FPRIME.md) first. Timings are in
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

## Reference

The behavior to match is `nasa/fpp` at commit
`55fe3cc69a6ca10865f87deb9efa7cd0afc9c177` (the `reference/fpp` submodule).

## License

Apache-2.0, as fpp-tools and FPP. See [LICENSE](LICENSE). The crates imported
from fpp-tools keep their history and authorship.
