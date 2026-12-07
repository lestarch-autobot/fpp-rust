port P
passive component A {
  sync input port pIn: [4] P
  output port pOut: [4] P
}
instance a: A base id 0x100
instance b: A base id 0x200
module M { module N { instance c: A base id 0x300 } }
topology $topology {
  instance a
  instance b
  connections $connections { a.pOut[0] -> b.pIn[0] }
  connections $port { a.pOut[1] -> b.pIn[1] }
  connections Layout { a.pOut[2] -> b.pIn[2] }
  connections txt { a.pOut[3] -> b.pIn[3] }
}
