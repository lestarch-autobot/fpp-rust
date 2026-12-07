# Benchmarks on the F Prime model

`scripts/fprime/bench.py` times the FPP tools of several tool sets on the
model of nasa/fprime, and the generation and build of the Ref deployment.
[PERFORMANCE.md](PERFORMANCE.md) has the benchmark of lexing and parsing
alone, file by file.

## Tool sets

| Name | What it is |
| --- | --- |
| fpp-rust | this repository: the `fprime-fpp` wheel (`scripts/fprime/wheel.sh`) installed by pip in an environment of its own |
| scala-native | the GraalVM native image of the nasa/fpp tools built from the pinned commit `55fe3cc` (`scripts/build-reference-native.sh`, GraalVM CE 25.0.1, the command line of the release script of nasa/fpp): the native build that fpp-rust replaces |
| scala-jvm | `fpp.jar` built from the same commit (`scripts/fetch-reference.sh`), on the JVM of GraalVM CE 25.0.1 |

All three implement the same nasa/fpp commit and write the same files. nasa/fpp
publishes no native image of a commit that is not a release, so it is built
here; the weekly Reference provenance workflow builds it too and attaches it
to its run. The native image of the 4.0.0a2 release, which F Prime pins, is
5 to 25 % faster than this one on these workloads (measured in the external
review of this unit and in earlier versions of this document), so ratios
against the release are smaller by that much.

The numbers below were measured with GraalVM CE 25.0.1, before the reference
toolchain was pinned to JDK 25.0.5.1 (`FPP_REFERENCE_JDK` of
`scripts/reference.sh`, GraalVM by `scripts/fetch-reference-graalvm.sh`);
the scripts now build the image with the pinned release only.

## Method

```sh
scripts/fprime/checkout.sh ~/fprime               # nasa/fprime at the pinned commit
python3 -m venv ~/venv && . ~/venv/bin/activate
pip install -r ~/fprime/requirements.txt          # fprime-util, cmake, fprime-fpp 4.0.0a2
scripts/fprime/wheel.sh && python3 -m venv ~/rust && ~/rust/bin/pip install target/wheels/*.whl
mkdir ~/rust-tools && ln -s ~/rust/bin/fpp* ~/rust-tools   # the tools without the python of that environment
scripts/fetch-reference.sh                        # target/reference/bin
FPP_GRAALVM_JAVA_HOME=$(scripts/fetch-reference-graalvm.sh) scripts/build-reference-native.sh   # target/reference/native

# Table 1: the tools alone, whole model in one process
scripts/fprime/bench.py --markdown \
    --tools fpp-rust=$HOME/rust-tools \
    --tools scala-native=multicall:target/reference/native/fpp \
    --tools scala-jvm=target/reference/bin ~/fprime
# the same with `--runs 5 --cold`: the page cache dropped before every run

# Tables 2 and 3: the tool runs of the Ref build, and the Ref deployment
(PATH=$HOME/rust-tools:$PATH FPRIME_KEEP_CACHE=1 scripts/fprime/build.sh ~/fprime ~/record ref)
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
`scripts/fprime/patches`; fpp-rust at the commit that last changed this file;
the native image and the jar of nasa/fpp `55fe3cc`; gcc 11.4, CMake 3.28.4,
ninja 1.11.1 (the versions F Prime pins). Measured on 2026-12-06. Other processes of the virtual machine's host are not under
control: read the ranges, not only the medians.

### The tools alone, whole model in one process

Warm page cache, 20 runs:

| Tool | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-syntax | 52.9 (50.7-103.6) | 684.8 (667.7-785.9) | 1964.1 (1842.5-2650.6) | 12.9x | 37.1x |
| fpp-check | 190.7 (178.5-231.1) | 1319.4 (1238.1-1582.4) | 3936.2 (3573.3-6762.4) | 6.9x | 20.6x |
| fpp-depend | 55.9 (52.3-80.6) | 452.6 (429.1-1065.3) | 1800.4 (1688.7-2166.7) | 8.1x | 32.2x |
| fpp-locate-defs | 85.1 (78.7-167.9) | 812.2 (773.9-1010.5) | 2483.6 (2243.9-2832.0) | 9.5x | 29.2x |
| fpp-to-cpp | 455.8 (434.2-715.4) | 3461.8 (3330.2-4801.9) | 6242.8 (5915.0-10415.4) | 7.6x | 13.7x |
| fpp-to-dict | 203.7 (188.7-270.8) | 1326.0 (1279.5-1567.5) | 4100.6 (3753.0-4510.0) | 6.5x | 20.1x |
| fpp-to-layout | 206.9 (186.0-278.7) | 1351.1 (1238.3-1839.9) | 3969.9 (3680.5-4752.8) | 6.5x | 19.2x |
| start-up | 2.8 (2.6-3.7) | 8.4 (8.1-17.2) | 400.0 (379.1-494.7) | 3.0x | 142.9x |

Cold page cache (dropped before every run), 5 runs:

| Tool | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-syntax | 75.3 (71.1-82.1) | 764.2 (717.2-933.9) | 2305.5 (2102.3-2398.3) | 10.2x | 30.6x |
| fpp-check | 207.7 (201.9-236.3) | 1438.8 (1325.6-1633.6) | 4006.6 (3908.0-4958.8) | 6.9x | 19.3x |
| fpp-depend | 70.1 (66.7-88.2) | 478.0 (456.2-520.9) | 1920.2 (1869.2-2015.7) | 6.8x | 27.4x |
| fpp-locate-defs | 110.6 (99.6-131.7) | 830.4 (823.2-867.3) | 2659.4 (2447.0-2961.4) | 7.5x | 24.0x |
| fpp-to-cpp | 470.5 (460.1-524.9) | 3567.7 (3453.5-3691.7) | 6301.1 (6248.7-6515.7) | 7.6x | 13.4x |
| fpp-to-dict | 248.7 (229.5-345.0) | 1506.8 (1348.1-1626.4) | 4239.7 (4187.1-4492.2) | 6.1x | 17.0x |
| fpp-to-layout | 234.9 (224.9-316.8) | 1427.1 (1322.8-1600.8) | 4166.6 (3996.4-4924.5) | 6.1x | 17.7x |
| start-up | 6.7 (6.5-7.2) | 27.5 (26.1-30.6) | 539.5 (470.1-584.2) | 4.1x | 81.0x |

`fpp-syntax` is lexing and parsing alone: 10 to 13 times faster than the
native image. The other tools are 6 to 10 times faster than the native image
and 13 to 37 times faster than the JVM.

### The tool runs of the Ref build, and the Ref deployment end to end

The tool rows above run a tool once over the whole model, which F Prime
never does: its build runs the tools module by module. The next table runs
again every tool run that the Ref build made (recorded by
`scripts/fprime/build.sh`), one process per run, with the directory and the
arguments of the build; a row is the total of all runs of a tool (median of 7
repetitions, the executables started directly):

| Tool runs of the Ref build | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-depend, 155 runs | 2583.6 (2377.0-3305.4) | 16407.5 (14946.3-20740.7) | 152261.7 (146557.7-159346.5) | 6.4x | 58.9x |
| fpp-locate-defs, 1 run | 74.3 (70.4-88.7) | 744.8 (723.5-774.1) | 2270.0 (2194.6-2748.8) | 10.0x | 30.6x |
| fpp-to-cpp, 141 runs | 1166.6 (1120.1-1240.2) | 10307.5 (9613.4-10527.3) | 166394.3 (156069.7-168487.8) | 8.8x | 142.6x |
| fpp-to-dict, 1 run | 130.6 (123.9-140.3) | 901.0 (881.4-986.4) | 3080.6 (3016.6-3788.6) | 6.9x | 23.6x |

Per run, `fpp-to-cpp` takes 8 ms against 73 ms and `fpp-depend` 17 ms against
106 ms. In the build these runs are spread over 8 cores, so the totals are
processor time, not time that the build waits.

`fprime-util generate` and `fprime-util build --all` of Ref, each from an
empty build cache, 5 runs per tool set, the tool sets alternating (median,
fastest and slowest):

| Ref deployment | fpp-rust (s) | scala-native (s) | scala-jvm (s) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fprime-util generate | 6.4 (6.4-7.2) | 9.5 (9.0-9.9) | 72.8 (65.6-86.2) | 1.5x | 11.3x |
| fprime-util build | 14.5 (13.1-17.5) | 15.8 (15.3-17.1) | 77.5 (73.8-79.8) | 1.1x | 5.4x |

End to end the gain over the native image is small, about 3 s of 10 s for
the generation and 1 s of 16 s for the build on 8 cores (the ranges of the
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
  The ratio depends on the machine. The external reviews of this unit
  measured the same workloads on another machine: against a native image of
  `55fe3cc`, 13.5 for `fpp-syntax`, 7 to 9.5 for the other tools, 9.7 and
  5.9 for the `fpp-to-cpp` and `fpp-depend` runs of the Ref build. Taken
  together: about 6 to 13 times faster than the native image per tool,
  3 times at start-up, and 1.1 to 1.5 times for a whole F Prime generation
  or build.
- The native image is built here, not by nasa/fpp (see "Tool sets").
- A virtual machine: other processes of its host are not under control.
