# Benchmarks on the F Prime model

`scripts/fprime/bench.py` times the FPP tools of several tool sets on the
model of nasa/fprime, and the generation and build of the Ref deployment.
[PERFORMANCE.md](PERFORMANCE.md) has the benchmark of lexing and parsing
alone, file by file.

## Tool sets

| Name | What it is |
| --- | --- |
| fpp-rust | this repository: the `fprime-fpp` wheel (`scripts/fprime/wheel.sh`) installed by pip in an environment of its own |
| scala-native | the GraalVM native image of the nasa/fpp tools in the `fprime-fpp` 4.0.0a2 package: the version that F Prime pins |
| scala-jvm | `fpp.jar` built from the pinned nasa/fpp commit `55fe3cc` (`scripts/fetch-reference.sh`), on Temurin 25 |

There is no native image of the pinned commit `55fe3cc`; the native image is
nine commits older (v4.0.0a2). The only difference in the output of the two
is the name of four enumerations in component base classes (see
[FPRIME.md](FPRIME.md)), so the work the tools do is the same.

## Method

```sh
scripts/fprime/checkout.sh ~/fprime               # nasa/fprime at the pinned commit
python3 -m venv ~/venv && . ~/venv/bin/activate
pip install -r ~/fprime/requirements.txt          # fprime-util, cmake, fprime-fpp 4.0.0a2
scripts/fprime/wheel.sh && python3 -m venv ~/rust && ~/rust/bin/pip install target/wheels/*.whl
mkdir ~/rust-tools && ln -s ~/rust/bin/fpp* ~/rust-tools   # the tools without the python of that environment
scripts/fetch-reference.sh                        # target/reference/bin
native=$(python3 -c 'import fprime_fpp, os; print(os.path.dirname(fprime_fpp.__file__))')/fpp

# Table 1: the tools alone (the native image without its Python launcher)
scripts/fprime/bench.py --markdown \
    --tools fpp-rust=$HOME/rust-tools \
    --tools scala-native=multicall:$native \
    --tools scala-jvm=target/reference/bin ~/fprime
# the same with `--runs 5 --cold`: the page cache dropped before every run

# Tables 2 to 4: as installed (with the Python launcher), the tool runs of
# the Ref build, and the Ref deployment
(PATH=$HOME/rust-tools:$PATH FPRIME_KEEP_CACHE=1 scripts/fprime/build.sh ~/fprime ~/record ref)
FPRIME_GENERATE_ARGS=-DFPRIME_SKIP_TOOLS_VERSION_CHECK=ON \
scripts/fprime/bench.py --markdown --replay ~/record/ref --end-to-end \
    --tools fpp-rust=$HOME/rust-tools \
    --tools scala-native=$VIRTUAL_ENV/bin \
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
the native image as `pip install fprime-fpp==4.0.0a2` delivers it; gcc 11.4,
CMake 3.28.4, ninja 1.11.1 (the versions F Prime pins). Measured on
2026-12-04. Other processes of the virtual machine's host are not under
control: read the ranges, not only the medians.

### The tools alone, whole model in one process

Warm page cache, 20 runs:

| Tool | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-syntax | 50.4 (47.4-66.5) | 583.8 (564.6-654.5) | 1750.7 (1615.4-1908.9) | 11.6x | 34.7x |
| fpp-check | 183.3 (165.5-273.9) | 1210.5 (1129.7-1858.6) | 3553.5 (3204.1-4356.1) | 6.6x | 19.4x |
| fpp-depend | 53.4 (46.6-92.8) | 392.0 (371.9-644.7) | 1850.9 (1734.6-1987.4) | 7.3x | 34.6x |
| fpp-locate-defs | 90.1 (78.5-148.7) | 726.6 (674.1-1150.6) | 2388.9 (2100.0-5901.8) | 8.1x | 26.5x |
| fpp-to-cpp | 491.3 (441.6-666.0) | 3278.7 (3106.5-3665.7) | 5708.6 (5371.7-5996.4) | 6.7x | 11.6x |
| fpp-to-dict | 174.8 (167.4-279.7) | 1156.4 (1130.3-1355.7) | 3557.2 (3326.6-4778.4) | 6.6x | 20.3x |
| fpp-to-layout | 174.0 (168.9-313.8) | 1148.3 (1117.1-1248.0) | 3339.5 (3173.0-4095.9) | 6.6x | 19.2x |
| start-up | 1.7 (1.6-2.0) | 4.2 (4.0-5.5) | 425.7 (404.5-470.2) | 2.5x | 248.5x |

Cold page cache (dropped before every run), 5 runs:

| Tool | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-syntax | 59.5 (58.6-65.8) | 609.9 (600.9-642.0) | 1903.3 (1752.1-2003.2) | 10.2x | 32.0x |
| fpp-check | 190.6 (179.7-208.1) | 1183.7 (1142.1-1281.4) | 3515.7 (3421.9-3762.5) | 6.2x | 18.4x |
| fpp-depend | 60.8 (58.8-82.0) | 409.5 (403.0-650.2) | 1764.6 (1718.5-1861.1) | 6.7x | 29.0x |
| fpp-locate-defs | 96.9 (89.5-114.6) | 747.9 (724.5-827.9) | 2269.1 (2220.5-2296.3) | 7.7x | 23.4x |
| fpp-to-cpp | 483.9 (448.8-579.1) | 3193.5 (3115.7-3451.3) | 5697.2 (5291.1-5930.2) | 6.6x | 11.8x |
| fpp-to-dict | 190.1 (189.1-207.9) | 1202.5 (1186.8-1317.1) | 3635.8 (3481.6-3773.1) | 6.3x | 19.1x |
| fpp-to-layout | 189.6 (180.1-245.3) | 1281.8 (1158.5-1547.6) | 3421.5 (3282.3-3613.3) | 6.8x | 18.0x |
| start-up | 4.5 (4.3-4.8) | 15.8 (15.0-42.7) | 499.2 (459.9-544.3) | 3.5x | 110.8x |

`fpp-syntax` is lexing and parsing alone: 10 to 12 times faster than the
native image. The other tools are 6 to 8 times faster than the native image
and 12 to 35 times faster than the JVM. An independent measurement of the
same workloads on another machine (the external review of this unit) gave
smaller ratios against the native image: 9.1 for `fpp-syntax`, 5.9 for
`fpp-check`, 5.6 for `fpp-to-cpp`. The ratio depends on the machine; on both,
every tool is more than 5 times faster.

### As installed by pip, and the Ref deployment end to end

The `fprime-fpp` package of nasa/fpp starts its native image from a Python
launcher, which costs about 35 ms per process; the fpp-rust wheel installs
the executables themselves. Only `start-up` shows it in the tool rows
(median of 20 runs):

| Tool | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| start-up | 1.8 (1.7-2.1) | 39.4 (38.0-70.4) | 448.0 (420.2-582.2) | 21.8x | 248.0x |

The tool rows above run a tool once over the whole model, which F Prime
never does: its build runs the tools module by module. The next table runs
again every tool run that the Ref build made (recorded by
`scripts/fprime/build.sh`), one process per run, with the directory and the
arguments of the build; a row is the total of all runs of a tool (median of 7
repetitions, the nasa/fpp tools with their Python launcher, as installed):

| Tool runs of the Ref build | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-depend, 160 runs | 2678.7 (2394.5-2802.9) | 19219.7 (17487.6-20936.1) | 177427.3 (165802.3-193591.0) | 7.2x | 66.2x |
| fpp-locate-defs, 1 run | 65.7 (64.7-117.8) | 810.3 (701.3-977.3) | 2484.2 (2088.8-2601.7) | 12.3x | 37.8x |
| fpp-to-cpp, 145 runs | 1020.5 (989.0-1168.3) | 13060.1 (12952.2-13529.3) | 175059.0 (164205.4-176606.3) | 12.8x | 171.5x |
| fpp-to-dict, 1 run | 123.0 (117.5-171.4) | 804.1 (796.0-1084.6) | 3127.3 (3033.6-3740.7) | 6.5x | 25.4x |

Per run, `fpp-to-cpp` takes 7 ms against 90 ms and `fpp-depend` 17 ms against
120 ms. In the build these runs are spread over 8 cores, so the totals are
processor time, not time that the build waits.

`fprime-util generate` and `fprime-util build --all` of Ref, each from an
empty build cache, 5 runs per tool set, the tool sets alternating (median,
fastest and slowest):

| Ref deployment | fpp-rust (s) | scala-native (s) | scala-jvm (s) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fprime-util generate | 7.1 (6.9-7.8) | 10.4 (9.8-10.7) | 75.4 (73.0-81.5) | 1.5x | 10.7x |
| fprime-util build | 12.7 (12.6-13.7) | 15.8 (15.3-17.6) | 88.1 (85.5-98.2) | 1.2x | 6.9x |

End to end the gain over the native image is small, about 3 s of 10 s for
the generation and 3 s of 16 s for the build on 8 cores: most of that time is
CMake itself and the C++ compiler, which do not depend on the FPP tools.

## Limits

- One machine, one platform: macOS and aarch64 Linux have not been measured.
- The native image is the 4.0.0a2 release, nine commits older than the
  commit that fpp-rust and the jar implement (no native image of that commit
  exists); the `fpp-to-cpp` output of the two differs in the named
  enumerations, which is why the script notes that the tool sets do not
  produce the same output.
- The replay and end-to-end tables were measured on 2026-12-05 at a later
  commit of fpp-rust than the tables before them.
