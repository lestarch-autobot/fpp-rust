dictionary struct S1 { f1: F64, f3: F64, f0: I64, f2: F64 }
module M {
module N {
dictionary struct S3 { f3: F32, f0: U8, f2: I32, f1: I32 }
}
}
dictionary type T4 = M.N.S3
module M {
port P10(ref a0: S6, ref a1: M.N.S3)
}
module M {
module N {
port P12(a0: U64)
}
}
module M {
port P13()
}
state machine SM14 {
  action a0
  action a1
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  initial enter S0
  choice C0 { if g0 do { a0 } enter C1 else enter C3 }
  choice C1 { if g0 do { a0 } enter C2 else enter S22 }
  choice C2 { if g0 enter C3 else do { a1, a0 } enter C3 }
  choice C3 { if g0 do { a1, a0 } enter C4 else enter S21 }
  choice C4 { if g0 do { a0, a0 } enter C5 else enter S2 }
  choice C5 { if g0 enter S0 else enter S19 }
  state S0 { on s0 enter S1 }
  state S1 { on s3 enter S2
    on s0 do { a0, a0 } enter S31
    on s1 if g0 enter S2
    on s2 enter S1 }
  state S2 { on s3 enter S3
    on s0 do { a0 }
    on s2 if g0 enter C2 }
  state S3 { on s1 enter S4
    on s2 enter S32
    on s3 if g0 do { a1, a0 } enter S26
    on s0 do { a1 } enter S10 }
  state S4 { on s3 do { a1, a0 } enter S5 }
  state S5 { on s0 do { a1 } enter S6
    on s3 do { a0 } enter S14
    on s1 if g0 enter S30 }
  state S6 { on s2 do { a0, a0 } enter S7 }
  state S7 { on s0 enter S8 }
  state S8 { on s1 do { a0, a0 } enter S9
    on s2 enter S15
    on s0 enter S4 }
  state S9 { on s3 enter S10 }
  state S10 { on s2 enter S11 }
  state S11 { on s1 do { a0, a1 } enter S12 }
  state S12 { on s1 enter S13
    on s0 if g0 enter C5
    on s2 do { a1, a1 } enter S24
    on s3 if g0 enter S1 }
  state S13 { on s1 enter S14
    on s3 do { a0 } }
  state S14 { on s0 enter S15
    initial enter Sub14
    state Sub14 }
  state S15 { on s2 do { a0, a1 } enter S16 }
  state S16 { on s2 enter S17
    on s1 if g0 enter S4 }
  state S17 { on s1 enter S18 }
  state S18 { on s0 enter S19 }
  state S19 { on s1 do { a0, a0 } enter S20
    initial enter Sub19
    state Sub19 }
  state S20 { on s3 do { a1 } enter S21
    on s0 enter S22 }
  state S21 { on s3 enter S22
    on s1 enter C5 }
  state S22 { on s0 enter S23
    on s1 do { a1 }
    on s3 enter S33 }
  state S23 { on s1 enter S24
    on s2 do { a1, a1 } enter S12
    on s0 do { a1, a1 } enter C2 }
  state S24 { on s1 do { a0 } enter S25
    on s3 if g0 enter C5 }
  state S25 { on s3 enter S26
    on s2 if g0 enter C2
    on s0 if g0 enter S24
    initial enter Sub25
    state Sub25 }
  state S26 { on s2 do { a0, a0 } enter S27
    on s0 enter S12
    on s3 enter S27
    on s1 enter C5 }
  state S27 { on s1 enter S28
    on s2 do { a1, a0 } enter S10
    on s3 do { a0 }
    initial enter Sub27
    state Sub27 }
  state S28 { on s3 enter S29 }
  state S29 { on s2 enter S30
    on s0 do { a1 }
    on s1 if g0 enter S1 }
  state S30 { on s3 enter S31
    on s0 enter S13 }
  state S31 { on s3 do { a0 } enter S32
    on s2 if g0 do { a1 } enter C2
    on s1 enter C1
    on s0 enter S20 }
  state S32 { on s3 do { a1, a0 } enter S33
    on s2 enter C2
    on s0 if g0 enter S30
    on s1 enter C5 }
  state S33 { on s1 enter C0
    on s2 enter C5 }
}
module M {
interface BBIf17 {
  output port x2o0: [2] M.P13
  output port x2o1: [3] M.N.P12
  output port x2o2: [6] K.P9
  output port x2o3: [2] M.P10
  output port x2o4: [2] M.P10
  output port x2o5: [1] M.N.P12
  sync input port x2i6: [3] M.P13
  guarded input port x2i7: [2] M.N.P12
  sync input port x2i8: [3] M.P13
  sync input port x2i9: [1] M.P10
  output port x2o10: M.N.P12
  sync input port x2i11: M.N.P12
  output port x2o12: P11
  output port x2o13: [3] M.P10
  output port x2o14: M.P13
  guarded input port x2i15: [3] P11
  output port x2o16: K.P9
  output port x2o17: [3] K.P9
  sync input port x2i18: [3] M.P10
  output port x2o19: [6] M.P13
  output port x2o20: [6] M.P10
  sync input port x2i21: [6] M.P13
  output port x2o22: [6] M.P10
  sync input port x2i23: [3] M.P10
  guarded input port x2i24: [1] M.N.P12
  output port x2o25: K.P9
  output port x2o26: [3] M.P10
  guarded input port x2i27: M.P10
  output port x2o28: [1] M.P10
  output port x2o29: M.P10
  output port x2o30: M.N.P12
  output port x2o31: [6] P11
  sync input port x2i32: [2] M.N.P12
  guarded input port x2i33: [6] M.P13
}
}
module M {
module N {
interface If18 {
  output port x3o0: [6] M.N.P12
  sync input port x3i1: [2] P11
  output port x3o2: [2] M.P13
  guarded input port x3i3: [3] M.P13
  output port x3o4: [3] K.P9
  output port x3o5: [2] P11
  output port x3o6: [3] M.N.P12
  output port x3o7: K.P9
  guarded input port x3i8: [2] M.P10
  output port x3o9: [6] M.N.P12
  guarded input port x3i10: [2] M.P13
  output port x3o11: M.N.P12
  output port x3o12: [2] M.P10
  output port x3o13: M.P10
  guarded input port x3i14: [2] M.N.P12
  guarded input port x3i15: [2] K.P9
  guarded input port x3i16: M.P13
  output port x3o17: M.P13
  guarded input port x3i18: [6] M.P10
  sync input port x3i19: [2] M.P10
  output port x3o20: M.N.P12
  sync input port x3i21: [1] P11
  output port x3o22: P11
  guarded input port x3i23: [6] M.P13
  output port x3o24: [3] M.N.P12
  output port x3o25: [3] P11
  guarded input port x3i26: [6] M.P13
  guarded input port x3i27: [3] M.P10
  guarded input port x3i28: P11
  output port x3o29: [6] M.P10
  guarded input port x3i30: [6] M.P13
  output port x3o31: [2] K.P9
  output port x3o32: P11
  output port x3o33: [6] M.P13
  import M.If16
}
}
}
passive component C22 {
  command recv port cmdIn
  param get port prmGetOut
  text event port textEventOut
  param set port prmSetOut
  event port eventOut
  product get port productGetOut
  product request port productRequestOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  time get port timeGetOut
  command reg port cmdRegOut
  product send port productSendOut
  telemetry port tlmOut
  sync input port pi0: [6] P11
  sync input port pi1: M.N.P12
  guarded input port pi2: [2] M.N.P12
  sync input port pi3: [2] M.P13
  guarded input port pi4: M.N.P12
  output port po5: [6] M.P10
  guarded input port pi6: [2] M.P13
  sync input port pi7: [2] M.P13
  output port po8: [2] M.P13
  guarded input port pi9: [2] M.N.P12
  sync input port pi10: [3] M.P10
  sync input port pi11: [1] M.P10
  output port po12: P11
  guarded input port pi13: [6] M.N.P12
  sync input port pi14: [6] K.P9
  output port po15: [3] P11
  guarded input port pi16: [2] K.P9
  guarded input port pi17: [1] M.N.P12
  output port po18: [3] M.N.P12
  guarded input port pi19: P11
  output port po20: M.P13
  output port po21: [3] M.P10
  sync input port pi22: M.N.P12
  sync input port pi23: M.N.P12
  output port po24: M.N.P12
  output port po25: M.N.P12
  output port po26: M.P13
  sync input port pi27: P11
  output port po28: [6] K.P9
  guarded input port pi29: M.P13
  output port po30: [2] K.P9
  output port po31: [2] M.N.P12
  output port po32: [3] K.P9
  output port po33: [6] M.N.P12
  telemetry ch0: F64 id 0x0
  telemetry ch1: I64 id 0x3 update on change
  telemetry ch2: U16 update on change
  telemetry ch3: bool update on change
  telemetry ch4: S1 id 0xC
  telemetry ch5: S6 id 0xF update on change
  telemetry ch6: S6 id 0x12 update on change
  telemetry ch7: I16
  telemetry ch8: S1 id 0x18 update on change
  telemetry ch9: I64 id 0x1B update on change
  telemetry ch10: U32 id 0x1E update on change
  telemetry ch11: S6 update on change
  telemetry ch12: U8
  telemetry ch13: M.N.S3 id 0x27
  telemetry ch14: U16
  telemetry ch15: I64
  telemetry ch16: U16
  telemetry ch17: U32 update on change
  telemetry ch18: U32 id 0x36 update on change
  telemetry ch19: U64 id 0x39
  telemetry ch20: U64 id 0x3C update on change
  telemetry ch21: S6
  telemetry ch22: F64 id 0x42
  telemetry ch23: U16 id 0x45
  telemetry ch24: U64 id 0x48 update on change
  telemetry ch25: I8 id 0x4B
  telemetry ch26: I8
  telemetry ch27: M.N.S3 update on change
  telemetry ch28: T4 id 0x54
  telemetry ch29: F32 id 0x57
  telemetry ch30: M.N.S3
  telemetry ch31: M.N.S3
  telemetry ch32: F64
  telemetry ch33: S6 id 0x63 update on change
  event ev0(a0: string size 36, a1: bool) severity activity high id 0x0 format "e {} {}"
  event ev1(a0: bool) severity warning low id 0x3 format "e {}"
  event ev2() severity warning low id 0x6 format "e"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4(a0: U16, a1: F32) severity activity high format "e {} {}"
  event ev5() severity diagnostic format "e"
  event ev6() severity warning low format "e"
  event ev7(a0: S6) severity activity high format "e {}"
  event ev8() severity activity high id 0x18 format "e"
  event ev9(a0: U16) severity warning low id 0x1B format "e {}"
  event ev10(a0: F64) severity diagnostic format "e {}"
  event ev11(a0: T4, a1: S6) severity warning low id 0x21 format "e {} {}"
  event ev12() severity activity high format "e"
  event ev13() severity warning low id 0x27 format "e"
  event ev14() severity warning low format "e"
  event ev15(a0: U32, a1: F32) severity activity high id 0x2D format "e {} {}"
  event ev16(a0: S6, a1: U16) severity diagnostic id 0x30 format "e {} {}"
  event ev17(a0: M.N.S3) severity activity high format "e {}"
  event ev18(a0: I16, a1: S6) severity diagnostic id 0x36 format "e {} {}"
  event ev19(a0: S1) severity warning low id 0x39 format "e {}"
  event ev20(a0: I32, a1: M.N.S3) severity diagnostic format "e {} {}"
  event ev21(a0: U64, a1: bool) severity diagnostic id 0x3F format "e {} {}"
  event ev22(a0: M.N.S3) severity diagnostic format "e {}"
  event ev23(a0: S1) severity diagnostic format "e {}"
  event ev24(a0: T4) severity diagnostic format "e {}"
  event ev25() severity activity high format "e"
  event ev26(a0: S6) severity activity high id 0x4E format "e {}"
  event ev27() severity diagnostic id 0x51 format "e"
  event ev28(a0: F32) severity warning low format "e {}"
  event ev29(a0: I8) severity diagnostic format "e {}"
  event ev30() severity activity high format "e"
  event ev31() severity diagnostic format "e"
  event ev32(a0: I32, a1: S1) severity diagnostic id 0x60 format "e {} {}"
  event ev33(a0: M.N.S3) severity activity high format "e {}"
  sync command cmd0(a0: S6)
  guarded command cmd1()
  sync command cmd2(a0: F32)
  guarded command cmd3(a0: string size 17, a1: U64)
  sync command cmd4(a0: S6)
  guarded command cmd5()
  sync command cmd6()
  guarded command cmd7()
  sync command cmd8()
  sync command cmd9(a0: I8, a1: string)
  sync command cmd10(a0: S6, a1: bool)
  guarded command cmd11()
  guarded command cmd12(a0: M.N.S3, a1: T4)
  sync command cmd13(a0: U64, a1: T4)
  sync command cmd14(a0: T4, a1: S1)
  sync command cmd15(a0: M.N.S3, a1: S6)
  sync command cmd16(a0: S1)
  guarded command cmd17(a0: I16)
  sync command cmd18()
  guarded command cmd19()
  sync command cmd20()
  guarded command cmd21()
  sync command cmd22()
  sync command cmd23()
  sync command cmd24()
  sync command cmd25(a0: M.N.S3)
  sync command cmd26(a0: S6, a1: S6)
  guarded command cmd27()
  sync command cmd28(a0: S6)
  sync command cmd29(a0: S6)
  guarded command cmd30(a0: S6)
  guarded command cmd31(a0: I64, a1: I8)
  sync command cmd32(a0: I32)
  sync command cmd33(a0: S6, a1: U64)
  param prm0: I64 default 1
  param prm1: I64 default 1
  param prm2: I8 default 1
  param prm3: I64 default 1 id 0x9
  param prm4: F64 default 1
  param prm5: U32 default 1 id 0xF
  param prm6: I32 default 1 id 0x12
  param prm7: I64 default 1 id 0x15
  param prm8: U8 default 1 id 0x18
  param prm9: U64 default 1 id 0x1B
  param prm10: F32 default 1 id 0x1E
  param prm11: U8 default 1 id 0x21
  param prm12: F64 default 1
  param prm13: I32 default 1
  param prm14: I32 default 1 id 0x2A
  param prm15: I16 default 1 id 0x2D
  param prm16: F32 default 1
  product record rec0: string size 31 array
  product record rec1: S6 array id 0x3
  product record rec2: S6
  product record rec3: S1 id 0x9
  product record rec4: S1 id 0xC
  product record rec5: S1
  product container cont0
  product container cont1
  product container cont2
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7
  product container cont8 id 0x18
  product container cont9
  product container cont10
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15
  product container cont16 id 0x30
  product container cont17
  product container cont18
  product container cont19 id 0x39
  product container cont20
  product container cont21
  product container cont22
  product container cont23
  product container cont24 id 0x48
  product container cont25 id 0x4B
  product container cont26
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29
  product container cont30
  product container cont31 id 0x5D
  product container cont32
  product container cont33
}
module M {
module N {
queued component C24 {
  event port eventOut
  product send port productSendOut
  param set port prmSetOut
  command recv port cmdIn
  command reg port cmdRegOut
  sync product recv port productRecvIn
  product get port productGetOut
  command resp port cmdResponseOut
  time get port timeGetOut
  product request port productRequestOut
  text event port textEventOut
  param get port prmGetOut
  telemetry port tlmOut
  product container cont32
  async command cmd12(a0: U8)
  event ev3(a0: U8) severity diagnostic format "e {}"
  product container cont8
  telemetry ch9: F32
  param prm12: F64 default 1
  sync command cmd4(a0: U32, a1: I8)
  product record rec4: U16
  telemetry ch26: U16
  product container cont9
  guarded command cmd9(a0: M.N.S3)
  param prm33: U32 default 1
  event ev4() severity diagnostic format "e"
  product record rec12: S1
  telemetry ch28: F32
  param prm4: F32 default 1
  param prm9: I64 default 1
  product record rec22: M.N.S3
  telemetry ch3: U8 update on change
  param prm10: F64 default 1
  product container cont21
  product container cont19
  async command cmd13(a0: F64)
  product container cont12
  product container cont29
  param prm1: U16 default 1
  sync command cmd8(a0: M.N.S3)
  sync command cmd5()
  telemetry ch4: I16
  telemetry ch31: I64 update on change
  product container cont33
  output port po3: M.P13
  event ev15(a0: I16) severity warning low format "e {}"
  telemetry ch7: T4 update on change
  telemetry ch22: U32 update on change
  product record rec5: S6
  product record rec8: S6
  param prm3: I8 default 1
  event ev8(a0: S6) severity warning low format "e {}"
  param prm23: I8 default 1
  param prm5: U64 default 1
  async command cmd11(a0: S6)
  product container cont26
  product record rec26: F64
  product container cont2
  guarded command cmd10(a0: F32)
  product record rec15: T4
  param prm18: I16 default 1
  event ev11() severity diagnostic format "e"
  telemetry ch2: string
  param prm31: U16 default 1
  product container cont24
  product record rec16: S6
  product container cont18
  param prm26: I64 default 1
  product container cont3
  telemetry ch21: U64 update on change
  param prm24: I32 default 1
  product container cont11
  telemetry ch8: T4
  param prm16: U8 default 1
  product record rec28: S1
  product record rec27: U16
  telemetry ch13: I8 update on change
  product record rec21: I32 array
  guarded input port pi5: [6] K.P9
  param prm30: F64 default 1
  telemetry ch14: I16 update on change
  event ev16() severity diagnostic format "e"
  state machine instance smi4: SM14
  sync input port pi4: [6] M.P13
  product record rec9: F32 array
  product container cont28
  param prm21: I32 default 1
  param prm28: I8 default 1
  param prm13: U64 default 1
  state machine instance smi1: SM14
  telemetry ch1: U16
  telemetry ch16: F64
  async command cmd15(a0: U64, a1: I8)
  telemetry ch30: S1 update on change
  product record rec6: T4
  internal port ip0()
  param prm14: F64 default 1
  product record rec19: I32
  product record rec0: S1
  product record rec24: I16
  product record rec25: U16
  product container cont30
  product container cont4
  event ev6() severity diagnostic format "e"
  product container cont5
  telemetry ch24: S6
  param prm32: F64 default 1
  telemetry ch32: S1 update on change
  param prm8: I32 default 1
  product record rec18: M.N.S3
  event ev14(a0: F64, a1: T4) severity diagnostic format "e {} {}"
  event ev9() severity activity high format "e"
  output port po2: [2] K.P9
  product record rec2: S6
  product container cont1
  state machine instance smi0: SM14
  param prm15: F64 default 1
  product container cont25
  event ev13(a0: U16) severity diagnostic format "e {}"
  event ev0(a0: I32, a1: U8) severity diagnostic format "e {} {}"
  async command cmd0(a0: I64, a1: I64)
  product container cont17
  param prm25: F32 default 1
  param prm11: F64 default 1
  state machine instance smi3: SM14
  product record rec11: U16 array
  guarded command cmd6(a0: U16, a1: M.N.S3)
  param prm19: F64 default 1
  async input port pi1: P11
  param prm20: U8 default 1
  product record rec10: U8 array
  guarded input port pi0: [3] K.P9
  product record rec20: I64 array
  product container cont27
  telemetry ch27: S1
  product container cont15
  product record rec13: F64
  product container cont13
  product record rec30: F32
  product record rec29: U64
  product record rec31: I32
  product container cont6
  param prm27: I64 default 1
  telemetry ch29: U64
  telemetry ch23: I64 update on change
  async command cmd1()
  telemetry ch12: M.N.S3 update on change
  telemetry ch33: U64 update on change
  product record rec17: T4 array
  product record rec32: S6
  param prm29: U8 default 1
  event ev5(a0: M.N.S3) severity activity high format "e {}"
  product container cont16
  sync command cmd16(a0: T4, a1: S1)
  async command cmd7()
  product record rec3: T4
  param prm7: I64 default 1
  telemetry ch0: S6 update on change
  event ev10(a0: S1, a1: I16) severity warning low format "e {} {}"
  param prm22: U32 default 1
  guarded command cmd3(a0: string size 6, a1: S6)
  telemetry ch5: S1
  telemetry ch20: S6 update on change
  async command cmd2()
  product container cont22
  product container cont20
  product container cont14
  product container cont31
  telemetry ch25: F32 update on change
  product record rec14: M.N.S3
  telemetry ch11: S6
  param prm2: I64 default 1
  param prm17: U8 default 1
  product record rec1: M.N.S3
  telemetry ch6: U16 update on change
  telemetry ch18: F64 update on change
  telemetry ch15: F64 update on change
  event ev2(a0: I64) severity warning low format "e {}"
  telemetry ch10: I16 update on change
  telemetry ch17: I16
  product record rec7: U8 array
  product container cont0
  event ev7() severity warning low format "e"
  param prm0: F64 default 1
  guarded command cmd14(a0: S1)
  product container cont10
  event ev12() severity diagnostic format "e"
  state machine instance smi2: SM14
  import M.BBIf17
  product container cont7
  telemetry ch19: I8 update on change
  product record rec23: T4
  event ev1() severity diagnostic format "e"
  product container cont23
  param prm6: I16 default 1
}
}
}
module K {
active component C25 {
  product send port productSendOut
  product request port productRequestOut
  text event port textEventOut
  param get port prmGetOut
  telemetry port tlmOut
  time get port timeGetOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  command recv port cmdIn
  param set port prmSetOut
  command reg port cmdRegOut
  event port eventOut
  product get port productGetOut
  output port po0: M.P10
  output port po1: M.P13
  output port po2: [6] M.P13
  sync input port pi3: M.P13
  output port po4: M.P13
  output port po5: [6] M.N.P12
  import M.If16
  async command NOP
  telemetry ch0: S6 id 0x0 update on change
  telemetry ch1: S1 update on change
  telemetry ch2: T4
  telemetry ch3: S6
  telemetry ch4: I64
  telemetry ch5: S1 update on change
  telemetry ch6: S6 id 0x12
  telemetry ch7: I64 id 0x15
  telemetry ch8: F64
  telemetry ch9: T4 id 0x1B update on change
  telemetry ch10: S6 update on change
  telemetry ch11: string size 35 id 0x21
  telemetry ch12: M.N.S3 id 0x24 update on change
  telemetry ch13: U64 update on change
  telemetry ch14: string id 0x2A
  telemetry ch15: T4 update on change
  telemetry ch16: U16 update on change
  telemetry ch17: I16 id 0x33
  telemetry ch18: U64 update on change
  telemetry ch19: F64
  telemetry ch20: S6 id 0x3C
  telemetry ch21: U8 id 0x3F update on change
  telemetry ch22: M.N.S3 id 0x42 update on change
  telemetry ch23: F32
  telemetry ch24: T4 update on change
  telemetry ch25: I32
  telemetry ch26: U64 update on change
  telemetry ch27: S1 id 0x51
  telemetry ch28: I16 id 0x54 update on change
  telemetry ch29: S6 id 0x57
  telemetry ch30: S1
  telemetry ch31: S6 id 0x5D update on change
  telemetry ch32: S1 id 0x60
  telemetry ch33: U16 update on change
  event ev0() severity activity high id 0x0 format "e"
  event ev1(a0: I8, a1: U32) severity warning low format "e {} {}"
  event ev2(a0: T4, a1: S1) severity warning low id 0x6 format "e {} {}"
  event ev3(a0: bool) severity diagnostic id 0x9 format "e {}"
  event ev4(a0: S6, a1: U32) severity activity high format "e {} {}"
  event ev5(a0: U16) severity warning low format "e {}"
  event ev6(a0: M.N.S3) severity diagnostic format "e {}"
  event ev7() severity diagnostic id 0x15 format "e"
  event ev8() severity warning low format "e"
  event ev9() severity warning low id 0x1B format "e"
  event ev10() severity warning low format "e"
  event ev11() severity warning low format "e"
  event ev12(a0: I64, a1: M.N.S3) severity diagnostic format "e {} {}"
  event ev13(a0: U64, a1: U16) severity diagnostic format "e {} {}"
  event ev14(a0: I16) severity warning low format "e {}"
  event ev15() severity warning low format "e"
  event ev16(a0: I64) severity activity high format "e {}"
  event ev17(a0: M.N.S3) severity activity high id 0x33 format "e {}"
  event ev18(a0: T4, a1: S1) severity activity high format "e {} {}"
  event ev19(a0: I32, a1: S6) severity activity high id 0x39 format "e {} {}"
  event ev20(a0: T4, a1: S1) severity diagnostic format "e {} {}"
  event ev21(a0: F32) severity activity high format "e {}"
  event ev22() severity warning low format "e"
  event ev23(a0: I8, a1: M.N.S3) severity warning low id 0x45 format "e {} {}"
  event ev24(a0: F64) severity warning low id 0x48 format "e {}"
  event ev25(a0: U16, a1: S1) severity diagnostic format "e {} {}"
  event ev26() severity diagnostic id 0x4E format "e"
  event ev27(a0: F64, a1: M.N.S3) severity diagnostic id 0x51 format "e {} {}"
  event ev28(a0: S1) severity diagnostic id 0x54 format "e {}"
  event ev29() severity warning low id 0x57 format "e"
  event ev30() severity activity high format "e"
  event ev31() severity warning low format "e"
  event ev32() severity diagnostic id 0x60 format "e"
  event ev33() severity activity high id 0x63 format "e"
  sync command cmd0()
  async command cmd1()
  async command cmd2()
  sync command cmd3(a0: S6, a1: S6)
  guarded command cmd4()
  async command cmd5(a0: I16, a1: M.N.S3)
  guarded command cmd6(a0: I16)
  guarded command cmd7(a0: S1)
  async command cmd8(a0: T4)
  param prm0: U16 default 1
  param prm1: I32 default 1 id 0x3
  param prm2: I8 default 1 id 0x6
  param prm3: I16 default 1 id 0x9
  param prm4: U64 default 1
  param prm5: U8 default 1 id 0xF
  param prm6: F32 default 1
  param prm7: I8 default 1 id 0x15
  param prm8: I64 default 1
  param prm9: F32 default 1 id 0x1B
  param prm10: U64 default 1
  param prm11: F32 default 1 id 0x21
  param prm12: I64 default 1 id 0x24
  param prm13: I8 default 1
  param prm14: F64 default 1 id 0x2A
  param prm15: F64 default 1
  param prm16: I32 default 1 id 0x30
  param prm17: U64 default 1 id 0x33
  param prm18: I64 default 1 id 0x36
  param prm19: I32 default 1
  param prm20: U64 default 1 id 0x3C
  param prm21: U64 default 1
  param prm22: I8 default 1 id 0x42
  param prm23: I32 default 1
  param prm24: U8 default 1 id 0x48
  param prm25: I8 default 1 id 0x4B
  param prm26: U32 default 1 id 0x4E
  param prm27: I8 default 1
  param prm28: F32 default 1
  param prm29: F32 default 1 id 0x57
  param prm30: U32 default 1
  param prm31: U8 default 1 id 0x5D
  param prm32: U64 default 1
  product record rec0: M.N.S3 array id 0x0
  product record rec1: I32 id 0x3
  product record rec2: S6 id 0x6
  product record rec3: S1
  product record rec4: M.N.S3
  product record rec5: S6 id 0xF
  product record rec6: I16
  product record rec7: M.N.S3 array id 0x15
  product record rec8: I64 array id 0x18
  product record rec9: I16 array id 0x1B
  product record rec10: M.N.S3
  product record rec11: U16 array id 0x21
  product record rec12: M.N.S3 id 0x24
  product record rec13: S6
  product record rec14: S1 id 0x2A
  product record rec15: M.N.S3 id 0x2D
  product record rec16: M.N.S3
  product record rec17: M.N.S3 id 0x33
  product record rec18: F64 array id 0x36
  product record rec19: S1 id 0x39
  product record rec20: S6 id 0x3C
  product record rec21: U32
  product record rec22: F64 array id 0x42
  product record rec23: F64 array id 0x45
  product record rec24: T4 id 0x48
  product record rec25: I16
  product record rec26: T4 array
  product record rec27: U16 id 0x51
  product record rec28: S6
  product record rec29: S1
  product record rec30: U64 id 0x5A
  product record rec31: bool array id 0x5D
  product record rec32: I16 array
  product record rec33: S6 id 0x63
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  product container cont9 id 0x1B
  product container cont10
  product container cont11
  product container cont12
  product container cont13 id 0x27
  product container cont14
  product container cont15
  product container cont16 id 0x30
  product container cont17
  product container cont18 id 0x36
  product container cont19
  product container cont20
  product container cont21
  product container cont22 id 0x42
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25
  product container cont26
  product container cont27
  product container cont28
  product container cont29 id 0x57
  product container cont30
  product container cont31
  product container cont32
  product container cont33 id 0x63
  internal port ip0(a0: S1, a1: bool)
  match po1 with x1i6
  match po2 with x1i25
  match po5 with x1i5
  match x1o0 with x1i22
  match x1o1 with x1i15
  match x1o8 with x1i6
  match x1o17 with x1i25
  match x1o18 with x1i31
  match x1o20 with x1i6
  match x1o28 with x1i6
  match x1o30 with pi3
  match x1o33 with x1i6
}
}
module K {
instance i27: M.C23 base id 0x10000 queue size 10
}
module K {
instance i28: M.C26 base id 0x20000 queue size 10 stack size 1024 priority 5
}
