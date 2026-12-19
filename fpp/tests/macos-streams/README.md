# The standard streams of the reference on macOS, as measured

`record.txt` is what `scripts/macos-streams.sh --record` wrote on a macOS
machine: for each state of the settings of the user (`AppleLocale`,
`AppleLanguages`) and each environment, the character sets that the Java
runtime of the reference starts with. A line `state: defaults read -g ...`
says what the settings were, the lines `state | env '...' | locale: ... |
jvm: ...` that follow are the cases in them.

- macOS 26.6.2 (25G83), arm64, Temurin 25.0.5.1+2; a local run, not CI:
  775 cases, 31 states of the settings in 25 environments.
- It is expected data: the test `the_streams_of_macos_are_those_of_the_record`
  of `fpp/src/locale.rs` decides the character set of the streams for every
  line, from the settings, the environment and the answer of the utility
  `locale` in it, and requires `stdout.encoding`. It runs on every platform.
- Never edit it. To measure more, add the state or the environment to the
  script, run it on macOS and replace the file.
