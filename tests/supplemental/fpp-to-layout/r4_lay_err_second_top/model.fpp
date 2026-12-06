port P
passive component A {
  sync input port pIn: [4] P
  output port pOut: [4] P
}
instance a: A base id 0x100
instance b: A base id 0x200
module M { module N { instance c: A base id 0x300 } }
topology T {
  instance a
  instance b
  instance M.N.c
  connections G { a.pOut -> b.pIn
    b.pOut[2] -> a.pIn[3] }
  connections H { a.pOut[3] -> M.N.c.pIn }
  connections G { M.N.c.pOut -> M.N.c.pIn[1] }
}
topology U { instance nope }
