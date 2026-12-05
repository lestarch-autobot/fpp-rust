module K {
instance i39: M.C33 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module M {
array AaA22 = [6] I8
}
module M {
module N {
dictionary array A3 = [1] M.S1
}
}
module M {
topology Top45 {
  instance M.N.BBi40
  instance K.i39
  instance M.i38
  instance i41
  import M.N.Top43
  instance M.i37
  instance K.BBi42
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  event connections instance Fx.evLog { K.BBi42, K.i39, M.i37, M.i38, M.N.BBi40, i41 }
  text event connections instance Fx.txtLog
  command connections instance Fx.cmdDisp
  time connections instance Fx.timeSrc
  connections G0 {
    M.i37.x0o19 -> M.N.BBi40.pi5
    M.i38.po27[0] -> M.N.BBi40.x0i11
    M.i37.x0o27 -> K.i39.pi24
    i41.x0o26[0] -> i41.x0i22
    i41.x0o3 -> M.N.BBi40.x1i2[2]
    M.i37.po12[0] -> M.i37.pi5[1]
    i41.x0o12 -> M.i37.x0i0
    M.i37.po6 -> M.i37.pi25
    M.i38.po27 -> M.i37.pi33[4]
    i41.po4[0] -> M.i37.pi11[0]
    M.i37.x0o17[0] -> M.i37.pi15
    K.BBi42.x1o3 -> K.i39.x1i2
    K.BBi42.x0o33 -> K.i39.pi13[0]
    M.i38.po22 -> K.i39.pi19[2]
    K.i39.po17 -> K.BBi42.pi11[0]
    M.i38.po23 -> M.i37.pi11[0]
    M.i37.x0o8 -> M.i37.x1i2[2]
    i41.po2 -> M.i37.pi10
    M.i37.po20[0] -> i41.x0i1[1]
    M.N.BBi40.po2 -> M.N.BBi40.x0i24
    M.N.BBi40.x0o25[0] -> M.i37.x0i31[5]
    M.i38.po7 -> M.N.BBi40.x1i2
    K.BBi42.x0o27 -> i41.x0i15[0]
    M.i37.po22 -> K.i39.pi2
    M.i37.po21[0] -> M.N.BBi40.x0i11
    M.N.BBi40.x0o19[0] -> M.i37.x0i6[0]
    M.i37.po21[1] -> M.i37.pi15[0]
    K.i39.po11 -> K.BBi42.x1i0
    K.i39.po23[0] -> M.N.BBi40.pi7[4]
    K.i39.x1o3 -> M.N.BBi40.x1i2[0]
    K.i39.po12 -> M.i37.pi15
  }
  connections G1 {
    M.i37.x0o3[0] -> K.BBi42.x1i2
    i41.x0o19[0] -> i41.x0i30
    M.i38.po2[0] -> M.N.BBi40.x0i31
    M.i37.po32 -> M.i38.pi6[0]
    i41.x0o29 -> K.BBi42.pi11
  }
}
}
module M {
struct S2 { f5: U32, f21: [1] F32, f31: U8, f14: F32, f2: [1] I8, f27: [3] U16, f1: M.S1, f24: [1] F64, f9: M.S1, f20: U8, f28: F32, f7: [1] U16, f32: U32, f29: U16, f11: M.S1, f10: U16, f0: U8, f17: [1] bool, f16: I64, f3: M.S1, f15: M.S1, f18: [3] F64, f19: [2] U16, f8: F32, f23: I16, f6: [1] U8, f22: F32, f33: M.S1, f13: U8, f12: U32, f4: U16, f26: I32, f25: F64, f30: I8 }
}
module M {
instance i37: M.C31 base id 0x10000 queue size 10
}
