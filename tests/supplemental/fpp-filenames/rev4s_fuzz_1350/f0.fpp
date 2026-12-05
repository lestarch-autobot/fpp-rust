module K {
dictionary constant c1 = 5
}
module M {
struct S2 { f9: F64, f15: I16, f2: I16, f16: I16, f10: U32, f3: U32, f12: I32, f7: U32, f4: U32, f14: I8, f1: U64, f8: I8, f13: F32, f11: I16, f5: [2] F32, f6: I16, f0: bool }
}
dictionary enum E3: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
module M {
port P4(a0: E3, a1: M.S2, a2: M.S2)
}
module M {
port P5(a0: M.S2, ref a1: M.S2, a2: M.S2)
}
module M {
module N {
port P6(a0: U32)
}
}
module M {
module N {
state machine SM7 {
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
  signal s9
  signal s10
  signal s11
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  initial enter S0
  choice C0 { if g1 do { a0, a0 } enter C1 else do { a0, a0 } enter S11 }
  choice C1 { if g1 enter C2 else enter S13 }
  choice C2 { if g1 enter C3 else do { a0 } enter C4 }
  choice C3 { if g1 do { a0 } enter C4 else enter C4 }
  choice C4 { if g1 enter C5 else do { a0 } enter C5 }
  choice C5 { if g0 enter S0 else enter S15 }
  state S0 { on s15 do { a0 } enter S1 }
  state S1 { on s6 do { a0 } enter S2
    on s1 enter C2
    on s0 if g0 do { a0, a0 } enter C4
    initial enter Sub1
    state Sub1 }
  state S2 { on s14 do { a0 } enter S3
    on s2 do { a0 }
    on s13 enter S16
    on s4 do { a0 } enter S12
    initial enter Sub2
    state Sub2 }
  state S3 { on s3 do { a0, a0 } enter S4 }
  state S4 { on s3 enter S5
    on s12 enter S16
    on s15 enter S14
    on s0 enter C5 }
  state S5 { on s1 enter S6
    on s15 enter C0
    on s10 enter C5
    on s13 do { a0, a0 } enter S7
    on s3 enter C3
    on s5 if g0 enter C5 }
  state S6 { on s6 enter S7
    on s14 enter S8
    on s0 enter S11
    on s11 if g0 enter C0
    on s7 enter S8
    on s16 if g1 enter S0 }
  state S7 { on s1 enter S8 }
  state S8 { on s11 enter S9
    on s16 enter C5
    on s15 enter C5
    on s9 if g0 enter S7 }
  state S9 { on s0 enter S10
    on s1 if g0 enter S9
    on s9 do { a0, a0 } enter S12
    on s5 enter C4
    on s11 enter C4 }
  state S10 { on s16 enter S11
    on s3 enter S14
    initial enter Sub10
    state Sub10 }
  state S11 { on s5 enter S12 }
  state S12 { on s4 enter S13
    on s14 enter S14
    on s2 enter C1
    on s9 do { a0 } enter S12
    on s5 do { a0 }
    on s7 do { a0, a0 } enter C2 }
  state S13 { on s15 do { a0, a0 } enter S14 }
  state S14 { on s14 enter S15
    on s6 do { a0 }
    on s16 do { a0, a0 } enter S5
    initial enter Sub14
    state Sub14 }
  state S15 { on s16 enter S16
    on s9 enter C0 }
  state S16 { on s12 enter C0
    on s9 enter C0
    on s10 enter S13
    on s14 do { a0, a0 } enter C3
    on s8 enter S13 }
}
}
}
module M {
state machine AaSM8 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  initial do { a0 } enter S0
  choice C0 { if g0 do { a1 } enter C1 else enter S1 }
  choice C1 { if g0 enter S0 else enter S0 }
  state S0 { on s1 enter S1
    on s2 enter C1 }
  state S1 { on s1 enter C0
    on s0 enter C0
    on s2 enter S1
    on s3 do { a2, a0 } enter C1 }
}
}
module M {
module N {
state machine SM9 {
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
  initial enter S0
  state S0 { on s2 do { a0 } enter S1
    on s8 if g0 do { a0 } enter S2
    on s6 if g0 enter S0
    initial enter Sub0
    state Sub0 }
  state S1 { on s2 enter S2
    on s6 do { a0, a0 } enter S2 }
  state S2 { on s6 do { a0 }
    on s8 enter S1
    on s7 do { a0 } enter S2
    initial enter Sub2
    state Sub2 }
}
}
}
state machine SM10 {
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
  signal s9
  signal s10
  signal s11
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  initial enter S0
  choice C0 { if g1 do { a0, a0 } enter C1 else enter C3 }
  choice C1 { if g0 enter C2 else do { a1 } enter C2 }
  choice C2 { if g0 do { a1 } enter C3 else enter C3 }
  choice C3 { if g1 enter C4 else do { a1, a0 } enter C4 }
  choice C4 { if g0 do { a1 } enter S0 else do { a1, a0 } enter S2 }
  state S0 { on s8 enter S1
    initial enter Sub0
    state Sub0 }
  state S1 { on s7 enter S2
    on s14 enter C3
    initial enter Sub1
    state Sub1 }
  state S2 { on s15 enter C0 }
}
state machine SM11 {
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
  initial enter S0
  state S0 { on s0 enter S1
    on s2 if g1 enter S1
    on s1 enter S3
    on s4 enter S5
    on s3 enter S2 }
  state S1 { on s1 enter S2
    on s0 if g0 enter S0
    on s2 enter S6 }
  state S2 { on s3 enter S3
    on s1 do { a0 } enter S0
    initial enter Sub2
    state Sub2 }
  state S3 { on s0 enter S4
    on s2 if g1 enter S2
    on s3 do { a1 }
    on s4 do { a1 } }
  state S4 { on s4 enter S5 }
  state S5 { on s1 enter S6 }
  state S6 { on s0 enter S2
    on s2 enter S3
    on s1 if g0 enter S3 }
}
module M {
interface If12 {
  sync input port x0i0: [3] M.P5
  guarded input port x0i1: [2] M.P5
  output port x0o2: [3] M.N.P6
  guarded input port x0i3: [3] M.N.P6
  sync input port x0i4: [6] M.P4
}
}
module M {
interface If13 {
  output port x1o0: M.P5
  sync input port x1i1: M.P5
  sync input port x1i2: [2] M.P5
  output port x1o3: M.P4
  output port x1o4: [3] M.P4
  output port x1o5: [2] M.P5
  sync input port x1i6: [6] M.N.P6
  guarded input port x1i7: [2] M.N.P6
  output port x1o8: M.P4
  output port x1o9: [3] M.N.P6
  sync input port x1i10: M.N.P6
  output port x1o11: M.N.P6
  guarded input port x1i12: [3] M.P5
  sync input port x1i13: [3] M.N.P6
  guarded input port x1i14: [6] M.P4
  sync input port x1i15: [2] M.P5
  sync input port x1i16: [1] M.P5
  import M.If12
}
}
passive component C14 {
  telemetry port tlmOut
  command resp port cmdResponseOut
  param set port prmSetOut
  sync product recv port productRecvIn
  param get port prmGetOut
  time get port timeGetOut
  event port eventOut
  product request port productRequestOut
  product send port productSendOut
  command reg port cmdRegOut
  text event port textEventOut
  command recv port cmdIn
  product get port productGetOut
  output port po0: [2] M.N.P6
  output port po1: [2] M.N.P6
  output port po2: M.P4
  sync input port pi3: [6] M.P5
  output port po4: M.N.P6
  guarded input port pi5: M.P4
  output port po6: [3] M.N.P6
  output port po7: [6] M.P4
  guarded input port pi8: [2] M.N.P6
  output port po9: [1] M.P4
  output port po10: [2] M.P5
  output port po11: M.P5
  output port po12: [1] M.P4
  guarded input port pi13: [3] M.P5
  guarded input port pi14: [2] M.P5
  output port po15: [3] M.P5
  sync input port pi16: [1] M.P4
  output port po17: M.P4
  output port po18: [2] M.P4
  output port po19: [6] M.P4
  output port po20: [3] M.P4
  sync input port pi21: M.P5
  sync input port pi22: [3] M.P4
  output port po23: [2] M.N.P6
  output port po24: [2] M.P5
  output port po25: M.N.P6
  sync input port pi26: [3] M.N.P6
  guarded input port pi27: [1] M.P5
  sync input port pi28: [3] M.P4
  guarded input port pi29: [1] M.P4
  output port po30: [3] M.P5
  output port po31: [1] M.P5
  output port po32: [6] M.N.P6
  telemetry ch0: F64 id 0x0 update on change
  telemetry ch1: U32 id 0x3 update on change
  telemetry ch2: M.S2 update on change
  telemetry ch3: E3
  telemetry ch4: E3 id 0xC
  telemetry ch5: E3
  telemetry ch6: F32 id 0x12
  telemetry ch7: U64 update on change
  telemetry ch8: I32 id 0x18
  telemetry ch9: string
  telemetry ch10: E3 id 0x1E
  telemetry ch11: I64
  telemetry ch12: E3
  telemetry ch13: F32
  telemetry ch14: bool
  telemetry ch15: U64
  telemetry ch16: E3 update on change
  event ev0() severity activity high id 0x0 format "e"
  event ev1(a0: U8) severity diagnostic format "e {}"
  event ev2(a0: M.S2, a1: bool) severity diagnostic format "e {} {}"
  event ev3(a0: E3, a1: E3) severity activity high format "e {} {}"
  guarded command cmd0(a0: U8, a1: I64)
  sync command cmd1()
  guarded command cmd2(a0: U8)
  guarded command cmd3(a0: I8, a1: E3)
  guarded command cmd4(a0: E3)
  sync command cmd5(a0: I16, a1: string)
  sync command cmd6(a0: string, a1: M.S2)
  guarded command cmd7(a0: M.S2, a1: E3)
  sync command cmd8()
  param prm0: U64 default 1
  param prm1: U16 default 1 id 0x3
  param prm2: F32 default 1 id 0x6
  param prm3: U16 default 1
  product record rec0: U8 array id 0x0
  product record rec1: E3 id 0x3
  product record rec2: U64
  product record rec3: I16
  product record rec4: E3 id 0xC
  product record rec5: M.S2 id 0xF
  product record rec6: I16 id 0x12
  product record rec7: M.S2
  product record rec8: U64
  product record rec9: M.S2
  product record rec10: M.S2 array
  product record rec11: U8 id 0x21
  product record rec12: U32 array id 0x24
  product record rec13: M.S2 id 0x27
  product record rec14: U16 array
  product record rec15: E3
  product record rec16: M.S2 array id 0x30
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8
  product container cont9
  product container cont10
  product container cont11
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16 id 0x30
}
module M {
instance Aai15: C14 base id 0x10000
}
module M {
instance i16: C14 base id 0x20000
}
module M {
instance i17: C14 base id 0x30000
}
instance i18: C14 base id 0x40000
module M {
instance BBi19: C14 base id 0x50000
}
module M {
instance i20: C14 base id 0x60000
}
module M {
deployment topology Top21 {
  instance M.Aai15
  instance i18
  instance M.i16
  instance M.i20
  instance M.i17
  instance M.BBi19
  connections G0 {
    M.i16.po4 -> M.Aai15.pi26[0]
    M.i17.po31 -> M.i16.pi27
  }
  connections G1 {
    M.i17.po0 -> M.i17.pi26
    M.i16.po1[0] -> M.i16.pi8
    M.i16.po18[0] -> M.i17.pi28
  }
}
}
module M {
module N {
deployment topology Top22 {
  instance M.BBi19
  instance M.Aai15
  instance i18
  instance M.i17
  instance M.i20
  instance M.i16
  connections G0 {
    M.BBi19.po10 -> M.i20.pi27
    i18.po19 -> M.i16.pi16
    unmatched M.BBi19.po0[0] -> M.i20.pi8[0]
  }
  connections G1 {
    unmatched M.i17.po30 -> M.i16.pi3[1]
    M.i20.po12 -> M.i20.pi29
    unmatched M.i16.po19[0] -> M.BBi19.pi16
  }
  connections G2 {
    unmatched M.i16.po18 -> i18.pi16
    M.Aai15.po11 -> M.i20.pi3
    M.i17.po18[0] -> M.BBi19.pi22[0]
    M.i20.po19 -> M.BBi19.pi16[0]
    M.i17.po12 -> M.i20.pi28
    M.BBi19.po20[0] -> M.i20.pi29
    unmatched i18.po10 -> M.i17.pi21[0]
    unmatched M.i17.po31 -> M.i16.pi27
    unmatched i18.po1 -> M.BBi19.pi8
    unmatched i18.po17[0] -> M.BBi19.pi28
    unmatched M.Aai15.po18 -> M.i16.pi22
    unmatched i18.po31[0] -> M.i17.pi3
    unmatched M.Aai15.po20 -> M.i16.pi29
    unmatched i18.po18 -> M.i16.pi22
    M.i20.po30 -> M.BBi19.pi14
    unmatched M.BBi19.po20[1] -> M.i16.pi29
    M.i16.po15 -> M.i17.pi21[0]
  }
  connections G3 {
    unmatched M.i16.po17 -> M.i16.pi5[0]
    M.i17.po25 -> M.BBi19.pi26[2]
  }
  connections G4 {
    i18.po24 -> i18.pi21[0]
    unmatched M.Aai15.po9 -> M.i16.pi5[0]
    M.i20.po30 -> M.i20.pi13
    unmatched M.i20.po10 -> M.i20.pi27[0]
    M.i16.po19[1] -> i18.pi29
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i16.ch5
      M.i16.ch15
      M.i17.ch16
      M.i17.ch15
    }
    packet Pk1 group 1 {
      i18.ch16
      M.BBi19.ch13
      M.i16.ch4
    }
    packet Pk2 id 4 group 1 {
      i18.ch11
      M.i17.ch3
      i18.ch4
    }
    packet Pk3 id 6 group 1 {
      M.i17.ch11
      M.Aai15.ch2
      M.i20.ch12
    }
    packet Pk4 group 3 {
      M.BBi19.ch16
      M.i20.ch5
      M.i16.ch1
    }
    packet Pk5 id 10 group 3 {
      M.BBi19.ch6
      M.i16.ch8
      M.i17.ch0
    }
    packet Pk6 id 12 group 2 {
      i18.ch14
      i18.ch13
      M.BBi19.ch4
    }
    packet Pk7 group 0 {
      M.Aai15.ch10
      M.Aai15.ch4
      M.Aai15.ch11
    }
    packet Pk8 id 16 group 1 {
      M.BBi19.ch7
      M.i16.ch2
      i18.ch15
    }
    packet Pk9 id 18 group 0 {
      M.BBi19.ch15
      i18.ch10
      M.Aai15.ch14
    }
    packet Pk10 group 1 {
      i18.ch5
      M.BBi19.ch8
      M.i17.ch2
    }
    packet Pk11 group 2 {
      M.i17.ch12
      M.i16.ch6
      M.i16.ch7
    }
    packet Pk12 id 24 group 2 {
      M.i17.ch6
      i18.ch7
      M.BBi19.ch5
    }
    packet Pk13 group 0 {
      M.BBi19.ch0
      M.i20.ch0
      M.BBi19.ch12
      M.BBi19.ch0
    }
    packet Pk14 id 28 group 2 {
      i18.ch2
      M.i16.ch11
      i18.ch9
    }
    packet Pk15 id 30 group 0 {
      M.i20.ch9
      M.i16.ch12
      M.i16.ch16
    }
    packet Pk16 id 32 group 0 {
      M.Aai15.ch1
      M.i20.ch8
      M.i16.ch9
    }
    packet Pk17 group 3 {
      M.Aai15.ch3
      i18.ch1
      M.i16.ch10
    }
    packet Pk18 id 36 group 0 {
      M.i17.ch4
      M.i16.ch3
      i18.ch8
    }
    packet Pk19 id 38 group 2 {
      M.i20.ch2
      M.Aai15.ch16
      M.i20.ch7
    }
    packet Pk20 group 0 {
      M.Aai15.ch6
      M.i20.ch11
      M.i20.ch15
      M.i20.ch15
    }
    packet Pk21 group 0 {
      i18.ch6
      i18.ch3
      M.i17.ch5
    }
    packet Pk22 id 44 group 1 {
      M.i17.ch7
      M.Aai15.ch12
      M.i17.ch8
    }
    packet Pk23 group 2 {
      M.BBi19.ch11
      M.Aai15.ch13
      M.BBi19.ch9
    }
    packet Pk24 group 2 {
      M.i17.ch14
      M.Aai15.ch8
      M.i20.ch4
    }
    packet Pk25 group 0 {
      i18.ch12
      M.i20.ch3
      M.BBi19.ch3
    }
    packet Pk26 id 52 group 3 {
      M.BBi19.ch2
      M.i20.ch1
      M.i17.ch13
      M.i20.ch1
    }
    packet Pk27 group 1 {
      M.BBi19.ch10
      M.i17.ch9
      M.Aai15.ch7
    }
    packet Pk28 id 56 group 1 {
      M.Aai15.ch9
      M.BBi19.ch14
      M.Aai15.ch15
    }
    packet Pk29 group 3 {
      M.i20.ch10
      M.Aai15.ch0
      M.i16.ch13
    }
    packet Pk30 group 1 {
      M.i20.ch6
      M.i16.ch0
      M.Aai15.ch5
    }
    packet Pk31 group 2 {
      i18.ch0
      M.i17.ch1
      M.i17.ch10
    }
    packet Pk32 id 64 group 3 {
      M.i16.ch14
      M.i20.ch13
      M.i20.ch14
    }
  } omit {
    M.BBi19.ch1
    M.i20.ch16
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      M.i16.ch11
      M.i20.ch16
      M.i16.ch0
      i18.ch8
      M.i16.ch4
      M.i17.ch7
      M.i20.ch15
      M.BBi19.ch14
      M.Aai15.ch14
      M.i17.ch1
      M.i20.ch2
    }
    packet Pk1 id 2 group 1 {
      M.Aai15.ch0
      M.BBi19.ch1
      M.i17.ch4
      M.BBi19.ch11
      M.i20.ch0
      M.Aai15.ch8
      i18.ch0
      i18.ch14
      M.i17.ch0
      i18.ch16
      M.i20.ch1
    }
    packet Pk2 group 0 {
      M.Aai15.ch5
      M.Aai15.ch4
      M.BBi19.ch15
      M.i16.ch7
      M.i17.ch16
      M.i16.ch1
      i18.ch5
      i18.ch10
      M.i20.ch4
      M.i20.ch6
    }
    packet Pk3 group 3 {
      M.i20.ch13
      M.BBi19.ch3
      M.Aai15.ch9
      M.Aai15.ch1
      M.i17.ch11
      M.i17.ch3
      M.i16.ch15
      M.i16.ch12
      M.Aai15.ch11
      M.BBi19.ch12
    }
    packet Pk4 id 8 group 2 {
      M.i16.ch2
      M.BBi19.ch10
      M.BBi19.ch16
      M.Aai15.ch3
      M.i17.ch9
      M.BBi19.ch6
      M.i17.ch8
      i18.ch3
      M.BBi19.ch7
      M.Aai15.ch6
      M.BBi19.ch7
    }
    packet Pk5 id 10 group 2 {
      M.i16.ch10
      M.Aai15.ch13
      M.BBi19.ch2
      M.i16.ch9
      M.Aai15.ch7
      M.BBi19.ch4
      i18.ch13
      M.i17.ch15
      M.i17.ch6
      i18.ch11
    }
    packet Pk6 id 12 group 1 {
      M.BBi19.ch8
      M.i16.ch5
      M.i20.ch11
      M.BBi19.ch5
      M.Aai15.ch2
      i18.ch12
      M.i20.ch12
      i18.ch9
      M.i16.ch13
      M.i16.ch14
    }
  } omit {
    M.i20.ch9
    M.i17.ch13
    i18.ch4
    M.Aai15.ch15
    M.i20.ch8
    M.i17.ch2
    M.BBi19.ch0
    M.i16.ch3
    M.i20.ch3
    i18.ch1
    M.i17.ch10
    M.BBi19.ch9
    i18.ch2
    i18.ch15
    i18.ch7
    M.i17.ch14
    M.i16.ch8
    M.Aai15.ch10
    M.Aai15.ch12
    M.i17.ch5
    M.i17.ch12
    M.i20.ch10
    M.i20.ch7
    M.i20.ch14
    M.i16.ch16
    M.i16.ch6
    M.Aai15.ch16
    M.BBi19.ch13
    i18.ch6
    M.i20.ch5
  }
}
}
}
module M {
deployment topology Top23 {
  instance M.i17
  instance M.i20
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  event connections instance Fx.evLog
  telemetry connections instance Fx.tlmDb
  param connections instance Fx.prmDb { M.i20, M.i17 }
  time connections instance Fx.timeSrc { M.i17 }
  connections G0 {
    M.i20.po2 -> M.i17.pi29[0]
    M.i20.po24[0] -> M.i20.pi14
    M.i20.po6 -> M.i17.pi8
    M.i17.po4 -> M.i20.pi26[2]
    M.i17.po1 -> M.i17.pi26[2]
    M.i20.po18 -> M.i20.pi16
    M.i17.po17 -> M.i20.pi22
    M.i17.po2 -> M.i20.pi28
    M.i20.po30[0] -> M.i20.pi21[0]
    M.i17.po30 -> M.i20.pi14
    M.i17.po12 -> M.i17.pi22[1]
    M.i17.po6 -> M.i17.pi26[0]
    M.i17.po31 -> M.i20.pi14
    M.i20.po4[0] -> M.i20.pi26[0]
    M.i20.po19[0] -> M.i20.pi16
    M.i17.po6 -> M.i17.pi8[0]
    M.i17.po20 -> M.i20.pi22[0]
  }
  connections G1 {
    M.i20.po23 -> M.i20.pi8
    M.i17.po20 -> M.i17.pi22
    M.i20.po12[0] -> M.i20.pi22
    M.i17.po32 -> M.i17.pi8
    M.i17.po23[0] -> M.i20.pi8
    M.i17.po0[0] -> M.i17.pi26
    M.i20.po25[0] -> M.i17.pi26
    M.i20.po32[0] -> M.i17.pi26[1]
    M.i20.po32[1] -> M.i20.pi26[2]
    M.i17.po20[2] -> M.i17.pi22[1]
    M.i17.po6 -> M.i20.pi8
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.i20.ch16
    }
    packet Pk1 id 2 group 3 {
      M.i20.ch15
      M.i20.ch15
    }
    packet Pk2 group 0 {
      M.i17.ch15
    }
    packet Pk3 id 6 group 3 {
      M.i20.ch2
    }
    packet Pk4 id 8 group 3 {
      M.i20.ch8
    }
    packet Pk5 id 10 group 3 {
      M.i17.ch14
    }
    packet Pk6 group 0 {
      M.i20.ch12
    }
    packet Pk7 id 14 group 2 {
      M.i17.ch3
    }
    packet Pk8 group 0 {
      M.i20.ch0
    }
    packet Pk9 group 1 {
      M.i17.ch9
      M.i17.ch9
    }
    packet Pk10 id 20 group 3 {
      
    }
    packet Pk11 id 22 group 0 {
      
    }
    packet Pk12 group 2 {
      
    }
    packet Pk13 group 2 {
      
    }
    packet Pk14 id 28 group 3 {
      
    }
    packet Pk15 group 2 {
      
    }
    packet Pk16 group 3 {
      M.i20.ch15
    }
  } omit {
    M.i17.ch5
    M.i17.ch7
    M.i20.ch4
    M.i17.ch12
    M.i20.ch3
    M.i17.ch2
    M.i17.ch13
    M.i20.ch11
    M.i20.ch13
    M.i20.ch10
    M.i20.ch6
    M.i17.ch10
    M.i20.ch14
    M.i20.ch1
    M.i17.ch1
    M.i17.ch11
    M.i17.ch8
    M.i17.ch4
    M.i20.ch9
    M.i17.ch16
    M.i17.ch6
    M.i20.ch5
    M.i20.ch7
    M.i17.ch0
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      M.i17.ch6
      M.i17.ch1
      M.i17.ch3
      M.i17.ch8
    }
    packet Pk1 id 2 group 1 {
      M.i20.ch2
      M.i20.ch6
      M.i17.ch0
    }
    packet Pk2 group 0 {
      M.i17.ch4
      M.i20.ch7
      M.i17.ch11
    }
    packet Pk3 id 6 group 0 {
      M.i17.ch7
      M.i20.ch0
      M.i20.ch14
    }
    packet Pk4 id 8 group 2 {
      M.i20.ch9
      M.i20.ch15
      M.i17.ch2
    }
  } omit {
    M.i20.ch10
    M.i17.ch10
    M.i17.ch12
    M.i17.ch13
    M.i20.ch1
    M.i17.ch15
    M.i20.ch8
    M.i17.ch14
    M.i20.ch12
    M.i20.ch4
    M.i17.ch16
    M.i20.ch16
    M.i20.ch5
    M.i20.ch3
    M.i17.ch9
    M.i20.ch11
    M.i17.ch5
    M.i20.ch13
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 3 {
      M.i20.ch13
      M.i20.ch11
      M.i20.ch12
    }
    packet Pk1 group 2 {
      M.i20.ch6
      M.i20.ch16
    }
    packet Pk2 id 4 group 3 {
      M.i17.ch10
      M.i17.ch4
    }
    packet Pk3 group 2 {
      M.i17.ch12
      M.i20.ch5
    }
    packet Pk4 id 8 group 2 {
      M.i20.ch0
      M.i20.ch1
    }
  } omit {
    M.i17.ch7
    M.i17.ch11
    M.i17.ch8
    M.i20.ch14
    M.i17.ch9
    M.i17.ch0
    M.i20.ch2
    M.i17.ch16
    M.i20.ch8
    M.i17.ch6
    M.i17.ch1
    M.i17.ch3
    M.i17.ch15
    M.i17.ch2
    M.i17.ch5
    M.i20.ch15
    M.i20.ch4
    M.i17.ch14
    M.i20.ch3
    M.i20.ch10
    M.i20.ch7
    M.i20.ch9
    M.i17.ch13
  }
  telemetry packets PS3 {
    packet Pk0 group 1 {
      M.i20.ch2
    }
    packet Pk1 id 2 group 3 {
      M.i20.ch4
    }
    packet Pk2 group 3 {
      M.i20.ch14
    }
    packet Pk3 group 2 {
      M.i20.ch11
    }
    packet Pk4 id 8 group 3 {
      M.i17.ch7
    }
    packet Pk5 group 3 {
      M.i20.ch13
    }
    packet Pk6 group 2 {
      M.i17.ch13
    }
    packet Pk7 id 14 group 1 {
      M.i17.ch14
    }
    packet Pk8 group 2 {
      M.i17.ch15
      M.i17.ch15
    }
    packet Pk9 group 2 {
      M.i17.ch16
    }
    packet Pk10 id 20 group 2 {
      M.i20.ch0
    }
    packet Pk11 group 0 {
      M.i17.ch4
    }
    packet Pk12 group 2 {
      M.i20.ch16
      M.i20.ch16
    }
    packet Pk13 id 26 group 1 {
      M.i17.ch1
      M.i17.ch1
    }
    packet Pk14 id 28 group 0 {
      M.i20.ch6
    }
    packet Pk15 id 30 group 0 {
      
    }
    packet Pk16 group 1 {
      
    }
  } omit {
    M.i20.ch3
    M.i17.ch5
    M.i17.ch12
    M.i20.ch10
    M.i17.ch8
    M.i20.ch9
    M.i17.ch0
    M.i20.ch12
    M.i20.ch8
    M.i20.ch7
    M.i17.ch2
    M.i20.ch5
    M.i17.ch6
    M.i20.ch15
    M.i17.ch10
    M.i17.ch11
    M.i17.ch3
    M.i17.ch9
    M.i20.ch1
  }
  telemetry packets PS4 {
    packet Pk0 group 1 {
      M.i17.ch4
    }
    packet Pk1 id 2 group 0 {
      M.i20.ch14
    }
    packet Pk2 id 4 group 2 {
      M.i20.ch2
    }
    packet Pk3 group 0 {
      M.i17.ch1
    }
    packet Pk4 group 3 {
      M.i20.ch6
    }
    packet Pk5 group 2 {
      M.i20.ch13
    }
    packet Pk6 group 2 {
      M.i17.ch2
    }
    packet Pk7 group 0 {
      M.i17.ch6
    }
    packet Pk8 id 16 group 1 {
      M.i20.ch10
    }
    packet Pk9 group 1 {
      M.i20.ch3
    }
    packet Pk10 id 20 group 1 {
      M.i17.ch10
    }
    packet Pk11 id 22 group 1 {
      M.i20.ch8
    }
    packet Pk12 id 24 group 0 {
      M.i17.ch9
    }
    packet Pk13 id 26 group 3 {
      M.i20.ch7
    }
    packet Pk14 id 28 group 0 {
      M.i17.ch14
    }
    packet Pk15 id 30 group 3 {
      M.i17.ch11
    }
    packet Pk16 group 3 {
      M.i17.ch0
    }
    packet Pk17 id 34 group 3 {
      M.i20.ch11
    }
    packet Pk18 group 2 {
      M.i20.ch15
    }
    packet Pk19 id 38 group 3 {
      M.i20.ch9
    }
    packet Pk20 group 1 {
      M.i17.ch13
    }
    packet Pk21 group 2 {
      M.i17.ch3
    }
    packet Pk22 id 44 group 2 {
      M.i17.ch12
    }
    packet Pk23 group 3 {
      M.i20.ch4
    }
    packet Pk24 group 2 {
      M.i20.ch12
    }
    packet Pk25 group 2 {
      M.i17.ch7
      M.i17.ch7
    }
    packet Pk26 id 52 group 0 {
      
    }
    packet Pk27 id 54 group 3 {
      
    }
    packet Pk28 group 2 {
      
    }
    packet Pk29 id 58 group 1 {
      
    }
    packet Pk30 id 60 group 0 {
      
    }
    packet Pk31 id 62 group 0 {
      
    }
    packet Pk32 group 2 {
      
    }
  } omit {
    M.i20.ch0
    M.i20.ch5
    M.i17.ch8
    M.i17.ch5
    M.i20.ch16
    M.i20.ch1
    M.i17.ch15
    M.i17.ch16
  }
}
}
module M {
topology Top24 {
  instance M.i20
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  event connections instance Fx.evLog
  connections G0 {
    M.i20.po23 -> M.i20.pi26[2]
    M.i20.po31[0] -> M.i20.pi13
    M.i20.po24[0] -> M.i20.pi13
    M.i20.po23 -> M.i20.pi8
    M.i20.po20 -> M.i20.pi22[1]
  }
}
}
deployment topology Top25 {
  instance M.i20
  instance M.BBi19
  import M.Top24
  instance M.i17
  instance i18
  instance M.Aai15
  instance M.i16
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb { M.BBi19, M.i16, i18, M.Aai15, M.i20 }
  telemetry connections instance Fx.tlmDb
  text event connections instance Fx.txtLog
  connections G0 {
    M.i20.po2 -> M.Aai15.pi29
    M.i20.po30 -> M.BBi19.pi27[0]
    M.i16.po25[0] -> M.i16.pi8[0]
    M.i17.po4[0] -> i18.pi26
    M.BBi19.po23 -> M.i17.pi8[1]
    M.i17.po25 -> M.i20.pi26
    M.i17.po10 -> M.i17.pi27
    M.i20.po30 -> i18.pi3[3]
    M.BBi19.po11[0] -> M.i20.pi14
    M.i20.po11 -> M.i16.pi13[1]
    M.i17.po9 -> M.i17.pi16[0]
    M.BBi19.po19 -> M.Aai15.pi28
    i18.po30[0] -> M.i16.pi27[0]
    M.i20.po25[0] -> M.Aai15.pi8[1]
    M.Aai15.po20 -> M.BBi19.pi16[0]
    M.i20.po24[0] -> M.Aai15.pi3[0]
    M.i17.po19 -> M.i20.pi22
  }
  connections G1 {
    M.Aai15.po25 -> M.i20.pi26
    M.i17.po1[0] -> M.i16.pi26
    M.Aai15.po12[0] -> M.Aai15.pi16
    M.Aai15.po0 -> M.BBi19.pi26[2]
    M.BBi19.po23 -> M.i17.pi8
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      i18.ch4
      i18.ch15
      M.i16.ch14
    }
    packet Pk1 id 2 group 1 {
      i18.ch13
      M.Aai15.ch1
      M.BBi19.ch10
    }
    packet Pk2 id 4 group 3 {
      M.Aai15.ch11
      M.i16.ch16
    }
    packet Pk3 id 6 group 3 {
      M.Aai15.ch16
      i18.ch2
    }
    packet Pk4 id 8 group 0 {
      M.BBi19.ch3
      i18.ch16
    }
    packet Pk5 id 10 group 1 {
      M.i17.ch4
      M.i20.ch3
    }
    packet Pk6 group 1 {
      M.BBi19.ch8
      i18.ch1
    }
    packet Pk7 group 0 {
      i18.ch12
      i18.ch5
    }
    packet Pk8 group 0 {
      M.i16.ch9
      M.i17.ch5
    }
    packet Pk9 group 1 {
      M.i20.ch15
      M.i16.ch8
    }
    packet Pk10 id 20 group 1 {
      M.i16.ch5
      M.i17.ch6
    }
    packet Pk11 group 1 {
      M.i17.ch13
      M.i20.ch16
    }
    packet Pk12 group 0 {
      M.i20.ch4
      M.i17.ch1
    }
    packet Pk13 id 26 group 0 {
      M.i17.ch16
      M.Aai15.ch5
    }
    packet Pk14 id 28 group 0 {
      M.BBi19.ch2
      M.i17.ch7
    }
    packet Pk15 id 30 group 3 {
      M.i20.ch8
      M.BBi19.ch1
    }
    packet Pk16 id 32 group 2 {
      M.i17.ch3
      M.BBi19.ch0
    }
  } omit {
    M.i20.ch9
    M.Aai15.ch10
    M.i16.ch2
    M.BBi19.ch6
    M.i16.ch11
    M.Aai15.ch3
    M.i20.ch1
    M.i20.ch14
    M.i20.ch6
    M.i20.ch2
    M.Aai15.ch4
    M.i17.ch14
    M.BBi19.ch11
    M.Aai15.ch7
    M.i16.ch4
    M.i17.ch11
    M.i20.ch12
    i18.ch7
    M.i20.ch0
    M.i16.ch15
    i18.ch8
    i18.ch14
    M.Aai15.ch9
    M.Aai15.ch15
    M.i16.ch1
    M.i16.ch7
    M.i17.ch8
    M.i20.ch11
    M.BBi19.ch9
    M.BBi19.ch16
    i18.ch10
    M.BBi19.ch4
    M.BBi19.ch13
    i18.ch9
    M.i17.ch10
    M.i20.ch10
    M.Aai15.ch2
    M.i20.ch5
    M.BBi19.ch7
    M.i20.ch7
    M.BBi19.ch14
    M.i20.ch13
    i18.ch0
    M.i16.ch3
    M.Aai15.ch8
    M.i17.ch12
    M.i17.ch0
    i18.ch3
    M.Aai15.ch14
    M.Aai15.ch0
    M.BBi19.ch12
    M.i16.ch12
    M.BBi19.ch5
    M.Aai15.ch6
    M.i16.ch10
    M.i16.ch6
    M.i17.ch9
    i18.ch11
    i18.ch6
    M.Aai15.ch12
    M.Aai15.ch13
    M.i16.ch13
    M.i17.ch2
    M.i17.ch15
    M.i16.ch0
  }
}
module M {
deployment topology Top26 {
  import M.Top24
  instance M.Aai15
  instance M.i20
  connections G0 {
    M.Aai15.po4 -> M.Aai15.pi8[1]
  }
  connections G1 {
    M.Aai15.po2[0] -> M.i20.pi29[0]
    M.i20.po2 -> M.Aai15.pi28[1]
    M.i20.po20 -> M.i20.pi5
    M.i20.po9 -> M.i20.pi29[0]
    M.i20.po23 -> M.Aai15.pi26
    M.i20.po18[0] -> M.i20.pi22[0]
    M.Aai15.po11 -> M.Aai15.pi21
    M.Aai15.po7 -> M.i20.pi22
    M.Aai15.po25 -> M.Aai15.pi8[1]
    M.i20.po11 -> M.Aai15.pi3
    M.Aai15.po19[0] -> M.i20.pi16
    M.Aai15.po18 -> M.Aai15.pi28
    M.i20.po30 -> M.Aai15.pi21
    M.Aai15.po19 -> M.Aai15.pi16[0]
    M.Aai15.po31 -> M.i20.pi27[0]
    M.i20.po4 -> M.Aai15.pi8
    M.i20.po1[0] -> M.Aai15.pi26[0]
  }
  connections G2 {
    M.Aai15.po6[0] -> M.Aai15.pi8
    M.i20.po19[0] -> M.Aai15.pi29[0]
    M.Aai15.po32 -> M.i20.pi26
    M.Aai15.po24[0] -> M.i20.pi3
    M.Aai15.po20 -> M.i20.pi5[0]
    M.Aai15.po15[0] -> M.Aai15.pi14
    M.Aai15.po30[0] -> M.Aai15.pi3[4]
    M.Aai15.po7[1] -> M.Aai15.pi28
    M.Aai15.po19 -> M.Aai15.pi22
    M.i20.po6 -> M.i20.pi26
    M.i20.po19 -> M.i20.pi28[1]
    M.i20.po7 -> M.Aai15.pi22
  }
  connections G3 {
    M.Aai15.po0[0] -> M.Aai15.pi8
    M.Aai15.po15 -> M.i20.pi14
    M.i20.po0 -> M.i20.pi26
    M.i20.po24 -> M.i20.pi21
    M.i20.po23 -> M.Aai15.pi8
    M.i20.po20 -> M.Aai15.pi29
    M.i20.po24[1] -> M.Aai15.pi3[2]
    M.i20.po32[0] -> M.i20.pi8[1]
    M.Aai15.po30[1] -> M.i20.pi21[0]
    M.i20.po25 -> M.i20.pi26
    M.Aai15.po23 -> M.Aai15.pi8[0]
    M.i20.po10 -> M.i20.pi27[0]
    M.Aai15.po32 -> M.Aai15.pi8[1]
    M.Aai15.po0 -> M.i20.pi26[1]
  }
  connections G4 {
    M.i20.po6 -> M.i20.pi8[0]
    M.i20.po1[1] -> M.Aai15.pi8
    M.Aai15.po7[2] -> M.i20.pi22
    M.Aai15.po12[0] -> M.Aai15.pi28[2]
    M.Aai15.po6 -> M.Aai15.pi8[1]
    M.i20.po19[2] -> M.Aai15.pi22
    M.Aai15.po1 -> M.Aai15.pi8
    M.i20.po31 -> M.i20.pi3
    M.i20.po6 -> M.i20.pi26
    M.i20.po32 -> M.Aai15.pi26
  }
  connections G5 {
    M.Aai15.po18[1] -> M.Aai15.pi22[2]
    M.i20.po0[1] -> M.i20.pi26[0]
    M.i20.po19 -> M.i20.pi5[0]
    M.Aai15.po9[0] -> M.i20.pi29[0]
    M.i20.po17 -> M.Aai15.pi5[0]
    M.i20.po30[1] -> M.i20.pi13[0]
    M.i20.po12[0] -> M.Aai15.pi5[0]
    M.i20.po18 -> M.Aai15.pi22[1]
    M.Aai15.po23[1] -> M.Aai15.pi8[1]
    M.Aai15.po19 -> M.Aai15.pi29[0]
    M.Aai15.po7 -> M.i20.pi5
    M.i20.po19 -> M.i20.pi28
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.i20.ch14
      M.Aai15.ch16
    }
    packet Pk1 id 2 group 3 {
      M.Aai15.ch11
      M.Aai15.ch7
    }
    packet Pk2 id 4 group 3 {
      M.Aai15.ch10
      M.i20.ch9
    }
    packet Pk3 group 3 {
      M.i20.ch2
      M.i20.ch12
    }
    packet Pk4 id 8 group 1 {
      M.Aai15.ch3
      M.i20.ch16
    }
    packet Pk5 id 10 group 2 {
      M.Aai15.ch15
      M.Aai15.ch5
    }
    packet Pk6 id 12 group 1 {
      M.i20.ch10
      M.i20.ch15
    }
    packet Pk7 id 14 group 3 {
      M.Aai15.ch2
      M.i20.ch7
    }
    packet Pk8 group 2 {
      M.Aai15.ch9
      M.Aai15.ch8
    }
    packet Pk9 group 1 {
      M.i20.ch0
      M.i20.ch3
    }
    packet Pk10 id 20 group 1 {
      M.Aai15.ch12
      M.i20.ch6
    }
    packet Pk11 group 2 {
      M.Aai15.ch13
      M.Aai15.ch6
      M.Aai15.ch13
    }
    packet Pk12 group 1 {
      M.i20.ch5
    }
    packet Pk13 group 3 {
      M.i20.ch8
    }
    packet Pk14 id 28 group 2 {
      M.i20.ch1
    }
    packet Pk15 group 1 {
      M.Aai15.ch4
    }
    packet Pk16 id 32 group 0 {
      M.Aai15.ch0
    }
  } omit {
    M.Aai15.ch1
    M.i20.ch4
    M.Aai15.ch14
    M.i20.ch13
    M.i20.ch11
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      M.i20.ch8
    }
    packet Pk1 id 2 group 2 {
      M.i20.ch11
    }
    packet Pk2 id 4 group 2 {
      M.i20.ch7
      M.i20.ch7
    }
    packet Pk3 group 3 {
      M.i20.ch3
    }
    packet Pk4 group 1 {
      M.i20.ch11
    }
    packet Pk5 group 2 {
      
    }
    packet Pk6 id 12 group 1 {
      
    }
    packet Pk7 group 3 {
      
    }
    packet Pk8 id 16 group 3 {
      
    }
    packet Pk9 id 18 group 2 {
      
    }
    packet Pk10 group 3 {
      
    }
    packet Pk11 group 0 {
      
    }
    packet Pk12 group 3 {
      
    }
    packet Pk13 group 0 {
      
    }
    packet Pk14 group 1 {
      
    }
    packet Pk15 id 30 group 2 {
      
    }
    packet Pk16 id 32 group 2 {
      
    }
  } omit {
    M.Aai15.ch7
    M.i20.ch4
    M.i20.ch6
    M.Aai15.ch1
    M.i20.ch1
    M.i20.ch0
    M.Aai15.ch4
    M.Aai15.ch2
    M.i20.ch9
    M.i20.ch15
    M.Aai15.ch13
    M.i20.ch10
    M.Aai15.ch11
    M.i20.ch12
    M.Aai15.ch12
    M.Aai15.ch3
    M.Aai15.ch5
    M.Aai15.ch10
    M.i20.ch13
    M.Aai15.ch0
    M.Aai15.ch6
    M.i20.ch5
    M.Aai15.ch14
    M.Aai15.ch16
    M.Aai15.ch15
    M.i20.ch16
    M.Aai15.ch9
    M.Aai15.ch8
    M.i20.ch14
    M.i20.ch2
  }
}
}
module M {
deployment topology BBTop27 {
  import M.Top24
  instance M.BBi19
  instance i18
  instance M.i20
  instance M.i17
  instance M.i16
  instance M.Aai15
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    M.i20.po11 -> i18.pi14[1]
    M.Aai15.po30[0] -> M.i17.pi3
    M.Aai15.po25[0] -> M.i16.pi26[2]
  }
  connections G1 {
    M.i17.po4 -> M.i17.pi26
    M.i16.po15[0] -> M.i20.pi21
    M.i16.po6 -> M.Aai15.pi26
    M.i16.po12[0] -> M.i17.pi22
    M.i17.po24[0] -> i18.pi13
    M.Aai15.po32[0] -> M.i16.pi8[1]
    M.i20.po7 -> i18.pi28
    M.BBi19.po19[0] -> M.i16.pi22
    M.BBi19.po17 -> M.i16.pi16[0]
    i18.po2[0] -> M.i20.pi28
    i18.po18[0] -> M.i17.pi29[0]
    M.i17.po18[0] -> M.i17.pi16
    M.i16.po32 -> M.Aai15.pi8
    M.BBi19.po19 -> M.i20.pi29
    M.i20.po1 -> M.i16.pi26[2]
    M.Aai15.po18 -> i18.pi22
    M.i20.po23[0] -> M.Aai15.pi26[2]
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.BBi19.ch1
      M.i17.ch3
      M.BBi19.ch14
      M.i17.ch1
      M.i17.ch9
      i18.ch9
      i18.ch2
      i18.ch1
    }
    packet Pk1 group 3 {
      M.i20.ch3
      i18.ch7
      M.i17.ch14
      M.Aai15.ch13
      M.i16.ch0
      i18.ch4
      M.i17.ch7
    }
    packet Pk2 group 0 {
      M.BBi19.ch0
      M.i16.ch7
      M.i20.ch7
      M.Aai15.ch5
      M.BBi19.ch4
      i18.ch10
      M.i16.ch8
    }
    packet Pk3 group 1 {
      M.Aai15.ch16
      M.BBi19.ch8
      M.Aai15.ch2
      M.i16.ch14
      M.i16.ch9
      M.i16.ch5
      M.BBi19.ch3
    }
    packet Pk4 group 2 {
      i18.ch8
      M.i17.ch10
      i18.ch11
      M.BBi19.ch6
      M.i20.ch4
      M.i20.ch10
      M.i20.ch9
    }
  } omit {
    M.Aai15.ch3
    M.Aai15.ch9
    M.i16.ch6
    M.Aai15.ch15
    M.i17.ch2
    M.i17.ch15
    i18.ch3
    M.Aai15.ch12
    M.Aai15.ch11
    M.i20.ch6
    i18.ch6
    i18.ch16
    M.Aai15.ch0
    M.i20.ch14
    M.BBi19.ch16
    M.Aai15.ch10
    M.i17.ch13
    M.i20.ch0
    M.i20.ch13
    i18.ch12
    M.BBi19.ch7
    M.Aai15.ch14
    M.BBi19.ch13
    M.i16.ch2
    M.i17.ch4
    M.i20.ch15
    i18.ch0
    M.Aai15.ch1
    M.BBi19.ch11
    M.BBi19.ch2
    M.i16.ch16
    M.i16.ch12
    i18.ch13
    M.i16.ch10
    M.BBi19.ch10
    M.Aai15.ch8
    M.Aai15.ch4
    M.BBi19.ch12
    M.i20.ch12
    M.i17.ch11
    M.i17.ch16
    M.i20.ch8
    M.i17.ch0
    M.i16.ch11
    M.i20.ch11
    M.i16.ch4
    M.i16.ch3
    M.BBi19.ch15
    M.BBi19.ch5
    M.BBi19.ch9
    M.i20.ch2
    M.i16.ch13
    M.Aai15.ch6
    M.i20.ch5
    M.i16.ch1
    M.i17.ch12
    M.Aai15.ch7
    M.i17.ch6
    M.i20.ch16
    i18.ch14
    M.i17.ch5
    M.i16.ch15
    i18.ch15
    M.i17.ch8
    i18.ch5
    M.i20.ch1
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      M.BBi19.ch2
    }
    packet Pk1 group 1 {
      i18.ch9
    }
    packet Pk2 group 3 {
      M.i16.ch2
      M.i16.ch2
    }
    packet Pk3 group 2 {
      i18.ch16
    }
    packet Pk4 id 8 group 2 {
      M.i16.ch8
    }
    packet Pk5 group 3 {
      M.i16.ch3
    }
    packet Pk6 group 0 {
      M.i17.ch15
    }
    packet Pk7 group 0 {
      i18.ch4
    }
    packet Pk8 group 1 {
      M.i17.ch13
    }
    packet Pk9 group 3 {
      M.Aai15.ch7
    }
    packet Pk10 id 20 group 0 {
      M.i17.ch10
    }
    packet Pk11 group 1 {
      M.Aai15.ch1
      M.Aai15.ch1
    }
  } omit {
    i18.ch8
    M.i17.ch6
    M.i20.ch1
    M.BBi19.ch11
    i18.ch14
    M.BBi19.ch7
    M.BBi19.ch1
    M.BBi19.ch9
    i18.ch1
    M.i20.ch11
    M.BBi19.ch8
    M.Aai15.ch4
    M.i16.ch16
    M.i16.ch12
    M.i17.ch14
    M.BBi19.ch3
    i18.ch6
    M.BBi19.ch12
    M.i20.ch2
    M.i17.ch16
    M.i16.ch4
    M.BBi19.ch13
    M.BBi19.ch4
    M.i16.ch14
    M.BBi19.ch16
    M.i20.ch12
    M.i16.ch7
    M.Aai15.ch3
    M.Aai15.ch2
    M.i20.ch15
    i18.ch2
    M.Aai15.ch15
    M.BBi19.ch0
    M.Aai15.ch16
    M.i20.ch4
    M.i17.ch7
    i18.ch5
    i18.ch0
    M.i20.ch14
    M.i20.ch9
    M.BBi19.ch5
    M.i17.ch12
    M.i16.ch11
    M.i17.ch2
    M.i17.ch11
    M.i17.ch4
    M.i17.ch8
    M.Aai15.ch12
    M.i20.ch8
    M.i20.ch6
    M.i16.ch6
    M.i20.ch0
    M.i20.ch3
    i18.ch13
    i18.ch15
    M.i17.ch3
    M.i17.ch1
    i18.ch11
    M.i17.ch0
    M.i16.ch13
    M.BBi19.ch6
    M.i16.ch10
    i18.ch3
    M.Aai15.ch0
    M.i16.ch15
    M.BBi19.ch14
    i18.ch7
    M.i20.ch10
    M.Aai15.ch8
    M.i16.ch5
    M.Aai15.ch14
    M.Aai15.ch11
    M.i20.ch16
    M.i20.ch13
    M.BBi19.ch10
    i18.ch12
    M.i16.ch1
    M.i20.ch5
    M.i17.ch9
    M.Aai15.ch9
    M.BBi19.ch15
    M.i16.ch0
    M.Aai15.ch6
    M.Aai15.ch5
    i18.ch10
    M.i17.ch5
    M.Aai15.ch10
    M.i20.ch7
    M.Aai15.ch13
    M.i16.ch9
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 2 {
      M.i20.ch1
      M.i16.ch13
      M.i17.ch16
    }
    packet Pk1 group 2 {
      i18.ch4
      M.Aai15.ch4
      M.BBi19.ch5
    }
    packet Pk2 group 1 {
      M.i17.ch7
      M.i20.ch13
      M.Aai15.ch0
    }
    packet Pk3 id 6 group 0 {
      M.i20.ch15
      M.i17.ch5
      M.Aai15.ch6
    }
    packet Pk4 group 3 {
      M.BBi19.ch11
      M.i17.ch11
      M.i20.ch2
    }
    packet Pk5 id 10 group 1 {
      M.i20.ch9
      M.i17.ch0
      M.i17.ch9
      M.i17.ch0
    }
    packet Pk6 id 12 group 3 {
      M.i20.ch6
      M.Aai15.ch2
      M.i20.ch6
    }
    packet Pk7 id 14 group 3 {
      M.i17.ch3
      M.Aai15.ch14
    }
    packet Pk8 group 1 {
      M.i16.ch1
      i18.ch9
    }
    packet Pk9 group 3 {
      M.i16.ch4
      M.BBi19.ch13
    }
    packet Pk10 id 20 group 1 {
      M.i20.ch7
      M.i17.ch6
    }
    packet Pk11 id 22 group 0 {
      M.BBi19.ch12
      M.Aai15.ch1
    }
    packet Pk12 id 24 group 2 {
      M.i20.ch10
      i18.ch12
    }
    packet Pk13 id 26 group 1 {
      M.i20.ch16
      M.i17.ch10
    }
    packet Pk14 group 2 {
      M.BBi19.ch1
      M.BBi19.ch9
    }
    packet Pk15 id 30 group 1 {
      M.BBi19.ch3
      M.BBi19.ch7
    }
    packet Pk16 id 32 group 0 {
      M.BBi19.ch15
      i18.ch15
    }
    packet Pk17 group 0 {
      M.i20.ch12
      i18.ch13
    }
    packet Pk18 group 2 {
      M.BBi19.ch4
      M.i16.ch16
    }
    packet Pk19 id 38 group 3 {
      M.BBi19.ch14
      M.i16.ch0
    }
    packet Pk20 id 40 group 1 {
      M.Aai15.ch7
      i18.ch0
    }
    packet Pk21 id 42 group 2 {
      M.i17.ch13
      M.BBi19.ch2
    }
    packet Pk22 id 44 group 2 {
      M.i16.ch5
      M.i17.ch15
    }
    packet Pk23 id 46 group 0 {
      M.Aai15.ch12
      M.Aai15.ch11
    }
    packet Pk24 group 1 {
      M.i17.ch12
      M.Aai15.ch15
    }
    packet Pk25 group 1 {
      i18.ch8
      M.i17.ch14
      i18.ch8
    }
    packet Pk26 group 2 {
      M.i16.ch12
      M.i17.ch8
    }
    packet Pk27 id 54 group 2 {
      i18.ch1
      M.Aai15.ch16
    }
    packet Pk28 group 3 {
      M.i16.ch3
      M.Aai15.ch9
    }
    packet Pk29 group 3 {
      M.i20.ch0
      M.i16.ch2
    }
    packet Pk30 id 60 group 2 {
      i18.ch3
      M.BBi19.ch8
    }
    packet Pk31 group 2 {
      i18.ch10
      i18.ch7
    }
    packet Pk32 group 3 {
      M.BBi19.ch0
      M.i16.ch14
    }
  } omit {
    M.i16.ch8
    M.i20.ch5
    M.i16.ch15
    M.i16.ch11
    M.Aai15.ch5
    i18.ch11
    M.i20.ch4
    M.i16.ch7
    M.Aai15.ch3
    M.Aai15.ch13
    M.Aai15.ch10
    i18.ch2
    M.i20.ch14
    M.i16.ch6
    M.i20.ch8
    M.i20.ch3
    M.BBi19.ch6
    M.BBi19.ch10
    M.i17.ch1
    M.i17.ch2
    M.Aai15.ch8
    i18.ch14
    M.BBi19.ch16
    M.i16.ch9
    M.i16.ch10
    M.i17.ch4
    M.i20.ch11
    i18.ch6
    i18.ch16
    i18.ch5
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 0 {
      i18.ch11
      i18.ch9
      M.i16.ch16
      M.i17.ch12
      M.i17.ch6
      M.Aai15.ch15
      M.i17.ch2
      i18.ch2
      M.Aai15.ch15
    }
    packet Pk1 group 1 {
      i18.ch4
      M.BBi19.ch3
      M.i16.ch9
      M.i17.ch8
      i18.ch1
      i18.ch5
      M.i16.ch8
      M.i16.ch12
    }
    packet Pk2 group 2 {
      M.i20.ch6
      M.i17.ch16
      M.Aai15.ch4
      M.i16.ch14
      i18.ch7
      M.Aai15.ch16
      M.Aai15.ch9
      M.BBi19.ch8
    }
    packet Pk3 id 6 group 2 {
      M.i20.ch5
      M.i17.ch10
      M.Aai15.ch1
      M.i17.ch4
      M.Aai15.ch14
      M.Aai15.ch12
      M.i20.ch10
      M.i16.ch3
    }
    packet Pk4 group 1 {
      M.i20.ch3
      M.i20.ch2
      M.i17.ch9
      i18.ch8
      M.BBi19.ch1
      M.i16.ch0
      i18.ch3
      M.i16.ch4
    }
    packet Pk5 id 10 group 0 {
      M.BBi19.ch15
      M.i20.ch4
      M.i20.ch13
      M.i16.ch7
      i18.ch6
      M.i20.ch15
      M.i20.ch14
      M.i20.ch12
    }
    packet Pk6 id 12 group 3 {
      M.i20.ch7
      M.Aai15.ch6
      M.i16.ch1
      M.i17.ch14
      M.i17.ch13
      i18.ch10
      M.Aai15.ch7
      M.BBi19.ch9
    }
    packet Pk7 group 0 {
      M.i17.ch5
      i18.ch15
      M.i17.ch3
      M.i20.ch9
      M.i17.ch7
      M.i17.ch11
      M.BBi19.ch4
      M.i17.ch1
    }
    packet Pk8 id 16 group 0 {
      M.i20.ch1
      M.BBi19.ch10
      M.Aai15.ch3
      M.Aai15.ch8
      M.BBi19.ch16
      M.i16.ch13
      i18.ch16
      M.i16.ch10
    }
    packet Pk9 group 2 {
      M.i20.ch8
      M.i20.ch11
      M.BBi19.ch0
      M.i16.ch5
      M.Aai15.ch5
      M.i17.ch0
      M.BBi19.ch6
      M.BBi19.ch13
    }
    packet Pk10 id 20 group 0 {
      i18.ch0
      i18.ch12
      M.i17.ch15
      M.Aai15.ch11
      M.Aai15.ch13
      M.BBi19.ch2
      M.BBi19.ch11
      M.i20.ch16
    }
    packet Pk11 id 22 group 1 {
      M.Aai15.ch2
      M.BBi19.ch12
      i18.ch14
      M.i16.ch2
      M.Aai15.ch10
      M.i16.ch11
      i18.ch13
      M.i16.ch15
    }
  } omit {
    M.i16.ch6
    M.BBi19.ch14
    M.i20.ch0
    M.Aai15.ch0
    M.BBi19.ch5
    M.BBi19.ch7
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 3 {
      M.i20.ch14
      i18.ch13
      M.Aai15.ch15
      M.i20.ch1
      M.i16.ch11
      M.BBi19.ch8
      M.BBi19.ch14
      M.i16.ch4
      M.Aai15.ch10
    }
    packet Pk1 group 2 {
      M.Aai15.ch1
      i18.ch11
      M.i20.ch6
      M.Aai15.ch12
      M.Aai15.ch9
      i18.ch5
      M.Aai15.ch6
      M.i16.ch13
      M.i16.ch16
    }
    packet Pk2 id 4 group 1 {
      M.i20.ch13
      M.BBi19.ch7
      M.BBi19.ch9
      M.i20.ch3
      i18.ch4
      i18.ch1
      M.i16.ch2
      M.BBi19.ch2
      M.i20.ch2
    }
    packet Pk3 id 6 group 1 {
      M.Aai15.ch3
      M.i16.ch8
      M.i17.ch10
      i18.ch12
      M.i17.ch13
      i18.ch16
      M.BBi19.ch3
      M.i17.ch2
      i18.ch10
    }
    packet Pk4 group 1 {
      M.BBi19.ch16
      M.BBi19.ch4
      i18.ch0
      M.i17.ch3
      M.BBi19.ch13
      M.Aai15.ch4
      i18.ch2
      M.i17.ch11
    }
  } omit {
    M.Aai15.ch0
    M.i16.ch10
    M.i20.ch4
    i18.ch8
    i18.ch6
    M.i20.ch16
    M.BBi19.ch1
    M.i16.ch1
    M.i17.ch15
    M.i20.ch5
    i18.ch14
    M.Aai15.ch8
    M.BBi19.ch6
    M.i16.ch0
    M.BBi19.ch5
    M.i20.ch10
    M.Aai15.ch16
    M.BBi19.ch0
    M.Aai15.ch7
    M.i17.ch8
    M.i16.ch5
    i18.ch7
    M.i17.ch7
    M.i20.ch12
    M.i17.ch9
    M.BBi19.ch12
    i18.ch15
    M.i17.ch16
    M.i16.ch3
    M.i16.ch9
    M.i17.ch5
    M.i20.ch0
    M.i20.ch11
    M.BBi19.ch10
    M.i17.ch6
    M.i17.ch1
    M.i17.ch14
    M.Aai15.ch14
    M.i16.ch12
    M.i16.ch6
    M.BBi19.ch15
    M.i17.ch4
    M.Aai15.ch13
    M.i16.ch15
    M.i20.ch7
    i18.ch3
    M.i16.ch7
    M.Aai15.ch5
    M.Aai15.ch2
    M.i20.ch9
    M.BBi19.ch11
    M.i16.ch14
    M.i17.ch0
    M.i17.ch12
    M.i20.ch15
    M.i20.ch8
    M.Aai15.ch11
    i18.ch9
  }
}
}
module K {
topology Top28 {
  import M.Top24
  instance M.i16
  instance i18
  instance M.BBi19
  instance M.Aai15
  instance M.i20
  instance M.i17
  connections G0 {
    M.BBi19.po18 -> M.i17.pi5
    i18.po9[0] -> M.BBi19.pi28
    M.i16.po23[0] -> M.i16.pi8
  }
  connections G1 {
    M.i16.po2[0] -> M.i20.pi29
    M.i17.po4[0] -> M.BBi19.pi8
    M.i20.po18 -> M.i16.pi29[0]
    M.i17.po1[0] -> M.Aai15.pi8
  }
}
}
module K {
deployment topology Top29 {
  instance M.i20
  instance i18
  instance M.i16
  instance M.BBi19
  instance M.i17
  instance M.Aai15
  connections G0 {
    M.i16.po11 -> M.i20.pi27
    M.Aai15.po11[0] -> M.i20.pi14
    M.BBi19.po7 -> M.i20.pi22
    M.i17.po10 -> M.i20.pi21[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      i18.ch3
    }
    packet Pk1 group 3 {
      i18.ch11
    }
    packet Pk2 id 4 group 1 {
      M.i17.ch10
    }
    packet Pk3 id 6 group 3 {
      M.i17.ch15
    }
    packet Pk4 id 8 group 3 {
      i18.ch2
    }
    packet Pk5 id 10 group 3 {
      M.BBi19.ch6
      M.BBi19.ch6
    }
    packet Pk6 id 12 group 0 {
      M.i17.ch10
    }
  } omit {
    M.Aai15.ch13
    M.BBi19.ch13
    i18.ch1
    i18.ch8
    M.BBi19.ch11
    M.i20.ch13
    i18.ch14
    M.i17.ch5
    M.Aai15.ch4
    M.i17.ch12
    i18.ch6
    M.i16.ch14
    M.i20.ch5
    i18.ch13
    M.i16.ch16
    M.i17.ch2
    M.i16.ch11
    M.i17.ch11
    M.i20.ch12
    M.BBi19.ch7
    i18.ch15
    M.BBi19.ch15
    M.i16.ch8
    i18.ch5
    M.i20.ch8
    M.i20.ch4
    M.Aai15.ch10
    i18.ch12
    M.Aai15.ch3
    M.BBi19.ch12
    M.Aai15.ch5
    M.i16.ch0
    M.BBi19.ch8
    M.i16.ch1
    M.i16.ch3
    M.i20.ch3
    M.BBi19.ch4
    M.i20.ch9
    M.i20.ch0
    M.i16.ch9
    M.i16.ch13
    i18.ch9
    M.i20.ch7
    M.Aai15.ch6
    M.i17.ch7
    M.Aai15.ch14
    M.Aai15.ch0
    M.BBi19.ch10
    M.i17.ch14
    M.Aai15.ch8
    M.i20.ch16
    M.i16.ch12
    M.Aai15.ch15
    M.i17.ch9
    M.BBi19.ch0
    M.i20.ch10
    M.i17.ch16
    M.i20.ch2
    M.i20.ch1
    M.i16.ch4
    i18.ch16
    M.i16.ch6
    M.i17.ch1
    M.i17.ch0
    M.BBi19.ch2
    M.i16.ch15
    M.i17.ch4
    M.i17.ch3
    M.BBi19.ch9
    M.i20.ch11
    M.Aai15.ch11
    M.BBi19.ch16
    M.BBi19.ch14
    i18.ch10
    M.Aai15.ch12
    i18.ch7
    M.i20.ch15
    M.BBi19.ch3
    M.i16.ch2
    M.Aai15.ch7
    M.i20.ch6
    M.Aai15.ch16
    M.Aai15.ch1
    i18.ch0
    M.i16.ch5
    M.i16.ch10
    M.BBi19.ch5
    M.i17.ch6
    i18.ch4
    M.i16.ch7
    M.i17.ch8
    M.Aai15.ch2
    M.BBi19.ch1
    M.Aai15.ch9
    M.i20.ch14
    M.i17.ch13
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 3 {
      i18.ch15
      M.Aai15.ch16
      M.i16.ch12
      M.i17.ch10
      M.BBi19.ch11
      i18.ch14
      i18.ch6
      M.Aai15.ch10
      M.Aai15.ch1
      M.BBi19.ch4
    }
    packet Pk1 id 2 group 3 {
      M.BBi19.ch2
      M.Aai15.ch15
      M.BBi19.ch10
      M.i17.ch15
      M.BBi19.ch8
      M.i20.ch0
      M.Aai15.ch14
      M.i16.ch5
      M.i20.ch13
      M.i17.ch1
    }
    packet Pk2 group 3 {
      M.BBi19.ch7
      M.i20.ch3
      M.i17.ch11
      M.Aai15.ch4
      M.BBi19.ch6
      M.i20.ch8
      i18.ch1
      M.BBi19.ch12
      i18.ch10
    }
    packet Pk3 group 1 {
      M.i16.ch9
      i18.ch0
      M.Aai15.ch13
      M.i17.ch13
      M.i16.ch0
      M.i20.ch14
      M.i17.ch5
      M.i20.ch5
      M.i16.ch6
      M.i16.ch6
    }
    packet Pk4 group 2 {
      M.i20.ch16
      M.BBi19.ch15
      M.i20.ch7
      M.i17.ch8
      M.BBi19.ch13
      M.i17.ch0
      M.BBi19.ch1
      M.i16.ch15
      M.BBi19.ch9
    }
    packet Pk5 group 1 {
      M.i16.ch10
      M.i17.ch3
      M.i17.ch6
      M.BBi19.ch3
      M.i20.ch15
      i18.ch7
      M.BBi19.ch5
      M.i16.ch14
      M.i16.ch16
    }
    packet Pk6 group 0 {
      M.i20.ch10
      i18.ch9
      i18.ch2
      M.i20.ch6
      M.i16.ch13
      M.i20.ch1
      M.i16.ch11
      i18.ch5
      i18.ch3
    }
    packet Pk7 group 0 {
      M.i20.ch2
      i18.ch11
      M.i20.ch9
      M.i17.ch4
      M.Aai15.ch3
      i18.ch8
      M.i17.ch7
      M.Aai15.ch7
      M.i16.ch2
    }
    packet Pk8 id 16 group 1 {
      M.i16.ch1
      M.Aai15.ch12
      M.i16.ch7
      M.i17.ch2
      M.i17.ch16
      M.BBi19.ch14
      M.Aai15.ch5
      M.i16.ch3
      i18.ch16
    }
  } omit {
    M.i16.ch8
    M.i20.ch12
    M.BBi19.ch16
    M.i17.ch12
    M.i17.ch9
    M.BBi19.ch0
    M.Aai15.ch2
    M.i16.ch4
    M.Aai15.ch0
    M.i20.ch11
    M.i17.ch14
    M.Aai15.ch11
    M.Aai15.ch9
    i18.ch4
    M.i20.ch4
    i18.ch13
    M.Aai15.ch6
    M.Aai15.ch8
    i18.ch12
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 1 {
      M.i17.ch7
      M.Aai15.ch10
      M.BBi19.ch2
      M.Aai15.ch15
      M.i16.ch0
      M.i20.ch7
      M.BBi19.ch3
      i18.ch0
      M.i17.ch12
      M.i16.ch14
      M.i20.ch9
      M.i17.ch15
      M.i20.ch2
      M.i20.ch6
    }
    packet Pk1 group 3 {
      M.i20.ch5
      i18.ch10
      M.BBi19.ch4
      M.BBi19.ch12
      M.i16.ch11
      M.BBi19.ch9
      M.i20.ch4
      M.i16.ch2
      M.i16.ch6
      M.i20.ch1
      M.i17.ch6
      M.i17.ch0
      M.Aai15.ch12
      M.i16.ch15
    }
    packet Pk2 group 3 {
      M.i20.ch11
      M.i20.ch16
      i18.ch5
      M.i17.ch10
      M.BBi19.ch16
      M.i20.ch12
      i18.ch3
      M.i16.ch12
      M.Aai15.ch14
      M.Aai15.ch16
      i18.ch2
      M.Aai15.ch13
      M.i17.ch9
    }
    packet Pk3 group 1 {
      M.BBi19.ch5
      M.i16.ch1
      M.i20.ch14
      M.BBi19.ch6
      M.i20.ch0
      M.i20.ch3
      M.i17.ch5
      M.i17.ch8
      M.BBi19.ch10
      M.i16.ch4
      M.Aai15.ch1
      M.i17.ch1
      i18.ch13
    }
  } omit {
    i18.ch8
    M.BBi19.ch1
    M.i17.ch13
    M.BBi19.ch13
    M.i16.ch5
    M.i17.ch14
    M.i20.ch10
    M.Aai15.ch0
    M.i16.ch10
    M.Aai15.ch3
    i18.ch15
    M.i16.ch7
    M.i16.ch8
    M.BBi19.ch0
    M.i17.ch11
    M.Aai15.ch2
    i18.ch16
    M.Aai15.ch7
    M.i16.ch3
    M.i16.ch9
    M.Aai15.ch9
    M.i17.ch2
    M.Aai15.ch4
    M.BBi19.ch15
    i18.ch4
    i18.ch6
    i18.ch11
    M.BBi19.ch7
    i18.ch9
    M.i20.ch13
    i18.ch12
    M.i17.ch3
    M.i17.ch16
    M.BBi19.ch8
    M.i16.ch13
    M.i20.ch8
    M.BBi19.ch14
    M.Aai15.ch11
    M.Aai15.ch8
    i18.ch14
    M.i20.ch15
    M.i17.ch4
    M.Aai15.ch5
    M.i16.ch16
    M.BBi19.ch11
    i18.ch7
    M.Aai15.ch6
    i18.ch1
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 1 {
      M.BBi19.ch3
      M.BBi19.ch2
      M.i16.ch4
      M.BBi19.ch3
    }
    packet Pk1 group 0 {
      i18.ch5
      M.i20.ch15
      M.Aai15.ch13
    }
    packet Pk2 group 1 {
      i18.ch15
      M.i17.ch5
      M.BBi19.ch12
    }
    packet Pk3 group 0 {
      i18.ch6
      M.i20.ch4
      M.i20.ch13
    }
    packet Pk4 group 1 {
      M.i16.ch7
      M.Aai15.ch3
      M.i20.ch3
      M.i20.ch3
    }
    packet Pk5 group 3 {
      M.i17.ch11
      M.i17.ch0
      M.i20.ch8
    }
    packet Pk6 group 0 {
      M.i17.ch3
      M.BBi19.ch5
      M.i17.ch9
    }
    packet Pk7 group 3 {
      M.i16.ch1
      M.i17.ch6
      M.i16.ch0
    }
    packet Pk8 group 2 {
      i18.ch1
      M.i20.ch1
      M.i20.ch5
    }
    packet Pk9 group 2 {
      i18.ch10
      M.Aai15.ch1
      M.Aai15.ch16
    }
    packet Pk10 id 20 group 2 {
      M.BBi19.ch8
      M.BBi19.ch11
      M.BBi19.ch1
    }
    packet Pk11 id 22 group 0 {
      M.i20.ch10
      M.i20.ch14
      M.BBi19.ch9
    }
    packet Pk12 id 24 group 1 {
      M.BBi19.ch15
      M.i20.ch12
      M.i17.ch15
    }
    packet Pk13 id 26 group 2 {
      M.Aai15.ch11
      M.Aai15.ch15
      i18.ch16
    }
    packet Pk14 group 0 {
      M.Aai15.ch5
      M.Aai15.ch0
      i18.ch11
    }
    packet Pk15 group 0 {
      i18.ch13
      i18.ch3
      i18.ch2
    }
    packet Pk16 id 32 group 3 {
      i18.ch4
      M.i17.ch8
      M.i20.ch6
    }
    packet Pk17 id 34 group 3 {
      M.Aai15.ch6
      M.Aai15.ch12
      M.i16.ch10
      M.Aai15.ch6
    }
    packet Pk18 group 1 {
      i18.ch9
      M.i20.ch2
      M.i20.ch7
    }
    packet Pk19 id 38 group 3 {
      i18.ch8
      M.i17.ch12
      M.BBi19.ch14
    }
    packet Pk20 group 0 {
      M.i17.ch7
      M.i17.ch10
      M.Aai15.ch10
    }
    packet Pk21 id 42 group 0 {
      M.Aai15.ch8
      M.Aai15.ch7
      M.Aai15.ch2
      M.Aai15.ch2
    }
    packet Pk22 id 44 group 0 {
      M.i17.ch16
      M.i20.ch16
      M.i17.ch2
    }
    packet Pk23 group 3 {
      M.i16.ch14
      M.BBi19.ch7
      M.Aai15.ch9
    }
    packet Pk24 group 1 {
      i18.ch12
      M.BBi19.ch10
    }
    packet Pk25 group 2 {
      M.BBi19.ch4
      M.i16.ch16
    }
    packet Pk26 id 52 group 0 {
      M.i17.ch1
      M.i16.ch15
    }
    packet Pk27 id 54 group 2 {
      M.BBi19.ch0
      M.BBi19.ch13
      M.BBi19.ch0
    }
    packet Pk28 id 56 group 2 {
      i18.ch14
      M.BBi19.ch16
    }
    packet Pk29 id 58 group 3 {
      i18.ch0
      M.Aai15.ch14
    }
    packet Pk30 group 1 {
      i18.ch7
      M.i16.ch5
    }
    packet Pk31 id 62 group 0 {
      M.i16.ch6
      M.i16.ch2
    }
    packet Pk32 group 3 {
      M.Aai15.ch4
      M.BBi19.ch6
    }
  } omit {
    M.i17.ch13
    M.i16.ch12
    M.i20.ch9
    M.i16.ch9
    M.i20.ch0
    M.i16.ch13
    M.i17.ch4
    M.i20.ch11
    M.i16.ch3
    M.i16.ch11
    M.i17.ch14
    M.i16.ch8
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 1 {
      M.BBi19.ch2
      M.i20.ch8
      M.i20.ch13
      M.i17.ch13
    }
    packet Pk1 id 2 group 3 {
      M.i16.ch3
      M.i17.ch3
      M.Aai15.ch11
    }
  } omit {
    M.Aai15.ch4
    M.BBi19.ch7
    M.i20.ch4
    M.Aai15.ch13
    M.BBi19.ch5
    i18.ch5
    i18.ch16
    i18.ch11
    M.i20.ch7
    M.i16.ch14
    i18.ch12
    M.i20.ch1
    M.i20.ch2
    M.Aai15.ch0
    M.i16.ch8
    M.BBi19.ch11
    M.Aai15.ch2
    M.i20.ch0
    M.BBi19.ch4
    i18.ch6
    M.Aai15.ch15
    M.i20.ch5
    M.i16.ch4
    M.i16.ch11
    M.i17.ch0
    i18.ch10
    M.Aai15.ch12
    M.i20.ch11
    M.i20.ch3
    M.i17.ch15
    M.Aai15.ch9
    M.i17.ch16
    i18.ch2
    i18.ch8
    M.i17.ch5
    M.Aai15.ch3
    i18.ch14
    M.i16.ch15
    M.Aai15.ch8
    M.i17.ch4
    i18.ch9
    M.i17.ch11
    M.Aai15.ch1
    M.i20.ch14
    M.i17.ch12
    M.i20.ch6
    M.i16.ch13
    M.BBi19.ch16
    M.i20.ch10
    M.i16.ch7
    M.i17.ch7
    i18.ch4
    M.i17.ch8
    M.i16.ch0
    i18.ch0
    M.BBi19.ch13
    M.i17.ch9
    M.i17.ch14
    M.i17.ch1
    i18.ch13
    i18.ch15
    M.i20.ch12
    M.i16.ch9
    M.Aai15.ch7
    i18.ch7
    M.Aai15.ch5
    M.BBi19.ch3
    i18.ch1
    i18.ch3
    M.i16.ch1
    M.BBi19.ch9
    M.i20.ch15
    M.BBi19.ch0
    M.BBi19.ch14
    M.i16.ch12
    M.i16.ch10
    M.i17.ch2
    M.Aai15.ch14
    M.BBi19.ch1
    M.Aai15.ch10
    M.i16.ch2
    M.Aai15.ch16
    M.i20.ch9
    M.BBi19.ch10
    M.Aai15.ch6
    M.i16.ch5
    M.i17.ch6
    M.i20.ch16
    M.i17.ch10
    M.BBi19.ch12
    M.BBi19.ch6
    M.BBi19.ch8
    M.i16.ch6
    M.i16.ch16
    M.BBi19.ch15
  }
}
}
