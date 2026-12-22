# The standard streams of the reference on macOS, as measured

`record.txt` is what `scripts/macos-streams.sh --record` wrote on a macOS
machine: for each state of the settings of the user (`AppleLocale`,
`AppleLanguages`) and each environment, the character sets that the Java
runtime of the reference starts with. A line `state: defaults read -g ...`
says what the settings were, the lines `state | env '...' | locale: ... |
jvm: ...` that follow are the cases in them.

- macOS 26.6.2 (25G83), arm64, Temurin 25.0.5.1+2; a local run, not CI:
  2,596 cases, 22 states of the settings in 118 environments, among them
  a locale of every character set of `locale -a`. In the states
  `AppleLanguages=string` the file of settings has a text where the
  system wants a list (`in the file: en`): no setting for `defaults` nor
  for the runtime. `charset=` is the character set of the stream, which
  `stdout.encoding` does not always name; `sample=` are the bytes of
  U+20AC, U+044F, U+4E2D, U+D55C, U+0131 and U+03B1 in it.
- It is expected data. The test `the_streams_of_macos_are_those_of_the_record`
  of `fpp/src/locale.rs` decides, for every line, the character set of
  the streams (`stdout.encoding`) and the language of the default locale
  (`default`) from the settings, the environment and the answers of the
  utility `locale` in the line. In four environments with an empty list
  of languages and an `@` in `LANG` (12 lines) the character set of the
  tools is declared not to be that of the runtime (`DECLARED` in the
  test, HISTORY.md): the test requires the difference there and fails on
  any other. The test
  `the_bytes_written_on_macos_are_those_of_the_record` of
  `fpp/src/native_encoding.rs` requires that the tools write the bytes
  `written` and `sample` in that character set, and that
  `fpp/src/macos_codesets.txt` has exactly the character sets of the
  record. Both run on every platform.
- Never edit it. To measure more, add the state or the environment to the
  script, run it on macOS and replace the file.
