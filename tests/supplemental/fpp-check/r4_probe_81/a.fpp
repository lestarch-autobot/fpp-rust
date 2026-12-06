port P
passive component C1 {
  output port pOut: [2] P
  sync input port pIn: [2] P
  match pOut with pIn
}
instance c1: C1 base id 0x100
topology A {
  instance c1
  port a = c1.pIn
  port b = c1.pOut
}
topology B {
  instance A
  connections P {
    A.b -> A.a
  }
}
