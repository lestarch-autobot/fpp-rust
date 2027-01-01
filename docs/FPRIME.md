# fpp-rust in an F Prime build

fpp-rust replaces the nasa/fpp tools in an F Prime environment: it installs
as the same pip package (`fprime-fpp`), with the same executables, and the
F Prime build finds and accepts it without any option.

**The wheel is the FPP release that F Prime pins.** fpp-rust implements
nasa/fpp `8677d76`, which is the tag `v4.0.0a3`, and nasa/fprime `devel` at
the pinned commit requires `fprime-fpp==4.0.0a3`. The models of F Prime build
as they are, and every generated file is that of the release. See
[The FPP version of the wheel](#the-fpp-version-of-the-wheel).

## Install

The wheels are built by the [F Prime workflow](../.github/workflows/fprime.yml)
for Linux x86-64, Linux aarch64 (glibc 2.28 and later), macOS arm64 and macOS
x86-64, and attached to each run as the artifacts `fprime-fpp-<platform>`.
They are not on PyPI. In the virtual environment of an F Prime project:

```sh
pip install -r fprime/requirements.txt       # as usual; installs the nasa/fpp tools
pip install fprime_fpp-4.0.0a3+rust.*.whl     # replaces them: pip ranks the local version higher
fprime-fpp-implementation fpp-rust           # fails unless the tools of this package are first on PATH
fpp-check --help | head -n 1                 # fpp-check v4.0.0a3
fprime-util generate && fprime-util build    # no -DFPRIME_SKIP_TOOLS_VERSION_CHECK
```

or build the wheel from a checkout (Rust stable and `pip install maturin`):

```sh
scripts/fprime/wheel.sh                      # target/wheels/fprime_fpp-*.whl
```

To go back: `pip install --force-reinstall --no-deps fprime-fpp==4.0.0a3`.

## What the package is

| | nasa/fpp `fprime-fpp` 4.0.0a3 | fpp-rust `fprime-fpp` 4.0.0a3+rust.1 |
| --- | --- | --- |
| Executables | `fpp`, `fpp-check`, `fpp-depend`, `fpp-filenames`, `fpp-from-xml`, `fpp-locate-defs`, `fpp-locate-uses`, `fpp-syntax`, `fpp-to-cpp`, `fpp-to-dict`, `fpp-to-fpp`, `fpp-to-layout`, `fpp-to-json` | the same |
| Python module | `fprime_fpp`: the launcher, `python -m fprime_fpp`; `fprime_fpp.__main__.main()` runs the tool that `sys.argv[0]` names | the same: `python -m fprime_fpp <subcommand> ...` runs `fpp <subcommand> ...`, and `fprime_fpp.__main__.main()` runs the tool that `sys.argv[0]` names. Also `fprime_fpp.IMPLEMENTATION` (`"fpp-rust"`) and `fprime_fpp.FPP_COMMIT` |
| License files | `LICENSE.txt`, `NOTICE.txt` in the package metadata | the same names, the license and notice of this repository |
| Entry points | `console_scripts` metadata, one per executable (13): pip writes a Python script per tool | none, by design (below): the executables are files of the wheel |
| Installed size | about 60 MB: one native image and the launchers | about 13 MB: the executable `fpp` (8 MB) holds the tools, and each `fpp-<tool>` is a launcher of 0.4 MB that replaces itself with `fpp` |
| How they start | Python launchers that start one native image (`fpp check ...`), or `fpp.jar` on a JVM where there is no native image | native launchers that start `fpp`; no Python, no JVM |
| Version | 4.0.0a3; `fpp-check --help` prints `fpp-check v4.0.0a3` | 4.0.0a3+rust.1; `--help` prints the same |
| Platforms | wheels for Linux x86-64 and aarch64 (manylinux 2.28) and macOS; a `py3-none-any` wheel with `fpp.jar` for the rest (needs Java) | wheels for the same platforms; a source distribution for the rest (needs cargo) |

- **Name and version.** F Prime pins `fprime-fpp==4.0.0a3` in
  `requirements.txt`. The wheel has that version with a local version label,
  `4.0.0a3+rust.<n>` (PEP 440; `fpp/pyproject.toml`). The pin matches it, so
  `pip install -r requirements.txt` keeps it, and pip
  ranks it above the plain 4.0.0a3, so `pip install <wheel>` replaces the
  nasa/fpp package without `--force-reinstall`. `pip list` shows the label.
  The price is one line: `fprime-util` compares the installed version with
  the pin as text and prints `[WARNING] fprime-fpp has unexpected version.
  Expected: 4.0.0a3 found 4.0.0a3+rust.1` on each build, which then goes on.
  The tools print the version without the label.
- **Version check.** The F Prime build (`cmake/autocoder/fpp.cmake`) runs
  `fpp-depend`, `fpp-to-cpp`, `fpp-locate-defs` and `fpp-to-dict` with
  `--help`, and requires the version in the first line to end with the version
  that `fprime-version-check` reads from `requirements.txt`. The tools of the
  wheel are compiled with `FPP_VERSION=v4.0.0a3` and print it. A plain `cargo
  build` reports the version of the pinned nasa/fpp commit, as the reference
  tools built from that commit do: now the same `v4.0.0a3`, and a longer
  one that F Prime rejects unless the check is skipped (`v4.0.0a2-17-g3dc48312f`
  at the pin before) once the pin is past the tag.
- **`fpp-to-json`**: nasa/fpp removed the tool; its package keeps the name
  for a launcher that prints `[ERROR] fpp-to-json is no longer supported.
  Please migrate to fprime-fpp-python` and exits with status 215. The
  executable of this wheel does the same. F Prime does not run it.
- **No `console_scripts` for the tools: the one difference that is kept.**
  With entry points, pip writes a Python script for each tool into the
  directory of the executables, in place of the executable itself; each run
  then starts Python first (38 ms against 2 ms for `fpp-check --help` on the
  benchmark machine, and F Prime runs the tools hundreds of times per
  build). So `importlib.metadata.entry_points()` lists nothing for this
  package; its check `fprime-fpp-implementation` (below) is an executable
  too. F Prime and the packages of its
  `requirements.txt` do not read the entry points of `fprime-fpp` nor import
  `fprime_fpp` (searched the Python files of an environment made from
  `requirements.txt`, and F Prime itself).
- **One executable.** The launchers need `fpp` in their directory; copied
  elsewhere alone, a launcher fails with `cannot run .../fpp: ...; reinstall
  fprime-fpp`. A symbolic link to a launcher works. A plain `cargo build`
  (no feature `multicall`) gives self-contained executables instead.
- **Which package is installed.** The wheel has the command
  `fprime-fpp-implementation`: it prints `fpp-rust` and the nasa/fpp commit,
  and fails when the `fpp-check` first on `PATH` is not the one of the
  package; `fprime-fpp-implementation fpp-rust` is the same check for a
  build script. The nasa/fpp package has no such command, so where that
  package is installed the command is not found. `python -c "import
  fprime_fpp; print(fprime_fpp.IMPLEMENTATION, fprime_fpp.FPP_COMMIT)"`
  prints the same two; with the nasa/fpp package it fails
  (`AttributeError`).
- **Reinstalling.** `pip install <wheel>` over the nasa/fpp package replaces
  it, and `pip install -r requirements.txt` afterwards keeps the wheel (pip
  25.0.1; the F Prime workflow does both and checks). Two commands bring
  back the nasa/fpp tools from PyPI: `pip install --force-reinstall
  fprime-fpp==4.0.0a3` and a new environment. So check after changing an
  environment, with `fprime-fpp-implementation` or, from a checkout,
  `scripts/fprime/check-implementation.sh`, which prints `fpp-rust` or
  `nasa`, and with the expected name as its argument fails when the other
  one is installed or when the tools first on `PATH` are not those of the
  package. `scripts/fprime/build.sh` runs that check before it builds when
  `FPRIME_FPP_IMPLEMENTATION` is set, as every build of the F Prime workflow
  does. The package is not on PyPI.
- **Platforms without a wheel** (musl, glibc before 2.28, other
  architectures): `pip install fprime_fpp-4.0.0a3+rust.1.tar.gz`, the source
  distribution that CI builds, installs and attaches next to the wheels; it
  compiles the same package and needs cargo (about three minutes). There is
  no wheel that runs everywhere, as the jar of nasa/fpp does. Windows has
  neither package (nasa/fpp publishes no Windows wheel; its jar wheel
  installs there).
- **Local wheels.** `scripts/fprime/wheel.sh` tags the wheel with the glibc
  of the machine (`manylinux_2_34` on Ubuntu 22.04 and the like); the wheels
  of CI are built in the manylinux 2.28 image. Use the CI wheels on other
  machines.
- **Same commit, same wheel.** `scripts/fprime/wheel.sh` and the workflow set
  `SOURCE_DATE_EPOCH` to the time of the commit; two builds of one commit on
  one machine give the same file (compared by checksum, maturin 1.16).

## The FPP version of the wheel

fpp-rust implements nasa/fpp at commit `8677d76`, the tag `v4.0.0a3`, and
nasa/fprime `devel` at the commit pinned in `scripts/fprime/pins.sh`
(`93b672bac7`) requires `fprime-fpp==4.0.0a3`. The wheel, the nasa/fpp
release and the reference tools built from the pinned commit are therefore
the same FPP: F Prime builds without a change to its models, and the
generated files of the three are identical (measured below).

That holds until nasa/fpp `main` moves past the tag. The pin of fpp-rust
follows `main`, so the wheel may then generate what the release that F Prime
pins does not, and a model of F Prime may need a change before F Prime makes
it. `scripts/fprime/checkout.sh` applies the patches in
`scripts/fprime/patches` for that case; there is none now. (Between
`v4.0.0a2` and `v4.0.0a3` there was one: the enumerations `Opcode`,
`EventId`, `ChannelId` and `ParamId` of a component base class got their
names, and `Svc/CmdDispatcher` had event parameters named `Opcode`, which
F Prime has since renamed.)

## Evidence

All of it on Linux x86-64 with the scripts in `scripts/fprime`. The framework
and ref builds were measured at nasa/fpp `8677d76` on nasa/fprime `devel` at
`93b672bac7` (gcc 15.3); the three unit-test builds, the project build and
the checks of the F Prime CI were last measured by hand at nasa/fpp
`55fe3cc` on nasa/fprime `6d76adb952` (gcc 11.4), and the workflow repeats
them at the current pins:

```sh
scripts/fprime/checkout.sh ~/fprime
PATH=<tools>:$PATH scripts/fprime/build.sh ~/fprime out/<tools>   # five builds
scripts/fprime/compare.sh out/ref out/rust
```

`build.sh` runs `fprime-util generate` and `fprime-util build --all` (with
`--ut` for the unit-test builds) and collects every file of the build cache
that is not compiler, CMake, ninja or cargo state: all `*Ac.*` files,
dictionaries, the `fpp-cache` dependency files, `locs.fpp`, import and
source lists, configuration headers. (No layouts: the F Prime build does not
run `fpp-to-layout`; the supplemental tests compare it with the reference.)
Files that are executable, or in `bin` or `lib`, are taken for compiler
output and left out. The build runs the FPP tools through recording scripts,
and each run is collected as well: directory, arguments, standard output,
standard error and exit status. `compare.sh` is `diff -r` plus a comparison
of the file permissions: nothing is normalized. It fails when a build holds
less than a build generates (fewer than 500 `*Ac.*` files or 100 runs of
`fpp-to-cpp`, no `locs.fpp`, no dictionary of a deployment), so two empty
directories do not compare equal. Both tool sets build at the same absolute path, one after the
other, so the paths inside the files are equal.

No model of nasa/fprime has a vector or a range type, and the C++ of these is
not that of the reference ([V4.md](V4.md)). `scripts/fprime/v4-types.sh
~/fprime` compiles the C++ of a model that has them, with the headers of
nasa/fprime, and runs a program on the types.

### Generated files against the reference at the pinned commit

fpp-rust against the reference tools built from the pinned nasa/fpp commit
(the native image for the first two rows, `fpp.jar` for the others):

| Build | Where | Generated sources (`*Ac.*`) | Tool runs | Differences |
| --- | --- | ---: | ---: | ---: |
| framework | `fprime` | 819 | 279 | 0 |
| ref (the Ref deployment) | `fprime/TestDeploymentsProject` | 897 | 290 | 0 |
| framework-ut | `fprime`, `--ut` | 819 | 366 | 0 |
| ref-ut | `fprime/TestDeploymentsProject`, `--ut` | 911 | 311 | 0 |
| fpptest-ut | `fprime/FppTestProject`, `--ut` | 1286 | 352 | 0 |

The generated sources and the tool runs are the evidence. The comparison
covers more files (4707 to 7394 per build), but most of them are
bookkeeping that follows from the rest: four records per tool run
(arguments, output, error output, status), dependency lists, dictionaries,
`locs.fpp` and files of `fprime-util`. Do not quote the totals as generated
files.

All ten builds succeed. `FppTestProject` is a unit-test project: F Prime
does not build it without `--ut`. The [F Prime workflow](../.github/workflows/fprime.yml)
repeats the comparison on every pull request, with the wheel installed and
the version check on, and is required on `main`:

| Platform | Builds compared with the reference |
| --- | --- |
| Linux x86-64 | all five, and `project` (below) |
| Linux aarch64, macOS arm64 | framework, ref |
| macOS x86-64 | none: the wheel is built, installed and run |

The unit-test builds are compared on one platform in every run, and on Linux
aarch64 and macOS arm64 in the weekly run only, because they add no model
and no tool: they run the same tools on the same files plus the test models,
with `-u` and `-t`. Each takes 10 to 25 minutes per tool set on the hosted
runners, and the macOS runners are the scarce ones.

### A build that does not compile

A build of the workflow that fails in compiling builds on past the failure
(`FPRIME_KEEP_GOING=1` of `scripts/fprime/build.sh`) and records its
compiler errors. `scripts/fprime/compare-failures.sh` then requires the same
errors and the same failed build steps (every `FAILED:` record: translation
units, links, generated files), of the build with the reference
tools: with them the job passes, prints them and warns in its summary;
with any difference, or a failure of one tool set alone, it fails. The
generated files are compared as always. Nothing is built with `-Wno-error`
and no module is left out. What a failed target keeps from being generated
is not compared, with either tool set (9 of 6,630 files of framework-ut
below).

One such failure is known: a defect of the sources of nasa/fprime, not of
the tools.

| | |
| --- | --- |
| Build | framework-ut, ref-ut and fpptest-ut (weekly run and runs started by hand on Linux aarch64) |
| File | `Svc/Ccsds/CfdpManager/Engine.cpp:1220:61`, in `Engine::cancelTransaction`, nasa/fprime `93b672bac7` |
| Error | `'<anonymous>' may be used uninitialized [-Werror=maybe-uninitialized]` |
| Compiler | `c++ (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0`, aarch64, runner image `ubuntu24-arm64/20261213.212` |
| With fpp-rust, the reference jar at `8677d76` and `fprime-fpp` 4.0.0a3 | the same error, the only one ([run](https://github.com/lestarch-autobot/fpp-rust/actions/runs/50564867502)) |
| Linux x86-64 (`ubuntu-latest`, same run) | compiles |

nasa/fprime builds its unit tests on `ubuntu-22.04` (x86-64) and
`macos-latest` (`framework.yml`, `ref.yml`, `fpp-tests.yml` at the pinned
commit): no job of its own compiles them with this compiler on aarch64.

`project` is a project outside the F Prime repository
(`scripts/fprime/project.sh`): F Prime in `lib/fprime`, the Ref deployment,
no validation flags, in a directory named `my proj ünï`.
It builds with fpp-rust and with the reference, and the generated files are
identical.

### Generated files against the version that F Prime pins

fpp-rust against the native image of `fprime-fpp` 4.0.0a3 as pip installs
it, same model, with `scripts/fprime/compare.sh out/release out/rust`: the
same comparison as against the reference, nothing normalized.

| Build | Generated sources (`*Ac.*`) | Tool runs | Differences |
| --- | ---: | ---: | ---: |
| framework | 819 | 279 | 0 |
| ref | 897 | 290 | 0 |

The workflow runs this comparison too. The dictionary of Ref
(`RefTopologyDictionary.json`) is among the files: it has the section
`componentInstances` that nasa/fpp 4.0.0a3 added (45 instances), which
nasa/fprime documents in `docs/reference/fpp-json-dict.md` and whose GDS
(`fprime-gds` 4.4.2a3) loads: its command, channel and event loaders read
the file (124, 192 and 362 entries) and do not look at the section.

### The checks of the F Prime CI that involve FPP

Run with the wheel installed by pip in a fresh environment, version check on
(`fprime-util generate` without options):

| F Prime CI job | Command | Result |
| --- | --- | --- |
| Framework build | `fprime-util generate && fprime-util build --all` in `fprime` | pass |
| Ref build | the same in `TestDeploymentsProject` | pass |
| Framework unit tests | `fprime-util generate --ut && fprime-util check --all` in `fprime` | pass: 140 of 140 tests |
| Ref unit tests | the same in `TestDeploymentsProject` | pass: 2 of 2 tests |
| FppTest | `fprime-util generate --ut` in `FppTestProject`, `fprime-util build --ut` and `fprime-util check` in `FppTestProject/FppTest` | pass: 19 of 19 tests |
| FppTest, direct port calls | the same with `-DFPRIME_ENABLE_DIRECT_PORT_CALLS=ON` | pass: 2 of 2 tests |
| Ref integration tests | `fprime-gds -n -g none --dictionary RefTopologyDictionary.json`, the `Ref` executable, `pytest Ref --deployment-config Ref/test/int/int_config.json` | pass: 30 of 30 tests, under valgrind (2026-12-19, `main` at `7fa412072`, nasa/fprime `93b672bac7`, `fprime-gds` 4.4.2a3, `fprime-wasm` v0.2.0-rc.7) |

The workflow runs the first five rows on every pull request (the builds on
three platforms, the unit tests on Linux x86-64 in the job `F Prime unit
tests`), and the integration tests on every push to `main`, once a week and when
started by hand, not on pull requests (job
`F Prime Ref integration tests with the GDS`): they wait on a live system,
which is too slow and too dependent on timing to gate every pull request.
The direct-port row was run by hand on Linux x86-64: it repeats the FppTest
build.

The integration tests load the dictionary that `fpp-to-dict` wrote into the
F Prime GDS, send commands and check events, telemetry, parameters, sequences
and data products against it; the dictionary has the section
`componentInstances`, which the GDS reads past. As in the F Prime CI
(`ref.yml`), the executable runs under valgrind and `fprime-wasm` is
installed: without it the 14 tests of `test_rust.py` and `test_fpy.py`
skip, as they did in this workflow up to `7fa412072` (16 passed, 14
skipped). The job fails when a test is skipped
(`scripts/fprime/check-junit.py`). Not run: the jobs for other platforms
(cross-compilation, Raspberry Pi, Zephyr and the like), which run the same
tools on the same models, and the fprime-community reference projects.

`fprime-util` prints no version warning with this wheel: neither its
comparison of the installed packages with `requirements.txt` nor the tools
version check of the build objects.

## Platforms

- Linux x86-64, Linux aarch64 and macOS arm64: on every pull request the
  workflow builds the wheel, installs it, builds the F Prime framework and
  Ref with it, and compares every generated file with the files of the
  reference jar (on a JVM) and of the `fprime-fpp` release on the same
  platform. On Linux x86-64 the unit-test builds (framework-ut, ref-ut,
  fpptest-ut) are compared with the reference jar as well; on the other two
  platforms they are built and compared in the weekly run only.
- glibc: the Linux wheels are built in the manylinux 2.28 container and the
  workflow installs and runs them in an AlmaLinux 8 container (glibc 2.28,
  the base of RHEL and UBI 8). No F Prime build runs there. A wheel built
  locally with `scripts/fprime/wheel.sh` is tagged for the glibc of the
  machine instead (`manylinux_2_34` on Ubuntu 22.04) and does not install on
  an older one; `scripts/fprime/wheel.sh --zig --compatibility
  manylinux_2_28` (needs `pip install ziglang`) builds for 2.28 as CI does.
- No wheel for musl (Alpine) or for glibc older than 2.28, and no
  `py3-none-any` wheel: there the source distribution
  (`fprime_fpp-4.0.0a3+rust.1.tar.gz`, see "What the package is") installs, which
  needs cargo; the nasa/fpp package falls back to its jar on a JVM instead.
- macOS x86-64: the wheel is built, installed and run (version, `fpp-check`
  of a model) on an Intel runner; no F Prime build and no comparison of
  generated files there.
- Windows: not a target. F Prime does not build there natively, and no
  `fprime-fpp` wheel is built for it. Nothing of the compiler tools has been
  run on Windows. Known obstacles: a checkout needs
  `git config core.protectNTFS false` and a sparse checkout without
  `tests/supplemental`, because supplemental tests have file names with a
  colon (the pip workflow of the fpp-tools wheels does this); the reference
  test suites are shell scripts; and the reference writes paths with the
  separators of the host into generated files and `locs.fpp`, which has not
  been compared there.
