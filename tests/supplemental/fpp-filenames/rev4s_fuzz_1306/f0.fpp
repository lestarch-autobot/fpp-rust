module M {
constant c1 = 69
}
module M {
dictionary enum E2: U8 { K0, K1, K2, K3 }
}
module M {
dictionary enum E3 { K0, K1, K2, K3, K4, K5 }
}
module M {
constant c4 = M.E3.K2
}
module M {
module N {
constant c5 = 84
}
}
module K {
struct S6 { f4: I64, f12: I8, f3: I32, f10: U32, f14: F64, f13: U16, f0: F32, f6: F32, f1: F64, f11: I8, f15: I64, f8: [1] U16, f7: I16, f2: I32, f16: U64, f5: I8, f9: M.E2 }
}
module M {
struct S7 { f1: K.S6, f2: U8, f3: I16, f0: F32 }
}
module M {
dictionary enum AaE8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
}
module M {
dictionary type T9 = U16
}
module M {
dictionary constant BBc10 = 16
}
module M {
module N {
dictionary array A11 = [2] K.S6
}
}
module M {
dictionary struct S12 { f16: I32, f13: U64, f22: M.E2, f1: I8, f26: [1] I16, f23: F32, f24: [2] M.E2, f30: [1] I64, f15: U8, f21: M.E2, f9: F32, f33: I64, f25: I64, f6: M.E3, f29: M.E3, f20: U16, f18: I32, f27: I16, f7: U32, f10: U16, f3: F32, f2: I64, f14: I64, f28: F32, f11: M.AaE8, f12: M.AaE8, f4: M.E3, f32: string size 30, f17: F32, f31: U16, f19: U32, f8: U32, f5: I64, f0: U8 }
}
constant c13 = 53
module M {
dictionary struct S14 { f5: U64, f2: [2] U64, f7: [1] U8, f4: M.T9, f3: I8, f6: [3] I32, f0: U16, f8: U32, f1: U64 }
}
dictionary array A15 = [6] F32
module M {
dictionary array A16 = [2] M.S7
}
module M {
constant c17 = [0]
}
module M {
module N {
constant c18 = 10
}
}
module M {
constant c19 = { m2 = "s", m0 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m1 = [1,2], m4 = [1,2], m3 = [1,2], m5 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 } }
}
module M {
constant c20 = 8
}
module M {
port P21(a0: M.S14, a1: I64)
}
port P22(a0: string size 21, ref a1: I32)
port P23(a0: M.S7)
module M {
port P24(ref a0: M.T9, ref a1: bool)
}
module M {
port P25(a0: I64, ref a1: A15)
}
module M {
interface AaIf26 {

}
}
module M {
interface If27 {
  output port x1o0: M.P24
  output port x1o1: [2] M.P24
  output port x1o2: [2] M.P21
  output port x1o3: [1] M.P24
  output port x1o4: [3] M.P21
  output port x1o5: [3] P23
  sync input port x1i6: [6] M.P25
  output port x1o7: P22
  sync input port x1i8: [6] P22
  sync input port x1i9: [6] P22
  output port x1o10: [6] M.P24
  sync input port x1i11: M.P24
  guarded input port x1i12: [6] M.P24
  sync input port x1i13: [2] P23
  guarded input port x1i14: [6] P23
  output port x1o15: [6] M.P21
  output port x1o16: [2] P23
}
}
module K {
interface If28 {
  output port x2o0: [3] P23
  output port x2o1: [2] M.P24
  sync input port x2i2: [3] P22
  guarded input port x2i3: [1] M.P24
  output port x2o4: M.P24
  output port x2o5: [6] P22
  sync input port x2i6: M.P25
  output port x2o7: [6] M.P21
  sync input port x2i8: P22
}
}
module M {
interface If29 {
  guarded input port x3i0: [6] M.P25
  output port x3o1: [3] P23
  guarded input port x3i2: [1] P22
  guarded input port x3i3: [3] P22
  sync input port x3i4: [2] P22
  sync input port x3i5: [2] M.P25
  guarded input port x3i6: [6] M.P25
  output port x3o7: M.P21
  guarded input port x3i8: M.P25
  output port x3o9: M.P25
  output port x3o10: P23
  output port x3o11: M.P21
  sync input port x3i12: [3] M.P21
  output port x3o13: [1] M.P25
  output port x3o14: [2] P23
  output port x3o15: P22
  guarded input port x3i16: M.P24
  import K.If28
}
}
module K {
interface If30 {
  guarded input port x4i0: [3] M.P25
  output port x4o1: [6] P23
  output port x4o2: [3] M.P25
  output port x4o3: [6] M.P21
  output port x4o4: [6] M.P24
  sync input port x4i5: [2] P22
  output port x4o6: [3] M.P21
  guarded input port x4i7: [3] M.P21
  sync input port x4i8: [6] M.P21
  output port x4o9: [2] M.P25
  sync input port x4i10: [2] M.P24
  sync input port x4i11: P23
  guarded input port x4i12: [2] M.P24
  output port x4o13: [3] M.P24
  sync input port x4i14: P23
  output port x4o15: [1] M.P21
  guarded input port x4i16: [6] P23
  sync input port x4i17: P23
  output port x4o18: P22
  guarded input port x4i19: [6] M.P25
  output port x4o20: P23
  guarded input port x4i21: [3] M.P24
  guarded input port x4i22: [6] M.P25
  output port x4o23: [2] P23
  sync input port x4i24: [6] M.P25
  output port x4o25: M.P24
  output port x4o26: [2] M.P21
  sync input port x4i27: [2] P22
  output port x4o28: [6] M.P25
  output port x4o29: [3] P23
  output port x4o30: P23
  output port x4o31: M.P24
  sync input port x4i32: M.P21
}
}
interface If31 {
  output port x5o0: [3] P22
  sync input port x5i1: [3] M.P24
  output port x5o2: P23
  sync input port x5i3: [3] M.P24
}
queued component C32 {
  command reg port cmdRegOut
  command resp port cmdResponseOut
  param set port prmSetOut
  command recv port cmdIn
  product request port productRequestOut
  telemetry port tlmOut
  product get port productGetOut
  time get port timeGetOut
  event port eventOut
  text event port textEventOut
  product send port productSendOut
  param get port prmGetOut
  sync product recv port productRecvIn
  event ev8() severity activity high format "e"
  product record rec15: U32
  product record rec1: I16
  product record rec8: M.S12
  telemetry ch6: I32
  product record rec7: M.S14 array
  event ev27() severity activity high format "e"
  telemetry ch7: M.S12
  product container cont15
  telemetry ch16: I32
  sync command cmd1()
  async input port pi1: [3] P22
  internal port ip4(a0: M.T9, a1: A15)
  product container cont7
  event ev7(a0: I32, a1: M.T9) severity activity high format "e {} {}"
  event ev26(a0: M.A16) severity activity high format "e {}"
  product container cont12
  telemetry ch5: I64 update on change
  product record rec16: M.AaE8
  param prm3: I16 default 1
  telemetry ch13: U64
  event ev28(a0: M.S14) severity diagnostic format "e {}"
  product container cont9
  event ev18(a0: M.S14, a1: M.E2) severity diagnostic format "e {} {}"
  event ev3(a0: U16) severity activity high format "e {}"
  param prm4: U8 default 1
  product container cont8
  telemetry ch12: F32
  product record rec6: M.T9 array
  event ev17() severity warning low format "e"
  product container cont10
  event ev25(a0: A15, a1: F32) severity activity high format "e {} {}"
  param prm0: I32 default 1
  product record rec4: I64
  product record rec13: K.S6 array
  async input port pi0: [3] P23
  internal port ip1(a0: F64, a1: I32)
  product container cont2
  product container cont14
  telemetry ch8: M.T9
  event ev23() severity activity high format "e"
  internal port ip3()
  event ev2(a0: M.S7) severity diagnostic format "e {}"
  event ev31(a0: M.N.A11) severity activity high format "e {}"
  product container cont5
  product record rec10: I16 array
  product record rec2: F32
  telemetry ch14: I8
  param prm5: I32 default 1
  telemetry ch4: I32 update on change
  product record rec5: U32 array
  event ev11() severity warning low format "e"
  telemetry ch2: U16
  telemetry ch11: F64
  event ev19() severity activity high format "e"
  param prm2: F64 default 1
  event ev15(a0: M.A16) severity activity high format "e {}"
  product container cont4
  telemetry ch0: I64
  event ev32() severity diagnostic format "e"
  internal port ip2(a0: M.S12, a1: M.E2)
  event ev0(a0: M.A16, a1: M.N.A11) severity diagnostic format "e {} {}"
  event ev13(a0: M.N.A11, a1: M.AaE8) severity diagnostic format "e {} {}"
  event ev1(a0: A15, a1: M.E3) severity diagnostic format "e {} {}"
  product container cont11
  telemetry ch15: U16
  event ev6(a0: A15, a1: I8) severity diagnostic format "e {} {}"
  telemetry ch9: U32 update on change
  event ev5() severity diagnostic format "e"
  event ev14(a0: K.S6, a1: F32) severity warning low format "e {} {}"
  event ev24() severity diagnostic format "e"
  event ev20() severity warning low format "e"
  event ev22(a0: M.E3) severity activity high format "e {}"
  event ev30() severity warning low format "e"
  product record rec9: M.S14
  event ev16(a0: U8, a1: M.E3) severity warning low format "e {} {}"
  event ev29(a0: I8, a1: M.T9) severity activity high format "e {} {}"
  event ev10() severity diagnostic format "e"
  product container cont3
  param prm1: I8 default 1
  product container cont1
  product container cont6
  event ev21(a0: M.S14) severity warning low format "e {}"
  event ev4() severity activity high format "e"
  event ev9(a0: I8, a1: M.AaE8) severity activity high format "e {} {}"
  product container cont13
  product container cont0
  telemetry ch1: F32 update on change
  product record rec3: M.T9 array
  product record rec12: M.T9
  telemetry ch3: string
  sync command cmd0(a0: M.N.A11, a1: M.S7)
  event ev12(a0: I64, a1: M.AaE8) severity activity high format "e {} {}"
  telemetry ch10: F64 update on change
  product record rec11: M.S12 array
  internal port ip0(a0: M.S12)
  product record rec14: M.AaE8
  product record rec0: U16 array
  product container cont16
}
module M {
queued component C33 {
  time get port timeGetOut
  text event port textEventOut
  event port eventOut
  telemetry port tlmOut
  command recv port cmdIn
  command resp port cmdResponseOut
  product get port productGetOut
  param set port prmSetOut
  sync product recv port productRecvIn
  param get port prmGetOut
  product send port productSendOut
  product request port productRequestOut
  command reg port cmdRegOut
  product container cont31
  telemetry ch0: U32 update on change
  product container cont24
  event ev6(a0: M.A16, a1: bool) severity warning low format "e {} {}"
  product container cont30
  guarded command cmd7(a0: I8)
  product container cont3
  event ev14() severity activity high format "e"
  param prm14: U8 default 1
  sync input port pi4: [2] M.P24
  telemetry ch6: I8
  product record rec4: M.AaE8
  event ev3() severity activity high format "e"
  product container cont7
  telemetry ch3: I8 update on change
  product record rec13: M.S12
  product container cont2
  guarded command cmd1()
  async input port pi2: M.P21
  param prm12: I8 default 1
  product record rec19: M.AaE8 array
  product container cont13
  async command cmd6(a0: U8)
  internal port ip3(a0: A15)
  product container cont12
  product record rec29: M.S12
  param prm4: U8 default 1
  sync command cmd10(a0: A15)
  telemetry ch1: M.E2
  event ev15(a0: I64, a1: M.AaE8) severity activity high format "e {} {}"
  product record rec24: M.N.A11 array
  sync command cmd9()
  product record rec20: M.S7
  product container cont17
  sync command cmd11(a0: M.AaE8, a1: M.A16)
  param prm10: U16 default 1
  guarded command cmd16(a0: M.S14, a1: I32)
  param prm6: F64 default 1
  product container cont5
  event ev9(a0: U8, a1: M.S7) severity diagnostic format "e {} {}"
  telemetry ch4: string size 15
  event ev4(a0: F64, a1: M.S14) severity diagnostic format "e {} {}"
  product record rec22: M.S7
  event ev11() severity activity high format "e"
  internal port ip0(a0: U16)
  product container cont4
  product container cont22
  guarded input port pi6: M.P25
  product record rec12: U8
  product container cont32
  telemetry ch5: I16 update on change
  sync command cmd8(a0: U8)
  event ev7(a0: K.S6, a1: I64) severity diagnostic format "e {} {}"
  product record rec23: I8
  event ev5(a0: U8, a1: F32) severity diagnostic format "e {} {}"
  guarded command cmd5()
  internal port ip1()
  product record rec15: M.E2
  output port po1: [6] M.P21
  product record rec6: M.S12
  async command cmd0(a0: bool)
  product record rec27: M.S12 array
  product container cont18
  internal port ip4(a0: M.S12, a1: M.S7)
  async command cmd13()
  guarded command cmd2()
  product container cont0
  param prm16: I64 default 1
  product record rec30: F64
  product container cont19
  param prm9: U16 default 1
  param prm2: U32 default 1
  product record rec14: U64
  guarded command cmd14(a0: F64)
  param prm15: U16 default 1
  product container cont15
  product record rec16: bool
  param prm0: I16 default 1
  param prm1: U64 default 1
  event ev10() severity warning low format "e"
  product container cont29
  event ev2(a0: U8) severity diagnostic format "e {}"
  product container cont20
  product record rec2: M.E3
  product container cont21
  sync command cmd12(a0: I64, a1: I32)
  product container cont6
  product record rec32: F32
  product container cont10
  event ev8(a0: U16, a1: U8) severity warning low format "e {} {}"
  event ev16(a0: A15, a1: M.S12) severity activity high format "e {} {}"
  param prm11: U64 default 1
  product record rec28: I32 array
  event ev12(a0: string size 3) severity activity high format "e {}"
  product record rec3: M.S12
  product record rec31: M.N.A11 array
  product record rec1: K.S6 array
  product container cont23
  product record rec7: M.T9 array
  product record rec21: U8
  product container cont16
  guarded input port pi8: P23
  internal port ip2()
  guarded command cmd3(a0: A15)
  param prm8: I64 default 1
  product container cont26
  event ev13(a0: U32) severity warning low format "e {}"
  product record rec10: M.S7
  product record rec26: M.S14 array
  product container cont8
  param prm5: F32 default 1
  product record rec9: M.S12
  telemetry ch7: F64 update on change
  product record rec8: I16
  product container cont25
  sync command cmd4(a0: M.AaE8)
  product record rec0: M.AaE8
  product container cont14
  telemetry ch2: I64 update on change
  product record rec11: M.T9 array
  param prm7: F64 default 1
  product container cont1
  product record rec18: U64 array
  guarded input port pi0: [6] P22
  async command cmd15(a0: string, a1: string size 20)
  output port po5: M.P25
  product container cont27
  telemetry ch8: I64
  product container cont11
  output port po3: [2] M.P24
  event ev0(a0: I8, a1: I64) severity warning low format "e {} {}"
  product record rec17: U64 array
  product container cont28
  product record rec25: A15
  product container cont9
  param prm13: U16 default 1
  event ev1(a0: U64) severity warning low format "e {}"
  param prm3: F32 default 1
  async input port pi7: P23
  product record rec5: M.S7
}
}
active component C34 {
  sync product recv port productRecvIn
  product request port productRequestOut
  param set port prmSetOut
  product send port productSendOut
  text event port textEventOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  command recv port cmdIn
  product get port productGetOut
  time get port timeGetOut
  command reg port cmdRegOut
  event port eventOut
  param get port prmGetOut
  product record rec6: M.AaE8 array
  output port po1: [2] M.P25
  sync command cmd15(a0: I8)
  param prm16: U16 default 1
  param prm12: I32 default 1
  guarded command cmd16(a0: F32)
  sync input port pi5: [2] M.P25
  guarded command cmd28()
  param prm14: F32 default 1
  product record rec12: bool
  param prm3: I32 default 1
  product container cont5
  guarded command cmd1(a0: U8, a1: bool)
  param prm15: I8 default 1
  guarded command cmd18(a0: U8, a1: F32)
  product record rec2: I8
  product record rec9: M.AaE8 array
  param prm7: F64 default 1
  param prm1: F32 default 1
  async command cmd19(a0: M.T9)
  sync command cmd29(a0: K.S6, a1: I32)
  async command cmd3()
  sync command cmd21(a0: I64)
  sync input port pi0: M.P25
  sync command cmd6()
  sync input port pi7: [2] M.P21
  product container cont1
  product record rec13: M.E2
  async command cmd5()
  param prm8: I64 default 1
  product record rec8: U8
  product container cont9
  sync command cmd10(a0: U8, a1: F32)
  param prm13: F64 default 1
  product container cont6
  product record rec5: M.T9 array
  param prm4: U8 default 1
  sync command cmd14(a0: M.A16, a1: I64)
  param prm5: U16 default 1
  sync command cmd2(a0: M.AaE8)
  product record rec4: F64 array
  param prm9: U32 default 1
  event ev2(a0: M.S7, a1: F32) severity diagnostic format "e {} {}"
  event ev1(a0: K.S6, a1: M.E3) severity diagnostic format "e {} {}"
  product container cont4
  product record rec1: K.S6
  product record rec0: bool array
  param prm2: U64 default 1
  sync command cmd7()
  output port po8: [6] M.P24
  async command cmd22(a0: I16, a1: M.N.A11)
  sync input port pi2: [1] P23
  event ev0() severity activity high format "e"
  param prm11: U8 default 1
  event ev4(a0: M.N.A11, a1: U32) severity diagnostic format "e {} {}"
  param prm6: U32 default 1
  guarded command cmd17(a0: K.S6, a1: M.E3)
  product container cont10
  product record rec10: M.A16
  product record rec11: M.S12
  sync command cmd27(a0: K.S6)
  param prm0: U16 default 1
  output port po3: [6] M.P24
  product container cont7
  product container cont11
  async command cmd26()
  product container cont8
  product record rec3: U64
  telemetry ch0: U32
  product record rec15: I32
  sync command cmd25(a0: F32, a1: M.E2)
  async command cmd4(a0: M.T9)
  product record rec7: K.S6
  guarded command cmd30(a0: M.E3, a1: M.S14)
  async command NOP
  sync command cmd20(a0: M.AaE8)
  event ev3(a0: M.S12) severity warning low format "e {}"
  param prm10: U8 default 1
  guarded command cmd12(a0: A15)
  async command cmd11(a0: M.S7)
  guarded command cmd23(a0: F64, a1: I32)
  output port po4: P22
  guarded command cmd24()
  async command cmd31()
  guarded command cmd8(a0: I32, a1: M.N.A11)
  sync command cmd13(a0: M.N.A11)
  sync command cmd32(a0: bool, a1: M.E2)
  product record rec16: U8
  product container cont2
  product container cont3
  guarded input port pi6: M.P24
  sync command cmd9()
  product record rec14: U8
  sync command cmd0()
  product container cont0
}
queued component C35 {
  command recv port cmdIn
  event port eventOut
  product request port productRequestOut
  param set port prmSetOut
  time get port timeGetOut
  product send port productSendOut
  product get port productGetOut
  param get port prmGetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  text event port textEventOut
  telemetry port tlmOut
  event ev0() severity activity high format "e"
  guarded input port pi4: [3] M.P25
  product container cont5
  product container cont1
  product container cont3
  output port po9: [1] M.P21
  guarded input port pi6: [6] P22
  telemetry ch5: F64
  product container cont0
  event ev1(a0: M.S7) severity warning low format "e {}"
  telemetry ch11: M.S14
  output port po8: [2] P22
  output port po11: M.P25
  telemetry ch8: M.T9
  output port po1: P22
  telemetry ch2: bool
  product record rec3: M.AaE8
  telemetry ch1: U32
  product container cont6
  product container cont2
  product record rec1: F32
  sync command cmd2()
  output port po0: [2] P23
  output port po10: [1] P22
  telemetry ch9: M.N.A11 update on change
  telemetry ch7: M.E2
  telemetry ch14: I32
  guarded command cmd0(a0: U64, a1: string size 34)
  product record rec0: I16
  telemetry ch15: F32
  telemetry ch16: U16
  guarded command cmd4(a0: I8)
  param prm4: I16 default 1
  param prm2: I64 default 1
  telemetry ch12: M.T9 update on change
  async command NOP
  event ev2() severity warning low format "e"
  output port po2: [1] P23
  param prm3: I8 default 1
  telemetry ch0: string update on change
  product record rec2: I64
  param prm1: U32 default 1
  product container cont4
  output port po5: [1] P22
  telemetry ch13: U64
  param prm0: U64 default 1
  async command cmd1()
  output port po7: M.P24
  telemetry ch10: U8 update on change
  event ev3(a0: M.E2) severity diagnostic format "e {}"
  guarded command cmd3(a0: K.S6)
  telemetry ch6: I64
  sync input port pi3: M.P21
  telemetry ch4: M.E3
  telemetry ch3: U64
}
module M {
passive component BBC36 {
  text event port textEventOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  param get port prmGetOut
  product get port productGetOut
  time get port timeGetOut
  telemetry port tlmOut
  param set port prmSetOut
  product send port productSendOut
  product request port productRequestOut
  command reg port cmdRegOut
  command recv port cmdIn
  event port eventOut
  param prm23: I64 default 1
  param prm33: U32 default 1
  product record rec7: M.T9 array
  guarded command cmd1(a0: F32, a1: M.E3)
  param prm19: U64 default 1
  product container cont11
  guarded command cmd7()
  product record rec0: U64
  guarded command cmd14(a0: M.S14, a1: M.S14)
  param prm13: U64 default 1
  param prm24: I32 default 1
  sync command cmd13()
  param prm18: I8 default 1
  sync command cmd16(a0: M.S7, a1: F64)
  param prm7: I8 default 1
  sync input port pi2: [1] P22
  product container cont0
  product record rec16: M.A16
  telemetry ch3: M.AaE8
  telemetry ch1: K.S6 update on change
  guarded command cmd5(a0: M.T9)
  product record rec3: M.S7
  telemetry ch2: F32 update on change
  sync command cmd9(a0: I64, a1: M.T9)
  product container cont16
  product record rec8: U16
  param prm26: F32 default 1
  product record rec2: M.S7 array
  product container cont10
  product container cont13
  param prm17: U64 default 1
  product container cont15
  product record rec1: U8
  guarded command cmd15(a0: F64)
  param prm32: I32 default 1
  product record rec9: M.E3
  guarded command cmd12()
  param prm8: I64 default 1
  param prm31: I16 default 1
  guarded command cmd10(a0: M.T9, a1: F64)
  param prm14: I32 default 1
  param prm21: U8 default 1
  sync command cmd6(a0: M.S14)
  product record rec10: M.S7
  product container cont9
  param prm29: U64 default 1
  param prm1: I64 default 1
  param prm27: I64 default 1
  import K.If30
  param prm12: I16 default 1
  event ev4(a0: I32) severity warning low format "e {}"
  product container cont1
  product container cont5
  guarded input port pi1: [2] M.P24
  event ev2(a0: I8) severity warning low format "e {}"
  param prm6: I64 default 1
  output port po5: [3] P22
  telemetry ch4: U16 update on change
  param prm0: I8 default 1
  param prm3: F64 default 1
  output port po0: [1] M.P21
  event ev1(a0: U32, a1: F32) severity diagnostic format "e {} {}"
  param prm30: I16 default 1
  guarded command cmd3(a0: M.E3, a1: I64)
  product record rec4: M.S12 array
  import K.If28
  guarded input port pi6: [6] P23
  output port po3: M.P25
  guarded command cmd2(a0: M.AaE8)
  param prm28: U64 default 1
  telemetry ch0: U32 update on change
  product container cont8
  product container cont2
  param prm10: F64 default 1
  param prm20: F64 default 1
  product container cont6
  param prm11: F32 default 1
  product record rec11: U64
  param prm15: U8 default 1
  product container cont4
  param prm2: I16 default 1
  param prm22: U64 default 1
  product record rec13: U16
  product container cont7
  param prm25: F32 default 1
  param prm5: U32 default 1
  sync command cmd8(a0: K.S6)
  param prm16: I8 default 1
  product record rec5: M.E2
  product container cont12
  product record rec15: I8
  param prm4: F64 default 1
  param prm9: U64 default 1
  event ev0(a0: M.E2, a1: M.AaE8) severity diagnostic format "e {} {}"
  product record rec12: string
  sync command cmd4(a0: bool)
  product record rec6: F32
  product container cont14
  output port po4: [1] P22
  guarded command cmd0(a0: U8, a1: K.S6)
  event ev3(a0: string, a1: M.A16) severity warning low format "e {} {}"
  guarded command cmd11(a0: M.A16)
  product record rec14: M.S14
  product container cont3
}
}
module M {
instance i37: C32 base id 0x10000 queue size 10
}
module M {
instance i38: C34 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance Aai39: C34 base id 0x30000 queue size 10 stack size 1024 priority 5
}
}
module M {
module N {
deployment topology Top40 {
  instance M.i38
  instance M.i37
  instance M.N.Aai39
  connections G0 {
    M.N.Aai39.po1[0] -> M.N.Aai39.pi0[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.i37.ch5
      M.i37.ch11
      M.i37.ch0
      M.i37.ch2
      M.N.Aai39.ch0
      M.i37.ch3
      M.i37.ch14
      M.i37.ch8
      M.i37.ch13
      M.i37.ch1
      M.i37.ch10
      M.i37.ch6
      M.i37.ch4
      M.i37.ch16
      M.i37.ch9
      M.i37.ch7
      M.i38.ch0
      M.i37.ch15
      M.i37.ch12
    }
  }
}
}
}
module K {
topology Top41 {
  instance M.N.Aai39
  instance M.i38
  instance M.i37
  connections G0 {
    unmatched M.i38.po3 -> M.N.Aai39.pi6
    M.N.Aai39.po4 -> M.i37.pi1
    unmatched M.i38.po4[0] -> M.i37.pi1[1]
    M.N.Aai39.po3 -> M.i38.pi6
  }
  connections G1 {
    unmatched M.N.Aai39.po8[0] -> M.i38.pi6[0]
    unmatched M.N.Aai39.po1 -> M.N.Aai39.pi0
    unmatched M.i38.po1 -> M.N.Aai39.pi0[0]
    unmatched M.N.Aai39.po3 -> M.i38.pi6
  }
  connections G2 {
    unmatched M.i38.po8 -> M.N.Aai39.pi6[0]
  }
  connections G3 {
    unmatched M.N.Aai39.po3[2] -> M.N.Aai39.pi6[0]
    M.i38.po1 -> M.i38.pi5
    M.N.Aai39.po1[1] -> M.i38.pi0
  }
  connections G4 {
    M.N.Aai39.po3 -> M.i38.pi6
    M.i38.po8[1] -> M.i38.pi6[0]
    M.N.Aai39.po3 -> M.i38.pi6[0]
    M.i38.po8 -> M.i38.pi6
  }
}
}
