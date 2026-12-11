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
    @ pre a
    a1.pOut -> a2.pIn, @< post a after the comma
    @ pre b
    a2.pOut -> a1.pIn @< post b before the comma
    b1.pOut -> b2.pIn, b2.pOut -> b1.pIn @< post of the last one on the line
    @ pre c
    b1.pOut -> b1.pIn; @< post c after the semicolon
    @ pre d
    b2.pOut -> b2.pIn ; @ pre e
    b1.pOut -> b2.pIn # comment @< not an annotation
    @ pre f # not a comment
    b2.pOut -> b1.pIn @< post f # not a comment
  }
  connections D { @ pre on the brace line
    b1.pOut -> b2.pIn } @< post of the graph
  connections E { b1.pOut -> b2.pIn @< post before the brace
  }
}
