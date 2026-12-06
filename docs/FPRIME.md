# fpp-rust in an F Prime build

fpp-rust replaces the nasa/fpp tools in an F Prime environment: it installs
as the same pip package (`fprime-fpp`), with the same executables, and the
F Prime build finds and accepts it without any option.

**One limitation first.** The wheel carries the version number that F Prime
pins (4.0.0a2) but generates the code of the newer nasa/fpp commit that
fpp-rust implements (`55fe3cc`). With it, F Prime `devel` at the pinned commit
does not compile `Svc/CmdDispatcher` until a seven-line model patch is
applied; the nasa/fpp tools built from `55fe3cc` fail in the same way. It is
a drop-in replacement for the nasa/fpp native build of that commit, not for
the 4.0.0a2 release. See
[The FPP version of the wheel is newer than its number](#the-fpp-version-of-the-wheel-is-newer-than-its-number).

## Install

The wheels are built by the [F Prime workflow](../.github/workflows/fprime.yml)
for Linux x86-64, Linux aarch64 (glibc 2.28 and later), macOS arm64 and macOS
x86-64, and attached to each run as the artifacts `fprime-fpp-<platform>`.
They are not on PyPI. In the virtual environment of an F Prime project:

```sh
pip install -r fprime/requirements.txt       # as usual; installs the nasa/fpp tools
pip install --force-reinstall --no-deps fprime_fpp-4.0.0a2-*.whl
fpp-check --help | head -n 1                 # fpp-check v4.0.0a2
fprime-util generate && fprime-util build    # no -DFPRIME_SKIP_TOOLS_VERSION_CHECK
```

or build the wheel from a checkout (Rust stable and `pip install maturin`):

```sh
scripts/fprime/wheel.sh                      # target/wheels/fprime_fpp-*.whl
```

To go back: `pip install --force-reinstall --no-deps fprime-fpp==4.0.0a2`.

## What the package is

| | nasa/fpp `fprime-fpp` 4.0.0a2 | fpp-rust `fprime-fpp` 4.0.0a2 |
| --- | --- | --- |
| Executables | `fpp`, `fpp-check`, `fpp-depend`, `fpp-filenames`, `fpp-from-xml`, `fpp-locate-defs`, `fpp-locate-uses`, `fpp-syntax`, `fpp-to-cpp`, `fpp-to-dict`, `fpp-to-fpp`, `fpp-to-layout`, `fpp-to-json` | the same |
| Python module | `fprime_fpp`: the launcher, `python -m fprime_fpp` | `fprime_fpp`: `python -m fprime_fpp <subcommand> ...` runs `fpp <subcommand> ...` |
| License files | `LICENSE.txt`, `NOTICE.txt` in the package metadata | the same names, the license and notice of this repository |
| Entry points | `console_scripts` metadata, one per executable (13) | none: the executables are files of the wheel and there is no `entry_points.txt`, so `importlib.metadata.entry_points()` lists nothing. F Prime does not read entry points; it runs the executables from `PATH` |
| Installed size | about 60 MB: one native image and the launchers | about 95 MB: twelve executables of about 8 MB, each linked on its own |
| How they start | Python launchers that start one native image (`fpp check ...`), or `fpp.jar` on a JVM where there is no native image | the executables themselves; no Python, no JVM |
| Version | `fpp-check --help` prints `fpp-check v4.0.0a2` | the same |
| Platforms | Linux x86-64 and aarch64 (manylinux 2.28), macOS | the same |

- **Name and version.** F Prime pins `fprime-fpp==4.0.0a2` in
  `requirements.txt`. The wheel has exactly that version, so `pip install -r
  requirements.txt` keeps it, `pip check` passes and `fprime-util` does not
  warn (it compares the installed version with the pin as text, so a local
  label such as `4.0.0a2+rust` draws "unexpected version"). `pip list` cannot
  tell the two packages apart; `pip show fprime-fpp` can: the summary of this
  one says "the native Rust implementation (fpp-rust)" and its home page is
  this repository. Neither `pip list` nor `fpp-check --help` shows it, so when
  a build fails in a way that the release does not (`Svc/CmdDispatcher`,
  below), run `pip show fprime-fpp` first; `file "$(command -v fpp-check)"`
  also tells: an executable here, a Python script in the nasa/fpp package.
  The version lives in `fpp/pyproject.toml`.
- **Version check.** The F Prime build (`cmake/autocoder/fpp.cmake`) runs
  `fpp-depend`, `fpp-to-cpp`, `fpp-locate-defs` and `fpp-to-dict` with
  `--help`, and requires the version in the first line to end with the version
  that `fprime-version-check` reads from `requirements.txt`. The tools of the
  wheel are compiled with `FPP_VERSION=v4.0.0a2` and print it. A plain `cargo
  build` reports the version of the pinned nasa/fpp commit instead
  (`v4.0.0a2-9-g55fe3cc69`, as the reference tools built from that commit do),
  which F Prime rejects unless the check is skipped.
- **`fpp-to-json`**: nasa/fpp removed the tool; its package keeps the name
  for a launcher that prints `[ERROR] fpp-to-json is no longer supported.
  Please migrate to fprime-fpp-python` and exits with status 215. The
  executable of this wheel does the same. F Prime does not run it.
- **Not the same:** code that imports `fprime_fpp.__main__.main` and sets
  `sys.argv[0]` to pick the tool, or that reads the `console_scripts` entry
  points of the package, does not work with this wheel. Nothing that the requirements of F Prime
  install imports `fprime_fpp` (searched the Python files of an environment
  made from `requirements.txt`, and F Prime itself).
- **Reinstalling.** Both packages are `fprime-fpp` 4.0.0a2, so pip sees no
  difference: `pip install -r requirements.txt` keeps whichever is installed,
  and `pip install --force-reinstall fprime-fpp==4.0.0a2` (or a new
  environment) brings back the nasa/fpp tools from PyPI without a word. Check
  with `pip show fprime-fpp` after changing an environment. The wheel is not
  on PyPI; there is no source distribution (the crate depends on the other
  crates of this workspace by path), so pip can only install the built wheels.
- **Same commit, same wheel.** `scripts/fprime/wheel.sh` and the workflow set
  `SOURCE_DATE_EPOCH` to the time of the commit; two builds of one commit on
  one machine give the same file (compared by checksum, maturin 1.16).

## The FPP version of the wheel is newer than its number

fpp-rust implements nasa/fpp at commit `55fe3cc`, nine commits after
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
2. `Svc/CmdDispatcher` does not compile: its events have a parameter named
   `Opcode`, which now shadows `enum Opcode`, and F Prime compiles with
   `-Wshadow -Werror`. This is a property of FPP at `55fe3cc`: the reference
   Scala tools built from that commit fail in the same way (7 errors in
   `CommandDispatcherComponentAc.cpp`, same messages). No branch or pull request of nasa/fprime moves to the
   newer FPP yet (searched on 2026-12-04; `devel` still pins 4.0.0a2 and has
   the seven parameters). `devel` has moved past the commit pinned here
   (`scripts/fprime/pins.sh`); at `4edc239` (2026-12-05) it has the same pin
   and the same parameters, so a user of current `devel` needs the patch too.
   Only the pinned commit is built and compared here. Until one does, the model needs the one-word
   change in
   [`scripts/fprime/patches/cmd-dispatcher-opcode.patch`](../scripts/fprime/patches/cmd-dispatcher-opcode.patch)
   (`Opcode` to `opCode` in seven event parameters), which F Prime will need
   as well when it moves to the next FPP release.

So on an unmodified F Prime `devel` the wheel is a drop-in replacement for
every module except `Svc/CmdDispatcher`, and a full build needs that patch.
`scripts/fprime/checkout.sh` checks out the pinned commit and applies it.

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

| Build | Where | Files compared | of them `*Ac.*` | Differences |
| --- | --- | ---: | ---: | ---: |
| framework | `fprime` | 4707 | 817 | 0 |
| ref (the Ref deployment) | `fprime/TestDeploymentsProject` | 4999 | 909 | 0 |
| framework-ut | `fprime`, `--ut` | 5113 | 819 | 0 |
| ref-ut | `fprime/TestDeploymentsProject`, `--ut` | 5056 | 911 | 0 |
| fpptest-ut | `fprime/FppTestProject`, `--ut` | 5986 | 1286 | 0 |

All ten builds succeed. `FppTestProject` is a unit-test project: F Prime
does not build it without `--ut`. The [F Prime workflow](../.github/workflows/fprime.yml)
repeats the framework and Ref comparison on every pull request, with the
wheel installed and the version check on, and is required on `main`; started
by hand it runs all five.

### Generated files against the version that F Prime pins

fpp-rust against the native image of `fprime-fpp` 4.0.0a2, same model, with
`scripts/fprime/compare-release.py out/release out/rust`. The script lists
every differing file with the enumerations that explain it and fails on any
other difference: a differing line must be `enum {` that became `enum Opcode
{`, `enum EventId {`, `enum ChannelId {` or `enum ParamId {`.

| Build | Files compared | Files that differ | Lines | Other differences |
| --- | ---: | ---: | ---: | ---: |
| framework | 4707 | 57 | 118 | 0 |
| ref | 4999 | 64 | 139 | 0 |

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
tests`). The direct-port and integration rows were run by hand on Linux
x86-64 and are not in the workflow: the integration tests need the GDS and a
running deployment, and the direct-port build repeats the FppTest build.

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
  platforms they are not built.
- glibc: the Linux wheels are built in the manylinux 2.28 container and the
  workflow installs and runs them in an AlmaLinux 8 container (glibc 2.28,
  the base of RHEL and UBI 8). No F Prime build runs there. A wheel built
  locally with `scripts/fprime/wheel.sh` is tagged for the glibc of the
  machine instead (`manylinux_2_34` on Ubuntu 22.04) and does not install on
  an older one; `scripts/fprime/wheel.sh --zig --compatibility
  manylinux_2_28` (needs `pip install ziglang`) builds for 2.28 as CI does.
- No fallback: there is no source distribution and no `py3-none-any` wheel,
  so pip finds nothing to install on musl (Alpine) or on glibc older than
  2.28, where the nasa/fpp package falls back to its jar on a JVM.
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
