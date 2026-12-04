# Performance

Requirement: the tools, and lexing and parsing in particular, are
substantially faster than the reference (the Scala tools compiled to a native
image with GraalVM, as shipped in the `fprime-fpp` Python package).

## Lexing and parsing

`scripts/bench-syntax.py` times `fpp-syntax` (lex and parse, no output) of
fpp-rust against the reference native build on a directory of models. To
reproduce:

```sh
git clone -b devel https://github.com/nasa/fprime ~/fprime
pip install fprime-fpp==4.0.0a2            # the native-image `fpp` of nasa/fpp
cargo build --release -p fpp
scripts/bench-syntax.py --runs 5 ~/fprime  # --markdown prints the table below
```

Each number is the best wall-clock time of the runs. The script skips build
directories, virtual environments and cookiecutter templates (which are not
FPP), and checks that both tools accept every file.

Measured on nasa/fprime `devel` at `83221ba82a`: 342 model files, 0.53 MB.
Linux x86-64, 8 cores (Intel Xeon), reference `fprime-fpp` 4.0.0a2, best of 5
runs:

| Workload | Reference native (ms) | fpp-rust (ms) | Speed-up |
| --- | ---: | ---: | ---: |
| per file: one process per model file, as a build runs the tool | 1650.8 | 345.9 | 4.8x |
| all files: one process for all model files | 391.0 | 36.9 | 10.6x |
| x20: one process, every model file twenty times | 10163.0 | 749.3 | 13.6x |

The first row is dominated by process start-up (about 1 ms per process for
fpp-rust, about 5 ms for the native image); the last row is the lexer and
parser alone: about 14 MB/s for fpp-rust against about 1 MB/s for the
reference.

Giving the nodes the identifiers of the reference (unit S; needed for the
order of its hash collections) costs about 4% of the last row: 733 ms before
and 765 ms after on 300 files twenty times, best of 7 runs.

Numbers vary between machines and runs by some 10%; the ratios are stable.
The other platforms (macOS, aarch64 Linux) have not been measured.

## What makes the difference

- The lexer works on bytes of the source text and allocates nothing per token.
- A token carries its byte offsets; a line and column are computed only when a
  diagnostic is printed.
- The parser is a hand-written recursive descent over the token array. It
  reproduces the error selection of the Scala parser combinators (see
  `fpp_parser/src/parser.rs`) with a small amount of state instead of result
  objects per combinator.
- The reference re-parses an element of a sequence to find out how it ends;
  the port memoizes that parse (`fpp_parser/src/parser/sequence.rs`).
