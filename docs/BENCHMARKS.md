# Benchmarks on the F Prime model

`scripts/fprime/bench.py` times the FPP tools of several tool sets on the
model of nasa/fprime, and the generation and build of the Ref deployment.
[PERFORMANCE.md](PERFORMANCE.md) has the benchmark of lexing and parsing
alone, file by file.

## Tool sets

| Name | What it is |
| --- | --- |
| fpp-rust | this repository, `cargo build --release -p fpp` (`target/release`) |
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
cargo build --release -p fpp
scripts/fetch-reference.sh                        # target/reference/bin
native=$(python3 -c 'import fprime_fpp, os; print(os.path.dirname(fprime_fpp.__file__))')/fpp

# Table 1: the tools alone (the native image without its Python launcher)
scripts/fprime/bench.py --runs 5 --markdown \
    --tools fpp-rust=target/release \
    --tools scala-native=multicall:$native \
    --tools scala-jvm=target/reference/bin ~/fprime

# Table 2: as installed (with the Python launcher), and the Ref deployment
FPRIME_GENERATE_ARGS=-DFPRIME_SKIP_TOOLS_VERSION_CHECK=ON \
scripts/fprime/bench.py --runs 5 --markdown --end-to-end \
    --tools fpp-rust=target/release \
    --tools scala-native=$VIRTUAL_ENV/bin \
    --tools scala-jvm=target/reference/bin ~/fprime
```

The script copies the model of the Ref deployment (the framework and Ref
without unit-test models: 226 files, 0.46 MB) to a scratch directory, locates
its definitions, and runs every tool once over all files, in one process: the
whole model through the lexer, the parser, the analysis and the generator.
Each number is the best wall-clock time of 5 runs. `start-up` is `fpp-syntax`
on an empty file. The end-to-end rows are one run each of `fprime-util
generate` and `fprime-util build --all -j 8` in `TestDeploymentsProject`, from
an empty build cache.

## Results

Machine: Linux x86-64 (Ubuntu, kernel 6.8), 8 cores of an Intel Xeon (a
cloud virtual machine), 31 GB of memory. nasa/fprime `devel` at `6d76adb952` with
`scripts/fprime/patches`; fpp-rust at the commit that added this file;
gcc 11.4, CMake 3.28.4, ninja 1.11.1 (the versions F Prime pins).

### The tools alone, whole model in one process

| Tool | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fpp-syntax | 48.8 | 578.3 | 1641.6 | 11.9x | 33.6x |
| fpp-check | 154.4 | 1118.9 | 3273.2 | 7.2x | 21.2x |
| fpp-depend | 46.7 | 375.4 | 1699.5 | 8.0x | 36.4x |
| fpp-locate-defs | 77.9 | 727.8 | 2266.0 | 9.3x | 29.1x |
| fpp-to-cpp | 418.8 | 3205.8 | 5829.0 | 7.7x | 13.9x |
| fpp-to-dict | 170.6 | 1185.3 | 3845.9 | 6.9x | 22.5x |
| fpp-to-layout | 169.9 | 1152.8 | 3380.8 | 6.8x | 19.9x |
| start-up | 1.5 | 3.4 | 411.0 | 2.4x | 282.7x |

`fpp-syntax` is lexing and parsing alone: 12 times faster than the native
image. The other tools are 7 to 9 times faster than the native image and 14
to 36 times faster than the JVM.

### As installed by pip, and the Ref deployment end to end

The `fprime-fpp` package of nasa/fpp starts its native image from a Python
launcher, which costs about 33 ms per process; the fpp-rust wheel installs
the executables themselves. Only `start-up` shows it in the tool rows:

| Tool | fpp-rust (ms) | scala-native (ms) | scala-jvm (ms) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| start-up | 1.3 | 36.5 | 408.4 | 27.2x | 304.0x |

| Ref deployment | fpp-rust (s) | scala-native (s) | scala-jvm (s) | fpp-rust vs scala-native | fpp-rust vs scala-jvm |
| --- | ---: | ---: | ---: | ---: | ---: |
| fprime-util generate | 8.6 | 10.3 | 67.1 | 1.2x | 7.8x |
| fprime-util build | 14.3 | 16.7 | 79.3 | 1.2x | 5.5x |

End to end the gain over the native image is small, 1.7 s of 10.3 s for the
generation and 2.4 s of 16.7 s for the build on 8 cores: most of that time is
CMake itself and the C++ compiler, which do not depend on the FPP tools, and
F Prime runs the tools on one module at a time, where the native image
already starts quickly. Against the JVM tools the whole build is 6 times
faster.

Numbers vary between runs by some 10% (compare the two measurements of the
same tool rows: table 1 and the run for table 2 agree within that). macOS and
aarch64 Linux have not been measured.
