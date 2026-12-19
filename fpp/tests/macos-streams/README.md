# The standard streams of the reference on macOS, as measured

`record.txt` is what `scripts/macos-streams.sh --record` wrote on a macOS
machine: for each state of the settings of the user (`AppleLocale`,
`AppleLanguages`) and each environment, the character sets that the Java
runtime of the reference starts with. A line `state: defaults read -g ...`
says what the settings were, the lines `state | env '...' | locale: ... |
jvm: ...` that follow are the cases in them.

- macOS 26.6.2 (25G83), arm64, Temurin 25.0.5.1+2; a local run, not CI:
  1,943 cases, 29 states of the settings in 67 environments. In the
  states `AppleLanguages=string`, and in those named `absent` after them
  whose line says `in the file: en`, the file of settings has a text
  where the system wants a list: no setting for `defaults` nor for the
  runtime.
- It is expected data. The test `the_streams_of_macos_are_those_of_the_record`
  of `fpp/src/locale.rs` decides, for every line, the character set of
  the streams (`stdout.encoding`) and the language of the default locale
  (`default`) from the settings, the environment and the answers of the
  utility `locale` in the line. The test
  `the_bytes_written_on_macos_are_those_of_the_record` of
  `fpp/src/native_encoding.rs` requires that the tools write the bytes
  `written` in that character set. Both run on every platform.
- Never edit it. To measure more, add the state or the environment to the
  script, run it on macOS and replace the file.
