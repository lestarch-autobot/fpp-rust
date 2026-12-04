port P
passive component C {
  sync input port pIn: P
  output port pOut: P
}
instance c1: C base id 0x100
instance c2: C base id 0x200
instance c3: C base id 0x300
instance c4: C base id 0x400
instance c5: C base id 0x500
instance c6: C base id 0x600
topology T6 {
  instance c6
}
topology T5 {
  import T6
  instance c5
}
topology T4 {
  instance c4
}
topology T3 {
  import T4
  instance c3
}
topology T2 {
  instance c2
}
topology T1 {
  import T2
  instance c1
}
