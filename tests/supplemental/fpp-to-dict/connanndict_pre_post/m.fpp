port P

passive component A {
  output port pOut: [4] P
  sync input port pIn: [4] P
  match pOut with pIn
}

passive component B {
  output port pOut: [4] P
  sync input port pIn: [4] P
}

instance a1: A base id 0x100
instance a2: A base id 0x200
instance b1: B base id 0x300
instance b2: B base id 0x400

deployment topology T {
  instance a1
  instance a2
  instance b1
  instance b2
  @ The graph
  connections C {
    @ Pre of the first connection
    a1.pOut -> a2.pIn @< Post of the first connection
    @ Pre of the second connection
    a2.pOut -> a1.pIn
    b1.pOut -> b2.pIn @< Post only
    @ Pre only
    b2.pOut -> b1.pIn
  } @< Post of the graph
}
