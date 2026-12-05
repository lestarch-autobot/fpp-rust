module M {
module N {
enum E3 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
}
module M {
dictionary struct S8 { f6: I64, f7: K.S1, f1: U64, f0: F64, f8: I16, f3: [1] I64, f5: I32, f2: [3] F64, f4: I64 }
}
state machine SM19 {
  action a0
  guard g0
  signal s0
  signal s1
  signal s2
  initial enter S0
  choice C0 { if g0 do { a0, a0 } enter C1 else enter S2 }
  choice C1 { if g0 do { a0 } enter C2 else enter C3 }
  choice C2 { if g0 do { a0, a0 } enter C3 else enter C3 }
  choice C3 { if g0 do { a0, a0 } enter C4 else do { a0, a0 } enter C4 }
  choice C4 { if g0 enter S0 else do { a0 } enter S6 }
  state S0 { on s0 enter S1
    on s1 do { a0 }
    on s2 enter C3 }
  state S1 { on s2 enter S2
    on s1 if g0 enter S5
    initial enter Sub1
    state Sub1 }
  state S2 { on s2 enter S3 }
  state S3 { on s2 enter S4
    on s1 if g0 do { a0 } enter C0 }
  state S4 { on s0 enter S5
    on s2 enter S4 }
  state S5 { on s2 enter S6
    on s0 do { a0, a0 } enter C1 }
  state S6 { on s2 do { a0, a0 } enter S7 }
  state S7 { on s0 do { a0 } enter S8
    on s2 do { a0 } enter S0
    on s1 enter S4 }
  state S8 { on s1 enter C0
    initial enter Sub8
    state Sub8 }
}
deployment topology Top34 {
  instance M.N.Aai32
  instance K.i31
  instance M.N.i28
  instance i30
  instance M.i29
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    M.i29.po7 -> i30.pi26
    M.i29.po6 -> K.i31.x1i0
    M.i29.po19 -> i30.pi24[1]
    M.i29.x1o4[0] -> M.i29.x0i2
    i30.po4[0] -> K.i31.x2i2
    M.N.Aai32.x0o0 -> K.i31.x0i2[0]
    i30.po32[0] -> M.N.i28.pi3[0]
    M.N.Aai32.po0[0] -> M.i29.pi26[0]
    M.N.i28.x1o5 -> M.i29.pi13
    M.N.i28.po6[0] -> i30.x2i3
    K.i31.x1o3 -> M.N.i28.pi5
    i30.po31 -> M.N.i28.x1i1
    M.N.i28.po28[0] -> M.N.i28.pi5
    M.N.i28.po28 -> K.i31.pi13[0]
    M.N.i28.po27[0] -> M.i29.x2i5
    M.i29.po9 -> K.i31.pi17
    i30.po19 -> i30.pi24
    M.N.i28.x1o4 -> M.N.Aai32.x0i2
    K.i31.po19[0] -> M.i29.x2i6
    M.i29.po22[0] -> M.N.i28.pi11[4]
    M.N.i28.x1o5 -> i30.pi25
    M.i29.po20 -> M.i29.pi23
    i30.po16 -> i30.x0i2[0]
    M.i29.x1o5 -> K.i31.pi23
    M.N.i28.po16 -> M.N.Aai32.pi2[0]
    M.i29.x0o0[0] -> M.N.i28.x2i2
    M.N.Aai32.po4 -> M.N.i28.x2i5
    K.i31.po1[0] -> M.N.i28.pi2
    i30.po22[0] -> M.N.i28.x2i5[0]
  }
  connections G1 {
    K.i31.po27[0] -> K.i31.pi0
    M.i29.po30 -> M.i29.pi18
    i30.x2o1[0] -> M.N.i28.x1i1
    K.i31.x2o1[0] -> M.N.i28.pi0
    M.N.i28.x1o2 -> i30.x1i0[1]
    M.N.i28.po32 -> i30.pi13[0]
    M.i29.po1[0] -> M.i29.pi2
    M.N.i28.po16 -> K.i31.pi11
    M.N.i28.x0o0 -> i30.pi26
    K.i31.x1o3 -> M.i29.pi23[0]
    K.i31.po1 -> i30.pi23
    K.i31.po16 -> i30.pi11[3]
    M.i29.po4[0] -> M.N.i28.pi11[0]
    i30.po7 -> K.i31.x2i5[0]
    K.i31.x1o6[0] -> K.i31.pi8
    M.N.i28.x1o3 -> M.i29.pi23
    K.i31.po22 -> M.i29.x1i1[1]
    M.i29.x1o7 -> K.i31.pi29
    M.i29.po12 -> M.N.i28.x1i8
    M.i29.x1o5[1] -> K.i31.pi10
    i30.po12[0] -> i30.pi10
    i30.x0o0 -> K.i31.x2i2[0]
    i30.po14 -> K.i31.pi26[0]
    M.N.i28.x2o1[0] -> K.i31.x1i1
  }
  connections G2 {
    i30.po21[0] -> M.i29.x2i4[2]
    M.i29.po14 -> M.i29.x2i5
    M.N.i28.x2o0[0] -> M.N.Aai32.pi1[2]
    M.N.i28.x1o7 -> i30.pi8
  }
  connections G3 {
    K.i31.x1o7[0] -> M.i29.x2i6[0]
    i30.x1o6[0] -> M.i29.pi8[2]
    K.i31.po22[1] -> M.N.Aai32.pi3[1]
    M.i29.x1o4 -> i30.x2i2
  }
  connections G4 {
    K.i31.po14 -> i30.x1i1[1]
    M.N.i28.po1[0] -> M.N.i28.pi23
    M.N.i28.po14[0] -> i30.x2i2
    M.i29.po16 -> K.i31.x2i2[1]
    K.i31.po31 -> M.i29.pi26
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      K.i31.ch2
      M.i29.ch3
    }
    packet Pk1 group 3 {
      K.i31.ch3
      M.i29.ch0
    }
    packet Pk2 id 4 group 2 {
      i30.ch3
      M.N.Aai32.ch8
    }
    packet Pk3 id 6 group 1 {
      M.N.Aai32.ch4
      K.i31.ch0
    }
    packet Pk4 id 8 group 0 {
      M.N.Aai32.ch2
      M.N.Aai32.ch0
    }
    packet Pk5 group 1 {
      K.i31.ch1
      M.N.i28.ch0
    }
    packet Pk6 id 12 group 1 {
      i30.ch2
      M.N.Aai32.ch3
    }
    packet Pk7 id 14 group 3 {
      i30.ch0
    }
    packet Pk8 group 1 {
      i30.ch1
    }
  } omit {
    M.N.i28.ch1
    M.N.Aai32.ch1
    M.N.i28.ch2
    M.N.i28.ch3
    M.N.Aai32.ch7
    M.N.Aai32.ch6
    M.N.Aai32.ch5
    M.i29.ch1
    M.i29.ch2
  }
}
