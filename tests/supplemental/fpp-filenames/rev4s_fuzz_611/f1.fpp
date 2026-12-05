module M {
struct S8 { f3: I8, f7: U16, f4: I32, f0: U8, f5: I8, f1: U32, f6: I64, f2: M.E3, f8: I16 }
}
module M {
module N {
dictionary struct S10 { f15: M.S8, f21: [2] I16, f25: M.E5, f7: M.N.S7, f5: U32, f10: I16, f11: U64, f18: M.E5, f20: [3] I64, f1: [3] U64, f32: U16, f31: I64, f26: F32, f8: F64, f24: I8, f13: I16, f9: [1] U64, f6: [1] U32, f29: I32, f19: M.E3, f0: U8, f12: U32, f3: [3] M.S1, f22: I16, f27: U32, f4: [1] I32, f16: U32, f17: U64, f30: U16, f2: U64, f23: I64, f14: M.E5, f28: U32 }
}
}
module K {
array A12 = [c4 + 1] I8
}
port P15(a0: F64, a1: string, a2: I32)
module M {
instance i24: K.C23 base id 0x10000
}
module M {
instance Aai26: AaC22 base id 0x30000
}
module K {
topology BBTop27 {
  instance i25
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  text event connections instance Fx.txtLog
  event connections instance Fx.evLog { i25 }
  telemetry connections instance Fx.tlmDb { i25 }
  connections G0 {
    unmatched i25.po0 -> i25.pi3
    unmatched i25.x0o24[0] -> i25.x0i30[0]
    i25.po4[0] -> i25.pi8[0]
    i25.po28 -> i25.x0i25
    unmatched i25.po12[0] -> i25.pi8
    unmatched i25.x0o12[0] -> i25.x0i25
    unmatched i25.x0o3 -> i25.x0i25
  }
  connections G1 {
    unmatched i25.x0o15 -> i25.x0i27[1]
    unmatched i25.po18[0] -> i25.pi3
    i25.po4[1] -> i25.x0i20
    i25.po0[1] -> i25.pi32
    i25.x0o24 -> i25.pi15
    unmatched i25.x0o11 -> i25.x0i25[1]
    unmatched i25.x0o14 -> i25.pi3
    unmatched i25.x0o1 -> i25.pi21
    unmatched i25.po27 -> i25.pi24
    unmatched i25.po5[0] -> i25.pi8
    unmatched i25.x0o17 -> i25.pi8
    i25.po9 -> i25.pi14
    i25.x0o7 -> i25.pi7[2]
    unmatched i25.x0o2 -> i25.x0i16
    unmatched i25.po26 -> i25.pi8[0]
  }
}
}
