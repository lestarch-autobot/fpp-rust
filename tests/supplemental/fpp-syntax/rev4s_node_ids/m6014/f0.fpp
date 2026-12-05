struct S1 { f1: string size 22, f32: I16, f18: I64, f2: [1] U16, f19: U8, f27: F64, f13: I16, f0: I16, f30: F32, f28: U8, f7: U16, f5: U8, f11: [2] I16, f21: F32, f25: U16, f16: I64, f12: F32, f23: I16, f22: U32, f24: I32, f3: [2] F32, f4: I32, f20: I32, f8: F64, f17: U16, f26: U32, f29: U16, f9: U64, f6: U64, f14: [2] I64, f15: U16, f31: [3] U16, f10: [3] I64 }
module M {
port BBP5(a0: U8)
}
module K {
port P6(a0: S1, ref a1: I32, a2: I64)
}
port P8(a0: U8, ref a1: S1, ref a2: U32)
module M {
state machine SM11 {
  action a0
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  initial do { a0, a0 } enter S0
  choice C0 { if g1 enter C1 else enter S0 }
  choice C1 { if g0 enter C2 else enter C5 }
  choice C2 { if g0 do { a0, a0 } enter C3 else enter S0 }
  choice C3 { if g0 do { a0, a0 } enter C4 else enter S0 }
  choice C4 { if g1 do { a0 } enter C5 else enter C5 }
  choice C5 { if g1 enter S0 else do { a0 } enter S0 }
  state S0 { on s3 do { a0, a0 } enter C0 }
}
}
module M {
module N {
state machine AaSM12 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  initial enter S0
  choice C0 { if g0 enter C1 else enter S8 }
  choice C1 { if g1 enter C2 else enter S9 }
  choice C2 { if g0 enter C3 else enter S2 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 enter S0 else enter S3 }
  state S0 { on s2 enter S1
    initial enter Sub0
    state Sub0 }
  state S1 { on s0 enter S2
    on s2 if g1 enter S19
    on s1 enter S23 }
  state S2 { on s2 enter S3
    initial enter Sub2
    state Sub2 }
  state S3 { on s0 enter S4 }
  state S4 { on s2 enter S5
    on s0 enter S19
    on s1 enter S2 }
  state S5 { on s0 enter S6
    on s1 enter S30 }
  state S6 { on s1 enter S7 }
  state S7 { on s0 enter S8
    on s2 if g1 enter S3
    on s1 if g0 enter C3 }
  state S8 { on s0 enter S9
    initial enter Sub8
    state Sub8 }
  state S9 { on s1 enter S10
    on s2 if g0 enter S14
    initial enter Sub9
    state Sub9 }
  state S10 { on s0 enter S11
    initial enter Sub10
    state Sub10 }
  state S11 { on s0 enter S12 }
  state S12 { on s2 enter S13 }
  state S13 { on s0 enter S14 }
  state S14 { on s2 enter S15
    on s0 enter C1
    on s1 if g0 enter C4 }
  state S15 { on s2 enter S16
    on s0 enter C3 }
  state S16 { on s2 enter S17 }
  state S17 { on s0 enter S18 }
  state S18 { on s1 enter S19 }
  state S19 { on s0 enter S20
    on s1 if g0 enter S21
    on s2 enter S26 }
  state S20 { on s1 enter S21
    on s0 enter S25 }
  state S21 { on s2 enter S22 }
  state S22 { on s0 enter S23
    on s2 enter C3
    on s1 enter C1
    initial enter Sub22
    state Sub22 }
  state S23 { on s2 enter S24
    on s1 enter S6 }
  state S24 { on s1 enter S25
    on s2 enter S14
    on s0 if g1 enter S22 }
  state S25 { on s0 enter S26 }
  state S26 { on s1 enter S27 }
  state S27 { on s1 enter S28
    on s2 enter C4
    on s0 if g0 enter S20 }
  state S28 { on s2 enter S29 }
  state S29 { on s0 enter S30
    on s1 enter S2
    on s2 if g1 enter S30 }
  state S30 { on s0 enter S31 }
  state S31 { on s2 enter S32
    on s0 enter S30
    on s1 enter C3 }
  state S32 { on s2 enter C0
    on s1 enter S11 }
}
}
}
module K {
interface If15 {
  output port x1o0: [1] K.P6
  output port x1o1: [1] K.P6
  output port x1o2: [6] P8
  output port x1o3: [1] M.BBP5
  output port x1o4: [3] P8
  sync input port x1i5: [6] M.N.P4
  output port x1o6: K.P6
  output port x1o7: [6] M.BBP5
  guarded input port x1i8: [3] K.P7
  guarded input port x1i9: M.N.P4
  guarded input port x1i10: M.N.P4
  output port x1o11: M.N.P4
  guarded input port x1i12: [1] P8
  output port x1o13: [3] K.P7
  guarded input port x1i14: [6] K.P7
  output port x1o15: [2] P8
  output port x1o16: [6] K.P7
  output port x1o17: [3] P8
  sync input port x1i18: [1] M.N.P4
  output port x1o19: [6] K.P7
  output port x1o20: M.BBP5
  sync input port x1i21: [3] K.P6
  sync input port x1i22: [3] M.BBP5
  output port x1o23: M.N.P4
  output port x1o24: [2] M.N.P4
  sync input port x1i25: [1] P8
  sync input port x1i26: M.N.P4
  guarded input port x1i27: [6] K.P7
  sync input port x1i28: [2] P8
  output port x1o29: M.BBP5
  guarded input port x1i30: [2] P8
  sync input port x1i31: M.N.P4
  output port x1o32: [3] K.P7
}
}
module M {
interface If17 {

}
}
module M {
interface If18 {
  sync input port x4i0: [2] M.N.P4
  output port x4o3: M.BBP5
  output port x4o1: K.P7
  sync input port x4i2: [6] M.N.P4
  output port x4o3: M.BBP5
  output port x4o4: [2] M.N.P4
  guarded input port x4i5: [6] P8
  sync input port x4i6: [6] K.P7
  output port x4o7: [1] M.N.P4
  sync input port x4i8: K.P7
}
}
module M {
interface If19 {
  output port x5o0: M.N.P4
  sync input port x5i1: K.P6
  output port x5o2: [2] M.N.P4
  output port x5o3: [2] M.N.P4
  guarded input port x5i4: [3] M.BBP5
}
}
module M {
passive component C22 {
  time get port timeGetOut
  product request port productRequestOut
  param get port prmGetOut
  text event port textEventOut
  param set port prmSetOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  command reg port cmdRegOut
  product get port productGetOut
  event port eventOut
  command recv port cmdIn
  product send port productSendOut
  telemetry port tlmOut
  output port po0: [2] M.BBP5
  guarded input port pi1: [3] M.BBP5
  guarded input port pi2: [1] P8
  guarded input port pi3: [1] P8
  output port po4: [3] M.N.P4
  output port po5: [2] K.P6
  guarded input port pi6: [3] K.P7
  sync input port pi7: [6] K.P6
  output port po8: [1] M.N.P4
  guarded input port pi9: [6] P8
  output port po10: [2] K.P6
  output port po11: [2] M.BBP5
  output port po12: [6] M.BBP5
  output port po13: [2] M.BBP5
  output port po14: [6] M.N.P4
  output port po15: [6] M.N.P4
  sync input port pi16: [2] K.P6
  output port po17: [2] K.P6
  guarded input port pi18: [2] M.N.P4
  sync input port pi19: [3] M.N.P4
  guarded input port pi20: [3] K.P6
  sync input port pi21: M.BBP5
  guarded input port pi22: [2] K.P6
  sync input port pi23: K.P6
  sync input port pi24: K.P7
  guarded input port pi25: [3] K.P7
  sync input port pi26: [2] M.BBP5
  output port po27: M.N.P4
  guarded input port pi28: [2] K.P7
  sync input port pi29: [6] K.P7
  output port po30: [2] K.P7
  output port po31: [2] M.N.P4
  guarded input port pi32: [2] P8
  sync input port pi33: [6] M.BBP5
  import M.If19
  import K.If14
  telemetry ch0: I8 update on change
  telemetry ch1: M.BBA3 id 0x3 update on change
  telemetry ch2: U8 id 0x6 update on change
  telemetry ch3: I32 id 0x9 update on change
  telemetry ch4: I64 update on change
  telemetry ch5: S1
  telemetry ch6: M.E2 id 0x12
  telemetry ch7: S1 update on change
  telemetry ch8: U32 id 0x18
  telemetry ch9: U32 id 0x1B update on change
  telemetry ch10: M.E2 update on change
  telemetry ch11: I32 update on change
  telemetry ch12: M.E2
  telemetry ch13: F32 id 0x27 update on change
  telemetry ch14: M.E2
  telemetry ch15: I64
  telemetry ch16: I64 update on change
  telemetry ch17: M.E2 id 0x33
  telemetry ch18: M.BBA3
  telemetry ch19: U32 id 0x39 update on change
  telemetry ch20: S1 update on change
  telemetry ch21: U32
  telemetry ch22: I16
  telemetry ch23: F32 id 0x45
  telemetry ch24: M.BBA3
  telemetry ch25: F32
  telemetry ch26: U8 update on change
  telemetry ch27: M.BBA3 id 0x51
  telemetry ch28: M.E2 id 0x54 update on change
  telemetry ch29: S1 id 0x57 update on change
  telemetry ch30: M.E2 id 0x5A update on change
  telemetry ch31: U64
  telemetry ch32: U16 update on change
  event ev0(a0: U64) severity activity high id 0x0 format "e {}"
  event ev1() severity activity high id 0x3 format "e"
  event ev2(a0: M.E2) severity activity high id 0x6 format "e {}"
  event ev3(a0: M.E2, a1: S1) severity diagnostic format "e {} {}"
  event ev4(a0: S1, a1: U16) severity diagnostic format "e {} {}"
  event ev5() severity warning low id 0xF format "e"
  event ev6() severity activity high format "e"
  event ev7(a0: F64) severity activity high format "e {}"
  event ev8() severity diagnostic id 0x18 format "e"
  event ev9(a0: M.BBA3) severity activity high format "e {}"
  event ev10(a0: M.E2, a1: I8) severity diagnostic id 0x1E format "e {} {}"
  event ev11() severity activity high id 0x21 format "e"
  event ev12(a0: M.E2) severity activity high id 0x24 format "e {}"
  event ev13() severity diagnostic format "e"
  event ev14() severity warning low format "e"
  event ev15() severity warning low format "e"
  event ev16(a0: M.E2) severity warning low id 0x30 format "e {}"
  event ev17(a0: M.E2) severity diagnostic format "e {}"
  event ev18(a0: M.BBA3, a1: S1) severity activity high id 0x36 format "e {} {}"
  event ev19() severity warning low format "e"
  event ev20() severity diagnostic id 0x3C format "e"
  event ev21() severity diagnostic format "e"
  event ev22(a0: I64) severity activity high format "e {}"
  event ev23() severity diagnostic id 0x45 format "e"
  event ev24(a0: M.E2) severity activity high id 0x48 format "e {}"
  event ev25(a0: M.BBA3) severity activity high id 0x4B format "e {}"
  event ev26(a0: M.E2) severity warning low format "e {}"
  event ev27() severity activity high format "e"
  event ev28(a0: M.E2, a1: string size 26) severity diagnostic id 0x54 format "e {} {}"
  event ev29(a0: M.BBA3) severity warning low format "e {}"
  event ev30(a0: M.E2) severity warning low id 0x5A format "e {}"
  event ev31(a0: M.BBA3) severity warning low format "e {}"
  event ev32(a0: U8) severity warning low format "e {}"
  sync command cmd0(a0: U16)
  guarded command cmd1(a0: S1, a1: U32)
  sync command cmd2(a0: M.E2, a1: U16)
  param prm0: I16 default 1
  param prm1: I8 default 1 id 0x3
  param prm2: F32 default 1
  param prm3: U32 default 1 id 0x9
  param prm4: U16 default 1 id 0xC
  param prm5: I32 default 1
  param prm6: I8 default 1 id 0x12
  param prm7: U32 default 1 id 0x15
  param prm8: I64 default 1
  param prm9: I16 default 1
  param prm10: I32 default 1
  param prm11: U16 default 1 id 0x21
  param prm12: I64 default 1
  param prm13: I64 default 1 id 0x27
  param prm14: I32 default 1 id 0x2A
  param prm15: I32 default 1 id 0x2D
  param prm16: I8 default 1
  param prm17: I32 default 1
  param prm18: U8 default 1 id 0x36
  param prm19: I64 default 1
  param prm20: F32 default 1
  param prm21: I16 default 1 id 0x3F
  param prm22: F64 default 1 id 0x42
  param prm23: I8 default 1 id 0x45
  param prm24: U16 default 1
  param prm25: F32 default 1 id 0x4B
  param prm26: I16 default 1 id 0x4E
  param prm27: U64 default 1
  param prm28: U32 default 1
  param prm29: U8 default 1
  param prm30: U64 default 1 id 0x5A
  param prm31: I8 default 1
  param prm32: I32 default 1
  product record rec0: U8 id 0x0
  product record rec1: S1 id 0x3
  product record rec2: I8
  product record rec3: U32 array
  product record rec4: F32
  product record rec5: M.E2 array
  product record rec6: U32
  product record rec7: S1
  product record rec8: I16 array
  product record rec9: S1 array
  product record rec10: I16 array
  product record rec11: U8 id 0x21
  product record rec12: M.E2 id 0x24
  product record rec13: M.E2 id 0x27
  product record rec14: S1 id 0x2A
  product record rec15: U8 array id 0x2D
  product record rec16: M.BBA3 id 0x30
  product record rec17: M.E2 array
  product record rec18: M.BBA3 id 0x36
  product record rec19: M.BBA3 array id 0x39
  product record rec20: bool
  product record rec21: S1 array
  product record rec22: M.BBA3 id 0x42
  product record rec23: U16
  product record rec24: M.E2
  product record rec25: F32 id 0x4B
  product record rec26: string size 19
  product record rec27: M.E2 id 0x51
  product record rec28: M.BBA3 id 0x54
  product record rec29: F64 id 0x57
  product record rec30: F64
  product record rec31: U16
  product record rec32: U8 array
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18
  product container cont19
  product container cont20 id 0x3C
  product container cont21
  product container cont22
  product container cont23 id 0x45
  product container cont24
  product container cont25 id 0x4B
  product container cont26
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29
  product container cont30
  product container cont31 id 0x5D
  product container cont32
}
}
instance i23: M.C22 base id 0x10000
module M {
instance i24: M.C20 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module K {
instance i25: M.C20 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module M {
instance i27: M.BBC21 base id 0x50000 queue size 10
}
module M {
instance Aai28: M.BBC21 base id 0x60000 queue size 10
}
module K {
instance i31: M.BBC21 base id 0x90000 queue size 10
}
module M {
instance i32: M.BBC21 base id 0xA0000 queue size 10
}
instance i33: M.BBC21 base id 0xB0000 queue size 10
module M {
module N {
deployment topology Top35 {
  instance i33
  instance M.N.i30
  instance M.Aai28
  instance M.i34
  instance K.i31
  instance M.i24
  instance i23
  instance M.i26
  instance M.i27
  instance M.i32
  instance K.i25
  instance M.Aai29
  connections G0 {
    M.i34.po1[0] -> M.Aai29.x0i14
    K.i31.x0o12[0] -> M.i26.pi1
    K.i31.x0o21 -> i33.x1i8
    i23.x0o21 -> M.i27.x1i8
    M.i32.x1o16 -> M.i26.x0i14
    M.Aai29.x0o12[0] -> M.i27.pi1
    M.Aai29.x1o32[0] -> M.Aai28.x1i14[1]
    K.i31.po7 -> M.Aai29.pi2
    M.Aai28.x0o18[0] -> K.i31.pi0
    M.Aai28.x0o23[0] -> M.i27.x1i10
    M.Aai29.x1o29 -> M.Aai28.x0i8
    K.i31.x0o10[0] -> M.i32.pi6[1]
    M.Aai28.x0o3[0] -> M.i26.x0i14
    M.N.i30.po1 -> M.i27.x1i27[5]
    M.i27.x1o4[0] -> i33.x0i26[1]
    M.i27.x1o7 -> M.i26.pi6
    M.i26.x1o17[0] -> M.i26.x1i12
    K.i25.po1 -> i33.x0i14
    M.N.i30.po4 -> M.i32.x0i8
    i23.x5o2[0] -> M.i26.x0i17[0]
    M.i27.x1o32 -> M.i32.x0i16[0]
    M.Aai28.x1o13[0] -> M.N.i30.pi3
    M.i24.po0[0] -> i23.pi7
    i23.po30 -> i23.x0i16
    i23.x0o15[0] -> M.Aai29.x1i21
    M.Aai28.x1o4 -> i33.x0i26
    M.i32.x1o0[0] -> K.i31.x0i0[0]
    i33.x0o5[0] -> M.Aai28.x1i9[0]
    M.Aai28.x1o0 -> i23.pi16[0]
    i23.x0o5[0] -> K.i31.x0i31
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      i33.ch1
      M.i24.ch15
      M.i32.ch13
      M.N.i30.ch15
      M.Aai29.ch2
      K.i25.ch7
    }
    packet Pk1 id 2 group 2 {
      K.i25.ch11
      M.N.i30.ch0
      i23.ch24
      i23.ch22
      M.Aai29.ch31
      M.Aai28.ch4
    }
    packet Pk2 id 4 group 1 {
      K.i25.ch16
      K.i25.ch32
      K.i25.ch9
      K.i31.ch27
      M.N.i30.ch31
      M.N.i30.ch30
    }
    packet Pk3 id 6 group 3 {
      M.N.i30.ch22
      M.i32.ch26
      M.Aai29.ch10
      K.i25.ch21
      i23.ch23
      M.i26.ch29
    }
    packet Pk4 id 8 group 0 {
      i23.ch21
      i33.ch8
      M.i32.ch20
      i23.ch10
      M.i27.ch7
      M.i27.ch11
    }
    packet Pk5 id 10 group 0 {
      K.i31.ch10
      M.i34.ch10
      M.i27.ch6
      K.i25.ch4
      M.i26.ch3
      i33.ch28
    }
    packet Pk6 id 12 group 2 {
      i33.ch11
      i23.ch5
      M.i26.ch14
      M.i26.ch19
      M.i32.ch0
      M.Aai29.ch15
    }
    packet Pk7 group 3 {
      M.i24.ch20
      i33.ch23
      M.i26.ch10
      M.Aai28.ch17
      M.Aai28.ch30
      M.i32.ch14
    }
    packet Pk8 id 16 group 3 {
      i23.ch1
      i33.ch0
      M.i27.ch8
      M.i34.ch14
      i33.ch31
      i33.ch17
    }
    packet Pk9 id 18 group 0 {
      M.i32.ch3
      K.i25.ch1
      K.i25.ch30
      M.i32.ch28
      M.i24.ch23
      M.Aai29.ch5
    }
    packet Pk10 id 20 group 3 {
      M.i24.ch21
      i23.ch7
      M.i26.ch32
      M.i34.ch16
      M.N.i30.ch8
      M.Aai29.ch7
    }
    packet Pk11 group 0 {
      K.i31.ch4
      M.N.i30.ch19
      M.i24.ch3
      M.i24.ch31
      i23.ch8
      K.i31.ch16
    }
    packet Pk12 id 24 group 2 {
      M.i26.ch8
      M.Aai28.ch23
      M.Aai28.ch29
      M.Aai29.ch29
      K.i25.ch6
      M.i24.ch0
    }
    packet Pk13 id 26 group 3 {
      M.Aai29.ch4
      M.Aai29.ch9
      M.i32.ch4
      M.Aai29.ch17
      K.i25.ch3
      K.i31.ch8
    }
    packet Pk14 group 1 {
      M.i27.ch21
      i23.ch25
      M.i24.ch26
      K.i25.ch18
      i23.ch12
      M.i27.ch25
    }
    packet Pk15 group 2 {
      K.i25.ch20
      M.i26.ch13
      M.i27.ch9
      K.i25.ch8
      M.Aai28.ch18
      K.i31.ch29
    }
    packet Pk16 group 3 {
      K.i25.ch13
      K.i25.ch31
      M.Aai29.ch19
      M.N.i30.ch27
      M.i24.ch9
      M.i32.ch23
    }
    packet Pk17 id 34 group 1 {
      M.i26.ch7
      M.i24.ch24
      M.i27.ch17
      M.Aai28.ch20
      M.Aai28.ch6
      M.i27.ch31
    }
    packet Pk18 group 3 {
      K.i31.ch17
      M.i34.ch4
      K.i31.ch3
      K.i31.ch5
      M.i32.ch8
      i33.ch4
    }
    packet Pk19 group 1 {
      M.i34.ch6
      M.i32.ch19
      M.N.i30.ch23
      K.i25.ch29
      i33.ch14
      i23.ch2
    }
    packet Pk20 group 1 {
      M.i24.ch12
      K.i25.ch27
      M.Aai29.ch32
      M.Aai28.ch25
      i23.ch20
      M.i34.ch29
    }
    packet Pk21 group 3 {
      M.i27.ch1
      M.i27.ch3
      K.i25.ch0
      M.i32.ch15
      M.Aai29.ch20
      M.i26.ch12
      M.Aai29.ch20
    }
    packet Pk22 group 0 {
      M.i27.ch23
      M.i34.ch13
      M.i32.ch1
      K.i31.ch15
      K.i31.ch12
      M.i34.ch32
    }
    packet Pk23 group 0 {
      i33.ch6
      M.i27.ch19
      K.i31.ch26
      K.i31.ch7
      K.i25.ch19
      i23.ch18
    }
    packet Pk24 id 48 group 0 {
      i23.ch32
      M.i24.ch18
      M.i34.ch19
      M.i24.ch10
      M.N.i30.ch4
      M.Aai29.ch0
      M.i24.ch18
    }
    packet Pk25 group 3 {
      M.N.i30.ch20
      M.Aai28.ch13
      K.i25.ch24
      i23.ch3
      M.i24.ch25
      M.Aai28.ch12
    }
    packet Pk26 group 2 {
      M.N.i30.ch6
      M.i26.ch16
      i23.ch26
      i33.ch21
      M.i24.ch22
      M.i27.ch14
    }
    packet Pk27 group 1 {
      i23.ch4
      M.i34.ch15
      M.Aai28.ch24
      M.i26.ch20
      M.Aai28.ch3
      i33.ch27
    }
    packet Pk28 group 3 {
      M.Aai29.ch26
      M.i34.ch26
      K.i31.ch28
      i33.ch25
      i23.ch15
      M.i26.ch4
    }
    packet Pk29 group 3 {
      i33.ch24
      M.N.i30.ch24
      M.Aai28.ch5
      M.i32.ch9
      i33.ch30
      M.Aai29.ch28
    }
    packet Pk30 id 60 group 1 {
      K.i25.ch2
      M.N.i30.ch25
      i23.ch13
      M.Aai29.ch3
      M.i26.ch25
      i23.ch30
    }
    packet Pk31 group 2 {
      K.i31.ch6
      M.i32.ch2
      M.i24.ch28
      M.Aai28.ch10
      M.i27.ch22
    }
    packet Pk32 group 1 {
      M.i27.ch15
      M.i26.ch18
      M.N.i30.ch29
      M.Aai28.ch26
      M.Aai29.ch30
    }
  } omit {
    M.i34.ch23
    M.Aai28.ch0
    M.Aai28.ch27
    M.N.i30.ch12
    M.i34.ch24
    M.i32.ch22
    M.Aai29.ch27
    M.i24.ch8
    i33.ch16
    K.i25.ch23
    M.i27.ch12
    K.i31.ch13
    M.i34.ch31
    M.i34.ch5
    M.N.i30.ch11
    M.i34.ch27
    i33.ch7
    M.i24.ch4
    M.Aai29.ch11
    M.i32.ch16
    M.i32.ch21
    i23.ch0
    M.i34.ch20
    M.i27.ch20
    M.Aai28.ch32
    K.i31.ch14
    K.i25.ch5
    K.i31.ch1
    M.i32.ch29
    K.i31.ch30
    i33.ch26
    M.i26.ch22
    M.i24.ch27
    M.i27.ch10
    M.i34.ch8
    M.i32.ch5
    i33.ch15
    K.i31.ch0
    M.i32.ch25
    i23.ch28
    M.i24.ch6
    M.i27.ch27
    M.N.i30.ch32
    M.i27.ch5
    M.i26.ch30
    M.N.i30.ch9
    M.i34.ch25
    M.Aai29.ch14
    M.Aai28.ch21
    M.i27.ch26
    i33.ch29
    M.i26.ch0
    M.i32.ch7
    M.i26.ch9
    K.i31.ch25
    M.Aai29.ch8
    i23.ch9
    i33.ch12
    i23.ch6
    M.i24.ch5
    M.Aai29.ch24
    M.i34.ch22
    i33.ch2
    M.i34.ch18
    M.Aai29.ch6
    M.i24.ch30
    M.Aai29.ch13
    M.Aai29.ch12
    K.i31.ch9
    M.i32.ch31
    M.N.i30.ch13
    M.i26.ch6
    M.i24.ch17
    M.i24.ch29
    K.i25.ch10
    M.N.i30.ch18
    M.i34.ch12
    M.i27.ch2
    K.i31.ch22
    i23.ch11
    K.i31.ch2
    i23.ch16
    i33.ch3
    i23.ch19
    M.i26.ch2
    M.i32.ch18
    M.Aai29.ch25
    K.i31.ch24
    M.i27.ch18
    M.i32.ch11
    M.N.i30.ch3
    M.i27.ch0
    M.i27.ch4
    K.i25.ch15
    M.i27.ch29
    M.i34.ch2
    M.i26.ch26
    M.Aai28.ch1
    M.i32.ch27
    M.i26.ch5
    i23.ch14
    M.i27.ch32
    M.Aai29.ch1
    i33.ch19
    M.i24.ch19
    M.N.i30.ch10
    M.i27.ch13
    M.i34.ch1
    K.i25.ch22
    M.Aai29.ch23
    M.i34.ch7
    M.i34.ch21
    K.i31.ch32
    M.Aai28.ch9
    M.i24.ch32
    M.N.i30.ch7
    K.i31.ch31
    M.i34.ch11
    K.i31.ch20
    M.Aai28.ch15
    M.i26.ch31
    M.i26.ch17
    M.i26.ch24
    M.i34.ch9
    M.i27.ch30
    M.i24.ch7
    M.N.i30.ch21
    M.i24.ch13
    M.Aai28.ch7
    M.Aai28.ch28
    M.i34.ch30
    K.i25.ch25
    K.i25.ch14
    i33.ch9
    M.N.i30.ch28
    M.i32.ch6
    K.i31.ch19
    i23.ch27
    M.i27.ch28
    M.Aai28.ch11
    M.i24.ch16
    K.i31.ch23
    M.N.i30.ch16
    M.i26.ch23
    M.Aai29.ch18
    K.i31.ch21
    K.i31.ch18
    i33.ch10
    M.Aai28.ch19
    M.i32.ch17
    K.i25.ch12
    M.N.i30.ch14
    M.Aai28.ch16
    M.i24.ch14
    M.i34.ch17
    M.i32.ch12
    K.i25.ch17
    M.Aai28.ch14
    M.Aai28.ch2
    i33.ch13
    M.Aai29.ch22
    M.i26.ch28
    M.i26.ch15
    M.i34.ch28
    M.i26.ch27
    M.N.i30.ch1
    i23.ch29
    M.Aai29.ch21
    M.i27.ch24
    M.Aai28.ch8
    M.i34.ch0
    M.i24.ch1
    i33.ch18
    M.i34.ch3
    M.i32.ch30
    M.Aai28.ch22
    M.i32.ch24
    M.N.i30.ch5
    i33.ch5
    i23.ch31
    M.N.i30.ch2
    M.Aai28.ch31
    K.i25.ch26
    i23.ch17
    M.i32.ch32
    i33.ch20
    M.i24.ch11
    K.i31.ch11
    M.Aai29.ch16
    K.i25.ch28
    M.N.i30.ch26
    M.i26.ch11
    M.i24.ch2
    M.i32.ch10
    M.i26.ch21
    i33.ch32
    M.i26.ch1
    i33.ch22
    M.N.i30.ch17
    M.i27.ch16
  }
}
}
}
module K {
topology Top36 {
  instance M.Aai28
  instance M.i24
  instance K.i31
  instance K.i25
  instance M.i32
  instance M.i34
  instance M.i26
  instance i23
  instance i33
  instance M.Aai29
  instance M.N.i30
  instance M.i27
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  event connections instance Fx.evLog
  connections G0 {
    K.i31.x1o29[0] -> i23.x5i4[1]
    i23.x0o9 -> M.i26.x0i0
    M.i24.po1[0] -> i33.x0i32[1]
    K.i25.po4 -> M.i27.x1i22
    M.i32.x1o19[0] -> M.i32.x1i8[2]
    i23.po30 -> M.Aai28.x0i11
    M.i27.x0o21 -> M.i26.x0i32[1]
    M.i34.po0[0] -> M.Aai28.x0i0
    M.i34.po4 -> i23.pi26
    M.Aai29.x0o10[0] -> M.i32.x0i8
    M.i24.po4[0] -> M.Aai29.x1i22
    M.i32.x1o29 -> i23.pi1
    M.i26.x1o7 -> M.i27.pi0
    M.Aai29.x0o24 -> i23.x0i0
    M.N.i30.po4 -> M.i27.pi10
    i33.x1o24 -> M.i26.x1i18[0]
    i23.x0o27 -> i23.x0i14
    M.Aai28.x0o24[0] -> i23.pi20[2]
    K.i25.po1 -> M.Aai29.x1i27[4]
    K.i31.x1o7 -> M.Aai28.pi10
    M.i32.po8[0] -> i33.x1i8[0]
    i33.x1o0 -> i23.x0i0
    M.i34.po0[1] -> i33.x1i21
    M.Aai28.x0o9 -> M.i27.x1i21
    M.Aai28.x0o18 -> M.i26.pi6
    M.i27.x1o1 -> M.Aai28.x1i21
    M.Aai28.x1o32 -> M.i26.x0i16
    M.N.i30.po1[0] -> i23.x0i16[1]
    M.i34.po0 -> K.i31.x0i0
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.Aai28.ch12
      M.i27.ch18
      i33.ch14
      M.N.i30.ch31
      M.i32.ch11
      K.i31.ch32
      M.i27.ch17
      i23.ch6
      M.i24.ch30
      M.Aai28.ch32
      M.Aai28.ch21
      i33.ch23
      K.i25.ch17
      M.Aai29.ch0
      M.Aai28.ch0
      M.i27.ch11
      K.i31.ch17
      M.i24.ch1
      M.i32.ch13
      M.Aai29.ch25
      M.i27.ch8
      M.i24.ch4
      i33.ch25
      M.i32.ch20
      M.i27.ch9
      M.i32.ch24
      M.Aai29.ch20
      M.i34.ch6
      K.i31.ch12
      i23.ch11
      K.i31.ch8
      M.i24.ch24
      M.N.i30.ch7
      M.i27.ch32
      K.i25.ch10
      M.Aai29.ch32
      M.i24.ch27
      M.i26.ch13
      M.N.i30.ch10
      M.i27.ch27
      i23.ch8
      M.Aai28.ch19
      M.Aai29.ch11
      M.Aai28.ch4
      i23.ch24
      M.Aai29.ch14
      M.i24.ch18
      M.i27.ch5
      M.i24.ch22
      K.i25.ch23
      K.i31.ch21
      M.N.i30.ch9
      M.i24.ch16
      M.i24.ch11
      M.N.i30.ch22
      i23.ch15
      M.i24.ch0
      M.i34.ch17
      M.i26.ch15
      M.i24.ch25
      M.i27.ch30
      M.Aai29.ch27
      M.i24.ch26
      M.i34.ch15
      M.i27.ch26
      i33.ch7
      M.N.i30.ch4
      M.i34.ch18
      K.i31.ch28
      M.N.i30.ch21
      K.i31.ch2
      i23.ch4
      i23.ch2
      K.i25.ch13
      M.N.i30.ch26
      M.i34.ch31
      M.i34.ch8
      M.i32.ch30
      K.i31.ch7
      i33.ch31
      M.i32.ch22
      M.N.i30.ch14
      M.i34.ch29
      i23.ch9
      M.i26.ch4
      M.i32.ch32
      i33.ch0
      M.i27.ch3
      M.Aai29.ch6
      M.i26.ch3
      M.Aai29.ch2
      M.i27.ch1
      M.Aai29.ch13
      M.i26.ch25
      K.i31.ch18
      M.N.i30.ch19
      i23.ch3
      K.i31.ch14
      M.i24.ch19
      M.i26.ch1
      M.i26.ch24
    }
    packet Pk1 group 3 {
      K.i31.ch4
      K.i31.ch24
      M.i27.ch10
      i33.ch20
      M.Aai28.ch28
      M.Aai29.ch15
      K.i25.ch11
      M.i34.ch20
      M.i27.ch25
      M.Aai28.ch25
      M.i27.ch29
      i33.ch9
      i33.ch3
      i23.ch25
      M.i32.ch7
      K.i31.ch10
      i33.ch28
      K.i25.ch28
      M.i32.ch5
      M.i34.ch7
      K.i31.ch26
      M.i34.ch16
      M.i24.ch21
      M.i24.ch2
      K.i31.ch22
      K.i25.ch24
      M.i32.ch16
      M.i24.ch13
      M.Aai28.ch17
      M.Aai28.ch1
      K.i31.ch16
      M.Aai28.ch26
      i33.ch8
      M.i26.ch31
      i23.ch22
      M.Aai28.ch8
      M.N.i30.ch18
      i23.ch31
      i23.ch28
      M.i26.ch7
      i23.ch26
      M.Aai28.ch22
      i33.ch18
      K.i25.ch1
      M.i34.ch4
      M.i26.ch30
      K.i25.ch2
      M.Aai28.ch14
      K.i31.ch13
      M.i34.ch5
      M.i27.ch24
      M.i27.ch19
      M.i26.ch9
      M.Aai28.ch13
      i33.ch15
      M.i34.ch30
      i23.ch0
      i23.ch29
      M.i32.ch26
      M.i24.ch28
      i33.ch21
      M.i26.ch21
      M.N.i30.ch12
      K.i25.ch25
      M.i26.ch12
      M.i27.ch0
      M.Aai29.ch7
      M.Aai29.ch16
      M.i32.ch8
      M.i34.ch13
      K.i25.ch19
      M.i27.ch16
      M.Aai28.ch29
      K.i25.ch14
      M.Aai28.ch31
      i33.ch5
      M.i24.ch9
      M.Aai29.ch23
      M.i24.ch6
      M.N.i30.ch27
      K.i31.ch9
      K.i25.ch20
      K.i31.ch30
      M.i34.ch11
      M.i32.ch12
      K.i25.ch22
      i23.ch10
      M.i32.ch9
      M.Aai29.ch29
      i33.ch22
      M.Aai28.ch11
      M.i24.ch3
      M.N.i30.ch6
      K.i31.ch5
      M.i27.ch21
      M.i34.ch0
      M.i32.ch1
      M.i24.ch10
      M.i24.ch7
      i23.ch5
      M.i32.ch17
      K.i25.ch19
    }
    packet Pk2 group 1 {
      M.i32.ch21
      M.N.i30.ch25
      i23.ch16
      K.i25.ch3
      M.i27.ch20
      K.i25.ch0
      M.i27.ch6
      K.i25.ch12
      M.Aai28.ch30
      K.i31.ch11
      M.i24.ch15
      M.Aai28.ch27
      i33.ch24
      i23.ch14
      M.i34.ch26
      M.Aai29.ch22
      M.N.i30.ch5
      M.i34.ch19
      M.i26.ch23
      M.i34.ch12
      M.N.i30.ch23
      K.i31.ch25
      M.Aai28.ch16
      i23.ch17
      K.i25.ch32
      i23.ch32
      K.i31.ch19
      M.i24.ch5
      i33.ch30
      K.i31.ch3
      M.i34.ch23
      M.i32.ch29
      K.i31.ch0
      i33.ch19
      i33.ch1
      M.N.i30.ch29
      M.Aai29.ch31
      i33.ch32
      M.i32.ch23
      M.Aai29.ch19
      M.i26.ch16
      K.i25.ch5
      M.N.i30.ch24
      M.i34.ch10
      i23.ch13
      M.N.i30.ch0
      M.N.i30.ch15
      M.i34.ch32
      M.Aai29.ch8
      M.Aai29.ch5
      M.N.i30.ch17
      M.i32.ch14
      M.Aai29.ch24
      i33.ch2
      M.Aai28.ch23
      M.i34.ch9
      M.i26.ch32
      K.i25.ch4
      K.i25.ch27
      K.i25.ch31
      K.i31.ch20
      M.Aai28.ch7
      M.i34.ch25
      K.i31.ch23
      M.N.i30.ch30
      M.i26.ch10
      M.i26.ch8
      M.i34.ch21
      M.N.i30.ch28
      M.i34.ch3
      K.i31.ch31
      M.i24.ch32
      M.i26.ch26
      M.i26.ch0
      i33.ch26
      M.Aai28.ch15
      i33.ch13
      M.i27.ch13
      M.Aai28.ch24
      K.i25.ch30
      M.i32.ch27
      M.i32.ch18
      M.Aai28.ch6
      K.i25.ch8
      M.i34.ch28
      M.i24.ch20
      M.Aai29.ch1
      M.i32.ch15
      M.i32.ch28
      M.i26.ch27
      M.Aai29.ch10
      M.Aai29.ch12
      i23.ch7
      M.Aai28.ch9
      i23.ch12
      K.i31.ch29
      i23.ch18
      M.i34.ch24
      M.i26.ch14
      i33.ch11
    }
  } omit {
    i23.ch20
    K.i25.ch7
    M.Aai28.ch5
    M.N.i30.ch11
    M.i32.ch10
    M.i27.ch2
    M.i26.ch19
    M.i26.ch11
    M.i27.ch28
    M.i24.ch12
    M.i26.ch17
    i33.ch4
    i23.ch23
    M.i34.ch14
    K.i25.ch26
    M.Aai29.ch18
    M.i26.ch18
    K.i25.ch15
    M.i32.ch4
    M.i32.ch3
    M.Aai29.ch9
    M.i27.ch15
    M.Aai28.ch3
    M.Aai29.ch17
    i23.ch21
    K.i31.ch1
    M.Aai29.ch21
    M.N.i30.ch13
    M.i34.ch2
    M.Aai29.ch26
    M.i26.ch6
    K.i31.ch27
    K.i25.ch18
    M.N.i30.ch32
    i23.ch30
    M.Aai29.ch28
    M.Aai29.ch30
    M.i32.ch19
    M.N.i30.ch1
    M.i32.ch0
    i33.ch12
    i23.ch19
    M.N.i30.ch8
    K.i25.ch9
    K.i31.ch15
    i33.ch16
    i33.ch10
    M.i27.ch7
    M.i24.ch14
    M.i27.ch4
    M.i27.ch22
    M.i27.ch23
    M.i24.ch31
    M.i27.ch14
    M.i26.ch29
    M.Aai29.ch4
    i33.ch17
    M.i26.ch20
    M.i26.ch28
    M.i24.ch17
    i33.ch27
    M.i32.ch31
    M.i24.ch29
    K.i25.ch6
    K.i25.ch16
    M.i34.ch1
    M.N.i30.ch3
    M.N.i30.ch20
    M.i26.ch22
    i33.ch6
    M.Aai28.ch2
    M.i24.ch23
    M.i34.ch27
    M.i24.ch8
    M.i26.ch2
    i23.ch27
    M.Aai28.ch10
    M.i32.ch25
    K.i31.ch6
    M.i34.ch22
    i33.ch29
    M.i27.ch12
    M.i27.ch31
    M.i32.ch6
    K.i25.ch21
    M.N.i30.ch16
    M.i32.ch2
    M.Aai28.ch20
    M.N.i30.ch2
    M.Aai29.ch3
    i23.ch1
    M.Aai28.ch18
    M.i26.ch5
    K.i25.ch29
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      i33.ch26
      K.i31.ch31
      K.i31.ch8
      M.i24.ch25
      M.i34.ch5
      M.i26.ch19
      K.i25.ch6
      M.i26.ch17
      M.Aai28.ch9
      K.i25.ch24
      M.i24.ch1
      M.i26.ch28
      K.i25.ch21
      M.Aai28.ch7
      M.N.i30.ch31
      K.i25.ch9
      M.i32.ch16
      M.i32.ch0
      M.Aai28.ch31
      M.i27.ch30
      M.i27.ch11
      M.i34.ch20
      M.i24.ch20
      M.N.i30.ch23
      M.Aai28.ch4
      i33.ch7
      M.i34.ch12
      M.i32.ch25
      M.Aai29.ch30
      K.i25.ch4
      M.Aai28.ch20
      K.i31.ch28
      M.Aai28.ch3
      M.i24.ch31
      M.Aai29.ch9
      M.i27.ch13
      i33.ch22
      M.Aai29.ch29
      M.Aai28.ch21
      M.i32.ch26
      i33.ch3
      K.i25.ch23
      M.Aai28.ch22
      M.i26.ch15
      M.Aai28.ch1
      M.Aai28.ch27
      M.N.i30.ch7
      M.Aai29.ch8
      M.i34.ch10
      M.Aai29.ch13
      K.i31.ch21
      M.N.i30.ch9
      M.i27.ch6
      M.i26.ch32
      M.Aai28.ch30
      M.i32.ch3
      i23.ch1
      M.i27.ch10
      M.Aai28.ch14
      K.i31.ch2
      M.i32.ch14
      i33.ch2
      M.i32.ch23
      M.i34.ch7
      M.Aai29.ch6
      i33.ch30
      M.i24.ch9
      M.Aai29.ch28
      M.i34.ch15
      M.i24.ch7
      M.i32.ch13
      i33.ch5
      M.i26.ch2
      i33.ch12
      M.Aai29.ch16
      M.i34.ch14
      K.i31.ch1
      M.i34.ch24
      K.i25.ch1
      i33.ch28
      M.i26.ch10
      K.i25.ch10
      K.i31.ch7
      K.i31.ch29
      i33.ch29
      M.i27.ch16
      M.i32.ch24
      M.Aai29.ch26
      i23.ch7
      M.Aai28.ch19
      M.i34.ch6
      M.Aai29.ch5
      M.i27.ch23
      K.i31.ch32
      M.i27.ch3
      M.i24.ch19
      M.i34.ch13
      M.i24.ch3
      M.i26.ch1
      M.N.i30.ch30
      i33.ch25
      M.N.i30.ch22
      M.N.i30.ch19
      M.i34.ch1
      M.Aai29.ch11
      i23.ch30
      M.i24.ch28
      M.Aai29.ch18
      M.i26.ch22
      M.i34.ch30
      i33.ch16
      M.i27.ch22
      i23.ch22
      M.Aai28.ch12
      M.Aai28.ch28
      M.i26.ch29
      M.i32.ch28
      K.i31.ch20
      M.Aai29.ch20
      i23.ch0
      K.i25.ch29
      i23.ch12
      M.N.i30.ch3
      M.Aai29.ch25
      M.i27.ch27
      M.i26.ch27
      M.Aai28.ch5
      M.i32.ch17
      M.i27.ch5
      M.Aai29.ch10
      M.Aai29.ch14
      M.i27.ch17
      K.i25.ch11
      M.i24.ch12
      M.i27.ch15
      K.i25.ch31
      M.i27.ch21
      i33.ch6
      K.i31.ch13
      i33.ch15
      M.N.i30.ch18
      M.Aai29.ch32
      M.Aai28.ch29
      M.i32.ch15
      i23.ch13
      K.i25.ch7
      i33.ch23
      M.Aai29.ch23
      K.i25.ch25
      i33.ch19
      M.i26.ch18
      M.Aai28.ch17
      i23.ch23
      M.i24.ch17
      i33.ch1
      M.i34.ch2
      M.i34.ch22
      M.i26.ch8
      M.i32.ch19
      M.i34.ch17
      i33.ch10
      K.i25.ch27
      K.i31.ch14
      M.i27.ch19
      i33.ch18
      M.N.i30.ch28
      M.i32.ch4
      i23.ch2
      M.i27.ch12
      K.i31.ch25
      M.Aai29.ch12
      M.Aai28.ch18
      M.Aai28.ch8
      M.Aai29.ch24
      M.Aai29.ch0
      i23.ch31
      K.i31.ch3
      M.Aai28.ch23
      M.i24.ch26
      K.i25.ch20
      M.i26.ch30
      M.N.i30.ch20
      M.Aai29.ch27
      i23.ch4
      M.i26.ch31
      M.Aai29.ch31
      i23.ch28
      K.i25.ch14
      i23.ch14
      M.i32.ch9
      i33.ch0
      M.i32.ch12
      M.i26.ch20
      i23.ch9
      M.i34.ch18
      K.i31.ch15
      M.i34.ch0
      M.N.i30.ch5
      M.i34.ch9
      M.i27.ch29
      M.i24.ch21
      M.i24.ch13
      M.i34.ch8
      K.i31.ch24
      i33.ch8
      K.i31.ch16
      M.i32.ch30
      M.N.i30.ch0
      K.i25.ch32
      i33.ch31
      M.i24.ch32
      M.N.i30.ch13
      i33.ch21
      i33.ch9
      M.i24.ch6
      M.i26.ch25
      M.i32.ch1
      i23.ch15
      M.Aai29.ch19
      M.i32.ch22
      M.i34.ch31
      M.Aai29.ch21
      M.i32.ch18
      M.Aai28.ch25
      M.i26.ch26
      M.i34.ch23
      M.i24.ch18
      K.i25.ch19
      M.i27.ch20
      K.i31.ch5
      K.i31.ch12
      i33.ch32
      i33.ch27
      i23.ch10
      M.N.i30.ch21
      M.N.i30.ch2
      K.i25.ch28
      K.i25.ch22
      i23.ch16
      i33.ch14
      M.N.i30.ch10
      i23.ch25
      M.i27.ch14
      i23.ch19
      M.i27.ch28
      K.i31.ch4
      M.Aai29.ch7
      M.i26.ch24
      K.i31.ch26
      M.i32.ch32
      M.i24.ch5
      M.N.i30.ch24
      i23.ch26
      K.i25.ch17
      K.i25.ch8
      K.i31.ch22
      i23.ch5
      M.i24.ch24
      K.i25.ch12
      M.N.i30.ch12
      M.i34.ch27
      M.i27.ch2
      M.N.i30.ch16
      M.Aai29.ch22
      M.i27.ch8
      M.i26.ch4
      M.Aai28.ch10
      M.i34.ch19
      M.i32.ch11
      i23.ch32
      M.i27.ch1
      i23.ch21
      M.Aai29.ch4
      K.i31.ch23
      M.N.i30.ch8
      K.i31.ch10
      M.i34.ch25
      M.i24.ch27
      M.i24.ch22
    }
  } omit {
    M.N.i30.ch26
    M.i26.ch6
    M.i26.ch14
    i33.ch24
    i33.ch17
    K.i25.ch3
    M.i34.ch26
    i23.ch11
    M.N.i30.ch1
    K.i25.ch16
    M.Aai28.ch6
    M.i24.ch14
    M.i26.ch3
    K.i25.ch26
    M.i32.ch7
    i33.ch13
    M.i27.ch26
    M.i24.ch10
    M.Aai29.ch15
    K.i25.ch18
    M.i26.ch0
    M.i27.ch31
    i33.ch20
    M.i34.ch32
    K.i31.ch27
    K.i31.ch17
    i23.ch29
    M.i27.ch9
    M.N.i30.ch25
    M.i27.ch4
    M.Aai28.ch13
    M.i34.ch28
    K.i25.ch30
    i23.ch20
    M.i32.ch8
    i33.ch4
    M.N.i30.ch6
    K.i31.ch6
    M.N.i30.ch17
    M.N.i30.ch32
    i23.ch18
    M.Aai28.ch2
    M.i34.ch11
    M.N.i30.ch4
    M.i34.ch4
    M.i32.ch21
    M.i32.ch6
    M.i24.ch29
    M.i26.ch23
    M.i24.ch8
    M.i26.ch12
    K.i25.ch2
    M.i32.ch20
    M.Aai28.ch24
    M.i32.ch10
    M.N.i30.ch27
    M.i27.ch18
    i23.ch27
    M.i26.ch16
    M.i27.ch24
    M.i26.ch21
    K.i25.ch15
    M.Aai29.ch1
    M.i24.ch4
    i23.ch8
    M.Aai29.ch2
    M.i32.ch31
    M.Aai28.ch32
    K.i25.ch13
    M.Aai28.ch11
    M.i34.ch29
    M.i24.ch2
    M.Aai29.ch3
    M.Aai28.ch26
    M.i27.ch32
    M.i34.ch16
    M.i27.ch0
    M.N.i30.ch15
    K.i31.ch9
    M.i24.ch11
    M.i27.ch7
    M.i32.ch29
    K.i25.ch0
    M.i24.ch0
    M.i27.ch25
    M.i24.ch16
    K.i31.ch11
    M.i26.ch13
    M.i34.ch3
    M.Aai28.ch15
    M.i24.ch15
    M.i24.ch30
    K.i31.ch18
    M.Aai28.ch0
    M.i34.ch21
    M.N.i30.ch14
    M.i26.ch9
    K.i25.ch5
    K.i31.ch19
    M.i24.ch23
    M.i32.ch5
    M.i26.ch11
    i23.ch3
    i23.ch17
    i33.ch11
    M.i32.ch2
    K.i31.ch0
    M.Aai28.ch16
    M.N.i30.ch29
    M.i26.ch5
    M.i26.ch7
    i23.ch24
    M.i32.ch27
    K.i31.ch30
    M.N.i30.ch11
    i23.ch6
    M.Aai29.ch17
  }
  telemetry packets PS2 {
    packet Pk0 group 1 {
      M.i27.ch4
      M.Aai29.ch27
      M.i32.ch30
      K.i25.ch22
      M.i24.ch15
      M.N.i30.ch12
      M.N.i30.ch2
      M.Aai28.ch11
      K.i25.ch8
      M.i32.ch19
      K.i31.ch30
      K.i25.ch24
      M.i24.ch12
      M.i24.ch4
      K.i25.ch17
      M.i26.ch30
      M.i27.ch29
      i23.ch0
      K.i25.ch31
      M.i26.ch4
      M.i32.ch9
      M.i26.ch13
      M.i32.ch20
      K.i31.ch27
      M.Aai29.ch20
      M.i26.ch21
      M.N.i30.ch20
      K.i25.ch13
      i33.ch14
      i23.ch32
      M.Aai29.ch3
      M.Aai28.ch24
      K.i31.ch2
      M.i27.ch26
      i23.ch26
      M.Aai28.ch14
      K.i31.ch13
      M.i26.ch17
      M.Aai29.ch11
    }
    packet Pk1 id 2 group 2 {
      M.N.i30.ch25
      M.i24.ch29
      M.Aai28.ch28
      i23.ch9
      M.i24.ch16
      M.i24.ch0
      K.i31.ch16
      K.i31.ch6
      M.i26.ch10
      M.i24.ch20
      i33.ch25
      M.i32.ch3
      M.i24.ch30
      M.N.i30.ch31
      i33.ch30
      M.Aai29.ch28
      M.i26.ch1
      i23.ch15
      M.Aai29.ch5
      i23.ch27
      M.i24.ch2
      M.Aai28.ch8
      K.i25.ch10
      i33.ch18
      M.i27.ch18
      M.Aai29.ch18
      M.i24.ch11
      K.i25.ch5
      M.Aai29.ch21
      i33.ch6
      M.i24.ch17
      M.i26.ch14
      M.i26.ch29
      M.i27.ch27
      M.i24.ch18
      i23.ch8
      M.i32.ch31
      M.Aai28.ch25
      K.i25.ch19
    }
    packet Pk2 group 1 {
      i23.ch5
      M.i34.ch27
      M.Aai28.ch5
      M.N.i30.ch7
      M.Aai29.ch7
      M.i24.ch31
      M.i32.ch11
      i33.ch12
      i33.ch11
      M.N.i30.ch3
      M.i24.ch21
      M.Aai29.ch29
      M.i34.ch13
      M.Aai29.ch32
      K.i25.ch21
      M.i32.ch32
      M.i26.ch11
      M.i24.ch19
      M.i27.ch22
      M.Aai28.ch3
      M.i24.ch14
      M.i32.ch0
      M.i24.ch1
      K.i31.ch19
      M.N.i30.ch9
      i23.ch16
      i23.ch23
      M.Aai29.ch1
      M.N.i30.ch32
      i33.ch17
      M.i26.ch12
      M.Aai29.ch26
      K.i31.ch17
      M.N.i30.ch6
      M.Aai29.ch15
      M.i32.ch24
      K.i25.ch6
      M.i32.ch26
      M.Aai28.ch13
    }
    packet Pk3 id 6 group 1 {
      M.i27.ch28
      M.Aai29.ch30
      M.i24.ch27
      i33.ch7
      M.i27.ch15
      M.Aai28.ch31
      K.i25.ch18
      M.N.i30.ch8
      K.i25.ch7
      K.i31.ch31
      M.N.i30.ch4
      M.N.i30.ch21
      M.i34.ch21
      K.i25.ch0
      M.i32.ch15
      M.Aai29.ch31
      M.i32.ch6
      i23.ch24
      M.i34.ch29
      M.Aai28.ch18
      K.i25.ch29
      M.Aai28.ch7
      M.N.i30.ch15
      K.i25.ch23
      M.Aai28.ch4
      M.i24.ch13
      i33.ch5
      M.i26.ch6
      K.i31.ch20
      M.Aai28.ch6
      M.i27.ch13
      i33.ch21
      i33.ch23
      i33.ch27
      M.i32.ch28
      K.i31.ch23
      M.N.i30.ch23
      K.i25.ch16
      K.i31.ch10
    }
    packet Pk4 group 2 {
      i23.ch1
      M.i24.ch8
      i23.ch19
      M.i27.ch10
      M.i24.ch9
      K.i31.ch22
      K.i25.ch25
      M.i26.ch2
      i23.ch22
      K.i25.ch4
      M.Aai29.ch14
      M.i27.ch32
      M.Aai29.ch10
      M.i27.ch24
      M.i27.ch19
      i33.ch16
      i33.ch24
      M.i27.ch25
      M.i32.ch8
      M.Aai28.ch26
      M.i34.ch16
      M.i27.ch31
      K.i31.ch29
      M.Aai29.ch17
      i33.ch13
      K.i25.ch1
      M.i26.ch19
      K.i31.ch12
      M.N.i30.ch0
      M.Aai28.ch9
      M.i26.ch26
      K.i25.ch11
      M.i26.ch0
      M.i26.ch20
      M.N.i30.ch18
      i23.ch31
      M.i34.ch24
      M.Aai28.ch21
      M.i26.ch22
    }
    packet Pk5 id 10 group 0 {
      K.i25.ch30
      K.i25.ch27
      M.i34.ch19
      M.i27.ch20
      M.i34.ch11
      M.i24.ch6
      M.i34.ch18
      M.Aai28.ch22
      K.i25.ch20
      K.i31.ch24
      M.i24.ch28
      i23.ch21
      M.i32.ch2
      M.i34.ch12
      M.i32.ch14
      M.Aai28.ch1
      i33.ch0
      M.Aai28.ch16
      M.i34.ch26
      M.i27.ch14
      i23.ch11
      M.N.i30.ch5
      M.i27.ch9
      M.Aai28.ch20
      M.Aai29.ch6
      M.i32.ch7
      i23.ch28
      K.i31.ch18
      M.i27.ch2
      M.N.i30.ch14
      M.i24.ch23
      M.i34.ch10
      i23.ch6
      M.i32.ch5
      M.i32.ch29
      M.i34.ch9
      M.i32.ch25
      M.Aai28.ch19
      M.i34.ch4
    }
    packet Pk6 group 1 {
      i33.ch22
      i23.ch29
      M.i24.ch32
      i23.ch12
      M.Aai29.ch19
      M.Aai29.ch23
      K.i25.ch12
      i33.ch9
      M.N.i30.ch17
      M.Aai29.ch24
      M.i32.ch10
      i33.ch3
      i33.ch32
      K.i31.ch28
      M.i26.ch31
      M.i27.ch5
      M.i26.ch15
      M.i24.ch10
      M.i34.ch1
      M.i34.ch14
      i23.ch13
      M.Aai28.ch30
      M.Aai29.ch22
      i33.ch28
      i33.ch4
      M.i34.ch20
      K.i25.ch3
      M.i32.ch4
      M.Aai29.ch2
      i23.ch14
      M.Aai29.ch16
      M.Aai29.ch12
      M.i34.ch5
      i33.ch26
      K.i25.ch2
      K.i31.ch21
      M.i24.ch22
      M.i26.ch5
      M.i27.ch11
    }
    packet Pk7 id 14 group 3 {
      M.Aai28.ch29
      i23.ch4
      M.i32.ch18
      M.i34.ch15
      K.i31.ch7
      M.N.i30.ch16
      M.i32.ch1
      M.Aai28.ch32
      M.i24.ch5
      K.i25.ch9
      M.i34.ch0
      i23.ch7
      M.Aai28.ch10
      M.i26.ch25
      M.N.i30.ch27
      M.i26.ch28
      K.i31.ch8
      M.N.i30.ch30
      M.N.i30.ch26
      M.Aai29.ch8
      M.i34.ch22
      M.i34.ch32
      M.i24.ch25
      M.i27.ch8
      M.Aai29.ch4
      i33.ch31
      i23.ch3
      i33.ch10
      i23.ch30
      M.i27.ch0
      K.i31.ch25
      i33.ch29
      M.N.i30.ch24
      M.N.i30.ch29
      K.i31.ch32
      M.i27.ch30
      M.i32.ch22
      K.i31.ch14
      M.i27.ch1
    }
    packet Pk8 id 16 group 0 {
      M.Aai28.ch15
      M.i26.ch7
      K.i25.ch32
      i33.ch1
      i23.ch2
      M.Aai28.ch23
      i33.ch2
      M.i32.ch21
      K.i25.ch28
      M.N.i30.ch13
      M.i34.ch31
      M.i34.ch25
      M.i34.ch30
      M.i24.ch7
      M.i34.ch23
      i33.ch19
      M.i32.ch17
      M.i32.ch12
      K.i31.ch5
      M.i26.ch16
      M.i26.ch18
      i23.ch10
      M.i27.ch23
      K.i25.ch14
      i23.ch18
      M.i34.ch3
      M.i32.ch23
      M.N.i30.ch11
      M.i34.ch28
      M.i32.ch27
      K.i31.ch15
      i23.ch17
      M.Aai28.ch0
      K.i31.ch4
      i33.ch8
      M.Aai28.ch27
      K.i25.ch15
      M.i24.ch3
      M.i34.ch28
    }
  } omit {
    M.i24.ch24
    K.i25.ch26
    M.i34.ch8
    M.Aai29.ch25
    M.N.i30.ch10
    M.i34.ch7
    M.i27.ch16
    M.Aai28.ch12
    M.Aai28.ch17
    M.Aai29.ch0
    M.i27.ch6
    M.N.i30.ch19
    M.i27.ch3
    M.i32.ch13
    M.i26.ch27
    M.i27.ch7
    i33.ch20
    K.i31.ch1
    K.i31.ch11
    M.Aai28.ch2
    M.i34.ch17
    M.i27.ch17
    M.Aai29.ch13
    M.N.i30.ch1
    i33.ch15
    M.i24.ch26
    M.Aai29.ch9
    M.i26.ch24
    M.i34.ch6
    M.i26.ch3
    K.i31.ch3
    M.N.i30.ch28
    M.i26.ch8
    M.i27.ch12
    M.i27.ch21
    i23.ch25
    M.i32.ch16
    M.i26.ch23
    M.i26.ch9
    M.i34.ch2
    K.i31.ch26
    M.i26.ch32
    K.i31.ch9
    M.N.i30.ch22
    K.i31.ch0
    i23.ch20
  }
  telemetry packets PS3 {
    packet Pk0 group 1 {
      M.Aai29.ch13
      M.Aai29.ch15
      i23.ch32
      M.i32.ch13
      M.N.i30.ch3
    }
    packet Pk1 group 2 {
      M.i27.ch31
      M.i24.ch23
      M.i27.ch20
      M.N.i30.ch29
      M.i26.ch15
    }
    packet Pk2 id 4 group 0 {
      i33.ch17
      M.i27.ch9
      M.N.i30.ch26
      M.N.i30.ch16
      M.Aai28.ch21
    }
    packet Pk3 id 6 group 3 {
      M.Aai29.ch11
      M.i27.ch15
      K.i31.ch30
      K.i25.ch19
      i33.ch12
    }
    packet Pk4 id 8 group 3 {
      M.Aai29.ch16
      M.N.i30.ch25
      M.Aai29.ch32
      K.i31.ch20
      M.i24.ch31
    }
    packet Pk5 group 1 {
      M.i32.ch8
      M.i34.ch21
      M.i34.ch2
      M.N.i30.ch20
      M.Aai28.ch10
    }
    packet Pk6 group 3 {
      M.Aai29.ch6
      K.i25.ch12
      M.i27.ch16
      M.N.i30.ch27
      i23.ch0
    }
    packet Pk7 id 14 group 2 {
      M.N.i30.ch12
      M.i27.ch30
      i23.ch27
      K.i25.ch6
      M.Aai29.ch8
    }
    packet Pk8 group 2 {
      M.N.i30.ch24
      M.i32.ch26
      M.Aai28.ch32
      M.i26.ch19
      M.i26.ch8
      M.i26.ch19
    }
    packet Pk9 id 18 group 0 {
      M.Aai29.ch4
      M.i34.ch9
      M.Aai28.ch3
      M.N.i30.ch22
      i33.ch3
    }
    packet Pk10 id 20 group 3 {
      i33.ch4
      M.i27.ch32
      M.Aai29.ch26
      M.N.i30.ch10
      M.i26.ch13
    }
    packet Pk11 id 22 group 0 {
      K.i25.ch25
      M.Aai29.ch0
      i23.ch15
      K.i31.ch7
      i33.ch7
    }
    packet Pk12 id 24 group 1 {
      M.Aai29.ch1
      M.i27.ch10
      K.i25.ch13
      M.Aai28.ch28
      M.N.i30.ch9
      M.Aai29.ch1
    }
    packet Pk13 group 0 {
      M.Aai29.ch12
      i33.ch2
      M.i26.ch6
      K.i25.ch7
      M.N.i30.ch8
      M.N.i30.ch8
    }
    packet Pk14 id 28 group 3 {
      i33.ch16
      M.i24.ch10
      K.i25.ch24
      i23.ch25
      M.Aai29.ch18
    }
    packet Pk15 group 0 {
      i23.ch17
      i23.ch5
      M.i24.ch1
      M.i24.ch9
      M.i34.ch24
    }
    packet Pk16 group 1 {
      K.i31.ch1
      K.i31.ch24
      K.i31.ch6
      M.i26.ch22
      K.i31.ch8
    }
    packet Pk17 group 3 {
      i33.ch31
      M.i26.ch16
      i23.ch26
      M.N.i30.ch1
      M.i27.ch29
    }
    packet Pk18 group 2 {
      M.i32.ch16
      i23.ch12
      K.i25.ch17
      M.i32.ch24
      K.i25.ch11
    }
    packet Pk19 group 1 {
      M.i34.ch14
      M.i26.ch11
      M.N.i30.ch15
      K.i25.ch27
      i33.ch5
    }
    packet Pk20 group 1 {
      M.Aai28.ch12
      i23.ch2
      M.i26.ch14
      M.i32.ch5
      M.i32.ch30
    }
    packet Pk21 id 42 group 3 {
      M.i27.ch28
      M.i27.ch22
      i33.ch15
      M.Aai29.ch27
      K.i31.ch23
    }
    packet Pk22 id 44 group 1 {
      M.Aai29.ch28
      K.i31.ch12
      M.i34.ch22
      M.i34.ch17
      M.i24.ch29
    }
    packet Pk23 id 46 group 1 {
      M.i32.ch11
      M.i34.ch20
      M.Aai29.ch20
      i33.ch22
    }
    packet Pk24 id 48 group 2 {
      M.i27.ch12
      i23.ch21
      M.Aai28.ch7
      M.i26.ch26
    }
    packet Pk25 group 2 {
      K.i31.ch27
      M.i32.ch29
      M.Aai28.ch30
      M.i32.ch12
    }
    packet Pk26 group 3 {
      M.N.i30.ch6
      M.i24.ch26
      M.i26.ch2
      M.i34.ch28
    }
    packet Pk27 group 1 {
      M.Aai28.ch23
      K.i31.ch21
      M.Aai28.ch15
      M.i32.ch28
    }
    packet Pk28 group 1 {
      M.i32.ch4
      M.i27.ch17
      M.i27.ch21
      M.i27.ch26
    }
    packet Pk29 id 58 group 3 {
      K.i31.ch10
      M.i32.ch17
      M.N.i30.ch0
      K.i25.ch18
      K.i25.ch18
    }
    packet Pk30 group 1 {
      M.Aai28.ch1
      M.N.i30.ch11
      M.Aai28.ch5
      K.i25.ch21
    }
    packet Pk31 group 2 {
      M.i34.ch10
      M.i27.ch25
      M.Aai28.ch14
      M.N.i30.ch18
    }
    packet Pk32 id 64 group 1 {
      K.i25.ch20
      M.i32.ch27
      K.i31.ch22
      M.N.i30.ch7
    }
  } omit {
    M.i34.ch6
    M.i24.ch0
    M.i32.ch2
    M.i34.ch11
    M.i34.ch19
    M.i24.ch17
    M.i27.ch27
    M.i27.ch3
    M.i24.ch5
    i23.ch14
    M.i26.ch23
    M.i32.ch31
    M.Aai28.ch27
    M.i32.ch19
    i23.ch29
    i33.ch24
    M.i27.ch18
    M.Aai29.ch30
    M.i32.ch18
    K.i25.ch30
    M.Aai28.ch18
    M.i34.ch7
    M.i32.ch20
    M.N.i30.ch31
    K.i25.ch26
    M.i32.ch23
    K.i31.ch4
    i23.ch13
    i23.ch28
    M.Aai28.ch2
    M.i27.ch5
    i23.ch8
    i33.ch11
    M.i34.ch30
    i33.ch29
    i23.ch20
    i23.ch23
    M.i24.ch19
    M.Aai28.ch4
    i23.ch19
    M.i34.ch32
    M.N.i30.ch2
    M.i26.ch27
    M.i34.ch31
    M.i24.ch11
    M.i26.ch18
    M.i34.ch1
    M.i27.ch4
    M.i27.ch2
    M.i32.ch6
    M.i34.ch8
    i33.ch9
    M.i32.ch1
    M.Aai28.ch24
    i33.ch0
    M.Aai28.ch9
    K.i31.ch31
    M.i26.ch7
    M.N.i30.ch21
    M.i32.ch14
    K.i25.ch32
    M.Aai28.ch25
    M.i34.ch3
    M.i24.ch15
    M.i24.ch22
    K.i25.ch31
    i33.ch10
    M.i27.ch14
    M.i26.ch31
    K.i31.ch5
    M.i26.ch4
    i33.ch23
    i23.ch24
    K.i25.ch3
    K.i25.ch4
    M.i24.ch3
    K.i25.ch22
    M.i24.ch8
    M.i32.ch21
    i33.ch27
    M.i26.ch25
    i33.ch6
    K.i31.ch18
    M.i24.ch32
    i33.ch8
    M.i34.ch25
    M.Aai28.ch17
    K.i25.ch15
    i33.ch32
    M.i24.ch12
    M.Aai29.ch5
    K.i25.ch0
    M.i32.ch15
    i23.ch4
    M.i34.ch15
    K.i31.ch11
    i33.ch18
    M.i26.ch21
    K.i31.ch3
    M.N.i30.ch17
    i23.ch31
    K.i31.ch32
    K.i31.ch14
    M.i24.ch25
    M.i24.ch28
    M.N.i30.ch19
    M.i32.ch22
    K.i25.ch9
    M.i34.ch23
    M.Aai28.ch26
    M.N.i30.ch23
    M.i24.ch30
    M.Aai29.ch22
    M.i32.ch0
    M.Aai28.ch16
    M.i24.ch21
    K.i25.ch29
    i33.ch21
    M.i27.ch19
    M.i32.ch9
    M.i34.ch16
    M.Aai29.ch21
    M.Aai29.ch31
    M.Aai28.ch22
    i33.ch28
    K.i31.ch9
    M.i26.ch10
    M.i24.ch2
    K.i25.ch8
    M.i27.ch0
    K.i25.ch10
    M.i24.ch27
    M.i27.ch6
    K.i25.ch16
    K.i25.ch14
    M.Aai29.ch10
    M.i34.ch4
    i23.ch11
    i23.ch1
    M.i26.ch28
    M.Aai28.ch19
    K.i31.ch16
    i33.ch25
    M.i27.ch8
    i23.ch6
    i23.ch22
    M.i34.ch29
    M.i24.ch7
    K.i25.ch28
    K.i31.ch26
    i33.ch1
    K.i31.ch2
    M.Aai28.ch11
    M.Aai29.ch7
    K.i25.ch23
    K.i25.ch1
    K.i25.ch5
    M.i27.ch13
    M.i26.ch29
    M.Aai29.ch14
    M.N.i30.ch5
    M.Aai29.ch2
    M.Aai28.ch31
    M.N.i30.ch32
    i23.ch3
    M.i32.ch25
    M.i26.ch30
    i33.ch14
    M.i27.ch1
    K.i31.ch19
    M.i27.ch11
    M.i26.ch17
    M.i24.ch20
    M.Aai28.ch8
    M.i24.ch13
    M.Aai29.ch9
    M.i34.ch18
    M.N.i30.ch4
    M.Aai29.ch19
    M.N.i30.ch30
    M.Aai29.ch3
    M.i27.ch7
    M.Aai29.ch25
    K.i31.ch13
    i33.ch13
    K.i31.ch28
    M.N.i30.ch13
    M.i34.ch13
    M.i24.ch18
    M.Aai28.ch20
    M.i32.ch3
    M.i24.ch16
    K.i31.ch0
    M.i34.ch5
    i33.ch30
    K.i31.ch25
    M.Aai28.ch0
    i23.ch18
    K.i25.ch2
    i33.ch26
    K.i31.ch15
    i33.ch20
    M.i32.ch32
    M.i34.ch12
    M.N.i30.ch28
    M.i32.ch7
    M.Aai29.ch17
    M.Aai28.ch29
    i23.ch30
    i23.ch10
    M.i34.ch27
    M.i24.ch6
    M.i26.ch3
    M.Aai29.ch29
    M.i27.ch24
    M.Aai29.ch24
    K.i31.ch17
    M.i26.ch20
    i23.ch16
    M.i34.ch26
    M.Aai28.ch6
    i23.ch9
    i23.ch7
    M.i26.ch12
    M.i24.ch24
    M.i27.ch23
    M.i26.ch32
    M.Aai28.ch13
    M.i26.ch1
    M.i32.ch10
    K.i31.ch29
    M.i26.ch9
    i33.ch19
    M.i26.ch24
    M.i26.ch5
    M.i34.ch0
    M.Aai29.ch23
    M.i24.ch14
    M.i24.ch4
    M.N.i30.ch14
    M.i26.ch0
  }
  telemetry packets PS4 {
    packet Pk0 group 0 {
      K.i25.ch24
      i23.ch23
      i23.ch18
      M.N.i30.ch25
      M.i34.ch31
      K.i25.ch22
      M.Aai29.ch12
      M.N.i30.ch32
      M.i32.ch21
      M.Aai29.ch5
      M.N.i30.ch19
      K.i25.ch6
    }
    packet Pk1 id 2 group 3 {
      K.i31.ch25
      M.i34.ch15
      M.i24.ch11
      M.i26.ch1
      M.N.i30.ch13
      M.N.i30.ch9
      M.Aai28.ch19
      M.i34.ch8
      K.i25.ch8
      M.i24.ch17
      M.i34.ch9
      M.Aai29.ch31
      M.i34.ch8
    }
    packet Pk2 group 2 {
      M.Aai28.ch28
      M.i34.ch1
      M.N.i30.ch22
      M.Aai28.ch7
      M.Aai28.ch2
      M.Aai28.ch13
      M.Aai28.ch14
      M.i24.ch4
      M.N.i30.ch1
      M.i32.ch4
      i23.ch1
      K.i31.ch1
    }
    packet Pk3 id 6 group 2 {
      M.N.i30.ch4
      K.i25.ch3
      M.Aai29.ch19
      M.i32.ch13
      M.i27.ch26
      K.i31.ch32
      i33.ch19
      M.Aai29.ch14
      i33.ch8
      M.i24.ch26
      M.i27.ch18
      M.N.i30.ch24
    }
    packet Pk4 group 2 {
      M.i32.ch24
      M.Aai28.ch17
      K.i31.ch20
      M.i26.ch21
      M.i26.ch5
      M.i34.ch16
      M.i24.ch5
      M.Aai28.ch16
      M.i27.ch19
      M.i24.ch23
      K.i31.ch26
      i23.ch20
    }
    packet Pk5 id 10 group 1 {
      M.i34.ch3
      i33.ch23
      M.Aai29.ch16
      M.i32.ch7
      M.i27.ch0
      i33.ch3
      i23.ch6
      i33.ch18
      M.i26.ch29
      K.i25.ch28
      M.i26.ch11
      M.i32.ch6
    }
    packet Pk6 group 0 {
      K.i31.ch2
      M.i26.ch32
      M.i26.ch31
      M.Aai28.ch10
      M.Aai29.ch20
      K.i31.ch14
      i33.ch20
      M.Aai29.ch23
      K.i25.ch7
      M.i24.ch18
      M.N.i30.ch10
      M.i26.ch13
    }
    packet Pk7 id 14 group 1 {
      M.i34.ch2
      M.i27.ch12
      K.i25.ch5
      M.i32.ch29
      M.i27.ch28
      M.Aai28.ch30
      i33.ch6
      M.i32.ch19
      i23.ch2
      K.i25.ch25
      M.i34.ch0
      i33.ch2
    }
    packet Pk8 id 16 group 3 {
      K.i25.ch2
      i23.ch25
      M.Aai29.ch3
      K.i31.ch5
      i23.ch24
      M.Aai29.ch7
      M.i34.ch32
      K.i31.ch0
      K.i25.ch9
      K.i25.ch11
      K.i25.ch23
      M.Aai28.ch27
    }
    packet Pk9 id 18 group 1 {
      M.i27.ch31
      M.N.i30.ch23
      M.i24.ch19
      K.i31.ch6
      M.i32.ch18
      i33.ch0
      M.Aai28.ch24
      i23.ch4
      M.i24.ch27
      i33.ch16
      i23.ch0
      i33.ch15
    }
    packet Pk10 group 3 {
      M.N.i30.ch5
      M.i26.ch12
      M.i26.ch30
      M.i24.ch0
      i33.ch13
      M.Aai28.ch11
      M.Aai28.ch18
      i33.ch31
      M.i34.ch7
      M.i24.ch9
      M.i26.ch27
      M.i32.ch3
    }
    packet Pk11 group 1 {
      M.i27.ch16
      M.i27.ch23
      M.Aai29.ch11
      K.i31.ch30
      M.i34.ch28
      i23.ch32
      M.Aai29.ch25
      M.i26.ch19
      M.N.i30.ch20
      K.i31.ch11
      M.i34.ch19
      i33.ch26
      i23.ch32
    }
    packet Pk12 group 1 {
      M.i32.ch12
      K.i31.ch15
      M.Aai28.ch0
      M.i27.ch1
      M.i26.ch3
      M.i24.ch29
      M.i27.ch25
      M.i27.ch3
      M.Aai28.ch32
      M.Aai29.ch18
      M.i27.ch5
      i23.ch21
    }
    packet Pk13 id 26 group 3 {
      i33.ch4
      M.Aai28.ch8
      i23.ch10
      M.i24.ch31
      K.i25.ch13
      i33.ch21
      M.Aai29.ch10
      M.i26.ch18
      i33.ch30
      K.i31.ch18
      M.Aai29.ch28
      i23.ch30
    }
    packet Pk14 id 28 group 1 {
      M.i26.ch24
      M.i26.ch22
      M.i34.ch17
      M.N.i30.ch6
      K.i31.ch17
      M.i26.ch10
      K.i31.ch23
      M.i32.ch31
      M.Aai29.ch15
      K.i31.ch8
      M.i32.ch20
      K.i31.ch19
    }
    packet Pk15 id 30 group 2 {
      M.i24.ch7
      M.i32.ch28
      M.i32.ch14
      M.i24.ch15
      K.i31.ch10
      M.i24.ch28
      M.i24.ch22
      M.i24.ch8
      M.i32.ch2
      M.i34.ch4
      M.Aai28.ch5
      K.i25.ch4
    }
    packet Pk16 id 32 group 3 {
      M.i27.ch4
      M.i26.ch28
      M.Aai29.ch22
      M.i27.ch15
      K.i31.ch4
      i23.ch14
      M.i26.ch20
      i23.ch28
      i33.ch5
      K.i25.ch19
      K.i31.ch27
      i33.ch32
    }
    packet Pk17 group 1 {
      M.i27.ch17
      M.i24.ch1
      M.i32.ch16
      M.Aai29.ch13
      M.Aai28.ch21
      i33.ch11
      K.i31.ch29
      M.i34.ch11
      M.i32.ch17
      M.i27.ch14
      M.i24.ch32
      K.i25.ch15
    }
    packet Pk18 id 36 group 0 {
      M.i32.ch22
      M.i32.ch25
      K.i25.ch0
      K.i25.ch27
      M.Aai29.ch29
      i33.ch1
      M.i27.ch11
      K.i31.ch9
      M.N.i30.ch7
      M.Aai29.ch26
      M.i26.ch2
      K.i25.ch16
    }
    packet Pk19 group 1 {
      i23.ch3
      i23.ch5
      M.i34.ch14
      M.i26.ch23
      K.i31.ch12
      M.Aai29.ch2
      M.Aai28.ch20
      K.i25.ch20
      i33.ch25
      i33.ch12
      M.i34.ch29
      i23.ch9
    }
    packet Pk20 id 40 group 0 {
      M.Aai29.ch21
      M.i24.ch30
      M.N.i30.ch17
      i33.ch22
      M.i34.ch12
      M.i34.ch22
      M.N.i30.ch14
      i33.ch7
      M.i26.ch6
      M.N.i30.ch0
      M.i34.ch23
      K.i25.ch10
    }
    packet Pk21 group 3 {
      M.Aai28.ch31
      M.Aai28.ch29
      i33.ch27
      K.i31.ch16
      M.i34.ch5
      M.Aai29.ch6
      K.i25.ch26
      K.i31.ch7
      M.Aai29.ch17
      K.i25.ch1
      M.i34.ch13
      M.i27.ch32
    }
    packet Pk22 id 44 group 0 {
      K.i25.ch21
      M.i32.ch0
      M.N.i30.ch12
      M.i34.ch26
      M.N.i30.ch15
      M.Aai29.ch0
      i23.ch7
      K.i31.ch31
      M.i34.ch24
      K.i25.ch31
      K.i25.ch32
      M.i32.ch9
    }
    packet Pk23 group 1 {
      M.i32.ch23
      i23.ch16
      M.i34.ch27
      M.i34.ch18
      K.i31.ch22
      M.Aai28.ch6
      M.i27.ch30
      M.Aai29.ch30
      M.i27.ch2
      M.i34.ch21
      M.i32.ch30
      M.i26.ch26
    }
    packet Pk24 id 48 group 3 {
      M.Aai28.ch3
      i33.ch17
      M.i26.ch14
      M.i24.ch20
      M.N.i30.ch16
      M.N.i30.ch28
      M.i27.ch21
      i23.ch17
      M.i26.ch16
      i33.ch28
      M.i34.ch20
      M.i27.ch9
    }
    packet Pk25 id 50 group 2 {
      M.i24.ch13
      M.i27.ch22
      M.N.i30.ch30
      M.i34.ch25
      M.i24.ch16
      i23.ch8
      K.i31.ch28
      M.i32.ch1
      M.i26.ch25
      K.i25.ch18
      M.i26.ch17
      M.i27.ch6
    }
    packet Pk26 id 52 group 2 {
      M.Aai28.ch12
      i33.ch9
      K.i25.ch30
      M.N.i30.ch2
      M.i26.ch9
      i33.ch29
      M.i34.ch6
      M.i27.ch27
      i23.ch27
      i33.ch14
      M.i24.ch12
      M.i32.ch27
    }
    packet Pk27 group 3 {
      i23.ch12
      M.i34.ch10
      K.i31.ch13
      M.N.i30.ch29
      i23.ch19
      M.Aai29.ch9
      M.Aai28.ch22
      M.Aai29.ch8
      M.Aai29.ch24
      M.N.i30.ch11
      M.i24.ch3
      M.i26.ch7
    }
    packet Pk28 id 56 group 0 {
      M.i24.ch14
      M.N.i30.ch21
      i23.ch31
      i23.ch11
      M.i26.ch15
      K.i25.ch29
      i23.ch29
      M.i26.ch0
      K.i25.ch14
      M.i32.ch10
      M.i24.ch25
      M.i32.ch8
    }
    packet Pk29 id 58 group 0 {
      M.i32.ch26
      K.i31.ch24
      M.Aai28.ch25
      M.i24.ch24
      M.Aai28.ch23
      M.i27.ch29
      M.i32.ch15
      i23.ch26
      M.Aai29.ch27
      K.i31.ch21
      M.i32.ch11
      M.i26.ch8
    }
    packet Pk30 group 0 {
      M.Aai29.ch32
      i33.ch24
      M.N.i30.ch18
      M.N.i30.ch26
      M.i27.ch13
      M.N.i30.ch3
      M.i24.ch2
      i33.ch10
      M.Aai28.ch15
      M.Aai28.ch26
      K.i25.ch12
      M.i34.ch30
    }
    packet Pk31 group 0 {
      i23.ch13
      M.Aai29.ch4
      M.i27.ch20
      K.i31.ch3
      M.N.i30.ch8
      M.i24.ch6
      M.Aai28.ch9
      M.Aai28.ch4
      i23.ch15
      M.N.i30.ch31
      M.i32.ch32
    }
    packet Pk32 group 3 {
      M.i32.ch5
      M.Aai29.ch1
      K.i25.ch17
      M.i27.ch7
      M.i24.ch10
      i23.ch22
      M.i26.ch4
      M.Aai28.ch1
      M.i27.ch24
      M.N.i30.ch27
      M.i27.ch10
    }
  } omit {
    M.i24.ch21
    M.i27.ch8
  }
}
}
deployment topology Top37 {
  import K.Top36
  instance i33
  instance M.i27
  instance M.Aai29
  instance M.i34
  instance M.Aai28
  instance K.i31
  instance i23
  instance M.i26
  instance M.N.i30
  instance M.i24
  instance M.i32
  instance K.i25
  connections G0 {
    M.i24.po4 -> i23.pi1[2]
    M.N.i30.po4 -> i23.x0i8[0]
    K.i31.x1o11 -> M.Aai28.x0i31
    M.Aai29.x0o23 -> M.i26.x1i10
    i23.x5o0 -> M.i27.x0i7[0]
    i33.x0o12 -> M.Aai28.x1i25
    M.i27.x0o28 -> K.i31.x1i28
    M.Aai28.x0o23 -> M.Aai28.x0i31[0]
    M.i27.x0o20[0] -> M.Aai28.x0i32
    M.i32.x0o21 -> M.Aai29.x0i32
    M.i26.x1o17 -> K.i31.pi11
    K.i31.x0o30[0] -> M.Aai28.x1i12
    M.N.i30.po1[0] -> K.i31.x0i11[0]
    K.i31.x1o20 -> i23.x5i4
    i33.x1o20 -> M.i32.pi0
    M.Aai28.x0o13[0] -> M.i27.x1i14
    M.i34.po0 -> M.i26.x0i0
  }
  connections G1 {
    M.i32.x0o13[0] -> M.i26.x1i14
    M.i27.x0o13 -> M.Aai28.x1i14
    M.Aai28.x1o2[0] -> M.Aai29.x0i26
    i33.x0o21 -> M.i27.x1i8[1]
    M.i27.x1o7 -> K.i31.pi6
    i23.po14[0] -> M.i26.x1i9[0]
    i23.x0o18[0] -> M.i26.x1i22
    i33.x1o4[0] -> K.i31.x1i28
    M.i27.po7 -> M.i27.x1i18
    M.Aai29.x1o2 -> K.i31.x1i30
    M.i32.x0o30 -> M.Aai28.x0i26[0]
    M.i24.po0 -> M.Aai29.x0i0
    M.Aai28.x0o3 -> M.i27.x0i11
    K.i31.x0o18[0] -> M.Aai28.pi0
    K.i25.po0 -> K.i31.x1i21
    M.i32.x0o24 -> K.i31.x0i0
    M.i24.po1[0] -> M.N.i30.pi3
    M.i27.x0o10 -> i23.pi33
    M.i32.x1o0 -> M.i26.x0i0[0]
    i33.po5[0] -> i23.x0i0[0]
    K.i25.po0 -> i23.pi22
    M.i34.po0[1] -> i23.pi16[1]
    M.i27.x1o24 -> M.i26.x0i17
    M.Aai29.x0o9 -> K.i31.x0i0
    K.i31.x1o23[0] -> i33.x1i18[0]
    M.i32.x1o20 -> M.i32.pi6[1]
    M.i32.x0o27 -> K.i31.x0i14
    M.Aai29.x1o24 -> M.Aai29.x0i6
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.Aai29.ch6
      K.i31.ch15
      M.N.i30.ch12
      K.i25.ch8
      i23.ch6
      i23.ch5
      i23.ch3
      M.i24.ch30
      M.N.i30.ch23
      M.i34.ch2
      i33.ch24
      M.i24.ch16
      M.Aai29.ch14
      M.N.i30.ch19
      M.Aai28.ch1
      M.i34.ch26
      M.N.i30.ch13
      M.N.i30.ch2
      M.i27.ch24
    }
    packet Pk1 id 2 group 1 {
      i33.ch1
      M.i34.ch12
      M.i34.ch3
      M.i27.ch9
      M.Aai29.ch29
      i33.ch16
      i23.ch13
      M.i24.ch31
      M.N.i30.ch4
      M.i34.ch11
      M.N.i30.ch32
      M.i32.ch27
      M.i24.ch26
      i33.ch10
      i33.ch20
      M.N.i30.ch27
      K.i31.ch28
      K.i25.ch10
      K.i25.ch15
    }
    packet Pk2 group 2 {
      K.i25.ch24
      M.Aai28.ch12
      M.i27.ch20
      K.i25.ch3
      M.Aai28.ch11
      K.i25.ch18
      K.i31.ch10
      M.N.i30.ch25
      M.i26.ch16
      M.Aai29.ch16
      M.i32.ch11
      M.Aai29.ch5
      M.i27.ch11
      M.i34.ch27
      M.Aai29.ch4
      K.i31.ch27
      M.i34.ch0
      M.i32.ch10
    }
    packet Pk3 group 1 {
      K.i31.ch8
      M.N.i30.ch3
      M.i34.ch22
      M.i27.ch27
      K.i25.ch29
      M.i32.ch0
      M.i27.ch17
      M.i24.ch32
      M.Aai28.ch8
      K.i25.ch7
      M.i26.ch30
      M.i26.ch4
      M.i24.ch29
      M.i34.ch31
      M.i27.ch14
      M.Aai29.ch31
      M.i24.ch21
      i23.ch22
    }
    packet Pk4 id 8 group 2 {
      M.i26.ch2
      M.N.i30.ch5
      K.i31.ch12
      M.i34.ch19
      K.i25.ch1
      M.i26.ch26
      i33.ch6
      i33.ch15
      M.i32.ch1
      M.i32.ch30
      M.Aai28.ch15
      M.i34.ch30
      M.i24.ch23
      M.Aai29.ch24
      i23.ch15
      M.N.i30.ch18
      M.i26.ch29
      M.i24.ch5
    }
    packet Pk5 id 10 group 3 {
      K.i31.ch26
      M.N.i30.ch15
      M.i26.ch21
      M.i34.ch23
      i23.ch19
      i33.ch12
      K.i31.ch30
      K.i25.ch30
      M.i26.ch10
      K.i31.ch1
      M.i27.ch32
      i33.ch9
      i23.ch11
      M.i27.ch13
      i23.ch17
      K.i25.ch13
      M.i34.ch4
      M.Aai28.ch3
    }
    packet Pk6 id 12 group 3 {
      M.i24.ch7
      M.Aai29.ch20
      K.i25.ch11
      M.N.i30.ch7
      M.Aai28.ch31
      i33.ch8
      K.i31.ch0
      i33.ch11
      K.i25.ch25
      M.Aai29.ch8
      i33.ch28
      K.i31.ch29
      i23.ch0
      M.i24.ch19
      M.i26.ch15
      M.i26.ch20
      M.Aai28.ch17
      M.Aai28.ch18
    }
    packet Pk7 group 0 {
      M.i34.ch21
      M.i24.ch6
      M.i32.ch18
      M.i27.ch7
      M.N.i30.ch26
      M.i34.ch24
      M.i32.ch32
      i23.ch25
      K.i31.ch22
      M.i34.ch9
      M.i27.ch5
      M.Aai28.ch19
      i23.ch8
      i23.ch23
      M.Aai29.ch19
      M.N.i30.ch28
      M.i32.ch8
      M.N.i30.ch8
    }
    packet Pk8 id 16 group 2 {
      M.i34.ch16
      i33.ch32
      K.i31.ch18
      i33.ch26
      M.i24.ch2
      K.i31.ch2
      i33.ch7
      i23.ch26
      M.Aai29.ch1
      K.i25.ch23
      i33.ch5
      M.i27.ch26
      K.i31.ch9
      K.i25.ch22
      K.i25.ch28
      M.i32.ch7
      M.i26.ch19
      M.Aai28.ch14
    }
    packet Pk9 id 18 group 0 {
      K.i31.ch3
      M.i32.ch15
      M.i26.ch3
      M.Aai28.ch10
      M.i27.ch22
      M.i34.ch17
      M.i24.ch3
      K.i31.ch17
      M.Aai28.ch0
      K.i25.ch0
      i33.ch22
      M.i24.ch12
      M.i34.ch18
      M.i26.ch1
      i33.ch29
      K.i31.ch31
      M.i32.ch28
      M.i27.ch23
    }
    packet Pk10 group 0 {
      M.i32.ch20
      i23.ch9
      M.Aai29.ch17
      M.N.i30.ch22
      i23.ch27
      M.Aai29.ch28
      M.Aai29.ch22
      M.i26.ch32
      K.i31.ch25
      M.i27.ch16
      M.i26.ch6
      M.N.i30.ch21
      M.i24.ch27
      M.i27.ch19
      M.i24.ch28
      M.i32.ch24
      K.i25.ch9
      M.Aai29.ch3
    }
    packet Pk11 group 2 {
      M.Aai28.ch32
      M.N.i30.ch30
      M.Aai29.ch30
      M.i32.ch3
      M.i24.ch1
      M.N.i30.ch1
      M.i26.ch31
      i23.ch24
      M.i26.ch7
      M.Aai28.ch23
      M.Aai29.ch32
      M.Aai28.ch26
      M.N.i30.ch16
      i33.ch2
      M.i26.ch24
      M.N.i30.ch6
      i33.ch23
      K.i31.ch23
    }
  } omit {
    M.Aai28.ch28
    M.i24.ch9
    M.Aai29.ch15
    M.Aai29.ch25
    M.i32.ch13
    M.i24.ch4
    M.i34.ch8
    K.i31.ch14
    M.i27.ch29
    i23.ch18
    M.i24.ch8
    M.i34.ch15
    K.i31.ch11
    i33.ch17
    M.N.i30.ch9
    M.i32.ch12
    M.Aai29.ch12
    M.Aai28.ch24
    K.i25.ch19
    i23.ch2
    i23.ch21
    M.i32.ch6
    M.Aai28.ch22
    M.Aai29.ch27
    M.i24.ch0
    M.i34.ch10
    M.i32.ch5
    M.i34.ch13
    M.Aai28.ch25
    K.i31.ch19
    M.Aai28.ch7
    M.Aai28.ch6
    M.i27.ch10
    M.i27.ch2
    M.Aai28.ch2
    i33.ch25
    M.i27.ch15
    M.i34.ch20
    M.Aai28.ch29
    K.i25.ch12
    M.i32.ch2
    M.Aai28.ch21
    K.i25.ch31
    M.i32.ch31
    M.Aai29.ch23
    M.Aai29.ch7
    M.N.i30.ch24
    i33.ch31
    K.i31.ch6
    i23.ch14
    M.i27.ch3
    M.i34.ch14
    K.i25.ch14
    M.i26.ch12
    K.i31.ch24
    M.i26.ch17
    M.Aai29.ch18
    M.i26.ch0
    M.i34.ch32
    M.i27.ch6
    K.i25.ch6
    i33.ch0
    K.i25.ch2
    M.i27.ch1
    M.Aai29.ch9
    i23.ch20
    M.i24.ch17
    M.Aai28.ch20
    M.N.i30.ch0
    i33.ch30
    i23.ch7
    K.i31.ch21
    M.N.i30.ch10
    M.i26.ch9
    M.Aai28.ch9
    M.i26.ch22
    i23.ch30
    M.Aai29.ch0
    i33.ch14
    M.N.i30.ch31
    M.i32.ch23
    K.i25.ch32
    M.i24.ch15
    K.i25.ch17
    i23.ch4
    M.i24.ch10
    M.i34.ch28
    i23.ch31
    M.i27.ch30
    M.i27.ch8
    M.i24.ch22
    K.i31.ch13
    M.i32.ch22
    M.Aai29.ch11
    i33.ch21
    M.Aai28.ch30
    i33.ch18
    M.i24.ch13
    M.i26.ch14
    M.Aai29.ch2
    i23.ch12
    M.i27.ch31
    M.i32.ch21
    K.i31.ch5
    M.i26.ch11
    M.i27.ch21
    M.Aai29.ch21
    i23.ch1
    M.i32.ch9
    M.Aai28.ch4
    K.i31.ch7
    K.i25.ch21
    M.Aai28.ch13
    M.i34.ch25
    i33.ch4
    M.Aai29.ch26
    M.i32.ch25
    M.i32.ch19
    M.i24.ch24
    K.i25.ch16
    M.i32.ch17
    i33.ch13
    M.i26.ch5
    M.i26.ch28
    M.i26.ch27
    K.i25.ch27
    M.i32.ch4
    M.i26.ch13
    M.i27.ch28
    M.N.i30.ch14
    M.i34.ch5
    M.i34.ch1
    M.i27.ch12
    M.N.i30.ch20
    i23.ch29
    K.i25.ch26
    M.i34.ch6
    M.Aai28.ch16
    K.i31.ch4
    K.i25.ch20
    M.i24.ch18
    M.i34.ch29
    K.i31.ch32
    M.Aai28.ch5
    M.i24.ch25
    M.i34.ch7
    K.i25.ch4
    M.i26.ch18
    M.N.i30.ch17
    M.i27.ch4
    M.Aai28.ch27
    M.i27.ch18
    M.i26.ch25
    M.N.i30.ch11
    M.Aai29.ch10
    M.Aai29.ch13
    M.i24.ch14
    M.i32.ch14
    M.i24.ch11
    M.N.i30.ch29
    i33.ch3
    i23.ch16
    i23.ch28
    M.i32.ch26
    M.i26.ch8
    K.i31.ch16
    M.i32.ch16
    M.i32.ch29
    K.i31.ch20
    M.i27.ch25
    K.i25.ch5
    M.i27.ch0
    M.i26.ch23
    i33.ch19
    i23.ch10
    i23.ch32
    i33.ch27
    M.i24.ch20
  }
}
