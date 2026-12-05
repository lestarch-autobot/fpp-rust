module K {
instance i15: M.C12 base id 0x20000
}
module M {
topology Top19 {
  instance M.i17
  instance M.i18
  instance M.i14
  instance i16
  instance K.i15
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc { M.i17, i16, M.i18, K.i15, M.i14 }
  event connections instance Fx.evLog
  command connections instance Fx.cmdDisp { M.i14, M.i17, i16, M.i18, K.i15 }
  connections G0 {
    M.i17.po0 -> M.i17.pi6
    i16.po0[0] -> M.i14.pi1
    i16.po4 -> M.i14.pi7[0]
    M.i18.po3[0] -> i16.pi5
  }
}
}
module M {
instance i17: M.C12 base id 0x40000
}
module M {
module N {
dictionary struct S3 { f2: [1] F32, f8: U8, f16: U64, f11: I16, f12: U8, f15: M.T2, f7: M.N.T1, f13: M.T2, f10: F64, f4: U64, f0: U8, f6: M.N.T1, f5: I64, f14: I8, f3: U16, f9: I8, f1: [3] I16 }
}
}
module M {
module N {
type T1 = F32
}
}
