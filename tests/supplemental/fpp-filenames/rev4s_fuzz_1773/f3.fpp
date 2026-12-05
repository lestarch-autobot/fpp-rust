module K {
struct S4 { f2: [1] U16, f4: I32, f0: I16, f3: string, f1: M.T1 }
}
module M {
dictionary type T8 = bool
}
module M {
array A9 = [3] F64
}
module K {
port BBP10()
}
module K {
state machine SM11 {
  action a0
  guard g0
  guard g1
  signal s0
  initial do { a0 } enter S0
  choice C0 { if g0 enter C1 else enter S2 }
  choice C1 { if g1 enter S0 else enter S7 }
  state S0 { on s0 enter S1 }
  state S1 { on s0 enter S2
    initial enter Sub1
    state Sub1 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 enter S5 }
  state S5 { on s0 enter S6 }
  state S6 { on s0 enter S7 }
  state S7 { on s0 enter S8 }
  state S8 { on s0 enter C0 }
}
}
module M {
state machine BBSM13 {
  action a0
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
  initial enter C0
  choice C0 { if g0 enter S0 else do { a0 } enter S0 }
  state S0 { on s3 enter C0
    on s1 if g0 enter C0
    on s2 enter S0
    on s8 do { a0 } enter S0
    on s6 do { a0, a0 } enter S0
    on s5 if g0 do { a0 } enter C0 }
}
}
module M {
interface If16 {
  sync input port x0i0: [3] K.BBP10
  sync input port x0i1: [2] K.BBP10
  sync input port x0i2: K.BBP10
  output port x0o3: [1] K.BBP10
  output port x0o4: [3] K.BBP10
  sync input port x0i5: [1] K.BBP10
  sync input port x0i6: [6] K.BBP10
  sync input port x0i7: [3] K.BBP10
  output port x0o8: [6] K.BBP10
  output port x0o9: [1] K.BBP10
  guarded input port x0i10: K.BBP10
  output port x0o11: [1] K.BBP10
}
}
module M {
interface If17 {
  guarded input port x1i0: [1] K.BBP10
  output port x1o1: [3] K.BBP10
  output port x1o2: [6] K.BBP10
  sync input port x1i3: [6] K.BBP10
  guarded input port x1i4: [3] K.BBP10
  output port x1o5: [2] K.BBP10
  sync input port x1i6: K.BBP10
  import M.If16
}
}
module M {
instance i26: M.BBC21 base id 0x50000 queue size 10
}
module M {
instance i27: M.BBC21 base id 0x60000 queue size 10
}
module M {
instance i28: M.BBC21 base id 0x70000 queue size 10
}
deployment topology Top35 {
  instance M.i23
  instance M.i27
  instance i31
  instance M.i26
  instance M.N.i22
  instance M.i30
  instance K.i32
  instance M.i28
  instance M.i25
  instance M.i24
  instance M.i33
  instance M.i29
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { M.i33, M.i27, M.i25, M.i30, M.i28, M.i23, i31, M.N.i22, M.i26, M.i29, M.i24, K.i32 }
  connections G0 {
    i31.x2o0[0] -> M.i23.x2i6[0]
    M.i28.x2o5 -> M.i28.x2i1
    M.i25.x2o5[0] -> M.i28.x2i1
    M.i30.x2o11 -> M.i27.x2i3[4]
    M.N.i22.x2o7 -> M.i26.x2i3
    M.i23.po1 -> M.i23.x2i6
    M.i26.x2o7 -> M.N.i22.x2i1
    M.N.i22.po2[0] -> M.i23.x2i9[0]
    K.i32.x2o8 -> M.i26.x2i9[0]
    M.i29.x2o4 -> M.i25.x2i10[1]
    M.i29.po0[0] -> M.i30.x2i1
    M.i26.po2 -> M.i24.x2i1
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.i26.ch6
      M.i28.ch6
      M.i33.ch11
      M.i33.ch7
      M.i30.ch2
      M.N.i22.ch6
      M.i26.ch0
      i31.ch3
      M.i27.ch4
      M.i30.ch4
      M.i25.ch1
      M.i26.ch4
      M.i28.ch2
      K.i32.ch3
      M.i26.ch1
      M.N.i22.ch2
      M.i28.ch0
      i31.ch9
      M.i29.ch7
      M.i26.ch5
      K.i32.ch1
      M.i27.ch7
      M.N.i22.ch8
      M.i24.ch3
      M.N.i22.ch10
      K.i32.ch10
      M.i27.ch6
      M.i26.ch10
      M.i28.ch11
      M.i27.ch3
      M.i23.ch10
      M.i28.ch5
      M.i30.ch6
    }
    packet Pk1 group 1 {
      M.i27.ch11
      M.N.i22.ch4
      M.i23.ch8
      M.i28.ch9
      K.i32.ch11
      M.i30.ch1
      M.i25.ch3
      i31.ch1
      M.i33.ch6
      M.i23.ch9
      K.i32.ch9
      i31.ch8
      M.i24.ch11
      M.i23.ch7
      M.i23.ch5
      M.i24.ch5
      i31.ch0
      M.i24.ch4
      M.i30.ch5
      M.i29.ch4
      M.i24.ch1
      M.i25.ch9
      M.i26.ch9
      M.N.i22.ch9
      M.i29.ch5
      M.i23.ch11
      i31.ch6
      M.i28.ch4
      M.i25.ch8
      M.i25.ch6
      M.i24.ch6
      i31.ch5
      M.i33.ch3
    }
  } omit {
    M.i29.ch2
    M.i29.ch9
    M.i25.ch0
    M.i23.ch2
    M.N.i22.ch5
    M.i29.ch3
    K.i32.ch7
    M.i24.ch8
    M.i33.ch9
    M.i30.ch3
    M.i29.ch11
    M.i33.ch4
    M.i30.ch8
    M.i24.ch9
    M.i25.ch11
    M.i25.ch10
    M.i26.ch3
    M.i28.ch3
    M.i26.ch2
    M.i27.ch9
    M.i28.ch10
    M.i27.ch5
    M.i23.ch4
    K.i32.ch4
    M.i29.ch10
    M.i30.ch7
    M.i26.ch11
    M.i27.ch10
    M.i23.ch1
    M.i27.ch2
    K.i32.ch6
    K.i32.ch0
    M.i25.ch4
    i31.ch11
    M.i33.ch10
    i31.ch7
    M.i27.ch1
    M.i24.ch10
    K.i32.ch2
    M.i33.ch8
    M.i29.ch8
    M.i24.ch0
    M.N.i22.ch3
    M.i28.ch7
    M.N.i22.ch0
    M.i26.ch7
    M.i30.ch9
    M.i33.ch2
    i31.ch2
    M.i29.ch6
    M.i23.ch0
    K.i32.ch8
    i31.ch10
    M.i24.ch2
    M.i29.ch0
    M.i27.ch8
    M.i25.ch7
    M.i24.ch7
    M.i25.ch5
    M.N.i22.ch1
    M.i23.ch3
    M.i33.ch1
    M.i27.ch0
    M.i29.ch1
    M.i28.ch1
    M.i23.ch6
    i31.ch4
    M.N.i22.ch7
    M.i28.ch8
    M.N.i22.ch11
    M.i25.ch2
    M.i26.ch8
    M.i33.ch5
    M.i30.ch11
    K.i32.ch5
    M.i30.ch10
    M.i33.ch0
    M.i30.ch0
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      M.i30.ch0
      M.i27.ch6
      M.i33.ch4
      M.i33.ch9
      K.i32.ch5
      M.i30.ch4
      M.i27.ch7
      M.i27.ch9
      M.i30.ch7
      M.i23.ch8
      M.i30.ch3
      M.i23.ch11
      M.i26.ch6
      i31.ch0
      M.i25.ch4
      M.i29.ch7
      M.i30.ch11
      M.i33.ch10
      M.N.i22.ch10
      M.i28.ch2
      M.i27.ch5
      M.i26.ch5
      M.N.i22.ch3
      M.i30.ch8
      M.i23.ch2
      M.i33.ch2
      M.i24.ch5
      M.i23.ch6
      M.i26.ch1
      M.i33.ch5
      M.i25.ch7
      M.i29.ch8
      M.i33.ch6
      M.i27.ch10
      i31.ch9
      M.i28.ch0
      M.N.i22.ch0
      M.i29.ch3
      M.i30.ch6
      K.i32.ch4
      M.i24.ch9
      M.i27.ch11
      M.i29.ch5
      M.i25.ch1
      i31.ch11
      i31.ch10
      M.i26.ch7
      M.i26.ch11
      K.i32.ch3
      K.i32.ch1
      M.i33.ch8
      M.i24.ch4
      M.i29.ch11
      M.i24.ch8
      M.i30.ch9
      M.N.i22.ch1
      M.i26.ch9
      M.i23.ch9
      M.i28.ch7
      M.i28.ch11
      M.i26.ch4
    }
    packet Pk1 id 2 group 0 {
      M.i24.ch6
      M.N.i22.ch7
      M.i25.ch2
      M.i29.ch10
      M.i33.ch0
      M.i28.ch6
      M.i27.ch0
      M.N.i22.ch11
      M.i23.ch0
      M.i29.ch0
      M.i30.ch10
      M.i28.ch10
      M.N.i22.ch8
      K.i32.ch8
      M.i25.ch3
      M.N.i22.ch5
      i31.ch2
      M.i26.ch8
      M.i27.ch2
      M.i25.ch5
      M.i23.ch4
      M.i24.ch1
      M.i26.ch2
      i31.ch5
      M.i33.ch1
      M.i26.ch0
      M.i29.ch6
      M.i24.ch3
      M.i24.ch11
      M.i24.ch10
      K.i32.ch9
      M.i27.ch4
      M.i29.ch9
      M.N.i22.ch2
      M.i30.ch2
      K.i32.ch0
      i31.ch4
      M.i23.ch3
      M.i24.ch2
      M.N.i22.ch9
      M.i25.ch9
      M.i23.ch1
      M.i27.ch3
      M.i25.ch6
      M.i29.ch4
      K.i32.ch10
      M.N.i22.ch4
      M.i28.ch1
      M.i29.ch1
      M.i25.ch11
      M.i26.ch3
      i31.ch3
      i31.ch8
      M.i26.ch10
      M.i29.ch2
      M.i28.ch9
      M.N.i22.ch6
      M.i23.ch5
      M.i30.ch5
      M.i27.ch1
      M.i24.ch7
    }
  } omit {
    M.i25.ch0
    i31.ch6
    M.i28.ch4
    M.i25.ch8
    M.i24.ch0
    M.i25.ch10
    M.i23.ch7
    i31.ch7
    M.i28.ch5
    K.i32.ch7
    M.i28.ch3
    K.i32.ch11
    M.i33.ch11
    M.i33.ch7
    M.i23.ch10
    M.i33.ch3
    K.i32.ch2
    K.i32.ch6
    M.i28.ch8
    i31.ch1
    M.i27.ch8
    M.i30.ch1
  }
}
