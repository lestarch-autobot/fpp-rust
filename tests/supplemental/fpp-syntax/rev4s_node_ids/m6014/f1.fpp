module M {
enum E2: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32 }
}
module M {
array BBA3 = [6] S1
}
module M {
module N {
port P4()
}
}
module K {
port P7(a0: M.E2, a1: string size 16)
}
module M {
state machine SM9 {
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
  initial enter S0
  state S0 { on s11 enter S1
    on s0 enter S29
    on s1 enter S26
    on s8 enter S13
    on s2 if g0 enter S6 }
  state S1 { on s7 enter S2 }
  state S2 { on s0 enter S3
    initial enter Sub2
    state Sub2 }
  state S3 { on s2 enter S4
    on s5 enter S11
    on s8 enter S13 }
  state S4 { on s6 enter S5
    on s9 enter S20
    on s1 if g0 enter S7 }
  state S5 { on s5 enter S6 }
  state S6 { on s3 enter S7 }
  state S7 { on s1 enter S8
    on s2 enter S21
    on s11 enter S1
    on s9 enter S16
    on s0 enter S27
    on s7 enter S21 }
  state S8 { on s10 enter S9
    on s4 enter S23
    on s8 if g0 enter S1 }
  state S9 { on s0 enter S10
    on s11 enter S13 }
  state S10 { on s1 enter S11
    on s8 enter S24
    on s3 if g0 enter S2
    on s6 if g0 enter S14 }
  state S11 { on s2 enter S12
    on s9 enter S23
    on s11 enter S6
    on s5 enter S30
    on s3 enter S32
    on s10 if g0 enter S13
    initial enter Sub11
    state Sub11 }
  state S12 { on s0 enter S13
    on s10 enter S10 }
  state S13 { on s10 enter S14
    on s2 if g0 enter S7
    on s8 enter S3
    on s5 enter S21
    on s0 enter S19
    on s4 enter S18 }
  state S14 { on s3 enter S15
    on s1 enter S7
    on s5 if g0 enter S23
    on s0 if g0 enter S8 }
  state S15 { on s2 enter S16 }
  state S16 { on s6 enter S17 }
  state S17 { on s5 enter S18
    on s10 enter S11 }
  state S18 { on s10 enter S19 }
  state S19 { on s4 enter S20
    on s3 if g0 enter S7
    on s9 enter S14
    on s7 enter S16
    on s1 enter S21 }
  state S20 { on s9 enter S21
    on s6 enter S27
    on s0 enter S15
    on s11 enter S7
    on s1 enter S18
    on s3 enter S7 }
  state S21 { on s2 enter S22 }
  state S22 { on s6 enter S23
    on s11 if g0 enter S1
    on s4 enter S26
    on s1 enter S6
    on s0 if g0 enter S22 }
  state S23 { on s2 enter S24
    on s10 if g0 enter S28
    on s11 if g0 enter S6
    on s9 enter S15 }
  state S24 { on s10 enter S25
    on s7 if g0 enter S32
    on s4 enter S0
    on s9 enter S25
    on s11 enter S16 }
  state S25 { on s2 enter S26
    on s7 if g0 enter S11
    on s4 if g0 enter S30
    initial enter Sub25
    state Sub25 }
  state S26 { on s3 enter S27
    on s8 if g0 enter S1
    on s6 if g0 enter S1
    on s0 enter S31
    on s5 enter S19 }
  state S27 { on s7 enter S28
    on s9 enter S28 }
  state S28 { on s7 enter S29
    on s5 if g0 enter S15
    on s1 if g0 enter S12
    on s4 enter S21
    on s10 enter S18
    on s6 enter S1 }
  state S29 { on s11 enter S30 }
  state S30 { on s1 enter S31 }
  state S31 { on s11 enter S32
    on s3 enter S9
    on s1 enter S11
    initial enter Sub31
    state Sub31 }
  state S32 { on s2 enter S7
    on s3 enter S7
    on s6 enter S24
    initial enter Sub32
    state Sub32 }
}
}
module M {
state machine SM10 {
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
  initial enter C0
  choice C0 { if g1 enter C1 else enter S4 }
  choice C1 { if g0 do { a0 } enter C2 else enter C3 }
  choice C2 { if g0 enter C3 else enter C5 }
  choice C3 { if g1 do { a0 } enter C4 else do { a0 } enter S5 }
  choice C4 { if g1 enter C5 else enter C5 }
  choice C5 { if g0 enter C6 else enter C6 }
  choice C6 { if g1 do { a0, a0 } enter C7 else do { a0 } enter S1 }
  choice C7 { if g1 enter C8 else enter S1 }
  choice C8 { if g1 enter S0 else do { a0, a0 } enter S4 }
  state S0 { on s4 enter S1
    on s24 do { a0, a0 } enter S0
    on s14 do { a0 } enter C4
    on s8 do { a0 } enter C0
    on s11 do { a0, a0 } enter S3 }
  state S1 { on s9 enter S2
    on s2 do { a0 } enter S1
    on s25 if g0 enter C2
    on s16 enter S5
    on s26 do { a0, a0 } enter C2
    on s28 enter C6 }
  state S2 { on s31 enter S3
    on s9 if g1 do { a0 } enter S0
    on s0 if g0 enter C8
    on s30 do { a0 } }
  state S3 { on s0 enter S4
    on s2 do { a0 }
    on s22 if g0 do { a0, a0 } enter S5
    on s7 enter S3
    on s3 enter S2
    on s29 enter S1 }
  state S4 { on s29 enter S5
    on s22 enter C0
    on s27 do { a0 }
    on s16 do { a0 } }
  state S5 { on s22 enter C0
    on s25 do { a0 }
    on s29 do { a0 }
    on s0 if g0 do { a0, a0 } enter C1
    on s31 do { a0 }
    on s28 if g0 enter S3
    initial enter Sub5
    state Sub5 }
}
}
module M {
state machine BBSM13 {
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
  initial enter S0
  choice C0 { if g0 enter C1 else enter C3 }
  choice C1 { if g0 enter C2 else enter S28 }
  choice C2 { if g0 enter C3 else enter C4 }
  choice C3 { if g0 enter C4 else enter S21 }
  choice C4 { if g0 enter S0 else enter S14 }
  state S0 { on s3 enter S1
    initial enter Sub0
    state Sub0 }
  state S1 { on s6 enter S2
    on s11 enter S17
    on s9 enter C3
    on s3 enter C4
    on s4 if g0 enter C1 }
  state S2 { on s10 enter S3 }
  state S3 { on s3 enter S4 }
  state S4 { on s3 enter S5
    on s0 if g0 enter C3
    on s2 if g0 enter S28
    on s7 if g0 enter S28
    on s10 enter C3
    on s1 if g0 enter C3 }
  state S5 { on s4 enter S6
    on s0 enter S5 }
  state S6 { on s10 enter S7
    on s0 enter S18
    on s8 enter S2
    on s2 enter C1
    on s6 if g0 enter C0
    on s3 enter S3
    initial enter Sub6
    state Sub6 }
  state S7 { on s10 enter S8
    on s0 enter C0
    on s1 enter S5
    on s6 enter S15
    on s5 if g0 enter S17 }
  state S8 { on s9 enter S9 }
  state S9 { on s11 enter S10
    on s5 if g0 enter S8
    on s8 if g0 enter S17
    on s2 if g0 enter S27
    on s4 if g0 enter C3 }
  state S10 { on s2 enter S11
    on s5 enter C4
    on s6 enter S4
    on s7 enter S7
    on s11 enter S10
    on s9 if g0 enter S14 }
  state S11 { on s10 enter S12 }
  state S12 { on s3 enter S13 }
  state S13 { on s6 enter S14
    on s0 if g0 enter C4
    on s8 if g0 enter C3
    on s2 enter S32
    on s9 if g0 enter S31
    on s3 enter S2 }
  state S14 { on s8 enter S15
    on s2 enter S3
    on s1 enter C0 }
  state S15 { on s6 enter S16
    on s3 enter C1
    on s7 if g0 enter S31
    on s9 enter C2
    on s1 enter C2 }
  state S16 { on s5 enter S17
    on s8 enter C1
    on s0 enter S17 }
  state S17 { on s10 enter S18
    on s4 if g0 enter S18
    on s7 enter C3
    on s8 if g0 enter S23
    on s9 if g0 enter C1
    on s11 enter S12 }
  state S18 { on s0 enter S19 }
  state S19 { on s4 enter S20 }
  state S20 { on s9 enter S21
    initial enter Sub20
    state Sub20 }
  state S21 { on s5 enter S22
    on s2 if g0 enter S21 }
  state S22 { on s1 enter S23 }
  state S23 { on s6 enter S24
    on s1 if g0 enter C4 }
  state S24 { on s2 enter S25
    on s6 enter S17 }
  state S25 { on s2 enter S26
    on s0 if g0 enter C4
    on s9 if g0 enter S31 }
  state S26 { on s8 enter S27
    on s11 enter S12
    on s4 enter C1
    on s7 enter S29
    on s1 enter C3
    on s9 enter S30 }
  state S27 { on s7 enter S28
    on s11 enter S16
    on s1 if g0 enter C4
    on s8 if g0 enter S2 }
  state S28 { on s10 enter S29 }
  state S29 { on s2 enter S30
    on s1 enter S23
    on s0 if g0 enter C2
    on s4 enter C4
    on s9 if g0 enter S32 }
  state S30 { on s1 enter S31 }
  state S31 { on s7 enter S32
    on s0 if g0 enter S7
    on s5 if g0 enter S1
    on s2 if g0 enter S9
    on s9 enter S8 }
  state S32 { on s5 enter C0
    on s3 enter S0
    on s0 enter C3 }
}
}
module K {
interface If14 {
  sync input port x0i0: [1] K.P6
  output port x0o1: [1] M.BBP5
  sync input port x0i2: [6] M.N.P4
  output port x0o3: [3] K.P7
  guarded input port x0i4: [2] P8
  output port x0o5: [6] M.N.P4
  sync input port x0i6: [2] M.N.P4
  guarded input port x0i7: M.N.P4
  guarded input port x0i8: M.BBP5
  output port x0o9: [2] K.P6
  output port x0o10: [6] M.BBP5
  sync input port x0i11: [3] K.P7
  output port x0o12: [3] P8
  output port x0o13: [3] K.P7
  sync input port x0i14: K.P7
  output port x0o15: [2] K.P6
  sync input port x0i16: [3] K.P7
  guarded input port x0i17: M.N.P4
  output port x0o18: M.BBP5
  output port x0o19: [2] P8
  output port x0o20: [3] K.P7
  output port x0o21: [2] K.P7
  output port x0o22: [3] M.BBP5
  output port x0o23: [2] M.N.P4
  output port x0o24: [1] K.P6
  output port x0o25: [2] K.P6
  guarded input port x0i26: [2] P8
  output port x0o27: K.P7
  output port x0o28: [2] P8
  output port x0o29: [2] M.BBP5
  output port x0o30: [2] P8
  guarded input port x0i31: [2] M.N.P4
  sync input port x0i32: [3] K.P7
}
}
module M {
interface If16 {
  guarded input port x2i0: M.BBP5
  guarded input port x2i1: [2] K.P7
  guarded input port x2i2: [3] M.BBP5
  sync input port x2i3: [6] M.BBP5
  sync input port x2i4: M.N.P4
}
}
module M {
active component C20 {
  command recv port cmdIn
  command reg port cmdRegOut
  time get port timeGetOut
  product get port productGetOut
  product send port productSendOut
  text event port textEventOut
  param get port prmGetOut
  event port eventOut
  product request port productRequestOut
  param set port prmSetOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  output port po0: [3] K.P6
  output port po1: K.P7
  async input port pi2: [3] M.N.P4
  sync input port pi3: K.P7
  output port po4: M.BBP5
  telemetry ch0: U64 update on change
  telemetry ch1: F64 id 0x3
  telemetry ch2: U32 id 0x6 update on change
  telemetry ch3: S1 update on change
  telemetry ch4: string
  telemetry ch5: M.BBA3 id 0xF
  telemetry ch6: M.E2 id 0x12 update on change
  telemetry ch7: I64 update on change
  telemetry ch8: U16 update on change
  telemetry ch9: bool update on change
  telemetry ch10: I32 id 0x1E update on change
  telemetry ch11: U64
  telemetry ch12: I16
  telemetry ch13: M.E2 id 0x27
  telemetry ch14: U16 id 0x2A
  telemetry ch15: F32 update on change
  telemetry ch16: I8 update on change
  telemetry ch17: U64
  telemetry ch18: M.BBA3
  telemetry ch19: S1 update on change
  telemetry ch20: U8 update on change
  telemetry ch21: I16 id 0x3F update on change
  telemetry ch22: U32 update on change
  telemetry ch23: S1 update on change
  telemetry ch24: M.E2 id 0x48 update on change
  telemetry ch25: I8 id 0x4B update on change
  telemetry ch26: I8 update on change
  telemetry ch27: I32 update on change
  telemetry ch28: M.E2
  telemetry ch29: I8
  telemetry ch30: S1 id 0x5A update on change
  telemetry ch31: I8 id 0x5D update on change
  telemetry ch32: S1 id 0x60
  event ev0() severity warning low id 0x0 format "e"
  event ev1(a0: I32) severity activity high id 0x3 format "e {}"
  event ev2(a0: M.E2) severity warning low id 0x6 format "e {}"
  event ev3() severity activity high format "e"
  event ev4(a0: I8, a1: M.BBA3) severity warning low format "e {} {}"
  event ev5(a0: M.E2, a1: S1) severity warning low id 0xF format "e {} {}"
  event ev6(a0: M.E2) severity diagnostic format "e {}"
  event ev7() severity warning low id 0x15 format "e"
  event ev8(a0: string) severity diagnostic id 0x18 format "e {}"
  event ev9(a0: I16) severity diagnostic format "e {}"
  event ev10() severity diagnostic format "e"
  event ev11(a0: M.E2, a1: I64) severity warning low id 0x21 format "e {} {}"
  event ev12(a0: S1, a1: bool) severity diagnostic id 0x24 format "e {} {}"
  event ev13(a0: M.BBA3) severity activity high id 0x27 format "e {}"
  event ev14(a0: S1, a1: U16) severity warning low id 0x2A format "e {} {}"
  event ev15(a0: string size 32, a1: F32) severity warning low format "e {} {}"
  event ev16() severity warning low format "e"
  event ev17(a0: U16, a1: I8) severity activity high format "e {} {}"
  event ev18(a0: M.E2, a1: F64) severity activity high id 0x36 format "e {} {}"
  event ev19(a0: I8) severity warning low format "e {}"
  event ev20(a0: F32) severity warning low format "e {}"
  event ev21() severity activity high id 0x3F format "e"
  event ev22(a0: M.E2) severity warning low format "e {}"
  event ev23(a0: M.E2) severity diagnostic id 0x45 format "e {}"
  event ev24() severity activity high format "e"
  event ev25(a0: I32) severity diagnostic id 0x4B format "e {}"
  event ev26() severity warning low id 0x4E format "e"
  event ev27() severity activity high id 0x51 format "e"
  event ev28(a0: S1) severity warning low format "e {}"
  event ev29(a0: S1) severity warning low format "e {}"
  event ev30() severity diagnostic id 0x5A format "e"
  event ev31() severity activity high format "e"
  event ev32(a0: M.BBA3, a1: U8) severity warning low format "e {} {}"
  guarded command cmd0()
  async command cmd1(a0: I16, a1: M.E2)
  guarded command cmd2()
  sync command cmd3()
  sync command cmd4()
  guarded command cmd5(a0: M.BBA3)
  async command cmd6()
  sync command cmd7(a0: S1, a1: M.E2)
  async command cmd8(a0: string)
  sync command cmd9(a0: bool, a1: M.E2)
  async command cmd10()
  async command cmd11()
  guarded command cmd12(a0: M.BBA3)
  guarded command cmd13()
  guarded command cmd14()
  async command cmd15(a0: M.BBA3, a1: S1)
  guarded command cmd16(a0: U32)
  guarded command cmd17(a0: M.E2, a1: M.E2)
  guarded command cmd18(a0: M.BBA3, a1: M.E2)
  async command cmd19()
  sync command cmd20()
  sync command cmd21(a0: M.BBA3)
  sync command cmd22(a0: U32, a1: S1)
  guarded command cmd23(a0: M.E2, a1: I32)
  async command cmd24(a0: string, a1: M.E2)
  sync command cmd25(a0: I8, a1: M.BBA3)
  sync command cmd26(a0: U32)
  sync command cmd27(a0: S1)
  async command cmd28(a0: M.E2, a1: M.BBA3)
  sync command cmd29(a0: S1, a1: M.BBA3)
  guarded command cmd30(a0: S1, a1: U16)
  sync command cmd31(a0: M.E2, a1: M.E2)
  guarded command cmd32(a0: U32, a1: I16)
  param prm0: U64 default 1
  param prm1: U8 default 1
  param prm2: U8 default 1
  param prm3: F32 default 1
  param prm4: U32 default 1 id 0xC
  product record rec0: S1 array id 0x0
  product record rec1: S1 id 0x3
  product record rec2: U16 id 0x6
  product record rec3: U8 array id 0x9
  product record rec4: S1 id 0xC
  product record rec5: M.E2 array
  product record rec6: U32 array id 0x12
  product record rec7: S1
  product record rec8: M.E2
  product record rec9: U32 id 0x1B
  product record rec10: string size 15
  product record rec11: I64
  product record rec12: M.BBA3 array id 0x24
  product record rec13: S1 id 0x27
  product record rec14: S1
  product record rec15: I16 array
  product record rec16: U32 id 0x30
  product record rec17: S1 array id 0x33
  product record rec18: F64
  product record rec19: I8 array id 0x39
  product record rec20: bool id 0x3C
  product record rec21: U16 array
  product record rec22: bool
  product record rec23: I32 id 0x45
  product record rec24: S1 id 0x48
  product record rec25: M.BBA3
  product record rec26: U8
  product record rec27: S1 array id 0x51
  product record rec28: F32
  product record rec29: F64 id 0x57
  product record rec30: U64 id 0x5A
  product record rec31: I8 id 0x5D
  product record rec32: U64
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  state machine instance smi0: M.N.AaSM12
  state machine instance smi1: M.SM9
  state machine instance smi2: M.BBSM13
  state machine instance smi3: M.SM10
  state machine instance smi4: M.SM10
  state machine instance smi5: M.N.AaSM12
}
}
module M {
queued component BBC21 {
  command reg port cmdRegOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  command recv port cmdIn
  time get port timeGetOut
  event port eventOut
  text event port textEventOut
  command resp port cmdResponseOut
  param set port prmSetOut
  product send port productSendOut
  product request port productRequestOut
  product get port productGetOut
  param get port prmGetOut
  guarded input port pi0: [6] M.BBP5
  sync input port pi1: [3] P8
  guarded input port pi2: [1] M.N.P4
  output port po3: P8
  guarded input port pi4: [2] P8
  output port po5: K.P6
  guarded input port pi6: [2] M.BBP5
  output port po7: M.N.P4
  output port po8: K.P7
  async input port pi9: [6] M.N.P4
  guarded input port pi10: [2] M.BBP5
  async input port pi11: [3] P8
  import K.If15
  import K.If14
  telemetry ch0: M.E2
  telemetry ch1: U64 id 0x3
  telemetry ch2: S1 id 0x6 update on change
  telemetry ch3: F32 update on change
  telemetry ch4: M.BBA3 update on change
  telemetry ch5: U8 update on change
  telemetry ch6: U16 update on change
  telemetry ch7: I32 update on change
  telemetry ch8: I32
  telemetry ch9: F64
  telemetry ch10: F64
  telemetry ch11: U16 id 0x21
  telemetry ch12: bool id 0x24
  telemetry ch13: I16 id 0x27
  telemetry ch14: I16 update on change
  telemetry ch15: M.E2 id 0x2D update on change
  telemetry ch16: M.BBA3 id 0x30 update on change
  telemetry ch17: S1
  telemetry ch18: F64 id 0x36 update on change
  telemetry ch19: M.E2 id 0x39 update on change
  telemetry ch20: I64 id 0x3C
  telemetry ch21: I64 update on change
  telemetry ch22: I32 id 0x42
  telemetry ch23: I64 id 0x45 update on change
  telemetry ch24: M.BBA3 update on change
  telemetry ch25: I8
  telemetry ch26: M.E2
  telemetry ch27: M.E2
  telemetry ch28: U32 update on change
  telemetry ch29: F64 id 0x57
  telemetry ch30: M.BBA3 id 0x5A
  telemetry ch31: F32 id 0x5D update on change
  telemetry ch32: S1 id 0x60
  event ev0() severity activity high format "e"
  event ev1(a0: U8) severity warning low format "e {}"
  event ev2() severity activity high format "e"
  event ev3(a0: bool) severity activity high format "e {}"
  event ev4(a0: M.E2) severity diagnostic format "e {}"
  event ev5() severity warning low format "e"
  event ev6() severity activity high format "e"
  event ev7(a0: M.BBA3, a1: I32) severity warning low format "e {} {}"
  event ev8(a0: bool) severity diagnostic format "e {}"
  guarded command cmd0()
  guarded command cmd1(a0: F64, a1: M.BBA3)
  async command cmd2(a0: S1)
  sync command cmd3()
  async command cmd4()
  async command cmd5(a0: S1, a1: M.BBA3)
  guarded command cmd6()
  async command cmd7()
  sync command cmd8(a0: S1, a1: M.E2)
  async command cmd9()
  guarded command cmd10()
  guarded command cmd11(a0: S1, a1: S1)
  sync command cmd12(a0: U64)
  sync command cmd13(a0: U16, a1: S1)
  sync command cmd14(a0: M.BBA3)
  async command cmd15()
  sync command cmd16(a0: M.E2)
  sync command cmd17(a0: S1)
  async command cmd18(a0: F32, a1: M.E2)
  sync command cmd19()
  sync command cmd20(a0: bool, a1: M.E2)
  guarded command cmd21(a0: S1, a1: S1)
  guarded command cmd22(a0: M.BBA3, a1: M.BBA3)
  async command cmd23(a0: M.E2)
  async command cmd24(a0: M.E2, a1: bool)
  guarded command cmd25()
  sync command cmd26(a0: I64)
  async command cmd27(a0: F64)
  async command cmd28(a0: I32)
  sync command cmd29(a0: F32, a1: U16)
  guarded command cmd30(a0: M.BBA3, a1: I16)
  async command cmd31(a0: F64)
  sync command cmd32()
  param prm0: I16 default 1 id 0x0
  param prm1: F64 default 1
  param prm2: I32 default 1 id 0x6
  param prm3: I8 default 1
  param prm4: I16 default 1
  param prm5: F64 default 1 id 0xF
  param prm6: U32 default 1
  param prm7: F32 default 1 id 0x15
  param prm8: I64 default 1
  param prm9: U64 default 1
  param prm10: I32 default 1 id 0x1E
  param prm11: U32 default 1 id 0x21
  param prm12: I8 default 1
  param prm13: F64 default 1
  param prm14: I16 default 1 id 0x2A
  param prm15: U64 default 1 id 0x2D
  param prm16: I8 default 1
  param prm17: I64 default 1 id 0x33
  param prm18: I32 default 1 id 0x36
  param prm19: I16 default 1 id 0x39
  param prm20: U64 default 1
  param prm21: F32 default 1
  param prm22: I32 default 1
  param prm23: U32 default 1
  param prm24: I32 default 1 id 0x48
  param prm25: I8 default 1
  param prm26: I64 default 1
  param prm27: I16 default 1
  param prm28: U16 default 1 id 0x54
  param prm29: F32 default 1 id 0x57
  param prm30: I32 default 1 id 0x5A
  param prm31: U64 default 1 id 0x5D
  param prm32: I16 default 1 id 0x60
  param prm33: F64 default 1
  product record rec0: U8
  product record rec1: I32 array id 0x3
  product record rec2: S1 id 0x6
  product record rec3: U16 id 0x9
  product record rec4: S1 array
  product record rec5: M.BBA3 id 0xF
  product record rec6: M.BBA3
  product record rec7: S1 array id 0x15
  product record rec8: M.BBA3
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  product container cont6
  product container cont7 id 0x15
  product container cont8 id 0x18
  internal port ip0(a0: S1)
  internal port ip1(a0: I16)
  internal port ip2()
  internal port ip3()
  internal port ip4()
  internal port ip5()
  internal port ip6(a0: M.BBA3, a1: U8)
  internal port ip7(a0: M.E2, a1: M.BBA3)
  internal port ip8(a0: M.BBA3, a1: U8)
  state machine instance smi0: M.N.AaSM12
  state machine instance smi1: M.SM9
  state machine instance smi2: M.SM11
  state machine instance smi3: M.BBSM13
  state machine instance smi4: M.SM9
}
}
module M {
instance i26: M.BBC21 base id 0x40000 queue size 10
}
module M {
instance Aai29: M.BBC21 base id 0x70000 queue size 10
}
module M {
module N {
instance i30: M.C20 base id 0x80000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i34: M.C20 base id 0xC0000 queue size 10 stack size 1024 priority 5
}
