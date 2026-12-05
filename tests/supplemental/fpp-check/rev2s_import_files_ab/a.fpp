port P
passive component C {
  sync input port pIn: P
  output port pOut: P
}
instance c1: C base id 0x100
instance c2: C base id 0x200
instance c3: C base id 0x300
topology A {
  import B
  instance c1
}
topology B {
  import D
  instance c2
}
topology D {
  instance c3
}
