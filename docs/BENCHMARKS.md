# Benchmarks on the F Prime model

`scripts/fprime/bench.py` times the FPP tools of several tool sets on the
model of nasa/fprime, and the generation and build of the Ref deployment.
[PERFORMANCE.md](PERFORMANCE.md) has the benchmark of lexing and parsing
alone, file by file.

**What is faster and what is not.** A run of a tool is 4 to 12 times faster
than the native image of nasa/fpp. A whole F Prime build is not noticeably
faster: `fprime-util generate` and `fprime-util build` of Ref gain about
1.2 and 1.1 times, within the spread of the runs, because CMake and the C++
compiler take most of that time (see "Results").

## Tool sets

| Name | What it is |
| --- | --- |
| fpp-rust | this repository: the executables of `cargo build --release -p fpp` (the ones that `scripts/fprime/wheel.sh` packs into the `fprime-fpp` wheel) |
| scala-native | the GraalVM native image of the nasa/fpp tools built from the pinned commit `8677d76` (`scripts/build-reference-native.sh`, GraalVM CE 25.0.5.1, the command line of the release script of nasa/fpp): the native build that fpp-rust replaces |
| upstream-native | the native image that users of F Prime have: the executable `fprime_fpp/fpp` of the `fprime-fpp` 4.0.0a3 wheel of nasa/fpp on PyPI (`manylinux_2_28_x86_64`), started directly. It is the release of the same commit, built by nasa/fpp |
| scala-jvm | `fpp.jar` built from the same commit (`scripts/fetch-reference.sh`), on the JVM of GraalVM CE 25.0.5.1 |

fpp-rust, scala-native and scala-jvm implement the same nasa/fpp commit and
write the same files. The pinned commit is the 4.0.0a3 release, so the
native image that nasa/fpp published is of the same commit; the one built
here stays in the tables because nasa/fpp publishes no native image of a
commit that is not a release, which the pin usually is (the weekly Reference
provenance workflow builds it too and attaches it to its run). The native
image of the release, which F Prime pins and users have, is faster on the
tools than the one built here (1 to 13 %; start-up is the same within the
ranges), so the
ratios against it are smaller: both baselines are in the third table.

**The numbers depend on the machine.** They are medians on one virtual
machine; a second machine (the external review, under "Limits") measured
ratios that are lower by a tenth to a fifth. Quote the range across both
machines and against the upstream package, 5 to 11 times for the tools, not
the top of a table.

The numbers below were measured at the pin `8677d76` (`v4.0.0a3`), with
the pinned reference toolchain (JDK 25.0.5.1: `FPP_REFERENCE_JDK` of
`scripts/reference.sh`, GraalVM by `scripts/fetch-reference-graalvm.sh`).
The tables of the pins `3dc48312f` (2026-12-11) and `55fe3cc` (2026-12-06,
GraalVM CE 25.0.1) are in the history of this file. Times of the three
measurements are not comparable: the virtual machine reports the same
processor and kernel each time, but every tool set was faster in the second
measurement than in the first and slower again in this one, with wider
ranges (the native image by 1.3 to 1.6 times on the tools against the
second, for a reason that was not looked for). Compare the tool sets within
one table. The table of the external review under "Limits" is of
`55fe3cc`.

## Method

```sh
scripts/fprime/checkout.sh ~/fprime               # nasa/fprime at the pinned commit
python3 -m venv ~/venv && . ~/venv/bin/activate
pip install -r ~/fprime/requirements.txt          # fprime-util, cmake, fprime-fpp 4.0.0a3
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
pip download --no-deps --only-binary :all: -d ~/upstream fprime-fpp==4.0.0a3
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
without unit-test models: 222 files, 0.46 MB) to a scratch directory, locates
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
the model), 31 GB of memory. nasa/fprime `devel` at `93b672bac7`,
unchanged; fpp-rust at the commit that moved the pin to `8677d76`;
the native image and the jar of nasa/fpp `8677d76`; gcc 15.3, CMake 3.28.4,
ninja 1.11.1. Measured on 2026-12-19, without `JDK_JAVA_OPTIONS`. Other processes of the virtual machine's host are not under
control: read the ranges, not only the medians.

### The tools alone, whole model in one process

Warm page cache, 20 runs:

| Tool | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-syntax | 49.6 (40.8-196.3) | 606.7 (432.4-1402.1) | 1949.8 (1486.3-5281.5) | 12.2x | 39.3x |
| fpp-check | 133.6 (101.2-306.5) | 1039.5 (865.0-1625.1) | 3887.9 (3269.5-6512.5) | 7.8x | 29.1x |
| fpp-depend | 51.3 (42.2-96.0) | 382.5 (312.9-559.1) | 1756.8 (1622.9-2685.2) | 7.5x | 34.3x |
| fpp-locate-defs | 75.8 (65.8-128.2) | 666.8 (544.9-1157.4) | 2360.4 (1877.3-3574.2) | 8.8x | 31.1x |
| fpp-to-cpp | 430.4 (308.6-693.2) | 3153.6 (2190.8-4095.0) | 6174.8 (4966.5-7204.4) | 7.3x | 14.3x |
| fpp-to-dict | 178.3 (117.3-306.6) | 1169.0 (930.4-1768.7) | 4257.8 (3413.6-5458.1) | 6.6x | 23.9x |
| fpp-to-layout | 140.2 (111.1-188.7) | 1190.5 (1089.3-1519.9) | 3905.7 (3520.2-4941.7) | 8.5x | 27.9x |
| start-up | 2.4 (2.0-9.5) | 5.3 (4.3-25.0) | 505.6 (386.1-640.7) | 2.2x | 212.1x |

Cold page cache (dropped before every run), 5 runs:

| Tool | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-syntax | 123.1 (114.1-138.2) | 584.1 (548.4-676.7) | 1724.5 (1572.6-1944.1) | 4.7x | 14.0x |
| fpp-check | 194.2 (181.4-232.2) | 1316.9 (1038.2-1406.6) | 4118.8 (3813.5-4761.2) | 6.8x | 21.2x |
| fpp-depend | 101.2 (98.0-127.2) | 399.7 (373.8-488.4) | 1718.8 (1595.6-1938.8) | 4.0x | 17.0x |
| fpp-locate-defs | 171.0 (144.0-356.2) | 932.7 (690.7-1649.8) | 3431.7 (2404.4-5030.8) | 5.5x | 20.1x |
| fpp-to-cpp | 518.6 (406.2-784.8) | 3722.8 (2834.8-4296.8) | 5608.4 (5346.5-7528.2) | 7.2x | 10.8x |
| fpp-to-dict | 234.6 (227.5-310.7) | 1244.5 (1125.9-2118.0) | 4281.9 (4154.6-5113.9) | 5.3x | 18.2x |
| fpp-to-layout | 244.4 (200.3-252.9) | 1257.8 (1184.5-1973.2) | 4104.9 (3513.3-5324.2) | 5.1x | 16.8x |
| start-up | 20.6 (19.1-21.8) | 37.9 (34.3-39.7) | 558.4 (479.3-622.7) | 1.8x | 27.1x |

Against the native image of the nasa/fpp 4.0.0a3 package, the one users
have (warm page cache, 20 runs; the first three columns are a new
measurement of the same workloads as above):

| Tool | fpp-rust (ms) | scala-native (ms) | upstream-native (ms) | fpp-rust vs scala-native | fpp-rust vs upstream-native |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-syntax | 54.6 (43.3-80.0) | 623.6 (493.8-876.2) | 584.1 (438.1-671.7) | 11.4x | 10.7x |
| fpp-check | 134.0 (107.6-226.8) | 1165.1 (918.3-1702.5) | 1101.5 (868.6-1583.3) | 8.7x | 8.2x |
| fpp-depend | 69.0 (50.8-108.0) | 452.2 (341.8-569.9) | 399.9 (319.8-664.9) | 6.6x | 5.8x |
| fpp-locate-defs | 92.2 (70.9-159.6) | 692.2 (605.9-1086.0) | 624.1 (538.7-825.6) | 7.5x | 6.8x |
| fpp-to-cpp | 457.0 (325.6-561.9) | 3389.2 (2265.7-4086.6) | 3210.2 (2383.9-4561.7) | 7.4x | 7.0x |
| fpp-to-dict | 126.1 (111.8-238.8) | 924.0 (803.9-1706.0) | 887.9 (747.9-1462.4) | 7.3x | 7.0x |
| fpp-to-layout | 102.5 (97.5-145.0) | 852.4 (791.2-1299.2) | 843.3 (755.4-1575.6) | 8.3x | 8.2x |
| start-up | 1.4 (1.2-2.1) | 2.9 (2.7-4.2) | 3.1 (2.9-7.2) | 2.1x | 2.2x |

On this machine `fpp-syntax`, which is lexing and parsing alone, is 12
times faster than the native image built here with a warm page cache (5
times with a cold one) and 11 times faster than the upstream one; the other
tools are 7 to 9 times (cold: 4 to 7) and 6 to 8 times faster; start-up is
about 2 times faster than either image. Against the JVM the tools are 14
to 39 times faster. On the machine of the external review the same ratios
are lower (see "Limits").

### Peak memory, whole model in one process

Peak resident memory (`ru_maxrss` of `wait4`) of the workloads of the first
table, the least of 3 runs, at the pin `8677d76` on the same machine.
`scripts/fprime/bench.py` does not measure memory: this was measured by
hand with its model and its command lines, each under `/usr/bin/time -f %M`.
(The table of `3dc48312f` started the tools from a Python process, whose
own memory at the fork is a floor of the reading: its small numbers, of
fpp-rust above all, were too high.)

| Tool | fpp-rust (MB) | scala-native (MB) | upstream-native (MB) | scala-native / fpp-rust |
| --- | ---: | ---: | ---: | ---: |
| fpp-syntax | 13.9 | 71.7 | 71.8 | 5.1x |
| fpp-check | 35.8 | 80.8 | 87.1 | 2.3x |
| fpp-depend | 16.6 | 71.2 | 75.8 | 4.3x |
| fpp-locate-defs | 23.6 | 76.1 | 81.7 | 3.2x |
| fpp-to-cpp | 41.2 | 84.7 | 90.1 | 2.1x |
| fpp-to-dict | 38.2 | 87.9 | 92.3 | 2.3x |
| fpp-to-layout | 36.0 | 82.3 | 89.3 | 2.3x |
| start-up | 4.2 | 13.8 | 14.1 | 3.2x |

### The tool runs of the Ref build, and the Ref deployment end to end

The tool rows above run a tool once over the whole model, which F Prime
never does: its build runs the tools module by module. The next table runs
again every tool run that the Ref build made (recorded by
`scripts/fprime/build.sh`), one process per run, with the directory and the
arguments of the build; a row is the total of all runs of a tool (median of 7
repetitions, the executables started directly):

| Tool runs of the Ref build | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-depend, 151 runs | 2199.9 (1668.5-2580.5) | 11654.6 (9065.9-13880.2) | 155877.7 (141022.0-177518.2) | 5.3x | 70.9x |
| fpp-locate-defs, 1 run | 60.1 (55.9-85.9) | 522.3 (498.4-735.6) | 2072.1 (1808.7-2463.3) | 8.7x | 34.5x |
| fpp-to-cpp, 137 runs | 985.8 (738.7-1403.3) | 7606.3 (6131.0-11732.6) | 160343.2 (139481.1-178399.0) | 7.7x | 162.7x |
| fpp-to-dict, 1 run | 88.4 (72.0-169.6) | 803.9 (619.7-879.4) | 3667.5 (2971.7-4411.2) | 9.1x | 41.5x |

Per run, `fpp-to-cpp` takes 7 ms against 56 ms and `fpp-depend` 15 ms against
77 ms. In the build these runs are spread over 8 cores, so the totals are
processor time, not time that the build waits.

`fprime-util generate` and `fprime-util build --all` of Ref, each from an
empty build cache, 5 runs per tool set, the tool sets alternating (median,
fastest and slowest):

| Ref deployment | fpp-rust (s) | scala-native (s) | scala-jvm (s) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fprime-util generate | 7.3 (6.1-11.8) | 8.8 (7.5-12.4) | 68.0 (53.3-78.3) | 1.2x | 9.3x |
| fprime-util build | 13.7 (12.2-15.7) | 14.8 (11.2-20.1) | 83.7 (61.1-85.3) | 1.1x | 6.1x |

End to end the gain over the native image is small, about 1.5 s of 8.8 s for
the generation and 1.1 s of 15 s for the build on 8 cores (the ranges of
both overlap): most of that time is CMake itself and the C++ compiler,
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
  runs, medians in ms). **Old-pin numbers:** this table is of the pin
  `55fe3cc` and of the reviewer's machine; it cannot be measured again
  here and is kept for the ratio between two machines only:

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

  Taken together, across both machines: 5 to 11 times faster per tool than
  the native image of the nasa/fpp package (6 to 12 times than a native
  image built here), 2 times at start-up (2 to 4 times), and 1.1 to
  1.5 times for a whole F Prime generation or build. The tool runs of the
  Ref build and the end-to-end rows have not been measured against the
  upstream image.
- The native image is built here, not by nasa/fpp (see "Tool sets").
- A virtual machine: other processes of its host are not under control.
