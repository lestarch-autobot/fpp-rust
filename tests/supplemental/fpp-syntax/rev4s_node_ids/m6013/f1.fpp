dictionary constant c3 = "x"
dictionary enum E4: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
module M {
dictionary struct S6 { f3: I64, f2: [1] M.S1, f0: U64, f1: I16 }
}
module M {
port P9(a0: M.BBA7)
}
module M {
port P10(a0: U8, a1: I8, a2: M.S6)
}
module M {
port P12(a0: E4, a1: M.S1, a2: I8)
}
module M {
module N {
state machine SM13 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  initial do { a0, a1 } enter S0
  choice C0 { if g1 enter C1 else enter S20 }
  choice C1 { if g1 enter C2 else enter C3 }
  choice C2 { if g1 enter C3 else do { a0, a0 } enter C3 }
  choice C3 { if g0 do { a0, a0 } enter C4 else enter C6 }
  choice C4 { if g0 enter C5 else enter S24 }
  choice C5 { if g0 enter C6 else enter C7 }
  choice C6 { if g1 enter C7 else enter C8 }
  choice C7 { if g0 enter C8 else enter C8 }
  choice C8 { if g1 do { a1, a1 } enter S0 else enter S14 }
  state S0 { on s0 do { a0 } enter S1 }
  state S1 { on s0 do { a0, a0 } enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 do { a0, a1 } enter S4 }
  state S4 { on s0 enter S5 }
  state S5 { on s0 enter S6 }
  state S6 { on s0 enter S7 }
  state S7 { on s0 enter S8 }
  state S8 { on s0 enter S9 }
  state S9 { on s0 enter S10 }
  state S10 { on s0 do { a1 } enter S11 }
  state S11 { on s0 do { a0, a1 } enter S12 }
  state S12 { on s0 do { a0 } enter S13 }
  state S13 { on s0 enter S14 }
  state S14 { on s0 do { a0, a1 } enter S15 }
  state S15 { on s0 do { a1 } enter S16 }
  state S16 { on s0 enter S17
    initial enter Sub16
    state Sub16 }
  state S17 { on s0 enter S18
    initial enter Sub17
    state Sub17 }
  state S18 { on s0 enter S19 }
  state S19 { on s0 do { a1, a0 } enter S20
    initial enter Sub19
    state Sub19 }
  state S20 { on s0 do { a1, a0 } enter S21 }
  state S21 { on s0 do { a1 } enter S22 }
  state S22 { on s0 enter S23
    initial enter Sub22
    state Sub22 }
  state S23 { on s0 enter S24 }
  state S24 { on s0 enter S25
    initial enter Sub24
    state Sub24 }
  state S25 { on s0 do { a0 } enter S26 }
  state S26 { on s0 enter S27
    initial enter Sub26
    state Sub26 }
  state S27 { on s0 enter S28 }
  state S28 { on s0 enter S29 }
  state S29 { on s0 enter S30 }
  state S30 { on s0 enter S31 }
  state S31 { on s0 enter S32 }
  state S32 { on s0 enter S33
    initial enter Sub32
    state Sub32 }
  state S33 { on s0 do { a0, a0 } enter C0 }
}
}
}
module M {
instance i22: M.C21 base id 0x10000 queue size 10
}
interface If15 {
  sync input port x1i0: [3] M.P11
  sync input port x1i1: M.P11
  sync input port x1i2: M.P12
  sync input port x1i3: [3] M.P11
  sync input port x1i4: M.P12
  guarded input port x1i5: [1] M.P10
  guarded input port x1i6: M.P12
  output port x1o7: M.P10
  guarded input port x1i8: [2] M.P12
  guarded input port x1i9: [2] M.P10
  guarded input port x1i10: M.P10
  guarded input port x1i11: [2] M.P11
  output port x1o12: [3] M.P10
  guarded input port x1i13: [3] M.P9
  output port x1o14: [3] M.P9
  output port x1o15: M.P10
  output port x1o16: [1] M.P11
  output port x1o17: [6] M.P11
  output port x1o18: [1] M.P12
  output port x1o19: [3] M.P12
  sync input port x1i20: [6] M.P12
  output port x1o21: [2] M.P12
  guarded input port x1i22: M.P9
  guarded input port x1i23: M.P12
  sync input port x1i24: [3] M.P10
  output port x1o25: [2] M.P10
  output port x1o26: [2] M.P12
  output port x1o27: M.P9
  output port x1o28: M.P9
  output port x1o29: [6] M.P12
  output port x1o30: M.P12
  output port x1o31: [6] M.P11
  sync input port x1i32: [6] M.P11
  sync input port x1i33: [6] M.P11
}
module M {
interface If16 {
  output port x2o0: M.P9
  sync input port x2i1: [2] M.P9
  sync input port x2i2: [2] M.P9
  guarded input port x2i3: [2] M.P11
  output port x2o4: [1] M.P11
}
}
module M {
interface If17 {
  output port x3o0: [6] M.P9
  sync input port x3i1: [3] M.P11
  output port x3o2: M.P12
}
}
module M {
interface If19 {
  guarded input port x5i0: M.P10
  output port x5o1: [1] M.P11
  output port x5o2: [1] M.P12
  guarded input port x5i3: [6] M.P12
  output port x5o4: M.P9
  guarded input port x5i5: [6] M.P9
  guarded input port x5i6: [1] M.P12
  sync input port x5i7: M.P11
  sync input port x5i8: [3] M.P11
  guarded input port x5i9: [2] M.P10
  output port x5o10: [1] M.P9
  guarded input port x5i11: [6] M.P10
  output port x5o12: [6] M.P11
  guarded input port x5i13: M.P10
  sync input port x5i14: [6] M.P9
  output port x5o15: M.P11
  output port x5o16: [3] M.P9
  guarded input port x5i17: [2] M.P11
  sync input port x5i18: [6] M.P9
  output port x5o19: M.P9
  sync input port x5i20: [6] M.P12
  output port x5o21: [2] M.P12
  output port x5o22: M.P11
  sync input port x5i23: [3] M.P9
  sync input port x5i24: [6] M.P11
  output port x5o25: [6] M.P12
  output port x5o26: M.P11
  output port x5o27: [6] M.P10
  sync input port x5i28: [3] M.P10
  output port x5o29: [1] M.P9
  guarded input port x5i30: [3] M.P9
  output port x5o31: M.P9
  output port x5o32: [3] M.P11
  output port x5o33: [6] M.P12
  import K.If14
}
}
module M {
queued component C20 {
  command resp port cmdResponseOut
  text event port textEventOut
  param get port prmGetOut
  product get port productGetOut
  command recv port cmdIn
  sync product recv port productRecvIn
  product send port productSendOut
  product request port productRequestOut
  param set port prmSetOut
  event port eventOut
  telemetry port tlmOut
  time get port timeGetOut
  command reg port cmdRegOut
  guarded input port pi0: [6] M.P10
  sync input port pi1: M.P12
  async input port pi2: [6] M.P12
  guarded input port pi3: M.P10
  output port po4: [2] M.P9
  output port po5: M.P11
  sync input port pi6: [2] M.P9
  guarded input port pi7: [2] M.P12
  output port po8: M.P9
  output port po9: [2] M.P12
  output port po10: [2] M.P9
  guarded input port pi11: [3] M.P12
  sync input port pi12: [2] M.P12
  output port po13: M.P9
  guarded input port pi14: [2] M.P9
  output port po15: [6] M.P12
  async input port pi16: M.P11
  async input port pi17: [6] M.P10
  guarded input port pi18: M.P10
  output port po19: [2] M.P9
  output port po20: [2] M.P12
  async input port pi21: [1] M.P11
  output port po22: M.P10
  output port po23: [3] M.P11
  output port po24: [6] M.P10
  guarded input port pi25: [1] M.P10
  guarded input port pi26: [1] M.P9
  output port po27: [2] M.P9
  output port po28: [3] M.P9
  output port po29: [6] M.P12
  sync input port pi30: [3] M.P12
  output port po31: [6] M.P11
  sync input port pi32: [6] M.P12
  output port po33: [6] M.P11
  telemetry ch0: M.S1
  event ev0() severity activity high format "e"
  event ev1(a0: M.S1) severity diagnostic format "e {}"
  event ev2(a0: M.S1, a1: M.BBA7) severity diagnostic format "e {} {}"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4() severity warning low id 0xC format "e"
  event ev5(a0: M.S1) severity warning low id 0xF format "e {}"
  event ev6(a0: M.BBA7, a1: I64) severity diagnostic id 0x12 format "e {} {}"
  event ev7(a0: M.S6) severity warning low id 0x15 format "e {}"
  event ev8(a0: I8) severity activity high id 0x18 format "e {}"
  event ev9(a0: M.BBA7) severity activity high id 0x1B format "e {}"
  event ev10(a0: E4, a1: I64) severity diagnostic id 0x1E format "e {} {}"
  event ev11(a0: I16) severity activity high format "e {}"
  event ev12(a0: string, a1: M.S6) severity activity high id 0x24 format "e {} {}"
  event ev13(a0: M.BBA7) severity activity high id 0x27 format "e {}"
  event ev14(a0: I64) severity warning low id 0x2A format "e {}"
  event ev15(a0: M.S6) severity activity high id 0x2D format "e {}"
  event ev16() severity warning low format "e"
  event ev17() severity warning low id 0x33 format "e"
  event ev18(a0: M.S6) severity diagnostic format "e {}"
  event ev19(a0: M.S6) severity warning low format "e {}"
  event ev20(a0: F32, a1: M.BBA7) severity warning low id 0x3C format "e {} {}"
  event ev21(a0: M.S1, a1: M.BBA7) severity activity high id 0x3F format "e {} {}"
  event ev22() severity warning low id 0x42 format "e"
  event ev23() severity diagnostic format "e"
  event ev24() severity warning low format "e"
  event ev25(a0: M.S6) severity warning low id 0x4B format "e {}"
  event ev26(a0: I32, a1: U64) severity activity high id 0x4E format "e {} {}"
  event ev27(a0: string size 2) severity activity high id 0x51 format "e {}"
  event ev28(a0: M.BBA7, a1: bool) severity activity high id 0x54 format "e {} {}"
  event ev29(a0: F32) severity warning low id 0x57 format "e {}"
  event ev30(a0: E4, a1: M.S1) severity activity high format "e {} {}"
  event ev31() severity warning low format "e"
  event ev32(a0: M.BBA7, a1: M.S6) severity diagnostic id 0x60 format "e {} {}"
  event ev33(a0: F32, a1: F64) severity diagnostic format "e {} {}"
  sync command cmd0()
  guarded command cmd1(a0: I32, a1: E4)
  guarded command cmd2(a0: M.S1, a1: U8)
  async command cmd3()
  async command cmd4()
  sync command cmd5(a0: M.S6)
  async command cmd6(a0: F64, a1: string)
  async command cmd7()
  guarded command cmd8()
  sync command cmd9()
  sync command cmd10()
  async command cmd11(a0: M.S1, a1: M.BBA7)
  guarded command cmd12(a0: F32)
  sync command cmd13(a0: M.S1, a1: U16)
  sync command cmd14(a0: I16, a1: string)
  guarded command cmd15(a0: E4, a1: F32)
  sync command cmd16(a0: E4, a1: I16)
  param prm0: U32 default 1
  param prm1: U8 default 1
  param prm2: I8 default 1
  param prm3: U64 default 1
  param prm4: U8 default 1
  param prm5: U16 default 1
  param prm6: F32 default 1 id 0x12
  param prm7: I16 default 1 id 0x15
  param prm8: F64 default 1
  param prm9: I16 default 1
  param prm10: U8 default 1
  param prm11: I8 default 1 id 0x21
  param prm12: U64 default 1 id 0x24
  param prm13: I16 default 1
  param prm14: F64 default 1 id 0x2A
  param prm15: I8 default 1
  param prm16: I8 default 1
  param prm17: U64 default 1 id 0x33
  param prm18: U32 default 1 id 0x36
  param prm19: I64 default 1 id 0x39
  param prm20: U16 default 1
  param prm21: U32 default 1 id 0x3F
  param prm22: I32 default 1 id 0x42
  param prm23: I64 default 1 id 0x45
  param prm24: F32 default 1 id 0x48
  param prm25: I64 default 1
  param prm26: F64 default 1 id 0x4E
  param prm27: U32 default 1
  param prm28: U16 default 1
  param prm29: I16 default 1
  param prm30: I8 default 1 id 0x5A
  param prm31: F64 default 1 id 0x5D
  param prm32: I8 default 1 id 0x60
  param prm33: I8 default 1
  product record rec0: M.BBA7 id 0x0
  product record rec1: I16 id 0x3
  product record rec2: U8
  product record rec3: M.S6
  product record rec4: M.S1 array
  product record rec5: I64 id 0xF
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
  product container cont9
  product container cont10
  product container cont11
  product container cont12
  product container cont13
  product container cont14
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17
  product container cont18 id 0x36
  product container cont19
  product container cont20
  product container cont21 id 0x3F
  product container cont22
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28
  product container cont29
  product container cont30 id 0x5A
  product container cont31
  product container cont32 id 0x60
  product container cont33 id 0x63
  internal port ip0(a0: M.S6, a1: F32)
  internal port ip1(a0: M.S1)
  internal port ip2(a0: M.S1, a1: M.S6)
  internal port ip3(a0: U8, a1: U64)
  internal port ip4(a0: U16, a1: M.S6)
}
}
module M {
instance i22: M.C21 base id 0x10000 queue size 10
}
module M {
instance Aai23: M.C20 base id 0x20000 queue size 10
}
module M {
instance i24: M.C20 base id 0x30000 queue size 10
}
module K {
deployment topology Top28 {
  import M.Top27
  instance M.i24
  instance M.BBi26
  instance M.i22
  connections G0 {
    M.i24.po20 -> M.i24.pi30
    M.i22.x1o26[0] -> M.BBi26.pi7
    M.i22.x1o16 -> M.i22.x1i1[0]
    M.i24.po8[0] -> M.i22.x2i1
    M.i24.po29[0] -> M.i22.x1i4
    M.i22.x1o29 -> M.i22.x1i2[0]
  }
  connections G1 {
    M.i24.po20[1] -> M.i22.x1i20[5]
    M.BBi26.po15[0] -> M.BBi26.pi11
    M.i22.x1o21[0] -> M.BBi26.pi30
    M.BBi26.po10[0] -> M.i24.pi6[0]
    M.i22.x1o21[1] -> M.BBi26.pi12[0]
    M.BBi26.po31 -> M.i22.x1i11[0]
    M.i24.po23 -> M.BBi26.pi21
    M.i24.po28 -> M.i24.pi14[0]
    M.i22.x1o14 -> M.i22.x2i2[1]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i22.ch13
    }
    packet Pk1 group 2 {
      M.N.i25.ch28
    }
    packet Pk2 id 4 group 2 {
      M.i22.ch8
    }
    packet Pk3 group 0 {
      M.N.i25.ch16
    }
    packet Pk4 group 1 {
      M.i22.ch5
    }
    packet Pk5 id 10 group 2 {
      M.N.i25.ch2
    }
    packet Pk6 group 2 {
      M.N.i25.ch25
    }
    packet Pk7 id 14 group 3 {
      M.i22.ch28
    }
    packet Pk8 group 3 {
      M.i22.ch3
    }
    packet Pk9 group 0 {
      M.N.i25.ch22
    }
    packet Pk10 group 3 {
      M.Aai23.ch0
    }
    packet Pk11 group 3 {
      M.N.i25.ch32
    }
    packet Pk12 id 24 group 0 {
      M.i22.ch9
    }
    packet Pk13 id 26 group 0 {
      M.N.i25.ch24
    }
    packet Pk14 id 28 group 3 {
      M.N.i25.ch7
    }
    packet Pk15 group 2 {
      M.N.i25.ch26
    }
    packet Pk16 group 1 {
      M.N.i25.ch27
    }
    packet Pk17 id 34 group 0 {
      M.i22.ch32
    }
    packet Pk18 group 0 {
      M.N.i25.ch10
    }
    packet Pk19 group 0 {
      M.i24.ch0
    }
    packet Pk20 group 2 {
      M.i22.ch19
    }
    packet Pk21 group 0 {
      M.i22.ch24
    }
    packet Pk22 group 3 {
      M.i22.ch32
    }
    packet Pk23 group 0 {
      
    }
    packet Pk24 group 3 {
      
    }
    packet Pk25 id 50 group 2 {
      
    }
    packet Pk26 id 52 group 2 {
      
    }
    packet Pk27 group 2 {
      
    }
    packet Pk28 id 56 group 1 {
      
    }
    packet Pk29 id 58 group 2 {
      
    }
    packet Pk30 id 60 group 3 {
      
    }
    packet Pk31 id 62 group 0 {
      
    }
    packet Pk32 group 3 {
      
    }
    packet Pk33 id 66 group 2 {
      
    }
  } omit {
    M.i22.ch6
    M.i22.ch30
    M.N.i25.ch11
    M.N.i25.ch17
    M.i22.ch17
    M.N.i25.ch8
    M.i22.ch2
    M.i22.ch15
    M.i22.ch12
    M.i22.ch16
    M.i22.ch1
    M.i22.ch20
    M.N.i25.ch13
    M.N.i25.ch12
    M.i22.ch11
    M.i22.ch10
    M.N.i25.ch21
    M.N.i25.ch0
    M.i22.ch26
    M.N.i25.ch30
    M.N.i25.ch31
    M.N.i25.ch9
    M.N.i25.ch20
    M.i22.ch18
    M.i22.ch25
    M.i22.ch14
    M.N.i25.ch18
    M.N.i25.ch19
    M.N.i25.ch3
    M.N.i25.ch4
    M.N.i25.ch6
    M.N.i25.ch5
    M.i22.ch21
    M.i22.ch31
    M.N.i25.ch14
    M.N.i25.ch23
    M.BBi26.ch0
    M.i22.ch27
    M.N.i25.ch1
    M.N.i25.ch15
    M.i22.ch4
    M.N.i25.ch29
    M.i22.ch29
    M.i22.ch22
    M.i22.ch0
    M.i22.ch23
    M.i22.ch7
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      M.i22.ch16
      M.N.i25.ch4
      M.N.i25.ch30
      M.i24.ch0
      M.N.i25.ch19
      M.N.i25.ch11
      M.i22.ch18
      M.i22.ch1
    }
    packet Pk1 group 2 {
      M.N.i25.ch15
      M.N.i25.ch22
      M.N.i25.ch2
      M.i22.ch19
      M.N.i25.ch13
      M.i22.ch31
      M.N.i25.ch5
      M.i22.ch3
    }
  } omit {
    M.Aai23.ch0
    M.i22.ch28
    M.N.i25.ch23
    M.N.i25.ch25
    M.N.i25.ch29
    M.N.i25.ch1
    M.i22.ch22
    M.N.i25.ch21
    M.i22.ch14
    M.i22.ch8
    M.i22.ch5
    M.N.i25.ch17
    M.N.i25.ch32
    M.BBi26.ch0
    M.i22.ch7
    M.N.i25.ch9
    M.i22.ch30
    M.N.i25.ch7
    M.N.i25.ch10
    M.N.i25.ch24
    M.N.i25.ch6
    M.N.i25.ch27
    M.N.i25.ch14
    M.i22.ch15
    M.N.i25.ch31
    M.i22.ch21
    M.i22.ch4
    M.N.i25.ch18
    M.i22.ch2
    M.N.i25.ch28
    M.i22.ch32
    M.N.i25.ch20
    M.i22.ch9
    M.i22.ch24
    M.N.i25.ch12
    M.i22.ch20
    M.i22.ch10
    M.i22.ch29
    M.i22.ch26
    M.i22.ch27
    M.i22.ch11
    M.N.i25.ch16
    M.N.i25.ch8
    M.i22.ch23
    M.N.i25.ch26
    M.i22.ch17
    M.i22.ch6
    M.N.i25.ch3
    M.i22.ch0
    M.i22.ch12
    M.i22.ch25
    M.i22.ch13
    M.N.i25.ch0
  }
}
}
