port P
passive component C {
  sync input port pIn: [4] P
  output port pOut: [4] P
}
instance a: C base id 0x100
instance b: C base id 0x200
module M {
topology T {
  instance a
  instance b
  connections G { a.pOut -> b.pIn
    b.pOut[2] -> a.pIn[3] }
  connections g { b.pOut -> a.pIn }
  connections H { a.pOut[3] -> a.pIn[0] }
}
}
topology M_T { instance a
 instance b
 connections Z { a.pOut -> b.pIn } }
