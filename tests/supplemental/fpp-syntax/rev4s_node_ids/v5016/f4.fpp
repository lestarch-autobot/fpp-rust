module M {
module N {
dictionary type T10 = U8
}
}
module M {
module N {
dictionary enum E15: U8 { K0 }
}
}
module M {
port P26()
}
module M {
queued component C35 {
  product request port productRequestOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  product get port productGetOut
  time get port timeGetOut
  event port eventOut
  param set port prmSetOut
  text event port textEventOut
  telemetry port tlmOut
  product send port productSendOut
  command recv port cmdIn
  param get port prmGetOut
  product container cont22
  param prm1: I32 default 1
  param prm27: U16 default 1
  event ev18(a0: M.AaS19, a1: M.N.S5) severity diagnostic format "e {} {}"
  product container cont30
  product container cont26
  async command cmd8(a0: I32, a1: I8)
  telemetry ch20: F32
  sync command cmd13(a0: M.N.S5, a1: M.T6)
  param prm19: I8 default 1
  guarded command cmd29()
  product container cont10
  telemetry ch25: M.S13 update on change
  telemetry ch7: F32 update on change
  event ev5() severity warning low format "e"
  product container cont19
  async command cmd21(a0: M.N.E15, a1: F32)
  param prm0: U16 default 1
  event ev16(a0: M.E7, a1: M.N.T10) severity activity high format "e {} {}"
  telemetry ch14: I64
  sync command cmd10(a0: I16)
  product container cont9
  sync command cmd3()
  guarded command cmd0(a0: M.N.S14, a1: M.S1)
  async command cmd9(a0: M.S2)
  output port po2: [3] K.P27
  telemetry ch32: I16
  event ev17(a0: F32, a1: M.N.S5) severity diagnostic format "e {} {}"
  internal port ip0(a0: M.N.E15)
  param prm17: U64 default 1
  param prm10: U64 default 1
  param prm31: U16 default 1
  telemetry ch4: I16 update on change
  sync command cmd1(a0: M.N.S5, a1: U16)
  output port po0: M.N.P24
  param prm13: F64 default 1
  event ev15() severity activity high format "e"
  telemetry ch26: I8 update on change
  event ev20(a0: U64) severity diagnostic format "e {}"
  async command cmd15()
  product container cont1
  guarded command cmd27()
  sync command cmd22()
  product container cont6
  product container cont32
  param prm15: I64 default 1
  param prm7: I32 default 1
  telemetry ch33: M.S17 update on change
  guarded command cmd28(a0: U64)
  event ev28() severity diagnostic format "e"
  product container cont11
  product container cont4
  param prm4: I64 default 1
  async command cmd31()
  guarded input port pi7: [6] K.P27
  event ev21(a0: I16, a1: I8) severity activity high format "e {} {}"
  output port po4: [3] M.P25
  product container cont33
  event ev27() severity warning low format "e"
  event ev14(a0: K.E23, a1: M.N.A9) severity warning low format "e {} {}"
  telemetry ch29: I8
  param prm9: U16 default 1
  product container cont0
  telemetry ch24: M.AaA22 update on change
  event ev3(a0: S18) severity activity high format "e {}"
  product container cont16
  product record rec1: U64 array
  output port po8: [6] M.N.P24
  telemetry ch19: K.E23 update on change
  event ev23(a0: M.N.T10, a1: bool) severity warning low format "e {} {}"
  telemetry ch23: U8 update on change
  sync command cmd17(a0: U8)
  telemetry ch5: U16
  guarded command cmd30(a0: M.S13)
  guarded command cmd18()
  event ev30() severity activity high format "e"
  product container cont8
  async command cmd24(a0: M.AaA22)
  telemetry ch17: I8 update on change
  event ev2() severity activity high format "e"
  product container cont28
  param prm3: I32 default 1
  event ev31() severity warning low format "e"
  telemetry ch10: U32
  param prm6: U8 default 1
  event ev22(a0: U16) severity warning low format "e {}"
  telemetry ch30: U64
  event ev33(a0: M.AaS19) severity activity high format "e {}"
  telemetry ch6: U64 update on change
  param prm23: I8 default 1
  event ev29(a0: string, a1: I16) severity diagnostic format "e {} {}"
  product container cont18
  product container cont15
  event ev10() severity diagnostic format "e"
  param prm30: F32 default 1
  guarded command cmd7()
  sync command cmd14(a0: I32)
  param prm2: U16 default 1
  param prm21: U32 default 1
  telemetry ch28: K.E11 update on change
  sync command cmd23(a0: M.S17)
  param prm29: F32 default 1
  product container cont14
  guarded input port pi5: K.P27
  param prm24: U32 default 1
  product container cont27
  product container cont24
  param prm20: U32 default 1
  event ev24(a0: string) severity diagnostic format "e {}"
  telemetry ch27: F32
  telemetry ch1: M.AaA22 update on change
  param prm14: F64 default 1
  product container cont13
  telemetry ch18: U16
  sync command cmd2()
  output port po1: [6] K.P27
  param prm18: I32 default 1
  event ev7(a0: M.S17) severity diagnostic format "e {}"
  product container cont25
  product container cont31
  telemetry ch22: K.E23 update on change
  sync command cmd12()
  telemetry ch2: U8 update on change
  output port po3: M.P26
  telemetry ch11: M.N.A3 update on change
  event ev26(a0: U16) severity warning low format "e {}"
  telemetry ch0: BBS16
  telemetry ch9: I32 update on change
  event ev9(a0: S18, a1: I64) severity diagnostic format "e {} {}"
  async command cmd11(a0: M.S17, a1: M.N.A9)
  product container cont12
  event ev4(a0: M.N.A3) severity warning low format "e {}"
  event ev11(a0: M.N.A3) severity activity high format "e {}"
  sync command cmd20(a0: U8)
  async command cmd25()
  telemetry ch15: I32 update on change
  guarded command cmd19(a0: K.T12)
  telemetry ch12: U8
  param prm25: I16 default 1
  event ev12(a0: M.AaS19) severity activity high format "e {}"
  product record rec0: F64
  param prm33: I8 default 1
  product container cont29
  param prm5: I16 default 1
  telemetry ch16: U16 update on change
  telemetry ch21: M.S13
  import M.If29
  event ev32(a0: K.E11) severity diagnostic format "e {}"
  async command cmd6(a0: M.S13, a1: M.T6)
  sync input port pi6: [3] K.P27
  param prm12: I16 default 1
  param prm32: U64 default 1
  guarded command cmd5(a0: I64, a1: M.N.A9)
  param prm16: I32 default 1
  async command NOP
  telemetry ch8: U64 update on change
  guarded command cmd16()
  import M.If30
  param prm11: I32 default 1
  event ev13(a0: I8) severity diagnostic format "e {}"
  telemetry ch13: F32
  product container cont21
  param prm8: I64 default 1
  product container cont20
  async command cmd33()
  product container cont23
  async command cmd4()
  telemetry ch31: U32 update on change
  async command cmd26(a0: M.S13, a1: U32)
  event ev1(a0: I64) severity activity high format "e {}"
  product container cont5
  product container cont7
  event ev25(a0: M.N.S5) severity activity high format "e {}"
  event ev8(a0: I16) severity warning low format "e {}"
  param prm26: F32 default 1
  guarded command cmd32(a0: M.AaA22)
  event ev19() severity diagnostic format "e"
  product container cont3
  event ev6(a0: M.N.S14, a1: U32) severity warning low format "e {} {}"
  param prm22: U16 default 1
  product container cont2
  event ev0(a0: M.N.A3, a1: M.AaS19) severity activity high format "e {} {}"
  telemetry ch3: bool
  param prm28: I16 default 1
  product container cont17
}
}
struct BBS16 { f1: [3] U16, f2: M.N.A3, f0: U64, f3: U64, f4: K.E11 }
module M {
module N {
struct S14 { f19: M.S1, f23: M.S2, f25: [1] K.E11, f10: U16, f18: I16, f8: U64, f3: M.S1, f7: M.S1, f1: I32, f27: I32, f15: U64, f29: U16, f13: U16, f2: [2] U32, f28: U64, f0: F64, f6: [2] M.E7, f17: I64, f11: bool, f9: [1] M.S13, f31: M.T6, f32: U64, f14: I8, f12: M.S13, f24: M.T6, f22: I16, f33: I64, f16: [3] F32, f30: I64, f4: F64, f20: U8, f21: I16, f5: [3] I32, f26: U32 }
}
}
module M {
interface If30 {
  sync input port x1i0: [1] M.N.P24
  output port x1o1: [6] K.P27
  guarded input port x1i2: [3] M.P26
  output port x1o3: [1] M.P26
}
}
module M {
queued component C36 {
  product request port productRequestOut
  event port eventOut
  sync product recv port productRecvIn
  param set port prmSetOut
  command recv port cmdIn
  command reg port cmdRegOut
  time get port timeGetOut
  product send port productSendOut
  product get port productGetOut
  command resp port cmdResponseOut
  param get port prmGetOut
  telemetry port tlmOut
  text event port textEventOut
  internal port ip0(a0: M.S17, a1: I16)
  product container cont11
  product container cont1
  param prm21: F32 default 1
  param prm1: F64 default 1
  product container cont8
  output port po0: [6] M.P26
  async command cmd1(a0: string size 6)
  param prm10: F64 default 1
  sync command cmd10(a0: U32)
  guarded command cmd15(a0: M.N.A3, a1: string size 10)
  param prm6: I64 default 1
  param prm3: U16 default 1
  param prm2: U16 default 1
  param prm22: F32 default 1
  sync command cmd8()
  async command cmd9()
  sync command cmd4()
  param prm19: F64 default 1
  product container cont7
  param prm7: F64 default 1
  param prm9: I16 default 1
  async command cmd7(a0: K.E11, a1: I16)
  product container cont5
  param prm17: I32 default 1
  guarded command cmd14()
  guarded input port pi4: [3] K.P27
  param prm15: I32 default 1
  param prm23: U16 default 1
  product container cont2
  param prm25: U64 default 1
  guarded input port pi10: K.P27
  param prm28: I64 default 1
  param prm30: F64 default 1
  guarded command cmd11()
  param prm31: I16 default 1
  param prm11: U32 default 1
  guarded command cmd5()
  async command cmd0(a0: M.AaA22, a1: I32)
  param prm14: I16 default 1
  product container cont4
  param prm5: U64 default 1
  param prm33: F64 default 1
  param prm12: I16 default 1
  param prm16: U32 default 1
  param prm20: U64 default 1
  output port po3: [2] K.P27
  param prm32: U16 default 1
  guarded input port pi5: [6] M.P25
  param prm26: U64 default 1
  output port po1: [6] M.P26
  async command cmd16(a0: I32)
  param prm4: I32 default 1
  param prm24: U64 default 1
  product container cont0
  async command cmd6(a0: M.N.T10)
  guarded command cmd2(a0: M.S2, a1: M.N.E15)
  async input port pi2: [6] M.N.P24
  param prm18: I8 default 1
  guarded command cmd12()
  product container cont6
  product record rec0: M.S13 array
  product container cont3
  async command cmd3(a0: bool, a1: M.S2)
  product container cont10
  param prm13: F32 default 1
  sync input port pi9: M.P26
  param prm0: F32 default 1
  param prm29: I8 default 1
  param prm27: I16 default 1
  sync command cmd13(a0: I16, a1: U16)
  output port po7: [6] M.P25
  output port po6: [3] M.P26
  product container cont9
  output port po11: [3] M.P26
  sync input port pi8: M.P26
  param prm8: U8 default 1
}
}
struct S18 { f0: bool }
