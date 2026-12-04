port P
passive component C {
  sync input port pIn: P
  output port pOut: P
}
instance c1: C base id 0x100
instance c2: C base id 0x200
instance c3: C base id 0x300
topology T3 {
  instance c3
}
topology T2 {
  instance c2
}
topology T1 {
  import T2
  instance c1
}
