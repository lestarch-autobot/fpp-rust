# Declared deviations

Every place where the fpp-rust tools knowingly do not answer as the
reference does, with the exact condition. A difference that is not here is
a defect: please report it with the input.

"The reference" is nasa/fpp at the pinned commit (`scripts/reference.sh`),
in its two builds: the **native image** (the executables of the
`fprime-fpp` package, which fpp-rust replaces) and the **jar** on the pinned
Java runtime (which the expected output of the supplemental tests comes
from). Where the two differ the row says which one fpp-rust follows.
"Where" names the document with the measurements, or in quotes a heading
or the opening words of a paragraph of [HISTORY.md](../HISTORY.md).

On every input for which the reference ends normally (status 0, or an error
that it reports itself) the standard output, the standard error, the exit
status and the files written are those of the reference, byte for byte.
The deviations are in what happens when the reference crashes, runs out of
a resource of the Java runtime, or is driven through that runtime.

## Summary

| Area | Deviation in one line |
| --- | --- |
| [v4.0.0](#beyond-the-pin-fpp-v400) | vector types, the C++ of range types |
| [Stack traces](#stack-traces-of-the-jvm) | the exception line is printed, the frames are not |
| [Stack overflow](#stack-overflow-deep-nesting) | input that overflows the stack of the reference is accepted |
| [Heap](#heap-exhaustion-and-huge-arrays) | the outcome is that of a reference with enough heap |
| [Oversized dictionaries](#oversized-dictionaries) | one fixed line per size band, the native image's where the builds differ |
| [Jar and native image](#lines-on-which-the-jar-and-the-native-image-differ) | which build is followed, case by case |
| [Out of memory in fpp-rust](#out-of-memory-and-other-limits-of-fpp-rust-itself) | the lines of the Rust runtime, or an abort |
| [XML messages](#messages-of-the-xml-parser) | English only, where the Java runtime translates |
| [Locales](#locales-and-character-sets) | codesets outside the list, macOS states made only by test scripts |
| [Order](#order-that-is-not-deterministic-in-the-reference) | not reproduced where the reference itself is not deterministic |
| [Time and memory](#time-and-memory) | same output; memory above the reference on some inputs |
| [Run-time options](#run-time-options-of-the-native-image) | accepted and ignored; flag listings not printed |
| [Package](#the-fprime-fpp-package) | version label, launchers, `fprime-util` warning |
| [Developer tools](#developer-tools) | a bound of 100,000 levels that the compiler tools do not have |

## Beyond the pin: FPP v4.0.0

| Condition | Reference | fpp-rust | Where |
| --- | --- | --- | --- |
| A model with a [vector type or a vector expression](V4.md#vector-types) | a syntax error | accepted by every tool | [V4.md](V4.md#vector-types) |
| A syntax error in a file with a definition `vector NAME = ...`, or in a `< ... >` where the grammar has an expression | at the first `<`, `>` or at `vector` | where the vector syntax is broken | [V4.md](V4.md#vector-types) |
| `fpp-to-cpp` of an array or a struct with an element of a [range type](V4.md#range-types), or a port, a command, an event, a channel or a parameter with one | C++ that treats the type as a class and does not compile (arrays, structs), passes it by reference and prints it through a string (the rest) | the C++ of the base type, with the default value of the range type | [V4.md](V4.md#range-types) |

## Stack traces of the JVM

| Condition | Reference | fpp-rust | Where |
| --- | --- | --- | --- |
| Any input on which the reference ends with an uncaught Java exception (785 supplemental tests, listed in `conformance/jvm-stack-traces.txt`; the crash sites are in [SCALA-CRASH-SITES.md](SCALA-CRASH-SITES.md)) | the line `Exception in thread "main" <class>: <message>` or `[error] internal error: ...`, then the frames of the stack | the same status, standard output, files and first line of standard error; no frames | "Analysis (unit B)" |
| The same inputs in the language server and the Python bindings | no such tools | a diagnostic with a location, the exception line as its child | ARCHITECTURE.md, "Errors and locations" |
| `fpp-to-layout` where the file system makes the reference die (a layout directory that cannot be listed, a file in the place of a directory, a directory that cannot be created) | the exception line and frames | the exception line, status 1, the same effects on the file system; the message of an operating-system error is that of Linux | "Known deviations of `fpp-to-dict` and `fpp-to-layout`" |
| An unterminated `"""` at the end of the input | `java.lang.NegativeArraySizeException: -2147483648` and frames, after about 8 s and 4.3 GB | that line, status 1, at once | "Known deviations of unit A" |
| `sizeof` of a string whose size is infinity or NaN (`sizeof(string size 1.0e309)`) | `internal error: cannot convert value Infinity: F64 to type Integer` with a stack trace, status 1 | the error that the reference reports for that size elsewhere, at the size expression, status 1 | [V4.md](V4.md) |
| `fpp-to-dict` of a model whose dictionary has a [range type](V4.md#range-types) | `internal error: type not supported in JSON dictionary spec`, status 1 | the dictionary, with the encoding of the schema of nasa/fpp `vector-range-types-dictionary` | [V4.md](V4.md#range-types) |
| A lookup that a pass of the analysis leaves out without reporting an error (no input known) | cannot happen, or an exception | `internal error: the analysis left out ... and reported no error. This is a bug in fpp-rust.`, status 1 | "Analysis (unit B)" |
| A broken invariant in fpp-rust (a Rust panic; no input known) | | the tool name, `internal error: <cause>`, `This is a bug in fpp-rust. Please report it with the input that caused it.`, status 1 | [CRASH-REACHABILITY.md](CRASH-REACHABILITY.md) |

## Stack overflow (deep nesting)

The reference recurses on its stack; what it accepts depends on the stack
it is given. The compiler tools of fpp-rust have no limit but memory.

| Condition | Reference | fpp-rust | Where |
| --- | --- | --- | --- |
| Nesting of parentheses, arrays, structs, modules, module templates, states beyond the stack (jar with its default stack: from about 40 to 150 levels; native image: from about 1,700 to 4,900) | `StackOverflowError`, status 1 | accepted | "Deep nesting" |
| Chains of imported topologies and of topologies used as instances, 400 deep and more | `StackOverflowError` (jar, default stack) | accepted | "Analysis (unit B)" |
| `fpp-to-fpp` on 20,000 definitions, or on a chain of 3,000 `+` | `StackOverflowError` | output written | "Known deviations of unit A" |

A supplemental test whose expected output is a `StackOverflowError` is not
shipped as a comparison: the depth at which the reference fails and the
frames it prints differ from run to run.

## Heap exhaustion and huge arrays

| Condition | Reference | fpp-rust | Where |
| --- | --- | --- | --- |
| A model whose analysis needs more heap than the Java runtime has, e.g. `array A = [2147483647] U8` used by a channel, or `array A = [1e308] U32` | `OutOfMemoryError: Java heap space`, status 1, after minutes (the native image may give no answer for minutes, or be killed) | the outcome of a reference with enough heap, at once (`fpp-check` on the second: no output, status 0) | "Huge arrays"; [MODEL-SIZES.md](MODEL-SIZES.md) |
| `fpp-to-dict`, a dictionary of fewer than 2^43 JSON values that the heap of the machine does not hold | `Java heap space`, status 1, no file | the outcome of a reference with that heap: the dictionary, or the line of the string limit, status 1 and an empty file | "Huge arrays" |
| Input of more than 2,147,483,639 UTF-16 units, or that never ends (`/dev/zero`) | `cannot open file`, status 1, after 107 s and 4.2 GB | the same output and status, after 2.3 s and 2.1 GB | "Known deviations of unit A" |

## Oversized dictionaries

`fpp-to-dict` on a dictionary at or beyond the largest Java string. The
reference fails where its `StringBuilder` cannot grow; fpp-rust computes
the same point without holding the text.

| Condition | Reference | fpp-rust | Where |
| --- | --- | --- | --- |
| At the limit of the Java string, fewer than 2^43 JSON values | the line of the limit, status 1, an empty file, on a heap that reaches the limit; `Java heap space` and no file on a smaller heap | the line of the limit, status 1, an empty file | "Huge arrays" |
| 2^43 JSON values and more | jar: `Java heap space`, status 1, no file; native image: no output and killed by the machine, or `Garbage-collected heap size exceeded` under a capped heap, after minutes | the jar's line, status 1, no file, at once | "Huge arrays" |
| A type of 2^126 bytes and more in a dictionary (`r6b_sizeof_dict_126`, `_127`, `_128`) | native image: no output, killed at 26 GB after 360 s | the jar's line, status 1, at once | "Huge arrays" |
| A reference built with a JDK older than 25.0.5 | `Required array length <old> + <growth> is too large` | `Required length exceeds implementation limit` (the line of the pinned JDK 25.0.5.1) | "Huge arrays"; AGENTS.md, "Differential testing" |

The 13 models at these limits (`scripts/differential-oversized.sh`) need
about 26 GB and are not compared in CI: the workflow
`differential-oversized.yml` is declared for a runner with that memory and
none is configured. Last run by hand: 2026-12-19, `main` at `7fa412072`,
native image of the pin, Linux x86-64: 13 identical, 0 different. Not
measured on macOS or aarch64.

## Lines on which the jar and the native image differ

| Condition | Jar | Native image | fpp-rust follows |
| --- | --- | --- | --- |
| `fpp-to-dict`, the builder asks for an array of 2^31 - 2 bytes (4 of the 13 oversized models) | `OutOfMemoryError: Requested array size exceeds VM limit` | written, or `Required length exceeds implementation limit` | the native image |
| `fpp-to-dict`, 2^43 JSON values and more | `Java heap space`, at once | another line or none, after minutes | the jar |
| Depth at which a `StackOverflowError` occurs | about 40 to 150 levels | about 1,700 to 4,900 | neither (accepted) |
| `-D`, `-X` and `-XX:` arguments | reach the tool: `Unknown option` | read by the runtime | the native image ([below](#run-time-options-of-the-native-image)) |
| Out of memory | `OutOfMemoryError` and frames | the same, or `Failed to create the main Isolate` | neither ([below](#out-of-memory-and-other-limits-of-fpp-rust-itself)) |

## Out of memory and other limits of fpp-rust itself

| Condition | Reference | fpp-rust | Where |
| --- | --- | --- | --- |
| The machine or a limit (`ulimit -v`) refuses memory to fpp-rust | `OutOfMemoryError` and frames, or `Failed to create the main Isolate` | `memory allocation of N bytes failed` and a `note:` line of the Rust runtime with status 1, or an abort (status 134 or 139) | "Known deviations of unit A"; "Deep nesting" |
| `FPP_LAUNCHER_STDIN_CLOSED=$$ exec fpp-check 0<>/dev/null` (a shell that names itself as the launcher) | empty input, status 0 | `cannot open file stdin` | "Known deviations of unit A" |

## Messages of the XML parser

`fpp-from-xml` on a document that is not well-formed. The Java runtime has
the messages of its XML parser in ten languages besides English; fpp-rust
has the English ones only (program ruling: no text of the JDK is copied).
The position, the exit status and the output are the same; the text of the
message on standard error differs.

| Platform | Condition | Example |
| --- | --- | --- |
| Linux | the locale of messages (`LC_ALL`, `LC_MESSAGES`, `LANG`) is German, French, Italian, Spanish, Swedish, Portuguese (Brazil), Japanese, Korean or Chinese (simplified or traditional) | `LC_ALL=de_DE.UTF-8`: the reference prints `Content ist nicht zulässig in Prolog.`, fpp-rust `Content is not allowed in prolog.` |
| macOS (measured on 26.6.2) | the first language of the user's setting `AppleLanguages` is one of these languages (`de-DE`, `fr-FR`, `ja-JP` measured), in every environment, `LC_ALL=C` included; never without that setting | the same |

Numbers in these messages are formatted for the locale by the reference
and not by fpp-rust. Where: "Messages of the XML parser" in HISTORY.md;
`scripts/differential-locales.py` requires the difference in exactly these
cases and fails on any other.

## Locales and character sets

The tools decode arguments and file names and write the standard streams
in the character set of the locale, as the Java runtime does. Deviations:

| Condition | Reference | fpp-rust | Where |
| --- | --- | --- | --- |
| A codeset of the C library that is not in `fpp/src/native_codesets.txt` | the character set that the Java runtime has for it | not compared; treated as the list says | "The locale" under "`fpp-from-xml` (unit D2)" |
| The locale is found by reading the files of the C library (`fpp/src/locale.rs`), where the Java runtime asks the C library | | compared with the C library on generated names, not with the reference; no difference known | "The locale is looked up in the files of the C library" |
| macOS, the user's setting `AppleLanguages` is an **empty list** (a state that only the test scripts of this repository were seen to make), and `LANG` has an `@`: `LANG=de_DE@euro LC_CTYPE=POSIX` | writes `é` as the byte E9 | writes `?` | `scripts/macos-settings.sh`, `scripts/macos-streams.sh` |
| The same state with `LANG=xx_YY.UTF-8@euro` or `LANG=de_DE.utf8@euro` | writes `?` for `€` | writes UTF-8 | the same |
| macOS, the home directory and the preferences file: the runtime does not take the home directory from `HOME`; property-list forms that macOS itself does not write | | declared, not compared with the runtime | "`fpp-from-xml` (unit D2)", macOS |
| The 16 cases of `conformance/platform-differentials.txt` | | compared on the platforms named there only | that file |

## Order that is not deterministic in the reference

| Condition | Reference | fpp-rust | Where |
| --- | --- | --- | --- |
| Two errors whose location the reference chooses by an identity hash (`ConnectionPattern.targets`, `Topology.unmatchedConnectionSet`), with five or more elements in error | reports one of them, not the same one in every environment | reports one of the locations that the reference can report | [SCALA-COLLECTIONS.md](SCALA-COLLECTIONS.md), "Identity hashes" |
| `fpp-to-dict`: two used symbols whose structural hashes are equal (no input known) | ordered by the order of the uses | ordered by the order of the definitions | "Known deviations of `fpp-to-dict` and `fpp-to-layout`" |
| Errors of the analysis that no reference or supplemental test reaches | | ported from `Error.scala` by reading; not verified against the reference | "Analysis (unit B)" |

## Time and memory

Not differences in output. fpp-rust is faster on every measured tool run
([BENCHMARKS.md](BENCHMARKS.md)); a whole F Prime build is not measurably
faster, because C++ compilation dominates it. Where fpp-rust needs more
than the reference:

| Condition | Native image | fpp-rust | Where |
| --- | --- | --- | --- |
| `fpp-syntax` on a valid model of 23,177,780 bytes | 730 MB, 33.5 s | 1.75 GB, 7.7 s | "Known deviations of unit A" |
| `fpp-from-xml` on the error path of a large document | | 1.12 times the memory of the native image | "Large input" under "`fpp-from-xml` (unit D2)" |
| Chains of array types (`achain`) | | below the native image up to n = 2000, grows faster (quadratic in both) | "Analysis (unit B)", growth tables |
| Writer indentation and array nesting of quadratic cost | as slow | as slow | "Deep nesting" |

## Run-time options of the native image

The drop-in target is the native executable of `fprime-fpp` (4.0.0a3). Its
runtime reads the arguments `-D...`, `-Xmx...`, `-Xms...`, `-Xmn...`,
`-Xss...` and `-XX:...` itself, wherever they stand (before or after the
sub-command of `fpp`, after `--`), and the tool never sees them. The
reference jar on a JVM does not: there the same arguments reach the tool,
which answers `Unknown option`. The fpp-rust tools follow the native
executable.

How the two sets of tests fit together:

| Tests | Expected output from | Says |
| --- | --- | --- |
| `tests/supplemental` | the reference jar on the pinned JVM | what the tools do with their own arguments |
| `tests/native-options` | the native executable of the pinned `fprime-fpp` release (`scripts/native-options.py --update`, which checks its SHA-256) | what the runtime does with its options |

No supplemental test passes one of these arguments to a tool, so the two do
not contradict each other; a supplemental test that did would record the
answer of the jar, which the native executable does not give, and must not
be added.

Reproduced byte for byte (414 cases, 394 compared on all of status, standard
output and standard error): which arguments are taken; the errors for a
malformed number, an unknown name (with the names proposed for it), a
missing or misplaced `+`/`-` or value, a value out of range of 32 bits, a
heap size beyond 32g, the values of `PrintFlags`,
`MissingRegistrationReportingMode` and `DiagnosticDetails`; the warnings for
the deprecated options; `DumpHeapAndExit`; the order of all of these among
themselves and with the errors of the tool.

Not reproduced:

| Condition | Native executable | fpp-rust |
| --- | --- | --- |
| `-XX:PrintFlags=` with no value or with `User`, `Expert`, `Debug` (one or more, between commas) | lists its options on standard error, status 0 | prints nothing, status 0 |
| `-XX:PrintFlagsWithExtraHelp=<text>` where an option name contains the text | prints the help of those options on standard error, status 0 | prints nothing, status 0 |
| `-XX:+PrintVMInfoAndExit` | prints two lines naming GraalVM and the JDK on standard output, status 0 | prints nothing, status 0 |
| Any accepted option that sizes or tunes the heap, the stack or the collector (`-Xmx`, `-Xms`, `-Xmn`, `-Xss`, `-XX:MaxHeapSize=` and the like) | applies it: a heap too small ends in `OutOfMemoryError`, a stack too small in `StackOverflowError` or a fatal error with status 134 | accepts and ignores it: the limits are those of fpp-rust ([above](#out-of-memory-and-other-limits-of-fpp-rust-itself)) |
| A minimum heap size above the maximum (`-Xms2g -Xmx1g`) | `IllegalArgumentException` with a stack trace, status 1 | accepted |
| `-XX:TLABSize=`, `-XX:MinTLABSize=` outside their bounds; `-XX:InitialCollectionPolicy=` with a name that is no policy | `IllegalArgumentException` with a stack trace, status 1 | accepted |
| `-XX:MaximumHeapSizePercent=`, `-XX:MaximumYoungGenerationSizePercent=` outside 0 to 100 | fatal error, status 134 | accepted |
| `-XX:TraceMetadata=`, `-XX:TraceMetadataConditionPackages=` with any value | `IllegalArgumentException` from an initialization hook, status 13 | accepted |
| `-XX:DiagnosticDetails=<pattern>:<level>` where the pattern matches no diagnostic of the runtime | `Error: The pattern '...' not match any diagnostic thunk.`, status 1 | accepted (the names of the diagnostics are not known) |
| `-XX:+PrintGC`, `-XX:+VerboseGC`, `-XX:+PrintGCSummary`, `-XX:+PrintGCTimes`, `-XX:+TraceHeapChunks`, `-XX:+VerifyBeforeGC` and the other flags that make the runtime print or check | prints its own lines | prints nothing |
| `-XX:LogFile=<path>` | redirects the lines of the runtime to the file | ignored (an empty path is the same error) |
| `-D<name>=<value>` for a property that the Java runtime reads (`-Duser.dir=`, `-Dfile.encoding=`, `-Duser.language=`, ...) | the property takes effect, e.g. relative paths resolve against `user.dir` | ignored |
| A misspelt `-XX:` name close to two or more options whose order was never seen together | lists them in its order | may list them in another order (the order is fitted to 6,443 answers; no difference is known) |

## The `fprime-fpp` package

| Condition | nasa/fpp package | fpp-rust package | Where |
| --- | --- | --- | --- |
| Version of the wheel | `4.0.0a3` | `4.0.0a3+rust.1`; the tools print `v4.0.0a3`. `fprime-util` prints `[WARNING] fprime-fpp has unexpected version. Expected: 4.0.0a3 found 4.0.0a3+rust.1` on each build and goes on | [FPRIME.md](FPRIME.md) |
| Shape | one native executable per tool (60 MB) | one executable that holds the tools and a launcher per tool (13 MB); no `console_scripts`; the extra command `fprime-fpp-implementation` | [FPRIME.md](FPRIME.md), "What the package is" |
| Platforms | | no wheel for Windows, musl, or glibc older than 2.28; the source distribution installs where cargo is | [FPRIME.md](FPRIME.md) |

## Developer tools

The language server, `fpp-format`, `fpp-query`, `fpp-diagram` and the
Python bindings have no counterpart in nasa/fpp. They share the front end
of the compiler tools, with one difference:

| Condition | Compiler tools | Developer tools | Where |
| --- | --- | --- | --- |
| Input that recurses deeper than 100,000 levels | accepted (as far as memory goes) | refused: `RecursionError`, a diagnostic, or one line and status 1 | [depth-bound.md](depth-bound.md) |

## Behaviour of the reference that looks wrong and is matched

Not deviations: fpp-rust reproduces them. They are listed in HISTORY.md,
"Behavior of the reference that looks wrong and is matched" (`toString` of
nested arrays and structs, single-precision arithmetic of mixed operands,
`fpp-filenames` on template expansions).
