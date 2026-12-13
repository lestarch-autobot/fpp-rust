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
    @ first
    b1.pOut[0] -> b2.pIn[0] @< first post
    @ second
    b1.pOut[1] -> b2.pIn[0] @< second post
    @ third
    b1.pOut[2] -> b2.pIn[0]
  }
  connections C {
    @ same graph again
    b2.pOut -> b1.pIn
  }
}
