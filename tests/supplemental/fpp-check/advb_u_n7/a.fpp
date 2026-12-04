port P
passive component C { sync input port pIn: P
 output port pOut: P
 output port q: [3] P }
instance c0: C base id 0x100
instance c1: C base id 0x200
instance c2: C base id 0x300
instance c3: C base id 0x400
instance c4: C base id 0x500
instance c5: C base id 0x600
instance c6: C base id 0x700
topology T0 { instance c0
 instance c1 }
topology T1 { instance c1
 instance c2 }
topology T2 { instance c2
 instance c3 }
topology T3 { instance c3
 instance c4 }
topology T4 { instance c4
 instance c5 }
topology T5 { instance c5
 instance c6 }
topology T6 { instance c6
 instance c0 }
