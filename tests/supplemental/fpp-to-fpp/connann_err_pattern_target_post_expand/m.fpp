port Time
port P

passive component C {
  time get port timeGetOut
  output port pOut: P
  sync input port pIn: P
}

passive component S {
  sync input port timeGetIn: [2] Time
}

instance c1: C base id 0x100
instance c2: C base id 0x200
instance s: S base id 0x300

topology T {
  instance c1
  instance c2
  instance s
  @ Pre of the pattern
  time connections instance s @< Post of the pattern
  @ Pre of the pattern with targets
  time connections instance s {
    c1, @< post of a target
    c2 } @< Post of the pattern with targets
  @ Pre of the graph
  connections G {
    @ Pre of the connection
    c1.pOut -> c2.pIn @< Post of the connection
  } @< Post of the graph
}
