# fpp-rust in an F Prime build

fpp-rust replaces the nasa/fpp tools in an F Prime environment: it installs
as the same pip package (`fprime-fpp`), with the same executables, and the
F Prime build finds and accepts it without any option.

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
| Executables | `fpp`, `fpp-check`, `fpp-depend`, `fpp-filenames`, `fpp-from-xml`, `fpp-locate-defs`, `fpp-locate-uses`, `fpp-syntax`, `fpp-to-cpp`, `fpp-to-dict`, `fpp-to-fpp`, `fpp-to-layout`, `fpp-to-json` | the same without `fpp-to-json` |
| How they start | Python launchers that start one native image (`fpp check ...`), or `fpp.jar` on a JVM where there is no native image | the executables themselves; no Python, no JVM |
| Version | `fpp-check --help` prints `fpp-check v4.0.0a2` | the same |
| Platforms | Linux x86-64 and aarch64 (manylinux 2.28), macOS | the same |

- **Name and version.** F Prime pins `fprime-fpp==4.0.0a2` in
  `requirements.txt`. The wheel has exactly that version, so `pip install -r
  requirements.txt` keeps it, `pip check` passes and `fprime-util` does not
  warn (it compares the installed version with the pin as text, so a local
  label such as `4.0.0a2+rust` draws "unexpected version"). `pip list` cannot
  tell the two packages apart; `pip show fprime-fpp` can: the summary of this
  one says "the native Rust implementation" and its home page is this
  repository. The version lives in `fpp/pyproject.toml`.
- **Version check.** The F Prime build (`cmake/autocoder/fpp.cmake`) runs
  `fpp-depend`, `fpp-to-cpp`, `fpp-locate-defs` and `fpp-to-dict` with
  `--help`, and requires the version in the first line to end with the version
  that `fprime-version-check` reads from `requirements.txt`. The tools of the
  wheel are compiled with `FPP_VERSION=v4.0.0a2` and print it. A plain `cargo
  build` reports the version of the pinned nasa/fpp commit instead
  (`v4.0.0a2-9-g55fe3cc69`, as the reference tools built from that commit do),
  which F Prime rejects unless the check is skipped.
- **`fpp-to-json`** is not provided: nasa/fpp removed the tool before the
  pinned commit (the `fprime-fpp` 4.0.0a2 package still has the launcher, which
  only prints that the tool is unsupported in a native build). F Prime does
  not run it.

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
   the seven parameters). Until one does, the model needs the one-word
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
dictionaries, layouts, the `fpp-cache` dependency files, `locs.fpp`, import
and source lists, configuration headers. `compare.sh` is `diff -r`: nothing
is normalized. Both tool sets build at the same absolute path, one after the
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
  platform.
- macOS x86-64: the wheel is built, installed and run (version, `fpp-check`
  of a model) on an Intel runner; no F Prime build there.
- Windows: not a target. F Prime does not build there natively, and no
  `fprime-fpp` wheel is built for it. Nothing of the compiler tools has been
  run on Windows. Known obstacles: a checkout needs
  `git config core.protectNTFS false` and a sparse checkout without
  `tests/supplemental`, because supplemental tests have file names with a
  colon (the pip workflow of the fpp-tools wheels does this); the reference
  test suites are shell scripts; and the reference writes paths with the
  separators of the host into generated files and `locs.fpp`, which has not
  been compared there.
