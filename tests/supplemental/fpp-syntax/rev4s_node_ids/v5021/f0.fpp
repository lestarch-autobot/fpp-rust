module M {
struct S1 { f4: I64, f14: F32, f21: [2] U8, f9: F32, f13: I32, f10: string, f17: I16, f22: F64, f30: I8, f29: U8, f24: U32, f5: I32, f16: U16, f15: I32, f33: F32, f27: U32, f2: I8, f23: F32, f8: [3] U16, f19: [2] U8, f28: F32, f20: I32, f1: [1] string size 29, f26: U16, f3: U16, f6: I16, f32: F32, f31: [3] U16, f11: F64, f25: I32, f7: [3] I8, f18: F32, f12: U32, f0: F32 }
}
module K {
type T2 = M.S1
}
enum AaE3 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
module M {
constant c4 = { m0 = "s", m3 = 2.5, m1 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m4 = 1, m2 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 } }
}
module K {
array A5 = [6] U16
}
module M {
module N {
dictionary struct S6 { f3: U8, f4: I16, f14: K.T2, f12: I32, f0: K.T2, f10: [2] K.A5, f7: I32, f11: I32, f9: M.S1, f13: K.T2, f16: K.T2, f1: [3] I32, f15: U8, f2: I64, f6: U8, f8: F32, f5: K.T2 }
}
}
module M {
dictionary struct AaS7 { f1: I8, f2: AaE3, f4: AaE3, f0: M.N.S6, f3: U16 }
}
module M {
dictionary constant c8 = 3
}
module M {
dictionary array A9 = [M.c8 + 1] K.A5
}
dictionary type T10 = U16
module M {
constant c11 = [0, 1, 2, 3]
}
module M {
module N {
dictionary constant c12 = 8
}
}
module M {
struct BBS13 { f4: T10, f2: I16, f5: M.S1, f6: [2] U64, f0: I32, f1: I32, f3: U32 }
}
module M {
dictionary struct S14 { f0: [2] U64 }
}
module M {
module N {
dictionary type T15 = K.T2
}
}
module M {
module N {
array A16 = [2] M.N.S6
}
}
module K {
struct S17 { f5: U32, f4: string, f0: U32, f11: U32, f7: F32, f8: I64, f1: U8, f6: I16, f3: M.N.A16, f9: [3] U8, f10: U32, f2: F64 }
}
module M {
type AaT18 = I16
}
module K {
constant c19 = AaE3.K11
}
module M {
module N {
struct S20 { f0: [3] F32, f1: M.BBS13 }
}
}
module M {
module N {
dictionary array BBA21 = [M.c8 * 2] M.N.T15
}
}
module M {
module N {
constant c22 = 8
}
}
module K {
port P23(ref a0: K.A5, a1: U64)
}
module M {
port P24(ref a0: M.AaT18)
}
module K {
port AaP25(ref a0: M.AaS7, a1: U32)
}
module M {
state machine SM26 {
  action a0
  guard g0
  guard g1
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
  initial enter C0
  choice C0 { if g1 enter C1 else enter S28 }
  choice C1 { if g1 do { a0, a0 } enter C2 else enter S6 }
  choice C2 { if g1 do { a0 } enter C3 else enter S14 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g1 do { a0, a0 } enter S0 else enter S20 }
  state S0 { on s6 enter S1
    on s21 enter S9
    on s30 if g0 enter S4
    on s9 if g0 do { a0 } enter S22
    initial enter Sub0
    state Sub0 }
  state S1 { on s21 enter S2
    on s6 enter S23
    on s29 enter C3 }
  state S2 { on s23 enter S3
    on s6 enter C1
    on s21 enter S32
    on s16 enter C2
    on s20 do { a0 } }
  state S3 { on s0 do { a0, a0 } enter S4 }
  state S4 { on s26 enter S5
    on s25 do { a0 }
    on s19 enter C1
    on s0 do { a0 }
    on s14 enter S33 }
  state S5 { on s6 enter S6
    on s31 enter C3 }
  state S6 { on s28 enter S7 }
  state S7 { on s17 do { a0 } enter S8
    on s2 enter S20
    initial enter Sub7
    state Sub7 }
  state S8 { on s1 enter S9
    on s4 enter C0
    on s10 enter S12
    on s33 if g1 do { a0 } enter C3 }
  state S9 { on s22 enter S10
    on s3 if g0 do { a0 } enter S26
    on s15 if g1 do { a0 } enter S29
    on s9 do { a0 } enter S12
    on s30 enter S33
    on s8 do { a0 } }
  state S10 { on s26 enter S11 }
  state S11 { on s25 do { a0, a0 } enter S12
    on s23 do { a0 }
    on s11 do { a0 }
    on s7 if g1 enter C2
    initial enter Sub11
    state Sub11 }
  state S12 { on s20 enter S13
    on s28 enter S31
    on s15 do { a0 }
    on s19 enter C3
    on s3 if g0 enter S33 }
  state S13 { on s30 enter S14
    on s15 enter C1
    on s28 if g1 do { a0, a0 } enter C0
    on s14 do { a0, a0 } enter S25 }
  state S14 { on s26 do { a0 } enter S15
    on s17 do { a0, a0 } enter S31
    on s0 do { a0, a0 } enter C3
    on s30 enter S13
    on s7 enter C3 }
  state S15 { on s22 enter S16
    on s1 enter S15
    on s2 enter C4
    on s29 enter C4 }
  state S16 { on s27 enter S17
    on s7 do { a0, a0 } enter C0
    initial enter Sub16
    state Sub16 }
  state S17 { on s25 enter S18
    on s22 do { a0, a0 } enter C1
    on s28 if g1 enter C0
    on s5 enter S29
    on s17 do { a0, a0 } enter S18
    on s1 if g1 do { a0 } enter S23 }
  state S18 { on s12 enter S19
    on s15 enter C1
    on s21 do { a0 } enter S4
    on s27 enter S22
    on s16 enter S22 }
  state S19 { on s3 enter S20 }
  state S20 { on s16 enter S21
    on s30 if g0 enter S16
    on s28 enter S31 }
  state S21 { on s17 do { a0, a0 } enter S22
    on s1 do { a0 }
    on s25 do { a0 } enter S22
    on s0 if g1 enter S23
    initial enter Sub21
    state Sub21 }
  state S22 { on s33 enter S23
    on s3 enter C2
    on s7 enter S4
    on s0 enter C4
    on s23 enter C4 }
  state S23 { on s32 enter S24
    on s21 enter S20
    on s0 enter C3 }
  state S24 { on s1 enter S25
    on s3 enter C2
    on s19 do { a0, a0 } enter S32
    on s15 if g1 enter C3 }
  state S25 { on s7 enter S26
    on s23 do { a0 } }
  state S26 { on s0 do { a0 } enter S27
    initial enter Sub26
    state Sub26 }
  state S27 { on s5 do { a0, a0 } enter S28
    on s9 enter C0 }
  state S28 { on s9 enter S29 }
  state S29 { on s24 enter S30
    on s7 if g0 enter C1
    on s12 if g0 do { a0, a0 } enter S26
    on s6 enter S23
    on s31 do { a0 }
    on s17 do { a0 } }
  state S30 { on s7 enter S31
    on s20 do { a0 }
    on s21 if g0 enter S13
    initial enter Sub30
    state Sub30 }
  state S31 { on s5 enter S32
    on s32 do { a0 } enter S8
    on s11 if g0 enter S0
    on s30 enter S2 }
  state S32 { on s20 enter S33
    initial enter Sub32
    state Sub32 }
  state S33 { on s18 enter C0 }
}
}
module M {
interface If27 {
  sync input port x0i0: [6] M.P24
  sync input port x0i1: [6] M.P24
  sync input port x0i2: [6] M.P24
  output port x0o3: [3] K.P23
  sync input port x0i4: K.AaP25
  sync input port x0i5: [2] K.P23
  output port x0o6: [2] M.P24
  sync input port x0i7: [6] M.P24
  output port x0o8: [3] K.P23
  sync input port x0i9: M.P24
  sync input port x0i10: K.P23
  output port x0o11: [2] K.AaP25
  output port x0o12: K.AaP25
  output port x0o13: [1] M.P24
  output port x0o14: K.P23
  sync input port x0i15: M.P24
  sync input port x0i16: [3] K.AaP25
  sync input port x0i17: K.P23
  output port x0o18: [6] K.AaP25
  output port x0o19: K.AaP25
  sync input port x0i20: [2] M.P24
  sync input port x0i21: [6] K.AaP25
  sync input port x0i22: [2] K.AaP25
  output port x0o23: [2] K.AaP25
  guarded input port x0i24: [6] K.P23
  guarded input port x0i25: M.P24
  output port x0o26: K.AaP25
  guarded input port x0i27: [3] K.AaP25
  output port x0o28: [3] K.P23
  sync input port x0i29: K.P23
  guarded input port x0i30: [3] M.P24
  sync input port x0i31: M.P24
  guarded input port x0i32: [1] K.P23
  sync input port x0i33: K.AaP25
}
}
module M {
module N {
interface If28 {
  sync input port x1i0: [6] K.P23
}
}
}
module M {
queued component C29 {
  telemetry port tlmOut
  product get port productGetOut
  product send port productSendOut
  command reg port cmdRegOut
  product request port productRequestOut
  sync product recv port productRecvIn
  command recv port cmdIn
  event port eventOut
  text event port textEventOut
  param get port prmGetOut
  param set port prmSetOut
  time get port timeGetOut
  command resp port cmdResponseOut
  state machine instance smi3: M.SM26
  guarded command cmd5(a0: AaE3, a1: K.S17)
  telemetry ch12: U32
  async command cmd17(a0: AaE3, a1: I64)
  product container cont8
  async command cmd18(a0: M.N.A16)
  guarded command cmd4(a0: M.N.T15)
  state machine instance smi2: M.SM26
  async command cmd33()
  param prm27: U64 default 1
  product container cont14
  product record rec0: M.BBS13
  param prm23: F32 default 1
  telemetry ch6: I32 update on change
  telemetry ch29: M.A9
  state machine instance smi4: M.SM26
  product container cont7
  event ev5(a0: M.N.A16, a1: U32) severity activity high format "e {} {}"
  telemetry ch17: U64 update on change
  product container cont17
  async command cmd6(a0: M.BBS13)
  import M.If27
  product container cont2
  async command cmd1(a0: F32)
  import M.N.If28
  sync command cmd20()
  product container cont22
  param prm6: U64 default 1
  product container cont18
  async command cmd13(a0: U8, a1: M.N.S6)
  async command cmd32(a0: M.N.BBA21)
  telemetry ch13: U64
  product container cont28
  async command cmd16(a0: T10)
  param prm1: I8 default 1
  async command cmd8()
  product container cont1
  telemetry ch2: F64 update on change
  sync command cmd29(a0: M.N.S20)
  product container cont0
  product container cont25
  param prm17: F32 default 1
  telemetry ch19: M.AaT18
  product container cont13
  guarded command cmd11(a0: T10, a1: I16)
  guarded command cmd21(a0: U32)
  telemetry ch27: U32
  param prm32: I16 default 1
  product container cont3
  async command cmd26(a0: M.N.S6)
  event ev1() severity warning low format "e"
  sync command cmd0(a0: I64, a1: M.BBS13)
  param prm0: U16 default 1
  guarded command cmd28()
  param prm18: U64 default 1
  param prm15: U64 default 1
  product container cont16
  output port po0: K.AaP25
  product container cont10
  telemetry ch20: I64
  product container cont20
  product container cont5
  async command cmd10(a0: M.N.S20, a1: K.A5)
  param prm28: F64 default 1
  product record rec2: U8 array
  product container cont11
  telemetry ch25: U64 update on change
  telemetry ch21: U8
  guarded command cmd22(a0: M.N.A16, a1: T10)
  param prm25: U8 default 1
  param prm24: F64 default 1
  telemetry ch8: U32 update on change
  param prm19: I16 default 1
  event ev2(a0: M.S1) severity activity high format "e {}"
  param prm14: F32 default 1
  sync command cmd27(a0: M.A9)
  telemetry ch32: U16 update on change
  product container cont12
  telemetry ch24: F64
  product container cont30
  product container cont26
  product container cont9
  param prm5: U32 default 1
  state machine instance smi1: M.SM26
  async command cmd15(a0: K.S17, a1: I32)
  telemetry ch26: K.T2 update on change
  async command cmd7()
  telemetry ch0: I32
  param prm30: I16 default 1
  product container cont15
  telemetry ch3: I8 update on change
  param prm9: I16 default 1
  param prm26: U64 default 1
  product container cont33
  output port po3: M.P24
  telemetry ch5: M.N.BBA21
  param prm20: F64 default 1
  telemetry ch10: I8
  telemetry ch1: I8
  param prm33: U8 default 1
  param prm2: U32 default 1
  telemetry ch14: U8
  async command cmd30(a0: M.AaS7, a1: M.BBS13)
  telemetry ch31: M.N.S6
  param prm4: I16 default 1
  product container cont4
  sync command cmd12(a0: M.BBS13, a1: U64)
  telemetry ch28: F64 update on change
  async command cmd23()
  telemetry ch9: I32
  guarded command cmd31(a0: I64)
  event ev6() severity activity high format "e"
  event ev0(a0: bool) severity diagnostic format "e {}"
  event ev3(a0: U64, a1: M.N.A16) severity activity high format "e {} {}"
  async input port pi2: M.P24
  param prm12: F64 default 1
  state machine instance smi0: M.SM26
  param prm8: F32 default 1
  product container cont6
  param prm3: F64 default 1
  product container cont21
  output port po1: [2] K.AaP25
  telemetry ch7: M.AaT18
  telemetry ch33: M.N.A16
  guarded command cmd14(a0: M.N.S20, a1: I8)
  param prm7: U32 default 1
  sync command cmd24()
  param prm16: I32 default 1
  product container cont19
  product container cont24
  param prm11: I8 default 1
  telemetry ch18: F32
  async command cmd9(a0: K.S17, a1: M.N.BBA21)
  telemetry ch22: T10
  product container cont27
  param prm29: I32 default 1
  telemetry ch15: U64
  param prm22: F32 default 1
  event ev4(a0: M.N.A16) severity diagnostic format "e {}"
  product container cont31
  product record rec1: F64 array
  telemetry ch16: M.S1
  param prm31: I32 default 1
  param prm13: U8 default 1
  param prm21: U32 default 1
  telemetry ch23: T10
  telemetry ch11: F64 update on change
  product container cont23
  telemetry ch4: M.AaS7 update on change
  param prm10: F32 default 1
  async command cmd19(a0: K.S17)
  guarded command cmd25(a0: M.N.A16)
  guarded command cmd3(a0: F64)
  product container cont32
  product container cont29
  guarded command cmd2(a0: M.N.S20, a1: AaE3)
  telemetry ch30: I32
}
}
module M {
passive component C30 {
  command reg port cmdRegOut
  sync product recv port productRecvIn
  product get port productGetOut
  event port eventOut
  param set port prmSetOut
  command resp port cmdResponseOut
  time get port timeGetOut
  product request port productRequestOut
  product send port productSendOut
  text event port textEventOut
  telemetry port tlmOut
  command recv port cmdIn
  param get port prmGetOut
  output port po0: [2] K.P23
  output port po1: [3] K.AaP25
  output port po2: K.P23
  output port po3: M.P24
  output port po4: [6] M.P24
  sync input port pi5: M.P24
  output port po6: K.P23
  sync input port pi7: [2] M.P24
  guarded input port pi8: [3] K.AaP25
  sync input port pi9: [2] K.AaP25
  output port po10: [6] K.AaP25
  output port po11: [2] K.AaP25
  sync input port pi12: [3] K.P23
  output port po13: M.P24
  output port po14: [1] K.P23
  guarded input port pi15: [2] M.P24
  output port po16: [6] K.AaP25
  sync input port pi17: [2] K.P23
  output port po18: [3] K.P23
  output port po19: [3] K.P23
  output port po20: K.AaP25
  sync input port pi21: [6] K.AaP25
  guarded input port pi22: K.AaP25
  output port po23: K.AaP25
  guarded input port pi24: [6] K.P23
  guarded input port pi25: [2] M.P24
  guarded input port pi26: [3] K.AaP25
  sync input port pi27: K.P23
  output port po28: [2] K.AaP25
  guarded input port pi29: M.P24
  guarded input port pi30: [6] K.AaP25
  guarded input port pi31: K.P23
  output port po32: [3] M.P24
  guarded input port pi33: K.P23
  telemetry ch0: F64 id 0x0 update on change
  telemetry ch1: U32 id 0x3 update on change
  telemetry ch2: U8 id 0x6
  telemetry ch3: M.N.S6 id 0x9
  telemetry ch4: U64 update on change
  telemetry ch5: K.T2 id 0xF
  telemetry ch6: K.A5 id 0x12 update on change
  telemetry ch7: M.S14
  telemetry ch8: K.S17 id 0x18
  telemetry ch9: T10 id 0x1B
  telemetry ch10: U32 id 0x1E
  telemetry ch11: I16 id 0x21
  telemetry ch12: K.S17
  telemetry ch13: I8 id 0x27 update on change
  telemetry ch14: I32 id 0x2A
  telemetry ch15: I16
  telemetry ch16: U32
  telemetry ch17: I32 id 0x33 update on change
  telemetry ch18: U8 update on change
  telemetry ch19: F64 update on change
  telemetry ch20: I32 update on change
  telemetry ch21: M.BBS13 id 0x3F update on change
  telemetry ch22: M.S14 update on change
  telemetry ch23: string size 21 id 0x45
  telemetry ch24: F64 id 0x48
  telemetry ch25: M.N.T15
  telemetry ch26: I8 id 0x4E
  telemetry ch27: U64 update on change
  telemetry ch28: M.S1 id 0x54
  telemetry ch29: I8 id 0x57 update on change
  telemetry ch30: M.N.T15
  telemetry ch31: I16 id 0x5D update on change
  telemetry ch32: M.S14 update on change
  event ev0() severity activity high id 0x0 format "e"
  event ev1() severity diagnostic format "e"
  event ev2(a0: I32) severity diagnostic id 0x6 format "e {}"
  event ev3(a0: M.AaS7) severity diagnostic format "e {}"
  event ev4(a0: F64, a1: U16) severity warning low format "e {} {}"
  event ev5(a0: M.N.S6) severity activity high format "e {}"
  event ev6() severity activity high format "e"
  event ev7(a0: AaE3, a1: K.S17) severity warning low format "e {} {}"
  event ev8(a0: M.N.S20) severity warning low id 0x18 format "e {}"
  event ev9(a0: K.S17, a1: M.AaS7) severity activity high format "e {} {}"
  event ev10(a0: I32, a1: M.S14) severity warning low format "e {} {}"
  event ev11(a0: U32, a1: K.A5) severity diagnostic id 0x21 format "e {} {}"
  event ev12(a0: T10) severity diagnostic id 0x24 format "e {}"
  event ev13() severity diagnostic format "e"
  event ev14() severity diagnostic id 0x2A format "e"
  event ev15(a0: K.T2) severity diagnostic id 0x2D format "e {}"
  event ev16(a0: M.AaS7) severity activity high id 0x30 format "e {}"
  event ev17(a0: bool, a1: M.BBS13) severity warning low id 0x33 format "e {} {}"
  event ev18(a0: I16, a1: M.N.T15) severity diagnostic format "e {} {}"
  event ev19(a0: M.AaS7, a1: M.BBS13) severity diagnostic format "e {} {}"
  event ev20(a0: F64) severity activity high id 0x3C format "e {}"
  event ev21(a0: M.AaS7, a1: M.S1) severity warning low id 0x3F format "e {} {}"
  event ev22(a0: string, a1: I16) severity diagnostic format "e {} {}"
  event ev23() severity activity high id 0x45 format "e"
  event ev24(a0: M.N.S6, a1: K.T2) severity warning low id 0x48 format "e {} {}"
  event ev25() severity warning low format "e"
  event ev26(a0: bool) severity warning low id 0x4E format "e {}"
  event ev27(a0: M.S1, a1: K.S17) severity diagnostic id 0x51 format "e {} {}"
  event ev28() severity warning low format "e"
  event ev29(a0: M.AaT18) severity activity high format "e {}"
  event ev30() severity diagnostic format "e"
  event ev31() severity warning low id 0x5D format "e"
  event ev32(a0: M.S1) severity diagnostic format "e {}"
  event ev33() severity warning low format "e"
  guarded command cmd0(a0: I16)
  sync command cmd1()
  guarded command cmd2(a0: I16)
  guarded command cmd3(a0: U32, a1: M.AaT18)
  guarded command cmd4()
  sync command cmd5(a0: K.T2)
  guarded command cmd6()
  sync command cmd7(a0: M.AaT18)
  guarded command cmd8(a0: I64)
  guarded command cmd9(a0: I32)
  guarded command cmd10(a0: U32, a1: M.A9)
  sync command cmd11()
  param prm0: I8 default 1 id 0x0
  param prm1: U64 default 1
  product record rec0: M.AaT18 array
  product record rec1: I32
  product record rec2: bool
  product record rec3: K.A5
  product record rec4: M.AaS7 array id 0xC
  product record rec5: U32
  product record rec6: U32
  product record rec7: M.AaS7
  product record rec8: I8 array
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7
  product container cont8 id 0x18
}
}
module M {
module N {
instance BBi31: M.C29 base id 0x10000 queue size 10
}
}
module M {
module N {
instance i32: M.C30 base id 0x20000
}
}
module M {
instance i33: M.C29 base id 0x30000 queue size 10
}
module M {
instance Aai34: M.C30 base id 0x40000
}
module M {
module N {
instance i35: M.C30 base id 0x50000
}
}
topology Top36 {
  instance M.i33
  instance M.N.i32
  instance M.N.i35
  instance M.Aai34
  instance M.N.BBi31
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { M.Aai34, M.N.BBi31, M.N.i35 }
}
module M {
deployment topology Top37 {
  instance M.N.i32
  instance M.N.i35
  instance M.Aai34
  instance M.N.BBi31
  instance M.i33
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    M.N.i35.po1 -> M.i33.x0i16
    M.N.i35.po19[0] -> M.N.i32.pi33
    M.i33.x0o6 -> M.i33.x0i0
    M.N.i35.po28 -> M.N.BBi31.x0i22
    M.N.i35.po18 -> M.N.BBi31.x1i0
    M.i33.x0o6[1] -> M.N.BBi31.x0i20
    M.N.i32.po16[0] -> M.N.i32.pi9
    M.N.i35.po18 -> M.i33.x0i32
    M.i33.x0o14 -> M.i33.x0i24
    M.N.i35.po11 -> M.N.BBi31.x0i16[1]
    M.Aai34.po18 -> M.Aai34.pi33[0]
    M.N.i32.po32 -> M.Aai34.pi5
    M.Aai34.po20 -> M.N.i32.pi8[2]
    M.N.BBi31.x0o26 -> M.i33.x0i27
    M.N.i32.po19 -> M.N.BBi31.x0i17[0]
    M.N.i35.po23 -> M.i33.x0i21[2]
    M.N.i32.po16[1] -> M.Aai34.pi22
    M.N.BBi31.po0 -> M.N.i32.pi22
    M.Aai34.po0 -> M.N.BBi31.x0i17[0]
    M.N.i32.po13[0] -> M.Aai34.pi15[1]
    M.N.BBi31.x0o28 -> M.N.i35.pi17
    M.Aai34.po10 -> M.N.i35.pi30[4]
    M.N.BBi31.po1 -> M.N.i32.pi22
    M.N.BBi31.x0o18[0] -> M.N.i32.pi22[0]
    M.N.BBi31.x0o23[0] -> M.N.i32.pi9[0]
    M.Aai34.po28 -> M.Aai34.pi26[2]
    M.Aai34.po18[1] -> M.Aai34.pi24
    M.N.BBi31.x0o13 -> M.i33.x0i20
    M.Aai34.po28[1] -> M.N.i35.pi22[0]
    M.N.i32.po14[0] -> M.Aai34.pi31
  }
  connections G1 {
    M.Aai34.po13[0] -> M.i33.x0i9[0]
    M.Aai34.po14[0] -> M.i33.x1i0
    M.i33.x0o28 -> M.i33.x0i32[0]
    M.N.BBi31.x0o18[1] -> M.N.i35.pi26[2]
    M.N.BBi31.x0o14[0] -> M.N.i32.pi27
    M.N.BBi31.x0o11[0] -> M.N.i32.pi8
    M.N.BBi31.po3 -> M.i33.x0i20
    M.N.i35.po0 -> M.Aai34.pi12
    M.Aai34.po1 -> M.Aai34.pi9[1]
    M.i33.x0o19 -> M.i33.x0i21
    M.N.i35.po11[1] -> M.Aai34.pi26
    M.N.BBi31.x0o28 -> M.N.i32.pi17[0]
    M.N.i35.po4 -> M.N.i35.pi15
    M.i33.x0o26 -> M.i33.x0i21[1]
    M.Aai34.po32[0] -> M.N.i35.pi15[0]
    M.N.BBi31.x0o28 -> M.N.i35.pi24[5]
  }
  connections G2 {
    M.i33.x0o13[0] -> M.N.BBi31.pi2[0]
    M.N.BBi31.x0o6 -> M.i33.x0i31[0]
    M.Aai34.po3[0] -> M.N.BBi31.x0i0[1]
    M.N.i32.po2 -> M.N.BBi31.x0i10
  }
  connections G3 {
    M.i33.x0o18[0] -> M.N.BBi31.x0i22
    M.Aai34.po1[1] -> M.i33.x0i22[1]
    M.N.i32.po1 -> M.N.i32.pi22[0]
    M.N.BBi31.x0o3 -> M.N.i32.pi12[2]
    M.i33.x0o11 -> M.Aai34.pi9[0]
    M.N.BBi31.x0o6 -> M.N.BBi31.x0i30
    M.i33.x0o8 -> M.N.i32.pi12
    M.Aai34.po16 -> M.N.i35.pi30[1]
    M.N.i32.po18 -> M.i33.x0i10[0]
    M.i33.x0o28 -> M.N.i32.pi27[0]
    M.N.i32.po20[0] -> M.N.BBi31.x0i27[0]
    M.Aai34.po10 -> M.N.i32.pi30
    M.N.i35.po32 -> M.i33.x0i7[4]
    M.N.i32.po16[2] -> M.Aai34.pi22
    M.Aai34.po0 -> M.Aai34.pi24[2]
    M.i33.x0o8 -> M.Aai34.pi33[0]
    M.N.BBi31.x0o19[0] -> M.Aai34.pi21
    M.N.i35.po13 -> M.N.i32.pi5
    M.Aai34.po1 -> M.N.i32.pi22[0]
    M.N.BBi31.x0o23 -> M.N.i32.pi30
    M.N.i32.po0 -> M.Aai34.pi17[0]
    M.i33.x0o23 -> M.N.BBi31.x0i21[4]
    M.N.i32.po3 -> M.N.i32.pi29
  }
  connections G4 {
    M.N.i32.po23 -> M.N.BBi31.x0i33
    M.N.BBi31.x0o12 -> M.N.i35.pi21
    M.N.i35.po14 -> M.N.i35.pi24
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i33.ch22
      M.N.BBi31.ch12
      M.i33.ch19
      M.i33.ch10
    }
    packet Pk1 id 2 group 0 {
      M.Aai34.ch6
      M.i33.ch31
      M.Aai34.ch2
      M.N.i35.ch1
    }
    packet Pk2 group 1 {
      M.N.i35.ch32
      M.i33.ch0
      M.N.BBi31.ch28
      M.N.i32.ch0
    }
    packet Pk3 id 6 group 2 {
      M.N.i32.ch25
      M.Aai34.ch25
      M.i33.ch32
      M.N.BBi31.ch32
    }
    packet Pk4 id 8 group 2 {
      M.i33.ch20
      M.N.i32.ch21
      M.i33.ch21
      M.N.i35.ch16
    }
    packet Pk5 group 3 {
      M.N.BBi31.ch10
      M.N.i32.ch30
      M.Aai34.ch0
      M.N.BBi31.ch18
    }
    packet Pk6 group 1 {
      M.N.i35.ch30
      M.N.BBi31.ch15
      M.N.BBi31.ch13
      M.Aai34.ch30
    }
    packet Pk7 group 2 {
      M.Aai34.ch23
      M.N.i32.ch28
      M.i33.ch28
      M.N.i32.ch12
    }
    packet Pk8 id 16 group 0 {
      M.Aai34.ch21
      M.N.i32.ch16
      M.i33.ch24
      M.N.i32.ch13
    }
    packet Pk9 id 18 group 3 {
      M.i33.ch6
      M.Aai34.ch29
      M.N.BBi31.ch3
      M.N.BBi31.ch20
    }
    packet Pk10 group 0 {
      M.N.i32.ch32
      M.i33.ch2
      M.N.i35.ch22
      M.Aai34.ch19
    }
    packet Pk11 id 22 group 2 {
      M.N.i35.ch13
      M.N.i32.ch15
      M.N.i35.ch19
      M.N.i35.ch31
    }
    packet Pk12 group 1 {
      M.Aai34.ch5
      M.N.BBi31.ch6
      M.N.i32.ch8
      M.Aai34.ch18
    }
    packet Pk13 group 3 {
      M.N.i35.ch9
      M.i33.ch25
      M.N.i35.ch24
      M.N.i32.ch22
    }
    packet Pk14 group 3 {
      M.i33.ch15
      M.Aai34.ch9
      M.N.i35.ch0
      M.Aai34.ch8
    }
    packet Pk15 id 30 group 2 {
      M.N.BBi31.ch33
      M.Aai34.ch17
      M.N.BBi31.ch9
      M.N.i32.ch10
    }
    packet Pk16 id 32 group 2 {
      M.N.BBi31.ch21
      M.N.i32.ch23
      M.i33.ch26
      M.i33.ch5
    }
    packet Pk17 group 1 {
      M.Aai34.ch31
      M.Aai34.ch4
      M.N.i35.ch15
      M.Aai34.ch27
    }
    packet Pk18 group 0 {
      M.Aai34.ch32
      M.N.i35.ch6
      M.N.BBi31.ch26
      M.N.i35.ch23
    }
    packet Pk19 id 38 group 3 {
      M.N.i32.ch26
      M.N.i35.ch20
      M.N.i32.ch18
      M.N.BBi31.ch30
    }
    packet Pk20 id 40 group 1 {
      M.N.i32.ch19
      M.Aai34.ch24
      M.N.i35.ch11
      M.N.i32.ch2
    }
    packet Pk21 group 1 {
      M.N.BBi31.ch17
      M.i33.ch33
      M.N.i32.ch17
      M.i33.ch13
    }
    packet Pk22 id 44 group 3 {
      M.N.i32.ch6
      M.N.i35.ch28
      M.i33.ch3
      M.N.i35.ch10
      M.i33.ch3
    }
    packet Pk23 group 2 {
      M.N.BBi31.ch5
      M.N.i35.ch21
      M.N.i35.ch5
      M.Aai34.ch12
      M.N.i35.ch5
    }
    packet Pk24 id 48 group 2 {
      M.N.i35.ch26
      M.N.i32.ch31
      M.N.i32.ch11
      M.Aai34.ch16
    }
    packet Pk25 id 50 group 3 {
      M.Aai34.ch10
      M.N.BBi31.ch16
      M.N.i32.ch7
      M.N.BBi31.ch7
      M.Aai34.ch10
    }
    packet Pk26 group 2 {
      M.Aai34.ch22
      M.Aai34.ch26
      M.i33.ch27
      M.N.BBi31.ch27
    }
    packet Pk27 id 54 group 0 {
      M.N.i35.ch18
      M.N.i32.ch1
      M.N.BBi31.ch8
      M.N.BBi31.ch19
    }
    packet Pk28 id 56 group 1 {
      M.i33.ch16
      M.N.i32.ch9
      M.N.i35.ch7
      M.N.BBi31.ch2
    }
    packet Pk29 id 58 group 0 {
      M.i33.ch8
      M.N.i32.ch4
      M.N.BBi31.ch1
    }
    packet Pk30 id 60 group 3 {
      M.N.BBi31.ch0
      M.N.i32.ch27
      M.i33.ch23
    }
    packet Pk31 id 62 group 0 {
      M.N.i35.ch29
      M.N.BBi31.ch24
      M.N.i35.ch27
    }
    packet Pk32 id 64 group 2 {
      M.i33.ch29
      M.Aai34.ch15
      M.Aai34.ch3
    }
    packet Pk33 id 66 group 0 {
      M.i33.ch17
      M.Aai34.ch28
      M.N.BBi31.ch11
      M.i33.ch17
    }
  } omit {
    M.i33.ch18
    M.N.i32.ch3
    M.N.i32.ch20
    M.N.BBi31.ch31
    M.N.BBi31.ch14
    M.N.BBi31.ch25
    M.N.i32.ch29
    M.i33.ch1
    M.i33.ch7
    M.i33.ch12
    M.N.i35.ch4
    M.i33.ch11
    M.i33.ch30
    M.Aai34.ch7
    M.N.BBi31.ch22
    M.Aai34.ch13
    M.Aai34.ch20
    M.N.i35.ch3
    M.N.i35.ch2
    M.N.i32.ch24
    M.N.i32.ch14
    M.N.i32.ch5
    M.N.i35.ch14
    M.Aai34.ch1
    M.N.BBi31.ch4
    M.N.i35.ch12
    M.N.i35.ch17
    M.N.BBi31.ch29
    M.N.BBi31.ch23
    M.i33.ch9
    M.i33.ch14
    M.i33.ch4
    M.N.i35.ch8
    M.Aai34.ch14
    M.Aai34.ch11
    M.N.i35.ch25
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      M.N.i32.ch17
      M.N.i32.ch27
      M.i33.ch7
      M.N.i35.ch0
      M.Aai34.ch24
      M.N.i35.ch9
      M.i33.ch25
      M.i33.ch26
      M.Aai34.ch32
      M.Aai34.ch30
      M.Aai34.ch19
      M.N.i32.ch15
      M.N.i32.ch11
      M.i33.ch32
      M.i33.ch21
      M.N.BBi31.ch23
    }
    packet Pk1 group 1 {
      M.N.BBi31.ch4
      M.N.i35.ch4
      M.N.BBi31.ch33
      M.N.BBi31.ch7
      M.Aai34.ch23
      M.i33.ch6
      M.i33.ch11
      M.Aai34.ch21
      M.N.BBi31.ch10
      M.N.i32.ch20
      M.Aai34.ch10
      M.N.i32.ch13
      M.N.BBi31.ch25
      M.i33.ch29
      M.N.BBi31.ch17
    }
    packet Pk2 id 4 group 2 {
      M.N.i32.ch10
      M.N.i32.ch9
      M.N.BBi31.ch21
      M.i33.ch20
      M.N.i32.ch18
      M.N.i32.ch1
      M.N.i35.ch13
      M.N.i35.ch20
      M.N.i35.ch14
      M.N.BBi31.ch30
      M.i33.ch12
      M.i33.ch24
      M.N.BBi31.ch28
      M.N.BBi31.ch14
      M.N.i32.ch31
    }
    packet Pk3 group 0 {
      M.N.i35.ch23
      M.N.i35.ch21
      M.N.BBi31.ch20
      M.Aai34.ch2
      M.Aai34.ch18
      M.N.BBi31.ch1
      M.N.i32.ch16
      M.N.BBi31.ch15
      M.Aai34.ch8
      M.i33.ch16
      M.Aai34.ch1
      M.N.i35.ch3
      M.N.BBi31.ch11
      M.N.i32.ch30
      M.N.BBi31.ch22
    }
    packet Pk4 id 8 group 0 {
      M.i33.ch31
      M.N.i35.ch8
      M.N.i32.ch5
      M.Aai34.ch9
      M.i33.ch17
      M.N.i32.ch21
      M.N.i35.ch6
      M.N.BBi31.ch5
      M.N.i35.ch32
      M.Aai34.ch4
      M.N.i35.ch27
      M.N.i32.ch12
      M.i33.ch10
      M.N.i32.ch25
      M.N.i32.ch29
      M.i33.ch31
    }
    packet Pk5 group 2 {
      M.N.i35.ch31
      M.i33.ch2
      M.N.i32.ch8
      M.N.i35.ch17
      M.Aai34.ch17
      M.N.i35.ch1
      M.i33.ch27
      M.N.BBi31.ch18
      M.Aai34.ch6
      M.Aai34.ch29
      M.Aai34.ch0
      M.N.i32.ch24
      M.N.BBi31.ch13
      M.N.BBi31.ch8
      M.i33.ch30
    }
  } omit {
    M.Aai34.ch5
    M.N.i35.ch22
    M.Aai34.ch12
    M.i33.ch15
    M.N.i35.ch7
    M.N.BBi31.ch16
    M.Aai34.ch7
    M.N.i35.ch18
    M.Aai34.ch16
    M.N.i35.ch25
    M.Aai34.ch26
    M.N.i32.ch4
    M.N.BBi31.ch31
    M.N.i32.ch2
    M.i33.ch18
    M.Aai34.ch15
    M.i33.ch0
    M.N.BBi31.ch24
    M.N.i35.ch30
    M.N.BBi31.ch26
    M.N.i32.ch22
    M.Aai34.ch11
    M.N.BBi31.ch6
    M.N.BBi31.ch9
    M.N.BBi31.ch27
    M.N.i35.ch28
    M.N.i35.ch2
    M.N.i32.ch3
    M.N.i35.ch5
    M.N.i32.ch32
    M.Aai34.ch3
    M.N.i32.ch19
    M.i33.ch19
    M.N.i35.ch24
    M.i33.ch3
    M.N.i35.ch19
    M.N.i35.ch10
    M.N.i32.ch26
    M.N.i32.ch23
    M.N.BBi31.ch19
    M.Aai34.ch31
    M.Aai34.ch13
    M.i33.ch22
    M.Aai34.ch14
    M.N.BBi31.ch32
    M.Aai34.ch25
    M.N.i32.ch14
    M.N.BBi31.ch3
    M.N.i35.ch16
    M.N.i32.ch0
    M.N.i35.ch12
    M.N.i35.ch26
    M.Aai34.ch20
    M.N.BBi31.ch0
    M.i33.ch4
    M.i33.ch13
    M.N.BBi31.ch2
    M.N.i32.ch28
    M.N.i35.ch15
    M.i33.ch9
    M.N.i32.ch6
    M.N.i35.ch11
    M.i33.ch28
    M.Aai34.ch27
    M.Aai34.ch22
    M.i33.ch8
    M.Aai34.ch28
    M.i33.ch14
    M.i33.ch5
    M.i33.ch23
    M.N.BBi31.ch29
    M.N.BBi31.ch12
    M.i33.ch1
    M.N.i35.ch29
    M.i33.ch33
    M.N.i32.ch7
  }
  telemetry packets PS2 {
    packet Pk0 group 3 {
      M.i33.ch6
      M.i33.ch19
      M.N.BBi31.ch19
      M.Aai34.ch23
      M.i33.ch26
      M.N.i35.ch3
      M.i33.ch30
      M.N.i35.ch27
      M.i33.ch4
      M.N.BBi31.ch15
      M.N.i35.ch30
      M.N.i32.ch2
      M.N.i35.ch23
      M.Aai34.ch3
      M.Aai34.ch21
      M.N.i32.ch17
      M.N.BBi31.ch16
      M.N.i35.ch22
      M.i33.ch1
      M.N.BBi31.ch1
      M.i33.ch12
      M.i33.ch32
      M.N.BBi31.ch23
      M.N.BBi31.ch4
      M.i33.ch22
      M.N.BBi31.ch22
      M.Aai34.ch0
      M.N.i32.ch22
      M.N.BBi31.ch27
      M.N.i35.ch12
      M.N.i32.ch24
      M.N.i32.ch28
      M.N.i32.ch18
      M.N.i35.ch7
      M.N.i32.ch1
      M.Aai34.ch11
      M.N.i35.ch12
    }
  } omit {
    M.N.BBi31.ch18
    M.N.i35.ch24
    M.N.i35.ch11
    M.i33.ch13
    M.N.i35.ch26
    M.N.i35.ch25
    M.N.BBi31.ch29
    M.N.BBi31.ch31
    M.N.i35.ch2
    M.Aai34.ch19
    M.Aai34.ch14
    M.i33.ch23
    M.Aai34.ch10
    M.N.i35.ch8
    M.N.BBi31.ch14
    M.N.i35.ch29
    M.N.BBi31.ch7
    M.N.i35.ch6
    M.N.i32.ch25
    M.N.BBi31.ch2
    M.i33.ch15
    M.i33.ch33
    M.N.i32.ch8
    M.N.BBi31.ch21
    M.i33.ch9
    M.N.i35.ch1
    M.Aai34.ch32
    M.Aai34.ch18
    M.i33.ch7
    M.i33.ch24
    M.N.BBi31.ch6
    M.N.BBi31.ch25
    M.N.BBi31.ch13
    M.i33.ch0
    M.N.BBi31.ch32
    M.N.BBi31.ch11
    M.N.i32.ch14
    M.i33.ch3
    M.N.i32.ch6
    M.Aai34.ch12
    M.i33.ch5
    M.Aai34.ch29
    M.N.i32.ch15
    M.Aai34.ch16
    M.Aai34.ch25
    M.Aai34.ch27
    M.N.i32.ch7
    M.Aai34.ch30
    M.N.i35.ch15
    M.N.i32.ch19
    M.N.i32.ch13
    M.N.i35.ch19
    M.i33.ch14
    M.N.i32.ch31
    M.i33.ch25
    M.i33.ch10
    M.N.BBi31.ch33
    M.N.i35.ch16
    M.N.BBi31.ch0
    M.N.BBi31.ch5
    M.i33.ch28
    M.N.BBi31.ch9
    M.N.i32.ch26
    M.N.i35.ch0
    M.i33.ch16
    M.i33.ch11
    M.N.i35.ch14
    M.N.i32.ch23
    M.Aai34.ch26
    M.N.i32.ch20
    M.N.i32.ch16
    M.N.i32.ch27
    M.N.i32.ch12
    M.Aai34.ch31
    M.N.i35.ch18
    M.N.i32.ch11
    M.N.BBi31.ch12
    M.N.i32.ch30
    M.N.i35.ch13
    M.N.BBi31.ch10
    M.N.i32.ch10
    M.N.BBi31.ch8
    M.i33.ch20
    M.N.BBi31.ch30
    M.N.BBi31.ch28
    M.N.BBi31.ch26
    M.N.i35.ch17
    M.N.i35.ch9
    M.i33.ch29
    M.N.BBi31.ch24
    M.Aai34.ch20
    M.N.i35.ch32
    M.N.i32.ch32
    M.i33.ch2
    M.Aai34.ch17
    M.N.BBi31.ch17
    M.Aai34.ch4
    M.N.i32.ch3
    M.N.BBi31.ch20
    M.N.i35.ch28
    M.Aai34.ch15
    M.N.i32.ch29
    M.Aai34.ch22
    M.i33.ch8
    M.N.i35.ch5
    M.Aai34.ch7
    M.Aai34.ch24
    M.N.i32.ch4
    M.Aai34.ch5
    M.N.i32.ch21
    M.i33.ch27
    M.N.i35.ch20
    M.Aai34.ch6
    M.Aai34.ch9
    M.Aai34.ch13
    M.N.BBi31.ch3
    M.N.i35.ch10
    M.N.i35.ch31
    M.N.i32.ch5
    M.i33.ch31
    M.i33.ch21
    M.N.i35.ch4
    M.N.i32.ch9
    M.Aai34.ch2
    M.i33.ch17
    M.N.i35.ch21
    M.Aai34.ch28
    M.Aai34.ch8
    M.Aai34.ch1
    M.i33.ch18
    M.N.i32.ch0
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 0 {
      M.N.BBi31.ch32
      M.N.i32.ch19
      M.N.i35.ch24
      M.i33.ch17
    }
    packet Pk1 group 2 {
      M.i33.ch29
      M.N.BBi31.ch1
      M.N.i32.ch27
      M.Aai34.ch31
    }
    packet Pk2 id 4 group 3 {
      M.Aai34.ch7
      M.N.i35.ch30
      M.i33.ch11
      M.N.BBi31.ch30
    }
    packet Pk3 id 6 group 0 {
      M.N.BBi31.ch17
      M.i33.ch16
      M.i33.ch0
      M.N.i35.ch1
    }
    packet Pk4 group 2 {
      M.i33.ch8
      M.i33.ch12
      M.N.i35.ch12
      M.N.i35.ch20
    }
    packet Pk5 id 10 group 2 {
      M.Aai34.ch2
      M.N.i35.ch27
      M.N.i32.ch5
      M.Aai34.ch10
    }
    packet Pk6 id 12 group 3 {
      M.Aai34.ch5
      M.N.i32.ch9
      M.N.i35.ch16
      M.N.BBi31.ch26
    }
    packet Pk7 id 14 group 1 {
      M.N.i35.ch26
      M.Aai34.ch11
      M.N.i35.ch23
      M.i33.ch13
    }
    packet Pk8 group 2 {
      M.N.i32.ch23
      M.N.i35.ch5
      M.Aai34.ch26
      M.Aai34.ch21
    }
    packet Pk9 group 0 {
      M.N.i35.ch6
      M.Aai34.ch19
      M.N.BBi31.ch16
      M.i33.ch26
    }
    packet Pk10 group 1 {
      M.N.i32.ch0
      M.N.BBi31.ch11
      M.N.i32.ch6
      M.N.BBi31.ch3
    }
    packet Pk11 id 22 group 2 {
      M.N.i35.ch8
      M.N.i35.ch13
      M.N.BBi31.ch2
      M.N.i35.ch25
    }
    packet Pk12 id 24 group 0 {
      M.N.i35.ch18
      M.Aai34.ch32
      M.Aai34.ch20
      M.i33.ch32
    }
    packet Pk13 group 0 {
      M.Aai34.ch3
      M.Aai34.ch28
      M.i33.ch30
      M.N.i35.ch31
    }
    packet Pk14 group 0 {
      M.N.BBi31.ch27
      M.N.i32.ch21
      M.N.i32.ch12
      M.N.i35.ch4
    }
    packet Pk15 group 1 {
      M.i33.ch7
      M.i33.ch14
      M.Aai34.ch30
      M.i33.ch15
    }
    packet Pk16 group 0 {
      M.N.BBi31.ch31
      M.Aai34.ch16
      M.N.i32.ch20
      M.i33.ch21
    }
    packet Pk17 group 0 {
      M.i33.ch10
      M.N.i32.ch30
      M.Aai34.ch29
      M.Aai34.ch12
    }
    packet Pk18 id 36 group 0 {
      M.N.i35.ch19
      M.i33.ch5
      M.N.i32.ch13
      M.Aai34.ch17
    }
    packet Pk19 group 0 {
      M.N.i32.ch29
      M.N.BBi31.ch18
      M.N.i32.ch25
      M.i33.ch22
    }
    packet Pk20 group 0 {
      M.N.BBi31.ch21
      M.i33.ch28
      M.N.BBi31.ch24
      M.N.i35.ch10
    }
    packet Pk21 group 3 {
      M.N.i32.ch26
      M.N.i35.ch22
      M.Aai34.ch13
      M.i33.ch27
    }
    packet Pk22 id 44 group 3 {
      M.Aai34.ch8
      M.i33.ch19
      M.N.BBi31.ch10
      M.i33.ch23
    }
    packet Pk23 id 46 group 1 {
      M.N.BBi31.ch0
      M.N.BBi31.ch7
      M.i33.ch18
      M.Aai34.ch4
    }
    packet Pk24 id 48 group 0 {
      M.i33.ch4
      M.i33.ch1
      M.Aai34.ch22
      M.N.i32.ch4
    }
    packet Pk25 group 0 {
      M.N.BBi31.ch4
      M.N.i32.ch32
      M.Aai34.ch24
      M.N.i32.ch16
    }
    packet Pk26 group 1 {
      M.N.i35.ch29
      M.N.BBi31.ch12
      M.N.i32.ch11
      M.N.BBi31.ch14
    }
    packet Pk27 id 54 group 2 {
      M.N.BBi31.ch8
      M.N.i32.ch1
      M.N.BBi31.ch6
      M.N.BBi31.ch19
      M.N.i32.ch1
    }
    packet Pk28 id 56 group 1 {
      M.N.i32.ch17
      M.N.BBi31.ch15
      M.N.i35.ch7
      M.i33.ch33
      M.i33.ch33
    }
    packet Pk29 group 2 {
      M.N.BBi31.ch33
      M.N.i32.ch31
      M.N.i35.ch11
    }
    packet Pk30 id 60 group 0 {
      M.i33.ch9
      M.N.BBi31.ch23
      M.Aai34.ch18
      M.Aai34.ch18
    }
    packet Pk31 group 3 {
      M.N.i32.ch10
      M.N.i32.ch7
      M.N.i35.ch21
    }
    packet Pk32 id 64 group 2 {
      M.N.i32.ch3
      M.Aai34.ch27
      M.N.i35.ch15
    }
    packet Pk33 id 66 group 1 {
      M.N.i32.ch18
      M.N.BBi31.ch20
      M.N.BBi31.ch5
    }
  } omit {
    M.i33.ch2
    M.Aai34.ch1
    M.i33.ch3
    M.i33.ch24
    M.N.i35.ch0
    M.i33.ch20
    M.N.BBi31.ch25
    M.N.i35.ch2
    M.N.i32.ch14
    M.Aai34.ch15
    M.i33.ch31
    M.N.i35.ch28
    M.N.i32.ch22
    M.Aai34.ch0
    M.N.i32.ch24
    M.N.i32.ch15
    M.Aai34.ch6
    M.N.i32.ch2
    M.Aai34.ch23
    M.Aai34.ch14
    M.N.i32.ch28
    M.N.i35.ch3
    M.N.i32.ch8
    M.N.BBi31.ch22
    M.N.i35.ch32
    M.N.BBi31.ch9
    M.N.BBi31.ch28
    M.N.BBi31.ch13
    M.N.i35.ch14
    M.i33.ch6
    M.N.i35.ch9
    M.N.BBi31.ch29
    M.Aai34.ch9
    M.i33.ch25
    M.N.i35.ch17
    M.Aai34.ch25
  }
  telemetry packets PS4 {
    packet Pk0 group 3 {
      M.N.BBi31.ch31
      M.N.i32.ch3
      M.N.i35.ch25
      M.Aai34.ch8
      M.N.i35.ch4
      M.N.i35.ch30
      M.N.BBi31.ch25
      M.N.i32.ch13
      M.i33.ch28
      M.N.BBi31.ch33
      M.i33.ch22
      M.N.i32.ch24
      M.N.BBi31.ch5
      M.N.i32.ch32
      M.N.i32.ch29
      M.N.i35.ch29
      M.i33.ch24
      M.N.BBi31.ch24
      M.Aai34.ch9
      M.i33.ch23
      M.Aai34.ch0
      M.i33.ch0
      M.N.BBi31.ch2
      M.N.BBi31.ch23
      M.N.BBi31.ch6
      M.N.i32.ch15
      M.N.BBi31.ch15
      M.N.BBi31.ch14
      M.N.i35.ch32
      M.N.BBi31.ch32
      M.N.BBi31.ch22
      M.N.i35.ch21
      M.i33.ch4
      M.N.i32.ch25
      M.i33.ch6
      M.N.BBi31.ch21
      M.N.i32.ch12
      M.N.BBi31.ch7
      M.N.i35.ch2
      M.N.BBi31.ch12
      M.N.i35.ch0
      M.N.i35.ch27
      M.N.i35.ch6
      M.Aai34.ch11
      M.N.i35.ch7
      M.Aai34.ch19
      M.Aai34.ch27
      M.i33.ch15
      M.N.i32.ch6
      M.N.i32.ch8
      M.N.i35.ch11
      M.i33.ch32
      M.N.BBi31.ch8
      M.N.BBi31.ch1
      M.Aai34.ch29
      M.Aai34.ch32
      M.N.i35.ch26
      M.i33.ch21
      M.N.i35.ch3
      M.N.i35.ch16
      M.N.i35.ch31
      M.N.i32.ch30
      M.N.i35.ch9
      M.Aai34.ch3
      M.Aai34.ch20
      M.Aai34.ch23
      M.i33.ch3
      M.N.BBi31.ch9
      M.Aai34.ch30
      M.N.i32.ch19
      M.N.i32.ch17
      M.N.i35.ch19
    }
  } omit {
    M.i33.ch18
    M.N.i35.ch24
    M.Aai34.ch21
    M.N.i35.ch28
    M.N.i32.ch16
    M.N.BBi31.ch13
    M.N.i32.ch20
    M.N.i32.ch14
    M.Aai34.ch6
    M.N.BBi31.ch0
    M.Aai34.ch28
    M.i33.ch26
    M.N.BBi31.ch10
    M.Aai34.ch22
    M.N.i35.ch14
    M.N.i32.ch10
    M.i33.ch10
    M.N.i35.ch12
    M.i33.ch20
    M.N.BBi31.ch27
    M.N.i35.ch8
    M.N.BBi31.ch28
    M.i33.ch2
    M.Aai34.ch17
    M.i33.ch7
    M.Aai34.ch26
    M.i33.ch31
    M.Aai34.ch18
    M.N.i32.ch11
    M.N.i32.ch22
    M.i33.ch27
    M.i33.ch11
    M.Aai34.ch24
    M.i33.ch29
    M.N.i32.ch18
    M.N.i32.ch0
    M.N.i32.ch27
    M.N.i35.ch22
    M.N.i35.ch17
    M.Aai34.ch31
    M.i33.ch14
    M.Aai34.ch16
    M.N.BBi31.ch19
    M.Aai34.ch13
    M.N.i35.ch5
    M.Aai34.ch2
    M.N.i32.ch26
    M.N.BBi31.ch30
    M.N.BBi31.ch20
    M.N.i32.ch21
    M.i33.ch8
    M.N.BBi31.ch18
    M.N.BBi31.ch29
    M.N.i35.ch15
    M.N.i32.ch31
    M.Aai34.ch4
    M.Aai34.ch25
    M.N.BBi31.ch16
    M.Aai34.ch5
    M.Aai34.ch10
    M.i33.ch33
    M.N.i32.ch2
    M.N.i32.ch7
    M.i33.ch9
    M.i33.ch13
    M.i33.ch1
    M.N.i35.ch18
    M.Aai34.ch14
    M.N.i32.ch5
    M.Aai34.ch1
    M.Aai34.ch15
    M.i33.ch30
    M.Aai34.ch7
    M.N.i35.ch10
    M.N.i32.ch4
    M.i33.ch5
    M.i33.ch12
    M.N.i35.ch13
    M.Aai34.ch12
    M.N.i32.ch28
    M.N.i35.ch1
    M.N.BBi31.ch26
    M.i33.ch25
    M.N.BBi31.ch3
    M.N.i35.ch20
    M.i33.ch17
    M.N.i32.ch1
    M.i33.ch16
    M.i33.ch19
    M.N.BBi31.ch4
    M.N.i35.ch23
    M.N.i32.ch9
    M.N.BBi31.ch11
    M.N.BBi31.ch17
    M.N.i32.ch23
  }
}
}
module M {
module N {
deployment topology Top38 {
  instance M.i33
  instance M.Aai34
  instance M.N.i35
  instance M.N.BBi31
  instance M.N.i32
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc
  telemetry connections instance Fx.tlmDb
  connections G0 {
    M.i33.x0o19 -> M.N.i32.pi8
    M.N.i32.po10 -> M.N.i35.pi21[2]
    M.N.BBi31.x0o11 -> M.N.BBi31.x0i16
    M.i33.x0o14[0] -> M.i33.x0i10
  }
  connections G1 {
    M.i33.po0[0] -> M.N.i32.pi21
    M.N.i32.po4[0] -> M.N.BBi31.x0i20[1]
    M.N.i32.po14[0] -> M.Aai34.pi24[2]
    M.N.i35.po28[0] -> M.N.i35.pi30
    M.Aai34.po14[0] -> M.N.i35.pi12[2]
    M.N.BBi31.po3 -> M.N.BBi31.x0i0[4]
    M.i33.x0o6[0] -> M.i33.x0i0
    M.N.i32.po20 -> M.Aai34.pi9[1]
    M.N.i35.po10[0] -> M.i33.x0i16
    M.i33.x0o13[0] -> M.N.BBi31.x0i20
    M.N.i35.po6 -> M.Aai34.pi12
    M.i33.po1[0] -> M.N.i35.pi8
    M.N.i35.po20[0] -> M.N.i32.pi8[1]
    M.Aai34.po2 -> M.Aai34.pi27[0]
    M.N.BBi31.x0o8[0] -> M.Aai34.pi17
    M.Aai34.po3[0] -> M.N.BBi31.x0i15[0]
    M.N.i32.po3 -> M.i33.x0i9
    M.N.BBi31.x0o19[0] -> M.N.i32.pi8[2]
    M.N.BBi31.x0o12[0] -> M.N.i32.pi26[0]
    M.N.i35.po16 -> M.N.i35.pi26[2]
    M.N.BBi31.x0o14 -> M.N.i32.pi27
    M.N.i35.po32[0] -> M.Aai34.pi29[0]
    M.Aai34.po11 -> M.Aai34.pi26[0]
    M.i33.x0o12[0] -> M.N.i35.pi21[1]
    M.Aai34.po18 -> M.N.i32.pi12
    M.i33.x0o18[0] -> M.i33.x0i16[1]
    M.N.BBi31.x0o11[1] -> M.N.BBi31.x0i33
    M.N.i35.po11 -> M.Aai34.pi22[0]
    M.N.i32.po2 -> M.Aai34.pi31
    M.N.i35.po19 -> M.Aai34.pi31[0]
  }
  connections G2 {
    M.Aai34.po18 -> M.i33.x0i29
    M.N.i32.po13 -> M.i33.x0i30[2]
    M.Aai34.po23[0] -> M.Aai34.pi22
  }
  connections G3 {
    M.N.i35.po16[1] -> M.i33.x0i21[4]
    M.Aai34.po0 -> M.N.BBi31.x0i32
    M.N.i35.po13[0] -> M.Aai34.pi7
    M.N.i32.po6 -> M.N.i35.pi24[1]
    M.N.i32.po4[1] -> M.N.i35.pi29
    M.i33.x0o11[0] -> M.N.i32.pi8
    M.N.i35.po3[0] -> M.Aai34.pi7
    M.N.BBi31.x0o28 -> M.Aai34.pi24
    M.N.BBi31.x0o26 -> M.Aai34.pi8
    M.N.i32.po19 -> M.N.i35.pi31[0]
    M.N.i35.po4 -> M.i33.x0i2[4]
    M.N.BBi31.x0o13[0] -> M.i33.x0i0[0]
    M.i33.x0o28[0] -> M.N.BBi31.x0i29[0]
    M.N.i32.po1 -> M.N.i35.pi22
    M.i33.x0o23 -> M.i33.x0i16[1]
    M.N.i32.po4[2] -> M.i33.x0i0
    M.N.i35.po18[0] -> M.i33.x0i29
    M.N.i32.po32[0] -> M.Aai34.pi7
    M.N.i32.po1 -> M.N.i32.pi26
    M.N.BBi31.x0o3[0] -> M.N.i32.pi12[1]
    M.N.i35.po2 -> M.N.BBi31.x0i17
    M.N.BBi31.x0o3 -> M.N.BBi31.x0i29[0]
    M.i33.x0o8[0] -> M.Aai34.pi31[0]
    M.N.i35.po0[0] -> M.N.BBi31.x0i5
    M.N.BBi31.x0o28[1] -> M.N.BBi31.x0i32
  }
  connections G4 {
    M.N.i35.po32[1] -> M.Aai34.pi25
    M.i33.x0o18[1] -> M.Aai34.pi21[2]
    M.N.BBi31.po1 -> M.i33.x0i16
    M.N.i32.po0 -> M.i33.x1i0
    M.N.BBi31.x0o23 -> M.Aai34.pi8[2]
    M.i33.po3 -> M.N.BBi31.x0i1
    M.i33.x0o18 -> M.i33.x0i27
  }
  connections G5 {
    M.Aai34.po19[0] -> M.N.BBi31.x0i5[0]
    M.Aai34.po6 -> M.N.BBi31.x0i32
    M.Aai34.po0[1] -> M.N.i35.pi12[0]
    M.N.i35.po10[1] -> M.N.i32.pi26[0]
    M.N.i32.po16 -> M.N.i32.pi21
    M.N.BBi31.po1 -> M.N.i35.pi21[1]
    M.N.BBi31.x0o28[2] -> M.N.i32.pi17
    M.Aai34.po10 -> M.Aai34.pi30[5]
    M.i33.x0o11 -> M.N.BBi31.x0i22
    M.i33.x0o26 -> M.N.BBi31.x0i4
    M.Aai34.po20[0] -> M.N.i35.pi8
    M.Aai34.po19 -> M.N.i32.pi12
    M.N.BBi31.x0o23[1] -> M.N.i32.pi21[0]
    M.N.BBi31.po0 -> M.i33.x0i21[2]
    M.Aai34.po19[2] -> M.i33.x0i5[0]
    M.Aai34.po10[1] -> M.N.i32.pi21
    M.i33.x0o6[1] -> M.Aai34.pi15
    M.N.i35.po14[0] -> M.Aai34.pi12[0]
    M.N.i32.po19 -> M.N.i32.pi17[0]
    M.N.BBi31.x0o3 -> M.i33.x0i5
    M.N.i32.po23 -> M.Aai34.pi22
    M.N.i32.po32 -> M.i33.pi2[0]
    M.Aai34.po11 -> M.Aai34.pi9
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.N.BBi31.ch26
      M.N.BBi31.ch27
      M.Aai34.ch27
      M.N.i32.ch11
    }
    packet Pk1 group 2 {
      M.N.i32.ch19
      M.N.i32.ch28
      M.Aai34.ch21
    }
    packet Pk2 group 2 {
      M.N.BBi31.ch25
      M.i33.ch33
      M.Aai34.ch5
    }
    packet Pk3 id 6 group 3 {
      M.i33.ch31
      M.N.i32.ch12
      M.Aai34.ch18
    }
    packet Pk4 group 3 {
      M.N.BBi31.ch29
      M.N.i35.ch12
      M.N.BBi31.ch33
    }
    packet Pk5 group 0 {
      M.Aai34.ch1
      M.i33.ch7
      M.N.i35.ch10
      M.N.i35.ch10
    }
    packet Pk6 id 12 group 1 {
      M.N.i35.ch27
      M.N.BBi31.ch16
      M.i33.ch32
    }
    packet Pk7 group 0 {
      M.i33.ch30
      M.N.i32.ch6
      M.N.BBi31.ch32
    }
    packet Pk8 group 1 {
      M.N.i35.ch7
      M.i33.ch6
      M.N.i32.ch31
    }
    packet Pk9 group 1 {
      M.i33.ch21
      M.Aai34.ch4
      M.Aai34.ch13
    }
    packet Pk10 id 20 group 2 {
      M.i33.ch10
      M.N.i32.ch3
      M.Aai34.ch3
    }
    packet Pk11 id 22 group 1 {
      M.Aai34.ch14
      M.N.i32.ch9
      M.N.BBi31.ch18
    }
    packet Pk12 group 3 {
      M.N.i32.ch22
      M.N.i35.ch5
      M.i33.ch14
    }
    packet Pk13 id 26 group 3 {
      M.i33.ch12
      M.N.BBi31.ch4
      M.i33.ch18
    }
    packet Pk14 group 2 {
      M.i33.ch16
      M.N.BBi31.ch13
      M.N.i35.ch24
      M.i33.ch16
    }
    packet Pk15 group 3 {
      M.N.BBi31.ch10
      M.Aai34.ch6
      M.N.i32.ch13
    }
    packet Pk16 group 0 {
      M.i33.ch20
      M.N.BBi31.ch19
      M.i33.ch9
    }
    packet Pk17 group 0 {
      M.Aai34.ch31
      M.N.i35.ch4
      M.Aai34.ch10
      M.N.i35.ch4
    }
    packet Pk18 id 36 group 2 {
      M.i33.ch13
      M.i33.ch15
      M.N.BBi31.ch8
    }
    packet Pk19 group 2 {
      M.N.i32.ch17
      M.i33.ch27
      M.Aai34.ch24
    }
    packet Pk20 group 3 {
      M.N.BBi31.ch5
      M.N.i32.ch0
      M.N.BBi31.ch14
    }
    packet Pk21 group 1 {
      M.N.i35.ch28
      M.N.i32.ch29
      M.N.i32.ch27
    }
    packet Pk22 group 3 {
      M.N.i35.ch8
      M.N.i32.ch23
      M.N.i35.ch20
    }
    packet Pk23 group 1 {
      M.N.i32.ch15
      M.N.BBi31.ch1
      M.N.i35.ch13
    }
    packet Pk24 id 48 group 0 {
      M.N.BBi31.ch2
      M.Aai34.ch2
      M.N.i32.ch16
    }
    packet Pk25 id 50 group 1 {
      M.Aai34.ch20
      M.Aai34.ch11
      M.N.i35.ch29
      M.Aai34.ch11
    }
    packet Pk26 group 1 {
      M.Aai34.ch0
      M.Aai34.ch9
      M.N.i32.ch18
    }
    packet Pk27 id 54 group 0 {
      M.N.BBi31.ch21
      M.i33.ch5
      M.N.i32.ch26
    }
    packet Pk28 id 56 group 2 {
      M.i33.ch11
      M.N.i35.ch17
      M.N.i32.ch5
    }
    packet Pk29 id 58 group 2 {
      M.N.i35.ch30
      M.Aai34.ch7
      M.N.BBi31.ch24
    }
    packet Pk30 group 1 {
      M.i33.ch26
      M.N.i32.ch7
      M.Aai34.ch32
    }
    packet Pk31 group 3 {
      M.i33.ch28
      M.Aai34.ch17
      M.N.BBi31.ch17
    }
    packet Pk32 group 1 {
      M.i33.ch23
      M.N.BBi31.ch31
      M.N.i32.ch8
    }
    packet Pk33 group 0 {
      M.Aai34.ch12
      M.N.i32.ch30
      M.i33.ch8
    }
  } omit {
    M.Aai34.ch16
    M.N.i35.ch19
    M.Aai34.ch8
    M.N.BBi31.ch15
    M.N.i35.ch23
    M.N.i35.ch11
    M.N.i35.ch14
    M.N.i32.ch25
    M.Aai34.ch22
    M.N.i35.ch26
    M.N.i35.ch1
    M.Aai34.ch30
    M.N.i32.ch21
    M.N.i32.ch10
    M.N.i32.ch24
    M.N.BBi31.ch20
    M.N.i35.ch2
    M.i33.ch4
    M.N.BBi31.ch9
    M.N.BBi31.ch22
    M.N.i35.ch9
    M.N.i32.ch2
    M.Aai34.ch15
    M.N.BBi31.ch30
    M.Aai34.ch29
    M.N.i35.ch18
    M.N.i35.ch3
    M.N.i32.ch4
    M.Aai34.ch23
    M.N.BBi31.ch0
    M.i33.ch25
    M.i33.ch1
    M.Aai34.ch26
    M.i33.ch2
    M.N.BBi31.ch7
    M.N.BBi31.ch28
    M.N.BBi31.ch23
    M.i33.ch22
    M.i33.ch24
    M.i33.ch3
    M.N.i32.ch20
    M.Aai34.ch28
    M.i33.ch17
    M.N.BBi31.ch11
    M.N.BBi31.ch6
    M.N.i35.ch21
    M.N.i35.ch22
    M.Aai34.ch19
    M.N.i35.ch31
    M.i33.ch0
    M.N.i32.ch14
    M.N.i35.ch16
    M.N.BBi31.ch12
    M.N.i35.ch25
    M.N.BBi31.ch3
    M.N.i35.ch6
    M.N.i35.ch15
    M.Aai34.ch25
    M.N.i35.ch32
    M.i33.ch19
    M.N.i32.ch32
    M.N.i32.ch1
    M.N.i35.ch0
    M.i33.ch29
  }
}
}
}
module M {
deployment topology Top39 {
  import Top36
  instance M.i33
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  command connections instance Fx.cmdDisp
  param connections instance Fx.prmDb
  event connections instance Fx.evLog { M.i33 }
  telemetry connections instance Fx.tlmDb { M.i33 }
  connections G0 {
    M.i33.x0o8 -> M.i33.x0i17
    M.i33.x0o26 -> M.i33.x0i4
    M.i33.po3[0] -> M.i33.x0i1[3]
    M.i33.x0o19 -> M.i33.x0i22
    M.i33.x0o18[0] -> M.i33.x0i21
    M.i33.x0o12[0] -> M.i33.x0i22
    M.i33.x0o23 -> M.i33.x0i21
    M.i33.x0o23 -> M.i33.x0i16[1]
    M.i33.po1 -> M.i33.x0i22[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i33.ch12
      M.N.i32.ch1
      M.N.i35.ch11
      M.Aai34.ch28
      M.N.i35.ch24
      M.Aai34.ch23
      M.N.i32.ch4
      M.N.i32.ch19
      M.Aai34.ch26
      M.Aai34.ch2
      M.N.BBi31.ch25
      M.Aai34.ch13
      M.i33.ch28
      M.N.BBi31.ch1
      M.i33.ch14
      M.N.BBi31.ch9
      M.N.i32.ch32
      M.N.i35.ch5
      M.i33.ch21
      M.Aai34.ch32
      M.i33.ch0
      M.Aai34.ch11
      M.N.i35.ch26
      M.N.BBi31.ch11
      M.Aai34.ch5
      M.N.i32.ch29
      M.N.i35.ch9
      M.N.i35.ch22
      M.N.i32.ch7
      M.N.BBi31.ch8
      M.N.BBi31.ch4
      M.N.i35.ch30
      M.Aai34.ch17
      M.N.BBi31.ch20
      M.i33.ch27
      M.Aai34.ch3
      M.N.i32.ch26
      M.Aai34.ch30
      M.i33.ch1
      M.N.i35.ch19
      M.N.BBi31.ch23
      M.N.i32.ch12
      M.Aai34.ch15
      M.N.BBi31.ch22
      M.N.i32.ch25
      M.N.i35.ch7
      M.N.i32.ch2
      M.i33.ch2
      M.i33.ch17
      M.N.BBi31.ch31
      M.N.BBi31.ch33
      M.N.BBi31.ch17
      M.N.BBi31.ch8
    }
  } omit {
    M.N.i35.ch4
    M.i33.ch3
    M.N.i32.ch17
    M.N.i32.ch11
    M.i33.ch18
    M.i33.ch24
    M.N.i32.ch23
    M.Aai34.ch14
    M.Aai34.ch16
    M.i33.ch5
    M.i33.ch23
    M.N.BBi31.ch18
    M.i33.ch26
    M.Aai34.ch22
    M.N.i32.ch22
    M.N.i35.ch0
    M.Aai34.ch8
    M.N.i32.ch27
    M.N.i35.ch25
    M.i33.ch16
    M.N.i35.ch8
    M.N.BBi31.ch6
    M.Aai34.ch6
    M.i33.ch22
    M.N.i32.ch28
    M.N.i32.ch8
    M.Aai34.ch19
    M.Aai34.ch0
    M.N.i35.ch16
    M.N.i35.ch20
    M.N.i35.ch27
    M.N.BBi31.ch26
    M.i33.ch30
    M.N.i35.ch6
    M.N.i35.ch29
    M.N.i35.ch28
    M.N.i32.ch3
    M.i33.ch15
    M.Aai34.ch31
    M.i33.ch6
    M.N.BBi31.ch7
    M.N.BBi31.ch0
    M.N.i32.ch31
    M.N.i32.ch21
    M.N.i35.ch18
    M.i33.ch25
    M.N.BBi31.ch19
    M.N.i32.ch18
    M.N.BBi31.ch10
    M.N.i35.ch10
    M.N.BBi31.ch14
    M.N.i35.ch21
    M.Aai34.ch10
    M.N.i35.ch31
    M.i33.ch11
    M.N.i35.ch12
    M.N.BBi31.ch27
    M.N.BBi31.ch28
    M.N.i32.ch24
    M.Aai34.ch9
    M.N.BBi31.ch16
    M.Aai34.ch4
    M.Aai34.ch21
    M.i33.ch9
    M.Aai34.ch7
    M.N.i32.ch13
    M.i33.ch7
    M.N.i35.ch2
    M.N.i32.ch20
    M.N.BBi31.ch30
    M.N.i35.ch32
    M.N.BBi31.ch5
    M.N.BBi31.ch29
    M.Aai34.ch24
    M.i33.ch20
    M.N.i32.ch10
    M.N.i32.ch0
    M.N.i32.ch14
    M.N.BBi31.ch32
    M.Aai34.ch1
    M.i33.ch10
    M.i33.ch29
    M.N.BBi31.ch24
    M.Aai34.ch12
    M.i33.ch33
    M.Aai34.ch18
    M.N.i35.ch15
    M.N.BBi31.ch21
    M.Aai34.ch25
    M.N.i35.ch17
    M.N.BBi31.ch13
    M.N.BBi31.ch15
    M.N.i32.ch30
    M.i33.ch4
    M.N.BBi31.ch2
    M.N.i35.ch14
    M.N.BBi31.ch3
    M.i33.ch19
    M.N.i35.ch13
    M.Aai34.ch27
    M.N.i35.ch3
    M.N.i32.ch9
    M.N.i32.ch15
    M.i33.ch31
    M.i33.ch32
    M.i33.ch8
    M.N.i35.ch23
    M.Aai34.ch29
    M.N.i32.ch5
    M.N.BBi31.ch12
    M.N.i35.ch1
    M.Aai34.ch20
    M.N.i32.ch16
    M.N.i32.ch6
    M.i33.ch12
  }
  telemetry packets PS1 {
    packet Pk0 group 2 {
      M.N.i32.ch7
      M.N.i35.ch7
      M.Aai34.ch17
    }
    packet Pk1 group 2 {
      M.Aai34.ch14
      M.Aai34.ch29
      M.N.BBi31.ch14
    }
    packet Pk2 group 0 {
      M.N.BBi31.ch23
      M.Aai34.ch20
      M.N.i32.ch22
    }
    packet Pk3 group 2 {
      M.N.BBi31.ch30
      M.i33.ch8
      M.Aai34.ch22
    }
    packet Pk4 group 2 {
      M.Aai34.ch5
      M.N.i32.ch1
      M.N.BBi31.ch8
    }
    packet Pk5 group 1 {
      M.i33.ch2
      M.N.i35.ch8
      M.N.i35.ch0
    }
    packet Pk6 group 0 {
      M.Aai34.ch13
      M.N.i32.ch0
      M.Aai34.ch11
    }
    packet Pk7 id 14 group 2 {
      M.N.i32.ch21
      M.N.i35.ch30
      M.N.BBi31.ch17
    }
    packet Pk8 group 2 {
      M.N.i35.ch4
      M.Aai34.ch28
      M.N.i35.ch27
    }
    packet Pk9 group 1 {
      M.N.i35.ch13
      M.N.i35.ch3
      M.N.BBi31.ch15
    }
    packet Pk10 id 20 group 3 {
      M.N.i32.ch17
      M.i33.ch25
      M.N.i35.ch18
    }
    packet Pk11 id 22 group 1 {
      M.N.i35.ch16
      M.i33.ch31
      M.i33.ch6
    }
    packet Pk12 id 24 group 3 {
      M.N.i35.ch25
      M.N.BBi31.ch0
      M.N.i32.ch27
      M.N.i32.ch27
    }
    packet Pk13 group 3 {
      M.N.BBi31.ch10
      M.Aai34.ch10
      M.i33.ch7
    }
    packet Pk14 id 28 group 0 {
      M.N.BBi31.ch13
      M.N.i35.ch29
      M.N.BBi31.ch7
    }
    packet Pk15 group 1 {
      M.N.i35.ch31
      M.N.i32.ch8
      M.N.BBi31.ch33
    }
    packet Pk16 group 1 {
      M.N.BBi31.ch20
      M.N.BBi31.ch16
      M.Aai34.ch7
    }
    packet Pk17 id 34 group 2 {
      M.i33.ch3
      M.N.BBi31.ch29
      M.N.BBi31.ch26
    }
    packet Pk18 id 36 group 2 {
      M.N.i35.ch24
      M.i33.ch17
      M.i33.ch5
    }
    packet Pk19 group 3 {
      M.i33.ch22
      M.N.i35.ch21
      M.N.i32.ch5
    }
    packet Pk20 id 40 group 2 {
      M.N.i35.ch15
      M.N.BBi31.ch9
      M.Aai34.ch9
    }
    packet Pk21 group 1 {
      M.N.i32.ch12
      M.Aai34.ch3
      M.N.BBi31.ch6
    }
    packet Pk22 group 3 {
      M.i33.ch28
      M.N.i32.ch20
      M.N.BBi31.ch18
    }
    packet Pk23 group 1 {
      M.i33.ch14
      M.N.i35.ch2
      M.N.i32.ch10
    }
    packet Pk24 group 3 {
      M.i33.ch26
      M.i33.ch30
      M.N.BBi31.ch22
    }
    packet Pk25 group 3 {
      M.N.i35.ch32
      M.N.i35.ch26
      M.i33.ch27
    }
    packet Pk26 id 52 group 2 {
      M.N.BBi31.ch5
      M.N.i32.ch30
      M.N.i35.ch9
    }
    packet Pk27 id 54 group 2 {
      M.i33.ch19
      M.N.i35.ch5
      M.N.BBi31.ch24
    }
    packet Pk28 group 0 {
      M.Aai34.ch23
      M.N.i32.ch19
      M.i33.ch21
    }
    packet Pk29 id 58 group 2 {
      M.Aai34.ch19
      M.N.i35.ch22
      M.i33.ch29
    }
    packet Pk30 id 60 group 3 {
      M.N.i35.ch1
      M.N.i35.ch6
      M.N.i35.ch14
    }
    packet Pk31 id 62 group 3 {
      M.N.BBi31.ch4
      M.N.BBi31.ch27
      M.Aai34.ch18
    }
    packet Pk32 group 3 {
      M.N.i32.ch24
      M.Aai34.ch24
      M.N.i35.ch28
    }
    packet Pk33 id 66 group 1 {
      M.N.i32.ch15
      M.N.BBi31.ch1
      M.N.BBi31.ch1
    }
  } omit {
    M.Aai34.ch0
    M.Aai34.ch1
    M.Aai34.ch32
    M.i33.ch18
    M.N.BBi31.ch19
    M.N.BBi31.ch28
    M.Aai34.ch2
    M.i33.ch23
    M.N.BBi31.ch11
    M.Aai34.ch27
    M.i33.ch0
    M.i33.ch20
    M.N.i32.ch26
    M.N.i32.ch25
    M.N.i32.ch14
    M.N.i32.ch31
    M.N.i32.ch11
    M.N.i35.ch17
    M.Aai34.ch21
    M.Aai34.ch4
    M.N.BBi31.ch21
    M.N.i32.ch9
    M.i33.ch9
    M.Aai34.ch16
    M.Aai34.ch8
    M.N.i32.ch4
    M.N.i35.ch11
    M.i33.ch15
    M.N.BBi31.ch12
    M.N.BBi31.ch32
    M.Aai34.ch30
    M.Aai34.ch12
    M.N.i35.ch23
    M.N.BBi31.ch2
    M.N.i32.ch3
    M.Aai34.ch6
    M.N.i32.ch28
    M.i33.ch1
    M.N.BBi31.ch25
    M.Aai34.ch25
    M.i33.ch13
    M.Aai34.ch26
    M.N.BBi31.ch31
    M.N.i32.ch2
    M.N.i32.ch16
    M.N.i35.ch10
    M.i33.ch11
    M.i33.ch12
    M.Aai34.ch31
    M.i33.ch33
    M.Aai34.ch15
    M.N.i35.ch19
    M.i33.ch16
    M.N.i32.ch23
    M.i33.ch10
    M.N.i32.ch6
    M.N.i35.ch12
    M.N.i32.ch32
    M.i33.ch24
    M.N.i32.ch29
    M.N.i32.ch13
    M.i33.ch4
    M.i33.ch32
    M.N.i35.ch20
    M.N.i32.ch18
    M.N.i32.ch7
  }
}
}
module M {
deployment topology Top40 {
  import Top36
  instance M.i33
  instance M.N.i35
  instance M.N.i32
  instance M.Aai34
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc { M.i33, M.N.i35, M.N.i32, M.Aai34 }
  param connections instance Fx.prmDb
  connections G0 {

  }
  connections G1 {
    M.N.i35.po14[0] -> M.N.i35.pi12
    M.N.i35.po28 -> M.N.i35.pi22
    M.Aai34.po28[0] -> M.N.i35.pi9[0]
    M.N.i32.po10[0] -> M.i33.x0i27[1]
    M.N.i35.po28[1] -> M.N.i32.pi22
    M.i33.x0o18 -> M.N.i32.pi9
    M.Aai34.po1 -> M.N.i32.pi22
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.i33.ch29
      M.i33.ch20
      M.N.BBi31.ch18
      M.N.BBi31.ch23
      M.N.BBi31.ch28
      M.Aai34.ch0
      M.N.i32.ch12
      M.N.BBi31.ch10
      M.i33.ch24
      M.N.BBi31.ch32
      M.N.i35.ch7
      M.Aai34.ch5
      M.Aai34.ch15
      M.N.BBi31.ch22
      M.Aai34.ch7
      M.N.i32.ch1
      M.i33.ch4
      M.N.BBi31.ch16
      M.N.i35.ch19
      M.N.BBi31.ch27
      M.N.BBi31.ch25
      M.i33.ch22
      M.Aai34.ch20
      M.N.BBi31.ch17
      M.N.BBi31.ch33
      M.N.i32.ch9
      M.Aai34.ch23
      M.N.i32.ch10
      M.N.i32.ch22
      M.N.i32.ch23
      M.N.BBi31.ch19
      M.N.i35.ch17
      M.N.i32.ch21
      M.i33.ch25
      M.Aai34.ch32
      M.i33.ch28
      M.N.BBi31.ch12
      M.Aai34.ch22
      M.N.i35.ch9
      M.N.i35.ch10
      M.i33.ch31
      M.Aai34.ch28
      M.N.i32.ch27
      M.i33.ch15
      M.N.i35.ch14
      M.Aai34.ch26
      M.i33.ch27
      M.N.i35.ch29
      M.N.BBi31.ch26
      M.i33.ch32
      M.N.i32.ch31
    }
    packet Pk1 id 2 group 0 {
      M.Aai34.ch6
      M.N.i35.ch12
      M.N.i32.ch2
      M.N.BBi31.ch4
      M.N.i35.ch32
      M.i33.ch1
      M.N.BBi31.ch7
      M.N.i35.ch16
      M.i33.ch10
      M.Aai34.ch8
      M.N.i32.ch32
      M.N.i35.ch21
      M.Aai34.ch9
      M.N.BBi31.ch15
      M.Aai34.ch27
      M.N.i32.ch14
      M.N.i35.ch30
      M.N.i35.ch20
      M.Aai34.ch24
      M.N.i35.ch0
      M.N.i32.ch29
      M.i33.ch8
      M.N.BBi31.ch24
      M.N.i35.ch23
      M.N.i32.ch25
      M.i33.ch13
      M.N.i35.ch26
      M.i33.ch3
      M.N.i32.ch20
      M.i33.ch0
      M.Aai34.ch10
      M.N.i32.ch16
      M.N.i35.ch11
      M.N.i32.ch18
      M.N.BBi31.ch21
      M.N.i32.ch7
      M.Aai34.ch3
      M.N.i32.ch5
      M.Aai34.ch11
      M.i33.ch9
      M.N.i35.ch15
      M.N.i35.ch25
      M.Aai34.ch30
      M.N.i35.ch13
      M.N.i35.ch3
      M.i33.ch23
      M.N.i32.ch3
      M.Aai34.ch13
      M.N.BBi31.ch31
      M.N.i35.ch27
      M.N.i32.ch0
    }
  } omit {
    M.N.i35.ch22
    M.i33.ch30
    M.N.BBi31.ch13
    M.i33.ch6
    M.N.i35.ch28
    M.N.i32.ch4
    M.Aai34.ch18
    M.i33.ch26
    M.N.BBi31.ch2
    M.Aai34.ch14
    M.N.i32.ch8
    M.N.i32.ch11
    M.i33.ch5
    M.N.i35.ch8
    M.i33.ch7
    M.N.i32.ch13
    M.Aai34.ch16
    M.N.i32.ch24
    M.N.i35.ch31
    M.i33.ch18
    M.N.i35.ch4
    M.i33.ch14
    M.N.i35.ch1
    M.N.BBi31.ch3
    M.Aai34.ch25
    M.N.BBi31.ch30
    M.N.i32.ch30
    M.i33.ch21
    M.Aai34.ch17
    M.N.i32.ch26
    M.N.BBi31.ch1
    M.N.i32.ch28
    M.N.BBi31.ch0
    M.Aai34.ch19
    M.N.BBi31.ch11
    M.N.i32.ch6
    M.Aai34.ch2
    M.N.BBi31.ch20
    M.Aai34.ch29
    M.N.i35.ch24
    M.i33.ch12
    M.i33.ch11
    M.Aai34.ch4
    M.N.i35.ch18
    M.N.i35.ch5
    M.Aai34.ch31
    M.N.BBi31.ch9
    M.N.BBi31.ch6
    M.Aai34.ch12
    M.N.i32.ch15
    M.N.BBi31.ch14
    M.N.BBi31.ch29
    M.Aai34.ch1
    M.Aai34.ch21
    M.i33.ch16
    M.i33.ch19
    M.N.i35.ch2
    M.i33.ch17
    M.N.i35.ch6
    M.N.BBi31.ch8
    M.i33.ch2
    M.i33.ch33
    M.N.BBi31.ch5
    M.N.i32.ch19
    M.N.i32.ch17
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      M.i33.ch32
      M.N.i35.ch22
      M.N.i35.ch3
    }
    packet Pk1 group 2 {
      M.i33.ch31
      M.N.i35.ch15
      M.N.i32.ch28
    }
    packet Pk2 id 4 group 3 {
      M.i33.ch33
      M.N.i32.ch4
      M.N.i35.ch7
    }
    packet Pk3 group 1 {
      M.N.i35.ch21
      M.N.i35.ch10
      M.N.BBi31.ch18
    }
    packet Pk4 id 8 group 1 {
      M.N.i35.ch17
      M.N.BBi31.ch2
      M.Aai34.ch26
    }
    packet Pk5 id 10 group 1 {
      M.N.BBi31.ch21
      M.Aai34.ch8
      M.i33.ch13
      M.N.BBi31.ch21
    }
    packet Pk6 group 0 {
      M.Aai34.ch13
      M.i33.ch2
      M.Aai34.ch11
      M.i33.ch2
    }
    packet Pk7 id 14 group 0 {
      M.Aai34.ch20
      M.Aai34.ch4
      M.N.i32.ch19
    }
    packet Pk8 group 2 {
      M.Aai34.ch6
      M.N.BBi31.ch16
      M.N.BBi31.ch26
    }
    packet Pk9 id 18 group 3 {
      M.N.BBi31.ch31
      M.N.BBi31.ch15
      M.Aai34.ch3
    }
    packet Pk10 group 3 {
      M.Aai34.ch14
      M.N.i32.ch31
      M.Aai34.ch30
    }
    packet Pk11 group 3 {
      M.Aai34.ch27
      M.N.BBi31.ch17
      M.N.i32.ch32
    }
    packet Pk12 id 24 group 3 {
      M.i33.ch3
      M.N.i35.ch24
      M.i33.ch29
    }
    packet Pk13 id 26 group 2 {
      M.N.BBi31.ch0
      M.Aai34.ch22
      M.i33.ch15
    }
    packet Pk14 group 0 {
      M.N.i35.ch18
      M.i33.ch21
      M.Aai34.ch16
    }
    packet Pk15 group 1 {
      M.N.BBi31.ch10
      M.N.BBi31.ch33
      M.Aai34.ch9
      M.N.BBi31.ch33
    }
    packet Pk16 id 32 group 1 {
      M.i33.ch30
      M.Aai34.ch0
      M.i33.ch5
    }
    packet Pk17 group 2 {
      M.N.i35.ch31
      M.N.BBi31.ch3
      M.N.i35.ch11
    }
    packet Pk18 group 2 {
      M.N.i32.ch9
      M.N.BBi31.ch25
      M.N.i32.ch25
    }
    packet Pk19 id 38 group 1 {
      M.i33.ch23
      M.N.i35.ch32
      M.N.BBi31.ch24
    }
    packet Pk20 id 40 group 2 {
      M.N.BBi31.ch6
      M.Aai34.ch32
      M.N.i32.ch14
    }
    packet Pk21 id 42 group 1 {
      M.N.i32.ch18
      M.Aai34.ch24
    }
    packet Pk22 group 3 {
      M.N.i35.ch27
      M.N.i32.ch15
    }
    packet Pk23 group 0 {
      M.i33.ch7
      M.N.i32.ch6
    }
    packet Pk24 group 0 {
      M.Aai34.ch28
      M.N.i32.ch24
      M.Aai34.ch28
    }
    packet Pk25 group 1 {
      M.Aai34.ch18
      M.N.i35.ch1
    }
    packet Pk26 id 52 group 1 {
      M.N.BBi31.ch30
      M.N.i35.ch16
    }
    packet Pk27 group 3 {
      M.N.i32.ch11
      M.N.i32.ch29
    }
    packet Pk28 id 56 group 0 {
      M.Aai34.ch17
      M.Aai34.ch5
    }
    packet Pk29 id 58 group 3 {
      M.i33.ch22
      M.i33.ch16
    }
    packet Pk30 id 60 group 2 {
      M.Aai34.ch25
      M.Aai34.ch10
    }
    packet Pk31 id 62 group 0 {
      M.N.BBi31.ch7
      M.N.BBi31.ch19
    }
    packet Pk32 group 1 {
      M.N.i35.ch25
      M.N.BBi31.ch14
    }
    packet Pk33 id 66 group 1 {
      M.N.i32.ch3
      M.N.i32.ch17
    }
  } omit {
    M.Aai34.ch19
    M.N.i32.ch26
    M.N.i35.ch5
    M.N.i32.ch0
    M.i33.ch14
    M.N.i35.ch0
    M.N.i32.ch12
    M.N.i32.ch20
    M.Aai34.ch15
    M.i33.ch9
    M.N.BBi31.ch5
    M.N.BBi31.ch13
    M.N.i35.ch20
    M.Aai34.ch12
    M.N.i32.ch27
    M.Aai34.ch2
    M.N.BBi31.ch27
    M.N.i35.ch8
    M.Aai34.ch7
    M.N.i32.ch5
    M.i33.ch18
    M.i33.ch28
    M.i33.ch26
    M.N.i35.ch28
    M.N.i32.ch1
    M.i33.ch24
    M.N.i32.ch7
    M.N.BBi31.ch32
    M.N.i32.ch13
    M.i33.ch12
    M.N.i35.ch13
    M.i33.ch19
    M.N.i35.ch19
    M.Aai34.ch23
    M.Aai34.ch29
    M.Aai34.ch21
    M.i33.ch6
    M.N.i32.ch23
    M.N.i32.ch30
    M.Aai34.ch31
    M.N.i35.ch14
    M.i33.ch17
    M.N.i35.ch29
    M.N.BBi31.ch9
    M.N.BBi31.ch29
    M.i33.ch20
    M.N.i35.ch9
    M.N.i35.ch2
    M.i33.ch11
    M.N.BBi31.ch22
    M.N.i32.ch10
    M.N.i32.ch2
    M.i33.ch8
    M.N.i32.ch8
    M.N.BBi31.ch8
    M.N.i35.ch12
    M.N.i35.ch26
    M.i33.ch1
    M.N.i35.ch30
    M.i33.ch0
    M.N.BBi31.ch11
    M.i33.ch25
    M.N.BBi31.ch1
    M.N.i32.ch16
    M.N.BBi31.ch4
    M.N.BBi31.ch20
    M.i33.ch27
    M.i33.ch10
    M.N.i32.ch22
    M.N.i32.ch21
    M.N.BBi31.ch28
    M.N.i35.ch23
    M.N.BBi31.ch23
    M.N.i35.ch6
    M.Aai34.ch1
    M.N.i35.ch4
    M.i33.ch4
    M.N.BBi31.ch12
  }
  telemetry packets PS2 {
    packet Pk0 group 0 {
      M.i33.ch16
      M.N.BBi31.ch5
    }
    packet Pk1 id 2 group 2 {
      M.N.i35.ch32
      M.N.i35.ch26
    }
    packet Pk2 id 4 group 2 {
      M.N.BBi31.ch9
      M.N.BBi31.ch18
    }
    packet Pk3 id 6 group 3 {
      M.N.i35.ch29
      M.Aai34.ch12
    }
    packet Pk4 id 8 group 0 {
      M.Aai34.ch29
      M.Aai34.ch0
    }
    packet Pk5 group 0 {
      M.N.BBi31.ch19
      M.Aai34.ch3
    }
    packet Pk6 group 1 {
      M.N.BBi31.ch20
      M.i33.ch10
    }
    packet Pk7 group 1 {
      M.N.i35.ch1
      M.N.i35.ch13
    }
    packet Pk8 id 16 group 2 {
      M.N.i35.ch4
      M.N.i32.ch16
    }
    packet Pk9 id 18 group 2 {
      M.N.i32.ch15
      M.i33.ch2
      M.N.i32.ch15
    }
    packet Pk10 id 20 group 0 {
      M.N.i35.ch15
      M.N.i32.ch32
    }
    packet Pk11 group 3 {
      M.i33.ch9
      M.N.BBi31.ch24
      M.i33.ch9
    }
    packet Pk12 id 24 group 2 {
      M.N.i32.ch10
      M.N.i35.ch17
    }
    packet Pk13 id 26 group 3 {
      M.i33.ch7
      M.i33.ch33
    }
    packet Pk14 id 28 group 1 {
      M.N.BBi31.ch0
    }
    packet Pk15 id 30 group 1 {
      M.Aai34.ch14
    }
    packet Pk16 group 3 {
      M.N.i32.ch3
    }
    packet Pk17 group 2 {
      M.N.i32.ch14
    }
    packet Pk18 id 36 group 2 {
      M.N.i32.ch8
    }
    packet Pk19 id 38 group 0 {
      M.N.i32.ch29
    }
    packet Pk20 id 40 group 1 {
      M.N.i35.ch5
      M.N.i35.ch5
    }
    packet Pk21 id 42 group 2 {
      M.N.BBi31.ch8
    }
    packet Pk22 group 2 {
      M.N.BBi31.ch4
    }
    packet Pk23 group 0 {
      M.N.i32.ch7
      M.N.i32.ch7
    }
    packet Pk24 group 1 {
      M.N.i35.ch2
      M.N.i35.ch2
    }
    packet Pk25 id 50 group 0 {
      M.N.i32.ch20
    }
    packet Pk26 id 52 group 2 {
      M.N.BBi31.ch2
      M.N.BBi31.ch2
    }
    packet Pk27 group 3 {
      M.N.BBi31.ch1
    }
    packet Pk28 id 56 group 1 {
      M.Aai34.ch9
    }
    packet Pk29 id 58 group 2 {
      M.N.i35.ch11
    }
    packet Pk30 id 60 group 3 {
      M.N.i32.ch2
    }
    packet Pk31 id 62 group 0 {
      M.N.BBi31.ch28
    }
    packet Pk32 id 64 group 1 {
      M.Aai34.ch13
    }
    packet Pk33 group 1 {
      M.i33.ch18
    }
  } omit {
    M.i33.ch5
    M.N.i32.ch5
    M.N.i35.ch9
    M.N.BBi31.ch31
    M.Aai34.ch32
    M.i33.ch29
    M.N.BBi31.ch25
    M.N.i32.ch22
    M.i33.ch19
    M.Aai34.ch8
    M.i33.ch32
    M.N.i35.ch31
    M.i33.ch25
    M.N.i32.ch12
    M.N.BBi31.ch3
    M.Aai34.ch22
    M.Aai34.ch11
    M.N.i32.ch25
    M.N.i35.ch21
    M.i33.ch6
    M.N.i32.ch26
    M.N.BBi31.ch6
    M.Aai34.ch16
    M.N.i32.ch1
    M.N.BBi31.ch22
    M.N.i32.ch0
    M.Aai34.ch10
    M.N.i35.ch8
    M.i33.ch21
    M.N.i35.ch10
    M.Aai34.ch24
    M.N.BBi31.ch14
    M.N.i32.ch31
    M.N.BBi31.ch10
    M.Aai34.ch30
    M.i33.ch3
    M.N.i35.ch18
    M.N.i35.ch20
    M.N.i32.ch4
    M.Aai34.ch26
    M.i33.ch11
    M.N.i35.ch16
    M.Aai34.ch4
    M.N.i32.ch9
    M.Aai34.ch7
    M.i33.ch15
    M.i33.ch0
    M.N.BBi31.ch30
    M.Aai34.ch28
    M.N.i35.ch6
    M.i33.ch24
    M.i33.ch12
    M.N.BBi31.ch16
    M.N.BBi31.ch29
    M.Aai34.ch18
    M.N.i32.ch23
    M.i33.ch22
    M.N.i32.ch11
    M.Aai34.ch20
    M.N.i35.ch12
    M.N.i32.ch6
    M.i33.ch26
    M.N.i32.ch18
    M.N.BBi31.ch26
    M.N.BBi31.ch33
    M.Aai34.ch6
    M.i33.ch28
    M.Aai34.ch31
    M.N.i35.ch24
    M.i33.ch20
    M.N.i35.ch7
    M.N.BBi31.ch11
    M.N.i32.ch30
    M.N.i32.ch17
    M.N.i35.ch25
    M.N.i32.ch21
    M.N.i35.ch22
    M.Aai34.ch15
    M.i33.ch1
    M.N.i35.ch0
    M.N.i35.ch23
    M.i33.ch13
    M.N.BBi31.ch27
    M.N.i32.ch13
    M.Aai34.ch23
    M.N.BBi31.ch12
    M.N.i32.ch28
    M.i33.ch23
    M.i33.ch8
    M.Aai34.ch21
    M.N.i35.ch28
    M.N.i35.ch3
    M.N.i32.ch19
    M.i33.ch14
    M.N.i32.ch27
    M.Aai34.ch5
    M.N.i35.ch14
    M.i33.ch17
    M.Aai34.ch2
    M.N.BBi31.ch23
    M.N.i35.ch19
    M.i33.ch30
    M.N.i35.ch27
    M.i33.ch31
    M.N.BBi31.ch13
    M.N.BBi31.ch32
    M.Aai34.ch19
    M.i33.ch4
    M.Aai34.ch1
    M.i33.ch27
    M.N.i35.ch30
    M.N.BBi31.ch15
    M.Aai34.ch25
    M.Aai34.ch27
    M.N.i32.ch24
    M.N.BBi31.ch7
    M.Aai34.ch17
    M.N.BBi31.ch21
    M.N.BBi31.ch17
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 3 {
      M.i33.ch32
      M.N.i35.ch23
    }
    packet Pk1 id 2 group 0 {
      M.Aai34.ch20
      M.N.i35.ch14
    }
    packet Pk2 group 2 {
      M.N.BBi31.ch26
      M.N.i32.ch26
    }
    packet Pk3 group 0 {
      M.Aai34.ch27
      M.N.i35.ch7
    }
    packet Pk4 group 1 {
      M.N.i32.ch9
      M.N.BBi31.ch11
    }
    packet Pk5 id 10 group 0 {
      M.i33.ch14
      M.N.i32.ch2
    }
    packet Pk6 group 1 {
      M.Aai34.ch4
      M.N.BBi31.ch30
    }
    packet Pk7 id 14 group 2 {
      M.Aai34.ch1
      M.Aai34.ch21
      M.Aai34.ch21
    }
    packet Pk8 group 3 {
      M.i33.ch26
      M.i33.ch21
    }
    packet Pk9 group 2 {
      M.N.i32.ch10
      M.N.BBi31.ch29
    }
    packet Pk10 id 20 group 3 {
      M.N.i35.ch12
    }
    packet Pk11 group 3 {
      M.Aai34.ch23
    }
  } omit {
    M.i33.ch12
    M.Aai34.ch10
    M.N.i32.ch24
    M.i33.ch8
    M.N.i32.ch22
    M.N.i35.ch25
    M.N.i32.ch13
    M.N.BBi31.ch2
    M.N.i35.ch5
    M.N.BBi31.ch9
    M.N.i32.ch1
    M.Aai34.ch24
    M.N.i32.ch25
    M.Aai34.ch29
    M.N.i32.ch30
    M.N.i35.ch1
    M.i33.ch33
    M.Aai34.ch9
    M.N.BBi31.ch16
    M.i33.ch22
    M.N.i35.ch20
    M.i33.ch1
    M.i33.ch24
    M.i33.ch15
    M.Aai34.ch0
    M.N.BBi31.ch3
    M.N.BBi31.ch6
    M.N.i32.ch11
    M.N.i32.ch32
    M.i33.ch3
    M.N.i35.ch24
    M.Aai34.ch32
    M.N.i32.ch14
    M.N.BBi31.ch31
    M.N.BBi31.ch22
    M.N.i35.ch2
    M.N.i32.ch15
    M.N.i35.ch29
    M.N.BBi31.ch10
    M.Aai34.ch6
    M.N.i32.ch27
    M.i33.ch18
    M.i33.ch16
    M.i33.ch9
    M.Aai34.ch31
    M.N.i35.ch22
    M.N.BBi31.ch0
    M.N.i35.ch8
    M.N.BBi31.ch8
    M.i33.ch23
    M.N.BBi31.ch28
    M.N.BBi31.ch19
    M.Aai34.ch3
    M.Aai34.ch12
    M.N.i35.ch30
    M.Aai34.ch14
    M.i33.ch31
    M.i33.ch17
    M.N.i32.ch28
    M.Aai34.ch11
    M.N.BBi31.ch23
    M.N.i32.ch29
    M.N.i35.ch32
    M.Aai34.ch28
    M.N.i35.ch26
    M.N.i35.ch4
    M.i33.ch13
    M.Aai34.ch7
    M.Aai34.ch8
    M.N.BBi31.ch1
    M.N.BBi31.ch7
    M.N.i35.ch0
    M.N.BBi31.ch15
    M.i33.ch4
    M.i33.ch27
    M.Aai34.ch2
    M.N.i32.ch8
    M.N.i35.ch17
    M.N.i32.ch23
    M.Aai34.ch30
    M.N.i35.ch28
    M.N.BBi31.ch12
    M.N.i35.ch11
    M.Aai34.ch19
    M.N.i32.ch19
    M.Aai34.ch16
    M.N.i35.ch19
    M.N.BBi31.ch13
    M.N.BBi31.ch4
    M.N.i35.ch10
    M.N.i35.ch18
    M.N.BBi31.ch25
    M.N.i35.ch9
    M.i33.ch25
    M.N.i32.ch5
    M.N.BBi31.ch17
    M.N.i35.ch27
    M.Aai34.ch18
    M.N.i32.ch18
    M.i33.ch19
    M.Aai34.ch26
    M.N.i35.ch31
    M.Aai34.ch13
    M.N.i32.ch3
    M.N.BBi31.ch32
    M.N.BBi31.ch14
    M.N.i35.ch16
    M.N.i32.ch16
    M.i33.ch28
    M.N.i32.ch21
    M.N.i32.ch17
    M.i33.ch29
    M.N.i32.ch7
    M.N.BBi31.ch27
    M.N.i32.ch12
    M.N.i32.ch6
    M.N.BBi31.ch18
    M.i33.ch10
    M.N.i32.ch31
    M.N.BBi31.ch33
    M.Aai34.ch22
    M.N.BBi31.ch20
    M.N.i35.ch13
    M.i33.ch30
    M.N.BBi31.ch5
    M.N.i35.ch15
    M.i33.ch20
    M.i33.ch2
    M.Aai34.ch17
    M.i33.ch11
    M.N.i32.ch20
    M.N.i32.ch4
    M.i33.ch6
    M.i33.ch0
    M.Aai34.ch25
    M.N.i35.ch3
    M.N.BBi31.ch21
    M.N.i35.ch21
    M.N.i35.ch6
    M.N.i32.ch0
    M.i33.ch7
    M.i33.ch5
    M.Aai34.ch15
    M.Aai34.ch5
    M.N.BBi31.ch24
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 3 {
      M.N.i35.ch7
    }
    packet Pk1 id 2 group 2 {
      M.N.i35.ch29
    }
    packet Pk2 id 4 group 1 {
      M.N.BBi31.ch28
    }
    packet Pk3 id 6 group 1 {
      M.N.i32.ch21
    }
    packet Pk4 group 2 {
      M.N.BBi31.ch20
    }
    packet Pk5 id 10 group 0 {
      M.N.i32.ch15
    }
    packet Pk6 group 1 {
      M.N.i32.ch23
    }
    packet Pk7 id 14 group 2 {
      M.N.BBi31.ch25
    }
    packet Pk8 id 16 group 0 {
      M.N.i32.ch30
    }
    packet Pk9 group 1 {
      M.N.BBi31.ch12
    }
    packet Pk10 id 20 group 0 {
      M.Aai34.ch29
    }
    packet Pk11 id 22 group 1 {
      M.Aai34.ch11
    }
    packet Pk12 id 24 group 2 {
      M.N.i35.ch23
    }
    packet Pk13 group 0 {
      M.i33.ch14
    }
    packet Pk14 id 28 group 0 {
      M.Aai34.ch14
      M.Aai34.ch14
    }
    packet Pk15 group 1 {
      M.i33.ch11
    }
    packet Pk16 group 3 {
      M.N.BBi31.ch11
    }
    packet Pk17 id 34 group 1 {
      M.N.i32.ch20
    }
    packet Pk18 group 2 {
      M.i33.ch21
    }
    packet Pk19 id 38 group 2 {
      M.N.i35.ch27
    }
    packet Pk20 group 0 {
      M.N.BBi31.ch6
    }
    packet Pk21 id 42 group 3 {
      M.N.BBi31.ch1
    }
    packet Pk22 id 44 group 0 {
      M.i33.ch5
    }
    packet Pk23 id 46 group 0 {
      M.i33.ch29
    }
    packet Pk24 id 48 group 2 {
      M.i33.ch14
    }
    packet Pk25 group 1 {
      
    }
    packet Pk26 group 2 {
      
    }
    packet Pk27 group 0 {
      
    }
    packet Pk28 id 56 group 3 {
      
    }
    packet Pk29 id 58 group 3 {
      
    }
    packet Pk30 group 3 {
      M.N.i32.ch15
    }
    packet Pk31 id 62 group 0 {
      M.N.i32.ch30
    }
    packet Pk32 group 1 {
      
    }
    packet Pk33 id 66 group 1 {
      
    }
  } omit {
    M.Aai34.ch23
    M.Aai34.ch6
    M.N.i32.ch9
    M.Aai34.ch31
    M.N.i35.ch8
    M.N.BBi31.ch32
    M.N.BBi31.ch24
    M.N.i35.ch19
    M.N.i32.ch26
    M.Aai34.ch28
    M.Aai34.ch25
    M.N.i35.ch12
    M.i33.ch23
    M.Aai34.ch12
    M.i33.ch20
    M.N.BBi31.ch2
    M.N.BBi31.ch33
    M.N.BBi31.ch17
    M.N.BBi31.ch8
    M.N.BBi31.ch4
    M.i33.ch31
    M.i33.ch13
    M.N.i35.ch10
    M.N.i32.ch18
    M.i33.ch6
    M.N.BBi31.ch0
    M.N.BBi31.ch16
    M.i33.ch10
    M.N.i32.ch11
    M.N.i32.ch25
    M.i33.ch8
    M.N.i32.ch13
    M.Aai34.ch16
    M.i33.ch2
    M.N.BBi31.ch7
    M.i33.ch28
    M.N.i32.ch0
    M.i33.ch22
    M.N.BBi31.ch5
    M.N.i32.ch17
    M.N.BBi31.ch14
    M.N.i35.ch21
    M.N.i35.ch3
    M.N.BBi31.ch18
    M.N.BBi31.ch26
    M.Aai34.ch20
    M.Aai34.ch18
    M.Aai34.ch24
    M.N.i32.ch6
    M.N.BBi31.ch13
    M.Aai34.ch3
    M.i33.ch1
    M.i33.ch16
    M.N.i35.ch4
    M.N.i35.ch22
    M.N.i35.ch31
    M.N.i32.ch2
    M.i33.ch26
    M.N.i32.ch5
    M.N.BBi31.ch23
    M.N.i35.ch9
    M.N.i32.ch3
    M.N.i35.ch14
    M.N.i32.ch27
    M.N.BBi31.ch30
    M.N.i32.ch16
    M.N.BBi31.ch21
    M.N.i35.ch32
    M.Aai34.ch13
    M.N.i35.ch2
    M.i33.ch9
    M.i33.ch27
    M.i33.ch3
    M.N.i32.ch4
    M.N.i32.ch14
    M.N.i32.ch19
    M.Aai34.ch8
    M.i33.ch7
    M.Aai34.ch2
    M.i33.ch33
    M.N.BBi31.ch10
    M.N.i32.ch29
    M.Aai34.ch21
    M.Aai34.ch1
    M.i33.ch17
    M.N.BBi31.ch19
    M.Aai34.ch5
    M.N.i35.ch25
    M.Aai34.ch22
    M.i33.ch24
    M.Aai34.ch4
    M.N.i32.ch28
    M.i33.ch15
    M.N.i32.ch32
    M.N.i35.ch11
    M.N.i32.ch10
    M.i33.ch0
    M.N.i35.ch0
    M.N.i35.ch18
    M.Aai34.ch32
    M.i33.ch32
    M.i33.ch30
    M.i33.ch19
    M.N.i35.ch15
    M.Aai34.ch15
    M.Aai34.ch27
    M.i33.ch4
    M.N.i32.ch1
    M.Aai34.ch7
    M.i33.ch12
    M.N.i32.ch24
    M.N.i32.ch7
    M.N.i32.ch8
    M.N.i32.ch31
    M.N.BBi31.ch27
    M.Aai34.ch9
    M.N.i35.ch26
    M.N.i35.ch28
    M.Aai34.ch10
    M.i33.ch25
    M.N.i35.ch20
    M.N.i35.ch17
    M.N.i35.ch5
    M.N.BBi31.ch3
    M.N.i35.ch30
    M.Aai34.ch30
    M.N.i35.ch24
    M.N.BBi31.ch31
    M.N.BBi31.ch15
    M.N.i32.ch12
    M.Aai34.ch0
    M.N.BBi31.ch22
    M.N.i35.ch6
    M.N.BBi31.ch9
    M.N.i32.ch22
    M.Aai34.ch19
    M.N.BBi31.ch29
    M.Aai34.ch17
    M.N.i35.ch16
    M.Aai34.ch26
    M.N.i35.ch1
    M.i33.ch18
    M.N.i35.ch13
  }
}
}
