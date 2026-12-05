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
| per file: one process per model file, as a build runs the tool | 1774.1 | 407.4 | 4.4x |
| all files: one process for all model files | 398.5 | 35.3 | 11.3x |
| x20: one process, every model file twenty times | 9569.1 | 738.1 | 13.0x |

The first row is dominated by process start-up (about 1 ms per process for
fpp-rust, about 5 ms for the native image); the last row is the lexer and
parser alone: about 14 MB/s for fpp-rust against about 1 MB/s for the
reference.

Giving the nodes the identifiers of the reference (unit S; needed for the
order of its hash collections) costs about 4% of the last row: 733 ms before
and 765 ms after on 300 files twenty times, best of 7 runs.

Numbers vary between runs on this machine by some 10% to 25% (the x20 row of
fpp-rust was measured between 749 ms and 960 ms), so read the ratios as
"4x to 5x per file, about 10x and more in one process".

Limits of these numbers:

- The reference is the native image of `fprime-fpp` 4.0.0a2, the newest one
  published; it is nine commits older than the pinned reference commit, whose
  lexer and parser differ from it by three keywords only. No native image of
  the pinned commit itself was built.
- CI guards the ratio, coarsely: the job "Conformance" runs
  `scripts/bench-syntax.py --min-speedup 2` on the models of the reference
  tests of `fpp-to-cpp` on Linux x86-64, Linux aarch64 and macOS, and fails
  if a workload is less than twice as fast as the native image. Its log has
  the numbers of each platform.
- The speed-up is not uniform (measured by the external review of unit A,
  not by the script). On a file that is mostly annotations the two
  tools take about the same time, since process start-up dominates.
- `fpp-syntax -a` is slower than linear on a single chain of binary
  operators with thousands of terms (the tree is as deep as the chain is
  long); the fprime models have no such expression.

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
