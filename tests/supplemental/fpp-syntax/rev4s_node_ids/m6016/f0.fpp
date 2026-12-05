constant c2 = 26
module M {
module N {
constant c5 = 5
}
}
dictionary struct S6 { f13: I64, f2: F32, f5: I16, f32: T4, f25: [2] F64, f10: M.N.S3, f18: M.N.S3, f20: I64, f21: [2] U8, f0: U32, f33: I64, f4: I32, f22: I64, f9: string size 39, f15: I8, f26: I8, f6: U64, f1: T4, f16: U16, f31: I64, f28: T4, f27: I16, f11: I32, f17: I8, f24: U32, f23: [3] I64, f7: I16, f19: U16, f30: bool, f14: U64, f12: T4, f8: F32, f29: bool, f3: F32 }
module M {
constant c7 = [0, 1, 2, 3]
}
module M {
module N {
dictionary constant c8 = M.N.c5
}
}
module K {
port P9(a0: S6, a1: S6)
}
port P11(a0: F64)
module M {
interface If16 {
  output port x1o0: [6] P11
  output port x1o1: [2] P11
  output port x1o2: M.P10
  output port x1o3: K.P9
  guarded input port x1i4: [3] K.P9
  sync input port x1i5: [6] M.P13
  sync input port x1i6: P11
  output port x1o7: [2] M.P10
  output port x1o8: K.P9
  guarded input port x1i9: [3] M.P13
  output port x1o10: [1] M.P13
  guarded input port x1i11: [3] P11
  sync input port x1i12: [2] K.P9
  output port x1o13: [3] K.P9
  output port x1o14: M.N.P12
  guarded input port x1i15: [2] M.P10
  sync input port x1i16: [2] P11
  output port x1o17: [6] P11
  output port x1o18: [2] K.P9
  output port x1o19: [6] M.P10
  output port x1o20: [1] P11
  output port x1o21: P11
  sync input port x1i22: [6] K.P9
  output port x1o23: [2] K.P9
  sync input port x1i24: [2] M.P10
  sync input port x1i25: [6] P11
  output port x1o26: [1] P11
  output port x1o27: [1] M.P13
  output port x1o28: K.P9
  guarded input port x1i29: [6] P11
  output port x1o30: M.P10
  guarded input port x1i31: [2] M.P13
  guarded input port x1i32: [3] M.N.P12
  output port x1o33: P11
}
}
module M {
interface If15 {
  output port x0o0: [6] P11
  output port x0o1: [2] K.P9
  output port x0o2: [6] K.P9
  sync input port x0i3: [2] P11
  sync input port x0i4: K.P9
  sync input port x0i5: [1] K.P9
  output port x0o6: M.P10
  output port x0o7: M.N.P12
  sync input port x0i8: [2] K.P9
  guarded input port x0i9: [3] K.P9
  output port x0o10: [3] M.P13
  output port x0o11: [6] M.N.P12
  guarded input port x0i12: [6] M.N.P12
  sync input port x0i13: [1] P11
  guarded input port x0i14: [6] M.P10
  sync input port x0i15: [3] K.P9
  sync input port x0i16: P11
  sync input port x0i17: [2] K.P9
  output port x0o18: [6] M.N.P12
  guarded input port x0i19: [6] K.P9
  output port x0o20: P11
  guarded input port x0i21: K.P9
  sync input port x0i22: [2] K.P9
  output port x0o23: [2] M.N.P12
  output port x0o24: M.N.P12
  guarded input port x0i25: [3] M.P13
  output port x0o26: [2] M.P10
  output port x0o27: [3] M.P13
  output port x0o28: M.P10
  sync input port x0i29: [6] M.P13
  sync input port x0i30: M.P10
  guarded input port x0i31: M.P13
  guarded input port x0i32: [6] M.P10
  sync input port x0i33: [3] K.P9
}
}
module M {
interface If19 {
  sync input port x4i0: [6] K.P9
  guarded input port x4i1: M.P10
  sync input port x4i2: M.N.P12
  guarded input port x4i3: M.N.P12
  output port x4o4: [3] M.P13
  sync input port x4i5: [2] M.P10
  output port x4o6: [1] P11
  sync input port x4i7: [3] P11
  output port x4o8: M.P10
  guarded input port x4i9: K.P9
  sync input port x4i10: [3] M.P10
  guarded input port x4i11: [6] M.P10
  sync input port x4i12: [1] P11
  output port x4o13: [2] M.N.P12
  guarded input port x4i14: [2] M.P13
  output port x4o15: M.P10
  output port x4o16: [3] P11
  guarded input port x4i17: P11
  output port x4o18: M.P13
  output port x4o19: M.N.P12
  output port x4o20: M.N.P12
  sync input port x4i21: [6] K.P9
  output port x4o22: K.P9
  output port x4o23: [6] K.P9
  sync input port x4i24: [1] K.P9
  output port x4o25: [2] M.N.P12
  guarded input port x4i26: [3] P11
  output port x4o27: M.P13
  guarded input port x4i28: [6] M.P13
  output port x4o29: [3] P11
  guarded input port x4i30: [3] M.P10
  output port x4o31: [3] M.N.P12
  guarded input port x4i32: [6] P11
  output port x4o33: M.P13
}
}
module K {
interface If20 {
  output port x5o0: M.P10
  output port x5o1: K.P9
  import M.N.If18
}
}
module M {
queued component C21 {
  sync product recv port productRecvIn
  product request port productRequestOut
  time get port timeGetOut
  text event port textEventOut
  command recv port cmdIn
  command reg port cmdRegOut
  telemetry port tlmOut
  product get port productGetOut
  product send port productSendOut
  param get port prmGetOut
  event port eventOut
  command resp port cmdResponseOut
  param set port prmSetOut
  output port po0: [6] K.P9
  output port po1: [3] M.P10
  guarded input port pi2: [3] M.P13
  async input port pi3: [6] K.P9
  output port po4: [6] P11
  async input port pi5: K.P9
  import M.If19
  import M.If16
  telemetry ch0: I16 update on change
  telemetry ch1: I16 update on change
  telemetry ch2: I16 id 0x6
  telemetry ch3: S1 update on change
  telemetry ch4: S6 id 0xC
  telemetry ch5: T4 update on change
  telemetry ch6: F32
  telemetry ch7: I8 id 0x15 update on change
  telemetry ch8: S6 id 0x18
  telemetry ch9: U32 id 0x1B
  telemetry ch10: I16 id 0x1E
  telemetry ch11: S6
  telemetry ch12: F32 id 0x24
  telemetry ch13: S1 id 0x27 update on change
  telemetry ch14: I32 id 0x2A
  telemetry ch15: bool id 0x2D
  telemetry ch16: U16 update on change
  event ev0(a0: M.N.S3, a1: S6) severity activity high format "e {} {}"
  event ev1(a0: M.N.S3) severity warning low format "e {}"
  event ev2() severity diagnostic id 0x6 format "e"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4(a0: M.N.S3, a1: M.N.S3) severity warning low format "e {} {}"
  event ev5(a0: U32, a1: T4) severity activity high id 0xF format "e {} {}"
  event ev6() severity diagnostic format "e"
  event ev7(a0: S1) severity activity high id 0x15 format "e {}"
  event ev8(a0: S1, a1: T4) severity warning low format "e {} {}"
  event ev9(a0: S6, a1: bool) severity warning low id 0x1B format "e {} {}"
  event ev10(a0: M.N.S3) severity activity high id 0x1E format "e {}"
  event ev11(a0: string, a1: S6) severity diagnostic format "e {} {}"
  async command cmd0(a0: F32)
  guarded command cmd1(a0: T4, a1: S1)
  guarded command cmd2(a0: S6)
  async command cmd3(a0: F64, a1: U64)
  guarded command cmd4()
  guarded command cmd5(a0: S1, a1: S6)
  sync command cmd6(a0: T4)
  guarded command cmd7(a0: S1, a1: U32)
  async command cmd8(a0: M.N.S3)
  param prm0: I16 default 1 id 0x0
  param prm1: F64 default 1
  param prm2: I16 default 1 id 0x6
  param prm3: I16 default 1 id 0x9
  param prm4: F32 default 1 id 0xC
  product record rec0: F32 id 0x0
  product record rec1: I32 id 0x3
  product record rec2: bool
  product record rec3: F64 array
  product record rec4: T4 id 0xC
  product record rec5: I16
  product record rec6: I64
  product record rec7: S6
  product record rec8: I8
  product record rec9: S6
  product record rec10: S6
  product record rec11: T4
  product record rec12: M.N.S3
  product record rec13: S6
  product record rec14: T4
  product record rec15: T4
  product record rec16: M.N.S3
  product record rec17: M.N.S3
  product record rec18: F64 id 0x36
  product record rec19: U32
  product record rec20: U16 array id 0x3C
  product record rec21: S6 array id 0x3F
  product record rec22: S1
  product record rec23: S1
  product record rec24: M.N.S3 array id 0x48
  product record rec25: S6 id 0x4B
  product record rec26: S6 array
  product record rec27: M.N.S3 id 0x51
  product record rec28: U64 array id 0x54
  product record rec29: I32 array id 0x57
  product record rec30: F32 array id 0x5A
  product record rec31: I16 array
  product record rec32: U32 array
  product record rec33: T4
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5 id 0xF
  product container cont6
  product container cont7
  product container cont8
  product container cont9
  product container cont10
  product container cont11
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14
  product container cont15
  product container cont16 id 0x30
  internal port ip0(a0: T4, a1: T4)
}
}
module M {
queued component C23 {
  param set port prmSetOut
  product get port productGetOut
  product send port productSendOut
  command resp port cmdResponseOut
  product request port productRequestOut
  text event port textEventOut
  command recv port cmdIn
  param get port prmGetOut
  time get port timeGetOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  event port eventOut
  command reg port cmdRegOut
  sync input port pi0: [6] M.N.P12
  output port po1: M.P13
  output port po2: [2] K.P9
  output port po3: [6] K.P9
  guarded input port pi4: K.P9
  output port po5: [3] M.P10
  async input port pi6: M.N.P12
  output port po7: [6] M.N.P12
  output port po8: [1] K.P9
  sync input port pi9: M.P13
  sync input port pi10: M.N.P12
  guarded input port pi11: P11
  async input port pi12: [3] P11
  output port po13: [1] M.N.P12
  async input port pi14: [2] M.P10
  output port po15: P11
  sync input port pi16: [3] P11
  sync input port pi17: K.P9
  sync input port pi18: [2] P11
  guarded input port pi19: [6] M.N.P12
  guarded input port pi20: [3] M.P10
  output port po21: [6] M.N.P12
  output port po22: [2] M.P13
  sync input port pi23: [6] M.P10
  async input port pi24: [1] M.N.P12
  output port po25: [6] M.N.P12
  async input port pi26: M.P10
  output port po27: [2] K.P9
  output port po28: [6] M.P10
  output port po29: [2] K.P9
  guarded input port pi30: P11
  output port po31: [6] M.P10
  guarded input port pi32: [3] M.N.P12
  output port po33: [3] M.P10
  import M.N.If18
  telemetry ch0: S6
  telemetry ch1: I64 id 0x3
  telemetry ch2: S6 id 0x6 update on change
  telemetry ch3: I16
  telemetry ch4: I8 update on change
  telemetry ch5: I16 id 0xF
  telemetry ch6: U64 id 0x12 update on change
  telemetry ch7: M.N.S3 id 0x15 update on change
  telemetry ch8: I8 update on change
  telemetry ch9: U8 id 0x1B update on change
  telemetry ch10: I32 id 0x1E update on change
  telemetry ch11: U32
  telemetry ch12: M.N.S3 id 0x24 update on change
  telemetry ch13: M.N.S3 id 0x27
  telemetry ch14: U32
  telemetry ch15: I8
  telemetry ch16: T4
  event ev0(a0: T4, a1: S1) severity diagnostic id 0x0 format "e {} {}"
  event ev1() severity warning low format "e"
  event ev2() severity activity high id 0x6 format "e"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4(a0: I16) severity activity high id 0xC format "e {}"
  event ev5(a0: S6) severity activity high id 0xF format "e {}"
  event ev6(a0: U8) severity warning low id 0x12 format "e {}"
  event ev7(a0: I16, a1: T4) severity diagnostic id 0x15 format "e {} {}"
  event ev8(a0: U32, a1: S1) severity diagnostic id 0x18 format "e {} {}"
  event ev9(a0: S6) severity diagnostic id 0x1B format "e {}"
  event ev10(a0: S1, a1: T4) severity warning low format "e {} {}"
  event ev11(a0: S1) severity activity high format "e {}"
  event ev12() severity warning low format "e"
  event ev13() severity activity high format "e"
  event ev14(a0: U16, a1: U16) severity activity high id 0x2A format "e {} {}"
  event ev15(a0: string, a1: M.N.S3) severity activity high id 0x2D format "e {} {}"
  event ev16() severity activity high format "e"
  event ev17(a0: T4) severity diagnostic id 0x33 format "e {}"
  event ev18(a0: M.N.S3, a1: U8) severity warning low id 0x36 format "e {} {}"
  event ev19(a0: U16, a1: S1) severity warning low format "e {} {}"
  event ev20(a0: S1) severity activity high format "e {}"
  event ev21() severity warning low format "e"
  event ev22(a0: S1) severity activity high format "e {}"
  event ev23() severity diagnostic id 0x45 format "e"
  event ev24(a0: F64, a1: I32) severity diagnostic id 0x48 format "e {} {}"
  event ev25(a0: S6) severity activity high id 0x4B format "e {}"
  event ev26(a0: I8) severity diagnostic format "e {}"
  event ev27() severity activity high id 0x51 format "e"
  event ev28(a0: S1) severity diagnostic format "e {}"
  event ev29(a0: S6, a1: T4) severity warning low id 0x57 format "e {} {}"
  event ev30(a0: U64, a1: F32) severity activity high format "e {} {}"
  event ev31(a0: S1, a1: F64) severity diagnostic format "e {} {}"
  event ev32(a0: T4) severity warning low id 0x60 format "e {}"
  sync command cmd0()
  async command cmd1(a0: M.N.S3)
  guarded command cmd2()
  guarded command cmd3(a0: U64, a1: U8)
  guarded command cmd4()
  guarded command cmd5()
  guarded command cmd6()
  sync command cmd7()
  guarded command cmd8(a0: S1, a1: T4)
  sync command cmd9(a0: bool)
  guarded command cmd10(a0: S6, a1: I16)
  guarded command cmd11(a0: U8, a1: S6)
  guarded command cmd12(a0: bool, a1: T4)
  sync command cmd13(a0: S6)
  guarded command cmd14()
  guarded command cmd15(a0: I16)
  async command cmd16()
  async command cmd17(a0: string size 15, a1: I16)
  guarded command cmd18(a0: bool)
  async command cmd19()
  sync command cmd20(a0: I8, a1: T4)
  guarded command cmd21(a0: I64, a1: T4)
  async command cmd22(a0: string, a1: M.N.S3)
  guarded command cmd23(a0: U64)
  async command cmd24(a0: T4, a1: I8)
  async command cmd25(a0: M.N.S3, a1: S6)
  guarded command cmd26(a0: U64)
  sync command cmd27(a0: I16)
  sync command cmd28(a0: U16)
  sync command cmd29()
  guarded command cmd30(a0: string)
  sync command cmd31(a0: string)
  guarded command cmd32()
  param prm0: U8 default 1 id 0x0
  param prm1: U16 default 1
  param prm2: I32 default 1 id 0x6
  param prm3: I32 default 1
  param prm4: U64 default 1
  param prm5: U16 default 1
  param prm6: F64 default 1
  param prm7: F32 default 1 id 0x15
  param prm8: I32 default 1 id 0x18
  param prm9: I8 default 1
  param prm10: U16 default 1 id 0x1E
  param prm11: U64 default 1 id 0x21
  param prm12: U8 default 1
  param prm13: I64 default 1
  param prm14: I8 default 1 id 0x2A
  param prm15: I16 default 1 id 0x2D
  param prm16: I32 default 1
  param prm17: I8 default 1
  param prm18: I16 default 1
  param prm19: F32 default 1
  param prm20: U8 default 1 id 0x3C
  param prm21: U16 default 1
  param prm22: I16 default 1 id 0x42
  param prm23: I16 default 1 id 0x45
  param prm24: U64 default 1
  param prm25: I64 default 1
  param prm26: U32 default 1 id 0x4E
  param prm27: U32 default 1
  param prm28: U64 default 1
  param prm29: U64 default 1
  param prm30: U32 default 1 id 0x5A
  param prm31: I16 default 1 id 0x5D
  param prm32: I64 default 1
  param prm33: U32 default 1
  product record rec0: S6 id 0x0
  product record rec1: S1 id 0x3
  product record rec2: I64 id 0x6
  product record rec3: U8 id 0x9
  product record rec4: T4 id 0xC
  product record rec5: M.N.S3 id 0xF
  product record rec6: bool
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5
  internal port ip0(a0: T4)
  state machine instance smi0: SM14
  state machine instance smi1: SM14
  state machine instance smi2: SM14
  state machine instance smi3: SM14
  state machine instance smi4: SM14
  state machine instance smi5: SM14
  state machine instance smi6: SM14
  state machine instance smi7: SM14
  state machine instance smi8: SM14
}
}
module M {
active component C26 {
  command recv port cmdIn
  text event port textEventOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  product get port productGetOut
  product send port productSendOut
  command resp port cmdResponseOut
  product request port productRequestOut
  event port eventOut
  time get port timeGetOut
  param get port prmGetOut
  command reg port cmdRegOut
  param set port prmSetOut
  product record rec6: M.N.S3 array
  guarded command cmd10(a0: M.N.S3, a1: I64)
  event ev27(a0: I64, a1: T4) severity activity high format "e {} {}"
  product container cont24
  async input port pi31: [2] M.P13
  output port po22: K.P9
  product container cont29
  async input port pi4: P11
  output port po12: [2] M.N.P12
  sync command cmd16(a0: T4, a1: S6)
  product record rec7: U8
  internal port ip6()
  event ev6() severity diagnostic format "e"
  event ev20(a0: U16) severity diagnostic format "e {}"
  async command cmd18(a0: M.N.S3)
  guarded input port pi30: P11
  import M.If16
  async command cmd33()
  output port po25: [3] M.N.P12
  telemetry ch1: F64
  product container cont15
  internal port ip3(a0: S1)
  product record rec5: T4
  product container cont19
  async command cmd23(a0: T4, a1: S6)
  event ev12(a0: U64, a1: F32) severity warning low format "e {} {}"
  product container cont18
  product record rec8: U8
  guarded input port pi17: P11
  async command cmd20(a0: M.N.S3, a1: S1)
  internal port ip4(a0: S1, a1: M.N.S3)
  event ev17(a0: U8) severity diagnostic format "e {}"
  guarded command cmd13()
  sync command cmd28()
  guarded command cmd1(a0: S1, a1: U64)
  output port po20: [1] M.P10
  event ev33() severity diagnostic format "e"
  product container cont4
  product container cont27
  product record rec0: S6 array
  product container cont31
  product container cont10
  product container cont22
  product container cont7
  product container cont14
  output port po3: [2] P11
  product record rec1: S6
  event ev23() severity diagnostic format "e"
  event ev18() severity diagnostic format "e"
  event ev14(a0: T4, a1: U16) severity activity high format "e {} {}"
  product container cont8
  event ev32(a0: U32, a1: U8) severity warning low format "e {} {}"
  event ev7(a0: S6) severity diagnostic format "e {}"
  sync command cmd14()
  event ev0(a0: S1) severity warning low format "e {}"
  param prm1: I32 default 1
  event ev21() severity activity high format "e"
  state machine instance smi2: SM14
  internal port ip7()
  sync command cmd7()
  product container cont3
  guarded input port pi1: [6] M.P13
  product container cont6
  event ev3(a0: U32, a1: F64) severity warning low format "e {} {}"
  guarded command cmd15(a0: string)
  product container cont12
  async input port pi10: [2] M.P13
  telemetry ch0: M.N.S3
  event ev13(a0: T4, a1: M.N.S3) severity diagnostic format "e {} {}"
  internal port ip1(a0: bool)
  event ev8(a0: M.N.S3, a1: T4) severity diagnostic format "e {} {}"
  async command cmd9(a0: T4)
  sync command cmd11(a0: M.N.S3, a1: T4)
  output port po29: [6] M.N.P12
  sync command cmd5(a0: T4, a1: M.N.S3)
  output port po27: M.P10
  product container cont30
  async input port pi19: [2] M.P13
  product container cont5
  guarded input port pi14: [3] M.P13
  sync input port pi23: K.P9
  state machine instance smi3: SM14
  guarded input port pi5: [1] M.P13
  event ev30(a0: S1, a1: M.N.S3) severity warning low format "e {} {}"
  product container cont20
  event ev28() severity warning low format "e"
  async input port pi26: [2] K.P9
  product record rec10: I32 array
  guarded input port pi9: M.P10
  param prm2: F64 default 1
  product record rec9: I8 array
  guarded command cmd6(a0: U64)
  event ev4(a0: S6, a1: M.N.S3) severity diagnostic format "e {} {}"
  output port po11: [3] M.P13
  guarded input port pi18: [3] M.P13
  async command cmd3()
  product container cont0
  output port po24: K.P9
  event ev1(a0: I64) severity warning low format "e {}"
  sync command cmd12(a0: T4)
  guarded input port pi8: [6] K.P9
  event ev25() severity warning low format "e"
  product container cont1
  async command cmd30()
  product container cont28
  event ev5(a0: T4, a1: string size 4) severity warning low format "e {} {}"
  product record rec11: U64
  async command cmd32()
  guarded command cmd24(a0: T4)
  sync command cmd22()
  state machine instance smi1: SM14
  state machine instance smi0: SM14
  output port po0: [2] P11
  event ev16(a0: M.N.S3) severity warning low format "e {}"
  async command cmd25()
  event ev10(a0: T4) severity activity high format "e {}"
  product container cont11
  internal port ip8(a0: S1)
  product container cont23
  product container cont2
  internal port ip5()
  output port po33: M.P13
  event ev29() severity activity high format "e"
  guarded command cmd17()
  output port po13: M.P13
  telemetry ch2: S6
  async input port pi16: P11
  product container cont33
  guarded input port pi7: M.N.P12
  product container cont26
  product container cont16
  event ev19(a0: U16, a1: F32) severity activity high format "e {} {}"
  event ev11(a0: S6, a1: T4) severity warning low format "e {} {}"
  internal port ip2()
  output port po15: [6] K.P9
  sync command cmd8(a0: M.N.S3, a1: S6)
  product record rec2: M.N.S3 array
  state machine instance smi4: SM14
  output port po32: [3] M.P10
  product record rec4: S1
  product container cont32
  event ev26() severity diagnostic format "e"
  guarded command cmd0()
  internal port ip0(a0: U16)
  event ev22() severity activity high format "e"
  event ev31(a0: S6) severity activity high format "e {}"
  param prm0: U64 default 1
  sync command cmd27(a0: T4)
  product container cont9
  event ev9(a0: F64, a1: I64) severity diagnostic format "e {} {}"
  event ev15(a0: I64) severity diagnostic format "e {}"
  async command cmd26(a0: S1, a1: S6)
  guarded command cmd2(a0: string)
  product container cont21
  output port po21: K.P9
  product record rec3: I64 array
  product container cont25
  product container cont17
  guarded input port pi2: [2] K.P9
  event ev2(a0: S1) severity activity high format "e {}"
  async command cmd29(a0: bool)
  product container cont13
  guarded command cmd4()
  output port po6: [6] M.P10
  sync command cmd21(a0: M.N.S3)
  async command cmd19(a0: U16, a1: U16)
  sync command cmd31(a0: I16, a1: S6)
  async input port pi28: M.P10
  event ev24() severity activity high format "e"
}
}
module M {
instance i29: M.C26 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module M {
deployment topology BBTop30 {
  instance M.i29
  instance K.i28
  instance K.i27
  connections G0 {
    K.i27.x1o3 -> K.i27.x1i4
    M.i29.po15[0] -> K.i27.x1i22
    M.i29.x1o27[0] -> K.i28.pi18[2]
    K.i27.x3o0[0] -> K.i27.pi6
    M.i29.po0 -> M.i29.x1i11
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      K.i27.ch7
      K.i27.ch13
    }
    packet Pk1 group 3 {
      K.i27.ch4
      K.i27.ch14
    }
    packet Pk2 group 3 {
      K.i27.ch5
      M.i29.ch2
    }
    packet Pk3 id 6 group 3 {
      K.i28.ch2
      K.i27.ch0
    }
    packet Pk4 group 1 {
      K.i27.ch9
      K.i27.ch11
    }
    packet Pk5 id 10 group 3 {
      K.i28.ch0
    }
    packet Pk6 group 3 {
      K.i28.ch1
    }
    packet Pk7 group 3 {
      K.i27.ch6
      K.i27.ch6
    }
    packet Pk8 group 1 {
      K.i27.ch1
    }
    packet Pk9 id 18 group 3 {
      K.i27.ch3
    }
    packet Pk10 id 20 group 3 {
      M.i29.ch1
    }
    packet Pk11 group 1 {
      K.i27.ch10
    }
    packet Pk12 id 24 group 0 {
      K.i27.ch16
    }
    packet Pk13 group 2 {
      K.i27.ch8
    }
    packet Pk14 id 28 group 0 {
      K.i27.ch15
    }
    packet Pk15 id 30 group 3 {
      M.i29.ch0
    }
    packet Pk16 group 0 {
      K.i27.ch12
    }
  } omit {
    K.i27.ch2
  }
}
}
deployment topology Top31 {
  instance K.i27
  instance M.i29
  instance K.i28
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  param connections instance Fx.prmDb
  text event connections instance Fx.txtLog
  telemetry connections instance Fx.tlmDb { K.i28, K.i27, M.i29 }
  event connections instance Fx.evLog
  time connections instance Fx.timeSrc
  connections G0 {
    K.i27.x1o13 -> M.i29.x1i12
    K.i28.x1o23[0] -> K.i27.x1i4[1]
    M.i29.po13 -> K.i28.pi5
    M.i29.po22[0] -> K.i27.pi4[0]
    K.i27.x1o19 -> K.i28.pi28[0]
    K.i27.x3o9 -> K.i27.pi24[0]
    M.i29.x1o10 -> K.i27.x3i16
    K.i28.x1o0 -> M.i29.x1i16
    K.i28.po32 -> K.i27.pi14[1]
    K.i27.po3 -> K.i28.pi23[0]
    M.i29.po27 -> M.i29.x1i15
    K.i28.po25[0] -> K.i27.pi32[1]
    K.i28.po15[0] -> K.i27.pi4[0]
    K.i27.x3o13[0] -> K.i27.pi20
    M.i29.x1o27 -> K.i28.pi19
    K.i27.x1o14 -> K.i27.pi19[1]
    K.i27.x1o1 -> K.i27.pi12[2]
    K.i27.po8[0] -> K.i28.pi23
    K.i27.x3o2 -> K.i28.pi19[0]
    K.i27.x1o19[1] -> K.i27.x1i15[0]
    K.i28.po22[0] -> M.i29.pi8
    K.i28.po33 -> K.i28.x1i31[1]
    K.i28.x1o18 -> M.i29.pi23
    M.i29.x1o21 -> K.i27.x1i25
    K.i27.x3o33[0] -> M.i29.pi14
    M.i29.po33 -> K.i27.x3i3
    M.i29.x1o26[0] -> K.i28.x1i29
    M.i29.po6[0] -> M.i29.x1i24
    K.i28.x1o3 -> K.i27.pi17
    K.i28.x1o30[0] -> M.i29.pi9[0]
    K.i28.x1o0[1] -> M.i29.pi16
    K.i27.x1o13[1] -> K.i27.pi4
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      K.i28.ch1
    }
    packet Pk1 id 2 group 0 {
      K.i27.ch16
    }
    packet Pk2 group 3 {
      K.i27.ch1
    }
    packet Pk3 group 2 {
      K.i28.ch0
      K.i28.ch0
    }
    packet Pk4 group 2 {
      K.i27.ch3
    }
    packet Pk5 id 10 group 3 {
      
    }
    packet Pk6 id 12 group 1 {
      
    }
    packet Pk7 id 14 group 2 {
      
    }
    packet Pk8 id 16 group 1 {
      
    }
    packet Pk9 id 18 group 2 {
      
    }
    packet Pk10 group 0 {
      
    }
    packet Pk11 id 22 group 2 {
      
    }
    packet Pk12 id 24 group 2 {
      
    }
    packet Pk13 group 0 {
      K.i28.ch0
    }
    packet Pk14 id 28 group 3 {
      
    }
    packet Pk15 id 30 group 3 {
      
    }
    packet Pk16 id 32 group 3 {
      
    }
    packet Pk17 id 34 group 2 {
      
    }
    packet Pk18 id 36 group 3 {
      K.i27.ch3
    }
    packet Pk19 group 1 {
      
    }
    packet Pk20 id 40 group 2 {
      
    }
    packet Pk21 group 2 {
      
    }
    packet Pk22 group 2 {
      
    }
    packet Pk23 id 46 group 3 {
      
    }
    packet Pk24 id 48 group 3 {
      
    }
    packet Pk25 id 50 group 2 {
      
    }
    packet Pk26 group 2 {
      
    }
    packet Pk27 group 2 {
      
    }
    packet Pk28 group 1 {
      K.i27.ch3
    }
    packet Pk29 group 3 {
      
    }
    packet Pk30 id 60 group 3 {
      K.i28.ch1
    }
    packet Pk31 group 2 {
      
    }
    packet Pk32 group 3 {
      
    }
    packet Pk33 id 66 group 2 {
      
    }
  } omit {
    K.i27.ch6
    M.i29.ch0
    K.i27.ch12
    K.i27.ch2
    K.i27.ch13
    M.i29.ch1
    K.i27.ch15
    K.i27.ch9
    K.i27.ch7
    K.i27.ch11
    M.i29.ch2
    K.i27.ch10
    K.i27.ch0
    K.i27.ch4
    K.i27.ch8
    K.i27.ch14
    K.i28.ch2
    K.i27.ch5
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      K.i28.ch0
      K.i28.ch1
      K.i27.ch11
      K.i27.ch14
      K.i28.ch2
      K.i27.ch16
      M.i29.ch2
      K.i27.ch4
      K.i27.ch2
      K.i27.ch5
      K.i27.ch6
      M.i29.ch0
    }
  } omit {
    K.i27.ch10
    K.i27.ch7
    K.i27.ch13
    K.i27.ch12
    K.i27.ch3
    K.i27.ch15
    K.i27.ch0
    K.i27.ch1
    K.i27.ch9
    M.i29.ch1
    K.i27.ch8
  }
  telemetry packets PS2 {
    packet Pk0 group 0 {
      K.i28.ch2
    }
    packet Pk1 id 2 group 2 {
      K.i27.ch12
      K.i27.ch12
    }
    packet Pk2 id 4 group 0 {
      K.i27.ch6
    }
    packet Pk3 id 6 group 3 {
      K.i27.ch0
    }
    packet Pk4 group 1 {
      M.i29.ch1
    }
    packet Pk5 group 3 {
      K.i27.ch4
    }
    packet Pk6 id 12 group 0 {
      K.i27.ch10
    }
    packet Pk7 id 14 group 2 {
      K.i27.ch13
    }
    packet Pk8 id 16 group 2 {
      K.i27.ch1
    }
    packet Pk9 id 18 group 0 {
      K.i27.ch16
    }
    packet Pk10 group 2 {
      K.i27.ch5
    }
    packet Pk11 id 22 group 1 {
      K.i27.ch15
    }
    packet Pk12 id 24 group 2 {
      K.i27.ch3
    }
    packet Pk13 group 1 {
      K.i28.ch1
    }
    packet Pk14 id 28 group 1 {
      K.i27.ch7
    }
    packet Pk15 id 30 group 3 {
      K.i27.ch11
    }
    packet Pk16 id 32 group 0 {
      K.i27.ch8
    }
    packet Pk17 id 34 group 2 {
      
    }
    packet Pk18 group 3 {
      
    }
    packet Pk19 group 2 {
      
    }
    packet Pk20 group 3 {
      
    }
    packet Pk21 id 42 group 3 {
      
    }
    packet Pk22 group 1 {
      
    }
    packet Pk23 group 3 {
      
    }
    packet Pk24 group 3 {
      
    }
    packet Pk25 id 50 group 1 {
      
    }
    packet Pk26 group 1 {
      
    }
    packet Pk27 id 54 group 3 {
      
    }
    packet Pk28 group 3 {
      
    }
    packet Pk29 id 58 group 2 {
      
    }
    packet Pk30 group 0 {
      K.i28.ch2
    }
    packet Pk31 group 0 {
      
    }
    packet Pk32 group 0 {
      
    }
    packet Pk33 group 2 {
      
    }
  } omit {
    K.i28.ch0
    M.i29.ch0
    K.i27.ch2
    K.i27.ch14
    K.i27.ch9
    M.i29.ch2
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 2 {
      K.i27.ch10
      K.i28.ch0
      K.i27.ch7
      K.i27.ch14
      K.i27.ch6
      K.i27.ch4
    }
    packet Pk1 id 2 group 3 {
      K.i28.ch2
      K.i27.ch5
      K.i27.ch0
      K.i27.ch9
      K.i27.ch15
      M.i29.ch0
    }
    packet Pk2 id 4 group 1 {
      M.i29.ch1
      M.i29.ch2
      K.i27.ch11
      K.i27.ch1
      K.i27.ch16
    }
  } omit {
    K.i27.ch12
    K.i27.ch2
    K.i27.ch8
    K.i27.ch3
    K.i28.ch1
    K.i27.ch13
  }
  telemetry packets PS4 {
    packet Pk0 group 0 {
      K.i27.ch8
      K.i27.ch15
      K.i27.ch11
    }
    packet Pk1 group 3 {
      K.i27.ch14
      K.i27.ch2
      K.i27.ch7
    }
    packet Pk2 id 4 group 1 {
      K.i27.ch10
      K.i27.ch13
      K.i28.ch1
    }
    packet Pk3 id 6 group 2 {
      K.i27.ch9
      K.i27.ch4
      K.i27.ch16
    }
    packet Pk4 group 2 {
      M.i29.ch0
      K.i27.ch0
    }
    packet Pk5 group 0 {
      M.i29.ch2
      K.i28.ch0
    }
  } omit {
    K.i27.ch6
    K.i27.ch12
    K.i27.ch5
    M.i29.ch1
    K.i27.ch1
    K.i28.ch2
    K.i27.ch3
  }
}
