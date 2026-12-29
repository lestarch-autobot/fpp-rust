port P(a: U32)
passive component C {
  sync input port : P
  output port pout: P
  sync input port pin: P
}
instance c1: C base id 0x100
instance c2: C base id 0x200
topology T {
  instance c1
  instance c2
  connections X {
    c1.pout -> c2.pin
    c1.pout -> c2.
  }
}
