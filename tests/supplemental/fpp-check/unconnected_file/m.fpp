port P
passive component C {
  sync input port pIn: [2] P
  output port pOut: [3] P
}
instance c1: C base id 0x100
instance c2: C base id 0x200
topology T {
  instance c1
  instance c2
  connections A { c1.pOut[0] -> c2.pIn[0] }
}
