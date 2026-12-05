module M {
dictionary struct S2 { f3: I64, f6: [3] U64, f5: I8, f0: U16, f1: U64, f2: F64, f4: U32, f7: I64, f8: I64 }
}
module K {
dictionary struct S3 { f0: U64, f1: U32, f6: M.S2, f4: U32, f3: I32, f7: F32, f2: F32, f8: I8, f5: bool }
}
module M {
dictionary constant BBc7 = 7
}
module M {
struct S11 { f26: U16, f18: U8, f25: I64, f17: I8, f5: M.S5, f29: [2] I32, f7: K.S3, f27: U32, f14: [2] U16, f23: U16, f21: M.A6, f8: [1] I32, f16: U16, f9: [3] M.S5, f11: I8, f22: U32, f32: F64, f12: I64, f15: I64, f19: U64, f31: S4, f33: U32, f13: [1] S8, f4: M.S2, f30: M.A6, f6: I32, f0: U64, f3: S8, f20: F32, f10: M.S5, f2: M.N.BBS1, f1: M.S5, f28: F32, f24: U64 }
}
dictionary type AaT12 = S4
module M {
port P18(a0: I32)
}
module K {
state machine SM21 {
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
  initial enter C0
  choice C0 { if g0 enter C1 else enter C4 }
  choice C1 { if g0 enter C2 else enter S8 }
  choice C2 { if g0 enter C3 else enter S3 }
  choice C3 { if g0 enter C4 else enter S6 }
  choice C4 { if g0 enter S0 else enter S8 }
  state S0 { on s8 enter S1
    on s3 enter S1
    on s7 enter S4
    on s6 enter C0
    on s5 enter S6 }
  state S1 { on s0 enter S2
    on s1 if g0 enter S7
    on s3 enter C2
    on s2 if g0 enter C4
    on s5 enter S6
    on s7 enter S2 }
  state S2 { on s8 enter S3
    on s0 enter C0
    on s2 enter S2
    on s7 enter S2
    on s6 enter S7
    on s4 enter C2 }
  state S3 { on s8 enter S4
    on s2 if g0 enter C1
    on s5 enter S3
    on s4 if g0 enter C0
    initial enter Sub3
    state Sub3 }
  state S4 { on s2 enter S5
    on s6 enter C1
    on s1 if g0 enter S1
    initial enter Sub4
    state Sub4 }
  state S5 { on s1 enter S6
    on s7 enter S8
    on s5 enter C2
    on s0 if g0 enter S1 }
  state S6 { on s1 enter S7
    on s4 enter S3
    on s2 enter C4
    on s7 enter C4
    on s6 if g0 enter C1 }
  state S7 { on s7 enter S8 }
  state S8 { on s4 enter C0
    on s3 if g0 enter S2
    on s5 enter C3
    on s1 if g0 enter C2 }
}
}
module M {
state machine SM22 {
  action a0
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
  initial enter C0
  choice C0 { if g0 enter C1 else enter S3 }
  choice C1 { if g0 enter C2 else enter S7 }
  choice C2 { if g0 enter C3 else enter S7 }
  choice C3 { if g0 enter C4 else do { a0, a0 } enter C4 }
  choice C4 { if g0 enter S0 else enter S0 }
  state S0 { on s5 enter S1
    on s1 if g0 enter S5
    on s2 if g0 do { a0 } enter C0
    on s0 enter S8
    on s3 if g0 enter C4
    on s6 enter S3
    initial enter Sub0
    state Sub0 }
  state S1 { on s8 enter S2
    on s3 enter S6
    on s6 do { a0 } }
  state S2 { on s6 enter S3
    on s3 enter S7
    on s4 if g0 do { a0, a0 } enter S4 }
  state S3 { on s5 enter S4 }
  state S4 { on s7 enter S5 }
  state S5 { on s6 do { a0 } enter S6
    on s5 do { a0 }
    on s3 if g0 enter S1
    on s7 if g0 enter S8
    on s4 enter S7 }
  state S6 { on s4 enter S7 }
  state S7 { on s6 enter S8
    on s3 enter C2 }
  state S8 { on s1 enter C0
    on s2 do { a0 }
    on s7 enter C3
    on s5 enter S4
    on s3 do { a0 } }
}
}
module K {
instance i32: C25 base id 0x70000 queue size 10 stack size 1024 priority 5
}
module M {
topology Top39 {
  instance M.N.Aai28
  instance M.i31
  instance i34
  instance M.i35
  instance K.i32
  instance i29
  instance K.i36
  instance M.i27
  instance M.i37
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog { i29, M.i27, M.i31, M.N.Aai28, K.i36, i34, K.i32, M.i35, M.i37 }
  command connections instance Fx.cmdDisp
  param connections instance Fx.prmDb { i29, K.i36, i34, M.N.Aai28, M.i37, M.i35, K.i32 }
  connections G0 {
    i34.po5[0] -> i29.pi4[0]
    M.i27.po8[0] -> M.i37.pi10[0]
    K.i32.po2[0] -> K.i36.pi9[0]
    M.i27.po8 -> K.i36.pi10[0]
    K.i36.po3 -> M.i27.pi6
    M.i31.po8 -> M.i27.pi10
    M.i35.po5[0] -> M.i35.pi10[0]
    K.i36.po2[0] -> M.i37.pi11
    M.N.Aai28.po5[0] -> i34.pi1
    i34.po8[0] -> M.i37.pi10[0]
  }
}
}
module M {
deployment topology Top40 {
  instance M.i33
  instance i34
  instance M.N.i26
  instance M.i30
  instance K.i32
  instance K.i36
  instance M.i27
  instance M.i31
  instance i29
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    M.i27.po8[0] -> i34.pi4
    M.i31.po5 -> K.i36.pi4[0]
    i34.po8 -> M.i31.pi1[0]
    i29.po3[0] -> M.i31.pi6
    i34.po3 -> M.N.i26.pi0
    i29.po5[0] -> i34.pi1
    M.N.i26.po3[0] -> M.i27.pi0
    i34.po8 -> M.i27.pi4
    M.N.i26.po2 -> M.i31.pi9[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.i33.ch5
      K.i36.ch30
      i34.ch22
      M.N.i26.ch19
      M.i31.ch22
      M.N.i26.ch2
      K.i32.ch8
      i29.ch11
      K.i36.ch31
      K.i32.ch33
      M.i33.ch5
    }
    packet Pk1 id 2 group 0 {
      M.i33.ch18
      M.i31.ch8
      i29.ch18
      K.i36.ch3
      M.i33.ch4
      K.i36.ch26
      i29.ch20
      M.i33.ch32
      i29.ch14
      K.i36.ch18
    }
    packet Pk2 id 4 group 0 {
      M.i33.ch21
      i34.ch32
      M.i30.ch15
      M.N.i26.ch28
      M.N.i26.ch25
      M.i31.ch17
      M.i30.ch9
      M.N.i26.ch13
      M.i31.ch33
      i34.ch17
    }
    packet Pk3 group 3 {
      M.i30.ch18
      K.i36.ch10
      K.i36.ch13
      M.i31.ch28
      M.i31.ch2
      M.i33.ch25
      M.i27.ch2
      K.i36.ch17
      M.i27.ch32
      K.i32.ch24
    }
    packet Pk4 id 8 group 2 {
      i29.ch8
      M.i27.ch1
      M.i33.ch17
      K.i36.ch8
      M.i30.ch0
      K.i32.ch29
      K.i36.ch28
      K.i32.ch17
      K.i36.ch7
      M.i30.ch1
    }
    packet Pk5 id 10 group 2 {
      M.i33.ch2
      K.i36.ch5
      M.i27.ch16
      K.i32.ch7
      M.i27.ch18
      i34.ch6
      M.N.i26.ch11
      K.i36.ch14
      M.i27.ch22
      i29.ch29
    }
    packet Pk6 group 1 {
      K.i32.ch0
      K.i32.ch21
      i34.ch25
      M.i33.ch23
      M.i27.ch11
      M.i33.ch28
      i34.ch1
      i34.ch4
      M.i31.ch31
      M.i30.ch20
    }
    packet Pk7 id 14 group 3 {
      M.N.i26.ch21
      K.i32.ch32
      M.i27.ch23
      K.i32.ch25
      M.i30.ch2
      i29.ch22
      M.N.i26.ch23
      M.N.i26.ch24
      K.i36.ch1
    }
    packet Pk8 group 3 {
      M.i31.ch18
      i34.ch23
      K.i36.ch9
      i34.ch24
      i34.ch19
      M.i27.ch17
      M.N.i26.ch17
      M.i33.ch14
      M.i31.ch27
      K.i36.ch9
    }
  } omit {
    M.i30.ch6
    M.i27.ch5
    M.i31.ch14
    i34.ch0
    i29.ch21
    K.i36.ch33
    M.i27.ch4
    M.N.i26.ch8
    K.i32.ch30
    M.N.i26.ch12
    i34.ch20
    K.i32.ch11
    M.i30.ch24
    M.i31.ch12
    M.i31.ch7
    M.N.i26.ch30
    M.N.i26.ch32
    i34.ch13
    K.i32.ch14
    M.i27.ch13
    i29.ch15
    i29.ch30
    M.i33.ch27
    K.i32.ch13
    K.i36.ch21
    M.i27.ch21
    M.N.i26.ch27
    M.i33.ch19
    M.N.i26.ch14
    M.i31.ch26
    i29.ch32
    K.i32.ch9
    M.i30.ch14
    i34.ch29
    M.N.i26.ch10
    M.N.i26.ch15
    M.i30.ch25
    K.i36.ch15
    M.i31.ch19
    i29.ch6
    i29.ch26
    M.i31.ch10
    M.i30.ch7
    K.i36.ch6
    K.i32.ch20
    M.i27.ch20
    K.i36.ch20
    K.i32.ch31
    M.i30.ch21
    M.N.i26.ch33
    M.i31.ch9
    K.i32.ch19
    i29.ch23
    M.N.i26.ch7
    M.i33.ch33
    M.i33.ch12
    i29.ch25
    K.i36.ch2
    K.i36.ch32
    M.i33.ch24
    M.N.i26.ch29
    M.i27.ch19
    i34.ch30
    i34.ch16
    M.i30.ch23
    K.i32.ch16
    i34.ch7
    M.i31.ch13
    M.i31.ch23
    i29.ch24
    i34.ch12
    M.i27.ch33
    M.i31.ch16
    i29.ch7
    M.N.i26.ch18
    i34.ch18
    K.i36.ch22
    M.i31.ch20
    M.N.i26.ch3
    M.N.i26.ch9
    i34.ch5
    i29.ch13
    K.i32.ch27
    i34.ch3
    M.i31.ch25
    M.i27.ch14
    M.i30.ch19
    M.N.i26.ch6
    i29.ch27
    M.N.i26.ch26
    K.i36.ch16
    K.i32.ch26
    M.i27.ch28
    M.i30.ch33
    M.i31.ch0
    M.i27.ch25
    K.i36.ch12
    i29.ch12
    i29.ch2
    K.i32.ch1
    M.i27.ch31
    M.i30.ch16
    M.N.i26.ch1
    M.i31.ch30
    M.i30.ch3
    M.i27.ch7
    K.i36.ch23
    M.i30.ch17
    M.i30.ch32
    M.i31.ch29
    M.i33.ch26
    M.i27.ch30
    M.i31.ch11
    i29.ch5
    M.i31.ch3
    M.i33.ch0
    M.i27.ch9
    M.i27.ch24
    M.i30.ch26
    M.i27.ch12
    i29.ch16
    M.i30.ch28
    K.i36.ch0
    M.i33.ch3
    M.i33.ch30
    M.i27.ch8
    K.i32.ch23
    M.i33.ch6
    M.i27.ch26
    M.i31.ch21
    M.i30.ch29
    i34.ch28
    M.i33.ch22
    i29.ch28
    i34.ch15
    K.i32.ch5
    i34.ch27
    i34.ch11
    M.i30.ch11
    M.N.i26.ch16
    M.i30.ch31
    K.i36.ch25
    K.i36.ch11
    M.N.i26.ch0
    i29.ch19
    K.i32.ch6
    K.i36.ch4
    K.i32.ch4
    M.i30.ch5
    i34.ch21
    K.i36.ch27
    M.i30.ch10
    K.i32.ch18
    i34.ch33
    i34.ch10
    i29.ch9
    M.i31.ch1
    M.i33.ch16
    M.i30.ch12
    M.i31.ch32
    i29.ch4
    M.i31.ch15
    M.i27.ch0
    M.i30.ch27
    M.i33.ch7
    K.i32.ch15
    M.i33.ch1
    M.i31.ch6
    M.i27.ch15
    K.i36.ch24
    M.i27.ch3
    M.i33.ch11
    i34.ch26
    M.i30.ch22
    K.i32.ch10
    i34.ch14
    i29.ch31
    M.i27.ch10
    M.i33.ch15
    M.i31.ch24
    K.i32.ch28
    M.i33.ch10
    M.i33.ch8
    K.i36.ch19
    M.i27.ch6
    M.i27.ch27
    K.i36.ch29
    M.i30.ch30
    i34.ch2
    i29.ch33
    M.i33.ch13
    M.N.i26.ch20
    i34.ch31
    M.i31.ch5
    M.N.i26.ch4
    M.N.i26.ch5
    M.i33.ch31
    K.i32.ch22
    K.i32.ch2
    M.i27.ch29
    i34.ch9
    i29.ch3
    M.i33.ch29
    M.i30.ch8
    M.i31.ch4
    i34.ch8
    M.i33.ch9
    M.i30.ch4
    M.N.i26.ch31
    K.i32.ch12
    i29.ch17
    K.i32.ch3
    M.i30.ch13
    i29.ch0
    i29.ch10
    M.N.i26.ch22
    i29.ch1
    M.i33.ch20
  }
}
}
