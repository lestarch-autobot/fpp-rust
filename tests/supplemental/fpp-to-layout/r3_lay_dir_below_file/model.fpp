port P
passive component A { sync input port pIn: [2] P
 output port pOut: [2] P }
instance a: A base id 0x100
instance b: A base id 0x200
topology T { instance a
 instance b
 connections G { a.pOut -> b.pIn
 b.pOut -> a.pIn }
 connections H { a.pOut -> a.pIn } }
