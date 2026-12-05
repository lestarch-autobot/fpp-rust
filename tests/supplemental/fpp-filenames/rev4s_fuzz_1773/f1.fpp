dictionary enum E2: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32 }
constant c7 = M.E6.K8
module K {
state machine BBSM12 {
  action a0
  guard g0
  guard g1
  signal s0
  initial enter S0
  state S0 { on s0 enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 do { a0, a0 } enter S5 }
  state S5 { on s0 enter S6
    initial enter Sub5
    state Sub5 }
  state S6 { on s0 enter S7
    initial enter Sub6
    state Sub6 }
  state S7 { on s0 enter S8 }
  state S8 { on s0 do { a0 } enter S9 }
  state S9 { on s0 enter S10 }
  state S10 { on s0 do { a0, a0 } enter S11 }
  state S11 { on s0 do { a0 }
    initial enter Sub11
    state Sub11 }
}
}
state machine SM15 {
  action a0
  action a1
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  signal s7
  signal s8
  signal s9
  signal s10
  signal s11
  initial do { a0, a1 } enter S0
  choice C0 { if g0 enter C1 else enter C4 }
  choice C1 { if g0 enter C2 else enter C2 }
  choice C2 { if g0 do { a0 } enter C3 else enter C4 }
  choice C3 { if g0 enter C4 else enter S4 }
  choice C4 { if g0 enter S0 else enter S5 }
  state S0 { on s10 enter S1 }
  state S1 { on s2 enter S2
    on s4 enter S8
    on s5 if g0 enter C1 }
  state S2 { on s3 enter S3
    on s8 enter S4
    on s4 do { a1 } enter S2 }
  state S3 { on s3 do { a1 } enter S4 }
  state S4 { on s4 enter S5
    initial enter Sub4
    state Sub4 }
  state S5 { on s3 do { a1, a0 } enter S6
    on s1 enter C4
    initial enter Sub5
    state Sub5 }
  state S6 { on s9 enter S7
    on s1 enter S10
    on s2 if g0 enter S7 }
  state S7 { on s0 enter S8
    on s1 enter C4
    on s7 do { a0 } }
  state S8 { on s8 do { a1 } enter S9
    on s3 do { a1, a0 } enter S10
    on s4 if g0 do { a0 } enter C3
    on s7 enter S3
    on s10 enter C1 }
  state S9 { on s0 do { a0 } enter S10 }
  state S10 { on s4 enter S11
    on s0 enter S2
    on s9 enter S5 }
  state S11 { on s11 enter C0 }
}
module K {
interface If20 {
  sync input port x4i0: [6] K.BBP10
  output port x4o1: [6] K.BBP10
  sync input port x4i2: K.BBP10
  output port x4o3: K.BBP10
  sync input port x4i4: K.BBP10
  guarded input port x4i5: [2] K.BBP10
  output port x4o6: [6] K.BBP10
  output port x4o7: [3] K.BBP10
  sync input port x4i8: [3] K.BBP10
  guarded input port x4i9: K.BBP10
  output port x4o10: [3] K.BBP10
  output port x4o11: [3] K.BBP10
  sync input port x4i12: [6] K.BBP10
  sync input port x4i13: K.BBP10
  sync input port x4i14: K.BBP10
  output port x4o15: [6] K.BBP10
  sync input port x4i16: K.BBP10
  import K.If18
}
}
module M {
module N {
instance i22: M.BBC21 base id 0x10000 queue size 10
}
}
module M {
instance i29: M.BBC21 base id 0x80000 queue size 10
}
module M {
instance i30: M.BBC21 base id 0x90000 queue size 10
}
instance i31: M.BBC21 base id 0xA0000 queue size 10
module M {
module N {
deployment topology Top36 {
  instance K.i32
  instance M.i23
  instance M.i27
  instance M.i25
  instance M.i29
  instance M.i28
  instance M.i30
  instance M.N.i22
  instance M.i33
  connections G0 {
    M.i23.x2o7 -> M.i28.x2i3
    M.i33.x2o11 -> M.N.i22.x2i10[1]
    M.i33.po0 -> M.i27.x2i1
    M.i27.x2o0 -> M.i25.x2i1
    M.i23.x2o8[0] -> M.i25.x2i9
    M.i29.x2o0[0] -> M.i25.x2i10[0]
    M.i27.x2o11 -> M.i23.x2i9
    M.N.i22.x2o4 -> M.i27.x2i1
    M.i23.x2o11 -> K.i32.x2i10
    K.i32.x2o11 -> M.i30.x2i6[2]
    M.i25.x2o5 -> M.i33.x2i6
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.i33.ch0
      M.i27.ch3
      M.i25.ch5
      M.i33.ch2
      M.i30.ch2
      M.i29.ch8
      M.i27.ch1
      M.i27.ch8
      M.i30.ch5
      K.i32.ch6
      K.i32.ch0
      M.i28.ch7
      M.i23.ch2
      K.i32.ch4
    }
    packet Pk1 group 2 {
      M.i25.ch1
      M.i27.ch0
      M.i27.ch5
      M.i28.ch6
      K.i32.ch3
      M.i27.ch10
      M.i27.ch2
      M.i23.ch5
      M.i29.ch5
      M.N.i22.ch11
      M.i33.ch4
      M.i27.ch6
      M.i23.ch6
      M.i29.ch0
    }
    packet Pk2 group 2 {
      M.i33.ch6
      K.i32.ch9
      M.i23.ch3
      K.i32.ch5
      M.i33.ch3
      K.i32.ch1
      M.i33.ch7
      M.N.i22.ch6
      M.i23.ch0
      M.i25.ch0
      M.i28.ch3
      M.i23.ch10
      M.i28.ch9
    }
    packet Pk3 id 6 group 0 {
      M.N.i22.ch8
      M.i30.ch7
      M.i30.ch8
      K.i32.ch2
      K.i32.ch10
      M.N.i22.ch1
      M.i23.ch9
      M.i25.ch11
      M.N.i22.ch9
      M.i25.ch9
      M.i33.ch10
      M.i29.ch1
      M.i33.ch9
    }
    packet Pk4 id 8 group 1 {
      M.i30.ch1
      M.i23.ch8
      M.i25.ch7
      M.N.i22.ch0
      M.i23.ch1
      M.N.i22.ch2
      M.i28.ch0
      M.i27.ch11
      M.i29.ch11
      M.i28.ch1
      M.i27.ch7
      M.i27.ch9
      M.i27.ch4
    }
  } omit {
    M.N.i22.ch5
    M.i28.ch4
    M.i33.ch1
    M.i33.ch11
    M.i25.ch4
    M.i25.ch10
    M.i29.ch9
    M.i25.ch3
    M.i28.ch8
    M.i25.ch2
    M.i25.ch6
    M.i28.ch2
    M.N.i22.ch10
    M.i30.ch0
    M.i33.ch8
    M.i25.ch8
    M.N.i22.ch7
    K.i32.ch11
    K.i32.ch8
    M.N.i22.ch4
    M.i30.ch3
    M.i30.ch11
    M.i23.ch7
    M.i28.ch11
    M.i29.ch4
    M.i23.ch4
    M.i29.ch6
    M.i29.ch2
    M.i28.ch10
    M.i30.ch9
    M.i23.ch11
    M.i29.ch3
    M.i29.ch10
    M.i30.ch6
    M.i29.ch7
    M.i28.ch5
    M.N.i22.ch3
    M.i30.ch4
    K.i32.ch7
    M.i30.ch10
    M.i33.ch5
  }
}
}
}
topology Top38 {
  instance M.i30
  instance M.i29
  instance M.i25
  instance K.i32
  instance M.N.i22
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    unmatched M.i25.x2o5 -> M.i29.x2i3[2]
    unmatched M.i25.po1 -> K.i32.x2i3
    unmatched K.i32.x2o8 -> M.N.i22.x2i1
    unmatched M.i30.x2o8 -> M.i30.x2i9[0]
    M.i29.po2 -> M.i30.x2i9
    M.i25.x2o7[0] -> M.i25.x2i6
    M.N.i22.po0[0] -> K.i32.x2i2[0]
    unmatched M.N.i22.x2o7[0] -> M.i29.x2i6
    M.i25.x2o8 -> K.i32.x2i1[0]
    M.i29.x2o5[0] -> M.i29.x2i1[0]
    unmatched M.i30.po1 -> K.i32.x2i3[2]
    unmatched M.i29.x2o11 -> K.i32.x2i6[1]
  }
  connections G1 {
    M.N.i22.x2o0 -> M.N.i22.x2i9[0]
    M.i25.po1[1] -> M.i30.x2i9[0]
    M.i29.x2o11[1] -> M.i25.x2i2
    K.i32.po1 -> M.i30.x2i9[0]
    unmatched M.N.i22.x2o4 -> M.N.i22.x2i2[2]
  }
  connections G2 {
    M.i30.x2o4[0] -> M.N.i22.x2i3
    M.i29.x2o11 -> M.N.i22.x2i1[0]
    unmatched M.N.i22.x2o7[1] -> M.N.i22.x2i10
    K.i32.x2o5 -> M.N.i22.x2i9
    K.i32.po1[1] -> M.i30.x2i1
    M.i29.x2o5[1] -> K.i32.x2i6
    unmatched M.i25.x2o7 -> M.i30.x2i1
    unmatched M.N.i22.po1[0] -> M.i25.x2i6[1]
    unmatched M.i25.x2o5 -> M.i29.x2i2
    K.i32.x2o4[0] -> M.N.i22.x2i6[0]
    K.i32.x2o5[1] -> M.N.i22.x2i2[0]
  }
  connections G3 {
    M.i25.x2o7[2] -> M.i29.x2i10[0]
    unmatched M.i30.x2o7[0] -> K.i32.x2i9
    M.i29.x2o0 -> M.N.i22.x2i2[2]
    M.i30.x2o8 -> M.i25.x2i6[2]
    M.i25.x2o11 -> M.i25.x2i3
    unmatched K.i32.po0[0] -> M.i29.x2i1[0]
    unmatched M.N.i22.po2[0] -> M.i30.x2i10
    M.i25.x2o7 -> M.N.i22.x2i2
    M.i25.x2o11 -> M.i25.x2i1[0]
  }
  connections G4 {
    unmatched K.i32.x2o7[0] -> M.i30.x2i1
    unmatched K.i32.x2o0[0] -> M.N.i22.x2i1
    unmatched M.N.i22.po0 -> M.i29.x2i3[3]
    M.N.i22.x2o8 -> M.i25.x2i1[0]
    unmatched M.i29.x2o7 -> M.i29.x2i2
    K.i32.x2o7 -> M.i25.x2i9[0]
    unmatched M.N.i22.x2o11[0] -> M.i25.x2i2[2]
    M.N.i22.po2 -> M.i29.x2i1[0]
    M.i25.x2o8 -> M.i29.x2i2
    unmatched M.i30.x2o11[0] -> M.i29.x2i6[1]
    unmatched M.i25.x2o0 -> K.i32.x2i6
    unmatched M.i25.po2 -> M.i25.x2i10[1]
    M.N.i22.po0 -> M.i25.x2i6[2]
    M.i29.x2o8[0] -> M.N.i22.x2i2[2]
    unmatched M.i29.x2o4 -> M.i30.x2i1
    M.i29.po2 -> M.i29.x2i9[0]
    unmatched M.i25.x2o8 -> K.i32.x2i10
    unmatched M.i30.x2o8[2] -> M.i25.x2i1[0]
    unmatched K.i32.po1 -> M.i29.x2i9[0]
    unmatched M.N.i22.po2 -> M.N.i22.x2i10[1]
    M.i29.po0[0] -> K.i32.x2i1
    M.i25.po2[1] -> M.i29.x2i6
    unmatched M.i25.po0 -> M.i25.x2i10
    M.i25.po0[1] -> M.i29.x2i9
    unmatched M.i25.po2 -> K.i32.x2i6[0]
    unmatched K.i32.x2o8 -> K.i32.x2i1
    M.N.i22.x2o11 -> K.i32.x2i9[0]
    K.i32.po0 -> K.i32.x2i10[0]
  }
  connections G5 {
    unmatched M.i25.x2o7[4] -> K.i32.x2i9
  }
}
