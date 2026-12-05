module M {
module N {
constant c2 = 6
}
}
module M {
constant c15 = M.N.E11.K6
}
module M {
state machine SM29 {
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
  signal s9
  signal s10
  signal s11
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  initial enter C0
  choice C0 { if g0 enter S0 else enter S2 }
  state S0 { on s4 enter S1
    on s0 enter S7
    on s9 enter S7 }
  state S1 { on s3 enter S2
    on s16 if g0 enter S4
    on s12 enter C0 }
  state S2 { on s14 enter S3
    on s5 if g1 enter S7
    on s11 enter C0
    on s4 if g1 enter S6
    on s10 enter S7 }
  state S3 { on s16 enter S4
    on s14 if g0 enter S4
    on s0 enter S1
    on s1 if g0 enter C0
    on s11 enter C0 }
  state S4 { on s7 enter S5
    on s0 if g1 enter S8 }
  state S5 { on s6 enter S6
    on s2 if g0 enter S3
    on s3 enter C0
    on s16 enter C0
    on s0 if g0 enter C0 }
  state S6 { on s1 enter S7
    on s8 enter C0
    on s12 enter S0
    on s15 enter S1
    on s6 if g1 enter S4
    on s14 enter S4 }
  state S7 { on s2 enter S8
    on s1 enter S5
    on s15 if g0 enter S0
    on s9 if g1 enter S6 }
  state S8 { on s1 enter C0 }
}
}
module M {
module N {
instance i53: M.C40 base id 0xC0000
}
}
module M {
module N {
state machine AaSM31 {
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
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  initial enter C0
  choice C0 { if g0 enter S0 else do { a0, a0 } enter S8 }
  state S0 { on s4 do { a1, a1 } enter S1
    on s0 enter C0
    on s14 enter C0
    on s9 if g0 do { a0, a1 } enter S11
    initial enter Sub0
    state Sub0 }
  state S1 { on s13 enter S2 }
  state S2 { on s1 enter S3 }
  state S3 { on s1 enter S4
    on s8 if g0 do { a0, a1 } enter S4
    initial enter Sub3
    state Sub3 }
  state S4 { on s12 enter S5
    on s2 if g0 do { a0 } enter C0
    on s16 if g0 do { a1, a0 } enter C0
    on s13 enter S9
    on s10 do { a0 } enter C0 }
  state S5 { on s15 enter S6
    on s10 enter S2
    on s7 enter S5
    on s16 enter S7 }
  state S6 { on s10 enter S7
    on s2 enter C0
    on s1 do { a1 } }
  state S7 { on s1 enter S8
    on s0 do { a0 }
    on s6 enter C0 }
  state S8 { on s0 enter S9 }
  state S9 { on s13 enter S10
    on s2 do { a0 }
    on s4 enter S5
    on s9 enter C0
    on s16 if g0 do { a0, a0 } enter C0 }
  state S10 { on s10 enter S11
    on s1 do { a1 }
    on s7 enter S0
    on s11 do { a1, a1 } enter S4 }
  state S11 { on s0 enter C0
    on s12 if g0 enter C0
    on s13 do { a1 }
    on s4 do { a1 } enter C0 }
}
}
}
module M {
module N {
instance i50: M.C40 base id 0x90000
}
}
struct S8 { f3: I16, f9: I8, f5: U64, f7: F64, f6: [2] M.E5, f4: string, f8: [2] F32, f2: string size 13, f11: U16, f1: U32, f0: M.S7, f10: U8 }
module M {
type T18 = S8
}
module M {
instance i45: M.C40 base id 0x40000
}
module M {
module N {
instance i48: M.C40 base id 0x70000
}
}
module M {
interface If36 {
  output port x2o0: [3] M.P28
  guarded input port x2i1: [3] K.P27
  guarded input port x2i2: [2] K.P27
  guarded input port x2i3: [6] M.N.P26
  output port x2o4: [1] M.N.P26
  output port x2o5: M.N.P26
  guarded input port x2i6: [3] K.P25
  sync input port x2i7: [3] M.N.P26
  guarded input port x2i8: K.P25
  guarded input port x2i9: K.P25
  output port x2o10: [6] M.P28
  output port x2o11: [6] K.P25
}
}
module K {
interface If39 {
  guarded input port x5i0: K.P25
  output port x5o1: [2] K.P25
  sync input port x5i2: [6] M.P28
  output port x5o3: [3] M.P28
  output port x5o4: [2] M.P28
  output port x5o5: [2] M.P28
  output port x5o6: M.N.P26
  output port x5o7: [6] K.P27
  guarded input port x5i8: [1] M.P28
  output port x5o9: [2] K.P25
  sync input port x5i10: [3] M.P28
  output port x5o11: [3] M.N.P26
  guarded input port x5i12: [2] K.P25
  output port x5o13: K.P27
  guarded input port x5i14: K.P25
  sync input port x5i15: [2] K.P25
  output port x5o16: [3] K.P27
  import M.If38
}
}
module M {
dictionary struct S7 { f0: M.T4, f3: I16, f7: I8, f8: I8, f4: U8, f1: U16, f2: [2] U64, f6: F32, f5: I8 }
}
module K {
type T10 = U8
}
module K {
port P25(a0: S19)
}
module M {
instance i42: K.C41 base id 0x10000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
constant c21 = M.E5.K1
}
}
module M {
module N {
instance i43: M.C40 base id 0x20000
}
}
module M {
module N {
array A13 = [2] U8
}
}
module M {
dictionary array A3 = [M.N.c2] M.S1
}
module M {
deployment topology Top56 {
  instance M.N.i53
  instance M.N.i52
  instance M.N.i43
  instance M.i46
  instance M.N.i48
  instance M.i45
  instance M.i51
  instance M.N.i50
  instance M.i42
  instance M.i49
  instance i44
  instance M.i47
  telemetry packets PS0 {
    packet Pk0 group 1 {
      i44.ch7
      i44.ch1
      M.N.i53.ch6
      i44.ch13
      M.N.i43.ch7
      M.i45.ch16
      M.N.i48.ch6
      M.i49.ch4
      M.i45.ch9
      M.i51.ch13
      M.N.i48.ch4
      M.i45.ch13
      M.N.i53.ch7
      i44.ch5
      M.i46.ch4
      M.N.i50.ch9
      M.i47.ch2
      M.i49.ch7
      M.i47.ch0
      M.i45.ch15
    }
    packet Pk1 group 0 {
      M.i51.ch14
      M.N.i50.ch5
      M.i51.ch3
      M.i51.ch9
      M.N.i48.ch15
      M.i49.ch16
      M.i49.ch5
      M.N.i53.ch14
      M.N.i53.ch16
      M.N.i53.ch1
      i44.ch12
      i44.ch8
      M.i49.ch11
      i44.ch10
      i44.ch16
      M.i49.ch2
      M.N.i52.ch0
      M.i45.ch8
      M.i45.ch6
      M.i42.ch0
    }
    packet Pk2 id 4 group 2 {
      i44.ch2
      M.N.i48.ch7
      M.i45.ch0
      M.N.i50.ch15
      M.i49.ch0
      M.i49.ch6
      M.i49.ch9
      M.i45.ch7
      M.i49.ch13
      i44.ch4
      M.N.i43.ch14
      M.i49.ch10
      i44.ch15
      M.i45.ch14
      M.N.i48.ch10
      M.i42.ch4
      M.i45.ch3
      M.i47.ch4
      M.i47.ch1
    }
    packet Pk3 group 1 {
      M.i49.ch12
      M.i51.ch11
      M.N.i43.ch13
      M.i51.ch16
      M.N.i53.ch12
      i44.ch9
      M.i51.ch12
      M.N.i48.ch0
      M.N.i48.ch9
      M.i45.ch4
      M.N.i53.ch10
      M.N.i53.ch2
      M.N.i43.ch15
      M.N.i43.ch12
      M.N.i43.ch2
      M.N.i48.ch11
      M.i51.ch7
      M.i51.ch15
      i44.ch11
    }
    packet Pk4 group 0 {
      M.i51.ch0
      M.i51.ch8
      M.N.i52.ch4
      M.N.i43.ch3
      M.i49.ch3
      M.N.i43.ch6
      M.i45.ch10
      M.N.i50.ch11
      M.i45.ch2
      M.N.i48.ch2
      M.N.i43.ch9
      M.N.i52.ch1
      M.i42.ch3
      M.i51.ch6
      M.N.i43.ch0
      M.i47.ch3
      i44.ch14
      M.N.i53.ch4
      M.N.i48.ch5
    }
    packet Pk5 id 10 group 0 {
      M.i42.ch1
      M.N.i43.ch5
      M.N.i50.ch14
      i44.ch3
      M.i42.ch2
      M.N.i50.ch2
      M.N.i50.ch0
      M.N.i48.ch14
      M.i45.ch1
      M.N.i50.ch16
      M.N.i43.ch16
      i44.ch0
      M.N.i48.ch16
      M.N.i48.ch8
      M.N.i50.ch12
      M.N.i48.ch3
      M.N.i43.ch1
      M.i45.ch12
      M.N.i50.ch10
    }
    packet Pk6 group 3 {
      M.N.i43.ch11
      M.i45.ch5
      M.i51.ch1
      M.N.i43.ch8
      M.N.i52.ch3
      M.i49.ch15
      M.i46.ch2
      M.i49.ch14
      M.i51.ch2
      M.i46.ch0
      M.N.i53.ch15
      M.N.i53.ch9
      M.i51.ch4
      M.N.i53.ch3
      M.N.i52.ch2
      M.i51.ch10
      M.i46.ch3
      M.i49.ch1
      M.N.i50.ch4
    }
  } omit {
    M.N.i50.ch13
    M.N.i50.ch6
    M.N.i50.ch1
    M.N.i53.ch8
    M.i51.ch5
    M.N.i53.ch5
    M.N.i48.ch13
    M.N.i50.ch3
    M.N.i48.ch12
    M.i45.ch11
    M.N.i43.ch10
    M.N.i53.ch13
    M.i49.ch8
    i44.ch6
    M.N.i50.ch7
    M.N.i50.ch8
    M.N.i43.ch4
    M.N.i48.ch1
    M.N.i53.ch11
    M.N.i53.ch0
    M.i46.ch1
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      M.N.i53.ch15
      M.N.i48.ch8
      M.i42.ch2
      M.N.i43.ch13
      M.i51.ch11
      M.N.i53.ch6
      M.i51.ch3
      M.N.i50.ch0
    }
    packet Pk1 id 2 group 3 {
      M.N.i48.ch6
      M.N.i48.ch16
      M.N.i48.ch10
      M.i49.ch16
      i44.ch15
      M.N.i43.ch3
      M.N.i48.ch7
      M.i46.ch0
      i44.ch15
    }
    packet Pk2 group 0 {
      M.N.i50.ch10
      i44.ch2
      M.i45.ch3
      M.i49.ch6
      i44.ch9
      i44.ch14
      M.N.i53.ch3
      i44.ch16
    }
    packet Pk3 group 0 {
      M.N.i48.ch4
      M.i49.ch9
      M.N.i43.ch14
      M.i45.ch7
      M.i49.ch11
      M.i45.ch11
      M.i49.ch8
      M.N.i53.ch9
    }
    packet Pk4 group 3 {
      M.i45.ch13
      M.i45.ch4
      M.N.i43.ch12
      M.i42.ch4
      M.N.i53.ch8
      M.i49.ch5
      M.N.i50.ch14
      M.i49.ch15
    }
    packet Pk5 group 0 {
      M.N.i53.ch16
      M.N.i50.ch6
      M.N.i48.ch15
      M.i46.ch2
      M.i47.ch0
      M.i47.ch3
      M.N.i43.ch16
      M.N.i43.ch1
    }
    packet Pk6 id 12 group 3 {
      M.N.i53.ch13
      M.i51.ch14
      i44.ch11
      M.i42.ch0
      i44.ch4
      M.i51.ch12
      M.N.i52.ch0
      M.N.i48.ch12
    }
    packet Pk7 group 2 {
      M.i51.ch0
      M.i42.ch3
      M.i45.ch14
      M.N.i43.ch2
      M.i51.ch13
      M.i51.ch16
      M.i51.ch4
      M.i51.ch1
    }
    packet Pk8 id 16 group 1 {
      M.i45.ch16
      M.i51.ch7
      M.i45.ch10
      M.N.i48.ch0
      i44.ch6
      M.i49.ch13
      M.i51.ch5
      M.i47.ch4
    }
  } omit {
    M.N.i52.ch3
    M.N.i50.ch4
    M.N.i53.ch7
    i44.ch10
    M.N.i50.ch11
    M.N.i53.ch12
    M.N.i53.ch14
    M.i49.ch3
    M.N.i52.ch1
    M.N.i53.ch5
    i44.ch3
    i44.ch7
    M.N.i48.ch14
    M.N.i53.ch0
    M.N.i53.ch11
    i44.ch0
    M.N.i50.ch12
    M.i45.ch5
    M.i49.ch7
    M.i45.ch8
    M.N.i43.ch7
    i44.ch12
    M.i49.ch14
    M.N.i50.ch16
    M.i49.ch0
    M.N.i48.ch11
    M.i45.ch9
    M.N.i52.ch2
    M.i45.ch2
    M.N.i50.ch2
    M.N.i50.ch7
    M.N.i43.ch15
    M.N.i50.ch8
    M.i45.ch12
    M.N.i53.ch1
    M.i45.ch15
    M.N.i48.ch2
    M.i51.ch15
    M.N.i50.ch15
    M.N.i48.ch9
    M.i45.ch6
    M.i49.ch12
    M.i47.ch2
    M.N.i43.ch9
    i44.ch5
    M.N.i48.ch3
    M.N.i48.ch13
    i44.ch1
    M.i49.ch2
    M.N.i53.ch4
    M.i46.ch4
    M.i49.ch1
    i44.ch13
    M.N.i43.ch0
    M.N.i50.ch5
    M.N.i43.ch8
    M.N.i50.ch1
    M.i51.ch8
    M.N.i48.ch5
    M.N.i50.ch9
    M.N.i50.ch13
    M.N.i43.ch6
    M.N.i50.ch3
    M.i46.ch3
    M.i49.ch4
    M.i51.ch10
    M.N.i48.ch1
    M.i51.ch9
    M.i46.ch1
    M.N.i52.ch4
    M.i42.ch1
    M.N.i43.ch4
    M.i45.ch0
    M.i45.ch1
    M.i51.ch6
    M.i47.ch1
    M.N.i43.ch10
    M.N.i43.ch11
    M.i49.ch10
    M.N.i53.ch2
    M.N.i53.ch10
    M.N.i43.ch5
    i44.ch8
    M.i51.ch2
  }
}
}
