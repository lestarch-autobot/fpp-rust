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
scripts/fetch-reference.sh                 # the jar of the pinned nasa/fpp commit
FPP_GRAALVM_JAVA_HOME=$(scripts/fetch-reference-graalvm.sh) scripts/build-reference-native.sh
cargo build --release -p fpp
scripts/bench-syntax.py --runs 5 ~/fprime  # --markdown prints the table below
```

Each number is the best wall-clock time of the runs. The script skips build
directories, virtual environments and cookiecutter templates (which are not
FPP), and checks that both tools accept every file.

Measured on nasa/fprime at `93b672bac7` (the one pin of nasa/fprime,
`scripts/fprime/pins.sh`): 341 model files, 0.53 MB. Linux x86-64, 8
cores (Intel Xeon), best of 5 runs. The reference is the native image of the
pinned commit `8677d76b3` (`fpp v4.0.0a3`), built with the
command line of the release script of nasa/fpp; the script prints which
build it measured against:

| Workload | Reference native (ms) | fpp-rust (ms) | Speed-up |
| --- | ---: | ---: | ---: |
| per file: one process per model file, as a build runs the tool | 2155.5 | 540.4 | 4.0x |
| all files: one process for all model files | 520.7 | 41.9 | 12.4x |
| x20: one process, every model file twenty times | 13044.9 | 842.3 | 15.5x |

The first row is dominated by process start-up (about 2 ms per process for
fpp-rust, about 5 ms for the native image); the last row is the lexer and
parser alone: about 13 MB/s for fpp-rust against about 1 MB/s for the
reference. On the models of the reference tests of fpp-to-cpp (185 files,
0.09 MB, best of 7 runs, the workload of the floors of CI) the same build
measured 2.9x per file, 9.4x for all files and 7.9x for x20.

On nasa/fprime `6d76adb952` (345 files) at the same pin of nasa/fpp the
rows were 4.4x, 12.4x and 15.2x. At the pin `3dc48312f`, on those files, the rows were 2.4x, 10.8x and
12.1x (730.7 ms, 42.4 ms and 968.8 ms for fpp-rust); the per-file row
varies most between measurements (the native image took 1.7 s then,
2.5 s and 2.2 s since on the same workload), so the pin is not what changed it.
At the pin `55fe3cc`, on nasa/fprime `83221ba82a` (342 files), the rows
were 4.2x, 12.1x and 13.5x (450.0 ms, 38.8 ms and 922.4 ms for fpp-rust).
The first row was measured before every tool asked `locale charmap` for the
character set at start-up (#126), which is what it lost; the pin did not
change the speed of either tool beyond the noise of the other two rows.

Giving the nodes the identifiers of the reference (unit S; needed for the
order of its hash collections) costs about 4% of the last row: 733 ms before
and 765 ms after on 300 files twenty times, best of 7 runs.

Numbers vary between runs on this machine by some 10% to 25% (the x20 row of
fpp-rust was measured between 749 ms and 960 ms), so read the ratios as
"4x to 5x per file, about 10x and more in one process".

Limits of these numbers:

- Earlier versions of this table measured against the native image of the
  `fprime-fpp` 4.0.0a2 package, which is nine commits older than the pinned
  commit (4.4x, 11.3x and 13.0x on the same files).
- CI guards the ratio on Linux x86-64, Linux aarch64 and macOS: the job
  "Conformance" builds the native image of the pinned commit and runs
  `scripts/bench-syntax.py --floors conformance/speed-floors.txt` on the
  models of the reference tests of `fpp-to-cpp`. That file has a floor per
  platform and says which medians of CI they come from and with what
  margin. The log has the numbers of each platform. Two more guards do not
  depend on the reference (`fpp_lsp_parser/tests/speed.rs`): lexing takes
  at most 35 times as long as a scan of the same bytes (16 measured), and
  parsing at most 30 times as long as lexing (15 measured).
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
