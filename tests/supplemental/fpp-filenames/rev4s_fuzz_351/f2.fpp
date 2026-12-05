struct S3 { f26: I8, f17: I64, f2: [1] bool, f7: F64, f0: F32, f29: F32, f11: I16, f33: I16, f32: M.N.A2, f14: F32, f18: M.E1, f20: U8, f23: U8, f12: F64, f9: U8, f25: U8, f24: U64, f27: [2] U16, f10: M.N.A2, f31: [2] I32, f4: I16, f28: I8, f19: [2] U16, f15: U16, f3: [2] U8, f6: [2] U32, f21: U8, f13: M.E1, f8: I32, f1: F32, f16: [2] I32, f5: [2] U32, f30: F64, f22: [2] F32 }
module K {
constant c9 = 38
}
dictionary constant Aac11 = 68
module K {
dictionary type T14 = F32
}
module M {
struct S18 { f0: U32 } default { f0 = 3 }
}
module K {
dictionary enum E19: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module M {
interface If29 {
  output port x2o0: [6] K.P24
  sync input port x2i1: M.N.P25
  output port x2o2: [3] M.P22
  sync input port x2i3: P23
  sync input port x2i4: K.P24
  sync input port x2i5: [6] M.N.P25
  output port x2o6: [3] M.P22
  guarded input port x2i7: [1] K.P24
  guarded input port x2i8: M.N.P25
  guarded input port x2i9: [3] M.N.P25
  guarded input port x2i10: [1] P23
  output port x2o11: [6] M.P22
  output port x2o12: K.P24
  sync input port x2i13: [2] P23
  sync input port x2i14: M.N.P25
  guarded input port x2i15: K.P24
  sync input port x2i16: [1] M.P22
  import BBIf27
}
}
module M {
queued component C32 {
  product send port productSendOut
  text event port textEventOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  telemetry port tlmOut
  time get port timeGetOut
  param set port prmSetOut
  product request port productRequestOut
  param get port prmGetOut
  sync product recv port productRecvIn
  command recv port cmdIn
  product get port productGetOut
  output port po0: [3] P23
  output port po1: M.P22
  output port po2: M.P22
  async input port pi3: K.P24
  output port po4: P23
  guarded input port pi5: P23
  sync input port pi6: [1] K.P24
  output port po7: M.P22
  output port po8: [6] K.P24
  guarded input port pi9: P23
  output port po10: [2] M.N.P25
  sync input port pi11: [3] K.P24
  import M.N.If31
  import M.N.If28
  telemetry ch0: M.E1
  telemetry ch1: U32 id 0x3 update on change
  telemetry ch2: M.N.E15
  telemetry ch3: M.N.E8 update on change
  telemetry ch4: U8 id 0xC update on change
  telemetry ch5: S3
  telemetry ch6: M.N.A2 update on change
  telemetry ch7: I32 id 0x15
  telemetry ch8: U8 id 0x18 update on change
  telemetry ch9: F64
  telemetry ch10: I8 update on change
  telemetry ch11: I8
  telemetry ch12: U8 update on change
  telemetry ch13: K.S20 update on change
  telemetry ch14: I16 id 0x2A update on change
  telemetry ch15: F32 id 0x2D
  telemetry ch16: M.N.E8 update on change
  telemetry ch17: I32 update on change
  telemetry ch18: I16
  telemetry ch19: U16 update on change
  telemetry ch20: I32 update on change
  telemetry ch21: U8
  telemetry ch22: S3 id 0x42 update on change
  telemetry ch23: I8 id 0x45
  telemetry ch24: M.E1 id 0x48 update on change
  telemetry ch25: T16 id 0x4B update on change
  telemetry ch26: I64 id 0x4E
  telemetry ch27: I8 id 0x51 update on change
  telemetry ch28: F64 id 0x54 update on change
  telemetry ch29: U16 id 0x57 update on change
  telemetry ch30: string size 25 update on change
  telemetry ch31: I16 id 0x5D update on change
  telemetry ch32: M.A6 update on change
  telemetry ch33: K.S12 update on change
  event ev0(a0: M.N.E8, a1: T16) severity activity high format "e {} {}"
  event ev1(a0: M.E1) severity warning low format "e {}"
  event ev2() severity warning low format "e"
  event ev3(a0: K.S12) severity diagnostic format "e {}"
  event ev4(a0: I32, a1: K.A13) severity activity high format "e {} {}"
  event ev5(a0: I8) severity warning low id 0xF format "e {}"
  event ev6(a0: M.E1) severity activity high id 0x12 format "e {}"
  event ev7(a0: U16) severity diagnostic id 0x15 format "e {}"
  event ev8(a0: F32, a1: M.N.A2) severity warning low format "e {} {}"
  event ev9() severity diagnostic format "e"
  event ev10() severity activity high format "e"
  event ev11() severity warning low format "e"
  event ev12() severity activity high format "e"
  event ev13(a0: S3) severity activity high format "e {}"
  event ev14() severity activity high format "e"
  event ev15() severity warning low format "e"
  event ev16() severity activity high format "e"
  event ev17() severity activity high id 0x33 format "e"
  event ev18() severity warning low id 0x36 format "e"
  event ev19(a0: M.N.E15) severity warning low id 0x39 format "e {}"
  event ev20() severity diagnostic format "e"
  event ev21(a0: F64, a1: I64) severity diagnostic id 0x3F format "e {} {}"
  event ev22(a0: F32) severity diagnostic id 0x42 format "e {}"
  event ev23(a0: string size 35) severity warning low id 0x45 format "e {}"
  event ev24() severity activity high format "e"
  event ev25(a0: M.N.E15) severity activity high format "e {}"
  event ev26() severity diagnostic format "e"
  event ev27(a0: F64) severity warning low format "e {}"
  event ev28() severity warning low format "e"
  event ev29() severity diagnostic id 0x57 format "e"
  event ev30() severity warning low id 0x5A format "e"
  event ev31(a0: K.A13, a1: U32) severity warning low id 0x5D format "e {} {}"
  event ev32(a0: M.A6, a1: F32) severity warning low id 0x60 format "e {} {}"
  event ev33() severity activity high id 0x63 format "e"
  async command cmd0(a0: U32)
  async command cmd1(a0: K.S20, a1: M.S18)
  async command cmd2()
  product record rec0: I64
  product record rec1: string size 6 array id 0x3
  product record rec2: M.S21
  product record rec3: I16 array id 0x9
  product record rec4: U8
  product container cont0 id 0x0
  internal port ip0(a0: U8, a1: M.A6)
  state machine instance smi0: M.SM26
  state machine instance smi1: M.SM26
  state machine instance smi2: M.SM26
  state machine instance smi3: M.SM26
  state machine instance smi4: M.SM26
}
}
passive component C34 {
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  param set port prmSetOut
  product send port productSendOut
  event port eventOut
  param get port prmGetOut
  command recv port cmdIn
  product get port productGetOut
  product request port productRequestOut
  time get port timeGetOut
  telemetry port tlmOut
  command reg port cmdRegOut
  text event port textEventOut
  telemetry ch31: M.E1 update on change
  telemetry ch29: K.T14 update on change
  guarded command cmd1(a0: K.A13)
  telemetry ch8: I8 update on change
  sync command cmd16()
  product container cont6
  product container cont2
  sync command cmd17(a0: I32)
  event ev0(a0: K.S20, a1: M.N.E8) severity diagnostic format "e {} {}"
  telemetry ch15: I32
  product container cont0
  guarded command cmd23(a0: S3, a1: M.N.E10)
  param prm27: I16 default 1
  guarded command cmd9()
  sync command cmd14(a0: F32)
  param prm29: I64 default 1
  product record rec4: M.N.E15
  guarded command cmd21(a0: U64)
  telemetry ch0: K.A13
  param prm9: F32 default 1
  param prm6: I64 default 1
  telemetry ch13: I32 update on change
  telemetry ch7: U32
  telemetry ch19: I64 update on change
  product record rec0: M.N.E15 array
  param prm31: U64 default 1
  telemetry ch28: F64 update on change
  telemetry ch10: I16
  param prm28: I16 default 1
  param prm16: F32 default 1
  telemetry ch26: K.E19 update on change
  param prm3: I64 default 1
  output port po1: M.P22
  event ev2(a0: M.N.E10) severity activity high format "e {}"
  product container cont5
  product record rec5: I32 array
  product record rec2: M.A5
  guarded command cmd19(a0: K.S12, a1: bool)
  telemetry ch17: I8
  param prm23: I64 default 1
  telemetry ch32: F64
  telemetry ch22: K.A13 update on change
  guarded command cmd0()
  guarded command cmd27(a0: U8)
  sync command cmd29()
  sync command cmd4()
  telemetry ch16: bool update on change
  guarded command cmd11()
  sync command cmd6(a0: K.E19)
  param prm26: U32 default 1
  param prm13: U16 default 1
  param prm32: U16 default 1
  product container cont7
  param prm2: U8 default 1
  param prm0: F64 default 1
  product record rec1: M.A6
  telemetry ch21: string size 5
  telemetry ch25: I8
  sync command cmd25()
  guarded command cmd5(a0: U32)
  telemetry ch27: string size 29
  telemetry ch12: U64 update on change
  product container cont8
  param prm7: F32 default 1
  sync command cmd13()
  event ev3() severity warning low format "e"
  telemetry ch14: I32 update on change
  product record rec3: K.S12
  guarded input port pi2: P23
  telemetry ch5: K.A13 update on change
  product container cont4
  sync command cmd24(a0: F64)
  param prm25: U8 default 1
  param prm18: I16 default 1
  param prm12: U64 default 1
  sync command cmd10(a0: M.S21)
  event ev4() severity warning low format "e"
  guarded command cmd18(a0: M.N.E15)
  param prm4: F32 default 1
  guarded command cmd32()
  sync command cmd3(a0: F64)
  param prm14: I32 default 1
  sync command cmd28(a0: K.A13, a1: bool)
  telemetry ch6: F32
  param prm22: U32 default 1
  param prm8: U16 default 1
  product container cont3
  telemetry ch30: M.N.A2 update on change
  sync command cmd7(a0: K.S20, a1: M.N.E8)
  param prm1: U64 default 1
  guarded command cmd15(a0: bool, a1: U8)
  output port po0: M.N.P25
  param prm21: F64 default 1
  import M.If29
  sync command cmd20(a0: U8, a1: U64)
  telemetry ch4: I32 update on change
  param prm19: U16 default 1
  sync command cmd30(a0: U8, a1: string size 12)
  guarded command cmd26()
  telemetry ch2: F32
  telemetry ch11: F32
  param prm33: U8 default 1
  param prm15: I64 default 1
  telemetry ch20: I32 update on change
  telemetry ch33: U64
  telemetry ch18: U64
  sync command cmd31(a0: U8, a1: K.A13)
  sync command cmd2()
  telemetry ch3: S3 update on change
  param prm10: U32 default 1
  event ev1(a0: string) severity warning low format "e {}"
  telemetry ch9: M.S18 update on change
  telemetry ch1: I32
  product container cont1
  telemetry ch23: F32 update on change
  product record rec6: I32
  param prm5: U64 default 1
  param prm20: U32 default 1
  param prm30: U16 default 1
  param prm17: U32 default 1
  param prm24: I32 default 1
  guarded command cmd12(a0: F64, a1: K.A13)
  param prm11: U8 default 1
  sync command cmd8(a0: U64, a1: M.S18)
  telemetry ch24: I64
  sync command cmd22()
}
