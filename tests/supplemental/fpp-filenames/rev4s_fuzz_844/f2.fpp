module K {
dictionary struct S2 { f15: U16, f23: U16, f12: [1] I32, f17: F64, f10: [2] F64, f2: F32, f32: U32, f22: I8, f14: U8, f6: [3] F64, f28: I8, f31: I32, f29: I64, f11: I32, f27: I64, f9: F64, f1: [2] string size 15, f30: bool, f25: I64, f24: I32, f20: U8, f18: U8, f3: [2] F32, f4: F64, f16: I8, f13: U32, f8: U64, f21: bool, f26: bool, f0: I64, f5: [2] I32, f19: U16, f7: string }
}
module M {
module N {
dictionary struct S3 { f0: U8 } default { f0 = 0 }
}
}
module M {
constant c10 = 46
}
module M {
port P22(a0: string, a1: M.AaA7)
}
module M {
module N {
state machine SM24 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 enter C1 else enter S15 }
  choice C1 { if g0 do { a1 } enter C2 else enter C7 }
  choice C2 { if g0 enter C3 else enter S0 }
  choice C3 { if g0 do { a1 } enter C4 else enter S0 }
  choice C4 { if g0 do { a0 } enter C5 else enter S15 }
  choice C5 { if g0 enter C6 else do { a1 } enter S4 }
  choice C6 { if g0 enter C7 else enter C8 }
  choice C7 { if g0 enter C8 else enter C8 }
  choice C8 { if g0 do { a2 } enter S0 else enter S14 }
  state S0 { on s3 enter S1
    on s1 enter S6
    on s2 do { a0 }
    on s4 if g0 enter C7
    on s0 do { a1 } enter S9 }
  state S1 { on s3 enter S2
    on s0 if g0 enter S13 }
  state S2 { on s2 do { a0, a2 } enter S3 }
  state S3 { on s1 enter S4
    on s3 if g0 enter C1
    on s0 enter S10
    on s2 if g0 do { a0, a2 } enter C0
    on s4 enter S12 }
  state S4 { on s2 enter S5
    on s4 enter S1
    on s1 do { a1 } enter C1
    on s0 if g0 do { a0, a2 } enter S10 }
  state S5 { on s0 enter S6
    on s1 enter C3
    on s2 do { a0 } }
  state S6 { on s1 enter S7
    on s2 do { a1 } }
  state S7 { on s1 enter S8 }
  state S8 { on s3 enter S9
    on s1 enter C2
    on s0 do { a2, a0 } enter C2 }
  state S9 { on s1 enter S10
    on s0 do { a0 } enter C6 }
  state S10 { on s1 enter S11
    on s3 enter C4 }
  state S11 { on s2 enter S12
    on s1 enter C2
    on s4 enter S13
    on s3 do { a2 } enter S3
    on s0 if g0 enter C5 }
  state S12 { on s0 enter S13 }
  state S13 { on s3 enter S14 }
  state S14 { on s3 enter S15
    on s0 if g0 do { a0 } enter C3
    on s4 do { a2 }
    on s1 if g0 enter S0 }
  state S15 { on s2 enter S16
    on s1 do { a2 }
    on s3 enter C5
    on s0 do { a1 } }
  state S16 { on s2 do { a1, a1 } enter C0
    on s0 do { a0, a1 } enter S11
    initial enter Sub16
    state Sub16 }
}
}
}
module M {
state machine SM25 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  initial enter C0
  choice C0 { if g0 enter C1 else enter C4 }
  choice C1 { if g0 enter C2 else enter C3 }
  choice C2 { if g0 enter C3 else enter S1 }
  choice C3 { if g1 enter C4 else enter C4 }
  choice C4 { if g1 enter S0 else enter S1 }
  state S0 { on s2 enter S1
    on s0 enter S1
    on s1 enter C1 }
  state S1 { on s0 enter S2
    on s1 enter S3
    on s2 enter S2 }
  state S2 { on s1 enter S3 }
  state S3 { on s1 enter C0 }
}
}
state machine AaSM27 {
  action a0
  action a1
  action a2
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial do { a2, a2 } enter S0
  choice C0 { if g1 enter C1 else enter C1 }
  choice C1 { if g1 do { a2, a2 } enter S0 else enter S3 }
  state S0 { on s3 enter S1
    on s4 do { a1 } enter C0
    on s0 enter C1 }
  state S1 { on s0 do { a1 } enter S2
    on s1 do { a1 } }
  state S2 { on s3 enter S3
    on s0 do { a2 }
    on s4 enter S2
    on s2 enter S4
    on s1 enter C1
    initial enter Sub2
    state Sub2 }
  state S3 { on s3 enter S4
    on s1 if g0 enter S0
    on s2 do { a0 }
    on s0 enter C1 }
  state S4 { on s0 enter S5
    initial enter Sub4
    state Sub4 }
  state S5 { on s0 enter S6
    on s3 do { a0 } }
  state S6 { on s0 enter S7
    on s4 do { a0 }
    on s2 if g0 enter S8
    on s1 enter S4 }
  state S7 { on s2 do { a0 } enter S8
    on s4 enter C0 }
  state S8 { on s1 enter C0
    on s4 do { a2, a2 } enter C0
    on s0 do { a2 }
    on s2 do { a2 }
    on s3 if g0 enter S4 }
}
module M {
state machine SM28 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  signal s7
  signal s8
  initial enter S0
  choice C0 { if g0 enter C1 else enter C2 }
  choice C1 { if g1 enter C2 else enter S0 }
  choice C2 { if g0 do { a0, a0 } enter C3 else enter C4 }
  choice C3 { if g1 enter C4 else do { a1, a0 } enter C4 }
  choice C4 { if g1 do { a1 } enter S0 else do { a0, a1 } enter S2 }
  state S0 { on s1 enter S1
    on s7 if g1 do { a0, a1 } enter C4 }
  state S1 { on s0 do { a1, a0 } enter S2 }
  state S2 { on s5 do { a1 } enter C0 }
}
}
module M {
module N {
interface If29 {
  output port x0o0: [6] M.P22
}
}
}
module M {
module N {
instance i35: AaC30 base id 0x30000 queue size 10
}
}
module M {
instance i36: M.C32 base id 0x40000 queue size 10
}
module M {
module N {
instance i37: AaC30 base id 0x50000 queue size 10
}
}
module M {
instance i39: M.C31 base id 0x70000 queue size 10
}
module M {
module N {
instance i41: AaC30 base id 0x90000 queue size 10
}
}
module M {
instance i44: AaC30 base id 0xC0000 queue size 10
}
module M {
module N {
instance i46: AaC30 base id 0xE0000 queue size 10
}
}
module M {
instance i50: M.C32 base id 0x120000 queue size 10
}
module M {
instance i53: AaC30 base id 0x150000 queue size 10
}
module M {
instance i59: M.C32 base id 0x1B0000 queue size 10
}
module M {
instance i61: AaC30 base id 0x1D0000 queue size 10
}
module M {
instance i65: AaC30 base id 0x210000 queue size 10
}
module M {
module N {
deployment topology Top68 {
  instance i62
  instance M.i36
  instance M.i58
  instance M.i39
  instance i33
  instance M.i45
  instance M.i65
  instance K.i38
  instance M.i51
  instance M.i52
  instance M.i66
  instance M.i50
  instance M.N.i37
  instance M.N.i35
  instance M.i63
  instance M.i42
  instance M.N.i41
  instance K.i57
  instance M.N.i55
  instance M.i54
  instance i34
  instance M.i48
  instance M.i43
  instance M.i60
  instance M.i61
  instance i40
  instance M.BBi56
  instance M.N.i46
  instance M.i53
  instance M.i64
  instance M.i47
  instance M.i44
  instance M.i59
  instance K.i49
  connections G0 {
    K.i38.po6[0] -> M.i60.pi12[0]
  }
  connections G1 {
    i34.po6 -> M.BBi56.pi16[0]
    K.i57.po8 -> i34.pi16
    i40.po1[0] -> M.i42.pi1
    M.i65.po1 -> M.i60.pi2[0]
    M.i50.po4 -> i34.pi14[0]
    K.i49.x0o0[0] -> M.i39.pi12[0]
  }
  connections G2 {
    i62.po4 -> M.i64.pi1[0]
    M.i61.po2 -> M.i48.pi8
    i33.po8[0] -> M.i54.pi16[0]
    M.N.i46.po4 -> i34.pi2[5]
    i62.po3 -> M.i58.pi11
  }
  connections G3 {
    M.N.i46.po4 -> i62.pi0
    M.i53.po1 -> M.i47.pi0
    M.N.i41.po2 -> M.i48.pi16
    K.i49.po1[0] -> M.i59.pi1
    M.i65.po2[0] -> M.i58.pi16[0]
    M.N.i55.po3 -> i34.pi14[1]
    M.i42.po7 -> M.i60.pi14[0]
    M.i59.po7 -> M.i60.pi11
    M.i36.po2 -> M.i52.pi3
  }
  connections G4 {
    M.i50.po7 -> i33.pi3
    M.N.i41.po2 -> M.i64.pi0
    K.i57.x0o0 -> i40.pi11
    M.i52.po7 -> M.i63.pi12
    M.i54.po4 -> M.i43.pi0
    i33.x0o0[0] -> M.BBi56.pi12[1]
    M.i47.po3[0] -> M.i64.pi3
    M.N.i41.po4[0] -> M.i58.pi3
    M.i36.x0o0[0] -> M.i63.pi11[0]
    K.i49.x0o0[1] -> i33.pi3[1]
    M.N.i37.x0o0 -> M.i43.pi3[1]
    M.i66.po2[0] -> M.BBi56.pi16[0]
    M.i60.po1[0] -> M.i39.pi3[0]
    M.i66.po1[0] -> M.i43.pi1[5]
    M.N.i37.po4[0] -> M.N.i55.pi0[0]
    M.i65.po2 -> K.i57.pi5[0]
    M.i45.po3 -> M.i54.pi12
    M.N.i37.po4 -> M.i50.pi1
    M.i61.po3[0] -> i34.pi11
    M.i47.po3 -> M.i39.pi14
    i33.po7[0] -> M.i52.pi3
    M.i54.po9[0] -> i40.pi11
    i40.po1[1] -> i34.pi3[0]
    i34.po4 -> M.i43.pi5
    M.i59.x0o0 -> M.i54.pi14[0]
    M.i54.po1[0] -> M.i47.pi0
    K.i57.x0o0 -> M.i39.pi11[0]
    M.N.i35.x0o0[0] -> K.i57.pi3
    i34.po15[0] -> i33.pi0[0]
    K.i49.x0o0[2] -> M.i48.pi12
    M.N.i35.po3[0] -> M.i63.pi11[0]
    M.i36.po7 -> M.i63.pi14[0]
  }
}
}
}
module M {
deployment topology Top69 {
  instance M.BBi56
  instance M.i45
  instance M.N.i41
  instance M.i59
  instance M.i65
  instance M.i64
  instance M.i39
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  connections G0 {
    M.i59.po8[0] -> M.i64.pi5
    M.i39.po9[0] -> M.i59.pi3
    M.i64.x0o0[0] -> M.i39.pi12
    M.i65.po3 -> M.i39.pi11[0]
    M.i39.po4[0] -> M.i59.pi5
    M.i39.po4 -> M.i64.pi0[0]
    M.i59.po7 -> M.i39.pi11
    M.i59.po6[0] -> M.BBi56.pi14
    M.i65.po4 -> M.BBi56.pi0
  }
  connections G1 {
    M.BBi56.po10[0] -> M.BBi56.pi12[0]
    M.i59.x0o0 -> M.i39.pi11
    M.i45.po4[0] -> M.N.i41.pi0[0]
    M.i45.po4[1] -> M.BBi56.pi2[5]
    M.i64.po7 -> M.i39.pi11
  }
  connections G2 {
    M.i45.x0o0 -> M.i39.pi14
    M.i64.po2 -> M.BBi56.pi11
    M.BBi56.po15[0] -> M.BBi56.pi8
    M.N.i41.x0o0 -> M.BBi56.pi14[1]
    M.i64.po4 -> M.BBi56.pi14
    M.BBi56.po5[0] -> M.BBi56.pi8[0]
    M.i64.x0o0[1] -> M.BBi56.pi11[0]
    M.i59.po6[1] -> M.BBi56.pi12
    M.BBi56.po9 -> M.BBi56.pi14[0]
    M.i59.po2[0] -> M.i59.pi3
    M.i64.x0o0[2] -> M.i39.pi12
    M.i65.po2 -> M.i64.pi5
    M.N.i41.po2 -> M.BBi56.pi16[0]
    M.i39.x0o0[0] -> M.i59.pi3
    M.i59.po8[1] -> M.BBi56.pi16
    M.i65.po2[1] -> M.i59.pi5[0]
    M.N.i41.po3 -> M.i64.pi3
    M.i59.po7 -> M.i64.pi3
    M.i45.x0o0 -> M.i64.pi3[1]
    M.i65.po2[2] -> M.i59.pi5
    M.i65.po4 -> M.i39.pi0
    M.i39.po4[2] -> M.i64.pi0[0]
    M.i59.x0o0[1] -> M.BBi56.pi12[1]
    M.i45.x0o0 -> M.i39.pi11
    M.i39.po1 -> M.i65.pi0[0]
    M.i45.x0o0 -> M.i64.pi3
    M.i39.po5 -> M.i39.pi16
    M.i45.x0o0 -> M.i64.pi3
    M.i64.po6 -> M.i39.pi11[0]
    M.i45.po3[0] -> M.BBi56.pi11
    M.i65.po1 -> M.i64.pi1
    M.i45.x0o0[5] -> M.i39.pi12
    M.N.i41.po1 -> M.BBi56.pi2
  }
  connections G3 {
    M.BBi56.po6 -> M.BBi56.pi16
    M.i45.po4 -> M.i39.pi3
    M.i39.po7[0] -> M.i39.pi8
    M.i59.po8[2] -> M.i59.pi0
    M.i64.po8 -> M.BBi56.pi16
    M.i65.po4 -> M.i64.pi1
    M.i59.po8 -> M.i59.pi5
  }
  connections G4 {
    M.N.i41.po4[0] -> M.BBi56.pi3[0]
    M.i59.x0o0 -> M.BBi56.pi14
    M.i59.po4[0] -> M.BBi56.pi11
    M.i64.po8 -> M.i59.pi0[0]
    M.i65.x0o0[0] -> M.i39.pi12[1]
    M.i65.po4[3] -> M.BBi56.pi0[2]
  }
}
}
module M {
topology Top70 {
  instance M.i50
  instance i40
  instance M.i58
  instance M.i45
  instance M.i66
  instance K.i49
  connections G0 {

  }
}
}
module M {
deployment topology Top71 {
  instance M.i65
  instance M.N.i55
  instance M.i47
  instance M.i51
  instance i62
  instance i33
  instance M.N.i41
  instance i34
  instance M.BBi56
  instance M.N.i46
  instance M.i44
  instance M.i42
  instance K.i38
  instance M.i48
  instance M.i50
  instance M.i53
  instance M.i36
  import M.Top70
  instance M.i59
  instance M.N.i37
  instance M.i66
  instance M.i43
  instance M.i39
  instance M.i63
  instance M.i52
  instance K.i49
  instance M.i58
  instance M.i60
  instance K.i57
  instance M.i45
  instance M.i54
  instance M.i64
  instance M.N.i35
  instance M.i61
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  command connections instance Fx.cmdDisp
  event connections instance Fx.evLog
  telemetry connections instance Fx.tlmDb
  text event connections instance Fx.txtLog
  param connections instance Fx.prmDb
  connections G0 {
    M.N.i37.po4 -> M.i48.pi2
    M.BBi56.po9 -> M.i64.pi3[1]
    M.i64.po6[0] -> K.i57.pi3[1]
    M.i64.po4[0] -> M.i52.pi3
    M.i65.po1 -> M.BBi56.pi3[0]
    M.i52.po7 -> M.i42.pi3
    M.i60.po5 -> M.i63.pi8
    i34.po1 -> K.i57.pi1
    M.i66.po4[0] -> M.i39.pi2
    M.i58.po13[0] -> i33.pi5[0]
    M.i60.po15[0] -> M.i63.pi8
    M.i51.po1 -> M.i36.pi1
    M.i50.po8[0] -> M.i48.pi8[0]
    M.i54.po15[0] -> M.i42.pi5[0]
    K.i38.po7 -> M.i48.pi11[0]
    M.i64.po6 -> M.i54.pi11[0]
    M.N.i55.x0o0[0] -> i34.pi14
    M.N.i41.x0o0[0] -> M.i58.pi14
    M.i39.po5 -> M.i50.pi5[0]
    M.i54.x0o0 -> K.i57.pi3[0]
    K.i38.po7 -> M.i58.pi14[1]
    M.i66.po3 -> M.i63.pi11
    M.N.i35.x0o0[0] -> M.i52.pi3
    M.i60.po9[0] -> M.BBi56.pi12
    M.i66.po4[1] -> M.i42.pi1[1]
    i33.po8 -> M.i36.pi5
    M.i66.po1 -> i34.pi0
    M.N.i46.x0o0[0] -> M.BBi56.pi11
    M.i60.po4[0] -> M.i64.pi0
    M.i59.po2 -> M.i48.pi12
    K.i57.po4 -> M.i58.pi11[0]
    M.N.i35.po2 -> M.i48.pi8
    M.i44.po2 -> M.i63.pi16
  }
  connections G1 {
    M.i45.po1 -> M.i36.pi1
    M.i39.po1 -> M.i60.pi3
    M.i42.po8[0] -> K.i57.pi0[0]
    M.i42.po4 -> M.i54.pi11[0]
    M.i65.x0o0 -> M.i54.pi14[1]
    M.i48.po1 -> M.i50.pi1
    M.i65.x0o0 -> M.i50.pi3[1]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.i60.ch1
      M.N.i46.ch2
    }
    packet Pk1 group 0 {
      M.i66.ch2
      M.N.i35.ch1
    }
    packet Pk2 group 3 {
      M.i53.ch4
      M.i45.ch1
    }
    packet Pk3 id 6 group 3 {
      M.N.i35.ch3
      M.i64.ch3
    }
    packet Pk4 group 1 {
      M.N.i37.ch2
      M.i42.ch3
    }
    packet Pk5 id 10 group 1 {
      M.i53.ch2
      K.i57.ch0
    }
    packet Pk6 group 3 {
      M.i65.ch2
      M.i59.ch1
    }
    packet Pk7 id 14 group 3 {
      M.i47.ch0
      M.i61.ch3
    }
    packet Pk8 group 2 {
      M.i58.ch0
      K.i49.ch2
    }
    packet Pk9 group 1 {
      M.i44.ch2
      M.i65.ch3
    }
    packet Pk10 group 0 {
      K.i49.ch0
      M.i45.ch5
    }
    packet Pk11 id 22 group 0 {
      M.i51.ch5
      M.i44.ch0
    }
    packet Pk12 group 3 {
      M.N.i35.ch0
      M.i44.ch4
    }
    packet Pk13 id 26 group 1 {
      M.i42.ch2
      M.i61.ch0
    }
    packet Pk14 id 28 group 1 {
      M.i47.ch4
      i33.ch0
    }
    packet Pk15 group 0 {
      M.N.i37.ch0
      M.i43.ch3
    }
    packet Pk16 id 32 group 1 {
      M.N.i41.ch2
      M.i48.ch1
      M.i48.ch1
    }
    packet Pk17 group 1 {
      M.i52.ch0
      M.i42.ch0
    }
    packet Pk18 group 3 {
      M.i53.ch5
      M.i66.ch5
    }
    packet Pk19 id 38 group 0 {
      K.i38.ch2
      M.i48.ch0
    }
    packet Pk20 group 2 {
      M.i64.ch0
      i40.ch0
    }
    packet Pk21 group 0 {
      i34.ch1
      M.i36.ch1
    }
    packet Pk22 id 44 group 2 {
      M.i39.ch1
      i62.ch3
    }
    packet Pk23 id 46 group 3 {
      M.i64.ch1
      M.i36.ch0
    }
    packet Pk24 group 0 {
      M.N.i55.ch1
    }
    packet Pk25 group 1 {
      i33.ch1
    }
    packet Pk26 group 2 {
      M.N.i46.ch0
    }
    packet Pk27 group 1 {
      M.BBi56.ch1
    }
    packet Pk28 group 1 {
      M.N.i37.ch4
    }
    packet Pk29 group 3 {
      M.N.i46.ch4
    }
    packet Pk30 id 60 group 3 {
      M.i53.ch3
    }
    packet Pk31 group 1 {
      K.i49.ch3
    }
    packet Pk32 id 64 group 3 {
      M.i54.ch1
    }
  } omit {
    M.i47.ch1
    M.i52.ch2
    M.i50.ch0
    M.i65.ch4
    i62.ch4
    M.i45.ch3
    M.N.i41.ch5
    K.i38.ch1
    M.i36.ch2
    M.i53.ch0
    M.N.i41.ch0
    M.BBi56.ch0
    M.i66.ch0
    M.i59.ch2
    M.i60.ch0
    i34.ch0
    M.i58.ch1
    M.i45.ch2
    M.i51.ch4
    K.i57.ch2
    M.i66.ch4
    M.i52.ch1
    M.i61.ch1
    M.N.i55.ch3
    M.i61.ch5
    M.N.i55.ch4
    K.i49.ch1
    M.i36.ch3
    M.N.i35.ch5
    M.N.i55.ch0
    K.i49.ch4
    M.i44.ch1
    M.N.i37.ch1
    M.i50.ch2
    M.i61.ch4
    M.i52.ch3
    M.i65.ch5
    i62.ch2
    M.i47.ch5
    M.i53.ch1
    M.i66.ch3
    M.N.i37.ch5
    M.N.i55.ch2
    M.i43.ch2
    M.i59.ch3
    M.i47.ch2
    M.i47.ch3
    M.N.i35.ch4
    i40.ch1
    M.i45.ch4
    M.i42.ch1
    i33.ch2
    M.i44.ch5
    M.N.i46.ch1
    M.i66.ch1
    M.i50.ch3
    M.N.i35.ch2
    M.N.i46.ch3
    M.i51.ch1
    M.N.i41.ch4
    K.i38.ch0
    K.i38.ch3
    M.i45.ch0
    i33.ch3
    M.N.i41.ch1
    M.i65.ch0
    M.i65.ch1
    K.i57.ch3
    M.i50.ch1
    M.i43.ch0
    M.N.i37.ch3
    M.i61.ch2
    K.i49.ch5
    M.i51.ch0
    M.i43.ch1
    M.i51.ch3
    K.i57.ch1
    i62.ch0
    i62.ch5
    M.i39.ch0
    M.i44.ch3
    M.i63.ch0
    M.i59.ch0
    i62.ch1
    M.N.i46.ch5
    M.N.i41.ch3
    M.i63.ch1
    M.i51.ch2
    M.i54.ch0
    M.i64.ch2
    M.N.i55.ch5
  }
}
}
