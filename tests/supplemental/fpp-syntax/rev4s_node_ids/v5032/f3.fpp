module K {
struct S1 { f3: I64, f5: U8, f2: U32, f8: U8, f7: I32, f6: I8, f4: I8, f0: F64, f1: U32 }
}
module M {
dictionary enum E10 { K0 }
}
module M {
dictionary struct S13 { f0: U16, f2: F32, f1: F64, f3: I16 }
}
type T5 = K.S1
module M {
module N {
constant c6 = "x"
}
}
module M {
port P16()
}
module M {
topology Top23 {
  instance M.i21
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc { M.i21 }
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog
  param connections instance Fx.prmDb { M.i21 }
  connections G0 {
    M.i21.po7 -> M.i21.pi6[0]
    M.i21.po7 -> M.i21.pi6[0]
    M.i21.po4 -> M.i21.pi6
    M.i21.po7 -> M.i21.pi6
    M.i21.po1 -> M.i21.pi0
  }
  connections G1 {
    M.i21.po2 -> M.i21.pi6
    M.i21.po3[0] -> M.i21.pi5
  }
  connections G2 {

  }
  connections G3 {

  }
  connections G4 {

  }
  connections G5 {

  }
}
}
