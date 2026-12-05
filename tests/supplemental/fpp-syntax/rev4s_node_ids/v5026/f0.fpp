module K {
dictionary type T1 = U64
}
module K {
enum E2: I32 { K0, K1, K2, K3, K4 }
}
module M {
struct S3 { f1: I64, f3: [3] U64, f16: I32, f11: string, f15: U64, f13: K.E2, f7: U8, f9: U16, f8: [3] I16, f6: I64, f14: I16, f2: I64, f0: U64, f12: U16, f5: U16, f4: [1] F32, f10: I32 }
}
struct S4 { f1: [1] M.S3, f2: [1] F32, f3: [2] M.S3, f4: I16, f5: I64, f0: U64, f6: I16 }
dictionary type T5 = F32
module M {
dictionary enum E6 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
}
module M {
dictionary struct S7 { f4: F32, f31: T5, f23: U64, f13: U8, f32: K.T1, f7: F32, f27: U32, f0: [3] I64, f8: [2] K.E2, f28: U8, f29: I16, f21: I16, f2: I64, f3: U64, f1: I64, f17: [2] M.E6, f11: U32, f22: I64, f9: F64, f14: U8, f25: F32, f30: [2] I16, f5: I8, f12: [3] I32, f26: S4, f18: U32, f19: [2] I64, f6: F32, f20: U64, f33: I64, f10: T5, f16: F32, f15: U32, f24: T5 }
}
constant Aac8 = 8
module M {
port P9(a0: I8, a1: U16, a2: F64)
}
module M {
state machine SM10 {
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
  signal s33
  initial enter S0
  choice C0 { if g0 do { a2, a1 } enter C1 else enter C1 }
  choice C1 { if g0 enter S0 else enter S0 }
  state S0 { on s2 enter S1
    on s15 enter C0
    on s32 do { a1 }
    on s9 do { a0 } enter C1
    on s21 do { a1 }
    on s26 enter C1 }
  state S1 { on s2 do { a0, a1 } enter S2
    on s7 enter C1
    on s27 do { a0 }
    on s29 if g0 enter S0
    on s30 if g0 do { a2 } enter S1
    on s22 do { a1, a0 } enter C0 }
  state S2 { on s27 enter S3 }
  state S3 { on s1 enter C0
    on s12 if g0 enter C1
    on s26 enter S2
    on s6 do { a2 } }
}
}
module M {
module N {
interface If11 {
  guarded input port x0i0: M.P9
  output port x0o1: [3] M.P9
  sync input port x0i2: M.P9
  sync input port x0i3: [3] M.P9
  output port x0o4: [6] M.P9
  guarded input port x0i5: [3] M.P9
  sync input port x0i6: [3] M.P9
  sync input port x0i7: M.P9
  output port x0o8: M.P9
  output port x0o9: [6] M.P9
  guarded input port x0i10: [6] M.P9
  sync input port x0i11: M.P9
  output port x0o12: [2] M.P9
  guarded input port x0i13: [6] M.P9
  output port x0o14: [2] M.P9
  sync input port x0i15: M.P9
  sync input port x0i16: M.P9
  output port x0o17: [6] M.P9
  sync input port x0i18: M.P9
  output port x0o19: [3] M.P9
  output port x0o20: [6] M.P9
  output port x0o21: [1] M.P9
  sync input port x0i22: M.P9
  output port x0o23: [3] M.P9
  guarded input port x0i24: [3] M.P9
  guarded input port x0i25: [1] M.P9
  output port x0o26: [6] M.P9
  output port x0o27: [2] M.P9
  sync input port x0i28: M.P9
  guarded input port x0i29: M.P9
  output port x0o30: M.P9
  sync input port x0i31: [3] M.P9
  output port x0o32: [3] M.P9
  sync input port x0i33: [6] M.P9
}
}
}
interface If12 {
  output port x1o0: [2] M.P9
  guarded input port x1i1: [2] M.P9
  output port x1o2: M.P9
  output port x1o3: M.P9
  sync input port x1i4: [3] M.P9
  output port x1o5: [6] M.P9
  output port x1o6: [3] M.P9
  output port x1o7: [2] M.P9
  output port x1o8: [6] M.P9
  sync input port x1i9: [2] M.P9
  guarded input port x1i10: [6] M.P9
  sync input port x1i11: [6] M.P9
}
module M {
interface AaIf13 {
  sync input port x2i0: M.P9
  guarded input port x2i1: [2] M.P9
  output port x2o2: M.P9
  output port x2o3: [3] M.P9
  sync input port x2i4: [3] M.P9
  guarded input port x2i5: [6] M.P9
  sync input port x2i6: M.P9
  sync input port x2i7: [1] M.P9
  sync input port x2i8: [3] M.P9
  import If12
}
}
module M {
interface If14 {
  guarded input port x3i0: [6] M.P9
  output port x3o1: M.P9
  guarded input port x3i2: [1] M.P9
  output port x3o3: [3] M.P9
  guarded input port x3i4: [3] M.P9
  guarded input port x3i5: [1] M.P9
  guarded input port x3i6: M.P9
  guarded input port x3i7: M.P9
  sync input port x3i8: M.P9
  guarded input port x3i9: [6] M.P9
  guarded input port x3i10: [3] M.P9
  guarded input port x3i11: [6] M.P9
  output port x3o12: [2] M.P9
  output port x3o13: [6] M.P9
  sync input port x3i14: M.P9
  output port x3o15: [6] M.P9
  output port x3o16: [2] M.P9
  guarded input port x3i17: [6] M.P9
  sync input port x3i18: [2] M.P9
  guarded input port x3i19: [2] M.P9
  sync input port x3i20: [2] M.P9
  guarded input port x3i21: M.P9
  guarded input port x3i22: [3] M.P9
  output port x3o23: [3] M.P9
  guarded input port x3i24: [3] M.P9
  output port x3o25: M.P9
  sync input port x3i26: [6] M.P9
  output port x3o27: [2] M.P9
  sync input port x3i28: M.P9
  sync input port x3i29: [3] M.P9
  sync input port x3i30: M.P9
  output port x3o31: [2] M.P9
  sync input port x3i32: [6] M.P9
  output port x3o33: [1] M.P9
}
}
module M {
interface If15 {
  guarded input port x4i0: [3] M.P9
  sync input port x4i1: M.P9
  guarded input port x4i2: [2] M.P9
  output port x4o3: M.P9
  output port x4o4: [2] M.P9
  output port x4o5: [3] M.P9
  output port x4o6: [6] M.P9
  sync input port x4i7: [6] M.P9
  guarded input port x4i8: [6] M.P9
}
}
module M {
module N {
interface If16 {
  output port x5o0: M.P9
  guarded input port x5i1: [3] M.P9
  guarded input port x5i2: M.P9
  guarded input port x5i3: [2] M.P9
  output port x5o4: [6] M.P9
  sync input port x5i5: M.P9
  output port x5o6: [3] M.P9
  output port x5o7: [6] M.P9
  output port x5o8: [3] M.P9
}
}
}
module M {
active component C17 {
  event port eventOut
  command reg port cmdRegOut
  product get port productGetOut
  text event port textEventOut
  product request port productRequestOut
  param set port prmSetOut
  command recv port cmdIn
  param get port prmGetOut
  product send port productSendOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  time get port timeGetOut
  telemetry port tlmOut
  param prm22: I8 default 1
  product container cont2
  product record rec22: U8
  state machine instance smi0: M.SM10
  telemetry ch6: I32
  param prm14: U16 default 1
  product container cont12
  product container cont19
  output port po11: [3] M.P9
  product container cont13
  param prm23: U64 default 1
  product container cont5
  param prm7: F64 default 1
  output port po29: [6] M.P9
  param prm4: F32 default 1
  product record rec19: M.E6 array
  async input port pi4: M.P9
  async input port pi32: [2] M.P9
  product record rec16: M.S7
  output port po12: M.P9
  product container cont28
  param prm1: I64 default 1
  output port po28: [2] M.P9
  output port po13: M.P9
  param prm25: U16 default 1
  product container cont4
  output port po33: M.P9
  product record rec17: M.S7
  telemetry ch15: F64
  product record rec12: string
  product record rec33: M.E6
  guarded input port pi25: [2] M.P9
  sync input port pi18: [3] M.P9
  product record rec26: I16
  event ev1(a0: K.T1) severity activity high format "e {}"
  product record rec27: U32
  telemetry ch5: I32 update on change
  sync input port pi19: [2] M.P9
  product record rec18: K.T1
  telemetry ch7: K.E2
  event ev2() severity warning low format "e"
  product container cont32
  product container cont16
  product container cont30
  param prm29: F64 default 1
  param prm33: I8 default 1
  product record rec11: I64
  product record rec14: S4 array
  sync input port pi31: M.P9
  product container cont0
  param prm32: U64 default 1
  product container cont14
  product container cont1
  output port po3: M.P9
  product record rec2: U64
  event ev6(a0: S4) severity warning low format "e {}"
  output port po21: [3] M.P9
  product container cont24
  product container cont26
  product record rec3: U32 array
  param prm15: U64 default 1
  param prm17: I16 default 1
  event ev4(a0: I32) severity diagnostic format "e {}"
  product container cont17
  sync input port pi20: M.P9
  product record rec13: T5
  param prm10: U32 default 1
  param prm21: I64 default 1
  state machine instance smi1: M.SM10
  product container cont9
  product container cont25
  telemetry ch16: T5
  param prm18: U8 default 1
  telemetry ch10: I8
  output port po23: M.P9
  product record rec24: string size 19
  product container cont3
  param prm13: U32 default 1
  product record rec31: F32
  product container cont22
  telemetry ch4: F64
  telemetry ch0: I16 update on change
  telemetry ch8: I8
  product record rec4: K.T1
  product record rec20: U8
  param prm31: U32 default 1
  output port po9: [6] M.P9
  import If12
  param prm0: I64 default 1
  product record rec30: T5
  event ev8(a0: M.E6, a1: I8) severity warning low format "e {} {}"
  product container cont29
  product record rec7: I8
  output port po0: [2] M.P9
  param prm30: U64 default 1
  product container cont7
  param prm5: U16 default 1
  output port po17: M.P9
  product record rec32: M.E6 array
  product container cont8
  product container cont21
  product container cont10
  product container cont6
  product container cont20
  sync input port pi27: [3] M.P9
  output port po30: M.P9
  param prm6: U16 default 1
  product record rec21: M.S3
  product record rec28: U32
  param prm27: U8 default 1
  product record rec6: U64 array
  product record rec1: M.E6
  guarded input port pi14: [6] M.P9
  telemetry ch13: I8 update on change
  param prm16: I8 default 1
  sync input port pi24: [3] M.P9
  product record rec25: I16
  product container cont27
  event ev5() severity diagnostic format "e"
  sync input port pi10: M.P9
  output port po15: [3] M.P9
  param prm19: F64 default 1
  param prm20: U32 default 1
  output port po5: [2] M.P9
  event ev3(a0: K.T1, a1: F64) severity diagnostic format "e {} {}"
  async command cmd0()
  param prm28: U16 default 1
  telemetry ch9: M.S3
  param prm2: I16 default 1
  product record rec0: U8 array
  product container cont23
  output port po22: [6] M.P9
  param prm8: U64 default 1
  telemetry ch2: F32 update on change
  param prm26: U8 default 1
  telemetry ch12: F32 update on change
  product record rec5: I16 array
  product record rec10: F64
  param prm9: I32 default 1
  telemetry ch3: bool
  product record rec29: U8
  product container cont11
  telemetry ch14: M.S3
  param prm12: I16 default 1
  param prm11: U64 default 1
  product record rec9: S4 array
  product record rec8: S4 array
  product record rec15: K.E2 array
  product container cont15
  output port po26: [3] M.P9
  guarded input port pi7: M.P9
  product container cont18
  telemetry ch11: K.E2 update on change
  output port po16: M.P9
  param prm3: I64 default 1
  event ev0(a0: U8) severity activity high format "e {}"
  event ev7(a0: U32, a1: T5) severity diagnostic format "e {} {}"
  output port po1: [3] M.P9
  param prm24: I8 default 1
  async input port pi2: M.P9
  output port po6: M.P9
  product record rec23: I32
  product container cont31
  sync input port pi8: [3] M.P9
  telemetry ch1: M.S3 update on change
}
}
module M {
active component C18 {
  product request port productRequestOut
  param get port prmGetOut
  command reg port cmdRegOut
  command recv port cmdIn
  text event port textEventOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  param set port prmSetOut
  product send port productSendOut
  time get port timeGetOut
  sync product recv port productRecvIn
  event port eventOut
  product get port productGetOut
  async input port pi0: M.P9
  output port po1: M.P9
  output port po2: [6] M.P9
  output port po3: [3] M.P9
  sync input port pi4: [2] M.P9
  event ev0(a0: F32, a1: K.E2) severity diagnostic format "e {} {}"
  event ev1(a0: string size 32) severity warning low id 0x3 format "e {}"
  event ev2() severity warning low id 0x6 format "e"
  event ev3(a0: I16) severity activity high format "e {}"
  event ev4() severity warning low format "e"
  event ev5(a0: U8) severity diagnostic format "e {}"
  event ev6(a0: U8) severity activity high format "e {}"
  event ev7(a0: S4, a1: S4) severity diagnostic format "e {} {}"
  event ev8(a0: S4, a1: I32) severity warning low id 0x18 format "e {} {}"
  event ev9(a0: K.E2) severity activity high id 0x1B format "e {}"
  event ev10(a0: U8, a1: K.T1) severity diagnostic format "e {} {}"
  event ev11(a0: M.E6, a1: T5) severity activity high format "e {} {}"
  event ev12(a0: F32, a1: string) severity activity high format "e {} {}"
  event ev13(a0: I16, a1: T5) severity activity high id 0x27 format "e {} {}"
  event ev14() severity diagnostic id 0x2A format "e"
  event ev15(a0: F32) severity diagnostic format "e {}"
  event ev16() severity activity high id 0x30 format "e"
  event ev17(a0: T5) severity activity high id 0x33 format "e {}"
  event ev18(a0: U8, a1: K.E2) severity warning low id 0x36 format "e {} {}"
  event ev19() severity diagnostic id 0x39 format "e"
  event ev20(a0: U16) severity diagnostic id 0x3C format "e {}"
  event ev21() severity diagnostic format "e"
  event ev22(a0: I32, a1: F64) severity warning low id 0x42 format "e {} {}"
  event ev23(a0: F64) severity warning low format "e {}"
  event ev24(a0: K.E2, a1: K.E2) severity diagnostic format "e {} {}"
  event ev25() severity warning low format "e"
  event ev26(a0: M.S7) severity activity high id 0x4E format "e {}"
  event ev27(a0: U32) severity diagnostic id 0x51 format "e {}"
  event ev28(a0: K.T1, a1: M.S3) severity activity high id 0x54 format "e {} {}"
  event ev29(a0: I32, a1: M.S7) severity activity high id 0x57 format "e {} {}"
  event ev30(a0: I64, a1: K.E2) severity warning low id 0x5A format "e {} {}"
  event ev31(a0: M.S3) severity activity high format "e {}"
  event ev32(a0: I8, a1: S4) severity diagnostic format "e {} {}"
  event ev33() severity activity high format "e"
  sync command cmd0()
  sync command cmd1()
  guarded command cmd2(a0: F32)
  guarded command cmd3(a0: bool)
  guarded command cmd4(a0: M.E6, a1: S4)
  sync command cmd5(a0: M.S3, a1: U8)
  async command cmd6()
  async command cmd7(a0: M.E6, a1: I64)
  sync command cmd8(a0: U8)
  param prm0: F64 default 1
  param prm1: U16 default 1
  param prm2: F64 default 1 id 0x6
  param prm3: I16 default 1 id 0x9
  param prm4: I16 default 1
  product record rec0: M.S3 array
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  internal port ip0(a0: I32)
  internal port ip1(a0: I8)
  internal port ip2(a0: K.T1)
  internal port ip3(a0: K.T1)
  internal port ip4()
  state machine instance smi0: M.SM10
  state machine instance smi1: M.SM10
  state machine instance smi2: M.SM10
  state machine instance smi3: M.SM10
  state machine instance smi4: M.SM10
  state machine instance smi5: M.SM10
  state machine instance smi6: M.SM10
  state machine instance smi7: M.SM10
  state machine instance smi8: M.SM10
}
}
queued component C19 {
  time get port timeGetOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  product get port productGetOut
  command resp port cmdResponseOut
  command recv port cmdIn
  param get port prmGetOut
  param set port prmSetOut
  event port eventOut
  product send port productSendOut
  command reg port cmdRegOut
  text event port textEventOut
  product request port productRequestOut
  output port po0: [1] M.P9
  output port po1: [3] M.P9
  guarded input port pi2: [3] M.P9
  output port po3: [3] M.P9
  async input port pi4: M.P9
  guarded input port pi5: [6] M.P9
  telemetry ch0: I16
  telemetry ch1: M.S7 update on change
  telemetry ch2: I64 id 0x6
  telemetry ch3: K.T1
  telemetry ch4: U8 update on change
  telemetry ch5: F64 id 0xF update on change
  telemetry ch6: F32 id 0x12 update on change
  telemetry ch7: F32 id 0x15 update on change
  telemetry ch8: I8 update on change
  telemetry ch9: U64
  telemetry ch10: K.E2 id 0x1E
  telemetry ch11: I32 id 0x21
  telemetry ch12: M.S3 update on change
  telemetry ch13: U32
  telemetry ch14: U16 update on change
  telemetry ch15: U8 id 0x2D
  telemetry ch16: I8 id 0x30 update on change
  telemetry ch17: U16
  telemetry ch18: U8 id 0x36
  telemetry ch19: U32 update on change
  telemetry ch20: U8 id 0x3C
  telemetry ch21: M.E6
  telemetry ch22: S4 id 0x42
  telemetry ch23: I32 id 0x45 update on change
  telemetry ch24: I8 id 0x48
  telemetry ch25: S4 update on change
  telemetry ch26: U64
  telemetry ch27: T5 id 0x51 update on change
  telemetry ch28: U64
  telemetry ch29: I16 id 0x57
  telemetry ch30: F32 id 0x5A update on change
  telemetry ch31: I64
  telemetry ch32: I8 update on change
  telemetry ch33: U8 update on change
  event ev0(a0: K.T1) severity activity high id 0x0 format "e {}"
  event ev1(a0: M.S7, a1: U16) severity diagnostic id 0x3 format "e {} {}"
  event ev2(a0: M.S3) severity activity high id 0x6 format "e {}"
  event ev3(a0: K.T1, a1: M.S7) severity diagnostic format "e {} {}"
  event ev4(a0: I16) severity activity high format "e {}"
  event ev5(a0: string size 8) severity activity high id 0xF format "e {}"
  async command cmd0(a0: K.T1, a1: M.S7)
  sync command cmd1()
  sync command cmd2(a0: K.E2)
  sync command cmd3(a0: F64, a1: S4)
  sync command cmd4(a0: K.E2, a1: T5)
  sync command cmd5(a0: K.E2)
  sync command cmd6(a0: M.S7)
  async command cmd7(a0: K.T1)
  guarded command cmd8(a0: U64, a1: M.S7)
  param prm0: U32 default 1 id 0x0
  param prm1: F64 default 1
  param prm2: F32 default 1
  product record rec0: M.S3 id 0x0
  product record rec1: M.E6 id 0x3
  product record rec2: I16 array
  product record rec3: S4
  product record rec4: K.E2 id 0xC
  product record rec5: S4 id 0xF
  product record rec6: K.E2 id 0x12
  product record rec7: I8 id 0x15
  product record rec8: U32 array
  product record rec9: bool
  product record rec10: M.S7 array id 0x1E
  product record rec11: I16 id 0x21
  product record rec12: M.S7 array
  product record rec13: T5
  product record rec14: T5 array
  product record rec15: U8 id 0x2D
  product record rec16: K.T1 id 0x30
  product record rec17: K.E2
  product record rec18: M.S7
  product record rec19: I64 array
  product record rec20: U8
  product record rec21: string size 26 array
  product record rec22: U64 id 0x42
  product record rec23: S4 id 0x45
  product record rec24: S4 id 0x48
  product record rec25: I8 id 0x4B
  product record rec26: S4
  product record rec27: K.T1 array
  product record rec28: U32 id 0x54
  product record rec29: U32
  product record rec30: T5 id 0x5A
  product record rec31: I16
  product record rec32: S4 id 0x60
  product record rec33: M.S7
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13
  product container cont14
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18
  product container cont19
  product container cont20 id 0x3C
  product container cont21 id 0x3F
  product container cont22 id 0x42
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25
  product container cont26 id 0x4E
  product container cont27
  product container cont28
  product container cont29
  product container cont30
  product container cont31
  product container cont32 id 0x60
  internal port ip0(a0: S4)
}
module M {
active component C20 {
  command recv port cmdIn
  command resp port cmdResponseOut
  param set port prmSetOut
  param get port prmGetOut
  product get port productGetOut
  time get port timeGetOut
  product request port productRequestOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  event port eventOut
  command reg port cmdRegOut
  text event port textEventOut
  product send port productSendOut
  guarded input port pi8: M.P9
  product container cont1
  telemetry ch4: U16
  state machine instance smi7: M.SM10
  internal port ip2(a0: U32, a1: U8)
  param prm27: I32 default 1
  product record rec5: U16 array
  param prm20: I32 default 1
  param prm10: U32 default 1
  event ev5() severity activity high format "e"
  param prm16: U64 default 1
  param prm24: U16 default 1
  event ev10(a0: I64) severity activity high format "e {}"
  event ev26() severity activity high format "e"
  param prm15: U8 default 1
  event ev7(a0: M.S7) severity diagnostic format "e {}"
  event ev11(a0: M.S3) severity activity high format "e {}"
  param prm12: I8 default 1
  product record rec1: F32
  event ev2(a0: T5) severity warning low format "e {}"
  param prm6: I32 default 1
  event ev21() severity diagnostic format "e"
  telemetry ch1: U16
  event ev30(a0: I32, a1: I16) severity diagnostic format "e {} {}"
  telemetry ch6: M.E6
  state machine instance smi5: M.SM10
  internal port ip4()
  state machine instance smi6: M.SM10
  product container cont0
  telemetry ch26: U16
  event ev20(a0: T5) severity activity high format "e {}"
  param prm26: U16 default 1
  event ev23(a0: K.E2, a1: K.E2) severity diagnostic format "e {} {}"
  param prm5: F32 default 1
  guarded command cmd5(a0: K.T1)
  import M.If14
  param prm21: U32 default 1
  async input port pi0: [6] M.P9
  event ev22(a0: S4) severity activity high format "e {}"
  event ev33() severity diagnostic format "e"
  event ev24(a0: M.S7) severity diagnostic format "e {}"
  telemetry ch21: I32
  event ev9() severity activity high format "e"
  event ev6() severity warning low format "e"
  product record rec0: K.E2
  telemetry ch16: string size 6
  state machine instance smi4: M.SM10
  output port po4: [3] M.P9
  telemetry ch9: M.S3
  product container cont2
  product container cont4
  param prm14: I16 default 1
  product record rec8: F64
  telemetry ch25: I16
  param prm1: I8 default 1
  event ev16(a0: T5, a1: bool) severity warning low format "e {} {}"
  telemetry ch12: T5 update on change
  telemetry ch18: F64
  output port po3: [6] M.P9
  telemetry ch29: K.E2
  event ev12(a0: S4, a1: U8) severity activity high format "e {} {}"
  telemetry ch14: bool update on change
  product container cont3
  telemetry ch2: U64
  telemetry ch19: I32 update on change
  state machine instance smi8: M.SM10
  event ev17(a0: U32, a1: F64) severity diagnostic format "e {} {}"
  telemetry ch5: I16
  param prm22: F64 default 1
  guarded command cmd11(a0: bool, a1: T5)
  event ev15() severity diagnostic format "e"
  internal port ip1(a0: S4, a1: M.E6)
  event ev31() severity activity high format "e"
  state machine instance smi1: M.SM10
  event ev8(a0: S4, a1: U64) severity warning low format "e {} {}"
  param prm7: U8 default 1
  event ev13(a0: S4) severity warning low format "e {}"
  param prm9: I64 default 1
  guarded command cmd10()
  async command cmd1()
  guarded input port pi1: [3] M.P9
  event ev32(a0: K.E2, a1: I16) severity warning low format "e {} {}"
  product record rec2: T5
  event ev28(a0: T5, a1: I8) severity activity high format "e {} {}"
  param prm31: U8 default 1
  sync command cmd6()
  telemetry ch8: I32 update on change
  output port po7: M.P9
  telemetry ch7: M.S3
  telemetry ch30: U8 update on change
  event ev0(a0: U64, a1: K.E2) severity warning low format "e {} {}"
  product record rec6: T5
  param prm32: I8 default 1
  telemetry ch15: I16
  telemetry ch10: U8
  guarded command cmd8()
  output port po6: [6] M.P9
  telemetry ch20: U32 update on change
  param prm8: F32 default 1
  param prm25: U64 default 1
  param prm0: I64 default 1
  event ev3(a0: M.S7, a1: I8) severity warning low format "e {} {}"
  sync command cmd4()
  param prm11: I16 default 1
  param prm18: F32 default 1
  internal port ip3(a0: F32)
  product record rec3: I8 array
  param prm23: I32 default 1
  param prm30: F32 default 1
  sync command cmd9(a0: U8)
  product record rec7: I32
  event ev4() severity warning low format "e"
  async command cmd3(a0: T5)
  telemetry ch13: I8 update on change
  param prm3: U16 default 1
  telemetry ch32: U8 update on change
  output port po5: [1] M.P9
  telemetry ch31: U8 update on change
  event ev25() severity activity high format "e"
  guarded command cmd7()
  telemetry ch3: I8
  telemetry ch23: M.S3
  event ev29(a0: F32) severity diagnostic format "e {}"
  event ev19(a0: M.S3) severity warning low format "e {}"
  telemetry ch27: I8 update on change
  telemetry ch17: K.E2
  telemetry ch33: I32 update on change
  event ev18() severity diagnostic format "e"
  param prm4: U64 default 1
  async command cmd0(a0: T5, a1: bool)
  internal port ip0(a0: K.T1, a1: M.S3)
  param prm17: I16 default 1
  param prm29: U8 default 1
  state machine instance smi0: M.SM10
  state machine instance smi2: M.SM10
  telemetry ch24: I8 update on change
  event ev14(a0: I8) severity warning low format "e {}"
  param prm28: I64 default 1
  telemetry ch0: F32
  event ev1(a0: M.S3, a1: T5) severity diagnostic format "e {} {}"
  param prm2: U32 default 1
  import M.If15
  telemetry ch11: I32 update on change
  param prm13: I64 default 1
  sync command cmd2(a0: bool)
  telemetry ch28: F32
  param prm19: U32 default 1
  telemetry ch22: I64 update on change
  product record rec4: F32
  event ev27(a0: string size 24) severity activity high format "e {}"
  output port po2: M.P9
  state machine instance smi3: M.SM10
}
}
queued component C21 {
  time get port timeGetOut
  event port eventOut
  sync product recv port productRecvIn
  text event port textEventOut
  command reg port cmdRegOut
  command recv port cmdIn
  product send port productSendOut
  param set port prmSetOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  param get port prmGetOut
  product request port productRequestOut
  product get port productGetOut
  sync command cmd17(a0: K.E2, a1: I16)
  param prm4: U8 default 1
  event ev7(a0: M.S7) severity diagnostic format "e {}"
  event ev33() severity diagnostic format "e"
  event ev26(a0: U8, a1: K.E2) severity diagnostic format "e {} {}"
  async input port pi5: M.P9
  event ev21(a0: S4) severity diagnostic format "e {}"
  output port po26: [2] M.P9
  sync command cmd24(a0: M.S7, a1: I32)
  output port po2: [6] M.P9
  output port po6: [3] M.P9
  sync command cmd3()
  async input port pi25: M.P9
  output port po11: [2] M.P9
  event ev17(a0: string) severity diagnostic format "e {}"
  guarded command cmd29()
  telemetry ch0: T5
  guarded command cmd26()
  async command cmd30(a0: U64)
  guarded command cmd6(a0: T5, a1: I8)
  sync command cmd1(a0: M.S7, a1: M.S3)
  guarded command cmd13(a0: M.E6, a1: bool)
  sync command cmd32(a0: I16, a1: M.S7)
  event ev14(a0: K.T1) severity activity high format "e {}"
  async input port pi27: [1] M.P9
  guarded command cmd20(a0: M.S7)
  event ev24(a0: M.S3) severity diagnostic format "e {}"
  async command cmd28(a0: M.E6, a1: M.S3)
  event ev13(a0: T5, a1: M.S7) severity activity high format "e {} {}"
  product record rec3: M.S3
  guarded input port pi14: [6] M.P9
  guarded input port pi17: [3] M.P9
  output port po31: M.P9
  event ev31(a0: M.S3, a1: M.S3) severity activity high format "e {} {}"
  event ev9() severity activity high format "e"
  event ev2() severity warning low format "e"
  event ev0(a0: M.E6) severity activity high format "e {}"
  event ev22() severity diagnostic format "e"
  output port po16: [2] M.P9
  async command cmd10(a0: M.S7)
  param prm1: U32 default 1
  guarded input port pi30: [6] M.P9
  guarded command cmd19(a0: M.S7)
  event ev15(a0: S4) severity activity high format "e {}"
  sync input port pi32: [2] M.P9
  event ev1(a0: S4, a1: K.E2) severity warning low format "e {} {}"
  sync command cmd23()
  output port po9: [2] M.P9
  output port po24: [3] M.P9
  guarded command cmd14()
  async input port pi7: [6] M.P9
  event ev16(a0: F32, a1: F64) severity diagnostic format "e {} {}"
  output port po3: [6] M.P9
  product record rec7: M.S3 array
  event ev29() severity warning low format "e"
  event ev23() severity warning low format "e"
  event ev28() severity activity high format "e"
  guarded command cmd9()
  product record rec5: string size 9
  sync command cmd22(a0: T5)
  guarded command cmd12(a0: K.T1)
  product record rec4: U16
  async command cmd15(a0: K.E2)
  param prm0: F32 default 1
  event ev6(a0: string size 12) severity warning low format "e {}"
  sync command cmd2(a0: U8)
  event ev27(a0: U16) severity warning low format "e {}"
  product container cont2
  product record rec2: K.T1 array
  guarded input port pi0: M.P9
  output port po21: [2] M.P9
  import M.N.If11
  event ev30() severity warning low format "e"
  param prm5: I64 default 1
  guarded command cmd25(a0: U16, a1: U8)
  sync command cmd4()
  async input port pi18: M.P9
  output port po8: [2] M.P9
  sync command cmd11()
  param prm3: U16 default 1
  output port po15: [2] M.P9
  product record rec0: string size 20
  event ev8(a0: F64) severity warning low format "e {}"
  output port po29: [2] M.P9
  output port po4: M.P9
  async command cmd8()
  param prm6: I8 default 1
  sync command cmd31(a0: I64, a1: T5)
  guarded command cmd21(a0: string size 3)
  event ev4() severity diagnostic format "e"
  guarded command cmd7()
  product record rec6: I16 array
  event ev32(a0: bool) severity warning low format "e {}"
  event ev3(a0: T5, a1: K.T1) severity warning low format "e {} {}"
  guarded input port pi22: [2] M.P9
  output port po20: [2] M.P9
  sync input port pi19: M.P9
  sync input port pi28: [2] M.P9
  sync command cmd0(a0: K.T1, a1: K.E2)
  param prm2: U8 default 1
  product record rec8: M.E6
  output port po12: [6] M.P9
  event ev12(a0: T5) severity warning low format "e {}"
  product container cont0
  product record rec1: K.E2 array
  event ev11(a0: K.T1) severity diagnostic format "e {}"
  sync command cmd18(a0: I8, a1: K.T1)
  event ev20(a0: I64, a1: S4) severity diagnostic format "e {} {}"
  telemetry ch1: U16 update on change
  sync command cmd27(a0: I32, a1: M.S7)
  product container cont1
  sync command cmd33(a0: S4, a1: U16)
  telemetry ch2: I32
  event ev25(a0: M.S3) severity activity high format "e {}"
  output port po1: [6] M.P9
  output port po13: [2] M.P9
  event ev5(a0: U64, a1: U64) severity activity high format "e {} {}"
  async input port pi23: M.P9
  guarded input port pi10: M.P9
  event ev10(a0: I8) severity activity high format "e {}"
  async command cmd5()
  sync command cmd16(a0: I16, a1: M.S3)
  event ev19(a0: M.E6, a1: F64) severity warning low format "e {} {}"
  guarded input port pi33: [6] M.P9
  event ev18(a0: M.S7) severity activity high format "e {}"
}
module M {
module N {
instance i22: M.C17 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i23: M.C20 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module M {
instance i24: C19 base id 0x30000 queue size 10
}
module K {
instance i25: C19 base id 0x40000 queue size 10
}
module M {
instance i26: C19 base id 0x50000 queue size 10
}
module K {
instance i27: M.C18 base id 0x60000 queue size 10 stack size 1024 priority 5
}
module K {
instance i28: M.C18 base id 0x70000 queue size 10 stack size 1024 priority 5
}
module M {
instance i29: M.C17 base id 0x80000 queue size 10 stack size 1024 priority 5
}
instance i30: M.C18 base id 0x90000 queue size 10 stack size 1024 priority 5
module M {
instance i31: M.C17 base id 0xA0000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i32: M.C20 base id 0xB0000 queue size 10 stack size 1024 priority 5
}
}
module K {
instance i33: C19 base id 0xC0000 queue size 10
}
instance i34: M.C18 base id 0xD0000 queue size 10 stack size 1024 priority 5
module M {
instance i35: C19 base id 0xE0000 queue size 10
}
module M {
instance i36: M.C17 base id 0xF0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i37: M.C20 base id 0x100000 queue size 10 stack size 1024 priority 5
}
module M {
instance i38: C21 base id 0x110000 queue size 10
}
module K {
instance i39: M.C18 base id 0x120000 queue size 10 stack size 1024 priority 5
}
include "inc.fppi"
module M {
instance i41: M.C18 base id 0x140000 queue size 10 stack size 1024 priority 5
}
instance i42: M.C18 base id 0x150000 queue size 10 stack size 1024 priority 5
module K {
instance i43: C21 base id 0x160000 queue size 10
}
module K {
instance i44: C19 base id 0x170000 queue size 10
}
module M {
instance i45: C21 base id 0x180000 queue size 10
}
module M {
instance i46: C21 base id 0x190000 queue size 10
}
module M {
module N {
instance i47: M.C20 base id 0x1A0000 queue size 10 stack size 1024 priority 5
}
}
instance i48: C21 base id 0x1B0000 queue size 10
module K {
instance i49: C21 base id 0x1C0000 queue size 10
}
module M {
instance i50: C19 base id 0x1D0000 queue size 10
}
instance BBi51: M.C20 base id 0x1E0000 queue size 10 stack size 1024 priority 5
instance i52: M.C18 base id 0x1F0000 queue size 10 stack size 1024 priority 5
module M {
instance i53: M.C20 base id 0x200000 queue size 10 stack size 1024 priority 5
}
module M {
instance i54: M.C20 base id 0x210000 queue size 10 stack size 1024 priority 5
}
module M {
instance i55: M.C20 base id 0x220000 queue size 10 stack size 1024 priority 5
}
deployment topology Top56 {
  instance M.i37
  instance M.i31
  instance i52
  instance M.i23
  instance K.i39
  instance M.N.i32
  instance M.i35
  instance M.i54
  instance K.i28
  instance BBi51
  instance K.i49
  instance K.i27
  instance M.i50
  instance K.i33
  instance K.i44
  instance M.i45
  instance i48
  instance i34
  instance i42
  instance M.i38
  instance M.N.i47
  instance M.i24
  instance M.i41
  instance M.i40
  instance M.i29
  instance K.i25
  instance K.i43
  instance M.i26
  instance M.i36
  instance M.N.i22
  instance M.i55
  instance i30
  instance M.i46
  instance M.i53
  connections G0 {
    K.i28.po1 -> M.i50.pi2[2]
    i52.po2 -> M.i46.x0i16[0]
  }
}
module M {
module N {
topology Top57 {
  instance M.i40
  instance M.N.i22
  instance i52
  instance i30
  instance K.i43
  instance M.i35
  instance K.i44
  instance i34
  instance M.i23
  instance M.i50
  instance K.i28
  instance M.i38
  connections G0 {
    i52.po1 -> M.i35.pi4[0]
    unmatched K.i44.po0[0] -> M.i40.x3i14[0]
    M.i50.po0[0] -> i30.pi4
    unmatched M.i23.x3o15[0] -> M.i50.pi4
    unmatched i52.po2 -> M.i40.x3i4
    M.i35.po3[0] -> M.N.i22.pi19
    unmatched K.i43.po3 -> K.i43.x0i10[3]
    unmatched i34.po2 -> M.N.i22.x1i11
    unmatched K.i44.po1 -> K.i43.pi10[0]
    unmatched M.i40.x3o33[0] -> M.i40.pi8
    M.i35.po1 -> M.i23.x3i24
    unmatched M.i23.po3[0] -> M.i38.pi0[0]
    M.N.i22.x1o7[0] -> M.i40.x3i0
    unmatched M.N.i22.po30 -> M.i38.pi28[0]
    M.N.i22.po0 -> K.i28.pi4[0]
    unmatched i34.po3[0] -> M.i38.x0i15[0]
    unmatched M.i38.x0o17 -> M.i38.pi30[2]
    unmatched i52.po2[1] -> M.i38.pi5
    K.i43.x0o23 -> M.i40.x3i32[0]
    i30.po2 -> M.i38.x0i10[1]
    unmatched i52.po2[2] -> M.i23.x3i9
    i52.po3[0] -> M.i38.pi25
    i34.po2[1] -> M.i23.pi0[2]
    unmatched i34.po1[0] -> K.i43.x0i28[0]
    unmatched K.i43.po24 -> M.i40.x3i21[0]
    unmatched i30.po3[0] -> M.i40.x4i1
    M.i40.x4o4[0] -> K.i43.pi30
    i52.po2[3] -> K.i43.pi27
    K.i28.po1 -> M.i38.x0i3
    unmatched M.i23.x3o25[0] -> M.i38.pi17
  }
}
}
}
module K {
deployment topology Top58 {
  instance M.i31
  instance M.i37
  instance M.i54
  instance M.i40
  instance i48
  instance K.i33
  instance M.N.i22
  instance M.i53
  instance M.i50
  instance M.i55
  instance i30
  instance i52
  instance K.i27
  instance M.i46
  instance K.i28
  instance M.i45
  instance M.i24
  instance M.N.i47
  instance K.i25
  instance M.i29
  instance i34
  instance K.i39
  instance M.i23
  instance BBi51
  instance K.i44
  instance K.i49
  instance M.i36
  instance K.i43
  instance M.i26
  instance M.i35
  instance M.i41
  instance M.N.i32
  instance i42
  instance M.i38
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog { K.i43, M.i54, M.i35, M.i29, i30, M.N.i47, K.i25, M.i26, M.i24, K.i44, M.i46, K.i27, M.i55, M.i23, M.i36, M.N.i22, i34, M.i50, K.i33, K.i39, i48, M.i37, i42, M.i40, i52, M.i41, M.i38, BBi51, M.N.i32, M.i45, M.i53, K.i28, M.i31, K.i49 }
  connections G0 {
    K.i43.po12[0] -> M.i46.x0i3
    i42.po1[0] -> K.i49.x0i22[0]
    M.i55.po4[0] -> K.i39.pi0
    M.i38.x0o30 -> BBi51.x3i26
    M.i40.po4[0] -> M.i40.pi1
    i48.x0o14 -> M.i50.pi2[1]
    K.i44.po0 -> M.N.i22.pi18
    M.i45.po21 -> M.i46.pi30
    M.i36.po5 -> M.N.i32.x4i8[4]
    M.i31.po9[0] -> M.i37.x3i19[1]
    M.i53.po7 -> K.i43.pi18
    M.i29.po22 -> M.i38.pi22[0]
    M.i40.x3o1 -> K.i43.x0i2
    BBi51.po6 -> M.i29.pi18[0]
    M.i29.x1o2[0] -> M.N.i32.x3i21
    M.i46.x0o21 -> M.i29.x1i4[2]
    M.i26.po1 -> K.i49.pi28
    M.i55.po3 -> i48.x0i13
    M.N.i22.po22[0] -> K.i39.pi0
    M.i55.po5 -> K.i43.pi14
    M.N.i32.x4o5[0] -> M.i53.x4i0[0]
    K.i25.po0 -> K.i43.pi17
    K.i39.po1 -> M.i38.x0i10[0]
    M.N.i47.po4[0] -> M.N.i47.pi8
    M.i55.po4[1] -> M.N.i32.x3i21
    i34.po2 -> M.N.i22.x1i9
    i30.po2 -> i48.pi32
    M.i35.po1[0] -> K.i49.pi7
    BBi51.x3o23[0] -> i48.x0i10
    M.i41.po2 -> i48.x0i2
    M.i26.po1 -> i48.x0i10[4]
    M.i37.x3o27[0] -> M.i23.x3i29
    K.i33.po3 -> M.i55.x3i4[1]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.i23.ch14
      M.i53.ch6
      M.N.i32.ch18
      M.N.i32.ch29
      M.i35.ch25
      BBi51.ch15
      K.i44.ch13
      M.i35.ch22
      M.i24.ch33
      K.i44.ch31
      M.N.i32.ch23
      M.i54.ch13
      M.N.i32.ch19
      M.i37.ch13
      M.i55.ch25
      BBi51.ch15
    }
    packet Pk1 id 2 group 0 {
      M.i50.ch3
      M.i23.ch31
      K.i25.ch1
      M.N.i32.ch25
      M.i55.ch19
      K.i44.ch14
      M.i53.ch29
      M.i37.ch29
      M.i23.ch33
      K.i44.ch24
      K.i33.ch26
      M.i36.ch3
      M.i50.ch0
      M.i50.ch9
      K.i49.ch0
    }
    packet Pk2 group 0 {
      M.N.i22.ch3
      M.N.i32.ch31
      M.i37.ch20
      M.i29.ch16
      M.i54.ch0
      K.i33.ch9
      M.i36.ch10
      M.i55.ch6
      M.N.i47.ch18
      M.i31.ch13
      M.i29.ch15
      M.i40.ch21
      M.i53.ch11
      BBi51.ch1
      M.i24.ch21
    }
    packet Pk3 id 6 group 0 {
      M.i26.ch2
      M.N.i47.ch21
      K.i33.ch12
      M.N.i47.ch24
      M.i35.ch9
      M.i35.ch11
      M.i55.ch18
      M.i40.ch3
      M.i50.ch20
      K.i25.ch10
      M.i45.ch2
      M.N.i47.ch7
      M.i36.ch15
      M.i50.ch31
      M.i54.ch11
    }
    packet Pk4 group 3 {
      K.i33.ch31
      K.i44.ch4
      M.i31.ch3
      BBi51.ch14
      K.i33.ch23
      M.i37.ch31
      M.i23.ch21
      M.i54.ch26
      M.i29.ch11
      M.i37.ch21
      M.i53.ch13
      M.i55.ch1
      K.i25.ch27
      M.i37.ch27
      K.i33.ch24
    }
    packet Pk5 group 2 {
      M.i29.ch10
      M.i23.ch9
      M.i23.ch25
      M.i40.ch8
      M.i36.ch7
      M.i36.ch2
      K.i25.ch9
      M.i31.ch16
      M.N.i22.ch2
      M.N.i22.ch8
      K.i44.ch23
      K.i33.ch14
      M.i31.ch11
      M.i55.ch27
      M.i36.ch4
    }
    packet Pk6 group 2 {
      M.N.i32.ch28
      M.i36.ch8
      M.i35.ch32
      M.i50.ch12
      M.i26.ch22
      BBi51.ch29
      i48.ch1
      M.i26.ch19
      K.i25.ch17
      M.i24.ch16
      M.i54.ch7
      M.i40.ch16
      M.i23.ch0
      M.i50.ch28
      K.i33.ch6
    }
    packet Pk7 group 2 {
      K.i33.ch30
      K.i33.ch15
      M.i23.ch28
      M.i26.ch10
      M.i29.ch7
      M.i35.ch1
      M.i23.ch2
      M.i26.ch9
      K.i25.ch4
      BBi51.ch19
      M.i31.ch5
      M.N.i47.ch25
      M.N.i22.ch1
      M.i24.ch5
      K.i33.ch22
    }
    packet Pk8 id 16 group 0 {
      M.i53.ch8
      BBi51.ch8
      K.i44.ch16
      M.i23.ch3
      K.i44.ch33
      BBi51.ch16
      M.i50.ch6
      M.i24.ch3
      K.i33.ch16
      M.i55.ch0
      M.i53.ch4
      M.i50.ch27
      M.i40.ch0
      M.i23.ch4
      M.i54.ch17
      BBi51.ch16
    }
    packet Pk9 id 18 group 2 {
      M.i55.ch8
      M.i31.ch6
      M.i35.ch23
      M.i24.ch22
      K.i25.ch31
      M.i37.ch4
      K.i44.ch10
      M.i40.ch19
      M.N.i47.ch32
      M.i38.ch1
      M.i54.ch24
      M.i24.ch12
      BBi51.ch28
      M.N.i32.ch12
      M.i26.ch0
    }
    packet Pk10 id 20 group 3 {
      M.i40.ch14
      M.i26.ch13
      M.i53.ch21
      M.i53.ch1
      M.i54.ch21
      M.i45.ch0
      M.i24.ch8
      M.N.i22.ch4
      M.i55.ch29
      M.N.i32.ch8
      M.i50.ch18
      M.i50.ch11
      M.i36.ch12
      M.i50.ch17
      M.N.i32.ch16
      M.i50.ch17
    }
    packet Pk11 group 1 {
      M.i37.ch9
      M.i29.ch1
      M.N.i22.ch15
      M.i24.ch7
      M.i35.ch18
      M.i50.ch30
      M.i35.ch12
      M.i31.ch14
      M.i36.ch11
      K.i44.ch7
      M.i53.ch32
      M.i24.ch32
      M.i31.ch9
      i48.ch0
      M.i29.ch5
    }
    packet Pk12 id 24 group 1 {
      M.i37.ch6
      M.N.i32.ch24
      M.i36.ch14
      M.i23.ch15
      M.i50.ch14
      M.i38.ch2
      K.i33.ch18
      M.i26.ch6
      K.i33.ch20
      M.i36.ch9
      M.i54.ch14
      M.i50.ch29
      K.i33.ch11
      M.N.i47.ch20
      M.i50.ch22
    }
    packet Pk13 group 1 {
      K.i25.ch19
      M.i40.ch24
      M.i53.ch10
      M.i37.ch16
      M.i54.ch16
      M.i31.ch12
      K.i25.ch5
      K.i25.ch16
      M.N.i22.ch9
      M.i31.ch4
      M.i31.ch10
      M.i24.ch14
      M.i36.ch6
      M.i24.ch28
      M.i35.ch5
      K.i25.ch16
    }
    packet Pk14 group 1 {
      K.i25.ch12
      M.i26.ch21
      M.i37.ch17
      M.i55.ch24
      M.N.i47.ch8
      M.i55.ch2
      BBi51.ch18
      M.i40.ch20
      M.i24.ch2
      M.i24.ch18
      M.i55.ch15
      M.N.i32.ch13
      M.i24.ch29
      M.i53.ch23
      M.i54.ch9
    }
    packet Pk15 group 0 {
      M.i46.ch1
      K.i44.ch8
      M.i23.ch18
      M.i24.ch11
      M.i37.ch0
      M.N.i47.ch4
      M.i54.ch25
      K.i44.ch18
      M.i31.ch0
      M.i53.ch26
      M.i26.ch20
      M.i40.ch7
      K.i33.ch28
      M.i45.ch1
      M.N.i47.ch14
    }
    packet Pk16 group 3 {
      M.i26.ch15
      K.i25.ch8
      M.i31.ch7
      K.i44.ch0
      M.i26.ch31
      K.i25.ch33
      M.i37.ch26
      M.N.i22.ch6
      K.i33.ch2
      M.i35.ch13
      M.i40.ch13
      K.i33.ch19
      K.i44.ch22
      M.N.i47.ch19
      M.i35.ch2
    }
    packet Pk17 id 34 group 1 {
      M.N.i47.ch26
      M.i36.ch5
      M.N.i32.ch14
      M.i35.ch17
      M.i54.ch30
      M.i24.ch10
      M.i35.ch21
      K.i43.ch2
      M.N.i32.ch4
      M.N.i32.ch33
      M.N.i32.ch5
      BBi51.ch4
      K.i25.ch2
      M.N.i32.ch6
      K.i44.ch17
      M.N.i47.ch26
    }
    packet Pk18 group 3 {
      BBi51.ch32
      M.i53.ch28
      M.i29.ch4
      M.N.i47.ch33
      BBi51.ch24
      BBi51.ch25
      M.i35.ch27
      M.i46.ch0
      M.i50.ch23
      M.i40.ch2
      M.i37.ch33
      K.i25.ch6
      M.N.i32.ch3
      M.N.i32.ch7
      M.i50.ch4
    }
    packet Pk19 id 38 group 0 {
      K.i33.ch32
      K.i44.ch26
      K.i44.ch11
      M.i24.ch23
      M.i37.ch23
      M.N.i32.ch2
      M.i35.ch7
      BBi51.ch6
      K.i44.ch29
      M.i40.ch28
      M.i35.ch24
      M.i54.ch19
      M.i37.ch12
      K.i44.ch9
      M.N.i22.ch7
    }
    packet Pk20 group 0 {
      M.i55.ch3
      M.i55.ch4
      M.i50.ch15
      M.i24.ch13
      M.i26.ch18
      M.i24.ch6
      BBi51.ch30
      K.i25.ch23
      M.i53.ch19
      M.i24.ch25
      M.i37.ch10
      K.i25.ch20
      K.i44.ch25
      M.i54.ch29
      M.N.i47.ch6
      M.i26.ch18
    }
    packet Pk21 id 42 group 2 {
      K.i33.ch7
      K.i25.ch32
      M.N.i32.ch9
      K.i44.ch30
      M.i37.ch14
      M.i24.ch4
      M.i35.ch20
      K.i49.ch2
      M.i40.ch4
      M.i53.ch5
      M.i37.ch5
      K.i33.ch0
      M.i53.ch16
      K.i25.ch22
      M.i50.ch26
    }
    packet Pk22 group 2 {
      M.i54.ch22
      K.i33.ch4
      M.i31.ch1
      M.i37.ch8
      M.i35.ch14
      M.i54.ch23
      BBi51.ch7
      M.i23.ch16
      M.i54.ch10
      M.N.i32.ch32
      M.N.i47.ch28
      M.i29.ch2
      M.i54.ch20
      M.i23.ch6
      M.i26.ch12
    }
    packet Pk23 group 1 {
      i48.ch2
      BBi51.ch20
      M.i55.ch12
      K.i44.ch5
      M.i23.ch17
      M.i53.ch7
      M.N.i22.ch0
      M.N.i32.ch26
      M.i23.ch13
      BBi51.ch0
      K.i43.ch0
      M.i40.ch11
      M.N.i47.ch30
      M.i26.ch1
    }
    packet Pk24 group 0 {
      M.i40.ch12
      M.i29.ch8
      M.i54.ch3
      M.i55.ch21
      M.N.i32.ch15
      K.i44.ch20
      M.i50.ch16
      M.i26.ch26
      M.i36.ch1
      M.i26.ch24
      K.i43.ch1
      M.i23.ch32
      M.N.i32.ch20
      M.i37.ch7
    }
    packet Pk25 group 0 {
      M.i23.ch24
      M.i55.ch20
      M.N.i47.ch16
      M.i37.ch28
      M.i29.ch9
      M.i55.ch22
      M.i50.ch33
      M.N.i47.ch1
      M.N.i22.ch12
      M.N.i32.ch0
      M.i23.ch26
      K.i33.ch1
      M.i54.ch5
      M.i37.ch22
    }
    packet Pk26 id 52 group 2 {
      M.i23.ch12
      M.i40.ch15
      K.i44.ch6
      BBi51.ch5
      M.i29.ch6
      M.N.i47.ch10
      M.i26.ch17
      M.i24.ch31
      M.i55.ch9
      M.i35.ch30
      M.i54.ch15
      M.i29.ch0
      M.i35.ch33
      M.i54.ch27
      M.N.i47.ch10
    }
    packet Pk27 group 0 {
      M.i55.ch16
      M.i46.ch2
      M.i29.ch12
      M.N.i47.ch15
      M.i23.ch27
      M.i40.ch17
      BBi51.ch13
      M.i35.ch16
      M.i36.ch0
      M.i54.ch4
      M.i40.ch26
      M.i24.ch9
      M.N.i32.ch30
      K.i25.ch21
    }
    packet Pk28 group 3 {
      M.i24.ch1
      M.i23.ch30
      K.i25.ch28
      M.i26.ch8
      M.i40.ch1
      M.i55.ch26
      M.i26.ch14
      BBi51.ch33
      M.N.i32.ch22
      M.i55.ch14
      M.i37.ch32
      M.i24.ch17
      M.i26.ch7
      M.i54.ch8
    }
    packet Pk29 group 0 {
      M.N.i47.ch22
      M.i50.ch25
      M.i29.ch14
      K.i33.ch33
      M.i26.ch11
      M.i53.ch25
      BBi51.ch11
      BBi51.ch26
      M.i26.ch32
      M.i37.ch24
      M.i37.ch2
      M.i26.ch16
      M.i53.ch2
      M.i24.ch0
      M.i26.ch32
    }
    packet Pk30 group 0 {
      K.i25.ch7
      M.i26.ch3
      M.i55.ch28
      M.i53.ch27
      M.i54.ch12
      M.N.i47.ch17
      M.i50.ch2
      M.i23.ch1
      M.N.i47.ch31
      M.i23.ch7
      M.N.i47.ch3
      M.i50.ch10
      K.i33.ch29
      M.i35.ch26
    }
    packet Pk31 id 62 group 3 {
      M.N.i22.ch16
      M.i35.ch10
      M.i55.ch23
      BBi51.ch22
      M.N.i22.ch14
      M.N.i47.ch2
      K.i33.ch5
      K.i25.ch30
      M.i50.ch5
      M.i40.ch6
      M.i23.ch20
      M.i40.ch18
      M.i40.ch25
      M.i55.ch11
    }
    packet Pk32 id 64 group 2 {
      M.N.i47.ch23
      M.i40.ch29
      M.i54.ch31
      K.i49.ch1
      M.i23.ch8
      M.i23.ch19
      K.i44.ch21
      M.i54.ch2
      K.i25.ch29
      K.i25.ch24
      M.i54.ch28
      M.i23.ch29
      M.i53.ch9
      K.i44.ch27
    }
    packet Pk33 id 66 group 1 {
      K.i33.ch25
      M.i50.ch8
      M.i24.ch24
      M.i26.ch23
      M.i37.ch19
      M.N.i22.ch10
      M.i24.ch30
      M.i40.ch33
      M.i53.ch33
      M.i31.ch8
      M.i37.ch15
      M.i40.ch31
      M.i55.ch33
      M.i50.ch24
    }
  } omit {
    K.i44.ch2
    K.i44.ch32
    M.i23.ch23
    K.i44.ch15
    M.i53.ch15
    M.i23.ch10
    K.i25.ch25
    M.i29.ch3
    M.i37.ch25
    M.i26.ch30
    M.i40.ch27
    K.i33.ch13
    M.i35.ch6
    K.i44.ch3
    M.i35.ch31
    M.i40.ch5
    M.N.i32.ch11
    M.i35.ch3
    M.i55.ch31
    M.i26.ch33
    M.i35.ch8
    M.N.i47.ch29
    M.N.i22.ch5
    BBi51.ch21
    M.i53.ch20
    M.i54.ch6
    K.i44.ch19
    K.i25.ch13
    M.i53.ch18
    M.i55.ch30
    BBi51.ch10
    K.i33.ch3
    M.i40.ch9
    K.i25.ch15
    M.i53.ch22
    M.N.i32.ch27
    M.i37.ch11
    M.i50.ch19
    M.i24.ch15
    M.i53.ch0
    K.i25.ch3
    M.N.i32.ch17
    M.N.i22.ch11
    M.i35.ch19
    K.i25.ch0
    M.i24.ch20
    M.i26.ch29
    M.N.i47.ch13
    M.i55.ch13
    M.i37.ch1
    M.i26.ch5
    M.i35.ch4
    K.i25.ch26
    M.i55.ch17
    M.i35.ch28
    M.N.i32.ch1
    M.i40.ch23
    BBi51.ch31
    M.i40.ch10
    M.i53.ch14
    BBi51.ch9
    M.i50.ch13
    M.i31.ch15
    M.N.i47.ch11
    K.i44.ch1
    K.i44.ch28
    M.i24.ch26
    M.i54.ch1
    M.i26.ch25
    M.i50.ch1
    M.N.i22.ch13
    K.i33.ch27
    M.i38.ch0
    K.i33.ch8
    M.i23.ch11
    BBi51.ch12
    BBi51.ch2
    K.i25.ch14
    M.i37.ch18
    M.i40.ch30
    M.i40.ch22
    M.i31.ch2
    M.i53.ch12
    M.i29.ch13
    M.i23.ch22
    M.N.i32.ch21
    M.i53.ch17
    M.N.i47.ch9
    M.i35.ch15
    BBi51.ch17
    M.i55.ch10
    M.i24.ch19
    M.i26.ch27
    M.i53.ch3
    K.i33.ch10
    M.i40.ch32
    M.i50.ch21
    M.i54.ch33
    M.i36.ch16
    M.i55.ch7
    M.i53.ch24
    M.i54.ch32
    K.i44.ch12
    BBi51.ch27
    M.i37.ch3
    M.i24.ch27
    M.i55.ch32
    M.i50.ch7
    M.N.i32.ch10
    M.N.i47.ch12
    M.N.i47.ch27
    K.i33.ch21
    M.i55.ch5
    BBi51.ch3
    K.i25.ch11
    M.i53.ch31
    K.i25.ch18
    M.N.i47.ch5
    M.i54.ch18
    M.i35.ch29
    M.i23.ch5
    M.i36.ch13
    M.i26.ch4
    M.i50.ch32
    M.i26.ch28
    M.i37.ch30
    M.N.i47.ch0
    BBi51.ch23
    K.i33.ch17
    M.i53.ch30
    M.i35.ch0
  }
}
}
deployment topology Top59 {
  instance M.i31
  instance M.i37
  instance i30
  instance K.i44
  instance K.i28
  instance K.i25
  instance M.i41
  import M.N.Top57
  instance i42
  instance M.i50
  instance M.i24
  instance K.i43
  instance K.i39
  instance i48
  instance M.i23
  instance M.i46
  instance M.i26
  instance M.i29
  connections G0 {
    K.i44.po0[0] -> M.i31.pi20
    M.i24.po3[0] -> M.i46.x0i10[3]
    i48.x0o21[0] -> M.i46.pi28[1]
    i30.po1 -> M.i29.pi4[0]
    M.i23.po4 -> i42.pi4
    K.i44.po3 -> M.i23.pi0[2]
    M.i31.po5 -> M.i46.x0i5[1]
    K.i43.po26[0] -> K.i28.pi4
    K.i39.po1 -> M.i37.x3i0[4]
    M.i23.x3o27[0] -> K.i43.x0i10[0]
    M.i26.po0 -> i48.x0i28
    i30.po3 -> K.i43.x0i22[0]
    M.i31.po29 -> M.i24.pi4[0]
    i42.po1[0] -> K.i43.pi25
    i48.po15 -> M.i50.pi4
    M.i24.po3 -> M.i23.x4i0[0]
    M.i31.po23[0] -> M.i46.x0i25[0]
    M.i37.po7[0] -> M.i31.pi4
    M.i50.po1[0] -> M.i23.x3i10
    K.i39.po2 -> M.i37.x3i19[0]
    K.i43.x0o27 -> M.i37.x3i20
    i30.po3[1] -> M.i37.x4i7[1]
    M.i29.x1o5[0] -> K.i43.pi7[5]
    M.i26.po1 -> K.i43.pi22
    K.i43.x0o32 -> M.i37.x3i4
    K.i43.x0o26[0] -> M.i46.x0i11[0]
    M.i24.po3[2] -> K.i43.x0i13
    i42.po3 -> M.i23.x3i5
    M.i37.po6[0] -> M.i37.pi0
    M.i24.po1 -> K.i28.pi4
    K.i44.po3[1] -> M.i23.x3i7
    K.i28.po1[0] -> M.i23.x4i0[1]
    M.i50.po0 -> M.i29.pi32
  }
  connections G1 {
    K.i44.po3 -> M.i24.pi5
    K.i44.po1[0] -> i48.pi18[0]
    M.i31.x1o7 -> K.i43.x0i16[0]
    M.i46.x0o27 -> M.i46.pi22[1]
    i48.po11[0] -> M.i23.x3i29
  }
  connections G2 {
    i30.po3 -> M.i29.pi2
    M.i50.po1 -> i48.x0i33[3]
    M.i23.x3o3 -> M.i46.x0i25
  }
  connections G3 {
    K.i43.po29 -> M.i29.pi10
    M.i24.po0[0] -> M.i24.pi5[2]
    K.i28.po3 -> M.i37.x3i14[0]
    K.i43.po2[0] -> i48.x0i28[0]
    M.i31.po28 -> M.i31.pi27
    K.i39.po3 -> K.i43.pi10
    i48.x0o20 -> M.i29.pi2
    M.i46.x0o1[0] -> M.i46.pi19[0]
    i42.po2 -> M.i37.x3i29
    M.i46.po15 -> i48.x0i6[0]
    i30.po2 -> M.i37.x3i14[0]
    M.i23.po3[0] -> M.i29.x1i11[5]
    M.i26.po1 -> M.i31.pi2[0]
    K.i25.po1[0] -> M.i29.pi4
    M.i26.po3 -> M.i46.pi25
    M.i37.po5[0] -> i42.pi0
    M.i29.x1o6 -> K.i44.pi4[0]
    M.i46.x0o12 -> M.i29.pi2[0]
    M.i31.x1o2[0] -> M.i23.x3i4
    K.i28.po3 -> M.i26.pi2
    M.i46.po13[0] -> M.i31.pi14
    K.i43.po20 -> M.i46.pi27
    M.i37.po4 -> i48.pi27[0]
    K.i25.po3 -> M.i29.pi14
    M.i31.po9 -> i48.x0i33
    i42.po3 -> M.i31.pi19
  }
  connections G4 {
    i30.po2[1] -> i48.x0i2
    M.i29.x1o5[1] -> K.i43.pi14
    M.i37.x3o15[0] -> i48.pi18
    K.i39.po3 -> M.i23.x3i22[0]
    M.i41.po3 -> M.i23.pi0
    K.i39.po2 -> i48.x0i6[1]
    K.i28.po2[0] -> K.i44.pi5
    M.i41.po3[1] -> M.i37.x4i2[0]
    K.i28.po2[1] -> K.i43.pi33[4]
    K.i39.po2[2] -> M.i29.pi7
    M.i37.x4o4 -> M.i46.pi28
    M.i46.po8 -> M.i23.x3i18
    K.i43.x0o30[0] -> M.i46.pi30[4]
    K.i28.po3[2] -> M.i29.pi31[0]
    M.i37.po6[1] -> M.i37.x3i17[2]
    M.i29.po33 -> M.i37.x3i30
    K.i43.po4 -> M.i46.x0i18
    K.i44.po1 -> M.i29.pi32
    i48.po3 -> M.i23.x4i1
    M.i26.po3[1] -> i30.pi0[0]
    M.i50.po3 -> M.i46.x0i33[1]
    M.i29.po21 -> M.i23.x3i29
    M.i24.po1 -> i48.pi22[1]
    M.i41.po2 -> i48.x0i31[0]
    M.i46.po29[0] -> M.i37.pi8
    K.i25.po1[1] -> M.i23.x3i28[0]
    i42.po3 -> M.i37.x3i7[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i40.ch29
      M.i23.ch4
      M.i40.ch24
      M.i37.ch16
      M.i37.ch28
      K.i44.ch17
      M.N.i22.ch15
      K.i25.ch12
      M.i31.ch1
      M.i40.ch2
      K.i44.ch13
    }
    packet Pk1 group 1 {
      M.i50.ch11
      K.i44.ch15
      M.i26.ch4
      M.i31.ch5
      M.N.i22.ch3
      M.i23.ch26
      M.N.i22.ch16
      K.i25.ch16
      M.i24.ch0
      M.i46.ch0
      M.i40.ch18
    }
    packet Pk2 id 4 group 2 {
      M.i50.ch21
      M.i50.ch18
      M.i24.ch13
      K.i25.ch11
      M.i29.ch14
      K.i25.ch3
      K.i44.ch23
      M.i23.ch27
      M.i40.ch20
      M.i26.ch23
      M.i23.ch2
    }
    packet Pk3 group 3 {
      M.i35.ch19
      M.i50.ch23
      M.i31.ch15
      M.i35.ch3
      M.i23.ch30
      M.i24.ch7
      M.i40.ch33
      M.i23.ch17
      M.i23.ch12
      M.i38.ch1
      K.i25.ch1
    }
    packet Pk4 id 8 group 0 {
      M.i24.ch17
      M.i23.ch0
      M.i24.ch24
      M.i50.ch12
      M.i26.ch13
      M.i50.ch13
      M.i26.ch33
      M.i35.ch7
      K.i25.ch28
      M.i40.ch14
    }
    packet Pk5 group 2 {
      M.i40.ch15
      M.N.i22.ch5
      M.i24.ch11
      M.i29.ch8
      M.i37.ch20
      M.i50.ch2
      M.i24.ch9
      M.i26.ch14
      M.i26.ch28
      M.i35.ch13
    }
    packet Pk6 id 12 group 1 {
      M.i24.ch12
      K.i44.ch7
      M.i37.ch10
      M.i24.ch23
      M.i35.ch10
      K.i25.ch0
      M.i50.ch8
      K.i25.ch21
      M.i40.ch17
      M.i23.ch11
      K.i25.ch21
    }
    packet Pk7 id 14 group 3 {
      M.i35.ch21
      M.i26.ch7
      M.i24.ch26
      K.i44.ch14
      M.i37.ch7
      M.i26.ch5
      M.N.i22.ch14
      M.i50.ch7
      K.i25.ch25
      K.i44.ch1
    }
    packet Pk8 id 16 group 1 {
      M.i26.ch27
      M.i24.ch32
      M.i35.ch16
      M.i37.ch30
      M.i26.ch3
      M.i37.ch11
      M.i24.ch28
      K.i43.ch0
      M.i24.ch2
      M.i35.ch5
    }
  } omit {
    M.i37.ch8
    K.i44.ch9
    K.i44.ch11
    M.i23.ch9
    M.i46.ch2
    K.i25.ch26
    M.i26.ch10
    M.N.i22.ch12
    K.i25.ch29
    M.N.i22.ch0
    M.i38.ch2
    M.i40.ch10
    M.i37.ch29
    M.i40.ch22
    M.i24.ch29
    M.i35.ch15
    M.i23.ch25
    M.i37.ch17
    K.i25.ch13
    M.N.i22.ch6
    M.i24.ch31
    M.i23.ch33
    K.i25.ch23
    K.i44.ch25
    K.i44.ch31
    M.i35.ch14
    M.i37.ch24
    M.i31.ch12
    M.i29.ch12
    M.i29.ch15
    K.i25.ch33
    M.i26.ch15
    M.i23.ch15
    M.i40.ch3
    M.i24.ch22
    M.i50.ch28
    M.i26.ch9
    M.N.i22.ch9
    M.i23.ch28
    K.i25.ch24
    M.i23.ch3
    M.i23.ch10
    M.i50.ch24
    M.i31.ch14
    M.i26.ch19
    K.i25.ch2
    M.i50.ch3
    M.i24.ch33
    K.i25.ch5
    M.i29.ch13
    K.i44.ch20
    M.i26.ch16
    M.i29.ch2
    M.N.i22.ch2
    M.i26.ch2
    M.i31.ch3
    K.i25.ch22
    K.i25.ch4
    M.i23.ch8
    M.i50.ch1
    M.i40.ch9
    M.i31.ch11
    i48.ch2
    K.i44.ch22
    M.N.i22.ch7
    M.i29.ch10
    M.i29.ch9
    M.i50.ch20
    M.i24.ch30
    M.i26.ch30
    K.i25.ch27
    M.i29.ch6
    M.i35.ch8
    M.i35.ch33
    M.i29.ch0
    M.i24.ch1
    K.i25.ch20
    M.i29.ch16
    K.i25.ch9
    K.i44.ch8
    M.i23.ch22
    M.i24.ch18
    M.i37.ch4
    M.i37.ch31
    M.i50.ch9
    M.i35.ch2
    M.i26.ch22
    M.i35.ch25
    K.i44.ch24
    M.i50.ch14
    M.i50.ch32
    K.i25.ch31
    M.i31.ch6
    M.i40.ch4
    M.i23.ch13
    M.i24.ch21
    M.i23.ch31
    M.i40.ch0
    M.i50.ch0
    M.i23.ch16
    M.i37.ch18
    M.i29.ch3
    M.i50.ch4
    M.i35.ch22
    M.i23.ch6
    K.i25.ch15
    M.i24.ch14
    M.i50.ch6
    M.i23.ch1
    M.i23.ch24
    M.i37.ch5
    M.i26.ch31
    M.i37.ch23
    M.i35.ch6
    K.i25.ch8
    M.i31.ch0
    M.i35.ch27
    K.i25.ch30
    M.i40.ch26
    M.N.i22.ch13
    K.i44.ch33
    M.i23.ch14
    M.i35.ch24
    M.i35.ch0
    M.i50.ch16
    M.i23.ch29
    M.i23.ch5
    M.i50.ch17
    M.i50.ch15
    M.i29.ch4
    K.i44.ch6
    M.i31.ch2
    M.i37.ch19
    M.N.i22.ch10
    M.i26.ch18
    M.i37.ch22
    M.i35.ch11
    K.i44.ch18
    M.i24.ch4
    M.i50.ch22
    M.i37.ch6
    M.i37.ch2
    K.i25.ch6
    M.i35.ch28
    M.i35.ch32
    M.i35.ch1
    M.i26.ch11
    M.i40.ch6
    M.i40.ch28
    M.i24.ch15
    M.i38.ch0
    M.i31.ch16
    M.i50.ch30
    K.i25.ch14
    M.i37.ch13
    K.i44.ch29
    M.i40.ch30
    M.i50.ch26
    M.i37.ch3
    M.i50.ch25
    M.i23.ch7
    M.i23.ch21
    M.i40.ch31
    M.i23.ch32
    M.i37.ch1
    M.i40.ch8
    M.i37.ch27
    M.i24.ch20
    M.i23.ch20
    M.i40.ch7
    M.i26.ch20
    M.i35.ch29
    M.i26.ch6
    M.i40.ch25
    M.i35.ch23
    K.i44.ch30
    M.i40.ch1
    K.i44.ch0
    M.i26.ch25
    K.i44.ch19
    M.i24.ch3
    M.i40.ch16
    M.i26.ch21
    K.i44.ch27
    M.N.i22.ch4
    M.i37.ch9
    K.i44.ch4
    M.i40.ch11
    M.i26.ch32
    M.i31.ch10
    K.i44.ch32
    M.i40.ch13
    M.i40.ch32
    M.i26.ch29
    M.i29.ch5
    K.i44.ch2
    M.i29.ch7
    M.i40.ch21
    M.i50.ch31
    K.i43.ch1
    M.i24.ch27
    M.i40.ch27
    M.i26.ch24
    M.N.i22.ch11
    K.i44.ch5
    M.i35.ch12
    K.i25.ch17
    M.i24.ch6
    M.i35.ch26
    M.N.i22.ch8
    M.i35.ch9
    M.i37.ch12
    M.i24.ch10
    K.i44.ch16
    M.i40.ch12
    K.i25.ch18
    M.i37.ch33
    M.i40.ch23
    K.i25.ch7
    M.i40.ch5
    M.i35.ch20
    M.i24.ch25
    M.i29.ch11
    M.i50.ch29
    M.i26.ch8
    M.i31.ch4
    M.i23.ch18
    M.i23.ch23
    M.i40.ch19
    M.i37.ch0
    K.i25.ch19
    K.i44.ch26
    M.i26.ch17
    M.i37.ch25
    M.i24.ch16
    M.i24.ch5
    M.i37.ch15
    M.i50.ch33
    M.i26.ch1
    M.i23.ch19
    M.i37.ch32
    K.i44.ch10
    M.i50.ch5
    K.i25.ch32
    M.i31.ch7
    M.i26.ch12
    K.i44.ch12
    i48.ch1
    M.i35.ch30
    M.i31.ch8
    M.i37.ch21
    K.i44.ch28
    M.i26.ch0
    M.i24.ch8
    M.i46.ch1
    K.i43.ch2
    K.i44.ch21
    M.i50.ch10
    M.i31.ch13
    M.i26.ch26
    i48.ch0
    K.i25.ch10
    M.i37.ch26
    M.i35.ch31
    M.i35.ch18
    M.i50.ch27
    K.i44.ch3
    M.i31.ch9
    M.i24.ch19
    M.i35.ch17
    M.i29.ch1
    M.i35.ch4
    M.N.i22.ch1
    M.i37.ch14
    M.i50.ch19
  }
}
module M {
deployment topology Top60 {
  instance K.i25
  instance M.i54
  instance M.i38
  instance i48
  instance M.i41
  instance M.i31
  instance i52
  instance K.i44
  instance K.i39
  import M.N.Top57
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc
  text event connections instance Fx.txtLog
  command connections instance Fx.cmdDisp
  connections G0 {
    i52.po1 -> i48.pi28
    M.i31.po26 -> M.i31.pi2[0]
    M.i31.po5 -> M.i38.pi32[1]
    K.i39.po3[0] -> i52.pi0[0]
    K.i39.po2 -> M.i54.x3i11
    K.i25.po3[0] -> M.i31.x1i1
    K.i44.po3 -> i48.x0i2
    M.i31.po22[0] -> M.i38.pi32[1]
    i52.po3[0] -> i48.pi28
    M.i38.po26 -> i52.pi4[1]
    K.i44.po1[0] -> M.i31.pi19
    i48.po3 -> M.i54.x3i22[0]
    M.i38.x0o26[0] -> M.i38.x0i33[4]
    M.i41.po3 -> M.i54.x3i18
    K.i44.po1[1] -> M.i54.x3i8[0]
    K.i44.po3 -> i48.x0i3
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      K.i43.ch1
      K.i25.ch7
      M.N.i22.ch6
      M.i54.ch28
      K.i44.ch23
      M.i54.ch25
      K.i25.ch22
      K.i44.ch20
    }
    packet Pk1 group 1 {
      M.i40.ch19
      M.i54.ch5
      M.N.i22.ch4
      M.i54.ch4
      M.i50.ch17
      M.i35.ch2
      M.i40.ch7
      M.i40.ch0
    }
    packet Pk2 id 4 group 3 {
      K.i25.ch14
      K.i25.ch24
      K.i44.ch29
      M.i35.ch8
      M.N.i22.ch5
      M.i40.ch21
      M.i35.ch4
      M.i38.ch1
    }
    packet Pk3 group 3 {
      M.i35.ch29
      M.i23.ch1
      M.i50.ch8
      M.i40.ch32
      M.i50.ch15
      M.i50.ch16
      M.i23.ch18
      M.i23.ch7
    }
    packet Pk4 id 8 group 3 {
      i48.ch1
      M.i31.ch15
      K.i44.ch18
      M.i31.ch13
      M.N.i22.ch2
      M.i35.ch28
      M.i40.ch25
      M.i54.ch11
    }
    packet Pk5 id 10 group 1 {
      M.i23.ch17
      M.i23.ch27
      M.i35.ch12
      M.i31.ch0
      M.i31.ch2
      M.N.i22.ch16
      M.i23.ch13
      M.i23.ch32
    }
    packet Pk6 group 2 {
      M.i40.ch24
      M.i23.ch20
      K.i25.ch21
      M.i40.ch12
      M.N.i22.ch11
      K.i25.ch11
      M.i54.ch17
      M.i54.ch19
      M.i54.ch17
    }
    packet Pk7 group 3 {
      M.i35.ch10
      M.i23.ch14
      K.i44.ch0
      K.i44.ch22
      K.i44.ch6
      K.i25.ch1
      M.i50.ch1
      K.i25.ch5
      K.i25.ch1
    }
    packet Pk8 group 1 {
      K.i44.ch33
      M.i23.ch6
      K.i44.ch11
      M.i31.ch6
      M.i40.ch9
      K.i25.ch30
      K.i44.ch21
      K.i25.ch28
      K.i25.ch28
    }
    packet Pk9 id 18 group 3 {
      M.i40.ch20
      M.i35.ch22
      i48.ch0
      M.i54.ch10
      M.i40.ch14
      K.i44.ch10
      K.i44.ch8
      K.i44.ch5
    }
    packet Pk10 id 20 group 2 {
      M.i50.ch30
      K.i44.ch1
      K.i44.ch9
      K.i25.ch3
      M.N.i22.ch8
      M.i40.ch26
      M.i23.ch0
      M.i38.ch2
    }
    packet Pk11 id 22 group 0 {
      M.i50.ch13
      K.i44.ch32
      M.i40.ch3
      M.i31.ch9
      M.i35.ch3
      M.i35.ch31
      M.i35.ch0
      M.i35.ch13
      M.i35.ch31
    }
    packet Pk12 group 3 {
      K.i43.ch2
      M.i54.ch15
      K.i25.ch12
      M.i23.ch22
      M.i54.ch21
      M.i31.ch3
      M.i40.ch11
      K.i25.ch13
    }
    packet Pk13 id 26 group 0 {
      M.i23.ch23
      M.i40.ch10
      M.i50.ch25
      M.i54.ch24
      M.i54.ch26
      K.i44.ch14
      K.i44.ch25
      M.i54.ch23
    }
    packet Pk14 group 3 {
      M.i35.ch33
      K.i25.ch10
      M.i54.ch12
      M.i40.ch17
      M.i50.ch18
      M.i23.ch19
      M.i35.ch7
      K.i44.ch19
    }
    packet Pk15 group 3 {
      M.i54.ch3
      K.i25.ch19
      M.i54.ch0
      M.i23.ch10
      M.i50.ch29
      K.i25.ch6
      M.i35.ch32
      M.i54.ch27
    }
    packet Pk16 group 0 {
      M.i54.ch8
      M.i54.ch13
      M.i50.ch12
      M.i50.ch7
      M.i23.ch26
      M.i40.ch15
      M.i50.ch20
    }
    packet Pk17 group 0 {
      M.N.i22.ch1
      M.i35.ch11
      M.i31.ch7
      K.i44.ch7
      M.i50.ch24
      M.i50.ch2
      M.i23.ch15
    }
    packet Pk18 id 36 group 1 {
      M.N.i22.ch10
      M.i23.ch2
      M.i23.ch16
      M.i35.ch14
      M.i31.ch11
      M.i50.ch33
      K.i44.ch27
    }
    packet Pk19 id 38 group 0 {
      M.i23.ch9
      M.i40.ch8
      M.i54.ch2
      M.i50.ch26
      M.i35.ch21
      M.i23.ch21
      M.i50.ch28
    }
    packet Pk20 id 40 group 1 {
      K.i25.ch29
      K.i25.ch2
      M.i54.ch16
      M.i35.ch19
      M.i40.ch1
      M.i35.ch9
      K.i44.ch4
      K.i44.ch4
    }
    packet Pk21 id 42 group 2 {
      M.i54.ch18
      M.i40.ch27
      M.i50.ch3
      M.i40.ch2
      M.i50.ch19
      M.i40.ch31
      K.i44.ch31
    }
    packet Pk22 group 0 {
      M.N.i22.ch0
      M.i35.ch17
      M.i23.ch30
      M.N.i22.ch9
      M.i50.ch27
      K.i44.ch3
      K.i44.ch28
    }
    packet Pk23 group 3 {
      M.N.i22.ch14
      M.i40.ch23
      M.i40.ch13
      M.i54.ch1
      M.i38.ch0
      M.i54.ch22
      M.i35.ch30
    }
    packet Pk24 group 2 {
      K.i44.ch15
      M.i50.ch10
      K.i44.ch2
      M.i40.ch5
      K.i44.ch13
      M.i23.ch3
      K.i25.ch25
    }
    packet Pk25 group 0 {
      K.i25.ch17
      K.i25.ch8
      K.i44.ch30
      M.i23.ch4
      M.i31.ch4
      K.i25.ch16
      M.i35.ch24
    }
    packet Pk26 group 3 {
      M.i31.ch5
      M.i23.ch24
      M.i31.ch12
      K.i43.ch0
      M.i23.ch33
      M.i54.ch20
      M.i50.ch21
    }
    packet Pk27 group 3 {
      M.i35.ch20
      M.i40.ch4
      M.i54.ch33
      i48.ch2
      M.i31.ch1
      M.i50.ch31
      K.i25.ch27
      M.i50.ch31
    }
    packet Pk28 id 56 group 3 {
      M.i54.ch6
      K.i25.ch20
      M.i31.ch14
      M.N.i22.ch13
      M.i35.ch27
      M.i50.ch23
      M.i50.ch32
    }
    packet Pk29 id 58 group 0 {
      M.i40.ch22
      K.i44.ch26
      M.i40.ch6
      M.i23.ch25
      K.i44.ch12
      K.i25.ch4
      K.i25.ch31
    }
    packet Pk30 group 3 {
      M.i23.ch12
      M.i23.ch28
      M.N.i22.ch7
      K.i44.ch24
      M.i35.ch18
      K.i25.ch32
      M.i35.ch25
    }
    packet Pk31 group 3 {
      M.i31.ch10
      M.i50.ch0
      M.N.i22.ch3
      M.i40.ch33
      M.i23.ch5
      M.i23.ch11
      M.i40.ch28
    }
    packet Pk32 id 64 group 3 {
      K.i25.ch15
      M.i50.ch11
      M.i54.ch30
      M.i23.ch29
      M.i35.ch15
      M.i50.ch4
      M.i23.ch31
    }
    packet Pk33 id 66 group 2 {
      M.i50.ch9
      K.i25.ch18
      K.i44.ch16
      M.i35.ch16
      M.i54.ch9
      M.i31.ch16
      M.N.i22.ch12
    }
  } omit {
    K.i25.ch33
    M.i50.ch5
    M.i35.ch6
    M.i23.ch8
    M.i40.ch30
    M.i40.ch29
    M.i54.ch14
    M.i54.ch31
    M.i35.ch5
    K.i25.ch26
    K.i25.ch0
    K.i25.ch9
    M.i54.ch7
    M.i35.ch26
    M.i40.ch18
    M.i50.ch6
    M.i54.ch29
    M.i35.ch23
    M.i40.ch16
    M.i50.ch14
    M.i54.ch32
    K.i44.ch17
    M.i31.ch8
    K.i25.ch23
    M.N.i22.ch15
    M.i35.ch1
    M.i50.ch22
  }
}
}
module M {
topology Top61 {
  instance i42
  instance i30
  instance M.i40
  instance i48
  instance K.i44
  instance M.N.i32
  instance M.i31
  instance M.i50
  instance M.i46
  instance K.i33
  instance M.i23
  instance M.i29
  instance M.i37
  instance K.i27
  instance i52
  instance K.i25
  instance K.i49
  instance K.i28
  import M.N.Top57
  instance BBi51
  instance M.i35
  instance M.N.i22
  instance K.i43
  instance M.i36
  instance M.i41
  instance M.i24
  instance M.i38
  instance M.i26
  instance M.i54
  instance i34
  instance M.i53
  instance M.i45
  instance M.N.i47
  instance K.i39
  instance M.i55
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { M.i46, K.i25, K.i27, M.i40, M.i31, i34, i48, M.i41, K.i43, K.i28, M.N.i47, K.i33, M.N.i32, M.i38, M.i45, M.i50, M.i54, K.i44, M.i23, M.i37, M.i26, BBi51, M.i36, M.N.i22, M.i29, M.i53, M.i35, i30, i52, K.i49, M.i24, K.i39, M.i55, i42 }
  param connections instance Fx.prmDb { M.i36, i30, K.i27, M.i29, BBi51, K.i25, K.i33, i52, K.i49, M.i37, M.i55, M.i26, i42, M.i50, K.i39, M.i23, M.i31, M.i54, M.i40, K.i28, M.i35, M.i46, M.N.i22, i48, K.i43, M.i24, M.i45, M.N.i47, i34, M.i38, M.i53, M.i41, M.N.i32, K.i44 }
  time connections instance Fx.timeSrc { i42, M.i45, M.i23, M.N.i22, M.N.i47, K.i33, i34 }
  command connections instance Fx.cmdDisp
  connections G0 {
    i48.po9 -> M.i37.x3i10
    M.N.i32.po6[0] -> M.i38.x0i22[0]
    K.i39.po2[0] -> M.i23.x3i0
    K.i49.x0o14[0] -> M.i29.pi4
    K.i43.x0o30 -> i48.pi22
    M.i41.po1[0] -> BBi51.x3i9
    i52.po2 -> M.i40.x4i1
    M.i53.po4[0] -> M.i31.x1i11[1]
    M.i46.x0o23 -> i48.x0i7[0]
    M.i41.po3 -> M.i37.x3i32[0]
    M.i38.po11[0] -> K.i43.pi25
    M.i31.x1o8 -> K.i49.pi33
    K.i44.po3[0] -> M.i45.pi28
    M.i23.x3o13 -> K.i43.x0i10[1]
    K.i27.po2 -> M.i36.pi32[0]
    M.N.i47.po5[0] -> i48.pi7
    i34.po2[0] -> M.N.i47.x3i0[2]
    i42.po3[0] -> M.i53.x3i0
    M.i23.po7[0] -> M.N.i32.x3i30
    M.i40.po7 -> M.i40.x4i1
    M.i41.po3[1] -> M.N.i22.x1i11
    K.i44.po0 -> M.i40.x3i18[1]
    K.i28.po1 -> M.i37.x3i18[1]
    M.i35.po0 -> M.i31.pi4[0]
    BBi51.po4 -> M.i55.x3i26
    M.i55.x3o16 -> M.i40.x3i11[0]
    i30.po3[0] -> M.i53.pi1[2]
    M.i45.x0o26 -> M.i31.pi24
    K.i25.po3 -> BBi51.x3i32
    M.i31.po5 -> M.i46.x0i7[0]
    K.i27.po3 -> M.i40.x4i1
    M.i40.po3[0] -> M.i45.x0i5
    M.N.i47.x3o1 -> M.i54.x3i20
    M.i29.x1o8[0] -> M.i45.x0i29
  }
  connections G1 {
    i30.po3[1] -> M.i53.x3i20[0]
    M.i54.po4 -> M.i46.x0i10
    M.i29.x1o8 -> M.i36.pi4
    M.i37.po3 -> M.i36.pi27
    K.i49.po2 -> M.N.i22.pi20
    M.i37.po5[0] -> K.i49.x0i13
  }
  connections G2 {
    M.i31.po21 -> M.i36.pi19[1]
    BBi51.x4o6 -> BBi51.x4i1
    M.N.i47.x3o15[0] -> M.i45.x0i13[5]
    M.i35.po3 -> M.i54.x3i0
    K.i33.po0 -> M.N.i32.x3i5[0]
    K.i25.po0 -> M.i46.pi22[1]
    M.i54.x3o31[0] -> M.i23.pi8
  }
  connections G3 {
    M.i50.po1[0] -> M.N.i47.x3i19
    M.i46.x0o20 -> M.N.i32.x3i9
    M.i54.x4o3[0] -> K.i49.x0i22
    K.i39.po2 -> M.i53.x3i9[4]
    i52.po1[0] -> M.i45.x0i31
    M.i29.po33[0] -> M.i37.x3i17
    M.N.i22.po21[0] -> M.i55.x3i18
    K.i44.po1[0] -> M.i40.x3i17[1]
    M.i23.x4o5 -> M.i31.pi20
    i34.po3[0] -> M.N.i47.x3i7[0]
    i34.po3 -> M.i38.x0i22
    i30.po2 -> K.i43.pi14
    M.i50.po3[0] -> M.i36.pi8
    M.i26.po1[0] -> M.N.i47.x3i8
    i52.po3 -> M.i31.pi20[0]
    M.i26.po3[0] -> M.i46.pi25[0]
    K.i43.po2[0] -> M.i54.x3i2
    M.i45.po11 -> M.i38.pi0[0]
    M.i55.x3o25 -> M.i37.pi1[1]
    M.i50.po1 -> K.i43.pi27[0]
    i42.po2 -> K.i49.pi27
    M.i23.po6 -> M.i40.x4i7[1]
    K.i39.po3 -> K.i49.pi22[1]
    i52.po2 -> M.i37.x4i7[1]
    M.i54.po7 -> M.i53.pi0[0]
    i42.po3[1] -> M.i40.x3i26
    M.i55.x4o3 -> M.i29.pi14
    M.i45.po9[0] -> M.i55.x3i30[0]
    M.i54.x4o5 -> M.i54.x3i29
    M.i36.po16 -> K.i49.x0i7
    K.i39.po2[2] -> M.i38.pi18[0]
    K.i27.po2 -> K.i43.x0i7
    M.i38.po9 -> i48.pi22
  }
  connections G4 {
    K.i39.po1[0] -> M.N.i32.x3i30
    K.i27.po1 -> M.i38.pi5
    K.i33.po3 -> BBi51.x3i7
    M.i46.po24 -> K.i49.x0i10
    M.i50.po3 -> K.i43.x0i22[0]
  }
  connections G5 {
    M.i54.x4o6 -> M.i40.x3i24
    K.i33.po3 -> M.i40.x3i2
    BBi51.x3o31 -> M.i37.x3i29[1]
  }
}
}
