constant c1 = { m8 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m7 = 2.5, m0 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m1 = 1, m6 = 2.5, m2 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m5 = 1, m3 = 1, m4 = [1,2] }
module M {
type T2 = U16
}
module K {
dictionary struct S3 { f29: [1] F64, f33: I32, f5: F32, f14: I16, f24: I64, f27: M.T2, f31: U16, f22: U32, f28: F64, f2: U32, f0: I32, f10: M.T2, f12: U64, f4: F64, f25: F64, f6: U32, f15: M.T2, f16: M.T2, f18: I8, f23: U32, f30: [1] I32, f26: [3] U64, f19: F64, f7: U64, f11: [3] U32, f3: I32, f32: F64, f9: U32, f21: I32, f17: I8, f13: I32, f1: M.T2, f20: [2] M.T2, f8: [1] U32 }
}
module M {
struct S9 { f2: I16, f1: U16, f3: I64, f0: I64, f4: K.S3 }
}
module M {
dictionary constant c10 = "x"
}
module M {
module N {
struct S12 { f3: I32, f7: U16, f8: T7, f12: U8, f14: I32, f6: U8, f30: [2] U64, f11: U16, f17: I64, f1: U16, f2: F32, f31: T7, f32: I64, f24: I64, f20: F32, f9: T7, f27: I64, f4: I8, f21: M.T11, f33: I8, f19: U64, f25: AaE6, f18: I32, f29: I16, f16: U16, f13: [2] F32, f10: M.S9, f28: I16, f0: string, f15: I32, f22: [2] I32, f23: U32, f26: [2] T7, f5: U16 }
}
}
module K {
constant c13 = AaE6.K0
}
module M {
dictionary struct S15 { f31: U8, f5: K.S3, f29: F64, f20: K.S3, f27: bool, f23: I8, f19: F32, f30: F32, f2: [1] U32, f17: U16, f26: F64, f8: I32, f16: I64, f10: I32, f21: string size 12, f4: U8, f6: F32, f9: I16, f0: M.N.E14, f28: F64, f22: U64, f3: U16, f25: I16, f12: I32, f11: I16, f13: U64, f18: F64, f24: K.S3, f7: I64, f32: U64, f1: AaE6, f14: I8, f15: I32, f33: I32 }
}
module M {
port P16(a0: I8)
}
module M {
port P18(a0: M.S4, a1: I8, a2: I64)
}
module M {
port P19(ref a0: U16, a1: F32)
}
module M {
port P20(a0: bool, a1: M.T11)
}
module M {
module N {
state machine SM22 {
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
  initial do { a0 } enter C0
  choice C0 { if g1 do { a0 } enter C1 else enter C1 }
  choice C1 { if g1 do { a0, a0 } enter S0 else enter S3 }
  state S0 { on s5 enter S1
    on s8 enter C0
    on s11 enter S5
    on s2 enter S5
    on s15 enter S3 }
  state S1 { on s5 enter S2
    on s9 if g1 enter S2
    on s4 do { a0 }
    on s11 enter C0
    on s16 do { a0 } enter S0
    initial enter Sub1
    state Sub1 }
  state S2 { on s11 enter S3 }
  state S3 { on s8 enter S4 }
  state S4 { on s6 enter S5
    on s14 if g1 enter S3
    on s5 enter S5 }
  state S5 { on s11 do { a0, a0 } enter C0
    on s10 if g1 enter S4
    on s1 do { a0 }
    on s3 do { a0, a0 } enter S5
    initial enter Sub5
    state Sub5 }
}
}
}
module M {
state machine BBSM24 {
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
  choice C0 { if g0 enter C1 else do { a1 } enter S0 }
  choice C1 { if g0 do { a0 } enter C2 else enter C4 }
  choice C2 { if g0 enter C3 else enter C4 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 enter S0 else enter S0 }
  state S0 { on s2 enter S1 }
  state S1 { on s0 enter C0
    on s14 enter S1
    on s12 do { a0, a0 } enter C2
    on s16 enter C0
    on s7 enter C1
    on s9 do { a0 } enter S1 }
}
}
module K {
state machine SM26 {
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
  initial do { a1, a0 } enter S0
  choice C0 { if g0 enter S0 else do { a1 } enter S11 }
  state S0 { on s6 enter S1
    on s7 do { a1 }
    on s3 enter S9
    on s4 do { a1 }
    on s5 enter C0
    on s2 do { a0, a0 } enter S8 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3
    on s8 enter S6
    on s2 if g0 do { a0 } enter C0
    on s4 enter C0
    on s3 do { a1 }
    on s1 enter S11 }
  state S3 { on s4 enter S4
    initial enter Sub3
    state Sub3 }
  state S4 { on s3 enter S5
    on s5 enter S2 }
  state S5 { on s8 enter S6
    on s5 enter S5
    on s1 if g0 do { a0 } enter C0
    on s3 enter C0
    on s0 do { a0 } }
  state S6 { on s0 do { a1 } enter S7
    on s7 enter C0
    on s8 do { a0 }
    on s6 do { a0 } enter C0 }
  state S7 { on s4 enter S8
    on s7 if g1 enter S8
    on s3 do { a0, a0 } enter S8
    on s1 if g0 enter S10 }
  state S8 { on s7 enter S9 }
  state S9 { on s0 enter S10 }
  state S10 { on s1 do { a0, a0 } enter S11
    on s4 enter C0
    on s3 enter S1
    on s8 do { a0 } enter C0
    initial enter Sub10
    state Sub10 }
  state S11 { on s5 do { a0 } enter C0 }
}
}
module M {
interface If27 {
  output port x0o0: [3] M.N.P21
  output port x0o1: [2] M.P16
  output port x0o2: [2] M.P19
  sync input port x0i3: M.P19
  guarded input port x0i4: [6] M.P20
}
}
module M {
module N {
interface If28 {
  output port x1o0: [1] M.P20
  output port x1o1: [2] M.P17
  output port x1o2: [3] M.P16
  guarded input port x1i3: [1] M.P20
  sync input port x1i4: M.P18
  guarded input port x1i5: [6] M.P18
  output port x1o6: [6] M.P17
  output port x1o7: [3] M.P16
  output port x1o8: [3] M.N.P21
  guarded input port x1i9: [2] M.P19
  sync input port x1i10: [3] M.P20
  guarded input port x1i11: [3] M.P16
  output port x1o12: [3] M.P19
  output port x1o13: M.P18
  output port x1o14: [2] M.P16
  guarded input port x1i15: [1] M.P17
  output port x1o16: [6] M.P20
  output port x1o17: [2] M.P16
  guarded input port x1i18: [1] M.P16
  sync input port x1i19: [3] M.P17
  output port x1o20: [1] M.P19
  output port x1o21: [2] M.P16
  output port x1o22: M.P20
  guarded input port x1i23: [2] M.N.P21
  sync input port x1i24: [3] M.N.P21
  sync input port x1i25: [3] M.P18
  guarded input port x1i26: [2] M.P20
  sync input port x1i27: [6] M.P19
  output port x1o28: [3] M.P20
  guarded input port x1i29: [3] M.N.P21
  output port x1o30: [2] M.P19
  output port x1o31: M.P20
  guarded input port x1i32: M.P16
  output port x1o33: [6] M.P17
}
}
}
module K {
active component C32 {
  product send port productSendOut
  text event port textEventOut
  time get port timeGetOut
  command recv port cmdIn
  product request port productRequestOut
  sync product recv port productRecvIn
  param get port prmGetOut
  product get port productGetOut
  param set port prmSetOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  telemetry port tlmOut
  async input port pi0: M.N.P21
  sync input port pi1: [6] M.P17
  telemetry ch0: M.T11 id 0x0 update on change
  telemetry ch1: I32
  telemetry ch2: I64 id 0x6
  telemetry ch3: M.S5 id 0x9
  telemetry ch4: M.N.E14 update on change
  telemetry ch5: I32
  event ev0() severity activity high format "e"
  event ev1(a0: I64) severity warning low format "e {}"
  event ev2(a0: M.S4) severity activity high id 0x6 format "e {}"
  event ev3() severity activity high format "e"
  event ev4() severity diagnostic format "e"
  event ev5(a0: I16, a1: M.S9) severity diagnostic id 0xF format "e {} {}"
  event ev6(a0: I8, a1: F64) severity diagnostic id 0x12 format "e {} {}"
  event ev7() severity diagnostic id 0x15 format "e"
  event ev8(a0: F32) severity diagnostic id 0x18 format "e {}"
  event ev9(a0: I64) severity activity high format "e {}"
  event ev10(a0: F64, a1: I8) severity warning low id 0x1E format "e {} {}"
  event ev11(a0: F64) severity warning low format "e {}"
  event ev12(a0: M.S5) severity activity high id 0x24 format "e {}"
  event ev13(a0: M.S5, a1: U64) severity warning low format "e {} {}"
  event ev14() severity activity high format "e"
  event ev15(a0: M.N.S12) severity diagnostic format "e {}"
  event ev16(a0: M.T2, a1: M.N.E14) severity activity high format "e {} {}"
  event ev17(a0: AaE6) severity diagnostic format "e {}"
  event ev18(a0: F32) severity activity high id 0x36 format "e {}"
  event ev19(a0: string, a1: I8) severity warning low format "e {} {}"
  event ev20(a0: I64) severity activity high id 0x3C format "e {}"
  event ev21() severity activity high id 0x3F format "e"
  event ev22(a0: M.T2) severity warning low format "e {}"
  event ev23() severity activity high format "e"
  event ev24(a0: M.S9) severity diagnostic format "e {}"
  event ev25() severity activity high format "e"
  event ev26(a0: F32) severity warning low format "e {}"
  event ev27(a0: I32, a1: I16) severity diagnostic id 0x51 format "e {} {}"
  event ev28(a0: F64) severity diagnostic format "e {}"
  event ev29() severity warning low format "e"
  event ev30(a0: I64, a1: M.T2) severity diagnostic format "e {} {}"
  event ev31(a0: F64) severity activity high format "e {}"
  event ev32(a0: M.S9, a1: M.S4) severity warning low format "e {} {}"
  event ev33() severity warning low id 0x63 format "e"
  async command cmd0(a0: string size 15, a1: bool)
  guarded command cmd1()
  sync command cmd2(a0: M.S15)
  async command cmd3(a0: string, a1: U16)
  sync command cmd4(a0: M.S9)
  async command cmd5(a0: M.S5, a1: M.N.E14)
  param prm0: I8 default 1
  param prm1: I32 default 1
  param prm2: I8 default 1
  param prm3: I64 default 1 id 0x9
  product record rec0: I8 id 0x0
  product record rec1: U16 id 0x3
  product record rec2: F64 array
  product record rec3: M.S4 array id 0x9
  product record rec4: M.T2 array id 0xC
  product record rec5: I32 array
  product record rec6: M.T11
  product record rec7: M.S4 array id 0x15
  product record rec8: string size 8
  product record rec9: M.S15
  product record rec10: U64 id 0x1E
  product record rec11: F64
  product record rec12: M.S4 array id 0x24
  product record rec13: U64 array
  product record rec14: M.S5 id 0x2A
  product record rec15: string size 9 array id 0x2D
  product record rec16: M.N.S12 id 0x30
  product record rec17: I32 array id 0x33
  product record rec18: U8
  product record rec19: M.S5 array
  product record rec20: bool
  product record rec21: M.S4 id 0x3F
  product record rec22: M.T11 array id 0x42
  product record rec23: M.S9 id 0x45
  product record rec24: U64 array id 0x48
  product record rec25: M.S5 array
  product record rec26: I64
  product record rec27: M.T11
  product record rec28: K.S3 id 0x54
  product record rec29: M.S4 array id 0x57
  product record rec30: F64 array
  product record rec31: M.S4
  product record rec32: I32 id 0x60
  product record rec33: F64 array
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13
  product container cont14
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17
  product container cont18
  product container cont19
  product container cont20 id 0x3C
  product container cont21
  product container cont22
  product container cont23
  product container cont24 id 0x48
  product container cont25 id 0x4B
  product container cont26
  product container cont27 id 0x51
  product container cont28
  product container cont29 id 0x57
  product container cont30
  product container cont31 id 0x5D
  product container cont32 id 0x60
  internal port ip0(a0: M.N.S12)
}
}
module M {
instance i37: K.C29 base id 0x40000 queue size 10 stack size 1024 priority 5
}
module K {
instance i39: K.C30 base id 0x60000
}
module M {
instance i40: K.C30 base id 0x70000
}
module K {
instance i41: K.C32 base id 0x80000 queue size 10 stack size 1024 priority 5
}
module M {
deployment topology Top43 {
  instance M.i40
  instance M.i36
  instance M.i37
  instance K.i39
  instance M.i34
  instance M.i38
  instance K.i41
  instance M.N.i35
  instance M.i42
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  command connections instance Fx.cmdDisp
  telemetry connections instance Fx.tlmDb
  param connections instance Fx.prmDb { M.i42, M.i40, K.i41, M.N.i35, M.i38, M.i36, M.i37, K.i39, M.i34 }
  time connections instance Fx.timeSrc
  event connections instance Fx.evLog
  connections G0 {
    M.i38.po0[0] -> M.i34.pi27[1]
    M.i36.po0 -> M.i36.pi4[1]
    K.i39.po0 -> M.i34.pi16
    M.i36.po2 -> M.i34.pi0[1]
    M.i37.po0[0] -> K.i41.pi1[3]
    M.i40.po0 -> M.i34.pi27[1]
    M.i42.po0 -> M.i34.pi27[1]
    M.N.i35.po0 -> M.i34.pi22
    M.i37.po2[0] -> K.i41.pi0
    M.i34.po11[0] -> M.i37.pi1
  }
  connections G1 {
    M.i34.po28[0] -> M.i34.pi25
    M.i34.po14 -> M.i34.pi24
    M.i34.po29 -> M.i36.pi3
    M.i34.po31[0] -> M.i34.pi22[1]
  }
  connections G2 {
    M.i34.po18[0] -> M.i34.pi0
    M.i34.po18 -> M.i34.pi0
    M.i34.po33 -> M.i34.pi19[2]
    M.i34.po11[1] -> M.i37.pi1
  }
  connections G3 {
    M.i34.po5 -> M.i36.pi3
    M.i34.po14[1] -> M.i34.pi24[0]
    M.i34.po23 -> M.i34.pi0
    M.i34.po9[0] -> M.i36.pi3
    M.i34.po2 -> M.i34.pi4[0]
  }
  connections G4 {
    M.i34.po32 -> M.i34.pi20
  }
  connections G5 {
    M.i34.po14 -> M.i36.pi1[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i38.ch4
      M.i34.ch25
      M.N.i35.ch26
      M.i34.ch14
      K.i39.ch8
      M.i34.ch2
    }
    packet Pk1 id 2 group 2 {
      K.i39.ch10
      K.i39.ch26
      M.i40.ch29
      M.i42.ch20
      M.i42.ch24
      M.i42.ch30
    }
    packet Pk2 id 4 group 0 {
      M.i40.ch5
      K.i41.ch1
      M.i38.ch3
      K.i39.ch4
      M.i38.ch27
      M.i40.ch15
      K.i39.ch4
    }
    packet Pk3 group 0 {
      M.N.i35.ch18
      M.i37.ch0
      M.i42.ch16
      M.i38.ch10
      M.i42.ch25
      K.i41.ch4
    }
    packet Pk4 group 2 {
      M.N.i35.ch12
      M.i42.ch9
      K.i39.ch21
      M.i38.ch5
      M.i42.ch12
      M.N.i35.ch20
    }
    packet Pk5 id 10 group 2 {
      M.N.i35.ch7
      M.i38.ch29
      M.i40.ch17
      M.i40.ch21
      M.i38.ch8
      M.i38.ch7
    }
    packet Pk6 group 1 {
      M.N.i35.ch4
      M.i42.ch17
      M.i38.ch2
      M.i38.ch9
      M.N.i35.ch15
      M.i42.ch6
    }
    packet Pk7 id 14 group 0 {
      M.i38.ch18
      M.N.i35.ch27
      M.N.i35.ch19
      M.i40.ch27
      M.i38.ch19
      M.N.i35.ch17
    }
    packet Pk8 group 1 {
      M.i34.ch6
      M.N.i35.ch10
      M.i40.ch10
      M.i40.ch2
      K.i39.ch20
      K.i41.ch0
    }
    packet Pk9 id 18 group 2 {
      M.i40.ch28
      M.N.i35.ch11
      M.i42.ch11
      K.i39.ch11
      M.N.i35.ch31
      M.N.i35.ch29
    }
    packet Pk10 group 2 {
      M.i38.ch25
      K.i39.ch23
      K.i39.ch29
      K.i41.ch5
      M.i34.ch0
      M.N.i35.ch5
    }
    packet Pk11 group 3 {
      K.i39.ch19
      M.i42.ch23
      M.i42.ch14
      M.i34.ch13
      M.i42.ch7
      M.N.i35.ch6
    }
    packet Pk12 id 24 group 2 {
      M.N.i35.ch32
      M.i38.ch21
      K.i39.ch12
      M.i42.ch18
      M.N.i35.ch30
      M.i38.ch0
    }
    packet Pk13 group 0 {
      M.i38.ch23
      M.i38.ch30
      M.i34.ch5
      M.i34.ch4
      M.N.i35.ch8
      M.N.i35.ch0
    }
    packet Pk14 group 1 {
      K.i39.ch9
      M.i34.ch29
      M.N.i35.ch16
      M.i38.ch16
      M.i34.ch7
      M.i40.ch4
    }
    packet Pk15 id 30 group 1 {
      K.i39.ch6
      K.i39.ch13
      K.i39.ch14
      M.N.i35.ch22
      M.i34.ch17
      K.i39.ch15
    }
    packet Pk16 id 32 group 3 {
      M.i38.ch14
      K.i39.ch32
      M.i38.ch26
      K.i39.ch3
      M.i38.ch17
      M.i42.ch21
    }
    packet Pk17 id 34 group 2 {
      M.i34.ch18
      M.i42.ch3
      M.i36.ch2
      M.i40.ch8
      M.i38.ch32
      M.i38.ch22
    }
    packet Pk18 group 1 {
      M.i38.ch11
      K.i39.ch18
      M.i38.ch6
      K.i39.ch0
      M.i40.ch18
      M.i34.ch19
    }
    packet Pk19 group 0 {
      M.i40.ch13
      M.i34.ch16
      M.i42.ch0
      M.i34.ch30
      M.i38.ch1
      M.i40.ch0
    }
    packet Pk20 group 1 {
      M.i42.ch15
      M.i38.ch24
      M.i34.ch21
      M.i42.ch1
      K.i39.ch16
      M.i42.ch27
    }
    packet Pk21 id 42 group 0 {
      M.i40.ch31
      M.i36.ch0
      K.i39.ch31
      M.i40.ch12
      M.i40.ch24
      K.i39.ch27
    }
    packet Pk22 group 2 {
      M.N.i35.ch28
      M.i34.ch12
      M.i40.ch3
      K.i39.ch17
      M.N.i35.ch23
      K.i41.ch2
    }
    packet Pk23 group 3 {
      M.i40.ch20
      M.i40.ch11
      M.i42.ch8
      M.i42.ch26
      M.i40.ch7
      M.N.i35.ch14
    }
    packet Pk24 id 48 group 2 {
      M.i40.ch9
      M.i34.ch32
      K.i41.ch3
      M.i42.ch29
      M.i40.ch32
      M.i34.ch22
    }
    packet Pk25 group 2 {
      M.i42.ch32
      M.i34.ch26
      M.N.i35.ch9
      M.i42.ch10
      K.i39.ch24
      M.i38.ch28
    }
    packet Pk26 id 52 group 0 {
      M.N.i35.ch13
      M.N.i35.ch3
      M.i34.ch28
      M.i42.ch5
      M.i34.ch33
      M.i40.ch30
      M.i42.ch5
    }
    packet Pk27 id 54 group 1 {
      M.i42.ch4
      M.i40.ch23
      K.i39.ch1
      M.N.i35.ch1
      M.i42.ch22
      K.i39.ch28
    }
    packet Pk28 id 56 group 3 {
      M.i40.ch19
      M.i34.ch8
      K.i39.ch2
      M.i34.ch3
      M.i37.ch1
    }
    packet Pk29 group 0 {
      M.i40.ch16
      M.i42.ch19
      M.i38.ch13
      M.i34.ch10
      M.i38.ch20
    }
    packet Pk30 group 3 {
      M.i34.ch23
      K.i39.ch30
      M.i38.ch12
      M.i40.ch1
      M.i42.ch28
      M.i38.ch12
    }
    packet Pk31 group 2 {
      M.i34.ch31
      M.i34.ch15
      M.i34.ch27
      M.i40.ch22
      K.i39.ch7
    }
    packet Pk32 group 2 {
      M.i42.ch2
      M.i34.ch1
      M.i40.ch26
      M.i38.ch15
      M.i40.ch6
    }
    packet Pk33 group 3 {
      K.i39.ch5
      M.N.i35.ch21
      K.i39.ch25
      M.i34.ch11
      M.i37.ch2
      K.i39.ch25
    }
  } omit {
    M.i42.ch31
    M.i34.ch20
    M.i36.ch1
    M.i42.ch13
    M.N.i35.ch25
    M.N.i35.ch2
    M.i40.ch25
    M.i38.ch31
    M.i40.ch14
    K.i39.ch22
    M.N.i35.ch24
    M.i34.ch24
    M.i34.ch9
  }
}
}
deployment topology Top44 {
  instance M.N.i35
  instance K.i41
  instance M.i34
  instance M.i37
  instance M.i38
  instance M.i40
  instance K.i39
  instance M.i36
  instance M.i42
  connections G0 {
    M.i38.po0 -> M.i34.pi16
    M.i36.po0 -> M.i36.pi4
    K.i39.po0 -> M.i36.pi3[0]
    M.N.i35.po0 -> M.i34.pi6
    M.i37.po2 -> M.i34.pi0
    M.i40.po0 -> M.i34.pi6
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i40.ch7
      M.i42.ch7
      M.i42.ch15
      M.N.i35.ch25
      M.i40.ch3
      K.i39.ch15
      M.i42.ch5
      K.i41.ch2
      M.i34.ch8
      M.N.i35.ch2
      K.i41.ch1
      M.i40.ch29
    }
    packet Pk1 id 2 group 3 {
      M.N.i35.ch8
      M.N.i35.ch20
      K.i39.ch12
      M.N.i35.ch4
      M.i40.ch26
      M.N.i35.ch13
      K.i39.ch10
      M.i34.ch3
      M.i40.ch25
      M.i40.ch27
      M.i40.ch31
      K.i39.ch7
      M.i40.ch27
    }
    packet Pk2 id 4 group 2 {
      M.i38.ch17
      K.i41.ch3
      M.i38.ch10
      M.i40.ch0
      M.i38.ch16
      M.N.i35.ch0
      M.N.i35.ch32
      M.i34.ch4
      M.i36.ch2
      M.i40.ch14
      K.i39.ch32
      M.i34.ch0
    }
    packet Pk3 group 3 {
      M.i42.ch25
      M.N.i35.ch11
      M.N.i35.ch5
      M.N.i35.ch23
      M.i34.ch17
      K.i39.ch14
      M.i40.ch9
      M.i34.ch6
      M.i34.ch5
      M.i38.ch22
      M.N.i35.ch9
      M.N.i35.ch14
    }
    packet Pk4 id 8 group 3 {
      M.i42.ch11
      M.i42.ch21
      M.i42.ch12
      M.i38.ch3
      K.i39.ch0
      M.i34.ch2
      M.i34.ch10
      M.i40.ch4
      M.i42.ch8
      M.i34.ch32
      K.i39.ch17
      K.i39.ch29
    }
    packet Pk5 group 3 {
      M.i38.ch12
      M.i36.ch0
      M.N.i35.ch30
      M.i38.ch6
      M.i34.ch31
      M.i42.ch3
      M.i34.ch27
      K.i39.ch27
      M.i38.ch26
      M.i34.ch15
      M.i42.ch23
      M.i40.ch11
    }
    packet Pk6 group 1 {
      M.N.i35.ch24
      M.i34.ch9
      M.i38.ch14
      M.i34.ch19
      M.i34.ch28
      M.i34.ch1
      M.N.i35.ch10
      M.i38.ch4
      M.i40.ch28
      K.i39.ch24
      M.i34.ch11
      M.N.i35.ch10
    }
    packet Pk7 id 14 group 2 {
      K.i39.ch25
      M.N.i35.ch3
      M.i38.ch24
      M.i38.ch29
      M.i40.ch21
      M.i34.ch14
      M.i42.ch19
      M.i34.ch25
      M.N.i35.ch19
      M.i38.ch31
      M.i42.ch29
    }
    packet Pk8 id 16 group 2 {
      M.i36.ch1
      K.i39.ch6
      M.i42.ch9
      M.i42.ch20
      M.i40.ch22
      M.N.i35.ch6
      K.i39.ch20
      M.i40.ch12
      M.N.i35.ch26
      M.i40.ch2
      M.i34.ch29
    }
  } omit {
    M.i34.ch18
    M.i38.ch23
    M.i40.ch1
    K.i39.ch4
    M.i34.ch23
    M.i40.ch32
    M.i40.ch17
    M.i38.ch5
    K.i39.ch30
    K.i41.ch5
    M.i42.ch0
    M.i42.ch28
    K.i39.ch13
    M.i40.ch5
    K.i39.ch31
    M.i40.ch18
    M.i38.ch21
    M.N.i35.ch27
    M.i34.ch22
    M.i37.ch2
    K.i39.ch18
    M.i42.ch2
    M.i38.ch2
    M.N.i35.ch31
    M.i34.ch20
    M.i38.ch28
    K.i39.ch3
    M.i38.ch11
    M.i37.ch1
    M.i38.ch15
    M.i38.ch1
    M.i34.ch13
    K.i39.ch19
    M.i40.ch23
    K.i39.ch26
    M.i40.ch13
    M.i40.ch20
    M.i34.ch33
    K.i39.ch28
    M.i34.ch26
    K.i39.ch21
    K.i39.ch8
    M.i42.ch10
    M.N.i35.ch12
    M.i38.ch25
    M.i42.ch13
    M.i42.ch6
    M.i37.ch0
    M.i38.ch30
    M.N.i35.ch18
    M.i38.ch9
    M.N.i35.ch28
    M.N.i35.ch29
    M.N.i35.ch21
    M.i42.ch32
    M.N.i35.ch16
    M.i40.ch19
    M.i42.ch18
    M.i42.ch24
    M.i42.ch4
    M.i38.ch19
    M.i42.ch17
    M.i40.ch6
    K.i39.ch9
    K.i39.ch1
    K.i39.ch2
    M.N.i35.ch15
    K.i39.ch23
    M.i40.ch10
    M.N.i35.ch22
    M.i38.ch13
    M.i38.ch20
    M.i34.ch7
    M.N.i35.ch1
    M.i40.ch15
    M.i40.ch30
    M.i42.ch31
    M.i34.ch21
    M.i38.ch27
    M.i42.ch14
    M.i42.ch27
    K.i39.ch22
    M.N.i35.ch17
    M.i42.ch30
    M.i34.ch12
    K.i41.ch4
    M.i38.ch8
    K.i41.ch0
    M.i42.ch22
    K.i39.ch5
    M.i42.ch26
    M.i34.ch24
    M.i40.ch8
    M.i42.ch1
    M.N.i35.ch7
    M.i34.ch30
    M.i38.ch18
    M.i38.ch32
    M.i38.ch0
    M.i42.ch16
    M.i38.ch7
    K.i39.ch11
    M.i34.ch16
    K.i39.ch16
    M.i40.ch24
    M.i40.ch16
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      M.i40.ch14
      M.i37.ch0
      M.i40.ch13
      M.i42.ch28
    }
    packet Pk1 id 2 group 0 {
      M.i42.ch17
      M.i38.ch19
      M.i42.ch24
      M.N.i35.ch16
      M.i42.ch24
    }
    packet Pk2 group 3 {
      M.i38.ch25
      K.i39.ch8
      M.N.i35.ch18
      M.i34.ch10
    }
    packet Pk3 group 1 {
      M.N.i35.ch19
      M.i38.ch23
      M.i38.ch1
    }
    packet Pk4 id 8 group 3 {
      M.i42.ch7
      K.i39.ch19
      M.i42.ch22
    }
  } omit {
    M.N.i35.ch26
    M.i38.ch22
    K.i39.ch28
    M.i42.ch14
    K.i39.ch4
    M.i42.ch29
    M.N.i35.ch12
    M.N.i35.ch9
    M.i34.ch5
    M.i42.ch16
    M.i40.ch31
    M.i38.ch6
    M.i38.ch13
    K.i39.ch22
    K.i39.ch6
    M.i40.ch12
    M.i40.ch18
    M.i38.ch3
    M.i42.ch15
    M.i34.ch29
    M.i40.ch20
    M.N.i35.ch3
    K.i41.ch5
    K.i39.ch23
    M.N.i35.ch24
    M.i40.ch24
    M.i34.ch32
    M.i42.ch10
    M.i42.ch11
    M.i42.ch9
    M.i38.ch10
    M.i42.ch27
    K.i39.ch18
    M.i34.ch24
    M.N.i35.ch21
    M.i40.ch30
    K.i41.ch2
    M.i40.ch29
    M.i38.ch0
    M.i34.ch28
    M.i40.ch15
    K.i39.ch16
    K.i39.ch15
    M.i42.ch25
    M.i42.ch32
    M.i40.ch28
    M.N.i35.ch22
    M.i40.ch16
    M.i34.ch23
    K.i39.ch3
    M.N.i35.ch13
    M.i38.ch2
    M.N.i35.ch32
    M.N.i35.ch11
    M.i34.ch19
    K.i39.ch21
    M.i38.ch11
    K.i39.ch30
    K.i39.ch25
    K.i41.ch4
    M.i34.ch15
    M.i42.ch21
    M.i34.ch0
    M.i34.ch27
    M.i42.ch5
    M.i38.ch4
    K.i39.ch12
    M.i42.ch18
    M.i34.ch26
    M.i34.ch14
    M.N.i35.ch2
    M.i40.ch7
    M.i40.ch23
    M.N.i35.ch5
    M.i34.ch17
    M.i42.ch13
    M.i42.ch8
    M.i42.ch31
    M.i34.ch31
    M.i37.ch1
    M.i38.ch27
    M.N.i35.ch25
    K.i41.ch3
    M.i40.ch25
    K.i39.ch26
    M.i34.ch7
    M.i38.ch29
    M.i40.ch10
    M.N.i35.ch23
    M.i38.ch24
    M.i38.ch31
    M.i34.ch1
    M.i40.ch11
    K.i39.ch9
    K.i41.ch1
    M.N.i35.ch27
    M.N.i35.ch28
    M.i34.ch16
    M.i34.ch33
    M.i40.ch9
    M.i42.ch0
    M.i38.ch21
    M.i42.ch26
    M.i34.ch9
    K.i39.ch13
    M.i38.ch14
    K.i39.ch7
    K.i39.ch1
    M.i38.ch30
    M.N.i35.ch7
    M.N.i35.ch15
    K.i39.ch20
    M.i42.ch23
    M.i38.ch16
    M.i40.ch17
    M.i40.ch8
    K.i39.ch31
    M.N.i35.ch14
    M.i38.ch28
    M.i40.ch5
    M.i38.ch18
    M.i38.ch5
    M.i38.ch20
    K.i39.ch5
    M.N.i35.ch6
    M.i40.ch27
    M.N.i35.ch29
    M.i34.ch3
    K.i39.ch2
    M.i34.ch22
    M.N.i35.ch17
    M.i42.ch12
    M.N.i35.ch4
    M.i38.ch26
    M.i38.ch12
    M.i34.ch12
    M.i34.ch8
    M.N.i35.ch0
    M.i34.ch13
    K.i39.ch17
    M.i38.ch15
    M.i42.ch1
    K.i39.ch24
    M.i42.ch30
    M.i34.ch25
    M.i34.ch18
    M.i40.ch22
    M.i42.ch4
    M.i40.ch2
    M.i42.ch2
    K.i39.ch14
    M.i40.ch0
    K.i39.ch29
    M.i34.ch21
    M.i34.ch4
    M.i34.ch20
    M.i34.ch2
    M.i40.ch26
    M.i34.ch11
    M.i38.ch8
    M.i42.ch19
    M.i38.ch17
    M.i36.ch0
    M.i40.ch19
    M.i40.ch4
    M.N.i35.ch30
    M.i34.ch30
    M.i42.ch20
    M.i40.ch1
    M.i40.ch32
    M.i34.ch6
    M.i42.ch6
    M.i38.ch9
    K.i39.ch11
    M.i40.ch3
    M.i42.ch3
    M.N.i35.ch31
    M.N.i35.ch20
    K.i39.ch10
    M.N.i35.ch10
    K.i39.ch32
    M.N.i35.ch1
    M.N.i35.ch8
    M.i38.ch32
    M.i36.ch2
    M.i37.ch2
    M.i38.ch7
    M.i40.ch21
    M.i36.ch1
    M.i40.ch6
    K.i41.ch0
    K.i39.ch27
    K.i39.ch0
  }
}
module M {
module N {
deployment topology Top45 {
  instance M.i37
  instance K.i41
  instance M.i34
  instance M.i40
  instance M.i38
  instance M.N.i35
  instance M.i36
  instance M.i42
  instance K.i39
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.i38.ch20
      M.i42.ch19
      K.i41.ch3
      M.i40.ch19
      M.i34.ch2
      M.i34.ch28
      M.N.i35.ch13
    }
    packet Pk1 group 3 {
      M.i34.ch7
      M.i42.ch24
      K.i39.ch25
      M.i34.ch22
      K.i39.ch17
      M.i38.ch18
      M.i34.ch4
    }
    packet Pk2 group 3 {
      M.i40.ch24
      M.i34.ch21
      K.i39.ch13
      M.i42.ch12
      M.i40.ch12
      M.i38.ch3
      M.i42.ch9
    }
    packet Pk3 group 3 {
      M.i34.ch19
      M.i40.ch20
      K.i39.ch20
      M.i40.ch4
      M.i38.ch27
      M.i34.ch26
      K.i41.ch0
    }
    packet Pk4 id 8 group 2 {
      M.i34.ch8
      M.i38.ch11
      M.i42.ch22
      M.i34.ch1
      K.i39.ch11
      K.i39.ch27
    }
    packet Pk5 id 10 group 0 {
      K.i39.ch6
      M.i38.ch19
      M.i34.ch29
      M.i34.ch32
      M.N.i35.ch12
      M.i38.ch7
      M.N.i35.ch12
    }
    packet Pk6 group 2 {
      M.i42.ch15
      M.N.i35.ch19
      M.i42.ch14
      M.N.i35.ch14
      M.i42.ch2
      K.i39.ch3
      M.N.i35.ch14
    }
    packet Pk7 group 3 {
      K.i39.ch21
      M.i42.ch28
      K.i39.ch31
      M.i38.ch1
      M.i38.ch24
      M.N.i35.ch26
    }
    packet Pk8 group 0 {
      M.i40.ch2
      M.i42.ch3
      M.i42.ch21
      M.N.i35.ch21
      M.i38.ch12
      M.i42.ch8
    }
    packet Pk9 id 18 group 0 {
      M.i34.ch30
      K.i39.ch8
      M.i42.ch4
      M.i40.ch32
      M.N.i35.ch4
      K.i39.ch7
    }
    packet Pk10 group 1 {
      M.N.i35.ch7
      K.i39.ch0
      M.i42.ch7
      M.i40.ch31
      M.i40.ch28
      M.N.i35.ch27
    }
    packet Pk11 group 3 {
      M.i38.ch4
      M.i34.ch24
      M.i42.ch1
      M.i42.ch31
      M.N.i35.ch16
      M.i34.ch14
    }
    packet Pk12 id 24 group 2 {
      M.N.i35.ch18
      M.i42.ch17
      K.i39.ch16
      M.i40.ch13
      M.i38.ch9
      M.N.i35.ch20
    }
    packet Pk13 group 1 {
      K.i39.ch26
      M.i38.ch30
      M.i34.ch16
      M.i42.ch11
      M.i42.ch29
      M.i42.ch5
    }
    packet Pk14 id 28 group 3 {
      M.i42.ch0
      M.N.i35.ch5
      M.i40.ch26
      M.i34.ch9
      M.N.i35.ch23
      K.i39.ch18
    }
    packet Pk15 id 30 group 3 {
      M.i38.ch5
      M.i42.ch20
      K.i39.ch15
      M.i40.ch9
      M.i40.ch6
      M.i38.ch6
      K.i39.ch15
    }
    packet Pk16 group 3 {
      M.i40.ch22
      M.i40.ch0
      M.i38.ch0
      M.i34.ch12
      M.i42.ch16
      M.N.i35.ch31
    }
    packet Pk17 id 34 group 2 {
      M.i40.ch15
      M.i42.ch13
      M.N.i35.ch6
      K.i39.ch12
      M.i42.ch6
      K.i41.ch1
    }
    packet Pk18 id 36 group 2 {
      M.i42.ch26
      M.i38.ch23
      M.i34.ch27
      K.i39.ch14
      M.i38.ch8
      M.i34.ch0
      M.i38.ch23
    }
    packet Pk19 id 38 group 0 {
      K.i39.ch23
      M.N.i35.ch11
      M.i40.ch27
      K.i39.ch32
      M.N.i35.ch28
      M.N.i35.ch17
    }
    packet Pk20 group 2 {
      M.i40.ch23
      M.i34.ch6
      M.i40.ch1
      M.i42.ch18
      M.i42.ch27
      M.i36.ch2
    }
    packet Pk21 group 1 {
      M.i40.ch7
      M.i36.ch1
      M.N.i35.ch8
      M.i38.ch14
      M.i34.ch17
      M.i34.ch3
    }
    packet Pk22 group 2 {
      M.i40.ch11
      M.i38.ch22
      K.i41.ch2
      M.i34.ch15
      M.i42.ch23
      M.i38.ch17
    }
    packet Pk23 group 3 {
      M.N.i35.ch3
      M.i40.ch5
      M.i34.ch18
      K.i39.ch10
      K.i39.ch1
      M.N.i35.ch30
    }
    packet Pk24 group 0 {
      M.i34.ch31
      M.i38.ch32
      M.i42.ch25
      M.i38.ch29
      M.i37.ch1
      M.N.i35.ch15
    }
    packet Pk25 group 1 {
      M.i37.ch2
      M.i34.ch33
      M.N.i35.ch32
      M.i34.ch10
      M.i38.ch10
      M.i38.ch16
    }
    packet Pk26 group 3 {
      M.i36.ch0
      K.i39.ch9
      M.i40.ch18
      M.i40.ch17
      M.i38.ch15
      M.N.i35.ch24
    }
    packet Pk27 group 3 {
      K.i39.ch2
      K.i39.ch5
      M.N.i35.ch9
      M.i40.ch14
      M.i38.ch13
      M.i40.ch3
      K.i39.ch2
    }
    packet Pk28 id 56 group 2 {
      M.i40.ch21
      M.i34.ch20
      M.i40.ch10
      M.N.i35.ch25
      K.i39.ch19
      M.N.i35.ch0
    }
    packet Pk29 group 3 {
      M.i34.ch25
      M.i42.ch32
      M.N.i35.ch10
      M.i40.ch8
      K.i39.ch24
      K.i39.ch29
    }
    packet Pk30 group 1 {
      M.i38.ch2
      K.i39.ch30
      M.i40.ch30
      M.i38.ch28
      K.i39.ch4
      M.N.i35.ch1
      M.i38.ch2
    }
    packet Pk31 group 2 {
      M.i34.ch13
      M.i37.ch0
      M.i42.ch30
      M.i38.ch25
      M.i38.ch31
      K.i39.ch28
    }
    packet Pk32 id 64 group 2 {
      M.i40.ch16
      M.i40.ch25
      M.i40.ch29
      K.i41.ch4
      M.i38.ch26
      M.N.i35.ch22
    }
    packet Pk33 id 66 group 3 {
      M.N.i35.ch29
      M.i34.ch5
      M.i42.ch10
      M.i34.ch11
      M.N.i35.ch2
      M.i38.ch21
    }
  } omit {
    M.i34.ch23
    K.i39.ch22
    K.i41.ch5
  }
}
}
}
module M {
deployment topology Top46 {
  instance M.i40
  instance K.i39
  instance M.i37
  instance M.N.i35
  instance M.i34
  instance M.i38
  instance M.i42
  instance K.i41
  instance M.i36
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  connections G0 {
    M.i37.po2 -> K.i41.pi0
    M.i38.po0 -> M.i34.pi16
    M.i34.po28 -> M.i34.pi4[0]
    M.i40.po0 -> M.i34.pi22
    M.i42.po0 -> M.i36.pi3
    M.i34.po33 -> M.i34.pi19[1]
    M.N.i35.po0 -> M.i34.pi16
    M.i34.po21 -> M.i34.pi12[0]
    M.i36.po0[0] -> K.i41.pi1
    M.i36.po2[0] -> K.i41.pi0[0]
    M.i37.po0[0] -> M.i34.pi19[0]
    K.i39.po0[0] -> M.i34.pi27
    M.i34.po9 -> M.i34.pi27[2]
  }
  connections G1 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      K.i39.ch0
    }
    packet Pk1 id 2 group 3 {
      M.i40.ch24
    }
    packet Pk2 group 0 {
      K.i39.ch22
    }
    packet Pk3 group 2 {
      M.i38.ch16
    }
    packet Pk4 id 8 group 1 {
      K.i39.ch31
    }
    packet Pk5 group 2 {
      M.i34.ch26
    }
    packet Pk6 id 12 group 0 {
      M.i38.ch17
    }
    packet Pk7 id 14 group 3 {
      K.i39.ch23
      K.i39.ch23
    }
    packet Pk8 id 16 group 0 {
      M.i38.ch0
    }
    packet Pk9 group 3 {
      M.i42.ch9
    }
    packet Pk10 group 3 {
      M.N.i35.ch22
    }
    packet Pk11 id 22 group 0 {
      
    }
    packet Pk12 id 24 group 3 {
      
    }
    packet Pk13 group 2 {
      
    }
    packet Pk14 id 28 group 2 {
      
    }
    packet Pk15 group 2 {
      
    }
    packet Pk16 id 32 group 3 {
      
    }
    packet Pk17 id 34 group 3 {
      
    }
    packet Pk18 id 36 group 3 {
      
    }
    packet Pk19 id 38 group 1 {
      
    }
    packet Pk20 id 40 group 3 {
      
    }
    packet Pk21 group 0 {
      
    }
    packet Pk22 group 3 {
      
    }
    packet Pk23 group 3 {
      
    }
    packet Pk24 id 48 group 2 {
      
    }
    packet Pk25 group 0 {
      
    }
    packet Pk26 id 52 group 1 {
      K.i39.ch31
    }
    packet Pk27 group 3 {
      
    }
    packet Pk28 id 56 group 0 {
      
    }
    packet Pk29 group 2 {
      
    }
    packet Pk30 id 60 group 0 {
      
    }
    packet Pk31 id 62 group 1 {
      
    }
    packet Pk32 id 64 group 1 {
      M.i38.ch16
    }
    packet Pk33 group 0 {
      
    }
  } omit {
    M.i42.ch22
    K.i39.ch18
    K.i41.ch1
    M.i42.ch11
    K.i39.ch28
    M.i42.ch14
    M.i40.ch2
    M.N.i35.ch1
    M.N.i35.ch32
    K.i39.ch24
    M.i38.ch13
    M.i40.ch18
    K.i41.ch4
    M.i42.ch26
    M.i34.ch3
    M.N.i35.ch17
    M.i42.ch24
    M.i42.ch17
    M.i36.ch2
    M.i38.ch25
    M.N.i35.ch9
    K.i39.ch21
    M.N.i35.ch4
    K.i39.ch9
    M.i34.ch6
    M.i42.ch25
    M.i38.ch30
    M.i42.ch20
    M.i34.ch23
    M.i40.ch1
    M.i40.ch5
    M.N.i35.ch8
    M.i38.ch22
    K.i39.ch6
    M.i34.ch15
    M.i38.ch1
    K.i39.ch17
    K.i39.ch27
    M.i42.ch6
    M.i34.ch17
    M.i38.ch26
    M.N.i35.ch21
    M.i38.ch28
    M.i38.ch29
    M.i34.ch8
    M.N.i35.ch7
    M.i34.ch31
    M.i42.ch12
    M.i40.ch19
    M.i40.ch30
    M.i38.ch7
    M.N.i35.ch15
    M.i40.ch23
    M.i38.ch18
    M.i38.ch21
    K.i39.ch29
    M.i38.ch10
    K.i39.ch15
    M.i38.ch15
    M.N.i35.ch13
    M.i40.ch11
    M.N.i35.ch6
    M.i34.ch21
    M.N.i35.ch16
    M.i34.ch32
    M.i34.ch29
    K.i41.ch0
    M.i40.ch3
    M.i34.ch14
    M.i40.ch31
    M.i40.ch15
    M.i34.ch7
    M.i40.ch20
    M.i37.ch2
    M.i42.ch15
    M.i42.ch18
    K.i39.ch12
    K.i39.ch20
    M.i34.ch11
    M.i42.ch4
    M.N.i35.ch24
    M.i34.ch5
    M.i38.ch6
    M.i42.ch5
    M.i38.ch9
    M.i42.ch3
    M.i38.ch5
    M.i37.ch0
    M.i42.ch2
    M.N.i35.ch26
    M.i38.ch20
    M.i40.ch26
    M.i38.ch4
    M.i40.ch9
    K.i39.ch10
    M.i38.ch32
    M.i40.ch0
    M.N.i35.ch18
    K.i41.ch5
    M.i42.ch8
    M.i40.ch14
    M.i42.ch27
    M.N.i35.ch10
    K.i39.ch30
    M.N.i35.ch0
    M.i34.ch9
    K.i39.ch26
    M.i40.ch25
    K.i39.ch7
    M.i38.ch24
    K.i39.ch32
    K.i41.ch3
    K.i39.ch5
    M.N.i35.ch12
    K.i39.ch3
    M.i38.ch3
    M.i34.ch24
    M.i38.ch27
    M.i34.ch19
    M.N.i35.ch20
    M.i34.ch25
    M.i34.ch18
    M.N.i35.ch2
    M.i42.ch19
    M.i38.ch8
    M.i38.ch11
    M.i42.ch21
    M.i40.ch27
    M.i36.ch1
    K.i39.ch1
    M.i34.ch27
    M.i40.ch28
    M.i38.ch19
    M.i34.ch16
    M.i42.ch32
    K.i39.ch4
    M.N.i35.ch19
    K.i41.ch2
    M.i40.ch17
    M.i34.ch1
    M.i42.ch10
    M.i34.ch20
    M.N.i35.ch3
    K.i39.ch8
    M.i40.ch22
    M.i38.ch23
    M.i40.ch32
    M.i42.ch13
    M.i36.ch0
    K.i39.ch13
    M.i40.ch13
    M.N.i35.ch28
    M.i40.ch7
    M.i42.ch23
    M.i40.ch4
    M.i42.ch29
    K.i39.ch25
    M.i34.ch33
    M.i38.ch31
    M.i40.ch21
    M.i34.ch28
    M.N.i35.ch27
    M.i38.ch2
    M.i34.ch4
    K.i39.ch11
    M.i34.ch22
    M.i34.ch13
    M.i34.ch2
    M.i42.ch7
    M.N.i35.ch31
    M.i38.ch12
    M.N.i35.ch25
    M.N.i35.ch5
    M.i34.ch30
    M.i40.ch8
    M.i40.ch16
    M.i38.ch14
    M.i40.ch10
    K.i39.ch19
    K.i39.ch2
    M.i40.ch6
    M.i42.ch31
    K.i39.ch14
    M.i42.ch16
    M.i42.ch1
    M.N.i35.ch23
    M.N.i35.ch14
    M.N.i35.ch29
    M.i42.ch0
    M.i34.ch0
    M.i40.ch29
    M.i37.ch1
    M.i40.ch12
    M.i34.ch12
    M.i34.ch10
    K.i39.ch16
    M.i42.ch30
    M.N.i35.ch11
    M.N.i35.ch30
    M.i42.ch28
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      M.i42.ch10
      M.i40.ch3
      K.i41.ch4
      M.i34.ch7
    }
    packet Pk1 id 2 group 0 {
      M.i42.ch21
      M.i38.ch12
      M.N.i35.ch8
      M.i40.ch16
      M.i42.ch21
    }
    packet Pk2 group 2 {
      M.i34.ch20
      M.i40.ch18
      M.i38.ch6
      M.i34.ch23
    }
    packet Pk3 group 0 {
      M.i37.ch0
      M.N.i35.ch16
      M.i38.ch31
      M.i34.ch3
    }
    packet Pk4 id 8 group 0 {
      M.i34.ch31
      M.N.i35.ch3
      M.i42.ch9
      M.N.i35.ch22
    }
    packet Pk5 id 10 group 2 {
      M.i38.ch23
      K.i39.ch11
      K.i39.ch7
      M.N.i35.ch10
    }
    packet Pk6 group 3 {
      M.i34.ch29
      M.i42.ch7
      M.N.i35.ch7
      K.i39.ch6
      K.i39.ch6
    }
    packet Pk7 id 14 group 0 {
      K.i39.ch15
      M.i34.ch13
      M.i38.ch29
      M.i38.ch19
    }
    packet Pk8 group 3 {
      M.i42.ch4
      M.i40.ch23
      K.i39.ch28
      M.i38.ch30
    }
    packet Pk9 id 18 group 3 {
      M.i34.ch30
      M.i34.ch19
      M.i40.ch19
    }
    packet Pk10 group 1 {
      M.i40.ch32
      M.i42.ch3
      M.N.i35.ch18
    }
    packet Pk11 id 22 group 3 {
      M.N.i35.ch17
      M.N.i35.ch32
      M.i42.ch32
    }
    packet Pk12 group 2 {
      M.N.i35.ch19
      M.i40.ch10
      M.i34.ch27
    }
    packet Pk13 id 26 group 3 {
      M.i40.ch2
      M.N.i35.ch24
      M.i42.ch19
    }
    packet Pk14 group 2 {
      M.i34.ch8
      M.N.i35.ch31
      M.i42.ch13
    }
    packet Pk15 group 0 {
      K.i39.ch20
      M.i40.ch20
      K.i39.ch13
    }
    packet Pk16 group 1 {
      M.N.i35.ch11
      K.i39.ch14
      M.i34.ch17
    }
    packet Pk17 group 0 {
      M.i40.ch15
      M.i42.ch12
      M.i34.ch11
    }
    packet Pk18 id 36 group 0 {
      M.i40.ch7
      M.i34.ch6
      M.i38.ch8
    }
    packet Pk19 group 0 {
      K.i39.ch9
      M.i40.ch14
      M.i38.ch28
    }
    packet Pk20 group 3 {
      M.i42.ch16
      K.i39.ch17
      M.i40.ch12
    }
    packet Pk21 group 1 {
      M.i34.ch4
      M.i38.ch17
      M.i40.ch9
    }
    packet Pk22 group 3 {
      K.i39.ch1
      K.i41.ch2
      M.i38.ch13
      K.i39.ch1
    }
    packet Pk23 group 1 {
      K.i39.ch10
      M.i42.ch29
      M.i40.ch11
      K.i39.ch10
    }
    packet Pk24 group 0 {
      K.i39.ch0
      M.i38.ch7
      M.N.i35.ch26
    }
    packet Pk25 group 1 {
      M.i42.ch2
      K.i39.ch18
      M.i42.ch18
    }
    packet Pk26 id 52 group 0 {
      M.i42.ch31
      M.i34.ch16
      M.i42.ch24
    }
    packet Pk27 group 0 {
      M.i40.ch31
      M.i34.ch2
      M.i34.ch5
    }
    packet Pk28 id 56 group 0 {
      M.i42.ch26
      M.N.i35.ch29
      M.i34.ch24
    }
    packet Pk29 id 58 group 2 {
      M.N.i35.ch2
      M.i38.ch18
      M.i42.ch23
    }
    packet Pk30 id 60 group 3 {
      K.i39.ch2
      M.i38.ch4
      M.N.i35.ch25
    }
    packet Pk31 id 62 group 2 {
      M.i38.ch21
      M.i42.ch0
      M.i34.ch0
    }
    packet Pk32 id 64 group 2 {
      M.i38.ch3
      M.N.i35.ch6
      K.i41.ch0
    }
    packet Pk33 group 0 {
      M.i40.ch6
      M.i34.ch14
      M.i38.ch1
    }
  } omit {
    K.i39.ch31
    M.i42.ch30
    K.i39.ch32
    M.i34.ch32
    M.i42.ch20
    M.i42.ch6
    M.i40.ch0
    M.N.i35.ch23
    M.i40.ch30
    K.i41.ch3
    M.i40.ch13
    M.i34.ch12
    M.i37.ch1
    M.i42.ch27
    K.i39.ch24
    M.i42.ch17
    M.i42.ch5
    M.i38.ch32
    M.i40.ch26
    M.i40.ch1
    M.i40.ch25
    M.i38.ch2
    K.i39.ch21
    M.i34.ch26
    M.N.i35.ch30
    M.i34.ch25
    M.N.i35.ch28
    M.N.i35.ch13
    M.i38.ch15
    M.i38.ch22
    M.N.i35.ch12
    M.N.i35.ch21
    M.i38.ch10
    K.i39.ch5
    M.i40.ch27
    M.i38.ch20
    K.i39.ch16
    M.i34.ch33
    K.i39.ch8
    M.i42.ch1
    M.N.i35.ch14
    M.i38.ch27
    M.i42.ch28
    K.i39.ch29
    M.i42.ch8
    M.i42.ch22
    M.N.i35.ch15
    M.i38.ch14
    M.N.i35.ch9
    M.i38.ch5
    M.i42.ch15
    M.N.i35.ch27
    K.i41.ch5
    M.i34.ch1
    M.i38.ch24
    M.i36.ch2
    M.i38.ch0
    M.i34.ch21
    K.i41.ch1
    M.i34.ch22
    K.i39.ch19
    M.i40.ch22
    M.i40.ch29
    M.i34.ch15
    M.i42.ch25
    M.i34.ch28
    M.i34.ch10
    K.i39.ch25
    M.i40.ch5
    K.i39.ch30
    M.i38.ch25
    M.i40.ch21
    M.N.i35.ch4
    M.i38.ch26
    M.i38.ch16
    M.i34.ch9
    M.N.i35.ch1
    K.i39.ch4
    M.i38.ch11
    M.N.i35.ch5
    M.i40.ch4
    M.i40.ch17
    M.i40.ch28
    M.i34.ch18
    M.i42.ch11
    K.i39.ch23
    K.i39.ch12
    M.i40.ch8
    K.i39.ch26
    M.N.i35.ch0
    M.N.i35.ch20
    M.i37.ch2
    M.i40.ch24
    K.i39.ch27
    K.i39.ch22
    M.i36.ch0
    M.i38.ch9
    M.i36.ch1
    M.i42.ch14
    K.i39.ch3
  }
}
}
module M {
deployment topology Top47 {
  instance K.i41
  instance M.i36
  instance M.i34
  instance M.i40
  instance K.i39
  instance M.N.i35
  instance M.i42
  instance M.i37
  instance M.i38
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry packets PS0 {
    packet Pk0 group 3 {
      K.i39.ch9
      M.i34.ch6
      M.i38.ch6
      M.i40.ch12
      M.i38.ch17
      M.i34.ch16
      M.i38.ch22
      M.N.i35.ch1
      M.N.i35.ch22
      M.i40.ch16
    }
    packet Pk1 group 3 {
      M.i42.ch11
      M.i40.ch14
      M.i42.ch20
      K.i39.ch30
      M.i38.ch13
      M.i38.ch16
      K.i41.ch3
      M.i40.ch11
      M.N.i35.ch0
    }
    packet Pk2 group 1 {
      M.i34.ch3
      M.i42.ch5
      K.i39.ch0
      K.i39.ch20
      K.i39.ch19
      M.N.i35.ch3
      M.i34.ch25
      M.i40.ch25
      K.i41.ch4
    }
    packet Pk3 id 6 group 1 {
      K.i39.ch25
      K.i39.ch8
      M.i42.ch14
      M.i38.ch2
      K.i39.ch24
      M.i42.ch21
      M.i42.ch3
      M.N.i35.ch2
      K.i39.ch12
    }
    packet Pk4 id 8 group 2 {
      M.i40.ch27
      M.i34.ch33
      M.N.i35.ch16
      K.i39.ch15
      M.i34.ch18
      M.i40.ch9
      M.i40.ch31
      M.i38.ch9
      M.i42.ch19
    }
    packet Pk5 id 10 group 2 {
      M.i40.ch4
      K.i39.ch18
      M.i34.ch14
      K.i39.ch13
      M.i40.ch32
      M.N.i35.ch15
      M.i36.ch1
      K.i39.ch16
      M.i42.ch30
    }
    packet Pk6 group 0 {
      M.i38.ch27
      M.N.i35.ch14
      M.i38.ch10
      M.i38.ch32
      K.i41.ch0
      M.i34.ch10
      M.i38.ch7
      K.i39.ch4
      K.i39.ch11
    }
    packet Pk7 group 3 {
      M.i34.ch26
      M.i38.ch18
      M.i42.ch9
      M.i42.ch32
      M.N.i35.ch24
      M.i42.ch4
      M.i34.ch0
      M.i40.ch2
      M.i34.ch31
    }
    packet Pk8 id 16 group 1 {
      M.i38.ch23
      M.i40.ch23
      M.i34.ch22
      M.i40.ch18
      M.N.i35.ch8
      M.i34.ch30
      M.i38.ch3
      M.N.i35.ch9
      M.i40.ch3
      M.i40.ch18
    }
  } omit {
    M.N.i35.ch27
    M.i42.ch8
    M.i34.ch12
    M.N.i35.ch23
    M.i40.ch19
    M.N.i35.ch4
    K.i39.ch29
    M.i42.ch17
    M.N.i35.ch6
    M.i38.ch8
    M.i34.ch23
    M.i40.ch21
    M.i38.ch31
    M.i34.ch15
    M.i42.ch18
    M.i40.ch6
    M.i40.ch24
    M.i40.ch5
    M.N.i35.ch5
    M.N.i35.ch32
    M.i42.ch26
    K.i41.ch1
    K.i39.ch2
    M.i40.ch17
    K.i41.ch2
    M.i36.ch0
    K.i39.ch26
    M.i34.ch19
    M.N.i35.ch25
    M.i40.ch26
    K.i39.ch21
    M.N.i35.ch29
    K.i39.ch17
    M.i40.ch15
    M.i34.ch29
    M.i38.ch24
    M.i37.ch2
    M.i42.ch13
    M.i42.ch10
    M.i38.ch29
    M.i40.ch1
    M.i38.ch1
    M.i38.ch30
    M.N.i35.ch21
    M.i40.ch0
    M.N.i35.ch28
    M.i38.ch14
    M.N.i35.ch10
    M.i42.ch0
    M.N.i35.ch19
    K.i39.ch27
    M.i37.ch0
    K.i39.ch7
    M.i38.ch21
    M.i40.ch7
    M.i42.ch29
    K.i39.ch23
    M.i40.ch10
    M.i36.ch2
    M.i38.ch0
    K.i39.ch3
    M.i38.ch19
    M.i42.ch2
    M.i34.ch1
    M.i40.ch22
    M.i34.ch28
    M.N.i35.ch31
    M.i34.ch7
    M.i42.ch23
    M.i42.ch25
    M.i34.ch11
    M.i40.ch20
    K.i39.ch28
    K.i39.ch10
    M.i38.ch12
    M.i42.ch28
    M.i34.ch13
    K.i39.ch6
    M.i42.ch15
    M.N.i35.ch11
    M.i38.ch11
    M.i40.ch28
    M.i34.ch27
    M.i42.ch16
    M.i34.ch9
    M.i40.ch30
    M.i42.ch24
    M.N.i35.ch26
    K.i39.ch22
    M.i38.ch5
    M.N.i35.ch12
    M.i38.ch4
    K.i39.ch14
    M.i37.ch1
    M.i34.ch5
    K.i39.ch1
    M.i40.ch13
    M.i38.ch28
    K.i39.ch32
    M.N.i35.ch7
    M.i42.ch22
    M.N.i35.ch18
    M.i34.ch24
    M.i42.ch1
    M.i34.ch32
    K.i41.ch5
    K.i39.ch31
    K.i39.ch5
    M.i34.ch2
    M.i38.ch20
    M.i38.ch15
    M.i42.ch12
    M.i40.ch29
    M.i38.ch25
    M.N.i35.ch13
    M.i34.ch4
    M.N.i35.ch30
    M.i34.ch8
    M.N.i35.ch20
    M.i34.ch21
    M.i38.ch26
    M.i42.ch7
    M.i42.ch6
    M.i40.ch8
    M.i34.ch20
    M.N.i35.ch17
    M.i42.ch31
    M.i34.ch17
    M.i42.ch27
  }
}
}
module M {
deployment topology Top48 {
  instance M.i36
  instance M.i42
  instance M.i37
  instance M.i40
  instance K.i41
  instance M.N.i35
  instance M.i34
  instance K.i39
  instance M.i38
  connections G0 {
    M.i42.po0 -> M.i34.pi27
    M.i36.po2[0] -> K.i41.pi0[0]
    K.i39.po0[0] -> M.i37.pi3
    M.N.i35.po0[0] -> M.i36.pi3
    M.i34.po7[0] -> K.i41.pi0[0]
    M.i36.po0[0] -> K.i41.pi1
    M.i38.po0[0] -> M.i34.pi27[2]
    M.i37.po0[0] -> K.i41.pi1
    M.i34.po14 -> M.i34.pi24[0]
    M.i40.po0 -> M.i34.pi6[0]
    M.i34.po31[0] -> M.i34.pi6[0]
  }
}
}
module M {
topology Top50 {
  instance M.i40
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  time connections instance Fx.timeSrc
  event connections instance Fx.evLog
  telemetry connections instance Fx.tlmDb
  connections G0 {

  }
  connections G1 {

  }
  connections G2 {

  }
  connections G3 {

  }
  connections G4 {

  }
  connections G5 {

  }
}
}
module K {
topology Top51 {
  instance M.i38
  instance K.i39
  instance M.i36
  instance M.i37
  import M.Top50
  instance M.N.i35
  instance K.i41
  instance M.i42
  instance M.i34
  instance M.i40
  connections G0 {
    M.i40.po0[0] -> M.i34.pi22[2]
    M.i42.po0[0] -> M.i36.pi3
    M.i38.po0 -> M.i34.pi16[1]
    K.i39.po0 -> M.i36.pi3
    M.i34.po2[0] -> M.i34.pi1
    M.i34.po14 -> M.i34.pi24
    M.i36.po2 -> M.i34.pi0
    M.N.i35.po0 -> M.i36.pi3
    M.i34.po5 -> M.i34.pi22
    M.i34.po21[0] -> M.i34.pi20
    M.i36.po0 -> M.i37.pi4
    M.i37.po0[0] -> M.i37.pi4
    M.i34.po31[0] -> M.i36.pi3
  }
}
}
