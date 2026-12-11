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
  connections C {
    @ pre of an unmatched connection
    unmatched a1.pOut[0] -> a2.pIn[0] @< post of an unmatched connection
    @ pre of its counterpart
    unmatched a2.pOut[1] -> a1.pIn[1] @< post of its counterpart
    @ matched
    a1.pOut[2] -> a2.pIn[2] @< matched post
    a2.pOut[2] -> a1.pIn[2]
  }
}
