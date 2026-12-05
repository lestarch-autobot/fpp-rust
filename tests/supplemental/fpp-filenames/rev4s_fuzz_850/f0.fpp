module M {
active component C33 {
  text event port textEventOut
  command recv port cmdIn
  command resp port cmdResponseOut
  param set port prmSetOut
  product get port productGetOut
  telemetry port tlmOut
  product request port productRequestOut
  event port eventOut
  command reg port cmdRegOut
  time get port timeGetOut
  sync product recv port productRecvIn
  param get port prmGetOut
  product send port productSendOut
  output port po0: [3] M.N.P18
  output port po1: [3] M.N.P18
  guarded input port pi2: M.N.P18
  output port po3: [3] M.N.P18
  output port po4: [3] M.N.P18
  import If24
  async command NOP
  telemetry ch0: bool update on change
  telemetry ch1: F32 id 0x3
  telemetry ch2: M.S9 id 0x6 update on change
  telemetry ch3: I8
  telemetry ch4: bool
  telemetry ch5: bool id 0xF
  telemetry ch6: F64 update on change
  telemetry ch7: U16 update on change
  telemetry ch8: I16 id 0x18
  telemetry ch9: M.T2
  telemetry ch10: I8
  telemetry ch11: U32 id 0x21
  telemetry ch12: I64 id 0x24 update on change
  telemetry ch13: I32
  telemetry ch14: M.AaE4 id 0x2A update on change
  telemetry ch15: I16 update on change
  telemetry ch16: I32
  event ev0(a0: U8) severity activity high format "e {}"
  event ev1(a0: F32) severity warning low format "e {}"
  event ev2(a0: M.S3, a1: M.A6) severity activity high format "e {} {}"
  event ev3(a0: F64) severity activity high id 0x9 format "e {}"
  event ev4(a0: M.AaE4) severity warning low format "e {}"
  event ev5(a0: S14) severity warning low format "e {}"
  async command cmd0(a0: I8, a1: string size 16)
  sync command cmd1(a0: K.S12, a1: S8)
  sync command cmd2(a0: S8, a1: U8)
  sync command cmd3(a0: M.A6)
  async command cmd4(a0: F64)
  async command cmd5(a0: I64)
  async command cmd6(a0: U16)
  async command cmd7()
  sync command cmd8(a0: S8)
  sync command cmd9(a0: M.S3)
  async command cmd10()
  guarded command cmd11(a0: M.AaE4, a1: string)
  sync command cmd12(a0: F64)
  guarded command cmd13(a0: S14)
  sync command cmd14(a0: F32, a1: M.A6)
  async command cmd15(a0: M.AaE4)
  async command cmd16(a0: I16, a1: U64)
  param prm0: U64 default 1
  param prm1: F32 default 1 id 0x3
  param prm2: U32 default 1
  param prm3: I32 default 1 id 0x9
  param prm4: F64 default 1
  param prm5: F64 default 1 id 0xF
  param prm6: F64 default 1
  param prm7: I8 default 1
  param prm8: I64 default 1 id 0x18
  param prm9: I16 default 1
  param prm10: I8 default 1
  param prm11: U8 default 1
  param prm12: I32 default 1
  param prm13: U8 default 1 id 0x27
  param prm14: I32 default 1
  param prm15: I16 default 1 id 0x2D
  param prm16: U32 default 1
  product record rec0: S8
  product record rec1: M.AaE4
  product record rec2: bool array id 0x6
  product record rec3: bool id 0x9
  product record rec4: S14 array
  product record rec5: I16
  product record rec6: I8 id 0x12
  product record rec7: K.S12 id 0x15
  product record rec8: S14 id 0x18
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4
  product container cont5
  product container cont6
  product container cont7
  product container cont8 id 0x18
}
}
module M {
dictionary struct S3 { f9: F32, f15: [1] U16, f0: M.T2, f11: I8, f12: U64, f3: I16, f10: [1] U8, f4: [2] U64, f1: U64, f7: I8, f8: F64, f14: I64, f5: U8, f13: [2] I32, f16: U64, f6: U16, f2: I32 }
}
module M {
type T2 = U64
}
module M {
constant c13 = 7
}
module M {
constant c16 = "x"
}
module M {
state machine SM21 {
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
  choice C0 { if g0 enter C1 else enter C1 }
  choice C1 { if g0 enter S0 else enter S11 }
  state S0 { on s1 enter S1 }
  state S1 { on s1 enter S2
    on s13 enter C1
    on s4 if g1 enter S14
    on s3 enter C0 }
  state S2 { on s7 enter S3
    on s11 enter S10
    on s3 enter S4 }
  state S3 { on s7 enter S4
    on s12 if g1 enter S16
    on s11 if g0 enter S11
    on s3 if g1 enter S11
    on s5 if g0 enter S6
    on s1 enter C0 }
  state S4 { on s13 enter S5
    on s11 enter C1
    on s14 enter S4
    on s12 if g0 enter S4 }
  state S5 { on s16 enter S6 }
  state S6 { on s14 enter S7
    on s7 if g0 enter S1
    on s13 enter C1
    on s1 if g1 enter S9
    on s3 enter S15 }
  state S7 { on s7 enter S8
    on s3 enter S3
    on s0 enter S1 }
  state S8 { on s12 enter S9
    on s0 enter S8
    on s7 enter S3
    on s11 enter C1 }
  state S9 { on s11 enter S10
    on s7 enter C0
    on s1 enter C0
    on s10 enter C0
    on s2 enter C1
    on s0 if g0 enter S4 }
  state S10 { on s0 enter S11 }
  state S11 { on s14 enter S12
    on s16 enter C0 }
  state S12 { on s15 enter S13 }
  state S13 { on s3 enter S14
    on s13 enter C1
    on s8 if g1 enter S9
    on s12 if g0 enter S11
    on s1 enter S15
    on s2 if g0 enter S14
    initial enter Sub13
    state Sub13 }
  state S14 { on s9 enter S15
    on s12 enter S5
    on s8 enter C0
    on s0 if g0 enter C0 }
  state S15 { on s15 enter S16
    on s13 enter S1 }
  state S16 { on s15 enter C0
    initial enter Sub16
    state Sub16 }
}
}
module M {
deployment topology Top38 {
  instance M.i36
  instance K.i34
  instance M.i35
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc
  command connections instance Fx.cmdDisp
  event connections instance Fx.evLog
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.i35.ch4
      M.i36.ch4
      K.i34.ch14
      M.i36.ch9
    }
    packet Pk1 group 3 {
      K.i34.ch8
      M.i35.ch1
      M.i36.ch15
      K.i34.ch9
      M.i36.ch15
    }
    packet Pk2 id 4 group 1 {
      M.i36.ch13
      M.i36.ch10
      K.i34.ch11
      M.i36.ch11
    }
    packet Pk3 group 3 {
      K.i34.ch15
      K.i34.ch1
      M.i35.ch7
      K.i34.ch12
    }
    packet Pk4 id 8 group 2 {
      K.i34.ch16
      M.i35.ch2
      M.i36.ch7
    }
    packet Pk5 id 10 group 1 {
      M.i36.ch6
      M.i36.ch1
      K.i34.ch7
    }
    packet Pk6 group 3 {
      K.i34.ch4
      K.i34.ch10
      M.i36.ch8
    }
    packet Pk7 group 2 {
      M.i36.ch2
      K.i34.ch2
      M.i35.ch8
    }
    packet Pk8 id 16 group 3 {
      M.i35.ch6
      K.i34.ch6
      K.i34.ch5
    }
    packet Pk9 group 1 {
      M.i35.ch3
      M.i36.ch0
      M.i36.ch14
    }
    packet Pk10 id 20 group 1 {
      M.i35.ch0
      M.i36.ch16
      M.i36.ch5
    }
    packet Pk11 group 0 {
      M.i36.ch12
      K.i34.ch13
      M.i35.ch5
    }
  } omit {
    K.i34.ch0
    M.i36.ch3
    K.i34.ch3
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 3 {
      M.i35.ch4
      M.i35.ch3
      K.i34.ch12
    }
    packet Pk1 id 2 group 3 {
      M.i36.ch4
      M.i36.ch15
      M.i36.ch0
    }
    packet Pk2 id 4 group 1 {
      M.i35.ch1
      M.i36.ch10
      M.i36.ch7
    }
    packet Pk3 id 6 group 2 {
      M.i36.ch12
      K.i34.ch11
      M.i35.ch2
    }
    packet Pk4 group 1 {
      M.i36.ch2
      K.i34.ch16
      M.i35.ch6
    }
    packet Pk5 id 10 group 3 {
      M.i36.ch1
      M.i35.ch5
    }
    packet Pk6 group 3 {
      K.i34.ch6
      M.i36.ch6
    }
    packet Pk7 group 3 {
      K.i34.ch9
      K.i34.ch5
    }
    packet Pk8 id 16 group 1 {
      M.i35.ch7
      M.i35.ch0
    }
    packet Pk9 id 18 group 0 {
      K.i34.ch14
      K.i34.ch3
    }
    packet Pk10 group 3 {
      M.i36.ch13
      M.i36.ch14
    }
    packet Pk11 group 0 {
      M.i36.ch11
      M.i35.ch8
    }
    packet Pk12 group 3 {
      K.i34.ch2
      K.i34.ch4
    }
    packet Pk13 id 26 group 3 {
      K.i34.ch0
      M.i36.ch16
    }
    packet Pk14 group 1 {
      M.i36.ch8
      M.i36.ch5
    }
    packet Pk15 group 3 {
      K.i34.ch10
      K.i34.ch13
    }
    packet Pk16 group 0 {
      M.i36.ch3
      K.i34.ch1
    }
  } omit {
    M.i36.ch9
    K.i34.ch15
    K.i34.ch8
    M.i35.ch4
  }
}
}
state machine BBSM23 {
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
  signal s17
  signal s18
  signal s19
  signal s20
  signal s21
  signal s22
  signal s23
  signal s24
  signal s25
  signal s26
  signal s27
  signal s28
  signal s29
  signal s30
  signal s31
  signal s32
  signal s33
  initial enter S0
  state S0 { on s1 enter S0
    on s8 enter S0
    initial enter Sub0
    state Sub0 }
}
dictionary constant c15 = true
struct S8 { f4: I8, f0: I16, f3: U8, f2: I8, f1: I64 }
module K {
interface If27 {
  sync input port x3i0: [3] M.N.P18
  guarded input port x3i1: M.N.P18
  sync input port x3i2: [3] M.N.P18
  sync input port x3i3: [1] M.N.P18
  output port x3o4: M.N.P18
  guarded input port x3i5: M.N.P18
  output port x3o6: M.N.P18
  output port x3o7: M.N.P18
  sync input port x3i8: [3] M.N.P18
  output port x3o9: [3] M.N.P18
  guarded input port x3i10: [3] M.N.P18
  output port x3o11: M.N.P18
  sync input port x3i12: M.N.P18
  guarded input port x3i13: M.N.P18
  output port x3o14: M.N.P18
  guarded input port x3i15: M.N.P18
  output port x3o16: [6] M.N.P18
}
}
module M {
instance i36: M.C33 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module M {
queued component C29 {
  command reg port cmdRegOut
  product request port productRequestOut
  param set port prmSetOut
  event port eventOut
  command recv port cmdIn
  command resp port cmdResponseOut
  time get port timeGetOut
  product get port productGetOut
  param get port prmGetOut
  product send port productSendOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  text event port textEventOut
  output port po4: M.N.P18
  sync input port pi11: M.N.P18
  sync command cmd6(a0: I16, a1: U8)
  output port po14: [3] M.N.P18
  state machine instance smi2: M.SM21
  state machine instance smi0: K.SM22
  product container cont5
  state machine instance smi1: BBSM23
  telemetry ch2: I64
  product container cont0
  telemetry ch0: I64 update on change
  internal port ip1()
  product container cont6
  state machine instance smi3: M.SM21
  async command cmd0()
  product record rec9: U64 array
  guarded command cmd13()
  product record rec15: S14
  product record rec12: U8
  event ev0(a0: M.S9, a1: M.S9) severity activity high format "e {} {}"
  event ev5() severity warning low format "e"
  product record rec1: bool
  event ev4(a0: M.S3) severity diagnostic format "e {}"
  event ev6(a0: K.S12) severity warning low format "e {}"
  output port po7: M.N.P18
  internal port ip2(a0: I16, a1: M.A6)
  guarded input port pi6: [3] M.N.P18
  product record rec3: S14
  output port po1: M.N.P18
  product record rec5: S14
  async command cmd2(a0: K.S12)
  guarded command cmd8()
  event ev9(a0: M.S3, a1: K.S12) severity activity high format "e {} {}"
  event ev11() severity warning low format "e"
  telemetry ch3: bool update on change
  product container cont7
  sync command cmd1()
  async command cmd4(a0: S14)
  import If28
  output port po13: M.N.P18
  output port po9: [1] M.N.P18
  output port po10: M.N.P18
  async input port pi5: [1] M.N.P18
  param prm1: U16 default 1
  internal port ip3(a0: string size 15, a1: I32)
  event ev14(a0: S8) severity activity high format "e {}"
  product record rec2: S14
  product record rec8: U8
  product record rec13: S14
  event ev1(a0: K.S12) severity activity high format "e {}"
  product container cont1
  product container cont2
  state machine instance smi4: M.SM20
  sync command cmd12(a0: M.AaE4, a1: M.A6)
  event ev16(a0: I8, a1: M.S9) severity activity high format "e {} {}"
  guarded command cmd9(a0: M.T2, a1: U8)
  internal port ip4()
  event ev2() severity warning low format "e"
  guarded command cmd10()
  telemetry ch4: F32
  product record rec16: bool
  param prm2: U8 default 1
  async command cmd7()
  telemetry ch5: M.AaE4 update on change
  guarded input port pi0: [2] M.N.P18
  output port po16: [6] M.N.P18
  output port po2: M.N.P18
  sync command cmd14(a0: I32, a1: M.S3)
  event ev10(a0: U16) severity diagnostic format "e {}"
  async command cmd5(a0: M.AaE4)
  product record rec11: M.S3
  internal port ip0()
  product record rec0: F32
  product container cont3
  product container cont4
  product record rec6: M.S3 array
  async input port pi15: [2] M.N.P18
  event ev3() severity warning low format "e"
  guarded input port pi12: [6] M.N.P18
  guarded input port pi3: M.N.P18
  param prm3: U32 default 1
  guarded command cmd11(a0: S14)
  product record rec7: M.AaE4
  event ev8() severity warning low format "e"
  sync command cmd3()
  event ev15(a0: M.AaE4, a1: S14) severity diagnostic format "e {} {}"
  product record rec10: string size 34
  product record rec14: string size 1
  guarded command cmd16(a0: U64)
  event ev13(a0: F32) severity warning low format "e {}"
  event ev12() severity activity high format "e"
  output port po8: [6] M.N.P18
  product record rec4: I16
  async command cmd15(a0: I64, a1: bool)
  param prm0: I16 default 1
  event ev7(a0: I16) severity warning low format "e {}"
  product container cont8
  telemetry ch1: M.S3 update on change
}
}
module M {
module N {
constant c10 = [0, 1, 2]
}
}
module K {
state machine SM22 {
  action a0
  action a1
  action a2
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  initial do { a1 } enter S0
  state S0 { on s0 do { a2, a0 } enter S1
    on s3 do { a0 } }
  state S1 { initial enter Sub1
    state Sub1 }
}
}
module M {
instance i35: C30 base id 0x20000 queue size 10 stack size 1024 priority 5
}
interface If24 {
  guarded input port x0i0: [6] M.N.P18
  output port x0o1: [2] M.N.P18
  sync input port x0i2: M.N.P18
  sync input port x0i3: [6] M.N.P18
  sync input port x0i4: [6] M.N.P18
  sync input port x0i5: M.N.P18
  guarded input port x0i6: [2] M.N.P18
  sync input port x0i7: [6] M.N.P18
  output port x0o8: [3] M.N.P18
  output port x0o9: [2] M.N.P18
  guarded input port x0i10: [6] M.N.P18
  sync input port x0i11: M.N.P18
  output port x0o12: [3] M.N.P18
  output port x0o13: M.N.P18
  sync input port x0i14: [1] M.N.P18
  output port x0o15: [3] M.N.P18
  sync input port x0i16: M.N.P18
}
module M {
struct S9 { f1: bool, f3: U8, f4: F32, f0: I8, f2: [2] I32 }
}
module M {
interface If25 {
  guarded input port x1i0: [2] M.N.P18
  sync input port x1i1: M.N.P18
  guarded input port x1i2: [2] M.N.P18
  import If24
}
}
module M {
state machine SM20 {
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
  state S0 { on s8 enter S1
    on s13 enter S3
    on s10 if g0 enter S4
    on s6 enter S0 }
  state S1 { on s1 enter S2
    on s11 enter S3
    on s16 if g1 enter S3
    on s7 if g1 enter S0
    initial enter Sub1
    state Sub1 }
  state S2 { on s11 enter S3
    on s7 if g1 enter S6
    on s12 if g1 enter S6
    on s10 enter S4
    on s3 enter S4
    on s14 if g1 enter S4 }
  state S3 { on s6 enter S4
    on s14 enter S2
    on s9 enter S0
    on s8 if g1 enter S4 }
  state S4 { on s3 enter S5
    on s1 enter S6 }
  state S5 { on s8 enter S6
    on s11 enter S4 }
  state S6 { on s2 enter S5
    on s7 enter S4
    on s3 enter S0
    on s9 enter S5 }
}
}
module M {
deployment topology Top37 {
  instance M.i36
  instance M.i35
  instance K.i34
  connections G0 {
    unmatched M.i35.x0o15 -> M.i35.x0i7
    unmatched M.i35.x0o8 -> M.i36.x0i16[0]
    M.i36.x0o13[0] -> M.i36.pi2
    K.i34.po2 -> M.i35.pi10
    unmatched K.i34.po5[0] -> M.i35.pi11[0]
    M.i35.x0o12[0] -> M.i36.x0i0[2]
    unmatched M.i35.po16 -> M.i36.x0i3[3]
    unmatched M.i35.x0o13 -> M.i35.pi0
    M.i35.po1 -> K.i34.pi8[0]
    K.i34.po5[1] -> M.i36.x0i3
    M.i36.po1[0] -> M.i35.x0i5[0]
    K.i34.po5 -> M.i35.x0i6
    unmatched M.i35.po15 -> M.i35.x0i2
    unmatched M.i35.po16 -> M.i35.pi11[0]
    M.i36.po0 -> M.i35.pi0[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i35.ch6
      K.i34.ch14
      M.i36.ch12
      K.i34.ch13
      M.i35.ch7
      M.i36.ch6
      K.i34.ch4
      K.i34.ch3
      M.i36.ch13
      M.i35.ch2
      M.i35.ch8
      K.i34.ch1
      K.i34.ch15
      M.i36.ch4
      M.i36.ch7
      K.i34.ch7
      M.i36.ch8
      M.i36.ch5
      K.i34.ch0
      K.i34.ch5
      M.i35.ch5
      K.i34.ch2
      M.i36.ch9
      M.i35.ch1
      K.i34.ch11
      K.i34.ch16
      M.i36.ch2
      M.i36.ch1
      K.i34.ch8
      M.i36.ch14
      K.i34.ch10
    }
  } omit {
    M.i36.ch15
    K.i34.ch9
    M.i36.ch10
    M.i35.ch3
    K.i34.ch12
    K.i34.ch6
    M.i36.ch0
    M.i35.ch4
    M.i36.ch11
    M.i35.ch0
    M.i36.ch3
    M.i36.ch16
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      M.i36.ch12
      M.i36.ch12
    }
    packet Pk1 id 2 group 0 {
      K.i34.ch10
    }
    packet Pk2 group 0 {
      M.i36.ch13
    }
    packet Pk3 group 0 {
      K.i34.ch3
    }
    packet Pk4 group 3 {
      M.i36.ch11
    }
    packet Pk5 id 10 group 2 {
      K.i34.ch13
    }
    packet Pk6 id 12 group 0 {
      M.i36.ch14
      M.i36.ch14
    }
    packet Pk7 id 14 group 1 {
      K.i34.ch8
    }
    packet Pk8 group 2 {
      K.i34.ch7
    }
    packet Pk9 group 1 {
      M.i36.ch16
    }
    packet Pk10 group 3 {
      M.i35.ch4
    }
    packet Pk11 id 22 group 2 {
      M.i36.ch4
    }
    packet Pk12 id 24 group 2 {
      K.i34.ch0
    }
    packet Pk13 group 3 {
      M.i35.ch2
    }
    packet Pk14 group 0 {
      M.i36.ch5
    }
    packet Pk15 id 30 group 0 {
      K.i34.ch9
    }
    packet Pk16 group 0 {
      M.i36.ch6
    }
    packet Pk17 id 34 group 1 {
      M.i36.ch7
      M.i36.ch7
    }
    packet Pk18 id 36 group 3 {
      M.i35.ch7
    }
    packet Pk19 group 1 {
      K.i34.ch5
    }
    packet Pk20 id 40 group 3 {
      
    }
    packet Pk21 group 2 {
      
    }
    packet Pk22 id 44 group 0 {
      
    }
    packet Pk23 id 46 group 3 {
      
    }
    packet Pk24 id 48 group 2 {
      
    }
    packet Pk25 group 2 {
      
    }
    packet Pk26 group 0 {
      K.i34.ch5
    }
    packet Pk27 id 54 group 3 {
      K.i34.ch0
    }
    packet Pk28 id 56 group 2 {
      
    }
    packet Pk29 id 58 group 2 {
      
    }
    packet Pk30 group 0 {
      
    }
    packet Pk31 group 3 {
      
    }
    packet Pk32 group 0 {
      
    }
  } omit {
    K.i34.ch16
    K.i34.ch2
    M.i36.ch3
    K.i34.ch4
    K.i34.ch1
    K.i34.ch14
    K.i34.ch12
    K.i34.ch6
    M.i35.ch1
    K.i34.ch15
    M.i35.ch3
    M.i35.ch5
    M.i35.ch6
    M.i36.ch0
    M.i36.ch15
    M.i36.ch8
    M.i36.ch9
    M.i35.ch8
    M.i36.ch10
    M.i36.ch2
    M.i36.ch1
    K.i34.ch11
    M.i35.ch0
  }
}
}
dictionary struct S14 { f0: [2] U16, f1: U16 } default { f1 = 3, f0 = 0 }
module K {
state machine SM19 {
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
  initial enter S0
  state S0 { on s10 enter S1
    on s4 do { a0 } }
  state S1 { on s14 do { a0, a1 } enter S2 }
  state S2 { on s3 do { a0 } enter S3
    on s6 enter S4
    on s11 enter S0
    on s9 if g0 do { a1, a1 } enter S0 }
  state S3 { on s5 enter S4
    initial enter Sub3
    state Sub3 }
  state S4 { on s5 enter S4
    on s2 enter S0
    on s3 do { a0 }
    on s10 do { a1, a1 } enter S3
    on s1 do { a1 } enter S4
    on s11 do { a0 } }
}
}
module M {
interface If26 {
  output port x2o0: [1] M.N.P18
  guarded input port x2i1: M.N.P18
  output port x2o2: [2] M.N.P18
  import M.If25
}
}
active component C30 {
  telemetry port tlmOut
  param set port prmSetOut
  product get port productGetOut
  command recv port cmdIn
  text event port textEventOut
  sync product recv port productRecvIn
  time get port timeGetOut
  product send port productSendOut
  command resp port cmdResponseOut
  param get port prmGetOut
  command reg port cmdRegOut
  event port eventOut
  product request port productRequestOut
  internal port ip0(a0: M.S9, a1: S14)
  output port po13: [3] M.N.P18
  guarded input port pi2: [2] M.N.P18
  param prm8: U64 default 1
  async input port pi11: [2] M.N.P18
  internal port ip4()
  guarded input port pi10: [2] M.N.P18
  product container cont0
  sync input port pi12: M.N.P18
  product container cont3
  output port po3: [6] M.N.P18
  product record rec0: M.S3
  param prm0: I32 default 1
  param prm16: I32 default 1
  param prm9: U8 default 1
  output port po4: M.N.P18
  product container cont7
  product container cont5
  param prm3: F32 default 1
  param prm12: I16 default 1
  internal port ip2(a0: M.S3)
  event ev4(a0: bool) severity diagnostic format "e {}"
  product record rec1: string
  output port po16: [3] M.N.P18
  param prm5: I8 default 1
  product record rec5: U8
  param prm1: F32 default 1
  output port po1: [3] M.N.P18
  telemetry ch1: I8
  guarded input port pi6: [2] M.N.P18
  param prm11: F32 default 1
  guarded input port pi0: [3] M.N.P18
  product record rec3: M.S3
  internal port ip1(a0: F64, a1: M.S9)
  product container cont6
  param prm15: F64 default 1
  async input port pi7: [3] M.N.P18
  guarded input port pi5: M.N.P18
  product container cont10
  param prm13: F64 default 1
  telemetry ch0: I8 update on change
  event ev5() severity warning low format "e"
  event ev1() severity warning low format "e"
  param prm10: U32 default 1
  event ev0(a0: M.S9, a1: M.A6) severity diagnostic format "e {} {}"
  product container cont4
  product record rec2: F64
  product container cont9
  product container cont11
  param prm7: U64 default 1
  param prm14: I32 default 1
  event ev2() severity diagnostic format "e"
  telemetry ch5: I64 update on change
  event ev3(a0: M.A6) severity activity high format "e {}"
  output port po15: M.N.P18
  param prm6: I8 default 1
  sync input port pi9: [3] M.N.P18
  import If24
  telemetry ch2: I16
  telemetry ch3: F64 update on change
  product record rec4: U8
  product container cont1
  telemetry ch4: M.T2
  param prm2: I8 default 1
  telemetry ch8: M.T2 update on change
  param prm4: I16 default 1
  guarded input port pi14: M.N.P18
  product container cont2
  telemetry ch6: U32
  internal port ip3(a0: F32)
  product container cont8
  telemetry ch7: M.S9
  output port po8: [2] M.N.P18
}
module M {
array A6 = [K.c1] F64
}
module M {
module N {
port P18(a0: I32)
}
}
module M {
module N {
queued component C32 {
  sync product recv port productRecvIn
  command recv port cmdIn
  product send port productSendOut
  event port eventOut
  product request port productRequestOut
  time get port timeGetOut
  param get port prmGetOut
  product get port productGetOut
  param set port prmSetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  text event port textEventOut
  telemetry port tlmOut
  guarded input port pi0: [3] M.N.P18
  async input port pi1: M.N.P18
  guarded input port pi2: M.N.P18
  import If24
  telemetry ch0: I8
  telemetry ch1: S14 id 0x3
  telemetry ch2: U64 update on change
  event ev0(a0: I64, a1: F64) severity warning low id 0x0 format "e {} {}"
  event ev1() severity warning low id 0x3 format "e"
  event ev2(a0: string size 37) severity warning low id 0x6 format "e {}"
  event ev3(a0: S14) severity diagnostic format "e {}"
  event ev4(a0: S8, a1: I8) severity diagnostic format "e {} {}"
  event ev5() severity warning low format "e"
  event ev6() severity activity high id 0x12 format "e"
  event ev7() severity diagnostic id 0x15 format "e"
  event ev8(a0: I16) severity warning low format "e {}"
  event ev9(a0: I32) severity warning low format "e {}"
  event ev10(a0: M.T2, a1: U16) severity warning low id 0x1E format "e {} {}"
  event ev11() severity warning low id 0x21 format "e"
  event ev12(a0: U64, a1: I64) severity warning low format "e {} {}"
  event ev13(a0: K.S12, a1: M.S3) severity diagnostic id 0x27 format "e {} {}"
  event ev14(a0: string size 10) severity warning low format "e {}"
  event ev15() severity diagnostic format "e"
  event ev16() severity diagnostic format "e"
  event ev17() severity warning low id 0x33 format "e"
  event ev18(a0: M.S9) severity diagnostic id 0x36 format "e {}"
  event ev19(a0: I8) severity activity high format "e {}"
  event ev20(a0: I8, a1: U64) severity diagnostic format "e {} {}"
  event ev21(a0: string, a1: I16) severity diagnostic id 0x3F format "e {} {}"
  event ev22(a0: U32) severity warning low format "e {}"
  event ev23() severity diagnostic id 0x45 format "e"
  event ev24() severity activity high id 0x48 format "e"
  event ev25(a0: U8, a1: M.S9) severity activity high id 0x4B format "e {} {}"
  event ev26() severity diagnostic format "e"
  event ev27(a0: K.S12) severity diagnostic format "e {}"
  event ev28(a0: U8) severity diagnostic id 0x54 format "e {}"
  event ev29(a0: M.S3) severity warning low id 0x57 format "e {}"
  event ev30(a0: I16, a1: K.S12) severity activity high format "e {} {}"
  event ev31() severity activity high format "e"
  event ev32() severity activity high id 0x60 format "e"
  sync command cmd0(a0: S8, a1: S14)
  guarded command cmd1(a0: U64, a1: I8)
  sync command cmd2()
  param prm0: I32 default 1
  param prm1: I8 default 1
  param prm2: I32 default 1
  param prm3: U16 default 1 id 0x9
  param prm4: I32 default 1
  param prm5: F32 default 1
  param prm6: I64 default 1
  param prm7: I64 default 1 id 0x15
  param prm8: I16 default 1
  param prm9: I16 default 1
  param prm10: F64 default 1
  param prm11: I8 default 1 id 0x21
  param prm12: I64 default 1
  param prm13: I64 default 1
  param prm14: I32 default 1 id 0x2A
  param prm15: U32 default 1
  param prm16: F64 default 1
  product record rec0: U16
  product record rec1: F64 array
  product record rec2: I64 array id 0x6
  product record rec3: M.AaE4 id 0x9
  product record rec4: M.AaE4
  product container cont0
  product container cont1
  product container cont2
  product container cont3
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  product container cont9
  product container cont10
  product container cont11 id 0x21
  product container cont12
  product container cont13
  product container cont14 id 0x2A
  product container cont15
  product container cont16 id 0x30
  state machine instance smi0: M.SM20
  match x0o8 with pi0
  match x0o9 with x0i6
  match x0o15 with pi0
}
}
}
interface If28 {
  guarded input port x4i0: M.N.P18
  guarded input port x4i1: [1] M.N.P18
  guarded input port x4i2: [3] M.N.P18
  guarded input port x4i3: [2] M.N.P18
  output port x4o4: [2] M.N.P18
  sync input port x4i5: M.N.P18
  import M.If26
}
module K {
constant c1 = 5
}
module M {
queued component BBC31 {
  product send port productSendOut
  product request port productRequestOut
  command recv port cmdIn
  time get port timeGetOut
  sync product recv port productRecvIn
  product get port productGetOut
  command resp port cmdResponseOut
  text event port textEventOut
  command reg port cmdRegOut
  param get port prmGetOut
  param set port prmSetOut
  telemetry port tlmOut
  event port eventOut
  state machine instance smi0: BBSM23
  telemetry ch12: M.T2 update on change
  guarded input port pi8: [1] M.N.P18
  sync command cmd5(a0: I64, a1: I64)
  telemetry ch16: F32 update on change
  internal port ip2(a0: K.S12)
  product record rec2: M.A6
  internal port ip5()
  param prm13: I8 default 1
  sync command cmd8()
  param prm16: I32 default 1
  event ev1(a0: string size 16, a1: S8) severity diagnostic format "e {} {}"
  internal port ip1(a0: S14)
  product record rec3: M.T2 array
  product record rec4: M.T2 array
  internal port ip3(a0: S8)
  product record rec12: S8
  product container cont0
  product record rec8: M.S9 array
  param prm5: I32 default 1
  sync input port pi3: M.N.P18
  telemetry ch5: I16
  guarded input port pi6: [2] M.N.P18
  param prm8: U64 default 1
  telemetry ch1: I8
  param prm15: U64 default 1
  param prm3: I16 default 1
  guarded command cmd4()
  param prm9: I8 default 1
  async input port pi4: [6] M.N.P18
  guarded command cmd3(a0: K.S12)
  sync command cmd10(a0: S8, a1: S8)
  guarded command cmd13()
  guarded command cmd6(a0: M.S3, a1: U16)
  guarded command cmd16()
  sync input port pi1: M.N.P18
  telemetry ch14: S8 update on change
  internal port ip4(a0: I16)
  telemetry ch10: S8
  async command cmd14(a0: S8, a1: U64)
  product record rec16: I64 array
  telemetry ch9: M.S9 update on change
  async command cmd7()
  param prm4: U64 default 1
  async command cmd1()
  internal port ip7()
  guarded command cmd12()
  sync command cmd9(a0: K.S12, a1: F64)
  guarded command cmd0(a0: S14)
  telemetry ch11: U32
  output port po2: [2] M.N.P18
  param prm1: I64 default 1
  product record rec13: M.AaE4 array
  sync input port pi7: M.N.P18
  telemetry ch8: U16 update on change
  output port po5: [6] M.N.P18
  async command cmd11(a0: S8)
  param prm6: I8 default 1
  param prm2: F64 default 1
  param prm14: U32 default 1
  param prm10: U32 default 1
  product record rec7: M.S9 array
  output port po0: M.N.P18
  telemetry ch7: U32
  product record rec5: M.S3 array
  event ev0(a0: U16) severity diagnostic format "e {}"
  telemetry ch13: I8 update on change
  product record rec6: U32 array
  param prm0: F64 default 1
  product container cont1
  product record rec9: S8
  product record rec10: I8
  internal port ip6(a0: S8)
  internal port ip0(a0: M.AaE4)
  event ev2(a0: K.S12) severity diagnostic format "e {}"
  param prm12: I16 default 1
  telemetry ch6: I32
  internal port ip8(a0: M.AaE4, a1: S8)
  product record rec15: M.S9 array
  product record rec11: M.S9
  sync command cmd2(a0: M.S9, a1: U64)
  product record rec1: I16
  param prm7: I64 default 1
  telemetry ch4: I64
  product record rec14: F32
  telemetry ch3: F32 update on change
  telemetry ch2: F32 update on change
  product record rec0: M.A6
  telemetry ch15: U16
  telemetry ch0: K.S12 update on change
  param prm11: U16 default 1
  state machine instance smi1: K.SM22
  async command cmd15(a0: M.AaE4, a1: bool)
}
}
module M {
constant c7 = 2
}
module M {
constant c17 = M.c13
}
include "inc.fppi"
module M {
constant BBc5 = "x"
}
module K {
instance i34: M.BBC31 base id 0x10000 queue size 10
}
module M {
dictionary constant BBc11 = 4
}
module M {
dictionary enum AaE4 { K0, K1 }
}
