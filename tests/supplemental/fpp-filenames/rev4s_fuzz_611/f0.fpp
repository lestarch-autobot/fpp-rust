module M {
constant c6 = { m0 = [1,2], m1 = 1 }
}
module M {
module N {
dictionary struct S7 { f4: M.E5, f27: F64, f1: M.E5, f7: I8, f10: I8, f11: M.E5, f24: I16, f23: U64, f3: I64, f8: U8, f26: M.E3, f18: F32, f28: U32, f12: I64, f30: U32, f2: [3] M.S1, f31: F64, f21: [2] U16, f9: M.S1, f20: I32, f5: M.E3, f16: M.E5, f32: F64, f0: F32, f6: string, f19: F32, f25: M.S1, f14: U64, f22: I64, f17: [1] F64, f13: bool, f15: F32, f29: I16 }
}
}
module M {
dictionary constant c9 = c4
}
module M {
module N {
port P17(a0: M.E3, a1: I8)
}
}
passive component AaC22 {
  product send port productSendOut
  product get port productGetOut
  time get port timeGetOut
  command reg port cmdRegOut
  param get port prmGetOut
  event port eventOut
  command recv port cmdIn
  telemetry port tlmOut
  param set port prmSetOut
  text event port textEventOut
  command resp port cmdResponseOut
  product request port productRequestOut
  sync product recv port productRecvIn
  output port po0: [2] K.P20
  guarded input port pi1: [3] M.N.P19
  guarded input port pi2: [6] M.P16
  guarded input port pi3: [3] K.P20
  output port po4: [3] P15
  output port po5: [1] P15
  sync input port pi6: [6] M.N.P19
  guarded input port pi7: [3] K.P18
  guarded input port pi8: P15
  output port po9: [3] M.N.P19
  guarded input port pi10: [2] K.P20
  output port po11: [6] P15
  output port po12: P15
  output port po13: M.N.P19
  sync input port pi14: [6] M.N.P19
  guarded input port pi15: [3] K.P18
  sync input port pi16: [3] M.N.P17
  output port po17: [6] M.N.P19
  output port po18: K.P20
  sync input port pi19: [2] M.P16
  sync input port pi20: [3] M.N.P17
  guarded input port pi21: [6] K.P18
  output port po22: [2] M.P16
  guarded input port pi23: [3] M.N.P17
  sync input port pi24: M.N.P17
  sync input port pi25: [6] M.P16
  output port po26: [3] P15
  output port po27: [3] M.N.P17
  output port po28: [1] K.P18
  output port po29: [6] M.P16
  output port po30: [3] M.P16
  sync input port pi31: [3] M.N.P19
  guarded input port pi32: K.P20
  output port po33: M.P16
  import M.If21
  telemetry ch0: M.E3 id 0x0
  telemetry ch1: F32 update on change
  event ev0() severity diagnostic format "e"
  event ev1(a0: I16, a1: M.S8) severity warning low format "e {} {}"
  event ev2(a0: M.N.S10, a1: I32) severity warning low id 0x6 format "e {} {}"
  event ev3(a0: M.E3, a1: F64) severity diagnostic format "e {} {}"
  event ev4(a0: I16, a1: M.S1) severity activity high format "e {} {}"
  event ev5() severity warning low id 0xF format "e"
  event ev6() severity activity high id 0x12 format "e"
  event ev7(a0: K.A12, a1: K.A12) severity activity high id 0x15 format "e {} {}"
  event ev8(a0: M.S1, a1: M.E3) severity warning low format "e {} {}"
  event ev9() severity activity high id 0x1B format "e"
  event ev10(a0: I8) severity warning low format "e {}"
  event ev11(a0: F64, a1: M.E3) severity activity high id 0x21 format "e {} {}"
  event ev12() severity warning low id 0x24 format "e"
  event ev13(a0: bool) severity diagnostic format "e {}"
  event ev14(a0: M.S8, a1: M.S8) severity warning low id 0x2A format "e {} {}"
  event ev15() severity activity high format "e"
  event ev16() severity activity high format "e"
  event ev17(a0: M.S1, a1: M.N.S10) severity diagnostic id 0x33 format "e {} {}"
  event ev18(a0: string size 2) severity activity high format "e {}"
  event ev19(a0: M.S1, a1: K.A12) severity warning low id 0x39 format "e {} {}"
  event ev20(a0: M.N.S7) severity diagnostic id 0x3C format "e {}"
  event ev21(a0: M.E5, a1: M.S8) severity diagnostic format "e {} {}"
  event ev22(a0: string size 28, a1: I8) severity warning low format "e {} {}"
  event ev23(a0: bool) severity warning low id 0x45 format "e {}"
  event ev24(a0: U64) severity diagnostic format "e {}"
  event ev25(a0: U8, a1: I64) severity warning low id 0x4B format "e {} {}"
  event ev26(a0: U64, a1: M.N.S7) severity activity high id 0x4E format "e {} {}"
  event ev27(a0: I16) severity activity high id 0x51 format "e {}"
  event ev28(a0: I64) severity warning low format "e {}"
  event ev29(a0: I16) severity activity high format "e {}"
  event ev30(a0: M.E5) severity activity high id 0x5A format "e {}"
  event ev31(a0: M.N.S7, a1: M.S8) severity warning low id 0x5D format "e {} {}"
  event ev32(a0: U32) severity diagnostic format "e {}"
  sync command cmd0(a0: M.A11, a1: I8)
  guarded command cmd1(a0: U32)
  guarded command cmd2()
  guarded command cmd3(a0: M.E5)
  sync command cmd4(a0: K.A12, a1: M.E5)
  param prm0: U32 default 1 id 0x0
  param prm1: I16 default 1 id 0x3
  param prm2: U64 default 1
  param prm3: F32 default 1 id 0x9
  param prm4: I32 default 1 id 0xC
  param prm5: F64 default 1
  param prm6: I64 default 1
  param prm7: U8 default 1
  param prm8: U8 default 1
  param prm9: U32 default 1
  param prm10: U16 default 1
  param prm11: U8 default 1 id 0x21
  param prm12: U64 default 1 id 0x24
  param prm13: F64 default 1 id 0x27
  param prm14: I32 default 1
  param prm15: I16 default 1
  param prm16: F32 default 1
  param prm17: F64 default 1
  param prm18: I64 default 1
  param prm19: U16 default 1
  param prm20: I16 default 1
  param prm21: F32 default 1
  param prm22: I16 default 1
  param prm23: U64 default 1
  param prm24: F32 default 1 id 0x48
  param prm25: F32 default 1
  param prm26: I8 default 1
  param prm27: I32 default 1 id 0x51
  param prm28: U64 default 1 id 0x54
  param prm29: U32 default 1
  param prm30: I16 default 1 id 0x5A
  param prm31: I8 default 1
  param prm32: U8 default 1
  param prm33: I16 default 1 id 0x63
  product record rec0: M.A11 id 0x0
  product container cont0
}
module K {
passive component C23 {
  text event port textEventOut
  product send port productSendOut
  param get port prmGetOut
  param set port prmSetOut
  product request port productRequestOut
  time get port timeGetOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  event port eventOut
  command recv port cmdIn
  sync product recv port productRecvIn
  product get port productGetOut
  command reg port cmdRegOut
  output port po0: [2] M.N.P17
  output port po1: [3] M.P16
  output port po2: M.N.P17
  output port po3: [3] M.N.P19
  output port po4: K.P18
  output port po5: [2] K.P18
  sync input port pi6: [3] M.P16
  guarded input port pi7: [6] P15
  output port po8: [2] K.P18
  guarded input port pi9: M.N.P19
  output port po10: [2] M.P16
  output port po11: [3] M.N.P17
  output port po12: [1] P15
  guarded input port pi13: [3] M.P16
  sync input port pi14: [2] P15
  output port po15: K.P18
  sync input port pi16: [2] P15
  output port po17: P15
  guarded input port pi18: [1] P15
  output port po19: K.P18
  sync input port pi20: K.P20
  guarded input port pi21: [6] K.P18
  sync input port pi22: P15
  sync input port pi23: [2] M.P16
  output port po24: [1] P15
  sync input port pi25: [1] P15
  output port po26: M.P16
  output port po27: M.N.P19
  guarded input port pi28: [3] K.P20
  guarded input port pi29: M.P16
  output port po30: [6] P15
  output port po31: [2] M.P16
  guarded input port pi32: [6] M.P16
  import M.If21
  telemetry ch0: I32
  telemetry ch1: I32 id 0x3
  telemetry ch2: F64 id 0x6
  telemetry ch3: I64
  telemetry ch4: M.N.S7 id 0xC
  telemetry ch5: F64
  telemetry ch6: U64
  telemetry ch7: I8 update on change
  telemetry ch8: F32 update on change
  event ev0(a0: M.S8, a1: M.N.S10) severity warning low format "e {} {}"
  event ev1() severity warning low id 0x3 format "e"
  event ev2(a0: M.N.S7, a1: U64) severity activity high format "e {} {}"
  event ev3() severity activity high format "e"
  event ev4(a0: M.A11, a1: I8) severity warning low id 0xC format "e {} {}"
  event ev5(a0: M.N.S7) severity warning low id 0xF format "e {}"
  event ev6() severity diagnostic format "e"
  event ev7(a0: M.N.S10, a1: K.A12) severity warning low id 0x15 format "e {} {}"
  event ev8() severity warning low id 0x18 format "e"
  event ev9(a0: M.E3, a1: M.S1) severity diagnostic format "e {} {}"
  event ev10() severity diagnostic id 0x1E format "e"
  event ev11(a0: I64, a1: M.A13) severity activity high id 0x21 format "e {} {}"
  event ev12(a0: M.S8) severity activity high id 0x24 format "e {}"
  event ev13(a0: M.A13, a1: string) severity diagnostic id 0x27 format "e {} {}"
  event ev14(a0: I16, a1: bool) severity diagnostic format "e {} {}"
  event ev15(a0: M.S8, a1: M.E3) severity diagnostic format "e {} {}"
  event ev16(a0: M.S8, a1: U8) severity warning low format "e {} {}"
  event ev17(a0: M.N.S10) severity warning low id 0x33 format "e {}"
  event ev18(a0: U8) severity diagnostic format "e {}"
  event ev19(a0: M.A13, a1: I32) severity warning low format "e {} {}"
  event ev20(a0: M.N.S7, a1: string size 32) severity warning low format "e {} {}"
  event ev21(a0: U32) severity warning low format "e {}"
  event ev22() severity warning low id 0x42 format "e"
  event ev23(a0: M.N.S10) severity activity high id 0x45 format "e {}"
  event ev24(a0: I16, a1: M.E5) severity activity high format "e {} {}"
  event ev25(a0: M.A11, a1: M.E3) severity diagnostic id 0x4B format "e {} {}"
  event ev26(a0: bool, a1: U32) severity activity high id 0x4E format "e {} {}"
  event ev27(a0: M.S8, a1: M.E5) severity diagnostic format "e {} {}"
  event ev28(a0: M.N.S10, a1: M.S8) severity diagnostic format "e {} {}"
  event ev29(a0: M.N.S10, a1: M.A13) severity activity high id 0x57 format "e {} {}"
  event ev30() severity diagnostic id 0x5A format "e"
  event ev31(a0: F32, a1: K.A12) severity diagnostic id 0x5D format "e {} {}"
  event ev32(a0: M.A11, a1: M.A13) severity warning low format "e {} {}"
  sync command cmd0(a0: M.S1, a1: M.N.S7)
  guarded command cmd1(a0: I8, a1: M.S1)
  sync command cmd2(a0: M.A13)
  guarded command cmd3(a0: M.A13, a1: K.A12)
  sync command cmd4(a0: M.A13, a1: K.A12)
  param prm0: I64 default 1
  param prm1: I16 default 1
  param prm2: U8 default 1
  param prm3: I8 default 1 id 0x9
  param prm4: F32 default 1
  param prm5: U32 default 1
  product record rec0: M.N.S10
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
}
}
instance i25: AaC22 base id 0x20000
