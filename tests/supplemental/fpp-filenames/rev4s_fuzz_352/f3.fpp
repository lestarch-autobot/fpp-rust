module M {
dictionary struct S1 { f5: U16, f6: U64, f8: U32, f2: bool, f4: U16, f1: [3] F64, f0: string size 19, f7: I32, f3: [2] I32 }
}
dictionary constant c2 = "x"
module M {
dictionary type T4 = S3
}
module K {
constant c5 = 8
}
struct S6 { f0: [1] I64 }
module M {
module N {
state machine SM12 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter C0
  choice C0 { if g0 do { a2, a0 } enter C1 else enter S1 }
  choice C1 { if g0 enter C2 else do { a2, a1 } enter C2 }
  choice C2 { if g0 enter C3 else do { a1, a1 } enter C3 }
  choice C3 { if g0 enter C4 else enter S2 }
  choice C4 { if g0 enter C5 else enter S1 }
  choice C5 { if g0 enter S0 else do { a0 } enter S0 }
  state S0 { on s2 enter S1 }
  state S1 { on s3 enter S2
    on s1 do { a1, a0 } enter S2
    on s2 enter C5 }
  state S2 { on s0 enter S3
    on s3 if g0 enter C4
    on s1 do { a2 }
    on s2 do { a2, a1 } enter S1 }
  state S3 { on s3 enter C0 }
}
}
}
state machine SM16 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  signal s1
  signal s2
  initial do { a0 } enter S0
  state S0 { on s2 enter S1 }
  state S1 { on s2 enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s1 enter S4 }
  state S4 { on s0 enter S5
    initial enter Sub4
    state Sub4 }
  state S5 { on s1 enter S6
    on s2 do { a0 }
    on s0 enter S1 }
  state S6 { on s2 enter S7 }
  state S7 { on s2 enter S8
    on s1 if g0 enter S4 }
  state S8 { on s0 do { a1 } }
}
module M {
interface If19 {
  guarded input port x2i0: P10
  output port x2o1: [2] M.N.P9
  output port x2o2: [3] M.P11
  output port x2o3: [6] P10
  sync input port x2i4: M.P8
  output port x2o5: [3] M.P11
  guarded input port x2i6: [3] M.N.P9
  output port x2o7: [1] P10
  sync input port x2i8: [3] M.P8
  import M.N.If17
}
}
module M {
module N {
instance i27: M.N.C23 base id 0x30000 queue size 10 stack size 1024 priority 5
}
}
instance i28: M.BBC24 base id 0x40000 queue size 10
module M {
instance i29: M.N.C23 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
deployment topology Top31 {
  instance M.N.i27
  instance M.N.i25
  instance M.i29
  instance i28
  instance i26
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    M.i29.x3o14 -> M.N.i25.x3i11[1]
    M.N.i27.po8 -> M.N.i27.x0i6
    M.i29.x3o0[0] -> i28.pi12[0]
    M.i29.po2 -> M.i29.x3i6
    M.N.i27.x3o7 -> M.N.i27.pi7
    i26.x4o6 -> M.i29.pi7[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.N.i25.ch2
      M.N.i25.ch8
      M.N.i25.ch26
      i28.ch25
      i26.ch8
      M.N.i27.ch3
      i28.ch6
      M.N.i25.ch16
      M.N.i25.ch14
      M.N.i25.ch28
    }
    packet Pk1 group 0 {
      i28.ch11
      M.N.i27.ch7
      i28.ch22
      i28.ch4
      M.i29.ch4
      i28.ch28
      i26.ch6
      i28.ch23
      i28.ch31
      i26.ch7
    }
    packet Pk2 id 4 group 2 {
      i28.ch24
      i28.ch27
      M.N.i25.ch4
      i28.ch13
      i28.ch14
      M.N.i27.ch0
      M.N.i25.ch21
      M.N.i25.ch13
      M.N.i25.ch1
      i26.ch0
    }
    packet Pk3 id 6 group 1 {
      M.N.i25.ch27
      M.N.i27.ch5
      M.i29.ch2
      M.N.i25.ch7
      i28.ch18
      M.N.i27.ch1
      M.N.i25.ch19
      M.N.i27.ch2
      M.N.i25.ch15
      i28.ch1
    }
  } omit {
    M.i29.ch0
    M.N.i25.ch11
    i28.ch15
    M.N.i25.ch31
    M.i29.ch5
    M.N.i25.ch23
    M.i29.ch3
    M.N.i25.ch32
    M.N.i25.ch20
    M.N.i25.ch9
    M.N.i25.ch22
    i28.ch19
    M.N.i27.ch8
    M.N.i25.ch29
    i28.ch32
    i28.ch10
    M.N.i25.ch25
    i28.ch7
    i26.ch4
    i26.ch5
    i28.ch0
    M.i29.ch8
    i28.ch8
    i28.ch16
    i26.ch3
    M.N.i25.ch17
    M.N.i25.ch5
    M.N.i25.ch30
    i26.ch2
    M.i29.ch6
    M.N.i25.ch0
    M.N.i27.ch6
    i28.ch26
    M.N.i25.ch3
    i28.ch20
    M.N.i27.ch4
    i28.ch30
    i28.ch29
    M.N.i25.ch24
    i28.ch3
    i28.ch12
    i28.ch17
    i28.ch5
    i28.ch2
    M.N.i25.ch6
    M.N.i25.ch10
    M.N.i25.ch12
    M.i29.ch7
    M.i29.ch1
    i26.ch1
    i28.ch9
    i28.ch21
    M.N.i25.ch18
  }
}
}
}
module M {
deployment topology Top32 {
  instance i28
  instance i26
  connections G0 {
    i26.x2o7[0] -> i28.x3i13
    i26.x3o9 -> i28.pi7[0]
    i26.x3o1 -> i26.pi7
    i26.x4o0[0] -> i28.x3i4
    i28.x1o0[0] -> i26.x2i6
    i26.x4o2 -> i26.x3i3
    i28.x4o0 -> i28.x4i3
    i26.x3o15 -> i28.pi1
    i26.x3o16 -> i28.x1i7[0]
  }
}
}
module M {
module N {
topology Top36 {
  instance M.N.i27
  instance M.i29
  instance M.N.i30
  instance i28
  instance M.N.i25
  instance i26
  connections G0 {
    M.N.i25.x3o0 -> M.N.i25.x4i3
    M.N.i25.x3o16[0] -> M.N.i30.pi19[0]
    M.N.i30.x3o9 -> i26.x3i11
    M.i29.x4o6 -> i26.pi5
    i28.x1o0 -> M.N.i27.x3i11[0]
  }
}
}
}
