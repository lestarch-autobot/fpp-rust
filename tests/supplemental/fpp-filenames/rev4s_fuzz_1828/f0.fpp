module M {
instance i22: M.C15 base id 0x60000 queue size 10
}
module M {
module N {
interface If7 {
  sync input port x1i0: M.P5
  guarded input port x1i1: [2] M.P5
  output port x1o2: [1] M.P5
  output port x1o3: M.P5
  output port x1o4: M.P5
  sync input port x1i5: [6] M.P5
  import M.N.If6
}
}
}
module M {
deployment topology AaTop24 {
  instance K.i21
  instance M.i17
  instance i20
  connections G0 {
    M.i17.po2 -> K.i21.x0i1[0]
    K.i21.x4o0 -> K.i21.x4i12[0]
    i20.x0o31 -> i20.x0i13[1]
    i20.x0o22[0] -> K.i21.x4i21[0]
    i20.x0o24 -> i20.x1i0
    i20.x0o24 -> K.i21.x0i23
    K.i21.x4o14 -> K.i21.x4i26
    K.i21.x0o28[0] -> i20.x0i9[0]
    K.i21.x4o4 -> K.i21.x4i31
    i20.x1o3 -> i20.x0i15[0]
    M.i17.po4 -> K.i21.x4i9
    M.i17.po5[0] -> i20.x0i17[0]
    M.i17.po3[0] -> K.i21.x0i20
    M.i17.po2 -> K.i21.x0i3[0]
    M.i17.po7 -> i20.x0i23[1]
    M.i17.po7[1] -> K.i21.x4i27[0]
    i20.x0o25[0] -> i20.x0i17
    K.i21.x0o29 -> i20.x1i5
    K.i21.x0o22[0] -> i20.x0i23
    K.i21.x0o7 -> i20.pi0
    i20.x1o4[0] -> i20.x0i23
    K.i21.x4o7 -> K.i21.x0i23
    M.i17.po5 -> i20.x0i23
    i20.x0o30 -> i20.x0i20
    K.i21.x4o3[0] -> i20.x0i23[0]
    i20.x0o16 -> K.i21.x0i8
    i20.x0o7 -> K.i21.x0i15[0]
    M.i17.po1[0] -> K.i21.x4i30
  }
  connections G1 {
    i20.x0o7 -> i20.pi0
    K.i21.x0o25[0] -> K.i21.x0i8[2]
    i20.x0o19 -> K.i21.x4i15[5]
    K.i21.x0o2 -> K.i21.x0i15[0]
    M.i17.po5[2] -> K.i21.x0i9[3]
    K.i21.x4o23 -> K.i21.x0i17
    M.i17.po4 -> i20.x0i26
  }
  connections G2 {
    M.i17.po5 -> K.i21.x0i18[0]
    M.i17.po3 -> K.i21.x4i5[0]
    i20.x0o30 -> K.i21.x0i21
    M.i17.po5 -> K.i21.x0i20
    K.i21.x4o1 -> K.i21.x0i20
    K.i21.x4o6[0] -> M.i17.pi8[0]
    K.i21.x4o0 -> K.i21.x4i21
    M.i17.po5[5] -> K.i21.x0i8[1]
    M.i17.po3[2] -> K.i21.x0i6[2]
    i20.x0o16[1] -> K.i21.x4i8
    i20.x0o31 -> i20.x0i20[0]
  }
  connections G3 {
    i20.x0o5 -> K.i21.x0i15
    K.i21.x0o12[0] -> K.i21.x4i33
    K.i21.x0o19[0] -> M.i17.pi8[0]
    i20.x0o16[2] -> i20.x0i13[4]
  }
  connections G4 {
    i20.x0o33[0] -> i20.x0i3
  }
}
}
module M {
module N {
queued component BBC14 {
  command reg port cmdRegOut
  param set port prmSetOut
  command recv port cmdIn
  time get port timeGetOut
  command resp port cmdResponseOut
  event port eventOut
  telemetry port tlmOut
  param get port prmGetOut
  product send port productSendOut
  text event port textEventOut
  product request port productRequestOut
  sync product recv port productRecvIn
  product get port productGetOut
  output port po0: [3] M.P5
  output port po1: [2] M.P5
  sync input port pi2: M.P5
  output port po3: [3] M.P5
  output port po4: [3] M.P5
  sync input port pi5: [3] M.P5
  output port po6: [3] M.P5
  import M.If9
  async command NOP
  telemetry ch0: U16
  telemetry ch1: I16 id 0x3
  telemetry ch2: I16 id 0x6 update on change
  telemetry ch3: U16 id 0x9 update on change
  telemetry ch4: M.S1
  event ev0() severity activity high id 0x0 format "e"
  event ev1() severity warning low id 0x3 format "e"
  event ev2(a0: M.S1) severity activity high id 0x6 format "e {}"
  event ev3(a0: M.S1) severity activity high format "e {}"
  event ev4(a0: A3) severity diagnostic format "e {}"
  event ev5() severity diagnostic format "e"
  event ev6(a0: M.S1, a1: I16) severity diagnostic format "e {} {}"
  event ev7() severity diagnostic id 0x15 format "e"
  event ev8() severity warning low id 0x18 format "e"
  event ev9(a0: M.S1, a1: A3) severity warning low id 0x1B format "e {} {}"
  event ev10(a0: U8, a1: A3) severity activity high format "e {} {}"
  event ev11(a0: I64, a1: M.S1) severity activity high format "e {} {}"
  event ev12(a0: F64) severity warning low format "e {}"
  event ev13(a0: U8, a1: A3) severity activity high id 0x27 format "e {} {}"
  event ev14() severity diagnostic id 0x2A format "e"
  event ev15(a0: M.S1, a1: I32) severity diagnostic id 0x2D format "e {} {}"
  event ev16(a0: M.A2, a1: A3) severity warning low id 0x30 format "e {} {}"
  event ev17() severity diagnostic format "e"
  event ev18(a0: M.S1, a1: U64) severity warning low format "e {} {}"
  event ev19() severity warning low id 0x39 format "e"
  event ev20(a0: M.A2, a1: F64) severity diagnostic format "e {} {}"
  event ev21(a0: bool, a1: M.A2) severity diagnostic format "e {} {}"
  event ev22() severity activity high format "e"
  event ev23(a0: bool) severity warning low format "e {}"
  event ev24(a0: I8, a1: M.A2) severity warning low format "e {} {}"
  event ev25(a0: A3) severity diagnostic format "e {}"
  event ev26(a0: U16) severity diagnostic id 0x4E format "e {}"
  event ev27(a0: I32, a1: M.S1) severity warning low format "e {} {}"
  event ev28(a0: I8, a1: F64) severity diagnostic format "e {} {}"
  event ev29(a0: A3) severity warning low format "e {}"
  event ev30(a0: bool) severity warning low id 0x5A format "e {}"
  event ev31(a0: string size 3, a1: M.A2) severity warning low id 0x5D format "e {} {}"
  event ev32(a0: U32, a1: I32) severity activity high format "e {} {}"
  event ev33(a0: A3) severity warning low format "e {}"
  async command cmd0(a0: M.A2, a1: M.S1)
  guarded command cmd1(a0: M.S1, a1: U8)
  guarded command cmd2()
  sync command cmd3(a0: M.A2, a1: U64)
  sync command cmd4()
  async command cmd5(a0: A3, a1: A3)
  async command cmd6(a0: U64, a1: A3)
  sync command cmd7(a0: U32, a1: M.A2)
  guarded command cmd8()
  async command cmd9(a0: I64, a1: A3)
  sync command cmd10(a0: M.S1)
  guarded command cmd11(a0: M.S1)
  sync command cmd12(a0: A3)
  sync command cmd13()
  sync command cmd14()
  sync command cmd15(a0: M.A2, a1: M.A2)
  guarded command cmd16(a0: M.S1, a1: I8)
  guarded command cmd17(a0: M.S1)
  async command cmd18(a0: F64)
  sync command cmd19(a0: A3)
  sync command cmd20(a0: F64)
  sync command cmd21(a0: A3)
  sync command cmd22(a0: U16)
  async command cmd23(a0: A3)
  sync command cmd24(a0: U8, a1: M.A2)
  async command cmd25(a0: bool, a1: M.S1)
  sync command cmd26(a0: U32)
  async command cmd27(a0: A3)
  guarded command cmd28(a0: I8, a1: F32)
  guarded command cmd29(a0: U64, a1: M.A2)
  guarded command cmd30()
  sync command cmd31()
  sync command cmd32(a0: string size 28, a1: I16)
  guarded command cmd33()
  param prm0: I64 default 1 id 0x0
  param prm1: F32 default 1 id 0x3
  param prm2: U8 default 1
  param prm3: F32 default 1
  param prm4: F32 default 1
  param prm5: F64 default 1 id 0xF
  param prm6: I16 default 1
  param prm7: U64 default 1
  param prm8: F32 default 1 id 0x18
  param prm9: I16 default 1
  param prm10: I16 default 1
  param prm11: U16 default 1
  param prm12: I16 default 1
  param prm13: I16 default 1 id 0x27
  param prm14: U64 default 1 id 0x2A
  param prm15: I16 default 1
  param prm16: U64 default 1 id 0x30
  param prm17: F32 default 1 id 0x33
  param prm18: U16 default 1 id 0x36
  param prm19: I16 default 1
  param prm20: U16 default 1
  param prm21: I8 default 1
  param prm22: U32 default 1
  param prm23: U64 default 1 id 0x45
  param prm24: I64 default 1
  param prm25: I8 default 1 id 0x4B
  param prm26: I64 default 1
  param prm27: U8 default 1
  param prm28: I32 default 1 id 0x54
  param prm29: I32 default 1 id 0x57
  param prm30: F32 default 1 id 0x5A
  param prm31: I16 default 1
  param prm32: I32 default 1 id 0x60
  param prm33: I64 default 1
  product record rec0: A3
  product record rec1: M.S1
  product record rec2: A3 id 0x6
  product record rec3: M.A2
  product record rec4: A3
  product record rec5: U32
  product record rec6: A3 array
  product record rec7: A3 id 0x15
  product record rec8: M.A2
  product record rec9: I8 id 0x1B
  product record rec10: M.S1 array
  product record rec11: M.A2
  product record rec12: F32 id 0x24
  product record rec13: M.S1
  product record rec14: M.A2 id 0x2A
  product record rec15: M.S1 id 0x2D
  product record rec16: I32 id 0x30
  product record rec17: M.A2 id 0x33
  product record rec18: I32
  product record rec19: U64 array
  product record rec20: U32 id 0x3C
  product record rec21: M.A2
  product record rec22: A3 array
  product record rec23: M.A2 id 0x45
  product record rec24: U64
  product record rec25: I32 id 0x4B
  product record rec26: A3 id 0x4E
  product record rec27: U32 array id 0x51
  product record rec28: A3 array
  product record rec29: M.A2 array id 0x57
  product record rec30: A3 array
  product record rec31: F32
  product record rec32: M.S1
  product record rec33: F32 array
  product container cont0
  product container cont1
  product container cont2
  product container cont3
  product container cont4 id 0xC
}
}
}
module M {
instance i17: M.C16 base id 0x10000 queue size 10
}
module M {
instance i18: M.C15 base id 0x20000 queue size 10
}
module M {
module N {
interface If6 {
  output port x0o0: [6] M.P5
  sync input port x0i1: [2] M.P5
  output port x0o2: [3] M.P5
  guarded input port x0i3: M.P5
  guarded input port x0i4: [6] M.P5
  output port x0o5: [6] M.P5
  guarded input port x0i6: [3] M.P5
  output port x0o7: [2] M.P5
  sync input port x0i8: [3] M.P5
  guarded input port x0i9: [6] M.P5
  output port x0o10: [3] M.P5
  sync input port x0i11: [3] M.P5
  output port x0o12: [2] M.P5
  sync input port x0i13: [6] M.P5
  guarded input port x0i14: M.P5
  guarded input port x0i15: [2] M.P5
  output port x0o16: [6] M.P5
  sync input port x0i17: M.P5
  guarded input port x0i18: M.P5
  output port x0o19: [2] M.P5
  sync input port x0i20: [2] M.P5
  guarded input port x0i21: [3] M.P5
  output port x0o22: M.P5
  guarded input port x0i23: [2] M.P5
  output port x0o24: [2] M.P5
  output port x0o25: M.P5
  sync input port x0i26: M.P5
  output port x0o27: M.P5
  output port x0o28: M.P5
  output port x0o29: [3] M.P5
  output port x0o30: [6] M.P5
  output port x0o31: [2] M.P5
  output port x0o32: M.P5
  output port x0o33: [3] M.P5
}
}
}
module M {
interface If9 {
  output port x3o0: M.P5
  guarded input port x3i1: [3] M.P5
  output port x3o2: [2] M.P5
  sync input port x3i3: [3] M.P5
  output port x3o4: M.P5
  output port x3o5: M.P5
  output port x3o6: M.P5
  guarded input port x3i7: [6] M.P5
  output port x3o8: M.P5
}
}
module M {
dictionary struct S1 { f14: [3] U64, f31: U8, f2: I64, f21: I8, f5: F64, f20: U32, f1: I32, f30: [2] I64, f25: [1] I64, f11: F64, f3: I16, f10: U8, f4: U8, f29: U8, f22: string size 31, f0: [3] U64, f6: [3] F64, f7: bool, f27: U64, f15: F64, f18: string, f28: F32, f19: I16, f23: U64, f9: [3] F64, f12: [2] U64, f8: I16, f16: I64, f13: I32, f32: U8, f17: I32, f33: I16, f26: U64, f24: [2] string }
}
module K {
instance i19: M.C11 base id 0x30000 queue size 10 stack size 1024 priority 5
}
instance i20: M.C11 base id 0x40000 queue size 10 stack size 1024 priority 5
module M {
queued component C16 {
  time get port timeGetOut
  param set port prmSetOut
  telemetry port tlmOut
  command recv port cmdIn
  product request port productRequestOut
  event port eventOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  product send port productSendOut
  param get port prmGetOut
  command resp port cmdResponseOut
  text event port textEventOut
  product get port productGetOut
  async input port pi0: M.P5
  output port po1: M.P5
  output port po2: [2] M.P5
  output port po3: [6] M.P5
  output port po4: [3] M.P5
  output port po5: [6] M.P5
  sync input port pi6: [1] M.P5
  output port po7: [2] M.P5
  async input port pi8: M.P5
  telemetry ch0: U8 update on change
  telemetry ch1: M.S1
  telemetry ch2: M.A2 update on change
  telemetry ch3: A3 id 0x9
  telemetry ch4: M.S1 id 0xC
  telemetry ch5: M.S1 id 0xF
  telemetry ch6: U64 id 0x12
  telemetry ch7: F32 id 0x15 update on change
  telemetry ch8: F32 update on change
  telemetry ch9: M.S1 id 0x1B
  telemetry ch10: M.A2
  telemetry ch11: U32 update on change
  telemetry ch12: I32 id 0x24 update on change
  telemetry ch13: I8
  telemetry ch14: F32
  telemetry ch15: bool id 0x2D
  telemetry ch16: F64 id 0x30
  telemetry ch17: I32 update on change
  telemetry ch18: U64 id 0x36
  telemetry ch19: U32 update on change
  telemetry ch20: I32 id 0x3C
  telemetry ch21: A3
  telemetry ch22: A3 update on change
  telemetry ch23: I64
  telemetry ch24: I8 update on change
  telemetry ch25: string size 24
  telemetry ch26: M.S1
  telemetry ch27: U8 update on change
  telemetry ch28: M.A2 id 0x54
  telemetry ch29: M.S1 id 0x57
  telemetry ch30: A3 id 0x5A update on change
  telemetry ch31: F32 update on change
  telemetry ch32: I16 update on change
  telemetry ch33: U8 id 0x63 update on change
  event ev0() severity warning low format "e"
  event ev1(a0: M.S1, a1: M.S1) severity warning low format "e {} {}"
  event ev2(a0: M.A2) severity activity high id 0x6 format "e {}"
  event ev3(a0: A3, a1: F64) severity activity high id 0x9 format "e {} {}"
  event ev4(a0: M.A2, a1: A3) severity activity high format "e {} {}"
  event ev5(a0: A3) severity warning low format "e {}"
  event ev6(a0: U8, a1: M.S1) severity activity high id 0x12 format "e {} {}"
  event ev7(a0: A3, a1: U16) severity diagnostic format "e {} {}"
  event ev8(a0: I8, a1: U32) severity warning low id 0x18 format "e {} {}"
  event ev9(a0: U16) severity activity high id 0x1B format "e {}"
  event ev10(a0: A3, a1: M.S1) severity diagnostic format "e {} {}"
  event ev11(a0: A3, a1: I8) severity diagnostic id 0x21 format "e {} {}"
  event ev12() severity warning low format "e"
  event ev13(a0: U64, a1: F64) severity activity high id 0x27 format "e {} {}"
  event ev14(a0: I8, a1: U16) severity warning low format "e {} {}"
  event ev15() severity activity high format "e"
  event ev16() severity diagnostic id 0x30 format "e"
  event ev17(a0: I32, a1: U16) severity warning low format "e {} {}"
  event ev18(a0: M.A2, a1: F32) severity diagnostic format "e {} {}"
  event ev19(a0: I32) severity warning low format "e {}"
  event ev20(a0: F32) severity diagnostic format "e {}"
  event ev21(a0: M.A2) severity warning low format "e {}"
  event ev22(a0: U16, a1: M.A2) severity activity high id 0x42 format "e {} {}"
  event ev23() severity diagnostic id 0x45 format "e"
  event ev24(a0: M.A2, a1: M.A2) severity warning low id 0x48 format "e {} {}"
  event ev25() severity warning low id 0x4B format "e"
  event ev26(a0: bool) severity warning low id 0x4E format "e {}"
  event ev27(a0: I32, a1: U8) severity activity high format "e {} {}"
  event ev28(a0: M.A2, a1: A3) severity diagnostic id 0x54 format "e {} {}"
  event ev29() severity warning low id 0x57 format "e"
  event ev30() severity activity high format "e"
  event ev31(a0: M.A2) severity activity high format "e {}"
  event ev32(a0: A3) severity activity high format "e {}"
  event ev33() severity diagnostic format "e"
  sync command cmd0(a0: M.A2)
  async command cmd1(a0: M.A2, a1: M.A2)
  guarded command cmd2()
  guarded command cmd3(a0: A3)
  guarded command cmd4()
  async command cmd5(a0: U32)
  async command cmd6(a0: M.S1)
  sync command cmd7(a0: M.A2, a1: I32)
  sync command cmd8(a0: U16)
  async command cmd9()
  async command cmd10(a0: A3, a1: A3)
  sync command cmd11(a0: M.S1, a1: M.A2)
  param prm0: U64 default 1 id 0x0
  param prm1: I16 default 1
  param prm2: I64 default 1
  param prm3: I64 default 1 id 0x9
  param prm4: I8 default 1
  product record rec0: I64 id 0x0
  product record rec1: A3
  product record rec2: M.S1 id 0x6
  product record rec3: M.S1 id 0x9
  product record rec4: F64
  product record rec5: M.S1 id 0xF
  product record rec6: string size 9
  product record rec7: bool id 0x15
  product record rec8: M.A2 array id 0x18
  product record rec9: I32
  product record rec10: M.S1 array id 0x1E
  product record rec11: M.A2 id 0x21
  product record rec12: A3
  product record rec13: A3 id 0x27
  product record rec14: A3 array id 0x2A
  product record rec15: I32 id 0x2D
  product record rec16: I32 array
  product record rec17: A3
  product record rec18: M.S1 id 0x36
  product record rec19: U64
  product record rec20: A3 id 0x3C
  product record rec21: M.S1
  product record rec22: F32 array id 0x42
  product record rec23: M.A2 id 0x45
  product record rec24: M.S1 id 0x48
  product record rec25: M.A2 id 0x4B
  product record rec26: F64 id 0x4E
  product record rec27: M.A2 array
  product record rec28: M.A2 id 0x54
  product record rec29: M.A2
  product record rec30: U16 id 0x5A
  product record rec31: I32 id 0x5D
  product record rec32: F32 id 0x60
  product record rec33: M.A2 id 0x63
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10
  product container cont11 id 0x21
  product container cont12
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16
  product container cont17
  product container cont18
  product container cont19
  product container cont20 id 0x3C
  product container cont21 id 0x3F
  product container cont22 id 0x42
  product container cont23
  product container cont24
  product container cont25
  product container cont26
  product container cont27 id 0x51
  product container cont28
  product container cont29 id 0x57
  product container cont30 id 0x5A
  product container cont31 id 0x5D
  product container cont32 id 0x60
  product container cont33 id 0x63
}
}
include "inc.fppi"
module M {
module N {
interface If10 {
  output port x4o0: [3] M.P5
  output port x4o1: M.P5
  output port x4o2: [3] M.P5
  output port x4o3: [2] M.P5
  output port x4o4: M.P5
  guarded input port x4i5: [1] M.P5
  output port x4o6: M.P5
  output port x4o7: M.P5
  sync input port x4i8: M.P5
  guarded input port x4i9: [6] M.P5
  output port x4o10: [2] M.P5
  output port x4o11: [2] M.P5
  guarded input port x4i12: [2] M.P5
  output port x4o13: M.P5
  output port x4o14: M.P5
  sync input port x4i15: [6] M.P5
  output port x4o16: M.P5
  output port x4o17: M.P5
  output port x4o18: [1] M.P5
  guarded input port x4i19: M.P5
  guarded input port x4i20: [6] M.P5
  guarded input port x4i21: M.P5
  guarded input port x4i22: M.P5
  output port x4o23: [3] M.P5
  output port x4o24: [2] M.P5
  output port x4o25: [2] M.P5
  sync input port x4i26: [6] M.P5
  sync input port x4i27: [2] M.P5
  sync input port x4i28: M.P5
  output port x4o29: [1] M.P5
  sync input port x4i30: M.P5
  sync input port x4i31: M.P5
  output port x4o32: [3] M.P5
  guarded input port x4i33: M.P5
  import M.N.If6
}
}
}
module M {
interface If8 {
  guarded input port x2i0: [6] M.P5
  output port x2o1: [3] M.P5
  output port x2o2: [3] M.P5
  sync input port x2i3: M.P5
  guarded input port x2i4: M.P5
  sync input port x2i5: M.P5
  output port x2o6: [3] M.P5
  sync input port x2i7: M.P5
  guarded input port x2i8: [6] M.P5
  output port x2o9: M.P5
  output port x2o10: [3] M.P5
  guarded input port x2i11: [2] M.P5
  output port x2o12: [3] M.P5
  sync input port x2i13: [6] M.P5
  sync input port x2i14: [6] M.P5
  output port x2o15: [2] M.P5
  output port x2o16: [3] M.P5
  sync input port x2i17: [6] M.P5
  guarded input port x2i18: [6] M.P5
  output port x2o19: M.P5
  sync input port x2i20: [6] M.P5
  guarded input port x2i21: [1] M.P5
  sync input port x2i22: [3] M.P5
  output port x2o23: [3] M.P5
  output port x2o24: [3] M.P5
  output port x2o25: [6] M.P5
  guarded input port x2i26: [6] M.P5
  output port x2o27: M.P5
  guarded input port x2i28: [2] M.P5
  guarded input port x2i29: M.P5
  sync input port x2i30: M.P5
  output port x2o31: [3] M.P5
  guarded input port x2i32: [2] M.P5
  sync input port x2i33: [3] M.P5
  import M.N.If6
}
}
module K {
instance i21: M.C12 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module M {
deployment topology Top25 {
  instance K.i21
  instance K.i19
  instance M.i18
}
}
module M {
active component C11 {
  text event port textEventOut
  command recv port cmdIn
  command reg port cmdRegOut
  product request port productRequestOut
  event port eventOut
  param get port prmGetOut
  sync product recv port productRecvIn
  param set port prmSetOut
  product send port productSendOut
  time get port timeGetOut
  telemetry port tlmOut
  product get port productGetOut
  command resp port cmdResponseOut
  product container cont5
  param prm7: U64 default 1
  guarded command cmd14(a0: A3)
  telemetry ch24: I8 update on change
  product container cont32
  product record rec25: I8 array
  telemetry ch29: A3 update on change
  param prm2: F32 default 1
  param prm21: I64 default 1
  async command cmd2(a0: string)
  sync command cmd8()
  product container cont2
  product container cont25
  param prm8: U32 default 1
  telemetry ch27: U16 update on change
  param prm33: U64 default 1
  param prm17: F32 default 1
  product record rec18: U32 array
  param prm32: I32 default 1
  internal port ip0()
  telemetry ch19: U8 update on change
  param prm28: I8 default 1
  telemetry ch21: M.A2
  sync command cmd9(a0: M.A2)
  product record rec11: I8
  param prm3: U16 default 1
  product record rec29: M.A2
  telemetry ch13: bool
  telemetry ch30: A3
  product record rec26: M.S1 array
  product record rec3: U64 array
  telemetry ch18: A3 update on change
  product container cont18
  guarded command cmd5(a0: M.A2, a1: M.A2)
  product container cont8
  product container cont29
  guarded command cmd1()
  param prm12: U64 default 1
  product container cont23
  telemetry ch28: I32
  product record rec16: M.S1
  sync command cmd4(a0: I32)
  param prm22: U64 default 1
  product record rec17: I64 array
  product record rec30: M.S1 array
  telemetry ch10: U8
  param prm0: U64 default 1
  product record rec0: string
  product container cont15
  product record rec27: M.A2
  telemetry ch7: I8
  sync command cmd7(a0: M.A2, a1: U32)
  async input port pi0: M.P5
  event ev1() severity activity high format "e"
  telemetry ch1: M.A2
  product container cont11
  product record rec2: A3
  telemetry ch14: I16 update on change
  param prm14: I8 default 1
  product record rec12: A3
  product container cont30
  telemetry ch26: F32
  sync command cmd10(a0: A3)
  param prm31: F32 default 1
  telemetry ch22: U32
  param prm15: I8 default 1
  guarded command cmd16()
  telemetry ch0: A3 update on change
  telemetry ch15: F32
  product container cont14
  product record rec6: M.S1
  product container cont31
  product record rec32: M.S1
  product record rec1: U64
  product record rec23: U16
  product record rec5: I32
  async command cmd6(a0: M.A2)
  product record rec10: M.S1
  param prm23: I32 default 1
  guarded command cmd0(a0: A3, a1: bool)
  param prm26: U8 default 1
  product container cont19
  param prm29: U16 default 1
  param prm27: U32 default 1
  product record rec7: I16 array
  param prm30: U16 default 1
  product record rec28: M.A2
  param prm20: U16 default 1
  import M.N.If7
  product container cont21
  product record rec4: bool array
  telemetry ch20: M.A2
  product container cont3
  async command cmd13(a0: I64)
  telemetry ch23: M.S1
  product container cont28
  param prm16: U64 default 1
  product container cont9
  product record rec15: F32
  telemetry ch5: U32
  param prm1: U32 default 1
  telemetry ch25: I8 update on change
  product record rec8: A3 array
  param prm5: I8 default 1
  product container cont13
  param prm13: I16 default 1
  product container cont7
  telemetry ch32: M.S1 update on change
  product record rec24: I16
  product record rec9: A3
  param prm6: I32 default 1
  product record rec19: I64
  product record rec22: M.A2 array
  product container cont33
  product container cont1
  event ev2(a0: I64) severity activity high format "e {}"
  product container cont10
  product container cont16
  product container cont22
  event ev3() severity activity high format "e"
  sync command cmd3(a0: U16, a1: M.S1)
  telemetry ch16: I8
  telemetry ch17: U16 update on change
  param prm4: I8 default 1
  param prm25: U8 default 1
  product container cont27
  telemetry ch4: U32
  telemetry ch9: I16 update on change
  product container cont26
  product record rec14: bool array
  product record rec31: I8 array
  guarded command cmd11()
  telemetry ch33: bool
  product record rec21: M.S1 array
  telemetry ch11: F64
  product container cont4
  telemetry ch8: U8
  product container cont24
  event ev0() severity warning low format "e"
  product container cont0
  product record rec20: M.S1
  product container cont12
  param prm11: I8 default 1
  param prm9: I32 default 1
  telemetry ch12: A3 update on change
  param prm18: U64 default 1
  product container cont17
  param prm19: U16 default 1
  output port po1: M.P5
  telemetry ch3: U64 update on change
  param prm24: I8 default 1
  telemetry ch6: F64 update on change
  telemetry ch2: U64 update on change
  sync command cmd15(a0: F64)
  telemetry ch31: A3 update on change
  product record rec13: M.S1
  async command cmd12(a0: M.S1)
  param prm10: I32 default 1
  product container cont6
  product container cont20
}
}
queued component C13 {
  command recv port cmdIn
  telemetry port tlmOut
  param set port prmSetOut
  param get port prmGetOut
  command reg port cmdRegOut
  time get port timeGetOut
  product send port productSendOut
  sync product recv port productRecvIn
  text event port textEventOut
  command resp port cmdResponseOut
  product get port productGetOut
  event port eventOut
  product request port productRequestOut
  output port po0: [6] M.P5
  output port po1: M.P5
  sync input port pi2: [2] M.P5
  sync input port pi3: [2] M.P5
  sync input port pi4: M.P5
  output port po5: [3] M.P5
  async command NOP
  telemetry ch0: I32 id 0x0 update on change
  telemetry ch1: I64 update on change
  telemetry ch2: I8 id 0x6 update on change
  telemetry ch3: bool id 0x9 update on change
  telemetry ch4: M.A2 update on change
  telemetry ch5: I32
  telemetry ch6: F64 update on change
  telemetry ch7: M.A2 id 0x15 update on change
  telemetry ch8: I16 update on change
  telemetry ch9: A3 update on change
  telemetry ch10: U32
  telemetry ch11: I32
  telemetry ch12: F32
  telemetry ch13: U8 update on change
  telemetry ch14: U32 update on change
  telemetry ch15: A3 id 0x2D update on change
  telemetry ch16: I64 id 0x30 update on change
  telemetry ch17: M.S1 id 0x33 update on change
  telemetry ch18: I16 id 0x36 update on change
  telemetry ch19: M.S1 id 0x39 update on change
  telemetry ch20: I16 id 0x3C
  telemetry ch21: M.A2 id 0x3F
  telemetry ch22: U32 id 0x42 update on change
  telemetry ch23: U32 id 0x45 update on change
  telemetry ch24: F64 update on change
  telemetry ch25: I8
  telemetry ch26: A3 id 0x4E update on change
  telemetry ch27: I8 id 0x51
  telemetry ch28: U32
  telemetry ch29: M.S1
  telemetry ch30: A3 id 0x5A update on change
  telemetry ch31: string size 4 id 0x5D
  telemetry ch32: M.S1 update on change
  telemetry ch33: I16 id 0x63 update on change
  event ev0(a0: string size 17, a1: A3) severity diagnostic format "e {} {}"
  event ev1(a0: I64) severity activity high format "e {}"
  event ev2(a0: F32) severity diagnostic id 0x6 format "e {}"
  event ev3() severity activity high id 0x9 format "e"
  event ev4() severity warning low format "e"
  async command cmd0()
  async command cmd1() opcode 0x4
  guarded command cmd2(a0: A3, a1: string size 23)
  sync command cmd3() opcode 0xA
  async command cmd4(a0: I8)
  sync command cmd5(a0: M.A2) opcode 0x10
  async command cmd6() opcode 0x13
  guarded command cmd7()
  sync command cmd8(a0: I8)
  guarded command cmd9(a0: U8)
  guarded command cmd10(a0: I16, a1: A3)
  async command cmd11(a0: M.A2) opcode 0x22
  async command cmd12(a0: M.A2)
  sync command cmd13()
  sync command cmd14(a0: I64)
  sync command cmd15(a0: U64, a1: bool) opcode 0x2E
  async command cmd16(a0: I8) opcode 0x31
  sync command cmd17(a0: A3, a1: A3) opcode 0x34
  guarded command cmd18(a0: M.A2)
  async command cmd19() opcode 0x3A
  sync command cmd20() opcode 0x3D
  async command cmd21() opcode 0x40
  guarded command cmd22(a0: M.S1)
  guarded command cmd23(a0: I8) opcode 0x46
  guarded command cmd24(a0: M.A2, a1: U64) opcode 0x49
  async command cmd25()
  async command cmd26(a0: M.S1, a1: M.A2) opcode 0x4F
  sync command cmd27(a0: bool)
  sync command cmd28(a0: F64, a1: I32)
  guarded command cmd29()
  guarded command cmd30(a0: M.S1, a1: M.S1)
  async command cmd31(a0: F64) opcode 0x5E
  async command cmd32(a0: A3)
  async command cmd33()
  param prm0: I16 default 1 id 0x0
  product record rec0: M.A2 array id 0x0
  product container cont0
  internal port ip0()
  internal port ip1(a0: M.A2)
  internal port ip2(a0: A3, a1: A3)
  internal port ip3(a0: A3)
  internal port ip4(a0: U64, a1: F32)
}
module M {
active component C12 {
  param set port prmSetOut
  product request port productRequestOut
  product get port productGetOut
  telemetry port tlmOut
  command recv port cmdIn
  sync product recv port productRecvIn
  time get port timeGetOut
  text event port textEventOut
  param get port prmGetOut
  command resp port cmdResponseOut
  product send port productSendOut
  event port eventOut
  command reg port cmdRegOut
  product record rec11: M.A2
  event ev21() severity activity high format "e"
  param prm32: U32 default 1
  event ev6(a0: I16, a1: A3) severity activity high format "e {} {}"
  guarded command cmd15()
  product record rec12: M.A2
  product container cont17
  internal port ip0(a0: F64)
  event ev10(a0: M.S1) severity warning low format "e {}"
  product container cont27
  guarded command cmd25(a0: U32)
  product record rec6: M.S1 array
  param prm30: U8 default 1
  product container cont21
  param prm9: I16 default 1
  event ev14(a0: I8) severity activity high format "e {}"
  async command cmd8(a0: A3, a1: U32)
  guarded command cmd17(a0: U16)
  param prm20: F32 default 1
  event ev7() severity warning low format "e"
  product container cont25
  param prm8: I8 default 1
  event ev27(a0: M.S1) severity warning low format "e {}"
  param prm7: F64 default 1
  import M.N.If10
  event ev26(a0: bool) severity activity high format "e {}"
  param prm17: I32 default 1
  product record rec1: F64
  product record rec2: I8
  product container cont28
  guarded command cmd32(a0: A3, a1: M.A2)
  event ev2(a0: F32) severity activity high format "e {}"
  async command NOP
  product container cont20
  event ev11() severity diagnostic format "e"
  guarded command cmd7(a0: U32, a1: A3)
  product container cont1
  sync command cmd6(a0: U16, a1: M.A2)
  product container cont10
  param prm3: U16 default 1
  param prm25: F64 default 1
  event ev30() severity activity high format "e"
  async command cmd27(a0: A3)
  param prm10: U16 default 1
  event ev0() severity activity high format "e"
  event ev5(a0: M.S1, a1: F64) severity activity high format "e {} {}"
  async command cmd12(a0: A3, a1: U16)
  product container cont8
  product container cont22
  async command cmd20(a0: A3)
  param prm11: I64 default 1
  guarded command cmd14(a0: M.A2)
  event ev23(a0: I32, a1: U8) severity diagnostic format "e {} {}"
  param prm22: U16 default 1
  product container cont15
  sync command cmd30()
  product container cont12
  product container cont26
  product container cont19
  product container cont2
  product record rec13: string size 5
  product record rec9: M.S1
  event ev3(a0: bool, a1: A3) severity warning low format "e {} {}"
  sync command cmd26(a0: I16)
  product container cont16
  product record rec0: M.S1 array
  event ev31(a0: M.A2, a1: bool) severity diagnostic format "e {} {}"
  param prm23: I32 default 1
  sync command cmd2()
  guarded command cmd1(a0: A3, a1: U32)
  sync command cmd24()
  product container cont33
  event ev28() severity activity high format "e"
  param prm0: U64 default 1
  event ev16(a0: U64, a1: I16) severity activity high format "e {} {}"
  async command cmd33()
  param prm27: U8 default 1
  sync command cmd13(a0: M.A2)
  product record rec15: bool
  sync command cmd29(a0: M.S1, a1: A3)
  param prm21: I32 default 1
  event ev25(a0: M.A2) severity warning low format "e {}"
  guarded command cmd11(a0: A3)
  event ev9(a0: M.A2) severity warning low format "e {}"
  product container cont0
  event ev33(a0: I8) severity diagnostic format "e {}"
  async command cmd31(a0: U64)
  product record rec8: F64 array
  product record rec14: M.S1
  event ev20(a0: U8) severity activity high format "e {}"
  sync command cmd10(a0: M.S1, a1: M.S1)
  param prm26: U32 default 1
  sync command cmd16(a0: M.A2, a1: F32)
  sync command cmd22()
  param prm19: F32 default 1
  event ev24(a0: M.A2, a1: I32) severity warning low format "e {} {}"
  product container cont5
  event ev4() severity warning low format "e"
  async command cmd21(a0: A3)
  param prm24: I32 default 1
  product container cont4
  async command cmd0(a0: A3, a1: M.S1)
  product record rec5: U8
  product container cont11
  async command cmd28()
  product record rec16: I64
  event ev1(a0: F64) severity diagnostic format "e {}"
  event ev8(a0: A3) severity diagnostic format "e {}"
  event ev13(a0: M.S1, a1: A3) severity activity high format "e {} {}"
  param prm16: U64 default 1
  event ev32(a0: I16) severity diagnostic format "e {}"
  param prm12: I64 default 1
  param prm2: F64 default 1
  sync command cmd23(a0: M.A2)
  param prm5: U32 default 1
  param prm1: U32 default 1
  event ev15() severity activity high format "e"
  async command cmd18(a0: string, a1: M.A2)
  event ev22() severity activity high format "e"
  param prm33: I16 default 1
  product record rec10: A3
  param prm15: I8 default 1
  param prm13: U32 default 1
  guarded command cmd19(a0: I64, a1: M.A2)
  event ev19(a0: M.S1) severity diagnostic format "e {}"
  product container cont18
  guarded command cmd4(a0: A3, a1: M.S1)
  param prm31: U16 default 1
  product record rec4: U64
  param prm4: U8 default 1
  event ev17(a0: A3, a1: M.S1) severity diagnostic format "e {} {}"
  product container cont3
  product container cont9
  product container cont24
  product container cont23
  param prm14: F32 default 1
  param prm18: I16 default 1
  event ev18(a0: M.A2, a1: U32) severity warning low format "e {} {}"
  product container cont6
  product container cont31
  event ev12(a0: bool, a1: I16) severity diagnostic format "e {} {}"
  product container cont32
  product container cont30
  product container cont13
  product container cont14
  product record rec3: M.S1
  product container cont7
  telemetry ch0: A3 update on change
  param prm28: U8 default 1
  async command cmd3(a0: I64, a1: A3)
  product container cont29
  async command cmd9(a0: A3)
  param prm29: U32 default 1
  event ev29(a0: A3, a1: U8) severity diagnostic format "e {} {}"
  guarded command cmd5(a0: M.A2, a1: I64)
  product record rec7: M.A2
  param prm6: I8 default 1
}
}
module M {
module N {
deployment topology Top23 {
  instance i20
  instance M.i17
  instance K.i19
  instance M.i18
  instance K.i21
  instance M.i22
  connections G0 {
    M.i18.po8 -> M.i22.pi18
    M.i18.po22 -> M.i22.pi15
    M.i18.po4 -> K.i21.x0i13
    M.i17.po1[0] -> i20.x0i26
    M.i18.po31 -> K.i19.x0i14
    M.i18.po23 -> i20.x0i1[1]
    i20.x0o27 -> K.i21.x0i1[1]
    M.i18.po12 -> i20.x0i8[1]
    M.i17.po5[0] -> M.i22.pi14[0]
    M.i17.po4 -> M.i18.pi19
    i20.x0o16 -> M.i18.pi13
    M.i22.po9[0] -> M.i22.pi14
    M.i18.po9[0] -> i20.x0i21
    M.i17.po4 -> K.i19.x0i11
    i20.x0o2[0] -> K.i19.x0i15[1]
    K.i19.x0o0 -> M.i18.pi20
    K.i21.x4o24[0] -> i20.x0i15
    i20.x0o0[0] -> M.i18.pi18
    M.i17.po7 -> i20.x0i14
    M.i22.po2 -> M.i22.pi17
    M.i17.po4 -> K.i21.x0i26[0]
    i20.x0o24 -> M.i17.pi0
    i20.x0o12[0] -> i20.pi0
    M.i22.po3[0] -> M.i18.pi14[0]
    K.i19.x0o16 -> M.i22.pi5[0]
    M.i22.po8[0] -> M.i22.pi21
    i20.x1o2[0] -> M.i22.pi11[0]
    M.i22.po31 -> i20.x0i14
    M.i22.po10 -> M.i22.pi15
    i20.x0o33 -> i20.x0i17
    M.i17.po7[1] -> K.i19.x0i18
  }
  connections G1 {
    M.i18.po3 -> K.i19.x1i1
    K.i19.x0o16[1] -> K.i21.x0i23[0]
    K.i19.x0o19[0] -> K.i21.x0i8
    K.i21.x4o6 -> M.i22.pi6[1]
    M.i22.po27 -> M.i18.pi20[0]
  }
  connections G2 {
    M.i18.po28 -> M.i18.pi30
    K.i21.x4o2[0] -> M.i18.pi32
    K.i19.x0o16[2] -> M.i22.pi1
    K.i21.x4o25 -> i20.x1i5
    K.i21.x4o4 -> M.i18.pi18[0]
    K.i21.x4o32[0] -> K.i21.x0i18[0]
    K.i19.x0o25[0] -> M.i22.pi24[0]
    M.i22.po28[0] -> K.i21.x4i33[0]
    M.i17.po2 -> K.i21.x4i19
    i20.x0o28[0] -> K.i21.x4i19
    M.i18.po7[0] -> K.i19.x0i13[5]
    i20.x1o4 -> K.i19.x0i26
    M.i17.po2 -> i20.x1i0[0]
    M.i22.po7 -> M.i22.pi18
    M.i18.po7[1] -> K.i19.x0i11
    M.i18.po31 -> M.i22.pi21[0]
    K.i19.x0o29 -> K.i19.x0i11[1]
    K.i19.x0o28[0] -> M.i18.pi32[0]
    i20.x0o0 -> K.i19.x0i23
    i20.x0o7[0] -> M.i18.pi11
    K.i19.x0o27[0] -> K.i19.x0i20
    i20.x0o29 -> K.i21.x4i20[2]
    M.i17.po3[0] -> i20.x0i14
    K.i19.x0o32 -> M.i18.pi20
    K.i21.x4o23[0] -> K.i21.x0i9
    M.i18.po10 -> M.i18.pi15[1]
    i20.x0o7 -> K.i21.x0i21
  }
  connections G3 {
    K.i21.x4o25[1] -> i20.x0i3[0]
    K.i21.x4o2 -> K.i21.x4i5[0]
    K.i19.x0o19 -> K.i19.x0i4
    K.i19.x0o0 -> K.i21.x4i19
    K.i21.x0o28[0] -> M.i18.pi19[0]
    i20.x0o19 -> K.i19.x0i4
    K.i21.x0o29 -> M.i22.pi15[1]
    M.i18.po31[2] -> K.i19.x0i1
  }
  connections G4 {
    M.i22.po31 -> M.i22.pi19
  }
  connections G5 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i17.ch23
    }
    packet Pk1 id 2 group 0 {
      K.i19.ch24
      K.i19.ch24
    }
    packet Pk2 id 4 group 0 {
      K.i19.ch18
    }
    packet Pk3 group 0 {
      K.i19.ch15
    }
    packet Pk4 id 8 group 3 {
      i20.ch9
    }
    packet Pk5 id 10 group 3 {
      K.i19.ch32
    }
    packet Pk6 id 12 group 1 {
      M.i17.ch9
    }
    packet Pk7 group 2 {
      i20.ch19
      i20.ch19
    }
    packet Pk8 id 16 group 0 {
      i20.ch6
    }
    packet Pk9 group 2 {
      i20.ch31
    }
    packet Pk10 id 20 group 1 {
      M.i18.ch0
      M.i18.ch0
    }
    packet Pk11 id 22 group 0 {
      i20.ch30
    }
    packet Pk12 group 3 {
      i20.ch10
    }
    packet Pk13 id 26 group 0 {
      i20.ch27
    }
    packet Pk14 id 28 group 1 {
      M.i22.ch7
    }
    packet Pk15 id 30 group 3 {
      K.i19.ch14
    }
    packet Pk16 group 0 {
      M.i17.ch12
    }
    packet Pk17 group 2 {
      i20.ch4
    }
    packet Pk18 group 3 {
      K.i19.ch19
    }
    packet Pk19 group 1 {
      M.i17.ch6
    }
    packet Pk20 group 1 {
      K.i19.ch0
    }
    packet Pk21 group 1 {
      K.i19.ch20
    }
    packet Pk22 group 0 {
      K.i19.ch7
    }
    packet Pk23 id 46 group 2 {
      K.i19.ch2
    }
    packet Pk24 id 48 group 2 {
      M.i17.ch22
    }
    packet Pk25 id 50 group 1 {
      i20.ch23
    }
    packet Pk26 id 52 group 1 {
      M.i17.ch32
    }
    packet Pk27 id 54 group 3 {
      K.i19.ch3
    }
    packet Pk28 id 56 group 1 {
      M.i17.ch2
    }
    packet Pk29 group 2 {
      K.i21.ch0
    }
    packet Pk30 group 3 {
      M.i17.ch1
    }
    packet Pk31 id 62 group 3 {
      M.i17.ch10
    }
    packet Pk32 group 2 {
      i20.ch22
    }
    packet Pk33 id 66 group 2 {
      M.i22.ch4
    }
  } omit {
    i20.ch24
    K.i19.ch12
    i20.ch21
    M.i22.ch2
    K.i19.ch21
    i20.ch2
    i20.ch29
    i20.ch7
    K.i19.ch8
    M.i17.ch15
    K.i19.ch9
    i20.ch33
    i20.ch25
    i20.ch32
    i20.ch0
    M.i17.ch25
    i20.ch13
    K.i19.ch23
    M.i17.ch4
    K.i19.ch25
    K.i19.ch6
    M.i17.ch20
    M.i17.ch14
    M.i18.ch2
    i20.ch8
    M.i17.ch29
    i20.ch3
    M.i17.ch19
    M.i17.ch3
    M.i22.ch8
    i20.ch5
    K.i19.ch13
    M.i22.ch1
    M.i17.ch5
    i20.ch15
    M.i17.ch26
    i20.ch20
    K.i19.ch5
    M.i18.ch8
    i20.ch26
    M.i17.ch33
    i20.ch12
    M.i18.ch5
    K.i19.ch22
    M.i17.ch11
    M.i17.ch30
    i20.ch17
    K.i19.ch27
    M.i22.ch3
    K.i19.ch29
    K.i19.ch33
    i20.ch11
    K.i19.ch17
    K.i19.ch11
    i20.ch18
    K.i19.ch1
    i20.ch14
    K.i19.ch16
    K.i19.ch26
    M.i17.ch7
    M.i22.ch6
    M.i18.ch3
    M.i18.ch7
    M.i17.ch24
    M.i18.ch1
    M.i17.ch27
    M.i17.ch16
    K.i19.ch4
    M.i18.ch4
    M.i17.ch0
    K.i19.ch31
    M.i18.ch6
    i20.ch28
    M.i17.ch31
    M.i22.ch5
    M.i22.ch0
    K.i19.ch10
    i20.ch1
    M.i17.ch28
    M.i17.ch21
    M.i17.ch13
    K.i19.ch30
    M.i17.ch8
    K.i19.ch28
    i20.ch16
    M.i17.ch18
    M.i17.ch17
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      M.i18.ch6
      i20.ch13
      M.i17.ch16
      i20.ch32
      i20.ch8
      M.i22.ch5
      M.i17.ch32
      K.i19.ch8
      K.i19.ch15
      M.i18.ch5
      i20.ch18
      M.i17.ch30
      i20.ch24
      M.i18.ch2
      K.i19.ch26
      M.i17.ch24
      K.i21.ch0
      i20.ch25
      M.i18.ch0
      M.i18.ch4
      i20.ch5
      K.i19.ch3
      K.i19.ch5
      i20.ch17
      i20.ch20
      i20.ch30
    }
  } omit {
    i20.ch1
    i20.ch28
    M.i22.ch3
    K.i19.ch17
    K.i19.ch18
    M.i17.ch26
    M.i17.ch4
    M.i17.ch1
    M.i17.ch23
    i20.ch11
    M.i17.ch15
    M.i17.ch33
    M.i17.ch7
    M.i17.ch9
    i20.ch7
    M.i17.ch11
    K.i19.ch27
    K.i19.ch19
    M.i18.ch3
    i20.ch10
    M.i17.ch20
    K.i19.ch1
    M.i17.ch25
    M.i17.ch6
    K.i19.ch10
    K.i19.ch9
    M.i17.ch29
    K.i19.ch7
    M.i17.ch28
    M.i22.ch8
    M.i18.ch1
    M.i17.ch27
    K.i19.ch30
    K.i19.ch31
    K.i19.ch22
    K.i19.ch14
    K.i19.ch16
    i20.ch19
    M.i17.ch8
    i20.ch31
    M.i22.ch7
    M.i22.ch0
    i20.ch0
    M.i22.ch1
    K.i19.ch6
    i20.ch26
    M.i17.ch12
    K.i19.ch25
    M.i17.ch17
    K.i19.ch0
    K.i19.ch32
    i20.ch4
    M.i17.ch5
    M.i17.ch22
    M.i17.ch31
    i20.ch29
    K.i19.ch24
    M.i17.ch2
    K.i19.ch4
    K.i19.ch11
    K.i19.ch12
    M.i17.ch14
    i20.ch14
    i20.ch27
    M.i17.ch10
    i20.ch23
    i20.ch6
    K.i19.ch21
    M.i22.ch4
    K.i19.ch33
    M.i18.ch7
    i20.ch15
    K.i19.ch23
    K.i19.ch20
    M.i17.ch3
    M.i17.ch18
    i20.ch12
    K.i19.ch2
    i20.ch21
    K.i19.ch28
    M.i17.ch13
    i20.ch33
    i20.ch3
    i20.ch9
    K.i19.ch13
    i20.ch2
    i20.ch16
    i20.ch22
    M.i22.ch2
    M.i18.ch8
    M.i17.ch0
    K.i19.ch29
    M.i17.ch21
    M.i17.ch19
    M.i22.ch6
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 1 {
      i20.ch2
      K.i19.ch14
      i20.ch28
      K.i19.ch10
      K.i19.ch7
      M.i17.ch30
      i20.ch29
      i20.ch13
      K.i21.ch0
      M.i18.ch6
      M.i17.ch26
      i20.ch3
      i20.ch16
      M.i17.ch18
      M.i17.ch5
      i20.ch5
    }
    packet Pk1 id 2 group 1 {
      M.i17.ch28
      M.i17.ch16
      M.i22.ch7
      i20.ch8
      i20.ch30
      M.i17.ch3
      K.i19.ch28
      M.i17.ch0
      M.i17.ch7
      M.i18.ch4
      M.i22.ch5
      i20.ch26
      K.i19.ch3
      M.i17.ch8
      i20.ch6
      M.i17.ch29
    }
    packet Pk2 id 4 group 2 {
      i20.ch31
      M.i17.ch32
      M.i18.ch7
      K.i19.ch27
      K.i19.ch12
      M.i17.ch19
      K.i19.ch5
      K.i19.ch17
      i20.ch17
      M.i22.ch1
      K.i19.ch26
      i20.ch33
      K.i19.ch24
      M.i22.ch3
      i20.ch0
      M.i22.ch2
    }
    packet Pk3 id 6 group 2 {
      K.i19.ch18
      M.i22.ch6
      i20.ch27
      M.i17.ch22
      i20.ch20
      M.i17.ch9
      K.i19.ch16
      K.i19.ch8
      M.i17.ch14
      M.i18.ch2
      i20.ch9
      K.i19.ch6
      i20.ch18
      i20.ch4
      K.i19.ch1
    }
    packet Pk4 id 8 group 1 {
      K.i19.ch21
      K.i19.ch33
      M.i17.ch20
      K.i19.ch29
      K.i19.ch15
      M.i18.ch1
      K.i19.ch0
      M.i18.ch5
      M.i17.ch31
      M.i17.ch21
      i20.ch24
      K.i19.ch13
      M.i18.ch0
      i20.ch23
      M.i17.ch2
    }
  } omit {
    i20.ch12
    M.i17.ch15
    M.i17.ch11
    i20.ch7
    M.i17.ch12
    K.i19.ch31
    M.i22.ch8
    M.i17.ch10
    M.i17.ch6
    M.i22.ch0
    M.i18.ch3
    i20.ch21
    i20.ch14
    M.i17.ch33
    K.i19.ch4
    K.i19.ch23
    i20.ch25
    K.i19.ch2
    M.i17.ch27
    K.i19.ch22
    M.i22.ch4
    i20.ch22
    K.i19.ch30
    K.i19.ch25
    M.i17.ch4
    M.i17.ch25
    M.i18.ch8
    M.i17.ch17
    i20.ch10
    K.i19.ch9
    i20.ch19
    K.i19.ch11
    i20.ch11
    K.i19.ch32
    M.i17.ch24
    M.i17.ch23
    K.i19.ch20
    K.i19.ch19
    i20.ch32
    M.i17.ch13
    M.i17.ch1
    i20.ch1
    i20.ch15
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 2 {
      i20.ch23
      i20.ch21
      i20.ch27
      K.i19.ch4
      i20.ch18
      M.i18.ch3
      i20.ch14
      M.i22.ch5
      M.i17.ch5
      K.i19.ch14
      M.i17.ch32
      M.i17.ch21
      M.i17.ch4
    }
    packet Pk1 id 2 group 3 {
      K.i19.ch7
      K.i19.ch12
      M.i17.ch13
      M.i17.ch14
      M.i17.ch2
      K.i19.ch32
      K.i19.ch29
      i20.ch31
      M.i18.ch2
      M.i17.ch26
      M.i18.ch4
      M.i22.ch6
      i20.ch28
    }
    packet Pk2 group 1 {
      i20.ch19
      M.i18.ch6
      M.i17.ch10
      i20.ch24
      K.i19.ch20
      M.i18.ch1
      M.i17.ch30
      i20.ch33
      M.i17.ch27
      K.i19.ch27
      i20.ch1
      M.i17.ch25
      i20.ch10
    }
    packet Pk3 group 0 {
      i20.ch4
      K.i19.ch28
      K.i19.ch10
      K.i19.ch0
      M.i22.ch4
      i20.ch2
      M.i17.ch18
      i20.ch12
      M.i17.ch19
      M.i22.ch0
      M.i22.ch3
      K.i19.ch31
      i20.ch7
    }
    packet Pk4 id 8 group 2 {
      M.i17.ch11
      i20.ch32
      i20.ch0
      M.i18.ch8
      M.i17.ch16
      M.i17.ch20
      i20.ch29
      K.i19.ch26
      i20.ch6
      M.i17.ch1
      K.i19.ch3
      i20.ch17
      M.i17.ch12
      i20.ch0
    }
  } omit {
    K.i19.ch16
    M.i22.ch7
    K.i19.ch6
    i20.ch3
    M.i17.ch29
    K.i19.ch33
    K.i19.ch15
    i20.ch20
    i20.ch8
    K.i19.ch19
    i20.ch13
    M.i17.ch15
    M.i22.ch2
    M.i17.ch23
    M.i17.ch33
    K.i19.ch1
    K.i19.ch25
    i20.ch9
    K.i19.ch17
    K.i19.ch30
    K.i19.ch11
    M.i18.ch5
    K.i19.ch13
    M.i17.ch6
    M.i17.ch3
    M.i18.ch0
    i20.ch11
    K.i19.ch21
    M.i17.ch0
    K.i19.ch24
    M.i17.ch17
    i20.ch5
    M.i17.ch9
    i20.ch26
    K.i19.ch18
    i20.ch16
    K.i19.ch5
    M.i22.ch1
    K.i19.ch22
    K.i19.ch9
    i20.ch15
    M.i17.ch7
    K.i21.ch0
    M.i22.ch8
    K.i19.ch2
    M.i17.ch24
    M.i17.ch31
    K.i19.ch23
    i20.ch30
    i20.ch25
    M.i17.ch8
    K.i19.ch8
    i20.ch22
    M.i17.ch28
    M.i18.ch7
    M.i17.ch22
  }
  telemetry packets PS4 {
    packet Pk0 group 3 {
      M.i18.ch1
      i20.ch20
      K.i19.ch2
      i20.ch33
    }
    packet Pk1 group 1 {
      M.i18.ch8
      M.i17.ch8
      i20.ch10
      i20.ch27
      M.i18.ch8
    }
    packet Pk2 id 4 group 3 {
      M.i17.ch18
      M.i17.ch15
      i20.ch0
    }
    packet Pk3 id 6 group 2 {
      M.i17.ch25
      i20.ch12
      M.i22.ch5
    }
    packet Pk4 group 1 {
      M.i17.ch23
      K.i19.ch11
      K.i19.ch14
    }
    packet Pk5 id 10 group 0 {
      M.i18.ch3
      M.i18.ch6
      M.i22.ch6
    }
    packet Pk6 id 12 group 2 {
      K.i19.ch13
      M.i22.ch1
      M.i17.ch27
    }
    packet Pk7 id 14 group 1 {
      M.i17.ch17
      i20.ch17
      K.i19.ch24
    }
    packet Pk8 id 16 group 1 {
      i20.ch31
      M.i17.ch12
      i20.ch25
    }
    packet Pk9 group 3 {
      i20.ch4
      M.i18.ch7
      M.i17.ch33
    }
    packet Pk10 group 2 {
      M.i17.ch10
      M.i18.ch0
      K.i19.ch28
    }
    packet Pk11 group 1 {
      K.i19.ch6
      M.i17.ch6
      K.i19.ch16
    }
    packet Pk12 group 3 {
      M.i22.ch8
      i20.ch23
      M.i22.ch7
    }
    packet Pk13 id 26 group 1 {
      M.i22.ch4
      M.i17.ch7
      i20.ch14
    }
    packet Pk14 id 28 group 1 {
      M.i17.ch11
      i20.ch29
      M.i17.ch13
    }
    packet Pk15 group 0 {
      K.i19.ch8
      M.i18.ch4
      K.i19.ch7
    }
    packet Pk16 group 3 {
      K.i19.ch17
      i20.ch1
      i20.ch30
    }
    packet Pk17 group 3 {
      K.i19.ch12
      i20.ch28
      i20.ch5
      i20.ch5
    }
    packet Pk18 group 2 {
      K.i19.ch3
      i20.ch6
      i20.ch3
    }
    packet Pk19 group 1 {
      M.i17.ch26
      K.i19.ch18
      M.i17.ch32
      M.i17.ch26
    }
    packet Pk20 group 1 {
      i20.ch11
      i20.ch2
      K.i19.ch26
    }
    packet Pk21 group 2 {
      K.i19.ch15
      i20.ch24
      K.i19.ch22
    }
    packet Pk22 id 44 group 0 {
      i20.ch15
      K.i19.ch23
      K.i19.ch27
    }
    packet Pk23 group 1 {
      K.i19.ch32
      M.i17.ch19
      M.i22.ch0
    }
    packet Pk24 group 0 {
      i20.ch22
      K.i19.ch20
      M.i17.ch31
    }
    packet Pk25 group 0 {
      K.i19.ch9
      M.i17.ch1
      i20.ch21
    }
    packet Pk26 group 1 {
      i20.ch18
      K.i19.ch1
      K.i19.ch4
    }
    packet Pk27 group 1 {
      i20.ch16
      M.i17.ch21
      i20.ch9
    }
    packet Pk28 id 56 group 1 {
      M.i17.ch3
      M.i22.ch3
      M.i17.ch14
    }
    packet Pk29 id 58 group 0 {
      M.i22.ch2
      M.i17.ch29
      K.i19.ch33
      M.i17.ch29
    }
    packet Pk30 group 3 {
      i20.ch7
      M.i17.ch2
      i20.ch19
    }
    packet Pk31 group 2 {
      M.i18.ch5
      K.i19.ch30
      i20.ch32
    }
    packet Pk32 id 64 group 1 {
      M.i17.ch9
      M.i17.ch5
      M.i17.ch16
    }
    packet Pk33 id 66 group 2 {
      K.i19.ch31
      K.i19.ch10
      K.i19.ch0
    }
  } omit {
    M.i17.ch28
    M.i18.ch2
    i20.ch26
    M.i17.ch0
    K.i19.ch5
    K.i19.ch25
    K.i19.ch21
    K.i19.ch29
    M.i17.ch20
    M.i17.ch22
    K.i19.ch19
    M.i17.ch30
    i20.ch13
    M.i17.ch24
    i20.ch8
    K.i21.ch0
    M.i17.ch4
  }
}
}
}
module M {
array A2 = [100] M.S1
}
module M {
port P5()
}
dictionary constant c4 = 1.5
dictionary array A3 = [3] M.A2
