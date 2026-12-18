# Benchmarks on the F Prime model

`scripts/fprime/bench.py` times the FPP tools of several tool sets on the
model of nasa/fprime, and the generation and build of the Ref deployment.
[PERFORMANCE.md](PERFORMANCE.md) has the benchmark of lexing and parsing
alone, file by file.

## Tool sets

| Name | What it is |
| --- | --- |
| fpp-rust | this repository: the executables of `cargo build --release -p fpp` (the ones that `scripts/fprime/wheel.sh` packs into the `fprime-fpp` wheel) |
| scala-native | the GraalVM native image of the nasa/fpp tools built from the commit `3dc48312f`, the pin at the time of the measurement (`scripts/build-reference-native.sh`, GraalVM CE 25.0.5.1, the command line of the release script of nasa/fpp): the native build that fpp-rust replaces |
| upstream-native | the native image that users of F Prime have: the executable `fprime_fpp/fpp` of the `fprime-fpp` 4.0.0a2 wheel of nasa/fpp on PyPI (`manylinux_2_28_x86_64`), started directly. It implements the release, 17 commits before `3dc48312f` |
| scala-jvm | `fpp.jar` built from the same commit (`scripts/fetch-reference.sh`), on the JVM of GraalVM CE 25.0.5.1 |

fpp-rust, scala-native and scala-jvm implement the same nasa/fpp commit and
write the same files. nasa/fpp publishes no native image of a commit that is
not a release, so it is built here; the weekly Reference provenance workflow
builds it too and attaches it to its run. The native image of the 4.0.0a2
release, which F Prime pins and users have, is faster on the tools than the
one built here (6 to 15 %; start-up is the same within the ranges), so the
ratios against it are smaller: both baselines are in the third table.

**The numbers depend on the machine.** They are medians on one virtual
machine; a second machine (the external review, under "Limits") measured
ratios that are lower by a tenth to a fifth. Quote the range across both
machines and against the upstream package, 5 to 9 times for the tools, not
the top of a table.

The numbers below were measured at the pin `3dc48312f` (the current pin
`8677d76` adds a section to the dictionary and changes nothing else), with the pinned
reference toolchain (JDK 25.0.5.1: `FPP_REFERENCE_JDK` of
`scripts/reference.sh`, GraalVM by `scripts/fetch-reference-graalvm.sh`).
The tables of the pin `55fe3cc` (measured on 2026-12-06 with GraalVM CE
25.0.1, on a virtual machine that reports the same processor and kernel) are in
the history of this file; times of the two measurements are not
comparable, since every tool set was faster in the second (the native
image by 1.6 to 1.8 times on the tools, for a reason that was not looked
for). The JVM rows ran with `JDK_JAVA_OPTIONS` set by the machine
(`-XX:-UseBASE64Intrinsics`). The table of the external review under "Limits" is of
`55fe3cc`.

## Method

```sh
scripts/fprime/checkout.sh ~/fprime               # nasa/fprime at the pinned commit
python3 -m venv ~/venv && . ~/venv/bin/activate
pip install -r ~/fprime/requirements.txt          # fprime-util, cmake, fprime-fpp 4.0.0a2
cargo build --release -p fpp
mkdir ~/rust-tools && ln -s $PWD/target/release/fpp-* ~/rust-tools   # the tools (and `*.d` files, which nothing runs)
scripts/fetch-reference.sh                        # target/reference/bin
FPP_GRAALVM_JAVA_HOME=$(scripts/fetch-reference-graalvm.sh) scripts/build-reference-native.sh   # target/reference/native

# Table 1: the tools alone, whole model in one process
scripts/fprime/bench.py --markdown \
    --tools fpp-rust=$HOME/rust-tools \
    --tools scala-native=multicall:target/reference/native/fpp \
    --tools scala-jvm=target/reference/bin ~/fprime
# Table 1a: the same against the native image of the nasa/fpp package
pip download --no-deps --only-binary :all: -d ~/upstream fprime-fpp==4.0.0a2
unzip -q ~/upstream/*.whl -d ~/upstream
scripts/fprime/bench.py --markdown \
    --tools fpp-rust=$HOME/rust-tools \
    --tools scala-native=multicall:target/reference/native/fpp \
    --tools upstream-native=multicall:$HOME/upstream/fprime_fpp/fpp ~/fprime
# the same with `--runs 5 --cold`: the page cache dropped before every run

# Tables 2 and 3: the tool runs of the Ref build, and the Ref deployment
(FPRIME_GENERATE_ARGS=-DFPRIME_SKIP_TOOLS_VERSION_CHECK=ON PATH=$HOME/rust-tools:$PATH \
 FPRIME_KEEP_CACHE=1 scripts/fprime/build.sh ~/fprime ~/record ref)
FPRIME_GENERATE_ARGS=-DFPRIME_SKIP_TOOLS_VERSION_CHECK=ON \
scripts/fprime/bench.py --markdown --runs 7 --replay ~/record/ref --end-to-end \
    --tools fpp-rust=$HOME/rust-tools \
    --tools scala-native=$PWD/target/reference/native \
    --tools scala-jvm=target/reference/bin ~/fprime
```

The script copies the model of the Ref deployment (the framework and Ref
without unit-test models: 226 files, 0.46 MB) to a scratch directory, locates
its definitions, and runs every tool once over all files, in one process: the
whole model through the lexer, the parser, the analysis and the generator.
Each number is the median wall-clock time of 20 runs, with the fastest and
the slowest run in parentheses; the runs of the three tool sets alternate, and
a speed-up is the ratio of two medians. `start-up` is `fpp-syntax`
on an empty file. The end-to-end rows are 5 runs each of `fprime-util
generate` and `fprime-util build --all -j 8` in `TestDeploymentsProject`, from
an empty build cache.

## Results

Machine: Linux x86-64 (Ubuntu 22.04, kernel 6.8.0-1060-aws), 8 virtual CPUs of
an "Intel(R) Xeon(R) Processor" (a cloud virtual machine, which does not name
the model), 31 GB of memory. nasa/fprime `devel` at `6d76adb952` with
`scripts/fprime/patches`; fpp-rust at `650827e8f` (the pin move);
the native image and the jar of nasa/fpp `3dc48312f`; gcc 15.3, CMake 3.28.4,
ninja 1.11.1. Measured on 2026-12-11. Other processes of the virtual machine's host are not under
control: read the ranges, not only the medians.

### The tools alone, whole model in one process

Warm page cache, 20 runs:

| Tool | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-syntax | 40.1 (39.5-46.7) | 382.0 (365.6-471.1) | 1373.3 (1301.4-1822.6) | 9.5x | 34.2x |
| fpp-check | 98.8 (93.9-160.6) | 742.1 (684.7-997.6) | 2724.2 (2541.9-3404.5) | 7.5x | 27.6x |
| fpp-depend | 44.1 (41.6-82.3) | 267.1 (249.3-523.9) | 1453.4 (1309.0-1774.1) | 6.1x | 32.9x |
| fpp-locate-defs | 64.4 (61.7-113.1) | 465.6 (439.7-622.5) | 1781.3 (1664.4-2068.9) | 7.2x | 27.6x |
| fpp-to-cpp | 310.4 (292.6-355.9) | 2005.9 (1870.5-2526.3) | 4765.4 (4461.1-6406.3) | 6.5x | 15.4x |
| fpp-to-dict | 115.0 (111.0-148.3) | 746.4 (714.6-900.9) | 2966.8 (2708.0-3861.5) | 6.5x | 25.8x |
| fpp-to-layout | 100.6 (96.4-132.0) | 737.4 (704.2-891.0) | 2829.4 (2495.0-3851.6) | 7.3x | 28.1x |
| start-up | 2.1 (1.9-4.6) | 3.4 (3.2-5.9) | 332.4 (291.1-429.1) | 1.6x | 156.4x |

Cold page cache (dropped before every run), 5 runs:

| Tool | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-syntax | 99.7 (95.4-121.7) | 530.9 (511.8-559.5) | 1723.7 (1686.4-1768.3) | 5.3x | 17.3x |
| fpp-check | 170.2 (165.5-342.3) | 864.6 (854.1-960.8) | 3070.2 (2978.2-3202.6) | 5.1x | 18.0x |
| fpp-depend | 95.4 (88.0-113.7) | 388.4 (360.7-423.9) | 1631.6 (1582.9-1656.5) | 4.1x | 17.1x |
| fpp-locate-defs | 135.1 (128.7-146.0) | 575.2 (570.9-722.9) | 2093.2 (1991.7-2150.8) | 4.3x | 15.5x |
| fpp-to-cpp | 375.3 (360.3-416.0) | 2281.9 (1991.5-2551.3) | 5052.2 (4992.3-5609.4) | 6.1x | 13.5x |
| fpp-to-dict | 185.6 (183.1-212.8) | 928.4 (854.4-1047.6) | 3295.2 (3191.3-3623.9) | 5.0x | 17.8x |
| fpp-to-layout | 179.0 (168.4-198.0) | 893.4 (842.9-947.4) | 3120.0 (3088.9-3369.2) | 5.0x | 17.4x |
| start-up | 16.4 (15.5-23.2) | 32.3 (28.2-34.5) | 470.2 (413.0-518.3) | 2.0x | 28.7x |

Against the native image of the nasa/fpp 4.0.0a2 package, the one users
have (warm page cache, 20 runs; the first three columns are a new
measurement of the same workloads as above):

| Tool | fpp-rust (ms) | scala-native (ms) | upstream-native (ms) | fpp-rust vs scala-native | fpp-rust vs upstream-native |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-syntax | 41.8 (37.9-128.2) | 400.6 (361.6-534.1) | 342.7 (316.9-464.6) | 9.6x | 8.2x |
| fpp-check | 97.6 (90.0-182.5) | 727.8 (677.4-1264.2) | 682.0 (638.8-1086.7) | 7.5x | 7.0x |
| fpp-depend | 44.0 (40.6-75.6) | 270.7 (249.1-352.9) | 231.0 (218.5-318.1) | 6.1x | 5.2x |
| fpp-locate-defs | 66.0 (61.0-97.1) | 463.3 (446.6-533.8) | 415.7 (391.2-602.8) | 7.0x | 6.3x |
| fpp-to-cpp | 318.2 (293.8-583.8) | 2119.5 (1951.6-3287.6) | 1943.2 (1817.1-2234.3) | 6.7x | 6.1x |
| fpp-to-dict | 125.1 (113.1-248.1) | 803.4 (739.0-1328.8) | 745.4 (672.1-1144.3) | 6.4x | 6.0x |
| fpp-to-layout | 105.7 (101.4-245.6) | 872.7 (761.3-1470.8) | 773.1 (679.4-1131.4) | 8.3x | 7.3x |
| start-up | 1.7 (1.6-4.9) | 2.8 (2.5-15.0) | 3.0 (2.7-5.2) | 1.6x | 1.7x |

On this machine `fpp-syntax`, which is lexing and parsing alone, is 10
times faster than the native image built here with a warm page cache (5
times with a cold one) and 8 times faster than the upstream one; the other
tools are 6 to 8 times (cold: 4 to 6) and 5 to 7 times faster; start-up is
1.6 to 2 times faster than either image. Against the JVM the tools are 13
to 34 times faster. On the machine of the external review the same ratios
are lower (see "Limits").

### Peak memory, whole model in one process

Peak resident memory (`ru_maxrss` of `wait4`) of the workloads of the first
table, the least of 3 runs, at the pin `3dc48312f` on the same machine.
`scripts/fprime/bench.py` does not measure memory: this was measured by
hand with its model and its command lines.

| Tool | fpp-rust (MB) | scala-native (MB) | upstream-native (MB) | scala-native / fpp-rust |
| --- | ---: | ---: | ---: | ---: |
| fpp-syntax | 21.9 | 71.5 | 79.2 | 3.3x |
| fpp-check | 39.6 | 81.8 | 86.9 | 2.1x |
| fpp-depend | 24.9 | 71.3 | 77.9 | 2.9x |
| fpp-locate-defs | 29.1 | 78.5 | 84.6 | 2.7x |
| fpp-to-cpp | 44.9 | 85.5 | 94.4 | 1.9x |
| fpp-to-dict | 41.9 | 86.5 | 92.5 | 2.1x |
| fpp-to-layout | 39.8 | 81.9 | 89.7 | 2.1x |
| start-up | 10.6 | 13.6 | 13.9 | 1.3x |

### The tool runs of the Ref build, and the Ref deployment end to end

The tool rows above run a tool once over the whole model, which F Prime
never does: its build runs the tools module by module. The next table runs
again every tool run that the Ref build made (recorded by
`scripts/fprime/build.sh`), one process per run, with the directory and the
arguments of the build; a row is the total of all runs of a tool (median of 7
repetitions, the executables started directly):

| Tool runs of the Ref build | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-depend, 155 runs | 1925.0 (1835.1-2066.6) | 8803.3 (8211.8-9405.2) | 120888.3 (118598.0-129704.2) | 4.6x | 62.8x |
| fpp-locate-defs, 1 run | 57.5 (53.5-58.5) | 446.4 (414.9-587.1) | 1752.9 (1624.1-1968.8) | 7.8x | 30.5x |
| fpp-to-cpp, 141 runs | 869.8 (823.4-941.5) | 5867.7 (5409.9-6868.3) | 132061.8 (127814.4-135573.9) | 6.7x | 151.8x |
| fpp-to-dict, 1 run | 76.7 (71.6-87.8) | 516.9 (503.6-612.9) | 2588.4 (2434.4-3013.6) | 6.7x | 33.8x |

Per run, `fpp-to-cpp` takes 6 ms against 42 ms and `fpp-depend` 12 ms against
57 ms. In the build these runs are spread over 8 cores, so the totals are
processor time, not time that the build waits.

`fprime-util generate` and `fprime-util build --all` of Ref, each from an
empty build cache, 5 runs per tool set, the tool sets alternating (median,
fastest and slowest):

| Ref deployment | fpp-rust (s) | scala-native (s) | scala-jvm (s) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fprime-util generate | 5.2 (5.0-5.7) | 6.6 (6.4-7.0) | 53.0 (52.6-61.1) | 1.3x | 10.2x |
| fprime-util build | 9.8 (9.3-11.5) | 11.0 (10.6-12.0) | 62.4 (58.2-68.8) | 1.1x | 6.4x |

End to end the gain over the native image is small, about 1.4 s of 6.6 s for
the generation and 1.2 s of 11 s for the build on 8 cores (the ranges of the
build overlap): most of that time is CMake itself and the C++ compiler,
which do not depend on the FPP tools.

The `fprime-fpp` package of nasa/fpp starts its native image from a Python
launcher, which adds about 35 ms to every tool run (measured with the
4.0.0a2 package: `start-up` 39.4 ms against 4.2 ms without the launcher);
the fpp-rust wheel installs executables. The tables here leave the launcher
out, so an installed nasa/fpp package is slower than `scala-native` by that
much per run.

## Limits

- One machine, one platform: macOS and aarch64 Linux have not been measured.
  The ratio depends on the machine. The fourth external review of this unit
  measured the first table on another machine with this script (20 warm
  runs, medians in ms):

  | Tool | fpp-rust | native image of `55fe3cc` | upstream 4.0.0a2 native | vs `55fe3cc` | vs upstream |
  | --- | ---: | ---: | ---: | ---: | ---: |
  | fpp-syntax | 42.8 | 466.4 | 376.0 | 10.9x | 8.8x |
  | fpp-check | 143.8 | 884.0 | 743.1 | 6.1x | 5.2x |
  | fpp-depend | 47.2 | 339.1 | 269.0 | 7.2x | 5.7x |
  | fpp-locate-defs | 72.0 | 600.3 | 455.0 | 8.3x | 6.3x |
  | fpp-to-cpp | 383.3 | 2422.1 | 2160.4 | 6.3x | 5.6x |
  | fpp-to-dict | 175.4 | 994.4 | 900.9 | 5.7x | 5.1x |
  | fpp-to-layout | 167.2 | 1012.5 | 868.4 | 6.1x | 5.2x |
  | start-up | 1.7 | 7.5 | 3.3 | 4.3x | 1.9x |

  Taken together, across both machines: 5 to 9 times faster per tool than
  the native image of the nasa/fpp package (6 to 13 times than a native
  image built here), 1.6 to 2 times at start-up (1.6 to 4 times), and 1.1 to
  1.5 times for a whole F Prime generation or build. The tool runs of the
  Ref build and the end-to-end rows have not been measured against the
  upstream image.
- The native image is built here, not by nasa/fpp (see "Tool sets").
- A virtual machine: other processes of its host are not under control.
