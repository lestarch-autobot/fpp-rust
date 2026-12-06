port P
passive component C1 {
  output port pOut: [2] P
  sync input port pIn: [2] P
  match pOut with pIn
}
passive component C2 {
  sync input port pIn: P
  output port pOut: P
}
instance c1: C1 base id 0x100
instance c2: C2 base id 0x200
topology A {
  instance c2
  port a = c2.pIn
  port b = c2.pOut
}
topology B {
  instance A
  instance c1
  connections P {
    c1.pOut[0] -> A.a
    A.b -> c1.pIn[0]
    c1.pOut[1] -> c2.pIn
    c2.pOut -> c1.pIn[1]
  }
}
