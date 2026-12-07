port P
passive component A {
  sync input port pIn: [4] P
  output port pOut: [4] P
}
instance a: A base id 0x100
instance b: A base id 0x200
module M { module N { instance c: A base id 0x300 } }
module Layout { topology Layout {
  instance a
  instance b
  connections Layout { a.pOut[0] -> b.pIn[0] }
}
 }
