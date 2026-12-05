module M {
struct S4 { f4: M.T2, f5: I16, f10: I64, f15: I64, f19: [3] U16, f1: [2] F32, f30: I8, f6: M.T2, f0: F64, f27: M.T2, f28: [3] K.S3, f2: U16, f23: U32, f21: I32, f32: I8, f25: F32, f17: string size 25, f16: K.S3, f31: [2] U16, f18: I32, f14: F64, f20: U64, f13: M.T2, f3: U16, f11: [3] I64, f12: I32, f7: F64, f8: I16, f9: U32, f22: F32, f26: U64, f24: I64, f33: M.T2, f29: I64 }
}
module M {
struct S5 { f0: I64, f3: M.T2, f2: I8, f1: U8, f4: I16 }
}
dictionary enum AaE6: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
dictionary type T7 = U8
module M {
module N {
constant c8 = AaE6.K0
}
}
module M {
dictionary type T11 = M.S4
}
module M {
module N {
dictionary enum E14 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
}
module M {
port P17()
}
module M {
module N {
port P21()
}
}
module M {
state machine SM23 {
  action a0
  guard g0
  guard g1
  signal s0
  signal s1
  initial enter S0
  choice C0 { if g1 enter C1 else do { a0 } enter C2 }
  choice C1 { if g0 do { a0, a0 } enter C2 else enter C4 }
  choice C2 { if g1 do { a0 } enter C3 else enter S19 }
  choice C3 { if g1 enter C4 else enter S12 }
  choice C4 { if g0 do { a0, a0 } enter S0 else enter S19 }
  state S0 { on s1 enter S1
    on s0 enter S12 }
  state S1 { on s1 do { a0 } enter S2
    on s0 enter S28 }
  state S2 { on s0 do { a0 } enter S3 }
  state S3 { on s0 enter S4 }
  state S4 { on s1 enter S5
    initial enter Sub4
    state Sub4 }
  state S5 { on s0 enter S6 }
  state S6 { on s0 enter S7 }
  state S7 { on s0 do { a0, a0 } enter S8
    on s1 enter S0 }
  state S8 { on s0 enter S9
    on s1 if g1 enter C2
    initial enter Sub8
    state Sub8 }
  state S9 { on s0 do { a0 } enter S10 }
  state S10 { on s1 enter S11
    on s0 enter S27
    initial enter Sub10
    state Sub10 }
  state S11 { on s1 enter S12 }
  state S12 { on s1 enter S13
    on s0 enter S6 }
  state S13 { on s0 enter S14
    on s1 enter C2 }
  state S14 { on s1 do { a0, a0 } enter S15
    on s0 do { a0 } }
  state S15 { on s0 enter S16 }
  state S16 { on s1 enter S17 }
  state S17 { on s1 enter S18 }
  state S18 { on s1 enter S19 }
  state S19 { on s0 enter S20 }
  state S20 { on s1 do { a0, a0 } enter S21 }
  state S21 { on s1 enter S22 }
  state S22 { on s1 do { a0 } enter S23 }
  state S23 { on s1 do { a0 } enter S24 }
  state S24 { on s1 enter S25
    on s0 if g0 enter S32
    initial enter Sub24
    state Sub24 }
  state S25 { on s0 enter S26
    on s1 if g1 enter C0 }
  state S26 { on s0 do { a0 } enter S27 }
  state S27 { on s0 enter S28 }
  state S28 { on s1 do { a0 } enter S29
    on s0 do { a0 } enter C0 }
  state S29 { on s0 enter S30 }
  state S30 { on s1 enter S31 }
  state S31 { on s0 do { a0 } enter S32 }
  state S32 { on s0 enter S33 }
  state S33 { on s1 do { a0, a0 } enter C0 }
}
}
module M {
module N {
state machine SM25 {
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
  initial do { a1, a2 } enter C0
  choice C0 { if g0 enter S0 else enter S9 }
  state S0 { on s4 enter S1
    on s3 do { a0 }
    on s0 do { a2 } enter S11
    on s2 do { a0, a2 } enter S7
    on s1 if g0 enter S1
    on s5 enter C0 }
  state S1 { on s0 enter S2
    initial enter Sub1
    state Sub1 }
  state S2 { on s4 do { a2, a2 } enter S3
    on s3 do { a0 }
    initial enter Sub2
    state Sub2 }
  state S3 { on s3 enter S4
    on s0 do { a1 }
    on s2 enter S1
    on s1 do { a1 }
    on s5 do { a0 } }
  state S4 { on s0 enter S5
    on s1 if g0 enter C0
    on s2 do { a2 } enter S8
    on s4 do { a0, a1 } enter C0
    initial enter Sub4
    state Sub4 }
  state S5 { on s3 enter S6
    on s0 enter C0
    on s1 if g0 do { a1, a2 } enter S8
    on s2 do { a0 } }
  state S6 { on s1 enter S7
    on s3 enter C0
    on s0 if g0 enter C0
    on s4 do { a2 }
    on s5 enter S0 }
  state S7 { on s0 enter S8 }
  state S8 { on s4 enter S9
    on s5 do { a1 } }
  state S9 { on s0 enter S10
    on s3 enter C0
    on s1 enter S7
    on s4 enter S6 }
  state S10 { on s1 enter S11 }
  state S11 { on s3 enter C0
    on s2 enter S6
    on s0 do { a2 } enter S2
    on s5 do { a1 }
    on s1 do { a1, a1 } enter S4
    on s4 do { a0, a1 } enter S3 }
}
}
}
module K {
active component C29 {
  command resp port cmdResponseOut
  param get port prmGetOut
  product get port productGetOut
  product send port productSendOut
  time get port timeGetOut
  event port eventOut
  text event port textEventOut
  sync product recv port productRecvIn
  product request port productRequestOut
  telemetry port tlmOut
  command reg port cmdRegOut
  command recv port cmdIn
  param set port prmSetOut
  output port po0: [1] M.P17
  sync input port pi1: [2] M.P16
  output port po2: M.N.P21
  async input port pi3: [1] M.P19
  async input port pi4: [2] M.P17
  telemetry ch0: I32 id 0x0
  telemetry ch1: U8 update on change
  telemetry ch2: U8
  event ev0(a0: M.S15, a1: I32) severity warning low id 0x0 format "e {} {}"
  event ev1(a0: T7) severity warning low id 0x3 format "e {}"
  event ev2(a0: T7) severity diagnostic format "e {}"
  event ev3(a0: M.S15, a1: T7) severity warning low id 0x9 format "e {} {}"
  event ev4(a0: I64, a1: M.T2) severity diagnostic format "e {} {}"
  event ev5(a0: M.S4) severity diagnostic format "e {}"
  guarded command cmd0(a0: U8, a1: M.N.E14)
  guarded command cmd1(a0: M.T2)
  guarded command cmd2(a0: U16, a1: M.S9)
  async command cmd3(a0: I16)
  guarded command cmd4()
  sync command cmd5(a0: AaE6)
  guarded command cmd6()
  sync command cmd7(a0: I64)
  guarded command cmd8(a0: M.S5, a1: M.T2)
  sync command cmd9(a0: M.T2)
  sync command cmd10(a0: AaE6)
  sync command cmd11(a0: M.S4, a1: U64)
  async command cmd12()
  sync command cmd13(a0: I8)
  guarded command cmd14()
  guarded command cmd15(a0: T7, a1: M.S9)
  guarded command cmd16(a0: M.N.E14)
  sync command cmd17(a0: U32)
  guarded command cmd18(a0: M.N.E14)
  async command cmd19(a0: AaE6, a1: M.N.E14)
  guarded command cmd20(a0: I8)
  sync command cmd21(a0: M.T2)
  guarded command cmd22(a0: F64)
  sync command cmd23(a0: AaE6, a1: M.N.S12)
  guarded command cmd24()
  guarded command cmd25()
  sync command cmd26()
  sync command cmd27(a0: K.S3)
  sync command cmd28()
  async command cmd29(a0: I64)
  guarded command cmd30(a0: I16, a1: U16)
  async command cmd31(a0: M.S9)
  async command cmd32(a0: K.S3)
  async command cmd33()
  param prm0: I32 default 1 id 0x0
  param prm1: F32 default 1
  param prm2: U64 default 1
  param prm3: U32 default 1 id 0x9
  param prm4: I16 default 1
  param prm5: U16 default 1
  param prm6: U16 default 1
  param prm7: I64 default 1 id 0x15
  param prm8: U16 default 1 id 0x18
  param prm9: U8 default 1
  param prm10: F32 default 1 id 0x1E
  param prm11: U8 default 1 id 0x21
  param prm12: U16 default 1
  param prm13: I32 default 1
  param prm14: I8 default 1
  param prm15: F32 default 1
  param prm16: I16 default 1
  param prm17: I8 default 1
  param prm18: F32 default 1
  param prm19: U16 default 1 id 0x39
  param prm20: F64 default 1
  param prm21: U8 default 1 id 0x3F
  param prm22: I8 default 1 id 0x42
  param prm23: U32 default 1 id 0x45
  param prm24: F32 default 1 id 0x48
  param prm25: I32 default 1
  param prm26: F64 default 1
  param prm27: U64 default 1
  param prm28: U8 default 1
  param prm29: I64 default 1 id 0x57
  param prm30: U16 default 1
  param prm31: I64 default 1 id 0x5D
  param prm32: U32 default 1
  param prm33: I8 default 1 id 0x63
  product record rec0: M.N.E14 id 0x0
  product record rec1: M.S4 id 0x3
  product record rec2: F32
  product record rec3: string size 35 id 0x9
  product record rec4: I16
  product record rec5: I8 array id 0xF
  product record rec6: M.T2 array
  product record rec7: U32 id 0x15
  product record rec8: M.T2 array
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10 id 0x1E
  product container cont11
  product container cont12
  product container cont13
  product container cont14
  product container cont15
  product container cont16
  product container cont17
  product container cont18 id 0x36
  product container cont19
  product container cont20 id 0x3C
  product container cont21
  product container cont22
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25
  product container cont26 id 0x4E
  product container cont27
  product container cont28 id 0x54
  product container cont29
  product container cont30
  product container cont31 id 0x5D
  product container cont32
  product container cont33
  state machine instance smi0: M.BBSM24
  state machine instance smi1: M.N.SM22
}
}
module K {
passive component C30 {
  command resp port cmdResponseOut
  product get port productGetOut
  command recv port cmdIn
  telemetry port tlmOut
  param set port prmSetOut
  event port eventOut
  product send port productSendOut
  time get port timeGetOut
  param get port prmGetOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  text event port textEventOut
  product request port productRequestOut
  product record rec6: M.S9
  product record rec21: M.N.E14
  product record rec32: M.S15
  product container cont3
  product record rec7: K.S3 array
  param prm8: U64 default 1
  product record rec3: U32
  guarded command cmd11()
  product record rec1: M.N.S12
  param prm7: U32 default 1
  telemetry ch19: M.N.E14
  product record rec19: string size 15
  output port po0: [1] M.P19
  product record rec26: M.S9
  telemetry ch17: M.N.S12 update on change
  guarded command cmd9(a0: M.S15, a1: I16)
  sync command cmd7()
  telemetry ch29: U64 update on change
  product record rec17: M.S9
  guarded command cmd1(a0: I16)
  product record rec23: M.T2 array
  telemetry ch12: M.S9 update on change
  product record rec8: I64
  event ev4(a0: M.N.E14, a1: T7) severity activity high format "e {} {}"
  telemetry ch16: U32
  param prm1: F32 default 1
  telemetry ch7: F32
  product container cont0
  telemetry ch31: M.T11 update on change
  guarded command cmd4(a0: M.S9)
  event ev2(a0: M.S9) severity diagnostic format "e {}"
  telemetry ch2: U8 update on change
  event ev0(a0: I64) severity diagnostic format "e {}"
  telemetry ch26: U8 update on change
  product record rec30: M.N.S12
  product record rec13: M.N.S12
  param prm3: U32 default 1
  telemetry ch13: U32
  product record rec4: M.N.E14
  event ev3(a0: M.S4) severity diagnostic format "e {}"
  product record rec5: F64
  telemetry ch27: I32 update on change
  product record rec18: U64
  param prm2: F64 default 1
  telemetry ch0: U32 update on change
  telemetry ch20: M.S4
  telemetry ch4: M.S4 update on change
  param prm11: U64 default 1
  telemetry ch10: U8 update on change
  guarded command cmd2(a0: K.S3, a1: K.S3)
  product record rec22: U64
  product record rec12: AaE6
  product record rec29: I16
  param prm9: I16 default 1
  product record rec27: M.S4
  sync command cmd3()
  telemetry ch25: M.N.S12 update on change
  telemetry ch28: M.N.S12 update on change
  telemetry ch3: string size 28 update on change
  telemetry ch21: M.T11
  event ev1(a0: I64) severity warning low format "e {}"
  telemetry ch18: string size 36
  param prm0: U32 default 1
  telemetry ch9: K.S3 update on change
  param prm4: U8 default 1
  sync command cmd0(a0: K.S3, a1: M.S9)
  product container cont2
  product record rec0: F64
  telemetry ch30: I64 update on change
  telemetry ch23: AaE6
  product container cont4
  product record rec2: I32
  product record rec11: U16
  sync command cmd8(a0: M.N.S12, a1: AaE6)
  telemetry ch14: F32 update on change
  param prm6: I64 default 1
  guarded command cmd10(a0: I64, a1: M.S9)
  telemetry ch22: I64
  telemetry ch6: I16
  product container cont1
  telemetry ch8: M.N.S12 update on change
  product record rec9: M.T11
  product record rec31: K.S3 array
  product record rec24: M.N.E14
  telemetry ch24: M.S5
  guarded command cmd5(a0: bool)
  telemetry ch32: M.N.E14
  product record rec20: I32
  product record rec25: M.N.S12
  product record rec14: U32
  product record rec33: M.T11 array
  telemetry ch15: I64
  telemetry ch5: M.T2
  product record rec10: U64
  product record rec16: string size 15 array
  telemetry ch1: I16 update on change
  product record rec28: M.T2
  param prm5: I32 default 1
  product record rec15: M.N.S12
  guarded command cmd6(a0: I8, a1: T7)
  param prm10: I16 default 1
  telemetry ch11: M.N.E14
}
}
module M {
queued component BBC31 {
  command resp port cmdResponseOut
  product send port productSendOut
  param set port prmSetOut
  product request port productRequestOut
  telemetry port tlmOut
  product get port productGetOut
  command recv port cmdIn
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  param get port prmGetOut
  async input port pi0: [3] M.N.P21
  guarded input port pi1: [3] M.P20
  output port po2: M.P20
  output port po3: [6] M.P17
  sync input port pi4: [1] M.P20
  output port po5: M.P19
  async input port pi6: M.P19
  output port po7: [2] M.N.P21
  output port po8: [6] M.P18
  output port po9: M.P19
  guarded input port pi10: M.P18
  output port po11: [6] M.P16
  sync input port pi12: M.P18
  sync input port pi13: M.P18
  output port po14: [3] M.P16
  async input port pi15: M.P18
  async input port pi16: [6] M.P19
  sync input port pi17: M.P18
  output port po18: [2] M.N.P21
  sync input port pi19: [3] M.P17
  async input port pi20: M.P18
  output port po21: [3] M.P18
  sync input port pi22: [6] M.P19
  output port po23: [2] M.N.P21
  async input port pi24: [1] M.P16
  sync input port pi25: M.P20
  async input port pi26: [6] M.P18
  async input port pi27: [3] M.P19
  output port po28: M.P20
  output port po29: [6] M.P19
  guarded input port pi30: [1] M.P17
  output port po31: [6] M.P19
  output port po32: [1] M.P18
  output port po33: M.P17
  telemetry ch0: U16 id 0x0 update on change
  telemetry ch1: U32 id 0x3 update on change
  telemetry ch2: I8 id 0x6 update on change
  telemetry ch3: U32 id 0x9
  telemetry ch4: M.S9 update on change
  telemetry ch5: M.N.S12 update on change
  telemetry ch6: M.S15 update on change
  telemetry ch7: M.N.S12 id 0x15 update on change
  telemetry ch8: M.T11 update on change
  telemetry ch9: M.T11
  telemetry ch10: I64 id 0x1E
  telemetry ch11: M.N.E14 id 0x21
  telemetry ch12: F32 update on change
  telemetry ch13: I32 id 0x27 update on change
  telemetry ch14: I32 update on change
  telemetry ch15: I64
  telemetry ch16: U64 id 0x30
  telemetry ch17: I8 id 0x33 update on change
  telemetry ch18: I32 update on change
  telemetry ch19: U64 id 0x39 update on change
  telemetry ch20: F32 id 0x3C update on change
  telemetry ch21: U32 id 0x3F update on change
  telemetry ch22: F64 update on change
  telemetry ch23: I16 id 0x45 update on change
  telemetry ch24: F64 id 0x48 update on change
  telemetry ch25: U8 id 0x4B
  telemetry ch26: U16 update on change
  telemetry ch27: U8
  telemetry ch28: I32 id 0x54
  telemetry ch29: U64 id 0x57 update on change
  telemetry ch30: U8 update on change
  telemetry ch31: U8 id 0x5D
  telemetry ch32: K.S3 id 0x60
  telemetry ch33: M.S15 update on change
  event ev0(a0: M.S9, a1: I32) severity warning low id 0x0 format "e {} {}"
  event ev1() severity activity high format "e"
  event ev2() severity warning low id 0x6 format "e"
  event ev3(a0: AaE6, a1: K.S3) severity warning low format "e {} {}"
  event ev4(a0: M.T11, a1: F64) severity diagnostic format "e {} {}"
  event ev5(a0: M.N.S12) severity warning low id 0xF format "e {}"
  event ev6() severity diagnostic id 0x12 format "e"
  event ev7(a0: U16, a1: string) severity diagnostic id 0x15 format "e {} {}"
  event ev8() severity diagnostic id 0x18 format "e"
  event ev9(a0: F32, a1: M.S15) severity activity high id 0x1B format "e {} {}"
  event ev10(a0: M.T2, a1: U32) severity warning low id 0x1E format "e {} {}"
  event ev11() severity warning low id 0x21 format "e"
  event ev12(a0: I32, a1: AaE6) severity activity high format "e {} {}"
  event ev13(a0: M.N.S12) severity warning low id 0x27 format "e {}"
  event ev14(a0: M.N.S12, a1: M.T11) severity warning low format "e {} {}"
  event ev15() severity activity high id 0x2D format "e"
  event ev16(a0: T7, a1: M.S4) severity diagnostic id 0x30 format "e {} {}"
  event ev17() severity warning low id 0x33 format "e"
  event ev18(a0: M.T2, a1: string size 22) severity diagnostic format "e {} {}"
  event ev19(a0: M.N.S12) severity diagnostic format "e {}"
  event ev20(a0: M.T2) severity activity high id 0x3C format "e {}"
  event ev21(a0: M.T2) severity activity high id 0x3F format "e {}"
  event ev22(a0: M.T11) severity warning low id 0x42 format "e {}"
  event ev23() severity activity high id 0x45 format "e"
  event ev24(a0: T7, a1: M.S15) severity activity high id 0x48 format "e {} {}"
  event ev25() severity diagnostic id 0x4B format "e"
  event ev26(a0: T7, a1: T7) severity diagnostic id 0x4E format "e {} {}"
  event ev27(a0: string size 2, a1: T7) severity activity high id 0x51 format "e {} {}"
  event ev28() severity activity high id 0x54 format "e"
  event ev29(a0: M.S5) severity diagnostic format "e {}"
  event ev30(a0: I16) severity activity high id 0x5A format "e {}"
  event ev31() severity warning low id 0x5D format "e"
  event ev32(a0: M.T11) severity activity high id 0x60 format "e {}"
  event ev33(a0: string, a1: AaE6) severity activity high format "e {} {}"
  async command cmd0() opcode 0x1
  guarded command cmd1(a0: bool, a1: M.N.S12)
  async command cmd2(a0: I16, a1: I16) opcode 0x7
  async command cmd3(a0: F64)
  guarded command cmd4(a0: M.T11, a1: I64)
  guarded command cmd5(a0: AaE6, a1: I64)
  sync command cmd6() opcode 0x13
  sync command cmd7(a0: I8)
  sync command cmd8(a0: I16)
  sync command cmd9(a0: M.S4, a1: string size 25) opcode 0x1C
  async command cmd10(a0: U64, a1: bool) opcode 0x1F
  async command cmd11(a0: M.S9, a1: U16) opcode 0x22
  guarded command cmd12() opcode 0x25
  async command cmd13(a0: M.T2, a1: K.S3)
  sync command cmd14()
  async command cmd15(a0: I32, a1: M.N.S12)
  sync command cmd16()
  guarded command cmd17(a0: F64, a1: M.T11)
  sync command cmd18(a0: F32, a1: M.N.E14) opcode 0x37
  guarded command cmd19(a0: string) opcode 0x3A
  sync command cmd20(a0: M.N.S12)
  sync command cmd21(a0: I8, a1: U8)
  sync command cmd22(a0: M.T2) opcode 0x43
  async command cmd23() opcode 0x46
  async command cmd24(a0: bool, a1: U8)
  guarded command cmd25(a0: M.N.E14)
  guarded command cmd26()
  guarded command cmd27(a0: M.S15, a1: U64)
  guarded command cmd28(a0: U8)
  sync command cmd29(a0: U16) opcode 0x58
  guarded command cmd30(a0: M.S5) opcode 0x5B
  sync command cmd31(a0: M.S15) opcode 0x5E
  sync command cmd32() opcode 0x61
  sync command cmd33(a0: M.N.E14)
  param prm0: U32 default 1 id 0x0
  param prm1: U16 default 1 id 0x3
  param prm2: U64 default 1
  param prm3: F64 default 1
  param prm4: I32 default 1
  param prm5: I64 default 1
  param prm6: U64 default 1 id 0x12
  param prm7: I64 default 1 id 0x15
  param prm8: F32 default 1
  param prm9: I64 default 1 id 0x1B
  param prm10: F64 default 1 id 0x1E
  param prm11: I32 default 1
  param prm12: F32 default 1
  param prm13: I8 default 1
  param prm14: I32 default 1
  param prm15: U8 default 1
  param prm16: I16 default 1
  param prm17: U64 default 1 id 0x33
  param prm18: U64 default 1 id 0x36
  param prm19: U64 default 1
  param prm20: U64 default 1 id 0x3C
  param prm21: U16 default 1 id 0x3F
  param prm22: U64 default 1 id 0x42
  param prm23: F64 default 1
  param prm24: F64 default 1
  param prm25: U32 default 1 id 0x4B
  param prm26: I64 default 1 id 0x4E
  param prm27: I8 default 1
  param prm28: U16 default 1
  param prm29: U16 default 1 id 0x57
  param prm30: U16 default 1
  param prm31: I32 default 1 id 0x5D
  param prm32: U64 default 1 id 0x60
  param prm33: F64 default 1
  product record rec0: M.N.E14
  product record rec1: F32 array id 0x3
  product record rec2: U8 id 0x6
  product record rec3: M.T11 id 0x9
  product record rec4: I8
  product record rec5: M.T2 array
  product record rec6: T7 id 0x12
  product record rec7: string
  product record rec8: string size 28 array id 0x18
  product record rec9: U32 array id 0x1B
  product record rec10: M.S15
  product record rec11: M.N.E14
  product record rec12: I16
  product record rec13: M.S9 id 0x27
  product record rec14: U64
  product record rec15: T7
  product record rec16: I64 id 0x30
  product record rec17: string id 0x33
  product record rec18: M.T11
  product record rec19: I8 array
  product record rec20: AaE6
  product record rec21: T7 id 0x3F
  product record rec22: M.S9 id 0x42
  product record rec23: U64
  product record rec24: M.S15 array
  product record rec25: M.N.E14 array
  product record rec26: M.S15 array id 0x4E
  product record rec27: M.N.S12 id 0x51
  product record rec28: U64 id 0x54
  product record rec29: U64 id 0x57
  product record rec30: bool id 0x5A
  product record rec31: K.S3 id 0x5D
  product record rec32: U32 id 0x60
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  state machine instance smi0: M.BBSM24
  state machine instance smi1: M.N.SM25
  state machine instance smi2: M.SM23
  state machine instance smi3: M.SM23
  state machine instance smi4: M.SM23
  state machine instance smi5: M.N.SM22
}
}
module M {
passive component C33 {
  product request port productRequestOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  command recv port cmdIn
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  param set port prmSetOut
  text event port textEventOut
  event port eventOut
  product get port productGetOut
  product send port productSendOut
  guarded input port pi0: [6] M.P19
  sync input port pi1: [2] M.P20
  output port po2: [2] M.P17
  output port po3: [6] M.P18
  telemetry ch0: I64 id 0x0
  telemetry ch1: U8
  telemetry ch2: M.S5 update on change
  telemetry ch3: I16 update on change
  telemetry ch4: M.T11 id 0xC update on change
  telemetry ch5: I8 id 0xF update on change
  telemetry ch6: F32 update on change
  telemetry ch7: M.S4 id 0x15 update on change
  telemetry ch8: U32
  telemetry ch9: I16 id 0x1B update on change
  telemetry ch10: I64 id 0x1E update on change
  telemetry ch11: I64
  telemetry ch12: I8 update on change
  telemetry ch13: M.S5 id 0x27
  telemetry ch14: I8 update on change
  telemetry ch15: U16 id 0x2D
  telemetry ch16: I8 update on change
  telemetry ch17: U8
  telemetry ch18: I32 update on change
  telemetry ch19: K.S3 update on change
  telemetry ch20: U16 update on change
  telemetry ch21: M.N.S12
  telemetry ch22: I16
  telemetry ch23: M.N.S12 id 0x45
  telemetry ch24: M.S4 update on change
  telemetry ch25: I32 id 0x4B update on change
  telemetry ch26: M.T2 id 0x4E
  telemetry ch27: I16
  telemetry ch28: U32 update on change
  telemetry ch29: U32
  telemetry ch30: U32 id 0x5A update on change
  telemetry ch31: I16 id 0x5D update on change
  telemetry ch32: U8
  telemetry ch33: I64 update on change
  event ev0() severity warning low format "e"
  event ev1(a0: M.S15) severity warning low id 0x3 format "e {}"
  event ev2(a0: M.N.S12) severity warning low id 0x6 format "e {}"
  event ev3() severity warning low format "e"
  event ev4(a0: M.S15) severity activity high format "e {}"
  event ev5(a0: M.S4) severity warning low id 0xF format "e {}"
  event ev6(a0: U64) severity warning low format "e {}"
  event ev7(a0: M.T2, a1: T7) severity diagnostic id 0x15 format "e {} {}"
  event ev8(a0: T7) severity diagnostic id 0x18 format "e {}"
  event ev9() severity diagnostic format "e"
  event ev10(a0: F32) severity diagnostic format "e {}"
  event ev11() severity diagnostic id 0x21 format "e"
  event ev12() severity warning low id 0x24 format "e"
  event ev13(a0: M.S15, a1: M.N.S12) severity diagnostic id 0x27 format "e {} {}"
  event ev14(a0: M.S4) severity warning low id 0x2A format "e {}"
  event ev15(a0: M.S5) severity diagnostic format "e {}"
  event ev16() severity activity high format "e"
  event ev17() severity warning low id 0x33 format "e"
  event ev18(a0: M.S15, a1: U16) severity diagnostic format "e {} {}"
  event ev19(a0: I64, a1: M.N.E14) severity warning low format "e {} {}"
  event ev20(a0: M.T2, a1: M.S15) severity diagnostic id 0x3C format "e {} {}"
  event ev21(a0: M.T2) severity activity high id 0x3F format "e {}"
  event ev22() severity diagnostic id 0x42 format "e"
  event ev23(a0: U64, a1: M.T2) severity activity high id 0x45 format "e {} {}"
  event ev24() severity warning low id 0x48 format "e"
  event ev25(a0: M.S5, a1: string) severity activity high format "e {} {}"
  event ev26(a0: I32) severity warning low id 0x4E format "e {}"
  event ev27(a0: T7) severity warning low id 0x51 format "e {}"
  event ev28(a0: M.N.S12, a1: F64) severity activity high format "e {} {}"
  event ev29() severity diagnostic id 0x57 format "e"
  event ev30(a0: I64) severity diagnostic id 0x5A format "e {}"
  event ev31() severity warning low id 0x5D format "e"
  event ev32(a0: I32, a1: F64) severity activity high format "e {} {}"
  event ev33(a0: M.T2) severity activity high format "e {}"
  guarded command cmd0(a0: M.T11, a1: I16)
  sync command cmd1(a0: I8)
  guarded command cmd2(a0: M.S4, a1: M.S4)
  guarded command cmd3(a0: I32)
  sync command cmd4(a0: M.T11)
  sync command cmd5(a0: M.S4, a1: I32)
  sync command cmd6()
  param prm0: F32 default 1
  param prm1: U32 default 1
  param prm2: U8 default 1 id 0x6
  param prm3: F32 default 1 id 0x9
  param prm4: I16 default 1
  param prm5: I32 default 1
  param prm6: U16 default 1 id 0x12
  param prm7: I32 default 1 id 0x15
  param prm8: U16 default 1
  param prm9: I32 default 1 id 0x1B
  param prm10: I8 default 1 id 0x1E
  param prm11: U16 default 1
  param prm12: U32 default 1 id 0x24
  param prm13: I16 default 1 id 0x27
  param prm14: U32 default 1 id 0x2A
  param prm15: U64 default 1
  param prm16: U16 default 1 id 0x30
  param prm17: F32 default 1
  param prm18: F32 default 1
  param prm19: I64 default 1 id 0x39
  param prm20: I64 default 1
  param prm21: F32 default 1
  param prm22: F64 default 1 id 0x42
  param prm23: I64 default 1 id 0x45
  param prm24: I64 default 1 id 0x48
  param prm25: I64 default 1
  param prm26: I32 default 1 id 0x4E
  param prm27: F64 default 1 id 0x51
  param prm28: I64 default 1 id 0x54
  param prm29: U64 default 1 id 0x57
  param prm30: U16 default 1 id 0x5A
  param prm31: I16 default 1
  param prm32: I16 default 1
  param prm33: U32 default 1
  product record rec0: U16 id 0x0
  product record rec1: M.S15 id 0x3
  product record rec2: I32
  product record rec3: T7 array
  product record rec4: M.S9 id 0xC
  product record rec5: M.S9 array id 0xF
  product record rec6: U32 id 0x12
  product record rec7: M.N.S12 id 0x15
  product record rec8: M.S4 id 0x18
  product record rec9: M.S9 array id 0x1B
  product record rec10: M.N.S12 id 0x1E
  product record rec11: U64 array id 0x21
  product record rec12: M.S4 id 0x24
  product record rec13: I64
  product record rec14: T7 array id 0x2A
  product record rec15: I32
  product record rec16: U32 array id 0x30
  product record rec17: I64 id 0x33
  product record rec18: K.S3
  product record rec19: I16 id 0x39
  product record rec20: F32
  product record rec21: M.T2 id 0x3F
  product record rec22: M.S9
  product record rec23: AaE6 id 0x45
  product record rec24: U16 array id 0x48
  product record rec25: T7 id 0x4B
  product record rec26: M.N.S12 id 0x4E
  product record rec27: U16 id 0x51
  product record rec28: T7 id 0x54
  product record rec29: M.N.E14
  product record rec30: T7 array id 0x5A
  product record rec31: bool id 0x5D
  product record rec32: M.S15 array
  product record rec33: M.S4 id 0x63
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  product container cont9
  product container cont10 id 0x1E
  product container cont11
  product container cont12 id 0x24
  product container cont13
  product container cont14
  product container cont15
  product container cont16
  product container cont17 id 0x33
  product container cont18
  product container cont19 id 0x39
  product container cont20
  product container cont21
  product container cont22 id 0x42
  product container cont23
  product container cont24 id 0x48
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27
  product container cont28 id 0x54
  product container cont29
  product container cont30
  product container cont31
  product container cont32
  product container cont33
  match po2 with pi1
  match po3 with pi0
}
}
module M {
instance i34: M.BBC31 base id 0x10000 queue size 10
}
module M {
module N {
instance i35: K.C30 base id 0x20000
}
}
module M {
instance i36: K.C29 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module M {
instance i38: K.C30 base id 0x50000
}
include "inc.fppi"
module M {
deployment topology Top49 {
  instance M.i38
  instance K.i41
  instance M.i40
  instance K.i39
  instance M.i36
  instance M.i37
  instance M.i42
  instance M.N.i35
  instance M.i34
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.i38.ch9
      M.i38.ch24
      M.i38.ch8
      K.i39.ch18
      M.i42.ch20
      M.i42.ch27
      M.i40.ch14
      M.i42.ch10
      M.N.i35.ch16
      M.N.i35.ch9
      M.i42.ch0
      M.i34.ch17
      M.i40.ch2
      K.i41.ch2
      M.i40.ch10
      K.i39.ch19
      M.i34.ch9
      M.i34.ch12
      M.i42.ch4
      M.N.i35.ch2
      M.i34.ch17
    }
    packet Pk1 id 2 group 2 {
      M.i40.ch13
      M.i42.ch8
      M.i34.ch15
      M.N.i35.ch24
      M.i37.ch1
      M.i38.ch22
      M.i38.ch14
      M.i40.ch25
      M.N.i35.ch31
      M.i42.ch22
      M.N.i35.ch11
      M.i42.ch29
      M.i34.ch4
      M.N.i35.ch4
      M.i40.ch6
      M.i42.ch19
      M.i42.ch7
      M.N.i35.ch25
      M.i38.ch1
      M.N.i35.ch5
    }
    packet Pk2 group 1 {
      M.i34.ch10
      M.i42.ch5
      M.i38.ch32
      M.N.i35.ch1
      M.i34.ch7
      M.i34.ch33
      M.i42.ch18
      M.N.i35.ch14
      M.i38.ch0
      M.i40.ch31
      M.i34.ch16
      K.i39.ch9
      M.N.i35.ch22
      K.i39.ch24
      K.i41.ch3
      K.i39.ch5
      M.N.i35.ch27
      M.i38.ch18
      K.i39.ch22
      M.i40.ch8
    }
    packet Pk3 group 2 {
      K.i39.ch12
      M.i34.ch8
      M.i34.ch18
      M.N.i35.ch13
      M.i34.ch6
      K.i41.ch0
      K.i39.ch27
      M.i34.ch28
      M.i42.ch17
      K.i39.ch29
      M.i38.ch25
      M.i38.ch17
      M.i34.ch13
      M.i42.ch6
      K.i39.ch17
      M.i38.ch21
      M.i34.ch27
      M.i40.ch26
      M.N.i35.ch8
      K.i39.ch8
    }
    packet Pk4 id 8 group 0 {
      M.i34.ch30
      K.i39.ch11
      K.i39.ch21
      K.i39.ch23
      M.i34.ch5
      M.N.i35.ch23
      M.N.i35.ch7
      M.i38.ch29
      M.i34.ch31
      M.i42.ch9
      M.i42.ch28
      M.i38.ch10
      M.i42.ch21
      M.i36.ch0
      M.i40.ch16
      M.i42.ch24
      M.N.i35.ch29
      M.i38.ch27
      M.i40.ch12
      M.i40.ch22
    }
    packet Pk5 id 10 group 3 {
      M.i38.ch4
      M.i40.ch9
      M.i38.ch13
      M.N.i35.ch10
      M.N.i35.ch21
      K.i39.ch13
      M.i34.ch0
      M.N.i35.ch12
      M.i40.ch24
      M.i40.ch21
      M.i38.ch12
      M.i34.ch11
      M.i37.ch2
      K.i41.ch1
      M.i38.ch15
      M.i42.ch14
      K.i41.ch5
      K.i39.ch1
      M.i40.ch17
      M.i40.ch4
    }
    packet Pk6 group 3 {
      M.N.i35.ch0
      K.i39.ch4
      M.i40.ch3
      M.i40.ch23
      K.i39.ch6
      M.i34.ch29
      M.N.i35.ch15
      M.N.i35.ch17
      M.i42.ch2
      K.i39.ch32
      M.i34.ch26
      M.i37.ch0
      M.i40.ch5
      K.i39.ch7
      K.i39.ch16
      M.i40.ch28
      M.N.i35.ch32
      M.i38.ch20
      M.i42.ch26
      K.i39.ch31
    }
    packet Pk7 id 14 group 0 {
      M.i40.ch0
      M.i42.ch11
      K.i39.ch26
      M.i38.ch28
      M.i42.ch16
      M.i38.ch3
      M.i38.ch30
      K.i39.ch15
      M.i34.ch1
      M.i42.ch25
      M.i40.ch1
      K.i39.ch30
      M.i40.ch27
      M.i38.ch26
      M.i34.ch21
      M.N.i35.ch18
      M.N.i35.ch6
      M.N.i35.ch28
      M.i40.ch29
      M.i34.ch32
    }
    packet Pk8 id 16 group 3 {
      M.i40.ch15
      M.i34.ch24
      M.i42.ch32
      M.i40.ch20
      M.i34.ch25
      M.i34.ch23
      M.i42.ch23
      M.i38.ch16
      M.i34.ch22
      M.i34.ch20
      K.i39.ch25
      M.i38.ch6
      M.N.i35.ch30
      M.N.i35.ch20
      M.i42.ch12
      M.i42.ch13
      M.i40.ch19
      M.i40.ch7
      K.i39.ch20
      M.i34.ch19
    }
  } omit {
    M.i38.ch11
    M.i40.ch11
    K.i39.ch0
    M.i34.ch3
    M.i42.ch30
    K.i41.ch4
    K.i39.ch28
    M.i42.ch1
    M.i34.ch2
    M.i38.ch7
    M.i38.ch31
    M.i40.ch18
    M.N.i35.ch19
    M.N.i35.ch26
    M.i38.ch2
    M.i36.ch1
    M.i34.ch14
    M.i38.ch19
    M.i42.ch15
    M.i40.ch32
    K.i39.ch2
    M.i42.ch31
    M.i42.ch3
    M.i38.ch5
    M.i38.ch23
    K.i39.ch14
    M.N.i35.ch3
    M.i40.ch30
    M.i36.ch2
    K.i39.ch3
    K.i39.ch10
  }
}
}
