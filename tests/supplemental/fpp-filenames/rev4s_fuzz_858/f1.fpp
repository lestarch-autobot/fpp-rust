module K {
type T3 = string size 3
}
array A4 = [2] K.T3
module K {
dictionary struct S5 { f16: U64, f6: I64, f5: U64, f3: U64, f7: I32, f19: string, f9: A4, f32: [1] U32, f29: I16, f25: I64, f23: U16, f22: U64, f28: U64, f0: [3] F32, f13: I16, f15: U16, f11: U32, f24: A4, f26: [1] I8, f31: U16, f18: U64, f1: U64, f14: F64, f17: U64, f20: U64, f12: I8, f2: K.T3, f4: K.T3, f10: F32, f8: [1] I16, f21: K.T3, f27: [2] F32, f30: U64 }
}
module M {
struct S13 { f12: I64, f20: F64, f4: I16, f31: [3] M.A8, f5: I64, f1: U8, f6: I64, f13: U8, f22: U64, f32: K.E11, f10: U64, f11: K.E11, f21: I16, f23: U8, f7: U64, f0: bool, f15: I8, f14: U16, f16: M.N.T7, f3: I32, f8: U8, f29: [1] F32, f2: I8, f17: I8, f25: I64, f28: M.A8, f30: K.T3, f27: [3] I8, f26: I16, f24: I64, f19: U64, f18: U8, f9: M.N.T7 }
}
module M {
array A14 = [4] U64
}
module K {
enum E19: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32 }
}
module M {
module N {
port P20(a0: M.S13)
}
}
module K {
interface If23 {
  output port x2o0: [6] M.N.P20
  sync input port x2i1: M.N.P20
  sync input port x2i2: [3] M.N.P20
  guarded input port x2i3: M.N.P20
  import M.If22
}
}
module M {
module N {
interface If26 {
  import M.If22
}
}
}
active component C27 {
  product get port productGetOut
  command recv port cmdIn
  sync product recv port productRecvIn
  param set port prmSetOut
  param get port prmGetOut
  time get port timeGetOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  telemetry port tlmOut
  product send port productSendOut
  command reg port cmdRegOut
  product request port productRequestOut
  param prm25: I32 default 1
  param prm3: F32 default 1
  telemetry ch1: S15
  sync command cmd18(a0: M.A14)
  async input port pi0: [3] M.N.P20
  async command cmd8(a0: U8)
  param prm14: F32 default 1
  event ev10(a0: S15, a1: M.A18) severity diagnostic format "e {} {}"
  param prm15: F64 default 1
  param prm24: I64 default 1
  event ev12(a0: K.E19, a1: M.N.T7) severity warning low format "e {} {}"
  async command cmd32(a0: M.N.T7, a1: M.N.T7)
  param prm29: I16 default 1
  event ev22(a0: U64, a1: I8) severity diagnostic format "e {} {}"
  event ev6(a0: U32, a1: U8) severity diagnostic format "e {} {}"
  product record rec3: I64 array
  guarded command cmd15()
  sync command cmd2(a0: S15)
  event ev28(a0: M.A8, a1: U32) severity activity high format "e {} {}"
  internal port ip2(a0: U8, a1: U32)
  product record rec1: F32
  param prm30: F32 default 1
  event ev27() severity diagnostic format "e"
  sync command cmd24(a0: I64, a1: bool)
  event ev23() severity warning low format "e"
  guarded command cmd6()
  param prm16: F64 default 1
  sync command cmd9()
  async command cmd31(a0: U8, a1: U64)
  param prm7: F64 default 1
  event ev24(a0: M.A8) severity activity high format "e {}"
  async command cmd17()
  async command cmd19()
  guarded command cmd21()
  async command cmd25(a0: I16)
  telemetry ch0: A4
  param prm13: U64 default 1
  guarded command cmd28(a0: K.T17, a1: K.E11)
  param prm6: U64 default 1
  param prm4: F32 default 1
  param prm19: I32 default 1
  async command cmd29(a0: string, a1: U8)
  param prm18: I16 default 1
  guarded command cmd0(a0: M.A8, a1: K.T3)
  product container cont0
  sync command cmd4()
  event ev30(a0: M.N.T7) severity diagnostic format "e {}"
  sync command cmd20(a0: U64, a1: I8)
  event ev16() severity activity high format "e"
  param prm27: F32 default 1
  product record rec0: M.A8
  event ev13(a0: I8) severity warning low format "e {}"
  event ev14() severity activity high format "e"
  async command cmd5()
  product container cont3
  sync command cmd23(a0: string)
  sync command cmd27()
  param prm22: I64 default 1
  sync command cmd30(a0: K.S5, a1: K.E19)
  param prm23: I64 default 1
  product container cont1
  event ev25(a0: F64) severity warning low format "e {}"
  param prm5: I64 default 1
  event ev4(a0: M.A8, a1: K.T17) severity activity high format "e {} {}"
  product container cont4
  param prm31: U64 default 1
  event ev21() severity activity high format "e"
  product record rec2: A4
  guarded command cmd3()
  event ev9(a0: U32) severity diagnostic format "e {}"
  import M.N.If25
  param prm9: I64 default 1
  param prm26: F64 default 1
  param prm11: F64 default 1
  guarded command cmd22()
  event ev7(a0: I16) severity diagnostic format "e {}"
  param prm0: U32 default 1
  async command cmd10(a0: U32)
  param prm2: F64 default 1
  event ev32(a0: I16) severity activity high format "e {}"
  internal port ip0(a0: U8, a1: M.A8)
  import M.N.If26
  guarded command cmd26(a0: I8)
  async command cmd11(a0: M.N.T7, a1: M.S13)
  param prm20: I64 default 1
  guarded command cmd1()
  event ev20(a0: I64) severity warning low format "e {}"
  param prm12: U16 default 1
  guarded command cmd12(a0: A4)
  product container cont2
  param prm21: U32 default 1
  event ev2() severity warning low format "e"
  event ev11() severity activity high format "e"
  internal port ip1(a0: K.T17)
  event ev29(a0: I8) severity diagnostic format "e {}"
  event ev31(a0: M.N.A16, a1: string size 21) severity diagnostic format "e {} {}"
  param prm32: U32 default 1
  event ev1() severity warning low format "e"
  sync command cmd7(a0: I16)
  internal port ip3()
  internal port ip4()
  param prm17: I64 default 1
  event ev5(a0: M.N.S9, a1: M.N.A16) severity activity high format "e {} {}"
  async command cmd16(a0: U64, a1: M.N.T7)
  param prm8: I32 default 1
  param prm28: U32 default 1
  guarded command cmd14(a0: K.E11)
  event ev15() severity diagnostic format "e"
  event ev19() severity activity high format "e"
  event ev3(a0: S15, a1: M.A8) severity warning low format "e {} {}"
  event ev8(a0: S15) severity activity high format "e {}"
  event ev18(a0: K.T17, a1: A4) severity activity high format "e {} {}"
  event ev17(a0: F64, a1: F64) severity warning low format "e {} {}"
  event ev26(a0: U64, a1: K.E19) severity diagnostic format "e {} {}"
  guarded command cmd13(a0: M.N.T7)
  event ev0(a0: F32) severity diagnostic format "e {}"
  param prm1: F32 default 1
  param prm10: I64 default 1
}
queued component C28 {
  sync product recv port productRecvIn
  command recv port cmdIn
  time get port timeGetOut
  event port eventOut
  product request port productRequestOut
  text event port textEventOut
  command resp port cmdResponseOut
  product get port productGetOut
  telemetry port tlmOut
  param get port prmGetOut
  command reg port cmdRegOut
  product send port productSendOut
  param set port prmSetOut
  async command cmd2(a0: K.T17, a1: K.E19)
  guarded command cmd14(a0: I32)
  async command cmd23()
  telemetry ch1: I16
  telemetry ch0: U64
  guarded input port pi4: [6] M.N.P20
  product container cont2
  async command cmd28(a0: I64, a1: K.S5)
  output port po13: M.N.P20
  async input port pi24: M.N.P20
  sync input port pi12: [1] M.N.P20
  guarded input port pi11: [2] M.N.P20
  sync command cmd1(a0: M.A18)
  product container cont0
  sync command cmd15(a0: I64, a1: M.A8)
  import M.If24
  output port po25: [3] M.N.P20
  guarded input port pi7: M.N.P20
  guarded command cmd26()
  guarded command cmd10(a0: I32, a1: I32)
  output port po16: [1] M.N.P20
  sync command cmd29()
  sync command cmd5(a0: U64)
  guarded command cmd20(a0: M.S13)
  param prm1: I64 default 1
  guarded command cmd6()
  param prm0: F64 default 1
  async command cmd27()
  output port po10: M.N.P20
  guarded command cmd21()
  sync command cmd19()
  sync command cmd25(a0: I16)
  output port po14: [6] M.N.P20
  guarded command cmd9()
  async command cmd17(a0: U32)
  sync command cmd30()
  sync input port pi5: M.N.P20
  guarded command cmd11(a0: M.N.A16)
  sync command cmd31(a0: U16, a1: K.T17)
  guarded input port pi3: [2] M.N.P20
  output port po29: M.N.P20
  async command cmd12()
  param prm2: U32 default 1
  output port po17: M.N.P20
  output port po1: M.N.P20
  param prm3: U32 default 1
  async input port pi19: [2] M.N.P20
  guarded command cmd8(a0: M.N.S9, a1: K.S5)
  async input port pi30: M.N.P20
  guarded input port pi20: [3] M.N.P20
  async command cmd13(a0: K.T17, a1: I8)
  async input port pi26: [2] M.N.P20
  output port po21: [2] M.N.P20
  async command cmd4()
  telemetry ch3: F32 update on change
  product container cont1
  sync input port pi22: [3] M.N.P20
  product container cont4
  output port po8: [3] M.N.P20
  guarded input port pi32: [2] M.N.P20
  guarded command cmd18(a0: I64, a1: S15)
  telemetry ch4: M.A18 update on change
  product container cont3
  event ev0(a0: U16) severity diagnostic format "e {}"
  product record rec0: K.S5
  async command cmd7(a0: M.A14, a1: I16)
  param prm4: I32 default 1
  product container cont5
  sync input port pi23: [6] M.N.P20
  sync input port pi6: M.N.P20
  guarded input port pi2: M.N.P20
  sync command cmd16(a0: M.A18, a1: M.A18)
  guarded input port pi15: [3] M.N.P20
  sync input port pi9: [6] M.N.P20
  output port po18: [6] M.N.P20
  guarded command cmd32()
  guarded command cmd24(a0: A4)
  output port po28: [6] M.N.P20
  telemetry ch2: I16 update on change
  sync input port pi0: [3] M.N.P20
  async input port pi31: [6] M.N.P20
  guarded command cmd0(a0: K.T3, a1: M.N.A16)
  async command cmd22(a0: K.S5)
  output port po27: [3] M.N.P20
  async command cmd3(a0: M.A14, a1: M.S13)
}
module M {
module N {
passive component C31 {
  event port eventOut
  product request port productRequestOut
  sync product recv port productRecvIn
  param get port prmGetOut
  text event port textEventOut
  param set port prmSetOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  time get port timeGetOut
  product get port productGetOut
  command recv port cmdIn
  telemetry port tlmOut
  product send port productSendOut
  output port po0: [3] M.N.P20
  import M.If21
  telemetry ch0: F64 id 0x0 update on change
  telemetry ch1: M.A14
  telemetry ch2: U32 id 0x6
  telemetry ch3: F32 id 0x9
  telemetry ch4: I16 update on change
  telemetry ch5: U32
  telemetry ch6: U8 id 0x12
  telemetry ch7: U64 id 0x15
  telemetry ch8: M.A14 update on change
  telemetry ch9: M.S13 id 0x1B
  telemetry ch10: F64 id 0x1E update on change
  telemetry ch11: M.N.A16 update on change
  telemetry ch12: I8 id 0x24
  telemetry ch13: U32 update on change
  telemetry ch14: I16 update on change
  telemetry ch15: K.T3 id 0x2D
  telemetry ch16: F32
  telemetry ch17: U32
  telemetry ch18: bool id 0x36 update on change
  telemetry ch19: I8 update on change
  telemetry ch20: string size 8
  telemetry ch21: M.A14 id 0x3F update on change
  telemetry ch22: I32 update on change
  telemetry ch23: F32
  telemetry ch24: F32 id 0x48
  telemetry ch25: F32 update on change
  telemetry ch26: I8 id 0x4E
  telemetry ch27: A4 id 0x51 update on change
  telemetry ch28: I32 id 0x54 update on change
  telemetry ch29: K.E11 id 0x57 update on change
  telemetry ch30: F64
  telemetry ch31: M.S13 update on change
  telemetry ch32: K.T3
  event ev0() severity warning low id 0x0 format "e"
  sync command cmd0(a0: string size 34)
  sync command cmd1(a0: K.E19)
  guarded command cmd2(a0: M.N.A16, a1: M.N.S9)
  guarded command cmd3()
  sync command cmd4()
  sync command cmd5(a0: I32)
  sync command cmd6(a0: M.A14)
  sync command cmd7()
  guarded command cmd8()
  guarded command cmd9(a0: K.E19)
  guarded command cmd10(a0: I64)
  guarded command cmd11()
  sync command cmd12(a0: I64)
  guarded command cmd13()
  guarded command cmd14()
  guarded command cmd15(a0: M.A14, a1: I8)
  sync command cmd16(a0: U64, a1: bool)
  guarded command cmd17(a0: M.N.A16, a1: M.N.A16)
  sync command cmd18()
  sync command cmd19(a0: U64)
  guarded command cmd20(a0: M.S13, a1: I8)
  guarded command cmd21()
  guarded command cmd22(a0: bool, a1: U8)
  sync command cmd23()
  sync command cmd24(a0: A4, a1: M.A14)
  guarded command cmd25(a0: U8)
  guarded command cmd26()
  guarded command cmd27()
  guarded command cmd28(a0: A4, a1: M.N.A16)
  sync command cmd29(a0: bool, a1: K.S5)
  sync command cmd30(a0: A4)
  guarded command cmd31(a0: M.S13)
  guarded command cmd32(a0: K.T3, a1: K.E19)
  param prm0: F32 default 1 id 0x0
  product record rec0: U64
  product record rec1: U16
  product record rec2: bool array
  product record rec3: U16
  product record rec4: K.E11 array id 0xC
  product record rec5: bool
  product record rec6: I64 id 0x12
  product container cont0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4
}
}
}
module M {
instance i34: M.N.C31 base id 0x30000
}
module M {
module N {
instance i37: M.C29 base id 0x60000 queue size 10
}
}
module M {
instance i39: M.N.C31 base id 0x80000
}
