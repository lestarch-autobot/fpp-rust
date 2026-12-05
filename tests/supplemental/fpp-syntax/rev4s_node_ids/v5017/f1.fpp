module K {
dictionary type T6 = T5
}
module M {
module N {
struct S7 { f3: [2] F64, f0: U16, f1: U32, f2: F32 }
}
}
module M {
dictionary array A9 = [M.c1 + 1] M.N.S7
}
module M {
dictionary type T11 = U64
}
module M {
constant c13 = M.AaE8.K1
}
struct S14 { f0: M.E12, f1: T5 }
module M {
port P15(a0: string size 9, a1: M.A9)
}
module M {
port P16(ref a0: M.N.S7)
}
module M {
state machine SM21 {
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
  initial enter S0
  choice C0 { if g0 enter S0 else enter S2 }
  state S0 { on s4 enter S1
    on s17 enter S19 }
  state S1 { on s22 enter S2 }
  state S2 { on s19 enter S3
    on s31 enter C0 }
  state S3 { on s1 enter S4 }
  state S4 { on s22 enter S5
    on s4 enter S15
    on s2 enter C0
    on s21 enter S13
    on s17 if g0 enter S5
    initial enter Sub4
    state Sub4 }
  state S5 { on s7 enter S6 }
  state S6 { on s20 enter S7 }
  state S7 { on s19 enter S8
    on s22 enter C0
    on s32 if g0 enter C0
    initial enter Sub7
    state Sub7 }
  state S8 { on s20 enter S9 }
  state S9 { on s2 enter S10
    on s4 enter S10
    on s16 enter S4
    on s19 enter C0 }
  state S10 { on s19 enter S11
    on s10 enter S2
    on s31 enter C0
    on s14 enter S14 }
  state S11 { on s31 enter S12
    on s1 enter S32
    on s23 enter S3
    on s21 if g0 enter S30
    on s6 enter S22
    on s12 if g0 enter C0 }
  state S12 { on s3 enter S13 }
  state S13 { on s16 enter S14
    initial enter Sub13
    state Sub13 }
  state S14 { on s5 enter S15
    on s8 enter S7 }
  state S15 { on s14 enter S16
    on s11 enter S22
    on s4 enter S19
    on s1 enter C0
    on s13 enter C0
    on s24 if g0 enter S3 }
  state S16 { on s5 enter S17
    on s24 enter S21
    on s19 enter C0
    on s31 if g0 enter C0
    on s28 enter S25
    on s13 if g0 enter C0 }
  state S17 { on s16 enter S18
    on s15 if g0 enter S6
    on s7 enter S10 }
  state S18 { on s27 enter S19
    on s2 if g0 enter S20
    on s4 if g0 enter S14
    on s10 enter C0
    on s22 if g0 enter S8 }
  state S19 { on s14 enter S20
    on s3 enter S1
    on s23 enter S5
    on s9 if g0 enter S19
    initial enter Sub19
    state Sub19 }
  state S20 { on s19 enter S21
    on s17 enter S2
    initial enter Sub20
    state Sub20 }
  state S21 { on s15 enter S22
    initial enter Sub21
    state Sub21 }
  state S22 { on s10 enter S23
    on s22 enter S12 }
  state S23 { on s12 enter S24
    on s14 enter S19
    on s8 enter C0
    on s0 enter S17
    on s17 enter C0
    on s16 if g0 enter S24 }
  state S24 { on s9 enter S25 }
  state S25 { on s24 enter S26
    on s9 enter S10
    on s20 enter S19
    on s3 enter C0
    on s27 if g0 enter C0 }
  state S26 { on s4 enter S27
    on s7 if g0 enter S29
    on s18 enter C0
    on s26 enter S4 }
  state S27 { on s17 enter S28
    on s23 if g0 enter S25
    on s28 if g0 enter S2 }
  state S28 { on s9 enter S29
    on s16 enter S0
    on s10 if g0 enter C0
    on s5 if g0 enter C0 }
  state S29 { on s23 enter S30
    on s20 enter S5 }
  state S30 { on s14 enter S31
    on s3 if g0 enter S21
    on s28 enter C0
    on s24 enter S14 }
  state S31 { on s14 enter S32 }
  state S32 { on s15 enter S33
    on s0 if g0 enter C0
    on s10 if g0 enter C0
    on s4 enter C0
    on s31 enter S20
    on s22 enter S32
    initial enter Sub32
    state Sub32 }
  state S33 { on s2 enter C0
    on s17 enter S11
    on s16 enter S9
    on s11 enter S31
    on s15 enter S19
    on s27 enter S26 }
}
}
module K {
state machine AaSM22 {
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
  initial enter C0
  choice C0 { if g1 enter C1 else do { a2, a1 } enter S2 }
  choice C1 { if g0 enter C2 else enter C3 }
  choice C2 { if g0 do { a0, a0 } enter C3 else enter C4 }
  choice C3 { if g1 enter C4 else do { a0, a1 } enter C4 }
  choice C4 { if g1 enter S0 else enter S0 }
  state S0 { on s3 do { a1 } enter S1
    on s4 enter S2 }
  state S1 { on s4 enter S2 }
  state S2 { on s4 do { a1, a2 } enter C0
    on s0 if g0 enter C3
    on s1 if g1 enter S2 }
}
}
module M {
module N {
interface If24 {
  sync input port x0i0: [3] M.P18
  sync input port x0i1: [2] M.P16
}
}
}
module M {
module N {
active component C25 {
  event port eventOut
  text event port textEventOut
  sync product recv port productRecvIn
  product send port productSendOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  command recv port cmdIn
  product request port productRequestOut
  time get port timeGetOut
  command reg port cmdRegOut
  param get port prmGetOut
  param set port prmSetOut
  product get port productGetOut
  sync input port pi0: M.P15
  output port po1: [2] M.P17
  output port po2: [3] M.P18
  async input port pi3: [6] M.P16
  output port po4: [2] M.P17
  output port po5: [6] M.P18
  sync input port pi6: [3] M.P17
  sync input port pi7: M.P18
  sync input port pi8: [2] M.P17
  sync input port pi9: [6] M.P18
  output port po10: [1] M.P17
  output port po11: [2] M.P15
  output port po12: M.P15
  output port po13: M.P15
  sync input port pi14: [3] M.P15
  async input port pi15: [3] M.P15
  guarded input port pi16: [3] M.P18
  output port po17: [3] M.P18
  sync input port pi18: M.P18
  output port po19: M.P17
  output port po20: [2] M.P15
  output port po21: [3] M.P16
  async input port pi22: M.P16
  output port po23: M.P17
  output port po24: [6] M.P15
  output port po25: [3] M.P16
  guarded input port pi26: [3] M.P15
  output port po27: [2] M.P18
  output port po28: [1] M.P18
  sync input port pi29: [3] M.P17
  output port po30: M.P15
  output port po31: [3] M.P17
  output port po32: M.P15
  guarded input port pi33: [2] M.P17
  import M.N.If24
  telemetry ch0: M.E2 update on change
  telemetry ch1: I16
  telemetry ch2: I16 id 0x6
  telemetry ch3: F32
  telemetry ch4: F32 id 0xC update on change
  telemetry ch5: U16 update on change
  telemetry ch6: M.N.S7 id 0x12 update on change
  telemetry ch7: K.T6 id 0x15 update on change
  telemetry ch8: M.E2
  telemetry ch9: F32
  telemetry ch10: S14 id 0x1E update on change
  telemetry ch11: M.T11
  telemetry ch12: I16 id 0x24 update on change
  telemetry ch13: I16 id 0x27 update on change
  telemetry ch14: string size 30
  telemetry ch15: I32
  telemetry ch16: I32 id 0x30
  telemetry ch17: U32 id 0x33
  telemetry ch18: U32 id 0x36
  telemetry ch19: I32 id 0x39 update on change
  telemetry ch20: I32 id 0x3C
  telemetry ch21: I32 update on change
  telemetry ch22: I32 update on change
  telemetry ch23: I16 id 0x45 update on change
  telemetry ch24: M.S10 id 0x48
  telemetry ch25: U64 update on change
  telemetry ch26: M.T4 id 0x4E update on change
  telemetry ch27: U16
  telemetry ch28: bool id 0x54
  telemetry ch29: string size 21 update on change
  telemetry ch30: M.N.S7 id 0x5A
  telemetry ch31: I16 id 0x5D
  telemetry ch32: S14 update on change
  telemetry ch33: U16
  event ev0(a0: S14) severity warning low id 0x0 format "e {}"
  event ev1(a0: M.T4, a1: I64) severity warning low format "e {} {}"
  event ev2(a0: T5) severity diagnostic id 0x6 format "e {}"
  event ev3(a0: U8, a1: M.S10) severity activity high format "e {} {}"
  event ev4(a0: M.T11) severity activity high id 0xC format "e {}"
  event ev5(a0: I32, a1: I64) severity activity high format "e {} {}"
  event ev6(a0: M.T11, a1: T5) severity warning low id 0x12 format "e {} {}"
  event ev7(a0: M.T11) severity diagnostic format "e {}"
  event ev8() severity activity high format "e"
  event ev9() severity activity high format "e"
  event ev10(a0: U32) severity warning low id 0x1E format "e {}"
  event ev11() severity diagnostic format "e"
  event ev12(a0: I8, a1: I64) severity warning low id 0x24 format "e {} {}"
  event ev13(a0: M.E12, a1: U16) severity warning low id 0x27 format "e {} {}"
  event ev14() severity warning low id 0x2A format "e"
  event ev15(a0: M.T4, a1: K.T6) severity activity high format "e {} {}"
  event ev16() severity diagnostic id 0x30 format "e"
  event ev17(a0: U16, a1: I8) severity warning low format "e {} {}"
  event ev18(a0: S14) severity diagnostic format "e {}"
  event ev19(a0: I64, a1: F32) severity activity high id 0x39 format "e {} {}"
  event ev20(a0: I64) severity diagnostic format "e {}"
  event ev21(a0: I16) severity warning low format "e {}"
  event ev22(a0: I16) severity activity high format "e {}"
  event ev23(a0: S14) severity diagnostic format "e {}"
  event ev24() severity diagnostic format "e"
  event ev25() severity warning low id 0x4B format "e"
  event ev26() severity activity high format "e"
  event ev27(a0: I16, a1: M.AaE8) severity warning low format "e {} {}"
  event ev28(a0: S14, a1: I16) severity diagnostic format "e {} {}"
  event ev29() severity activity high format "e"
  event ev30(a0: M.T4, a1: T5) severity diagnostic format "e {} {}"
  event ev31(a0: M.N.S7) severity warning low id 0x5D format "e {}"
  event ev32(a0: M.T11, a1: U16) severity diagnostic format "e {} {}"
  event ev33() severity activity high format "e"
  async command cmd0(a0: F32, a1: M.E2)
  sync command cmd1(a0: K.T6)
  async command cmd2(a0: I64, a1: T5)
  guarded command cmd3(a0: M.S10, a1: F32)
  guarded command cmd4(a0: M.N.S7)
  sync command cmd5(a0: U32)
  async command cmd6(a0: F32)
  async command cmd7(a0: M.AaE8, a1: U16)
  async command cmd8()
  async command cmd9()
  async command cmd10(a0: M.S10, a1: U8)
  guarded command cmd11(a0: U16)
  sync command cmd12(a0: S14, a1: M.A9)
  guarded command cmd13(a0: U64)
  guarded command cmd14(a0: M.T11)
  guarded command cmd15()
  guarded command cmd16(a0: U8, a1: S14)
  guarded command cmd17(a0: U16, a1: M.E2)
  async command cmd18(a0: I32, a1: I32)
  guarded command cmd19()
  guarded command cmd20(a0: F32, a1: U8)
  async command cmd21()
  async command cmd22(a0: M.E2, a1: M.E12)
  guarded command cmd23(a0: M.S10)
  guarded command cmd24(a0: M.S10, a1: M.A9)
  sync command cmd25()
  guarded command cmd26(a0: S14)
  sync command cmd27(a0: U8)
  guarded command cmd28(a0: I16, a1: M.E2)
  sync command cmd29()
  async command cmd30()
  sync command cmd31(a0: M.S10)
  sync command cmd32(a0: U64)
  async command cmd33(a0: M.S10)
  param prm0: I8 default 1 id 0x0
  param prm1: I64 default 1 id 0x3
  param prm2: I64 default 1
  param prm3: U16 default 1
  param prm4: I64 default 1
  param prm5: U64 default 1
  param prm6: I64 default 1
  param prm7: U8 default 1 id 0x15
  param prm8: U16 default 1
  param prm9: U16 default 1 id 0x1B
  param prm10: F32 default 1
  param prm11: I16 default 1 id 0x21
  param prm12: I32 default 1
  param prm13: F64 default 1 id 0x27
  param prm14: I64 default 1 id 0x2A
  param prm15: U8 default 1
  param prm16: F32 default 1 id 0x30
  param prm17: I32 default 1
  param prm18: U16 default 1 id 0x36
  param prm19: F32 default 1
  param prm20: I8 default 1
  param prm21: I8 default 1 id 0x3F
  param prm22: I32 default 1
  param prm23: I8 default 1 id 0x45
  param prm24: I8 default 1
  param prm25: I64 default 1 id 0x4B
  param prm26: I8 default 1 id 0x4E
  param prm27: F64 default 1 id 0x51
  param prm28: F64 default 1
  param prm29: U8 default 1 id 0x57
  param prm30: U16 default 1
  param prm31: U8 default 1
  param prm32: I8 default 1 id 0x60
  param prm33: U8 default 1 id 0x63
  product record rec0: U8 id 0x0
  product record rec1: I32 id 0x3
  product record rec2: I8
  product record rec3: K.T6
  product record rec4: K.T6 array id 0xC
  product record rec5: M.T11
  product record rec6: M.AaE8 id 0x12
  product record rec7: T5 array id 0x15
  product record rec8: K.T6 id 0x18
  product record rec9: U64
  product record rec10: M.A9 array id 0x1E
  product record rec11: M.T4 id 0x21
  product record rec12: U8
  product record rec13: F64 id 0x27
  product record rec14: U64
  product record rec15: M.AaE8 id 0x2D
  product record rec16: I64
  product record rec17: M.A9 array id 0x33
  product record rec18: U32 id 0x36
  product record rec19: F32 id 0x39
  product record rec20: M.T11 array
  product record rec21: U16 id 0x3F
  product record rec22: M.AaE8 array id 0x42
  product record rec23: M.T11 id 0x45
  product record rec24: M.T11 id 0x48
  product record rec25: I32 array
  product record rec26: U8 id 0x4E
  product record rec27: I64
  product record rec28: M.AaE8 id 0x54
  product record rec29: bool id 0x57
  product record rec30: M.AaE8 id 0x5A
  product record rec31: M.S10 id 0x5D
  product record rec32: I64
  product record rec33: M.S10
  product container cont0 id 0x0
  internal port ip0(a0: M.A9)
  state machine instance smi0: K.SM20
  state machine instance smi1: M.SM21
  state machine instance smi2: M.SM21
  state machine instance smi3: K.SM20
  state machine instance smi4: K.AaSM22
  state machine instance smi5: K.AaSM22
  state machine instance smi6: M.BBSM19
  state machine instance smi7: M.BBSM19
  state machine instance smi8: M.SM21
}
}
}
passive component C26 {
  sync product recv port productRecvIn
  param get port prmGetOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  param set port prmSetOut
  command recv port cmdIn
  time get port timeGetOut
  text event port textEventOut
  product request port productRequestOut
  product send port productSendOut
  telemetry port tlmOut
  product get port productGetOut
  event port eventOut
  output port po0: [1] M.P18
  sync input port pi1: [2] M.P17
  output port po2: [6] M.P16
  output port po3: [2] M.P15
  output port po4: [3] M.P17
  output port po5: M.P16
  sync input port pi6: [2] M.P16
  output port po7: [2] M.P18
  guarded input port pi8: [6] M.P17
  guarded input port pi9: [2] M.P15
  output port po10: [1] M.P16
  output port po11: [2] M.P16
  guarded input port pi12: [2] M.P15
  output port po13: M.P16
  sync input port pi14: [2] M.P17
  output port po15: [2] M.P16
  output port po16: M.P15
  output port po17: [2] M.P17
  output port po18: [3] M.P16
  guarded input port pi19: [3] M.P15
  sync input port pi20: [2] M.P18
  guarded input port pi21: [6] M.P16
  output port po22: M.P17
  output port po23: [3] M.P17
  guarded input port pi24: [2] M.P15
  guarded input port pi25: [1] M.P18
  output port po26: [2] M.P15
  guarded input port pi27: [1] M.P17
  output port po28: [6] M.P16
  sync input port pi29: [1] M.P15
  sync input port pi30: [6] M.P17
  output port po31: [6] M.P17
  guarded input port pi32: M.P18
  import M.N.If24
  telemetry ch0: U32
  telemetry ch1: F64 update on change
  telemetry ch2: S14
  telemetry ch3: F64
  telemetry ch4: U8 id 0xC
  telemetry ch5: M.N.S7
  telemetry ch6: U32
  telemetry ch7: U32
  telemetry ch8: M.E2
  telemetry ch9: M.A9
  telemetry ch10: U64
  telemetry ch11: U16 id 0x21
  telemetry ch12: I8 id 0x24 update on change
  telemetry ch13: U16 id 0x27
  telemetry ch14: T5 id 0x2A
  telemetry ch15: U8 id 0x2D update on change
  telemetry ch16: T5 id 0x30
  event ev0() severity warning low id 0x0 format "e"
  event ev1() severity diagnostic format "e"
  event ev2(a0: T5) severity warning low id 0x6 format "e {}"
  event ev3(a0: F32, a1: I32) severity warning low format "e {} {}"
  event ev4() severity activity high format "e"
  event ev5(a0: S14, a1: M.AaE8) severity warning low format "e {} {}"
  event ev6() severity warning low format "e"
  event ev7() severity activity high format "e"
  event ev8(a0: M.E2, a1: I32) severity warning low id 0x18 format "e {} {}"
  event ev9(a0: bool, a1: M.E12) severity diagnostic format "e {} {}"
  event ev10(a0: M.T4, a1: T5) severity activity high id 0x1E format "e {} {}"
  event ev11(a0: U16) severity warning low format "e {}"
  event ev12(a0: M.AaE8) severity activity high format "e {}"
  event ev13(a0: F32, a1: K.T6) severity diagnostic format "e {} {}"
  event ev14(a0: bool) severity activity high format "e {}"
  event ev15(a0: K.T6, a1: M.AaE8) severity activity high id 0x2D format "e {} {}"
  event ev16() severity activity high format "e"
  event ev17(a0: I8) severity activity high format "e {}"
  event ev18() severity warning low format "e"
  event ev19(a0: T5, a1: M.T11) severity diagnostic format "e {} {}"
  event ev20() severity diagnostic id 0x3C format "e"
  event ev21(a0: M.T11) severity diagnostic format "e {}"
  event ev22(a0: M.A9) severity diagnostic id 0x42 format "e {}"
  event ev23(a0: M.E2) severity activity high format "e {}"
  event ev24() severity activity high format "e"
  event ev25() severity warning low format "e"
  event ev26(a0: M.A9) severity activity high id 0x4E format "e {}"
  event ev27(a0: K.T6) severity warning low format "e {}"
  event ev28(a0: I64, a1: string size 28) severity warning low format "e {} {}"
  event ev29(a0: M.A9) severity activity high format "e {}"
  event ev30(a0: M.E2, a1: U8) severity warning low format "e {} {}"
  event ev31(a0: M.E12, a1: F64) severity activity high id 0x5D format "e {} {}"
  event ev32() severity activity high id 0x60 format "e"
  event ev33(a0: M.AaE8, a1: K.T6) severity warning low id 0x63 format "e {} {}"
  sync command cmd0(a0: I32)
  sync command cmd1(a0: U8, a1: K.T6)
  guarded command cmd2(a0: F64)
  sync command cmd3()
  sync command cmd4(a0: bool)
  sync command cmd5()
  sync command cmd6()
  sync command cmd7()
  sync command cmd8(a0: M.T4)
  param prm0: F64 default 1 id 0x0
  param prm1: F32 default 1 id 0x3
  param prm2: I8 default 1 id 0x6
  param prm3: U32 default 1 id 0x9
  param prm4: F64 default 1 id 0xC
  param prm5: F32 default 1 id 0xF
  param prm6: U32 default 1
  param prm7: I16 default 1
  param prm8: I16 default 1
  param prm9: F64 default 1 id 0x1B
  param prm10: U8 default 1
  param prm11: U32 default 1 id 0x21
  param prm12: I64 default 1
  param prm13: F64 default 1 id 0x27
  param prm14: I8 default 1 id 0x2A
  param prm15: U64 default 1
  param prm16: F64 default 1 id 0x30
  param prm17: I8 default 1
  param prm18: I16 default 1 id 0x36
  param prm19: F32 default 1
  param prm20: I16 default 1
  param prm21: I64 default 1 id 0x3F
  param prm22: I32 default 1
  param prm23: U8 default 1 id 0x45
  param prm24: F32 default 1
  param prm25: U32 default 1
  param prm26: U8 default 1
  param prm27: I8 default 1 id 0x51
  param prm28: I32 default 1 id 0x54
  param prm29: U32 default 1
  param prm30: I64 default 1
  param prm31: I32 default 1 id 0x5D
  param prm32: F32 default 1 id 0x60
  param prm33: I16 default 1
  product record rec0: M.T11
  product record rec1: U64
  product record rec2: M.A9
  product record rec3: M.A9 id 0x9
  product record rec4: M.E2
  product record rec5: S14
  product record rec6: I8
  product record rec7: F32 array
  product record rec8: K.T6 id 0x18
  product container cont0
}
module M {
active component AaC27 {
  event port eventOut
  param set port prmSetOut
  product request port productRequestOut
  command recv port cmdIn
  product get port productGetOut
  text event port textEventOut
  product send port productSendOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  time get port timeGetOut
  command resp port cmdResponseOut
  param get port prmGetOut
  telemetry port tlmOut
  product record rec2: U64 array
  output port po25: [3] M.P18
  product container cont13
  product container cont8
  sync input port pi20: [1] M.P17
  product container cont10
  product container cont11
  event ev28() severity warning low format "e"
  guarded command cmd1()
  async input port pi9: [3] M.P16
  product container cont28
  product container cont17
  product container cont15
  output port po2: [2] M.P15
  event ev2(a0: T5) severity warning low format "e {}"
  sync input port pi31: [6] M.P18
  product record rec30: I16
  product record rec20: M.E2
  output port po15: M.P17
  event ev4() severity warning low format "e"
  product record rec11: M.E2
  event ev25(a0: M.E12, a1: F64) severity diagnostic format "e {} {}"
  param prm11: I8 default 1
  event ev7(a0: U64, a1: I64) severity warning low format "e {} {}"
  event ev10(a0: M.E12, a1: M.T11) severity activity high format "e {} {}"
  output port po32: [6] M.P16
  product record rec9: U8 array
  product record rec15: M.T11
  async input port pi22: [2] M.P15
  product record rec10: K.T6
  product container cont26
  product container cont4
  product container cont6
  telemetry ch0: U64
  product container cont33
  product record rec19: I64
  product record rec4: M.AaE8
  event ev21() severity activity high format "e"
  event ev3(a0: I64, a1: S14) severity diagnostic format "e {} {}"
  event ev30(a0: S14) severity diagnostic format "e {}"
  product container cont21
  product container cont14
  product record rec31: S14
  event ev32(a0: M.A9) severity activity high format "e {}"
  event ev6(a0: M.E12, a1: M.S10) severity warning low format "e {} {}"
  param prm6: F32 default 1
  param prm10: U32 default 1
  sync input port pi0: [1] M.P16
  output port po19: M.P15
  param prm12: I16 default 1
  product record rec7: U64 array
  product container cont19
  output port po6: [6] M.P17
  product record rec0: K.T6
  output port po30: M.P16
  product record rec8: U32
  product record rec23: U64
  sync command cmd4(a0: U32, a1: string size 38)
  event ev19() severity activity high format "e"
  event ev13() severity warning low format "e"
  output port po23: [6] M.P16
  product record rec21: M.T11 array
  event ev33(a0: M.N.S7) severity diagnostic format "e {}"
  output port po27: M.P16
  event ev26() severity diagnostic format "e"
  product record rec14: U32 array
  param prm8: F32 default 1
  event ev24(a0: U16) severity warning low format "e {}"
  product record rec33: F64
  product record rec25: I8
  product container cont22
  event ev15() severity diagnostic format "e"
  async input port pi11: [6] M.P17
  async input port pi29: [2] M.P17
  event ev18(a0: bool, a1: K.T6) severity diagnostic format "e {} {}"
  event ev27(a0: bool) severity activity high format "e {}"
  param prm3: U64 default 1
  output port po21: [3] M.P18
  event ev20() severity diagnostic format "e"
  product container cont30
  sync input port pi12: [3] M.P17
  product record rec24: M.E2 array
  event ev8(a0: I32) severity diagnostic format "e {}"
  product container cont31
  product container cont27
  param prm13: F64 default 1
  param prm0: U16 default 1
  param prm4: U64 default 1
  product container cont32
  event ev23(a0: M.S10, a1: M.E2) severity warning low format "e {} {}"
  output port po13: M.P18
  event ev0(a0: U64) severity activity high format "e {}"
  product record rec1: S14 array
  output port po24: [6] M.P15
  param prm7: U32 default 1
  sync input port pi4: [1] M.P15
  product record rec12: K.T6 array
  product record rec28: M.AaE8 array
  product record rec26: I16
  product container cont29
  product container cont23
  event ev16(a0: U8) severity warning low format "e {}"
  product container cont1
  event ev5(a0: M.N.S7, a1: M.N.S7) severity diagnostic format "e {} {}"
  product container cont16
  param prm14: F32 default 1
  product record rec29: string size 4
  product container cont25
  output port po18: [6] M.P17
  async input port pi8: [2] M.P16
  param prm1: U64 default 1
  product record rec32: I32
  product container cont2
  product container cont18
  guarded input port pi3: [2] M.P15
  event ev29(a0: M.T11) severity warning low format "e {}"
  event ev17(a0: M.T4, a1: M.N.S7) severity diagnostic format "e {} {}"
  product container cont24
  async input port pi28: M.P15
  param prm5: I8 default 1
  param prm9: U16 default 1
  sync input port pi7: M.P17
  output port po14: M.P17
  param prm15: F64 default 1
  param prm2: U16 default 1
  product container cont12
  output port po10: [6] M.P17
  event ev11(a0: U32, a1: S14) severity warning low format "e {} {}"
  event ev31(a0: F32, a1: S14) severity warning low format "e {} {}"
  async input port pi1: [2] M.P17
  product record rec6: K.T6
  guarded input port pi5: [6] M.P16
  guarded command cmd0(a0: U32)
  product record rec22: I8
  product record rec27: M.T4 array
  product record rec17: F64
  event ev1() severity activity high format "e"
  sync command cmd3(a0: S14)
  event ev14(a0: M.A9, a1: M.AaE8) severity diagnostic format "e {} {}"
  product record rec18: K.T6
  event ev9() severity activity high format "e"
  product container cont5
  product record rec16: T5
  sync input port pi26: [6] M.P16
  product container cont20
  sync input port pi16: M.P15
  product record rec5: string
  event ev22() severity diagnostic format "e"
  import M.N.If24
  product container cont3
  product container cont9
  product record rec3: U64
  event ev12() severity diagnostic format "e"
  guarded input port pi17: [2] M.P15
  param prm16: I16 default 1
  product record rec13: M.T11
  product container cont7
  guarded command cmd2(a0: M.E2)
  product container cont0
}
}
module M {
module N {
instance i28: C26 base id 0x10000
}
}
module M {
topology Top30 {
  import M.N.Top29
  instance M.N.i28
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  telemetry connections instance Fx.tlmDb { M.N.i28 }
  param connections instance Fx.prmDb { M.N.i28 }
  connections G0 {
    M.N.i28.po16[0] -> M.N.i28.pi29
    M.N.i28.po17 -> M.N.i28.pi1
    M.N.i28.po5[0] -> M.N.i28.pi21[4]
    M.N.i28.po15[0] -> M.N.i28.pi21
    M.N.i28.po11 -> M.N.i28.x0i1
    M.N.i28.po26[0] -> M.N.i28.pi24
    M.N.i28.po7 -> M.N.i28.pi25
    M.N.i28.po10 -> M.N.i28.x0i1
    M.N.i28.po26 -> M.N.i28.pi24[1]
  }
}
}
