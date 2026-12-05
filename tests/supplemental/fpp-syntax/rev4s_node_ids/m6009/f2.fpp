module M {
module N {
dictionary type T14 = M.E2
}
}
module M {
instance Aai43: K.AaC36 base id 0x40000 queue size 10
}
module K {
dictionary struct S18 { f11: U32, f29: M.S16, f12: U8, f26: U16, f8: I64, f30: I32, f28: I32, f23: K.T6, f25: M.N.E3, f15: F32, f16: I32, f32: U32, f13: I64, f2: U16, f22: K.A11, f19: F32, f20: F32, f24: F64, f9: string size 25, f10: M.S9, f17: F32, f33: F32, f5: M.AaE8, f3: I8, f27: [1] U64, f6: U32, f0: I16, f7: U8, f14: [3] M.T13, f18: F64, f1: U32, f4: I32, f21: I16, f31: U32 }
}
module M {
module N {
struct S4 { f7: U16, f6: I16, f0: F32, f8: [2] I8, f4: I32, f3: I16, f1: M.N.E3, f5: [1] I32, f2: M.E2 }
}
}
instance i48: K.AaC36 base id 0x90000 queue size 10
queued component C35 {
  command reg port cmdRegOut
  sync product recv port productRecvIn
  product get port productGetOut
  product send port productSendOut
  product request port productRequestOut
  time get port timeGetOut
  command recv port cmdIn
  command resp port cmdResponseOut
  text event port textEventOut
  param set port prmSetOut
  event port eventOut
  telemetry port tlmOut
  param get port prmGetOut
  output port po0: M.P21
  async input port pi1: [6] M.P21
  sync input port pi2: [2] M.N.P22
  output port po3: [6] M.P21
  output port po4: [6] K.P25
  telemetry ch0: I8 id 0x0
  telemetry ch1: U64 update on change
  telemetry ch2: U32 id 0x6 update on change
  telemetry ch3: M.E2 id 0x9
  telemetry ch4: M.N.A12
  event ev0(a0: M.E2) severity diagnostic format "e {}"
  guarded command cmd0()
  param prm0: U32 default 1 id 0x0
  param prm1: I8 default 1 id 0x3
  param prm2: I32 default 1 id 0x6
  param prm3: I16 default 1
  param prm4: F64 default 1
  param prm5: U32 default 1
  param prm6: I8 default 1
  param prm7: I64 default 1 id 0x15
  param prm8: U64 default 1
  param prm9: U64 default 1
  param prm10: I64 default 1
  param prm11: I8 default 1
  param prm12: F64 default 1 id 0x24
  param prm13: I8 default 1 id 0x27
  param prm14: U8 default 1
  param prm15: F64 default 1
  param prm16: U8 default 1 id 0x30
  param prm17: U16 default 1
  param prm18: U8 default 1 id 0x36
  param prm19: I8 default 1
  param prm20: I64 default 1 id 0x3C
  param prm21: I64 default 1 id 0x3F
  param prm22: U16 default 1 id 0x42
  param prm23: I8 default 1 id 0x45
  param prm24: I64 default 1
  param prm25: F32 default 1
  param prm26: I64 default 1 id 0x4E
  param prm27: I64 default 1
  param prm28: I8 default 1 id 0x54
  param prm29: F64 default 1 id 0x57
  param prm30: F32 default 1
  param prm31: I16 default 1
  param prm32: U16 default 1 id 0x60
  product record rec0: I16 id 0x0
  product container cont0
  product container cont1 id 0x3
  state machine instance smi0: M.N.SM28
  state machine instance smi1: M.SM27
  state machine instance smi2: M.N.SM28
  state machine instance smi3: M.N.SM28
  state machine instance smi4: M.N.SM28
  state machine instance smi5: M.N.SM28
}
module K {
active component C34 {
  event port eventOut
  time get port timeGetOut
  command reg port cmdRegOut
  telemetry port tlmOut
  product send port productSendOut
  sync product recv port productRecvIn
  product request port productRequestOut
  command resp port cmdResponseOut
  command recv port cmdIn
  param set port prmSetOut
  param get port prmGetOut
  product get port productGetOut
  text event port textEventOut
  output port po0: P24
  output port po1: M.AaP26
  output port po2: [1] P23
  output port po3: [6] P23
  guarded input port pi4: M.N.P22
  output port po5: M.N.P22
  output port po6: [2] M.N.P22
  output port po7: K.P25
  output port po8: [3] K.P25
  async command NOP
  telemetry ch0: U16 id 0x0 update on change
  telemetry ch1: K.T6 id 0x3
  telemetry ch2: M.S16 update on change
  telemetry ch3: U16 update on change
  telemetry ch4: F64 id 0xC update on change
  telemetry ch5: U8 update on change
  telemetry ch6: M.N.T14 id 0x12 update on change
  telemetry ch7: S10 update on change
  telemetry ch8: F32 id 0x18
  telemetry ch9: I32 id 0x1B update on change
  telemetry ch10: M.S9 update on change
  telemetry ch11: M.N.E3 id 0x21 update on change
  telemetry ch12: M.N.A12 update on change
  telemetry ch13: I32 id 0x27 update on change
  telemetry ch14: I8 id 0x2A
  telemetry ch15: A15 id 0x2D update on change
  telemetry ch16: bool id 0x30 update on change
  telemetry ch17: F64 id 0x33 update on change
  telemetry ch18: bool id 0x36
  telemetry ch19: I64
  telemetry ch20: U8 id 0x3C
  telemetry ch21: U64 update on change
  telemetry ch22: U64 update on change
  telemetry ch23: U16 id 0x45
  telemetry ch24: K.A11 update on change
  telemetry ch25: K.A11 update on change
  telemetry ch26: I32 id 0x4E
  telemetry ch27: I8
  telemetry ch28: I32
  telemetry ch29: U16 id 0x57 update on change
  telemetry ch30: M.S16 id 0x5A update on change
  telemetry ch31: U32
  telemetry ch32: M.N.T14 id 0x60
  telemetry ch33: string size 22 id 0x63
  guarded command cmd0()
  sync command cmd1(a0: U64, a1: M.S16)
  guarded command cmd2(a0: K.T6, a1: F64)
  sync command cmd3(a0: S10, a1: bool)
  guarded command cmd4(a0: M.N.E3, a1: string size 13)
  sync command cmd5(a0: I32, a1: K.A11)
  guarded command cmd6()
  async command cmd7(a0: bool)
  sync command cmd8(a0: F64)
  sync command cmd9(a0: M.S16, a1: M.N.E3)
  async command cmd10(a0: M.S9, a1: M.E2)
  guarded command cmd11(a0: I16, a1: M.S9)
  sync command cmd12(a0: I8)
  async command cmd13(a0: string)
  guarded command cmd14(a0: M.N.T14, a1: K.T6)
  guarded command cmd15(a0: M.S16, a1: string size 9)
  async command cmd16()
  async command cmd17(a0: M.AaE8, a1: U64)
  async command cmd18(a0: M.T13, a1: M.T13)
  sync command cmd19()
  sync command cmd20(a0: M.N.T14, a1: M.T13)
  async command cmd21(a0: S10)
  sync command cmd22(a0: A15, a1: U16)
  guarded command cmd23(a0: S10)
  sync command cmd24(a0: K.S18)
  async command cmd25(a0: M.N.E3, a1: M.S9)
  async command cmd26()
  sync command cmd27(a0: K.A17)
  guarded command cmd28()
  guarded command cmd29(a0: K.T6)
  guarded command cmd30()
  guarded command cmd31()
  async command cmd32()
  guarded command cmd33(a0: K.A17)
  param prm0: F64 default 1 id 0x0
  param prm1: I64 default 1
  param prm2: U16 default 1 id 0x6
  param prm3: I32 default 1 id 0x9
  param prm4: F64 default 1 id 0xC
  param prm5: F32 default 1 id 0xF
  param prm6: I32 default 1 id 0x12
  param prm7: I8 default 1 id 0x15
  param prm8: I64 default 1
  param prm9: I8 default 1 id 0x1B
  param prm10: I16 default 1
  param prm11: I16 default 1
  param prm12: F32 default 1
  param prm13: U32 default 1 id 0x27
  param prm14: I32 default 1 id 0x2A
  param prm15: U8 default 1 id 0x2D
  param prm16: I16 default 1
  param prm17: U64 default 1 id 0x33
  param prm18: F64 default 1 id 0x36
  param prm19: U16 default 1 id 0x39
  param prm20: I8 default 1 id 0x3C
  param prm21: I64 default 1
  param prm22: U64 default 1 id 0x42
  param prm23: I64 default 1 id 0x45
  param prm24: U8 default 1 id 0x48
  param prm25: U64 default 1 id 0x4B
  param prm26: I64 default 1 id 0x4E
  param prm27: U32 default 1 id 0x51
  param prm28: U64 default 1
  param prm29: F64 default 1
  param prm30: I16 default 1
  param prm31: I64 default 1 id 0x5D
  param prm32: I64 default 1
  param prm33: U16 default 1 id 0x63
  product record rec0: M.S16
  product record rec1: A15 array id 0x3
  product record rec2: U32
  product record rec3: U64
  product record rec4: bool array
  product record rec5: S10 id 0xF
  product record rec6: M.AaE8 id 0x12
  product record rec7: M.T13 array id 0x15
  product record rec8: K.S18 id 0x18
  product record rec9: K.T6 array id 0x1B
  product record rec10: I64 array id 0x1E
  product record rec11: U32
  product record rec12: A15 array
  product record rec13: I8 id 0x27
  product record rec14: A15 array
  product record rec15: M.E2 id 0x2D
  product record rec16: M.S16
  product record rec17: M.N.T14 id 0x33
  product record rec18: M.AaE8 id 0x36
  product record rec19: I32
  product record rec20: F64 id 0x3C
  product record rec21: U16 array
  product record rec22: M.S9
  product record rec23: U16 id 0x45
  product record rec24: M.S16 array
  product record rec25: bool array
  product record rec26: M.T13 id 0x4E
  product record rec27: K.A17 array
  product record rec28: I64
  product record rec29: K.A11 id 0x57
  product record rec30: S10
  product record rec31: K.T6
  product record rec32: M.S16 array
  product record rec33: K.S18 id 0x63
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12
  product container cont13 id 0x27
  product container cont14
  product container cont15
  product container cont16
  product container cont17 id 0x33
  product container cont18 id 0x36
  product container cont19 id 0x39
  product container cont20 id 0x3C
  product container cont21 id 0x3F
  product container cont22 id 0x42
  product container cont23
  product container cont24 id 0x48
  product container cont25 id 0x4B
  product container cont26
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29
  product container cont30
  product container cont31
  product container cont32 id 0x60
  product container cont33
  internal port ip0()
  internal port ip1(a0: M.S9, a1: M.N.E3)
  internal port ip2(a0: M.N.T14)
  internal port ip3(a0: bool)
  internal port ip4(a0: I32)
  state machine instance smi0: M.SM27
  state machine instance smi1: M.N.SM28
  match po0 with pi4
  match po1 with pi4
}
}
module K {
queued component AaC36 {
  command recv port cmdIn
  product request port productRequestOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  text event port textEventOut
  product get port productGetOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  event port eventOut
  product send port productSendOut
  param set port prmSetOut
  param get port prmGetOut
  time get port timeGetOut
  product record rec31: U32 array
  guarded command cmd1(a0: M.N.T14)
  telemetry ch24: K.A11 update on change
  telemetry ch30: I64 update on change
  product container cont27
  product record rec0: U32 array
  telemetry ch17: F32
  async command cmd23(a0: U32)
  product record rec24: U32
  product container cont24
  event ev0() severity diagnostic format "e"
  sync command cmd30(a0: M.T13, a1: U8)
  product container cont9
  product container cont12
  product container cont31
  product record rec19: M.S16
  telemetry ch16: I64 update on change
  telemetry ch9: I8
  product container cont17
  product record rec13: U32 array
  telemetry ch33: M.N.S4 update on change
  product record rec16: I64
  telemetry ch21: I16 update on change
  product record rec1: M.S16 array
  product record rec3: F64
  product container cont28
  product container cont1
  telemetry ch31: F64
  sync command cmd25()
  state machine instance smi3: M.SM27
  telemetry ch3: S10
  product record rec9: S10
  product container cont23
  product record rec18: F32
  product container cont20
  sync command cmd14(a0: K.S18)
  telemetry ch7: bool update on change
  product record rec32: S10 array
  product container cont11
  param prm4: I64 default 1
  async command cmd9(a0: F64, a1: F64)
  param prm5: U8 default 1
  telemetry ch28: string
  sync command cmd19(a0: U8)
  product record rec6: I64
  telemetry ch23: M.AaE8
  param prm7: U64 default 1
  telemetry ch1: F32
  telemetry ch18: M.E2
  product container cont5
  guarded command cmd27(a0: S10, a1: I64)
  sync command cmd28()
  param prm2: U16 default 1
  product record rec29: bool
  guarded command cmd11(a0: bool, a1: K.S18)
  product record rec15: M.N.S4
  product container cont21
  async command cmd21()
  product record rec25: K.T6 array
  telemetry ch0: F32 update on change
  state machine instance smi6: M.SM27
  telemetry ch10: M.E2 update on change
  product container cont18
  product record rec21: K.S18
  event ev1() severity diagnostic format "e"
  product record rec7: F64
  telemetry ch5: U16
  product record rec23: K.S18
  async command cmd3(a0: K.A17)
  telemetry ch32: I16 update on change
  product record rec30: M.N.S4
  telemetry ch29: I8 update on change
  async command cmd8(a0: M.S16)
  event ev4(a0: U64) severity activity high format "e {}"
  telemetry ch11: I16 update on change
  guarded command cmd7(a0: M.S9, a1: M.S9)
  telemetry ch13: I32
  sync command cmd12(a0: I64, a1: M.E2)
  sync command cmd18(a0: U16)
  guarded command cmd16(a0: U32)
  state machine instance smi5: M.N.SM28
  product container cont15
  telemetry ch25: I8 update on change
  product container cont2
  product container cont7
  product container cont14
  product container cont10
  product container cont0
  state machine instance smi2: M.N.SM28
  sync command cmd32(a0: M.N.T14)
  param prm8: I8 default 1
  product container cont22
  param prm3: I64 default 1
  param prm6: U32 default 1
  product container cont4
  guarded command cmd24()
  telemetry ch27: I32
  event ev2() severity diagnostic format "e"
  product container cont6
  product record rec28: M.N.A12
  telemetry ch15: M.T13
  sync command cmd17(a0: K.S18, a1: U16)
  param prm1: U8 default 1
  async command cmd5()
  product record rec10: string size 14
  async input port pi0: [3] P24
  product container cont19
  guarded command cmd6(a0: M.S16)
  telemetry ch8: M.S9
  product record rec2: K.S18 array
  telemetry ch20: A15
  product container cont13
  guarded command cmd31()
  async command cmd4()
  state machine instance smi8: M.SM27
  product container cont32
  sync command cmd13()
  product container cont29
  product container cont33
  product record rec11: M.AaE8
  product record rec14: U8
  state machine instance smi1: M.N.SM28
  event ev3(a0: I16, a1: U16) severity activity high format "e {} {}"
  telemetry ch6: I8 update on change
  product record rec5: string size 27 array
  async command cmd10(a0: I64, a1: M.T13)
  product container cont3
  product record rec22: M.N.E3
  telemetry ch14: K.S18
  product container cont26
  product container cont16
  product record rec27: S10
  async command cmd20(a0: M.N.A12)
  telemetry ch4: I32
  guarded command cmd2(a0: U32)
  telemetry ch19: M.S9 update on change
  product record rec26: M.N.A12
  product container cont25
  async command cmd26(a0: M.S9, a1: I16)
  state machine instance smi0: M.SM27
  telemetry ch22: I64
  product container cont30
  async command cmd29(a0: I32)
  async command cmd22(a0: I8)
  param prm0: I64 default 1
  product record rec4: K.S18
  telemetry ch2: U16
  state machine instance smi7: M.SM27
  telemetry ch26: M.N.E3
  internal port ip0(a0: F32, a1: K.T6)
  product record rec8: M.T13
  product record rec12: U8 array
  product container cont8
  telemetry ch12: M.N.E3 update on change
  guarded command cmd33(a0: K.A11)
  state machine instance smi4: M.N.SM28
  product record rec20: U16
  product record rec17: U32 array
  sync command cmd0()
  guarded command cmd15(a0: M.N.T14)
}
}
module K {
array A17 = [M.c5 + 1] M.E2
}
module M {
dictionary enum E2 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module K {
dictionary type T6 = M.E2
}
module M {
module N {
enum E3: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
}
module M {
dictionary type T13 = U64
}
dictionary constant c1 = 3
