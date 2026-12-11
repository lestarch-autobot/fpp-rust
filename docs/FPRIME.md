# fpp-rust in an F Prime build

fpp-rust replaces the nasa/fpp tools in an F Prime environment: it installs
as the same pip package (`fprime-fpp`), with the same executables, and the
F Prime build finds and accepts it without any option.

**One limitation first.** The wheel carries the version number that F Prime
pins (4.0.0a2) but generates the code of the newer nasa/fpp commit that
fpp-rust implements (`3dc4831`). With it, a build inside the F Prime
repository (framework, Ref, FppTest: the builds that compile with
`-Wshadow -Werror`) does not compile `Svc/CmdDispatcher` until a seven-line
model patch is applied; the nasa/fpp tools built from `3dc4831` fail in the
same way. A project of its own that does not turn those flags on builds
unpatched. The wheel is a drop-in replacement for the nasa/fpp native build
of that commit, not for
the 4.0.0a2 release. See
[The FPP version of the wheel is newer than its number](#the-fpp-version-of-the-wheel-is-newer-than-its-number).

## Install

The wheels are built by the [F Prime workflow](../.github/workflows/fprime.yml)
for Linux x86-64, Linux aarch64 (glibc 2.28 and later), macOS arm64 and macOS
x86-64, and attached to each run as the artifacts `fprime-fpp-<platform>`.
They are not on PyPI. In the virtual environment of an F Prime project:

```sh
pip install -r fprime/requirements.txt       # as usual; installs the nasa/fpp tools
pip install fprime_fpp-4.0.0a2+rust.*.whl     # replaces them: pip ranks the local version higher
fprime-fpp-implementation fpp-rust           # fails unless the tools of this package are first on PATH
fpp-check --help | head -n 1                 # fpp-check v4.0.0a2
fprime-util generate && fprime-util build    # no -DFPRIME_SKIP_TOOLS_VERSION_CHECK
```

or build the wheel from a checkout (Rust stable and `pip install maturin`):

```sh
scripts/fprime/wheel.sh                      # target/wheels/fprime_fpp-*.whl
```

To go back: `pip install --force-reinstall --no-deps fprime-fpp==4.0.0a2`.

## What the package is

| | nasa/fpp `fprime-fpp` 4.0.0a2 | fpp-rust `fprime-fpp` 4.0.0a2+rust.1 |
| --- | --- | --- |
| Executables | `fpp`, `fpp-check`, `fpp-depend`, `fpp-filenames`, `fpp-from-xml`, `fpp-locate-defs`, `fpp-locate-uses`, `fpp-syntax`, `fpp-to-cpp`, `fpp-to-dict`, `fpp-to-fpp`, `fpp-to-layout`, `fpp-to-json` | the same |
| Python module | `fprime_fpp`: the launcher, `python -m fprime_fpp`; `fprime_fpp.__main__.main()` runs the tool that `sys.argv[0]` names | the same: `python -m fprime_fpp <subcommand> ...` runs `fpp <subcommand> ...`, and `fprime_fpp.__main__.main()` runs the tool that `sys.argv[0]` names. Also `fprime_fpp.IMPLEMENTATION` (`"fpp-rust"`) and `fprime_fpp.FPP_COMMIT` |
| License files | `LICENSE.txt`, `NOTICE.txt` in the package metadata | the same names, the license and notice of this repository |
| Entry points | `console_scripts` metadata, one per executable (13): pip writes a Python script per tool | none, by design (below): the executables are files of the wheel |
| Installed size | about 60 MB: one native image and the launchers | about 13 MB: the executable `fpp` (8 MB) holds the tools, and each `fpp-<tool>` is a launcher of 0.4 MB that replaces itself with `fpp` |
| How they start | Python launchers that start one native image (`fpp check ...`), or `fpp.jar` on a JVM where there is no native image | native launchers that start `fpp`; no Python, no JVM |
| Version | 4.0.0a2; `fpp-check --help` prints `fpp-check v4.0.0a2` | 4.0.0a2+rust.1; `--help` prints the same |
| Platforms | wheels for Linux x86-64 and aarch64 (manylinux 2.28) and macOS; a `py3-none-any` wheel with `fpp.jar` for the rest (needs Java) | wheels for the same platforms; a source distribution for the rest (needs cargo) |

- **Name and version.** F Prime pins `fprime-fpp==4.0.0a2` in
  `requirements.txt`. The wheel has that version with a local version label,
  `4.0.0a2+rust.<n>` (PEP 440; `fpp/pyproject.toml`). The pin matches it, so
  `pip install -r requirements.txt` keeps it, and pip
  ranks it above the plain 4.0.0a2, so `pip install <wheel>` replaces the
  nasa/fpp package without `--force-reinstall`. `pip list` shows the label.
  The price is one line: `fprime-util` compares the installed version with
  the pin as text and prints `[WARNING] fprime-fpp has unexpected version.
  Expected: 4.0.0a2 found 4.0.0a2+rust.1` on each build, which then goes on.
  The tools print the version without the label. When a build fails in a
  way that the release does not (`Svc/CmdDispatcher`, below), look at `pip
  list` first.
- **Version check.** The F Prime build (`cmake/autocoder/fpp.cmake`) runs
  `fpp-depend`, `fpp-to-cpp`, `fpp-locate-defs` and `fpp-to-dict` with
  `--help`, and requires the version in the first line to end with the version
  that `fprime-version-check` reads from `requirements.txt`. The tools of the
  wheel are compiled with `FPP_VERSION=v4.0.0a2` and print it. A plain `cargo
  build` reports the version of the pinned nasa/fpp commit instead
  (`v4.0.0a2-17-g3dc48312f`, as the reference tools built from that commit do),
  which F Prime rejects unless the check is skipped.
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
  fprime-fpp==4.0.0a2` and a new environment. So check after changing an
  environment, with `fprime-fpp-implementation` or, from a checkout,
  `scripts/fprime/check-implementation.sh`, which prints `fpp-rust` or
  `nasa`, and with the expected name as its argument fails when the other
  one is installed or when the tools first on `PATH` are not those of the
  package. `scripts/fprime/build.sh` runs that check before it builds when
  `FPRIME_FPP_IMPLEMENTATION` is set, as every build of the F Prime workflow
  does. The package is not on PyPI.
- **Platforms without a wheel** (musl, glibc before 2.28, other
  architectures): `pip install fprime_fpp-4.0.0a2+rust.1.tar.gz`, the source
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

## The FPP version of the wheel is newer than its number

fpp-rust implements nasa/fpp at commit `3dc4831`, 17 commits after
v4.0.0a2. One of them changes generated code: nasa/fpp `46fd4cdc4` names the
four enumerations of identifiers in a component base class, which were
anonymous in v4.0.0a2:

```diff
-    enum {
+    enum Opcode {       // also: EventId, ChannelId, ParamId
```

Consequences on nasa/fprime `devel` at the pinned commit `6d76adb952`, which
still targets v4.0.0a2:

1. The generated `*ComponentAc.hpp` files differ from those of the v4.0.0a2
   tools in exactly these lines (measured below), and in nothing else.
2. `Svc/CmdDispatcher` does not compile where shadowing is an error: its
   events have a parameter named `Opcode`, which now shadows `enum Opcode`.
   This is a property of FPP since `46fd4cdc4`: the reference Scala tools built
   from that commit fail in the same way (7 errors in
   `CommandDispatcherComponentAc.cpp`, same messages).

Which builds that affects:

| Build | Needs the patch |
| --- | --- |
| Inside the F Prime repository: framework, Ref, FppTest and their unit tests. F Prime compiles these with `-Wshadow -Werror` (`fprime_add_validation_flags`, `cmake/flags.cmake`) | yes |
| A project that calls `fprime_add_validation_flags` or sets those flags itself | yes |
| Any other project that uses F Prime as a library (the usual layout) | no: builds with status 0 and no warning |

The last row is built in CI: the out-of-tree project of
`scripts/fprime/project.sh` uses an unpatched copy of `Svc/CmdDispatcher`.

The patch is
[`scripts/fprime/patches/cmd-dispatcher-opcode.patch`](../scripts/fprime/patches/cmd-dispatcher-opcode.patch):
`Opcode` becomes `opCode` in seven event parameters. F Prime will need the
same change when it moves to the next FPP release; no branch or pull request
of nasa/fprime does so yet (searched on 2026-12-04). `devel` has moved past
the commit pinned in `scripts/fprime/pins.sh`: at `4edc239` (2026-12-05) it
still pins 4.0.0a2 and has the seven parameters, so the table holds there
too. Only the pinned commit is built and compared here.

`scripts/fprime/checkout.sh` checks out the pinned commit and applies it.

The 17 commits of nasa/fpp from tag `v4.0.0a2` to `3dc4831`:

| Commit | Subject | Changes generated output |
| --- | --- | --- |
| `46fd4cdc4` | Make ParamId, EventId, Opcode, and ChannelId named enums | yes: `enum {` becomes `enum <name> {` in `*ComponentAc.hpp` (the only commit that touches `compiler/lib/src/main`) |
| `2eb9f61d6` | Update component code generation references for named enums | no (expected output of tests) |
| `ec6ab3f0a` | Update check-cpp configuration | no (test models) |
| `0346fc032` | Merge pull request #1187 (named enums) | merge of the three above |
| `20b6d16bc` | Merge pull request #1127 (purge-json) | no (already in the release) |
| `421f9e6dc` | Disable FPP tests in CI on the JVM | no (CI) |
| `e72f4d90c` | Merge pull request #1196 | merge of the above |
| `ce4d20e99` | Add deployment, implements, system to reserved words | no (specification text only) |
| `55fe3cc69` | Merge pull request #1197 | merge of the above |
| `701fadace` | Allow annotations on individual topology connections | no (syntax: `fpp-syntax`, `fpp-to-fpp` and `fpp-format` keep the annotations; no code generator reads them) |
| `fc8602aa8` | Pass an identity function to annotatedElementSequence | no (refactoring) |
| `c4f8d6af1` | Update test outputs for annotated connections | no (expected output of tests) |
| `609556a9d`, `2bdca38c1` | Merge remote-tracking branch 'nasa/main' | merges |
| `a98042ecf` | Document annotations on topology connections | no (specification and user's guide) |
| `18fcab5f6` | Regenerate the HTML for the spec and the User's Guide | no (documents) |
| `3dc48312f` | Merge pull request #1190 | merge of the above |

## Evidence

All of it on Linux x86-64, nasa/fprime `devel` at `6d76adb952` plus the patch,
gcc 11.4, with the scripts in `scripts/fprime`:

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

### Generated files against the reference at the pinned commit

fpp-rust against `fpp.jar` built from nasa/fpp `55fe3cc`:

| Build | Where | Generated sources (`*Ac.*`) | Tool runs | Differences |
| --- | --- | ---: | ---: | ---: |
| framework | `fprime` | 817 | 288 | 0 |
| ref (the Ref deployment) | `fprime/TestDeploymentsProject` | 909 | 307 | 0 |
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

`project` is a project outside the F Prime repository
(`scripts/fprime/project.sh`): F Prime in `lib/fprime`, the Ref deployment,
no validation flags, **no model patch**, in a directory named `my proj ünï`.
It builds with fpp-rust and with the reference, and the generated files are
identical.

### Generated files against the version that F Prime pins

fpp-rust against the native image of `fprime-fpp` 4.0.0a2, same model, with
`scripts/fprime/compare-release.py out/release out/rust`. The script lists
every differing file with the enumerations that explain it and fails on any
other difference: a differing line must be `enum {` that became `enum Opcode
{`, `enum EventId {`, `enum ChannelId {` or `enum ParamId {`.

| Build | Generated sources (`*Ac.*`) | of them differ | Lines | Other differences |
| --- | ---: | ---: | ---: | ---: |
| framework | 817 | 57 | 118 | 0 |
| ref | 909 | 64 | 139 | 0 |

All differing files are `*ComponentAc.hpp`. The reference jar at `55fe3cc`
against the release gives the same list. The workflow runs this comparison
too.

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
| Ref integration tests | `fprime-gds -n -g none --dictionary RefTopologyDictionary.json`, the `Ref` executable, `pytest Ref --deployment-config Ref/test/int/int_config.json` | pass: 19 of 19 tests |

The workflow runs the first five rows on every pull request (the builds on
three platforms, the unit tests on Linux x86-64 in the job `F Prime unit
tests`), and the integration tests once a week and when started by hand (job
`F Prime Ref integration tests with the GDS`): they wait on a live system,
which is too slow and too dependent on timing to gate every pull request.
The direct-port row was run by hand on Linux x86-64: it repeats the FppTest
build.

The integration tests load the dictionary that `fpp-to-dict` wrote into the
F Prime GDS, send commands and check events, telemetry, parameters, sequences
and data products against it. They ran without valgrind (the F Prime CI runs
the executable under valgrind). Not run: the jobs for other platforms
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
  (`fprime_fpp-4.0.0a2+rust.1.tar.gz`, see "What the package is") installs, which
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
