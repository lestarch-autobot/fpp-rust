@ anno
port P(
  a: U32 @< post
)
@ comp
passive component C {
  @ port
  sync input port p: P @< post port

  output port \
    o: \
    P
}
