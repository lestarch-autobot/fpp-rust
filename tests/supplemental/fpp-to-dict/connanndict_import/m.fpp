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

topology Base {
  instance a1
  instance a2
  instance b1
  instance b2
  connections C {
    @ Pre in the imported topology
    a1.pOut -> a2.pIn @< Post in the imported topology
    a2.pOut -> a1.pIn
  }
}

deployment topology T {
  import Base
  instance b1
  connections C {
    @ Pre in the importing topology
    b1.pOut -> b2.pIn @< Post in the importing topology
  }
  connections D {
    @ Another graph
    b2.pOut -> b1.pIn
  }
}
