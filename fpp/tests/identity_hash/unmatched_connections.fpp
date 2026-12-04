port P
passive component C1 { output port pOut: [8] P }
passive component C2 { sync input port pIn: [8] P }
instance c1: C1 base id 0x100
instance c2: C2 base id 0x200
topology T {
  instance c1
  instance c2
  connections C {
    unmatched c1.pOut[0] -> c2.pIn[0]
    unmatched c1.pOut[1] -> c2.pIn[1]
    unmatched c1.pOut[2] -> c2.pIn[2]
    unmatched c1.pOut[3] -> c2.pIn[3]
    unmatched c1.pOut[4] -> c2.pIn[4]
    unmatched c1.pOut[5] -> c2.pIn[5]
    unmatched c1.pOut[6] -> c2.pIn[6]
  }
}
