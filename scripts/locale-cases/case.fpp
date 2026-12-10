# Names whose upper case depends on the language of the locale: the
# reference converts with the default locale of the Java runtime
port P

passive component Pin {
  sync input port pin: P
  output port pinOut: [2] P
  sync input port I: P
}
