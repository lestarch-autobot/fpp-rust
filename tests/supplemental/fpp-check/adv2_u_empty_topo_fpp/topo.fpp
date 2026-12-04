port P
passive component C { sync input port pIn: P
 output port pOut: P }
instance c1: C base id 0x100
instance c2: C base id 0x200
topology T { instance c1
 instance c2
 connections X { c1.pOut -> c2.pIn } }
