module M {
dictionary enum E1: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
module M {
array A6 = [5] bool
}
module M {
module N {
enum E10 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
}
module K {
dictionary struct S12 { f2: [1] M.A5, f11: I64, f4: M.A6, f15: M.A5, f30: M.N.E8, f27: M.N.E10, f8: [1] S3, f17: bool, f14: U8, f25: [2] U16, f28: [3] U64, f32: F64, f3: [3] I32, f6: F32, f22: M.A6, f16: U32, f23: F64, f24: U32, f26: M.N.A2, f21: U8, f29: M.N.E10, f10: [1] S3, f19: U16, f33: [3] U32, f18: U16, f31: I16, f12: M.E1, f9: U32, f5: bool, f20: S3, f0: S3, f1: M.N.E8, f7: F64, f13: I8 }
}
constant c17 = M.Aac7
module K {
struct S20 { f1: [1] I16, f3: [3] I64, f4: U32, f0: I32, f5: U32, f2: F64 }
}
module M {
struct S21 { f2: U64, f4: K.S20, f0: U8, f6: U16, f3: I32, f1: I16, f5: U32 }
}
module K {
port P24(a0: M.A6, a1: K.E19, ref a2: K.A13)
}
module M {
state machine SM26 {
  action a0
  action a1
  action a2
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
  choice C0 { if g0 enter C1 else do { a0 } enter S30 }
  choice C1 { if g0 enter C2 else do { a1, a0 } enter C3 }
  choice C2 { if g0 enter C3 else enter S32 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 do { a1, a1 } enter S0 else enter S30 }
  state S0 { on s31 enter S1
    on s2 enter S1
    on s8 enter S27
    on s33 enter S32
    on s23 enter S10 }
  state S1 { on s4 enter S2
    initial enter Sub1
    state Sub1 }
  state S2 { on s1 do { a2 } enter S3
    initial enter Sub2
    state Sub2 }
  state S3 { on s31 enter S4
    on s3 enter S12
    on s29 if g0 do { a0, a0 } enter S0
    on s7 do { a1, a2 } enter C4
    on s15 do { a1 } enter S25 }
  state S4 { on s6 do { a1 } enter S5
    on s1 enter S11
    on s29 enter C4
    on s2 enter C4
    on s22 if g0 do { a1 } enter C4
    on s14 enter S32 }
  state S5 { on s24 enter S6 }
  state S6 { on s8 enter S7 }
  state S7 { on s13 enter S8
    on s7 do { a0 } enter C3
    on s14 do { a2 }
    on s17 if g0 enter C2 }
  state S8 { on s7 enter S9 }
  state S9 { on s20 enter S10
    on s28 if g0 enter C3
    on s12 enter C4
    on s10 enter C0
    on s1 if g0 do { a2 } enter C3 }
  state S10 { on s19 do { a2 } enter S11
    initial enter Sub10
    state Sub10 }
  state S11 { on s31 do { a2 } enter S12
    on s7 if g0 do { a2, a1 } enter S16
    on s25 do { a2 } enter S18
    on s4 enter C0
    on s9 do { a1 } }
  state S12 { on s3 do { a2 } enter S13 }
  state S13 { on s2 enter S14
    on s3 enter S18
    on s12 do { a0 }
    on s29 do { a0 } }
  state S14 { on s2 do { a1, a0 } enter S15
    on s12 enter S29 }
  state S15 { on s14 enter S16
    on s27 enter C1
    initial enter Sub15
    state Sub15 }
  state S16 { on s28 enter S17
    on s3 do { a2 }
    on s31 enter S2
    on s7 enter S13
    on s30 if g0 do { a1 } enter S12 }
  state S17 { on s5 do { a1, a2 } enter S18
    on s25 do { a1 } }
  state S18 { on s5 enter S19
    on s32 enter S19
    on s31 do { a0 }
    initial enter Sub18
    state Sub18 }
  state S19 { on s10 do { a1 } enter S20 }
  state S20 { on s26 do { a1 } enter S21
    on s12 do { a1 } enter S30
    on s29 do { a0 } enter C1
    on s32 enter S28 }
  state S21 { on s9 enter S22 }
  state S22 { on s19 enter S23 }
  state S23 { on s14 do { a1 } enter S24
    initial enter Sub23
    state Sub23 }
  state S24 { on s8 do { a1 } enter S25 }
  state S25 { on s7 enter S26
    on s1 enter S26
    on s10 do { a2 } enter S23
    on s21 do { a2 }
    on s31 do { a1 } }
  state S26 { on s9 do { a0 } enter S27
    on s18 do { a1 } enter C3
    on s32 enter C2
    on s33 do { a2, a0 } enter C1
    on s20 do { a2 } }
  state S27 { on s33 do { a1 } enter S28
    on s24 enter C1 }
  state S28 { on s2 enter S29
    on s33 enter S30
    on s17 if g0 do { a0 } enter C3
    on s20 do { a1 }
    on s14 enter S32
    on s5 do { a1 } }
  state S29 { on s17 enter S30 }
  state S30 { on s30 enter S31 }
  state S31 { on s33 do { a2, a0 } enter S32
    on s2 if g0 enter C2
    on s11 do { a0 }
    on s20 if g0 do { a0, a0 } enter S13
    on s1 if g0 enter S31 }
  state S32 { on s3 enter S33
    on s22 do { a1 } }
  state S33 { on s26 enter C0 }
}
}
module M {
interface If30 {
  guarded input port x3i0: [1] K.P24
  sync input port x3i1: M.N.P25
  sync input port x3i2: [2] K.P24
}
}
module M {
module N {
interface If31 {
  guarded input port x4i0: K.P24
  sync input port x4i1: [3] M.P22
  output port x4o2: [1] K.P24
  import M.If30
}
}
}
module K {
passive component BBC33 {
  command reg port cmdRegOut
  telemetry port tlmOut
  event port eventOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  product send port productSendOut
  text event port textEventOut
  param get port prmGetOut
  product request port productRequestOut
  command recv port cmdIn
  param set port prmSetOut
  product get port productGetOut
  time get port timeGetOut
  product record rec4: M.S18 array
  param prm22: I64 default 1
  event ev12(a0: I16, a1: M.N.E15) severity diagnostic format "e {} {}"
  event ev18() severity diagnostic format "e"
  product record rec3: M.E1 array
  output port po8: [6] M.P22
  product record rec31: M.N.A2
  event ev23() severity diagnostic format "e"
  telemetry ch0: M.N.E10
  output port po6: [2] M.N.P25
  product record rec29: M.S21
  param prm17: F32 default 1
  product record rec18: K.S12
  param prm4: I16 default 1
  telemetry ch1: U64
  product record rec10: F64
  event ev10() severity diagnostic format "e"
  event ev27(a0: M.N.A2) severity warning low format "e {}"
  sync command cmd15()
  guarded command cmd7(a0: I8, a1: M.A5)
  param prm23: U8 default 1
  param prm10: U32 default 1
  param prm24: F32 default 1
  telemetry ch2: M.A6
  sync command cmd31(a0: T16)
  product record rec20: K.A13
  event ev9(a0: M.N.E10) severity warning low format "e {}"
  param prm15: F64 default 1
  param prm32: U64 default 1
  product record rec12: M.A6 array
  product record rec27: M.N.E10
  event ev25() severity diagnostic format "e"
  sync command cmd6(a0: U8)
  product record rec25: M.A6 array
  product container cont3
  event ev7() severity warning low format "e"
  guarded command cmd18(a0: M.N.E10, a1: M.S18)
  event ev6(a0: M.A5, a1: I64) severity warning low format "e {} {}"
  guarded command cmd5(a0: M.N.A2, a1: I64)
  product record rec7: U64 array
  event ev28() severity diagnostic format "e"
  sync command cmd30()
  output port po4: [6] P23
  param prm8: I16 default 1
  sync command cmd9()
  event ev11() severity diagnostic format "e"
  output port po7: P23
  event ev24() severity diagnostic format "e"
  event ev4(a0: I32, a1: K.A13) severity warning low format "e {} {}"
  sync command cmd25()
  event ev19(a0: K.A13, a1: M.N.E15) severity diagnostic format "e {} {}"
  event ev13(a0: bool, a1: M.S18) severity activity high format "e {} {}"
  param prm25: F32 default 1
  product record rec32: M.S21 array
  product record rec0: K.S12
  param prm13: I16 default 1
  sync command cmd23()
  param prm9: I8 default 1
  param prm27: U16 default 1
  param prm0: I64 default 1
  output port po9: [1] M.P22
  sync command cmd12()
  param prm28: I64 default 1
  guarded command cmd27()
  product container cont4
  event ev33() severity warning low format "e"
  event ev14(a0: bool) severity diagnostic format "e {}"
  product record rec16: F32
  param prm30: U8 default 1
  param prm1: I64 default 1
  param prm31: I64 default 1
  output port po3: [6] M.P22
  guarded command cmd11(a0: U64)
  output port po0: P23
  param prm6: U16 default 1
  param prm14: U16 default 1
  event ev0(a0: M.A5) severity diagnostic format "e {}"
  product record rec33: K.T14
  guarded command cmd24(a0: K.E19, a1: S3)
  product record rec19: U64
  param prm33: I8 default 1
  event ev17(a0: I64, a1: K.E19) severity warning low format "e {} {}"
  telemetry ch7: I64
  event ev32(a0: M.E1) severity warning low format "e {}"
  guarded command cmd3()
  param prm12: U64 default 1
  import M.N.If28
  sync command cmd10()
  telemetry ch4: F32 update on change
  param prm3: I32 default 1
  product record rec1: K.S12 array
  guarded command cmd1()
  sync command cmd20(a0: M.E1, a1: K.T14)
  product record rec17: I8 array
  product record rec11: U64
  guarded input port pi10: M.P22
  product record rec8: K.T14
  output port po2: [3] K.P24
  product container cont2
  guarded command cmd17(a0: U64, a1: U8)
  product record rec14: K.S20
  product record rec23: M.N.E15 array
  guarded command cmd13(a0: M.S18, a1: K.A13)
  param prm26: U64 default 1
  event ev1(a0: I8, a1: U8) severity activity high format "e {} {}"
  event ev5() severity activity high format "e"
  product record rec28: I64 array
  guarded input port pi5: M.P22
  product record rec13: M.N.E8
  import M.If30
  guarded command cmd28(a0: U8, a1: I8)
  sync command cmd8(a0: T16)
  product record rec5: M.E1
  guarded input port pi1: K.P24
  param prm18: U16 default 1
  event ev22(a0: F64, a1: bool) severity warning low format "e {} {}"
  sync command cmd0()
  event ev26(a0: U16) severity activity high format "e {}"
  event ev8() severity activity high format "e"
  telemetry ch8: U16 update on change
  sync command cmd22()
  product container cont0
  product record rec22: M.N.A2
  product record rec24: T16 array
  param prm29: I16 default 1
  guarded command cmd29(a0: M.S18)
  telemetry ch6: I32
  param prm5: I64 default 1
  product record rec2: I32 array
  product record rec9: M.S18
  sync input port pi11: [6] K.P24
  event ev3(a0: M.S21) severity diagnostic format "e {}"
  param prm19: I64 default 1
  telemetry ch3: I32 update on change
  telemetry ch5: U32
  product record rec15: M.N.E15
  guarded command cmd21()
  product record rec26: M.S18
  product record rec6: I32
  guarded command cmd4(a0: T16)
  event ev29(a0: S3) severity activity high format "e {}"
  guarded command cmd33(a0: M.N.E8)
  event ev2(a0: U8) severity diagnostic format "e {}"
  param prm20: F64 default 1
  guarded command cmd2(a0: M.N.E10)
  product record rec30: U16
  event ev16() severity activity high format "e"
  param prm7: I32 default 1
  guarded command cmd26(a0: K.T14, a1: U8)
  sync command cmd19(a0: F32)
  event ev15(a0: M.N.E10, a1: U8) severity diagnostic format "e {} {}"
  sync command cmd16()
  product container cont1
  event ev30(a0: M.S18) severity warning low format "e {}"
  sync command cmd32(a0: U32)
  event ev31(a0: U64) severity activity high format "e {}"
  param prm11: U16 default 1
  event ev20(a0: M.N.E8) severity activity high format "e {}"
  event ev21() severity diagnostic format "e"
  param prm16: I64 default 1
  param prm21: U32 default 1
  guarded command cmd14()
  product record rec21: I32 array
  param prm2: I16 default 1
}
}
deployment topology Top36 {
  instance M.Aai35
  connections G0 {
    M.Aai35.po10 -> M.Aai35.x3i1
    M.Aai35.x0o1[0] -> M.Aai35.pi6
    M.Aai35.x0o3[0] -> M.Aai35.x4i0
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.Aai35.ch27
      M.Aai35.ch6
    }
    packet Pk1 group 1 {
      M.Aai35.ch24
      M.Aai35.ch9
    }
    packet Pk2 id 4 group 0 {
      M.Aai35.ch21
      M.Aai35.ch0
    }
    packet Pk3 id 6 group 1 {
      M.Aai35.ch30
      M.Aai35.ch2
    }
    packet Pk4 group 2 {
      M.Aai35.ch31
      M.Aai35.ch22
    }
    packet Pk5 id 10 group 2 {
      M.Aai35.ch12
      M.Aai35.ch3
    }
    packet Pk6 id 12 group 2 {
      M.Aai35.ch18
      M.Aai35.ch25
    }
    packet Pk7 group 0 {
      M.Aai35.ch26
    }
    packet Pk8 id 16 group 0 {
      M.Aai35.ch32
    }
    packet Pk9 group 2 {
      M.Aai35.ch16
    }
    packet Pk10 id 20 group 3 {
      M.Aai35.ch15
    }
    packet Pk11 id 22 group 2 {
      M.Aai35.ch1
    }
  } omit {
    M.Aai35.ch4
    M.Aai35.ch13
    M.Aai35.ch10
    M.Aai35.ch20
    M.Aai35.ch33
    M.Aai35.ch11
    M.Aai35.ch14
    M.Aai35.ch5
    M.Aai35.ch8
    M.Aai35.ch28
    M.Aai35.ch17
    M.Aai35.ch19
    M.Aai35.ch23
    M.Aai35.ch29
    M.Aai35.ch7
  }
}
module K {
deployment topology Top38 {
  instance M.Aai35
  connections G0 {
    M.Aai35.x0o28[0] -> M.Aai35.x0i2
    M.Aai35.x0o31 -> M.Aai35.x0i5[1]
    M.Aai35.x0o33[0] -> M.Aai35.x0i5
    M.Aai35.x1o9 -> M.Aai35.x0i27[2]
    M.Aai35.x0o3[0] -> M.Aai35.x0i2[1]
    M.Aai35.x0o30 -> M.Aai35.x0i18[2]
    M.Aai35.x0o21[0] -> M.Aai35.x0i7[1]
    M.Aai35.x1o2[0] -> M.Aai35.x0i13
    M.Aai35.x0o19 -> M.Aai35.x0i24[0]
    M.Aai35.x1o11 -> M.Aai35.x0i27[1]
    M.Aai35.x1o5 -> M.Aai35.pi5
    M.Aai35.x0o11 -> M.Aai35.x0i5
    M.Aai35.x0o29 -> M.Aai35.x0i16
    M.Aai35.x1o8 -> M.Aai35.pi9
    M.Aai35.x0o0 -> M.Aai35.x0i16[1]
    M.Aai35.x0o20[0] -> M.Aai35.x0i5[1]
    M.Aai35.x4o2 -> M.Aai35.x0i23
    M.Aai35.x0o9[0] -> M.Aai35.x0i16
    M.Aai35.x1o1[0] -> M.Aai35.x0i5
    M.Aai35.x0o25[0] -> M.Aai35.pi11
    M.Aai35.po7 -> M.Aai35.x0i5
    M.Aai35.x0o1 -> M.Aai35.x0i23
    M.Aai35.x1o3[0] -> M.Aai35.x4i0
    M.Aai35.x1o0 -> M.Aai35.x0i32
    M.Aai35.x1o2[1] -> M.Aai35.pi6[0]
    M.Aai35.x1o3[1] -> M.Aai35.x3i2
    M.Aai35.x0o20[1] -> M.Aai35.x0i5[1]
  }
  connections G1 {
    M.Aai35.x0o8 -> M.Aai35.x0i5[0]
    M.Aai35.x1o1 -> M.Aai35.x0i5[0]
    M.Aai35.x0o19 -> M.Aai35.x0i5
    M.Aai35.x1o9[1] -> M.Aai35.x0i10
    M.Aai35.x0o33 -> M.Aai35.x0i26
    M.Aai35.x0o14 -> M.Aai35.pi9
    M.Aai35.po10[0] -> M.Aai35.x3i1[0]
    M.Aai35.po4 -> M.Aai35.pi9[0]
    M.Aai35.x0o0[1] -> M.Aai35.x4i1[0]
    M.Aai35.x1o9 -> M.Aai35.x0i15[2]
    M.Aai35.x1o8 -> M.Aai35.x0i32
    M.Aai35.x1o11 -> M.Aai35.x0i7
    M.Aai35.x1o5[1] -> M.Aai35.pi5
    M.Aai35.x1o9[3] -> M.Aai35.x0i7
    M.Aai35.x1o1[2] -> M.Aai35.x4i1[1]
    M.Aai35.po1[0] -> M.Aai35.x0i5
    M.Aai35.x0o14[1] -> M.Aai35.x0i32[0]
    M.Aai35.x0o28 -> M.Aai35.pi11
    M.Aai35.x0o22 -> M.Aai35.x0i27
    M.Aai35.x0o14[2] -> M.Aai35.pi5
    M.Aai35.x1o7 -> M.Aai35.pi3[0]
    M.Aai35.x1o4 -> M.Aai35.pi5
    M.Aai35.x1o8 -> M.Aai35.pi5
    M.Aai35.x0o1 -> M.Aai35.x3i0
    M.Aai35.x1o8 -> M.Aai35.pi9[0]
    M.Aai35.po2[0] -> M.Aai35.x0i26[2]
    M.Aai35.po8[0] -> M.Aai35.x3i2
    M.Aai35.x1o1 -> M.Aai35.x4i1
  }
  connections G2 {
    M.Aai35.x1o3[2] -> M.Aai35.x1i10[2]
  }
  connections G3 {
    M.Aai35.x1o2 -> M.Aai35.x0i23[0]
    M.Aai35.x0o19[2] -> M.Aai35.x4i1
    M.Aai35.x0o4 -> M.Aai35.pi9[0]
    M.Aai35.x1o4 -> M.Aai35.pi5
    M.Aai35.x0o8 -> M.Aai35.x0i5[0]
    M.Aai35.x0o28[2] -> M.Aai35.x3i0
    M.Aai35.x0o20[2] -> M.Aai35.x4i1[2]
    M.Aai35.x1o9 -> M.Aai35.x3i1[0]
    M.Aai35.x1o8 -> M.Aai35.pi5
    M.Aai35.x0o20 -> M.Aai35.x0i26
  }
  connections G4 {
    M.Aai35.x0o9 -> M.Aai35.x0i24
    M.Aai35.x0o21[1] -> M.Aai35.x3i1[0]
    M.Aai35.x1o8 -> M.Aai35.pi5
    M.Aai35.x0o21 -> M.Aai35.x0i15[2]
    M.Aai35.x1o2 -> M.Aai35.x3i0
    M.Aai35.x0o20 -> M.Aai35.x0i16[1]
    M.Aai35.x1o1 -> M.Aai35.x0i26
    M.Aai35.x0o12 -> M.Aai35.x0i26[2]
    M.Aai35.x0o17 -> M.Aai35.x0i32
    M.Aai35.x0o4 -> M.Aai35.pi9
    M.Aai35.po0[0] -> M.Aai35.pi5
    M.Aai35.x0o22[1] -> M.Aai35.x0i7
  }
  connections G5 {
    M.Aai35.x0o9[2] -> M.Aai35.x0i24[0]
    M.Aai35.x1o2 -> M.Aai35.x0i13
    M.Aai35.x1o1[5] -> M.Aai35.x4i1[1]
    M.Aai35.po0 -> M.Aai35.pi9
    M.Aai35.po10[1] -> M.Aai35.x0i7
    M.Aai35.x1o9 -> M.Aai35.x0i7[0]
    M.Aai35.po0 -> M.Aai35.pi5
    M.Aai35.x0o4 -> M.Aai35.pi5[0]
    M.Aai35.x1o3 -> M.Aai35.x0i13
    M.Aai35.x0o1[2] -> M.Aai35.x3i0
    M.Aai35.po8[1] -> M.Aai35.x3i2
    M.Aai35.x1o3 -> M.Aai35.x0i23
    M.Aai35.x1o2 -> M.Aai35.x1i6[5]
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.Aai35.ch14
      M.Aai35.ch16
      M.Aai35.ch12
      M.Aai35.ch10
      M.Aai35.ch32
      M.Aai35.ch0
      M.Aai35.ch25
      M.Aai35.ch18
      M.Aai35.ch28
      M.Aai35.ch5
      M.Aai35.ch6
      M.Aai35.ch2
      M.Aai35.ch7
    }
    packet Pk1 group 0 {
      M.Aai35.ch26
      M.Aai35.ch4
      M.Aai35.ch33
      M.Aai35.ch27
      M.Aai35.ch17
      M.Aai35.ch13
      M.Aai35.ch20
      M.Aai35.ch15
      M.Aai35.ch11
      M.Aai35.ch31
      M.Aai35.ch29
      M.Aai35.ch30
    }
  } omit {
    M.Aai35.ch8
    M.Aai35.ch3
    M.Aai35.ch21
    M.Aai35.ch22
    M.Aai35.ch19
    M.Aai35.ch24
    M.Aai35.ch9
    M.Aai35.ch23
    M.Aai35.ch1
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      M.Aai35.ch30
      M.Aai35.ch18
      M.Aai35.ch33
      M.Aai35.ch25
      M.Aai35.ch8
      M.Aai35.ch19
      M.Aai35.ch27
    }
    packet Pk1 id 2 group 3 {
      M.Aai35.ch4
      M.Aai35.ch20
      M.Aai35.ch29
      M.Aai35.ch10
      M.Aai35.ch0
      M.Aai35.ch7
      M.Aai35.ch11
    }
    packet Pk2 id 4 group 2 {
      M.Aai35.ch5
      M.Aai35.ch9
      M.Aai35.ch23
      M.Aai35.ch24
      M.Aai35.ch22
      M.Aai35.ch15
      M.Aai35.ch2
    }
    packet Pk3 group 1 {
      M.Aai35.ch32
      M.Aai35.ch21
      M.Aai35.ch3
      M.Aai35.ch14
      M.Aai35.ch17
      M.Aai35.ch16
      M.Aai35.ch13
    }
    packet Pk4 id 8 group 0 {
      M.Aai35.ch28
      M.Aai35.ch12
      M.Aai35.ch6
      M.Aai35.ch1
      M.Aai35.ch31
      M.Aai35.ch26
    }
  }
  telemetry packets PS2 {
    packet Pk0 group 3 {
      M.Aai35.ch24
    }
    packet Pk1 id 2 group 3 {
      M.Aai35.ch9
    }
    packet Pk2 id 4 group 2 {
      M.Aai35.ch30
    }
    packet Pk3 id 6 group 3 {
      M.Aai35.ch28
    }
    packet Pk4 group 2 {
      M.Aai35.ch7
    }
    packet Pk5 group 0 {
      M.Aai35.ch22
    }
    packet Pk6 group 1 {
      M.Aai35.ch23
    }
    packet Pk7 id 14 group 1 {
      M.Aai35.ch25
    }
    packet Pk8 id 16 group 2 {
      M.Aai35.ch29
    }
    packet Pk9 id 18 group 3 {
      M.Aai35.ch13
    }
    packet Pk10 group 0 {
      M.Aai35.ch6
    }
    packet Pk11 group 0 {
      M.Aai35.ch33
    }
    packet Pk12 group 3 {
      M.Aai35.ch11
    }
    packet Pk13 group 3 {
      M.Aai35.ch27
    }
    packet Pk14 group 1 {
      M.Aai35.ch1
    }
    packet Pk15 group 0 {
      M.Aai35.ch0
    }
    packet Pk16 group 0 {
      M.Aai35.ch18
    }
    packet Pk17 id 34 group 0 {
      M.Aai35.ch10
    }
    packet Pk18 id 36 group 2 {
      M.Aai35.ch12
    }
    packet Pk19 group 0 {
      M.Aai35.ch14
    }
    packet Pk20 group 1 {
      M.Aai35.ch2
    }
    packet Pk21 id 42 group 0 {
      M.Aai35.ch32
    }
    packet Pk22 group 3 {
      M.Aai35.ch17
    }
    packet Pk23 id 46 group 2 {
      M.Aai35.ch19
    }
    packet Pk24 group 2 {
      M.Aai35.ch21
    }
    packet Pk25 group 0 {
      M.Aai35.ch15
    }
    packet Pk26 group 3 {
      M.Aai35.ch31
    }
    packet Pk27 group 3 {
      M.Aai35.ch8
    }
    packet Pk28 id 56 group 3 {
      M.Aai35.ch16
      M.Aai35.ch16
    }
    packet Pk29 group 1 {
      
    }
    packet Pk30 group 1 {
      
    }
    packet Pk31 group 0 {
      
    }
    packet Pk32 group 1 {
      
    }
    packet Pk33 id 66 group 2 {
      
    }
  } omit {
    M.Aai35.ch3
    M.Aai35.ch5
    M.Aai35.ch20
    M.Aai35.ch4
    M.Aai35.ch26
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 0 {
      M.Aai35.ch24
      M.Aai35.ch33
      M.Aai35.ch9
    }
    packet Pk1 id 2 group 1 {
      M.Aai35.ch31
      M.Aai35.ch27
      M.Aai35.ch8
      M.Aai35.ch8
    }
    packet Pk2 group 1 {
      M.Aai35.ch25
      M.Aai35.ch32
      M.Aai35.ch20
    }
    packet Pk3 group 3 {
      M.Aai35.ch22
      M.Aai35.ch10
      M.Aai35.ch0
    }
    packet Pk4 id 8 group 2 {
      M.Aai35.ch5
      M.Aai35.ch26
    }
  } omit {
    M.Aai35.ch3
    M.Aai35.ch21
    M.Aai35.ch15
    M.Aai35.ch13
    M.Aai35.ch4
    M.Aai35.ch11
    M.Aai35.ch16
    M.Aai35.ch17
    M.Aai35.ch6
    M.Aai35.ch1
    M.Aai35.ch2
    M.Aai35.ch29
    M.Aai35.ch7
    M.Aai35.ch30
    M.Aai35.ch18
    M.Aai35.ch19
    M.Aai35.ch12
    M.Aai35.ch23
    M.Aai35.ch14
    M.Aai35.ch28
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 1 {
      M.Aai35.ch5
    }
    packet Pk1 group 3 {
      M.Aai35.ch2
    }
    packet Pk2 id 4 group 0 {
      M.Aai35.ch33
    }
    packet Pk3 group 1 {
      M.Aai35.ch17
    }
    packet Pk4 group 2 {
      M.Aai35.ch25
    }
    packet Pk5 group 2 {
      M.Aai35.ch21
    }
    packet Pk6 group 2 {
      M.Aai35.ch23
    }
    packet Pk7 id 14 group 0 {
      M.Aai35.ch24
    }
    packet Pk8 id 16 group 3 {
      M.Aai35.ch26
    }
    packet Pk9 group 1 {
      M.Aai35.ch7
    }
    packet Pk10 group 1 {
      M.Aai35.ch32
    }
    packet Pk11 group 1 {
      M.Aai35.ch22
    }
    packet Pk12 group 0 {
      M.Aai35.ch1
    }
    packet Pk13 id 26 group 1 {
      M.Aai35.ch20
    }
    packet Pk14 id 28 group 1 {
      M.Aai35.ch13
    }
    packet Pk15 group 2 {
      M.Aai35.ch12
    }
    packet Pk16 id 32 group 3 {
      M.Aai35.ch9
    }
    packet Pk17 id 34 group 1 {
      
    }
    packet Pk18 group 1 {
      
    }
    packet Pk19 group 2 {
      
    }
    packet Pk20 group 1 {
      
    }
    packet Pk21 group 0 {
      
    }
    packet Pk22 id 44 group 2 {
      
    }
    packet Pk23 id 46 group 1 {
      M.Aai35.ch23
    }
    packet Pk24 group 3 {
      
    }
    packet Pk25 id 50 group 2 {
      
    }
    packet Pk26 group 2 {
      
    }
    packet Pk27 group 1 {
      
    }
    packet Pk28 id 56 group 2 {
      
    }
    packet Pk29 id 58 group 3 {
      
    }
    packet Pk30 id 60 group 1 {
      
    }
    packet Pk31 id 62 group 0 {
      
    }
    packet Pk32 id 64 group 0 {
      
    }
    packet Pk33 id 66 group 2 {
      
    }
  } omit {
    M.Aai35.ch15
    M.Aai35.ch16
    M.Aai35.ch29
    M.Aai35.ch30
    M.Aai35.ch10
    M.Aai35.ch3
    M.Aai35.ch31
    M.Aai35.ch6
    M.Aai35.ch0
    M.Aai35.ch14
    M.Aai35.ch28
    M.Aai35.ch18
    M.Aai35.ch19
    M.Aai35.ch11
    M.Aai35.ch8
    M.Aai35.ch27
    M.Aai35.ch4
  }
}
}
module K {
topology AaTop39 {
  instance M.Aai35
  connections G0 {
    unmatched M.Aai35.x1o7[0] -> M.Aai35.pi3
    M.Aai35.x4o2 -> M.Aai35.x3i2
    M.Aai35.x0o25[0] -> M.Aai35.pi6
    M.Aai35.po1[0] -> M.Aai35.x0i24
    unmatched M.Aai35.po2 -> M.Aai35.x0i5
    M.Aai35.x0o14[0] -> M.Aai35.pi5[0]
    M.Aai35.x0o28 -> M.Aai35.x3i0[0]
  }
  connections G1 {
    unmatched M.Aai35.x0o33 -> M.Aai35.x0i24[0]
    unmatched M.Aai35.x0o17[0] -> M.Aai35.pi5[0]
    M.Aai35.x0o29[0] -> M.Aai35.x0i5[0]
    M.Aai35.x1o1[0] -> M.Aai35.x0i5[0]
  }
  connections G2 {
    M.Aai35.x0o3[0] -> M.Aai35.pi11
    M.Aai35.po10[0] -> M.Aai35.x0i10
    unmatched M.Aai35.po10 -> M.Aai35.x0i10
    unmatched M.Aai35.x0o28[1] -> M.Aai35.x3i2[1]
  }
  connections G3 {
    M.Aai35.x0o22[0] -> M.Aai35.x0i10[0]
    unmatched M.Aai35.x0o14 -> M.Aai35.pi9[0]
    M.Aai35.po4 -> M.Aai35.pi9[0]
    M.Aai35.x0o22 -> M.Aai35.x3i1[0]
    M.Aai35.x0o0[0] -> M.Aai35.x0i5
    unmatched M.Aai35.x1o8 -> M.Aai35.pi5[0]
    M.Aai35.x1o5[0] -> M.Aai35.pi9
    M.Aai35.x0o4[0] -> M.Aai35.pi9
    unmatched M.Aai35.x1o0[0] -> M.Aai35.pi5
    M.Aai35.x0o11 -> M.Aai35.x4i1
    M.Aai35.x0o8 -> M.Aai35.x0i16
    unmatched M.Aai35.po7[0] -> M.Aai35.x0i26
    M.Aai35.x1o9 -> M.Aai35.x0i10
    unmatched M.Aai35.x0o14 -> M.Aai35.x0i32
    M.Aai35.x0o30 -> M.Aai35.x3i1[0]
    M.Aai35.x0o33 -> M.Aai35.x0i24
    M.Aai35.x1o2[0] -> M.Aai35.x0i2
    unmatched M.Aai35.x1o5[1] -> M.Aai35.pi9
    M.Aai35.x1o3 -> M.Aai35.pi11
    unmatched M.Aai35.x1o9 -> M.Aai35.x0i7[0]
    M.Aai35.x0o12 -> M.Aai35.x0i24
    M.Aai35.x0o0[1] -> M.Aai35.x4i1
  }
  connections G4 {
    M.Aai35.x0o19 -> M.Aai35.x0i16[0]
  }
}
}
module M {
topology Top40 {
  instance M.Aai35
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    M.Aai35.x1o0[0] -> M.Aai35.pi9
  }
}
}
module M {
deployment topology Top41 {
  instance M.Aai35
  import M.Top40
  import K.AaTop39
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog { M.Aai35 }
  event connections instance Fx.evLog { M.Aai35 }
  command connections instance Fx.cmdDisp
  time connections instance Fx.timeSrc
  connections G0 {
    M.Aai35.x0o12 -> M.Aai35.x0i5
    M.Aai35.x1o2 -> M.Aai35.x0i13[1]
    M.Aai35.x0o4[0] -> M.Aai35.x0i32
    M.Aai35.x1o4[0] -> M.Aai35.pi5
    M.Aai35.x1o8 -> M.Aai35.pi9[0]
    M.Aai35.x1o8 -> M.Aai35.pi9[0]
    M.Aai35.po10 -> M.Aai35.x0i7[1]
    M.Aai35.x1o5 -> M.Aai35.x0i32[0]
    M.Aai35.po0[0] -> M.Aai35.pi5[0]
    M.Aai35.x0o11 -> M.Aai35.x0i26
    M.Aai35.x1o9 -> M.Aai35.x0i7
    M.Aai35.po10[1] -> M.Aai35.x0i18[0]
    M.Aai35.x0o1[0] -> M.Aai35.x0i23
    M.Aai35.x0o14 -> M.Aai35.x0i32[0]
    M.Aai35.x0o21 -> M.Aai35.x0i10
    M.Aai35.x0o14 -> M.Aai35.pi5[0]
    M.Aai35.x1o3[0] -> M.Aai35.x3i0
    M.Aai35.x0o3 -> M.Aai35.x4i0[0]
    M.Aai35.po2[0] -> M.Aai35.x0i26
    M.Aai35.x1o4 -> M.Aai35.pi9
    M.Aai35.x4o2 -> M.Aai35.pi11
    M.Aai35.x1o0[0] -> M.Aai35.x0i32[1]
    M.Aai35.po4 -> M.Aai35.pi9[0]
    M.Aai35.x0o21[1] -> M.Aai35.x3i1
    M.Aai35.x0o21 -> M.Aai35.x0i10[0]
    M.Aai35.x1o8[2] -> M.Aai35.pi5
    M.Aai35.x0o4 -> M.Aai35.pi9
    M.Aai35.x0o8[0] -> M.Aai35.x0i16
    M.Aai35.x0o0 -> M.Aai35.x4i1
    M.Aai35.x0o28[0] -> M.Aai35.x0i2[0]
    M.Aai35.x0o31 -> M.Aai35.x0i5[1]
  }
  connections G1 {
    M.Aai35.x1o11 -> M.Aai35.x0i15
    M.Aai35.x0o22[0] -> M.Aai35.x3i1[0]
    M.Aai35.po7 -> M.Aai35.x0i5
    M.Aai35.x1o5 -> M.Aai35.pi9[0]
    M.Aai35.x0o14 -> M.Aai35.x0i32[0]
    M.Aai35.x0o17[0] -> M.Aai35.pi5
    M.Aai35.x0o19[0] -> M.Aai35.x0i26
    M.Aai35.x1o2 -> M.Aai35.pi11
    M.Aai35.x0o33 -> M.Aai35.x0i26
    M.Aai35.x0o19 -> M.Aai35.x0i26
    M.Aai35.x1o8 -> M.Aai35.pi9[0]
    M.Aai35.x1o11 -> M.Aai35.x0i15
    M.Aai35.x1o2[2] -> M.Aai35.x0i6
    M.Aai35.x0o4 -> M.Aai35.x0i32[0]
    M.Aai35.x1o3[1] -> M.Aai35.x0i2[1]
    M.Aai35.x1o1[0] -> M.Aai35.x0i24[0]
    M.Aai35.x1o8 -> M.Aai35.pi5
  }
  connections G2 {
    M.Aai35.x0o22 -> M.Aai35.x3i1
    M.Aai35.x0o19[2] -> M.Aai35.x0i16[1]
    M.Aai35.x1o7 -> M.Aai35.x3i2[1]
    M.Aai35.po0 -> M.Aai35.pi9[0]
    M.Aai35.x1o1 -> M.Aai35.x0i5
    M.Aai35.x0o28 -> M.Aai35.x3i0
    M.Aai35.x0o1[1] -> M.Aai35.x3i0
    M.Aai35.po0 -> M.Aai35.pi9
    M.Aai35.x1o2[3] -> M.Aai35.x4i0[0]
    M.Aai35.x0o21 -> M.Aai35.x0i10
    M.Aai35.po1[0] -> M.Aai35.x0i26
    M.Aai35.x1o3 -> M.Aai35.x1i6
    M.Aai35.x0o33 -> M.Aai35.x0i26
    M.Aai35.x0o25 -> M.Aai35.x1i10[2]
    M.Aai35.x0o29 -> M.Aai35.x0i24
    M.Aai35.x0o9 -> M.Aai35.x0i24
    M.Aai35.x1o9 -> M.Aai35.x0i27[0]
    M.Aai35.x0o1 -> M.Aai35.x1i6[0]
  }
  connections G3 {
    M.Aai35.x1o3 -> M.Aai35.x0i2
  }
  connections G4 {
    M.Aai35.x0o21[4] -> M.Aai35.x0i18
    M.Aai35.x1o9 -> M.Aai35.x0i10
    M.Aai35.x1o8[5] -> M.Aai35.pi9[0]
  }
  connections G5 {

  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.Aai35.ch5
      M.Aai35.ch2
      M.Aai35.ch19
    }
  } omit {
    M.Aai35.ch22
    M.Aai35.ch24
    M.Aai35.ch3
    M.Aai35.ch17
    M.Aai35.ch13
    M.Aai35.ch15
    M.Aai35.ch29
    M.Aai35.ch1
    M.Aai35.ch25
    M.Aai35.ch26
    M.Aai35.ch7
    M.Aai35.ch11
    M.Aai35.ch33
    M.Aai35.ch18
    M.Aai35.ch23
    M.Aai35.ch31
    M.Aai35.ch30
    M.Aai35.ch27
    M.Aai35.ch6
    M.Aai35.ch21
    M.Aai35.ch20
    M.Aai35.ch8
    M.Aai35.ch12
    M.Aai35.ch9
    M.Aai35.ch16
    M.Aai35.ch32
    M.Aai35.ch4
    M.Aai35.ch14
    M.Aai35.ch10
    M.Aai35.ch0
    M.Aai35.ch28
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      M.Aai35.ch20
      M.Aai35.ch13
    }
    packet Pk1 group 3 {
      M.Aai35.ch16
      M.Aai35.ch6
    }
    packet Pk2 group 0 {
      M.Aai35.ch9
      M.Aai35.ch2
    }
    packet Pk3 id 6 group 1 {
      M.Aai35.ch27
      M.Aai35.ch12
    }
    packet Pk4 group 0 {
      M.Aai35.ch33
      M.Aai35.ch15
    }
    packet Pk5 id 10 group 0 {
      M.Aai35.ch29
      M.Aai35.ch25
    }
    packet Pk6 id 12 group 2 {
      M.Aai35.ch30
    }
    packet Pk7 group 3 {
      M.Aai35.ch19
    }
    packet Pk8 group 2 {
      M.Aai35.ch17
    }
  } omit {
    M.Aai35.ch1
    M.Aai35.ch24
    M.Aai35.ch22
    M.Aai35.ch28
    M.Aai35.ch14
    M.Aai35.ch8
    M.Aai35.ch5
    M.Aai35.ch10
    M.Aai35.ch4
    M.Aai35.ch3
    M.Aai35.ch26
    M.Aai35.ch23
    M.Aai35.ch31
    M.Aai35.ch18
    M.Aai35.ch7
    M.Aai35.ch21
    M.Aai35.ch32
    M.Aai35.ch0
    M.Aai35.ch11
  }
}
}
