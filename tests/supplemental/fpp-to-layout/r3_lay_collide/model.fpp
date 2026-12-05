port P
passive component A { sync input port pIn: [40] P
 output port pOut: [40] P }
instance a: A base id 0x100
instance b: A base id 0x200
module M { module N { topology T { instance a
 instance b
 connections G { a.pOut -> b.pIn } } } }
module M_N { topology T { instance a
 instance b
 connections H { b.pOut[3] -> a.pIn[0]
  b.pOut[1] -> a.pIn[2]
  a.pOut -> a.pIn
  a.pOut -> a.pIn
  a.pOut[0] -> a.pIn[0] }
 connections $connections { a.pOut -> b.pIn }
 connections CON { a.pOut -> b.pIn }
} }
topology E { instance a }
topology I { import M.N.T
 import M_N.T
 connections G { b.pOut[2] -> b.pIn[2] } }
