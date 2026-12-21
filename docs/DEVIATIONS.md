# Declared deviations

Where the fpp-rust tools knowingly do not answer as the reference does, with
the exact condition. Anything else that differs is a defect.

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
| Any accepted option that sizes or tunes the heap, the stack or the collector (`-Xmx`, `-Xms`, `-Xmn`, `-Xss`, `-XX:MaxHeapSize=` and the like) | applies it: a heap too small ends in `OutOfMemoryError`, a stack too small in `StackOverflowError` or a fatal error with status 134 | accepts and ignores it: the limits are those of fpp-rust (below) |
| A minimum heap size above the maximum (`-Xms2g -Xmx1g`) | `IllegalArgumentException` with a stack trace, status 1 | accepted |
| `-XX:TLABSize=`, `-XX:MinTLABSize=` outside their bounds; `-XX:InitialCollectionPolicy=` with a name that is no policy | `IllegalArgumentException` with a stack trace, status 1 | accepted |
| `-XX:MaximumHeapSizePercent=`, `-XX:MaximumYoungGenerationSizePercent=` outside 0 to 100 | fatal error, status 134 | accepted |
| `-XX:TraceMetadata=`, `-XX:TraceMetadataConditionPackages=` with any value | `IllegalArgumentException` from an initialization hook, status 13 | accepted |
| `-XX:DiagnosticDetails=<pattern>:<level>` where the pattern matches no diagnostic of the runtime | `Error: The pattern '...' not match any diagnostic thunk.`, status 1 | accepted (the names of the diagnostics are not known) |
| `-XX:+PrintGC`, `-XX:+VerboseGC`, `-XX:+PrintGCSummary`, `-XX:+PrintGCTimes`, `-XX:+TraceHeapChunks`, `-XX:+VerifyBeforeGC` and the other flags that make the runtime print or check | prints its own lines | prints nothing |
| `-XX:LogFile=<path>` | redirects the lines of the runtime to the file | ignored (an empty path is the same error) |
| `-D<name>=<value>` for a property that the Java runtime reads (`-Duser.dir=`, `-Dfile.encoding=`, `-Duser.language=`, ...) | the property takes effect, e.g. relative paths resolve against `user.dir` | ignored |
| A misspelt `-XX:` name close to two or more options whose order was never seen together | lists them in its order | may list them in another order (the order is fitted to 6,443 answers; no difference is known) |
