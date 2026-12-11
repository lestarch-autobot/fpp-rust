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

topology T {
  instance a1
  instance a2
  instance b1
  instance b2
  connections C {
    @< a post annotation with no connection
  }
  connections D { @< on the brace line
    @< and the next
    b1.pOut -> b2.pIn
  }
}
