module M {
struct BBS1 { f4: U8, f6: U64, f3: U64, f5: U32, f0: [1] U8, f1: U16, f2: I16 } default { f3 = 3, f6 = 1, f1 = 0, f2 = 2, f4 = 3, f0 = 2 }
}
struct S2 { f4: I32, f27: F64, f9: M.BBS1, f30: M.BBS1, f25: U32, f7: M.BBS1, f5: M.BBS1, f31: [2] M.BBS1, f32: M.BBS1, f2: I8, f13: U16, f1: F64, f10: F64, f20: U64, f22: F32, f14: F32, f0: I64, f26: U8, f3: F64, f24: I32, f23: U64, f12: I8, f8: I8, f29: [1] U32, f6: [2] F64, f16: U64, f15: I32, f17: F32, f28: I32, f11: U32, f19: I16, f18: I16, f21: [3] U8 }
module M {
constant c3 = { m12 = 2.5, m10 = 1, m23 = 2.5, m8 = 2.5, m4 = [1,2], m33 = "s", m18 = 2.5, m3 = 2.5, m17 = 2.5, m25 = "s", m22 = "s", m20 = true, m0 = 2.5, m30 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m1 = true, m24 = true, m31 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m11 = 2.5, m5 = 2.5, m14 = "s", m2 = true, m19 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m9 = "s", m27 = true, m7 = 1, m15 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m16 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m28 = 2.5, m26 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m13 = "s", m29 = "s", m21 = "s", m32 = "s", m6 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 } }
}
module M {
dictionary struct S4 { f0: I32, f1: S2 }
}
module K {
dictionary struct S5 { f7: I16, f6: M.S4, f8: I32, f4: [1] M.BBS1, f2: I64, f1: string, f0: I32, f3: S2, f5: M.S4 }
}
struct S6 { f4: I8, f13: [2] M.BBS1, f14: I32, f22: U64, f21: K.S5, f25: U32, f10: S2, f9: string size 37, f19: F64, f32: I64, f16: I16, f23: F32, f24: U64, f8: U16, f28: U16, f0: M.S4, f29: K.S5, f3: K.S5, f1: [1] K.S5, f7: U8, f15: M.S4, f20: [2] F64, f26: K.S5, f11: S2, f6: I8, f30: [1] U16, f31: U64, f12: [2] U16, f5: K.S5, f27: [3] M.BBS1, f2: U16, f17: I16, f18: U16 }
module K {
constant c7 = { m1 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m3 = true, m0 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m4 = 1, m2 = "s" }
}
module M {
struct S8 { f2: I16, f4: U64, f0: F32, f1: I32, f5: bool, f3: I16 }
}
module M {
array A9 = [8] bool
}
module M {
port AaP10(a0: M.BBS1, a1: I32, ref a2: S6)
}
module K {
port P11()
}
module M {
port P12(a0: U64, a1: U64, a2: M.BBS1)
}
module M {
port P13(a0: M.S8, a1: I64, a2: M.S4)
}
module M {
state machine SM14 {
  action a0
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 enter C1 else enter S0 }
  choice C1 { if g0 enter S0 else enter S0 }
  state S0 { on s1 enter C0
    on s0 do { a0 }
    on s2 if g0 enter C0 }
}
}
module M {
state machine SM15 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  initial enter S0
  choice C0 { if g0 enter C1 else enter C4 }
  choice C1 { if g0 enter C2 else enter C4 }
  choice C2 { if g0 enter C3 else do { a0, a1 } enter C3 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 do { a1, a1 } enter S0 else do { a2, a0 } enter S0 }
  state S0 { on s1 enter S1 }
  state S1 { on s3 enter S2
    on s2 do { a1 } enter S1 }
  state S2 { on s1 enter S3
    on s3 enter S6
    on s0 if g0 enter C4
    on s2 if g0 do { a1, a0 } enter C3 }
  state S3 { on s0 enter S4 }
  state S4 { on s1 do { a0, a2 } enter S5
    on s3 do { a0 } }
  state S5 { on s3 enter S6 }
  state S6 { on s2 do { a1, a1 } enter C0
    on s3 do { a0 } }
}
}
module M {
interface If16 {
  sync input port x0i0: M.P12
  sync input port x0i1: [1] K.P11
  guarded input port x0i2: [6] M.P12
  guarded input port x0i3: [2] M.P12
  guarded input port x0i4: [3] K.P11
  guarded input port x0i5: [2] K.P11
}
}
module K {
interface AaIf17 {
  output port x1o0: M.P12
  sync input port x1i1: [2] M.P13
  sync input port x1i2: [1] M.P12
  guarded input port x1i3: [6] M.AaP10
  output port x1o4: [3] M.AaP10
  guarded input port x1i5: [3] M.AaP10
  output port x1o6: [6] K.P11
  output port x1o7: [6] M.AaP10
  guarded input port x1i8: [6] M.AaP10
}
}
module K {
interface If18 {
  guarded input port x2i0: [6] M.AaP10
  output port x2o1: [2] M.AaP10
  output port x2o2: K.P11
  guarded input port x2i3: [2] M.P13
  output port x2o4: [2] M.P12
  sync input port x2i5: M.P13
  sync input port x2i6: [1] K.P11
  import K.AaIf17
}
}
module K {
interface If19 {
  guarded input port x3i0: M.P13
  output port x3o1: [6] M.AaP10
  output port x3o2: [2] M.P12
  output port x3o3: M.P12
  guarded input port x3i4: [6] M.AaP10
  guarded input port x3i5: [6] M.P12
  guarded input port x3i6: [3] M.AaP10
  guarded input port x3i7: K.P11
  sync input port x3i8: [6] M.P13
  guarded input port x3i9: [2] M.P13
  output port x3o10: M.AaP10
  guarded input port x3i11: [3] M.P13
  output port x3o12: [6] M.P12
  output port x3o13: [6] M.P13
  guarded input port x3i14: K.P11
  output port x3o15: [3] M.P12
  output port x3o16: M.P12
  import K.AaIf17
}
}
interface If20 {
  output port x4o0: [3] K.P11
  sync input port x4i1: M.P13
  output port x4o2: [6] M.P12
  output port x4o3: [2] M.P12
  guarded input port x4i4: [2] M.P13
  output port x4o5: M.P13
  output port x4o6: [2] M.P13
  guarded input port x4i7: [3] M.P13
  sync input port x4i8: [6] K.P11
  output port x4o9: M.AaP10
  guarded input port x4i10: [2] M.AaP10
  output port x4o11: M.P13
  sync input port x4i12: [3] M.AaP10
  guarded input port x4i13: [6] K.P11
  output port x4o14: [6] M.AaP10
  output port x4o15: [6] M.P12
  output port x4o16: [2] M.P13
}
module M {
active component AaC21 {
  telemetry port tlmOut
  command reg port cmdRegOut
  param set port prmSetOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  time get port timeGetOut
  event port eventOut
  param get port prmGetOut
  product send port productSendOut
  product request port productRequestOut
  command recv port cmdIn
  product get port productGetOut
  text event port textEventOut
  guarded input port pi0: K.P11
  output port po1: [2] K.P11
  output port po2: [1] K.P11
  output port po3: [1] M.P13
  sync input port pi4: [6] K.P11
  sync input port pi5: [1] K.P11
  guarded input port pi6: [3] K.P11
  async input port pi7: M.P13
  guarded input port pi8: M.P13
  async input port pi9: [1] M.P12
  output port po10: [3] M.AaP10
  output port po11: [6] M.P12
  output port po12: [6] M.AaP10
  output port po13: [2] M.P13
  async input port pi14: [2] M.AaP10
  guarded input port pi15: M.P12
  output port po16: M.AaP10
  async input port pi17: M.P13
  output port po18: K.P11
  output port po19: M.P12
  output port po20: [2] M.P12
  async input port pi21: [3] K.P11
  async input port pi22: K.P11
  async input port pi23: M.P13
  output port po24: [1] M.P12
  output port po25: [3] M.P13
  output port po26: M.P13
  guarded input port pi27: [2] M.P12
  async input port pi28: [1] M.P12
  sync input port pi29: [2] M.AaP10
  sync input port pi30: [3] M.P13
  sync input port pi31: [1] K.P11
  output port po32: M.AaP10
  import K.AaIf17
  telemetry ch0: bool id 0x0 update on change
  telemetry ch1: S6 update on change
  telemetry ch2: F32
  telemetry ch3: F64 update on change
  telemetry ch4: I8 id 0xC update on change
  telemetry ch5: I16 id 0xF
  telemetry ch6: I32 id 0x12 update on change
  telemetry ch7: M.BBS1 id 0x15
  telemetry ch8: S6 update on change
  event ev0(a0: I16) severity diagnostic id 0x0 format "e {}"
  async command cmd0(a0: U16, a1: I64)
  async command cmd1(a0: U32)
  guarded command cmd2(a0: M.S4)
  sync command cmd3(a0: F64, a1: U64)
  async command cmd4()
  param prm0: I16 default 1 id 0x0
  param prm1: U16 default 1 id 0x3
  param prm2: I8 default 1
  param prm3: U8 default 1
  param prm4: U16 default 1
  param prm5: I64 default 1 id 0xF
  param prm6: U32 default 1 id 0x12
  param prm7: F64 default 1 id 0x15
  param prm8: I16 default 1
  param prm9: U32 default 1
  param prm10: F64 default 1 id 0x1E
  param prm11: F64 default 1 id 0x21
  param prm12: I8 default 1
  param prm13: F64 default 1
  param prm14: U8 default 1
  param prm15: U8 default 1 id 0x2D
  param prm16: I8 default 1
  product record rec0: U64
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4
  internal port ip0()
  internal port ip1()
  internal port ip2(a0: K.S5)
  internal port ip3(a0: M.A9)
  internal port ip4()
  internal port ip5()
  internal port ip6(a0: K.S5)
  internal port ip7()
  internal port ip8(a0: S6, a1: F32)
  state machine instance smi0: M.SM15
}
}
module M {
module N {
queued component C22 {
  time get port timeGetOut
  event port eventOut
  telemetry port tlmOut
  param set port prmSetOut
  product send port productSendOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  product request port productRequestOut
  param get port prmGetOut
  product get port productGetOut
  command resp port cmdResponseOut
  text event port textEventOut
  command recv port cmdIn
  async input port pi0: M.P13
  output port po1: [2] K.P11
  output port po2: [2] M.P13
  output port po3: K.P11
  output port po4: [3] K.P11
  output port po5: [3] M.P13
  output port po6: [2] M.AaP10
  async input port pi7: [3] M.P13
  async input port pi8: [2] M.P12
  output port po9: [2] M.AaP10
  sync input port pi10: [2] K.P11
  output port po11: [6] M.AaP10
  output port po12: M.P12
  sync input port pi13: [3] K.P11
  sync input port pi14: [2] M.P12
  guarded input port pi15: M.P12
  async input port pi16: [6] M.AaP10
  async input port pi17: [1] M.P12
  output port po18: K.P11
  async input port pi19: [6] M.P12
  async input port pi20: [1] M.P13
  output port po21: [1] K.P11
  guarded input port pi22: [3] M.P13
  guarded input port pi23: [3] M.P12
  guarded input port pi24: [6] M.P13
  output port po25: M.P13
  output port po26: K.P11
  output port po27: [2] M.P12
  output port po28: [3] K.P11
  guarded input port pi29: [2] K.P11
  output port po30: [3] K.P11
  sync input port pi31: [2] M.P13
  sync input port pi32: [6] M.AaP10
  telemetry ch0: I32 update on change
  telemetry ch1: I32 id 0x3 update on change
  telemetry ch2: F32 id 0x6 update on change
  telemetry ch3: U8 id 0x9 update on change
  telemetry ch4: U8 id 0xC update on change
  telemetry ch5: M.S8 id 0xF update on change
  telemetry ch6: U8 update on change
  telemetry ch7: M.A9 update on change
  telemetry ch8: M.BBS1
  telemetry ch9: M.BBS1 id 0x1B
  telemetry ch10: F64
  telemetry ch11: I32 id 0x21 update on change
  telemetry ch12: I32
  telemetry ch13: F64 update on change
  telemetry ch14: U64 id 0x2A
  telemetry ch15: F64
  telemetry ch16: U32 id 0x30 update on change
  telemetry ch17: S2 id 0x33
  telemetry ch18: I8 id 0x36 update on change
  telemetry ch19: K.S5 id 0x39 update on change
  telemetry ch20: K.S5
  telemetry ch21: U16 id 0x3F update on change
  telemetry ch22: I32
  telemetry ch23: U16 id 0x45
  telemetry ch24: I8 id 0x48 update on change
  telemetry ch25: F32
  telemetry ch26: I64 update on change
  telemetry ch27: string size 6 id 0x51 update on change
  telemetry ch28: M.A9 id 0x54
  telemetry ch29: I8
  telemetry ch30: S2 update on change
  telemetry ch31: U32 update on change
  telemetry ch32: M.S8 id 0x60
  event ev0(a0: S2, a1: U32) severity activity high id 0x0 format "e {} {}"
  event ev1() severity activity high format "e"
  event ev2(a0: K.S5, a1: I8) severity warning low format "e {} {}"
  event ev3(a0: F32, a1: I32) severity warning low id 0x9 format "e {} {}"
  event ev4(a0: U8, a1: S6) severity warning low format "e {} {}"
  event ev5(a0: S2) severity warning low id 0xF format "e {}"
  sync command cmd0(a0: S2, a1: S6)
  sync command cmd1(a0: U16, a1: M.S4)
  sync command cmd2(a0: I32)
  async command cmd3(a0: S6, a1: string size 37)
  guarded command cmd4()
  async command cmd5()
  param prm0: U32 default 1 id 0x0
  param prm1: U64 default 1
  param prm2: I32 default 1 id 0x6
  param prm3: I64 default 1 id 0x9
  product record rec0: M.S8
  product record rec1: M.S8
  product record rec2: I64 array
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  state machine instance smi0: M.SM14
  state machine instance smi1: M.SM14
  state machine instance smi2: M.SM14
  state machine instance smi3: M.SM14
  state machine instance smi4: M.SM15
}
}
}
module M {
module N {
passive component BBC23 {
  param get port prmGetOut
  product send port productSendOut
  product request port productRequestOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  time get port timeGetOut
  param set port prmSetOut
  sync product recv port productRecvIn
  product get port productGetOut
  text event port textEventOut
  telemetry port tlmOut
  event port eventOut
  command recv port cmdIn
  sync input port pi0: K.P11
  output port po1: M.P12
  sync input port pi2: [2] K.P11
  sync input port pi3: [3] M.P12
  guarded input port pi4: [6] M.AaP10
  import If20
  import M.If16
  telemetry ch0: S2 id 0x0 update on change
  telemetry ch1: F32
  telemetry ch2: I8 update on change
  telemetry ch3: K.S5 id 0x9
  telemetry ch4: U8 id 0xC
  telemetry ch5: U16
  telemetry ch6: F64 id 0x12 update on change
  telemetry ch7: I32
  telemetry ch8: M.BBS1 id 0x18
  telemetry ch9: U8 id 0x1B
  telemetry ch10: F32 id 0x1E update on change
  telemetry ch11: S2 id 0x21 update on change
  event ev0(a0: S6, a1: F32) severity diagnostic id 0x0 format "e {} {}"
  event ev1(a0: K.S5) severity warning low format "e {}"
  event ev2(a0: I16, a1: F32) severity warning low id 0x6 format "e {} {}"
  event ev3(a0: K.S5) severity diagnostic format "e {}"
  event ev4(a0: U64) severity diagnostic format "e {}"
  event ev5() severity warning low format "e"
  event ev6(a0: M.S4, a1: K.S5) severity activity high id 0x12 format "e {} {}"
  event ev7() severity warning low id 0x15 format "e"
  event ev8(a0: S2) severity diagnostic id 0x18 format "e {}"
  event ev9(a0: I32) severity activity high format "e {}"
  event ev10() severity activity high id 0x1E format "e"
  event ev11() severity warning low id 0x21 format "e"
  guarded command cmd0(a0: M.S4, a1: S2)
  guarded command cmd1()
  sync command cmd2()
  sync command cmd3(a0: I64, a1: M.S4)
  sync command cmd4()
  param prm0: F64 default 1
  param prm1: U64 default 1 id 0x3
  product record rec0: S6 id 0x0
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12
  product container cont13
  product container cont14
  product container cont15
  product container cont16
  product container cont17
  product container cont18
  product container cont19
  product container cont20
  product container cont21 id 0x3F
  product container cont22 id 0x42
  product container cont23 id 0x45
  product container cont24
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28
  product container cont29 id 0x57
  product container cont30 id 0x5A
  product container cont31
  product container cont32 id 0x60
}
}
}
active component C24 {
  command recv port cmdIn
  param get port prmGetOut
  param set port prmSetOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  telemetry port tlmOut
  product request port productRequestOut
  product get port productGetOut
  sync product recv port productRecvIn
  product send port productSendOut
  time get port timeGetOut
  command reg port cmdRegOut
  event ev4(a0: S6, a1: I16) severity activity high format "e {} {}"
  product record rec6: S6 array
  output port po4: [6] M.P13
  async command cmd9()
  import If20
  internal port ip0(a0: M.S4, a1: I8)
  product record rec4: M.S4 array
  event ev2(a0: I16, a1: K.S5) severity diagnostic format "e {} {}"
  sync command cmd16(a0: M.A9)
  guarded command cmd4()
  output port po3: [1] M.AaP10
  param prm0: F32 default 1
  telemetry ch1: I8 update on change
  guarded command cmd30(a0: U16, a1: F64)
  async input port pi6: [3] M.AaP10
  sync input port pi2: [2] M.P12
  import K.AaIf17
  product record rec2: S6
  async command cmd23(a0: M.A9, a1: M.A9)
  product container cont4
  sync command cmd0()
  sync input port pi7: [2] M.P12
  product record rec3: K.S5
  event ev0(a0: I32, a1: K.S5) severity diagnostic format "e {} {}"
  sync command cmd2()
  event ev3() severity activity high format "e"
  param prm1: F32 default 1
  guarded command cmd28()
  product record rec1: S2
  state machine instance smi3: M.SM15
  product record rec5: M.BBS1
  state machine instance smi1: M.SM14
  product container cont2
  product record rec8: U64 array
  event ev6(a0: M.A9) severity diagnostic format "e {}"
  async command cmd15(a0: F32)
  telemetry ch4: F64 update on change
  async command cmd8(a0: I8)
  internal port ip4(a0: F64)
  guarded command cmd24(a0: S6, a1: I16)
  product record rec0: M.S8
  guarded command cmd26()
  async command cmd1(a0: I8)
  telemetry ch2: M.S4
  internal port ip3(a0: M.S4, a1: K.S5)
  output port po1: [1] M.AaP10
  async command cmd14(a0: M.A9, a1: F64)
  product container cont0
  guarded command cmd22()
  sync command cmd20(a0: K.S5)
  async command cmd27(a0: M.A9, a1: F64)
  internal port ip1(a0: I8, a1: M.S4)
  sync command cmd29()
  async command cmd17()
  event ev5() severity activity high format "e"
  guarded command cmd3()
  async command cmd18(a0: F32, a1: M.S4)
  async command cmd10(a0: U8, a1: bool)
  guarded input port pi0: [2] M.P12
  guarded command cmd25(a0: M.A9, a1: bool)
  state machine instance smi5: M.SM14
  guarded command cmd21()
  async command cmd11(a0: S6, a1: K.S5)
  telemetry ch3: I8 update on change
  event ev1(a0: string size 21) severity activity high format "e {}"
  state machine instance smi4: M.SM15
  async command cmd5(a0: U32, a1: M.BBS1)
  product container cont5
  product container cont1
  state machine instance smi2: M.SM14
  state machine instance smi0: M.SM15
  telemetry ch0: U8
  async command cmd7(a0: F32, a1: I32)
  product container cont6
  async command cmd12()
  async command cmd13()
  product record rec7: M.S8
  product container cont3
  guarded command cmd31(a0: M.S4)
  sync input port pi8: [2] M.AaP10
  guarded command cmd6(a0: string size 8, a1: M.A9)
  async command cmd19()
  internal port ip2(a0: M.S8, a1: U64)
  sync command cmd32(a0: U64)
  output port po5: K.P11
}
module K {
passive component C25 {
  text event port textEventOut
  event port eventOut
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  param set port prmSetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  product get port productGetOut
  product send port productSendOut
  product request port productRequestOut
  command recv port cmdIn
  sync product recv port productRecvIn
  output port po0: M.P12
  output port po1: M.P13
  output port po2: [6] M.P12
  guarded input port pi3: M.P13
  output port po4: [3] M.P12
  output port po5: [2] M.AaP10
  guarded input port pi6: [2] M.AaP10
  output port po7: [3] M.P12
  output port po8: M.AaP10
  output port po9: K.P11
  output port po10: [6] M.P12
  output port po11: [6] M.P12
  import If20
  import K.If19
  event ev0() severity diagnostic format "e"
  event ev1(a0: U64, a1: M.S8) severity diagnostic id 0x3 format "e {} {}"
  event ev2(a0: M.A9, a1: M.S8) severity warning low id 0x6 format "e {} {}"
  event ev3(a0: M.S4, a1: K.S5) severity warning low format "e {} {}"
  event ev4(a0: F32, a1: M.S4) severity warning low format "e {} {}"
  event ev5(a0: bool, a1: M.S8) severity activity high id 0xF format "e {} {}"
  event ev6(a0: M.A9) severity warning low format "e {}"
  event ev7(a0: S6, a1: F64) severity diagnostic format "e {} {}"
  event ev8() severity activity high format "e"
  event ev9(a0: S6, a1: M.BBS1) severity activity high id 0x1B format "e {} {}"
  event ev10(a0: U32) severity warning low id 0x1E format "e {}"
  event ev11(a0: I16) severity diagnostic format "e {}"
  event ev12(a0: M.S8) severity activity high format "e {}"
  event ev13(a0: M.A9, a1: M.BBS1) severity warning low id 0x27 format "e {} {}"
  event ev14() severity activity high id 0x2A format "e"
  event ev15(a0: M.BBS1) severity warning low format "e {}"
  event ev16() severity diagnostic id 0x30 format "e"
  event ev17() severity diagnostic format "e"
  event ev18() severity diagnostic id 0x36 format "e"
  event ev19(a0: U16, a1: S6) severity diagnostic format "e {} {}"
  event ev20(a0: M.S8) severity activity high id 0x3C format "e {}"
  event ev21(a0: S2, a1: I32) severity diagnostic id 0x3F format "e {} {}"
  event ev22(a0: I8, a1: bool) severity activity high id 0x42 format "e {} {}"
  event ev23(a0: M.S8) severity diagnostic format "e {}"
  event ev24(a0: S2) severity diagnostic format "e {}"
  event ev25() severity warning low format "e"
  event ev26(a0: K.S5) severity activity high format "e {}"
  event ev27(a0: M.A9) severity activity high format "e {}"
  event ev28(a0: M.A9) severity activity high id 0x54 format "e {}"
  event ev29() severity diagnostic format "e"
  event ev30(a0: M.S8) severity diagnostic id 0x5A format "e {}"
  event ev31(a0: S2) severity warning low format "e {}"
  event ev32(a0: M.S4, a1: F32) severity diagnostic id 0x60 format "e {} {}"
  guarded command cmd0()
  param prm0: I64 default 1 id 0x0
  param prm1: F64 default 1
  param prm2: I16 default 1 id 0x6
  product record rec0: bool
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5 id 0xF
  product container cont6
  product container cont7
  product container cont8 id 0x18
  product container cont9
  product container cont10
  product container cont11
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18
  product container cont19 id 0x39
  product container cont20 id 0x3C
  product container cont21
  product container cont22
  product container cont23
  product container cont24
  product container cont25
  product container cont26
  product container cont27
  product container cont28 id 0x54
  product container cont29
  product container cont30 id 0x5A
  product container cont31
  product container cont32
}
}
module M {
instance i26: M.N.BBC23 base id 0x10000
}
module M {
instance Aai27: K.C25 base id 0x20000
}
module M {
instance i28: C24 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module M {
instance i29: C24 base id 0x40000 queue size 10 stack size 1024 priority 5
}
module M {
instance i30: C24 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module K {
instance i31: M.N.C22 base id 0x60000 queue size 10
}
module M {
instance i32: M.N.BBC23 base id 0x70000
}
module M {
instance i33: M.N.C22 base id 0x80000 queue size 10
}
module M {
module N {
instance i34: M.AaC21 base id 0x90000 queue size 10 stack size 1024 priority 5
}
}
module K {
instance i35: M.N.C22 base id 0xA0000 queue size 10
}
module M {
instance i36: K.C25 base id 0xB0000
}
module M {
module N {
instance i37: M.AaC21 base id 0xC0000 queue size 10 stack size 1024 priority 5
}
}
instance BBi38: K.C25 base id 0xD0000
module M {
instance i39: M.N.C22 base id 0xE0000 queue size 10
}
module K {
instance i40: M.N.BBC23 base id 0xF0000
}
module M {
module N {
instance i41: M.N.BBC23 base id 0x100000
}
}
module M {
instance Aai42: C24 base id 0x110000 queue size 10 stack size 1024 priority 5
}
instance i43: K.C25 base id 0x120000
module M {
module N {
instance i44: C24 base id 0x130000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i45: C24 base id 0x140000 queue size 10 stack size 1024 priority 5
}
module M {
instance i46: M.N.BBC23 base id 0x150000
}
module M {
instance i47: M.N.C22 base id 0x160000 queue size 10
}
module M {
instance i48: K.C25 base id 0x170000
}
module M {
instance i49: M.N.C22 base id 0x180000 queue size 10
}
instance i50: C24 base id 0x190000 queue size 10 stack size 1024 priority 5
include "inc.fppi"
module M {
instance BBi52: M.N.C22 base id 0x1B0000 queue size 10
}
module M {
instance i53: M.N.BBC23 base id 0x1C0000
}
module K {
instance i54: C24 base id 0x1D0000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i55: K.C25 base id 0x1E0000
}
}
module M {
instance i56: M.N.BBC23 base id 0x1F0000
}
module M {
instance i57: C24 base id 0x200000 queue size 10 stack size 1024 priority 5
}
module M {
instance i58: M.N.C22 base id 0x210000 queue size 10
}
module M {
instance i59: C24 base id 0x220000 queue size 10 stack size 1024 priority 5
}
deployment topology Top60 {
  instance M.i46
  instance M.i48
  instance M.i26
  instance M.N.i44
  instance M.N.i37
  instance M.BBi52
  instance M.i28
  instance M.i45
  instance M.N.i34
  instance M.i36
  instance M.i32
  instance M.i33
  instance M.Aai27
  instance i43
  instance M.i59
  instance M.N.i55
  instance M.i30
  instance M.i51
  instance M.i57
  instance M.i56
  instance K.i40
  instance M.Aai42
  instance K.i54
  instance M.N.i41
  instance BBi38
  instance K.i35
  instance M.i29
  instance M.i58
  instance M.i39
  instance M.i53
  instance M.i47
  instance M.i49
  instance K.i31
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  text event connections instance Fx.txtLog
  connections G0 {
    M.i29.x4o2[0] -> M.i45.x1i2
    M.i45.x4o15 -> M.i45.pi2[0]
    M.i53.x4o3[0] -> M.i33.pi19[2]
    M.i36.x3o10[0] -> M.Aai42.x1i5
    M.i48.x1o4[0] -> M.N.i55.x4i10
    M.i46.x4o14 -> M.N.i41.pi4[5]
    M.Aai27.x1o6 -> M.i49.pi10
    M.Aai27.x4o5 -> M.i32.x4i7
    M.BBi52.po25[0] -> i43.pi3[0]
    M.i28.po4 -> M.BBi52.pi24[5]
    M.BBi52.po4 -> M.i33.pi10
    K.i40.po1 -> M.i59.pi7
    M.i56.x4o14 -> M.i59.pi6[2]
    M.i26.po1[0] -> M.i49.pi19[0]
    M.N.i41.x4o0[0] -> M.BBi52.pi29
    M.i59.x1o4[0] -> M.i36.x4i12[2]
    M.i56.x4o14 -> M.i30.pi8
    M.i36.po5 -> K.i40.x4i12
    M.i49.po5[0] -> M.i28.x1i1
    K.i54.x1o7[0] -> M.i28.pi8
    M.Aai27.x3o12 -> M.i57.pi0
    M.Aai27.x1o0 -> i43.x1i2[0]
    M.N.i55.x4o3[0] -> BBi38.x1i2
    M.N.i34.po10 -> M.N.i37.pi14
    K.i31.po1[0] -> M.i46.x0i4[0]
    M.Aai42.po4[0] -> M.N.i37.x1i1[1]
    M.i58.po5[0] -> K.i35.pi7
    M.i58.po21[0] -> M.i53.x4i8
    M.Aai42.x4o15[0] -> M.i58.pi15
    M.N.i34.x1o6[0] -> M.i56.x4i13
    M.N.i37.po24 -> M.N.i41.x0i2[3]
    M.i45.x4o14 -> BBi38.x3i6[0]
    BBi38.po5[0] -> M.i30.x1i5[0]
  }
  connections G1 {
    M.N.i44.x4o11[0] -> M.i49.pi31[1]
    M.i57.x1o6[0] -> M.N.i37.pi22[0]
    M.N.i41.x4o9 -> M.Aai42.x1i5[0]
    M.BBi52.po11 -> BBi38.x4i12
    M.N.i55.x3o13 -> i43.x4i7
    M.i29.po1[0] -> M.i30.x4i12
    M.i58.po25 -> M.i39.pi31[1]
    M.Aai27.x4o6 -> M.Aai27.x3i11
    M.i30.x4o5 -> K.i31.pi0
    BBi38.x3o1[0] -> K.i40.pi4
    M.i48.po11[0] -> M.i57.pi0
    M.i32.x4o11 -> i43.x3i9[1]
    M.N.i44.po4 -> M.i48.x4i7
    M.i32.x4o16[0] -> M.i30.x4i1[0]
    M.i26.x4o2[0] -> M.i36.x3i5[1]
    M.N.i44.x4o3 -> K.i40.x0i0
    M.i47.po6[0] -> M.N.i34.pi29[1]
    M.N.i37.po10 -> M.i45.x4i10[1]
    M.i39.po2[0] -> M.i36.x3i9
    K.i40.x4o6[0] -> M.i48.x1i1
    M.i46.po1 -> M.i28.pi2[1]
    M.i51.po9[0] -> M.i57.pi8[0]
    M.i57.po4 -> M.i57.x1i1[1]
    M.N.i44.po5 -> K.i54.x4i8
    M.i29.x4o6[0] -> M.i39.pi0[0]
    M.i39.po5 -> M.i33.pi0[0]
    M.i36.x1o6 -> M.i30.x4i8
    M.i30.po4[0] -> BBi38.x3i8
    M.i57.x4o6 -> M.i46.x4i1[0]
    M.i46.x4o15 -> M.i49.pi15[0]
    K.i35.po4 -> M.i32.pi2[1]
  }
  connections G2 {
    M.i39.po5 -> M.i49.pi22
    M.i30.po1 -> M.i57.x4i12[2]
    BBi38.x4o3 -> M.i30.pi0
    M.i32.x4o6 -> M.i49.pi0[0]
    M.i47.po5[0] -> M.N.i55.x3i9
    M.i49.po26[0] -> K.i31.pi13
    M.i32.x4o0 -> M.i47.pi29
    M.i30.po5 -> M.i47.pi13[2]
    M.i51.po9[1] -> M.Aai27.x4i12[0]
    M.i49.po11[0] -> BBi38.x4i12[2]
    M.i51.po6[0] -> M.i57.x1i3[2]
    K.i40.x4o5 -> M.N.i37.pi8[0]
    K.i35.po26 -> i43.x3i7
    M.N.i55.x4o2 -> M.N.i37.pi15
    M.i28.x4o6 -> M.i57.x1i1
    M.i39.po26 -> M.i56.pi0[0]
    M.i53.x4o16[0] -> K.i40.x4i1
    M.i47.po28[0] -> M.N.i44.x4i13
    M.i49.po3 -> M.N.i41.x4i8
    M.BBi52.po3[0] -> M.i53.x0i1
    M.i28.x1o7 -> M.i39.pi16
    M.i49.po12[0] -> M.N.i44.pi0
    M.i39.po4[0] -> M.Aai27.x4i13
    i43.po9[0] -> M.i56.x0i1[0]
    M.i51.po30 -> M.BBi52.pi29[0]
    i43.x3o2 -> K.i35.pi19
    M.i49.po18[0] -> M.i56.pi2[1]
    K.i40.x4o11 -> M.BBi52.pi24[3]
    M.i47.po26 -> M.i36.x3i14[0]
    M.i39.po3 -> i43.x3i7[0]
    M.N.i55.po4 -> M.i47.pi23
  }
  connections G3 {
    M.i59.po4[0] -> M.i57.x4i1
    M.i39.po25 -> M.i58.pi22
    K.i40.x4o14[0] -> M.i47.pi32[3]
    M.N.i34.po1[0] -> M.i28.x4i13[3]
    K.i31.po3[0] -> M.N.i44.x4i8[5]
    BBi38.x4o0 -> M.i48.x4i8[1]
    M.i49.po2[0] -> BBi38.x3i0[0]
    M.i58.po6 -> K.i54.x4i12[1]
    K.i31.po25 -> M.i59.x4i1[0]
    M.i56.po1[0] -> M.i57.pi0[1]
    M.i59.x4o5[0] -> M.N.i55.x4i4[1]
    M.N.i34.po1[1] -> M.i58.pi29
  }
  connections G4 {
    M.i59.po1 -> M.i29.pi6
    M.i30.po4 -> M.Aai27.x4i7[1]
    K.i35.po11[0] -> M.i39.pi32[1]
    M.i48.po10[0] -> M.N.i44.pi2
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.i45.ch1
      M.i56.ch9
      M.i58.ch23
    }
    packet Pk1 id 2 group 1 {
      K.i35.ch32
      M.N.i41.ch10
      M.i47.ch6
    }
    packet Pk2 id 4 group 3 {
      M.BBi52.ch11
      M.i51.ch18
      M.i47.ch31
      M.i47.ch31
    }
    packet Pk3 group 1 {
      M.i59.ch0
      M.i26.ch5
      M.i26.ch10
    }
    packet Pk4 group 3 {
      M.i53.ch8
      M.i49.ch8
      M.i51.ch11
    }
    packet Pk5 group 1 {
      K.i40.ch2
      M.i30.ch3
      M.i49.ch28
    }
    packet Pk6 id 12 group 0 {
      M.i53.ch3
      M.i56.ch8
      M.i33.ch13
      M.i56.ch8
    }
    packet Pk7 id 14 group 1 {
      M.i39.ch21
      M.i33.ch12
      M.BBi52.ch7
    }
    packet Pk8 group 2 {
      M.i56.ch1
      M.i29.ch2
      M.i49.ch32
    }
    packet Pk9 group 1 {
      M.i58.ch5
      M.i47.ch19
      M.i32.ch10
    }
    packet Pk10 group 2 {
      M.N.i41.ch6
      M.BBi52.ch0
      M.i53.ch11
    }
    packet Pk11 group 3 {
      K.i31.ch8
      K.i35.ch26
      K.i54.ch3
    }
    packet Pk12 id 24 group 3 {
      M.i58.ch15
      M.N.i41.ch4
      K.i31.ch4
    }
    packet Pk13 id 26 group 1 {
      M.i53.ch5
      K.i31.ch17
      M.BBi52.ch2
    }
    packet Pk14 group 2 {
      M.i56.ch3
      M.i58.ch18
      M.i32.ch7
    }
    packet Pk15 group 3 {
      M.i58.ch0
      M.i33.ch29
      K.i35.ch16
    }
    packet Pk16 group 3 {
      M.i51.ch19
      M.BBi52.ch30
      M.BBi52.ch24
    }
    packet Pk17 group 3 {
      M.i47.ch27
      M.N.i34.ch1
      M.i45.ch0
    }
    packet Pk18 id 36 group 0 {
      M.BBi52.ch9
      M.i29.ch4
      M.i49.ch2
    }
    packet Pk19 id 38 group 3 {
      M.i39.ch32
      M.i51.ch17
      M.i47.ch16
    }
    packet Pk20 id 40 group 1 {
      K.i35.ch18
      M.i26.ch8
      M.i58.ch17
    }
    packet Pk21 id 42 group 2 {
      M.i58.ch7
      K.i31.ch9
    }
    packet Pk22 id 44 group 0 {
      M.i47.ch22
      M.i33.ch7
    }
    packet Pk23 group 2 {
      M.i39.ch14
      K.i35.ch12
      K.i35.ch12
    }
    packet Pk24 group 2 {
      K.i31.ch26
      M.N.i41.ch9
    }
    packet Pk25 group 0 {
      K.i31.ch6
      K.i35.ch19
      K.i35.ch19
    }
    packet Pk26 id 52 group 2 {
      M.i46.ch3
      M.i56.ch5
    }
    packet Pk27 group 1 {
      M.i51.ch12
      M.i46.ch4
    }
    packet Pk28 id 56 group 2 {
      K.i31.ch20
      M.i33.ch23
    }
    packet Pk29 id 58 group 3 {
      M.i49.ch6
      M.i33.ch14
    }
    packet Pk30 id 60 group 1 {
      M.BBi52.ch18
      M.BBi52.ch16
    }
    packet Pk31 id 62 group 0 {
      M.N.i34.ch6
      M.i49.ch15
    }
    packet Pk32 id 64 group 0 {
      M.i33.ch2
      M.i56.ch2
    }
  } omit {
    M.i39.ch30
    M.i28.ch1
    M.Aai42.ch2
    M.i49.ch25
    M.i47.ch17
    M.i39.ch11
    M.i57.ch2
    M.i56.ch11
    K.i31.ch7
    M.i51.ch26
    M.BBi52.ch19
    M.i32.ch6
    M.i58.ch2
    K.i40.ch9
    M.i39.ch0
    M.BBi52.ch20
    M.i51.ch1
    M.BBi52.ch1
    M.i33.ch18
    M.i39.ch13
    M.i51.ch21
    K.i31.ch16
    K.i31.ch12
    M.N.i41.ch8
    M.BBi52.ch25
    M.i39.ch27
    M.i51.ch7
    M.i33.ch32
    M.i32.ch11
    M.i53.ch9
    M.i33.ch11
    M.i47.ch11
    M.i47.ch24
    M.N.i34.ch0
    M.i33.ch9
    M.i33.ch26
    K.i35.ch13
    K.i35.ch17
    K.i54.ch0
    M.i47.ch0
    M.i39.ch15
    K.i35.ch1
    M.i57.ch1
    M.i49.ch16
    M.i26.ch1
    M.i51.ch13
    M.BBi52.ch5
    M.i32.ch9
    M.i51.ch22
    K.i54.ch2
    M.i47.ch13
    M.N.i37.ch2
    K.i31.ch14
    M.i32.ch2
    M.i33.ch15
    M.i39.ch29
    M.i33.ch16
    M.i49.ch18
    K.i35.ch25
    M.i33.ch21
    M.i33.ch19
    M.BBi52.ch10
    K.i40.ch6
    M.i49.ch24
    M.i49.ch20
    M.i58.ch16
    K.i54.ch1
    M.i39.ch3
    M.N.i37.ch4
    M.i47.ch18
    M.i59.ch2
    M.i32.ch5
    K.i35.ch10
    M.BBi52.ch8
    M.i59.ch1
    M.i26.ch7
    M.N.i34.ch5
    M.i30.ch4
    M.i58.ch24
    M.i46.ch10
    M.i28.ch2
    M.N.i34.ch8
    M.N.i41.ch5
    M.i58.ch22
    M.i39.ch26
    M.i51.ch2
    M.BBi52.ch17
    M.i49.ch7
    M.i45.ch4
    M.i26.ch9
    M.i49.ch23
    M.i56.ch10
    M.i49.ch27
    M.i39.ch31
    M.i26.ch4
    M.i53.ch0
    M.Aai42.ch0
    M.i26.ch3
    K.i31.ch30
    M.N.i41.ch1
    M.i30.ch0
    M.i47.ch12
    M.i49.ch14
    K.i35.ch24
    M.i47.ch29
    M.BBi52.ch21
    M.i47.ch32
    M.i56.ch7
    M.i26.ch2
    M.i53.ch6
    M.BBi52.ch13
    M.i47.ch20
    M.i51.ch6
    K.i40.ch0
    M.BBi52.ch29
    M.i30.ch1
    M.i39.ch10
    M.BBi52.ch28
    M.BBi52.ch6
    K.i35.ch20
    M.N.i37.ch7
    M.i39.ch23
    M.N.i41.ch3
    M.i58.ch29
    M.i39.ch4
    M.i39.ch18
    M.Aai42.ch3
    M.i33.ch6
    K.i35.ch11
    M.i51.ch14
    M.i33.ch31
    K.i31.ch31
    M.N.i44.ch4
    M.i49.ch19
    M.i47.ch2
    M.N.i41.ch0
    M.i33.ch17
    M.i51.ch0
    M.i58.ch28
    M.i58.ch27
    M.i49.ch11
    K.i35.ch6
    M.i51.ch9
    M.BBi52.ch12
    M.i39.ch24
    M.i49.ch3
    M.i51.ch15
    M.BBi52.ch31
    K.i35.ch3
    M.i39.ch25
    M.N.i34.ch4
    M.i32.ch0
    M.i33.ch25
    M.BBi52.ch3
    M.i28.ch4
    M.i46.ch2
    M.N.i34.ch2
    M.i29.ch0
    M.i39.ch2
    K.i54.ch4
    M.N.i41.ch7
    M.i33.ch4
    M.i51.ch31
    M.i26.ch0
    K.i31.ch24
    M.i51.ch24
    M.i58.ch3
    M.i51.ch5
    M.i39.ch22
    M.i51.ch23
    M.i46.ch9
    M.i33.ch24
    M.N.i37.ch8
    K.i31.ch21
    M.i51.ch3
    K.i35.ch9
    M.i47.ch1
    K.i31.ch2
    M.BBi52.ch22
    M.i49.ch5
    M.i56.ch0
    M.i33.ch28
    M.N.i34.ch3
    M.i33.ch5
    M.i51.ch27
    M.i39.ch1
    M.i39.ch5
    M.i59.ch3
    M.i47.ch23
    M.i47.ch30
    M.i45.ch3
    M.i58.ch32
    M.i51.ch28
    M.i47.ch15
    K.i31.ch15
    K.i35.ch23
    M.Aai42.ch1
    K.i40.ch1
    M.i53.ch10
    M.i53.ch2
    K.i31.ch13
    K.i35.ch31
    K.i35.ch14
    M.i39.ch8
    K.i40.ch7
    M.i49.ch1
    M.i51.ch10
    K.i31.ch29
    K.i35.ch8
    M.i58.ch19
    M.i58.ch30
    K.i31.ch5
    M.i33.ch22
    M.i49.ch0
    M.i49.ch21
    M.i56.ch6
    M.i46.ch7
    M.i33.ch1
    M.i58.ch25
    K.i35.ch30
    M.i53.ch7
    K.i35.ch15
    K.i35.ch22
    K.i31.ch25
    K.i35.ch7
    M.i58.ch26
    K.i40.ch11
    M.N.i44.ch2
    K.i35.ch2
    M.N.i37.ch3
    M.BBi52.ch26
    M.i51.ch25
    K.i31.ch32
    M.i49.ch12
    K.i35.ch29
    M.i39.ch17
    K.i31.ch10
    M.i46.ch8
    M.i51.ch20
    M.i30.ch2
    M.i46.ch5
    M.N.i34.ch7
    M.N.i37.ch1
    M.N.i44.ch1
    K.i35.ch27
    K.i31.ch28
    M.i59.ch4
    M.i47.ch10
    M.i39.ch28
    M.i51.ch16
    M.i39.ch16
    K.i31.ch23
    M.i49.ch29
    M.i29.ch3
    M.i51.ch29
    M.i49.ch4
    M.i58.ch6
    M.i58.ch10
    M.i46.ch1
    M.i58.ch11
    K.i31.ch27
    K.i35.ch5
    M.i57.ch0
    M.i33.ch0
    M.i33.ch27
    K.i40.ch4
    M.i39.ch6
    M.i28.ch0
    M.i53.ch1
    M.i49.ch17
    M.BBi52.ch32
    M.i32.ch1
    M.i32.ch4
    K.i35.ch21
    K.i31.ch18
    M.i47.ch4
    M.N.i41.ch11
    M.i47.ch26
    M.i33.ch8
    M.i26.ch6
    M.BBi52.ch4
    M.i56.ch4
    K.i31.ch1
    M.i58.ch8
    M.i39.ch20
    M.i49.ch13
    M.i33.ch3
    M.i58.ch14
    M.i58.ch1
    M.i39.ch12
    M.i47.ch25
    M.i51.ch8
    M.i47.ch5
    M.i58.ch21
    M.i49.ch9
    M.i32.ch8
    K.i31.ch3
    M.i49.ch26
    M.N.i44.ch0
    K.i40.ch10
    M.N.i37.ch5
    M.i58.ch4
    M.N.i41.ch2
    M.i39.ch9
    M.i51.ch4
    M.i45.ch2
    M.i28.ch3
    M.i51.ch30
    K.i31.ch0
    M.i26.ch11
    M.i49.ch22
    M.N.i37.ch0
    M.i33.ch30
    M.i58.ch12
    M.BBi52.ch23
    M.i49.ch10
    M.i57.ch4
    M.i39.ch19
    M.i33.ch10
    K.i40.ch5
    M.N.i37.ch6
    K.i40.ch8
    M.i58.ch9
    M.i58.ch13
    M.i33.ch20
    M.i32.ch3
    M.i39.ch7
    K.i31.ch22
    K.i31.ch19
    M.i53.ch4
    M.i51.ch32
    K.i35.ch28
    M.i47.ch21
    M.i47.ch7
    M.i29.ch1
    K.i35.ch0
    M.i46.ch0
    M.BBi52.ch15
    M.i58.ch31
    M.i47.ch28
    K.i31.ch11
    M.i47.ch9
    M.i47.ch14
    M.i49.ch30
    M.i47.ch3
    M.i49.ch31
    M.N.i44.ch3
    M.i46.ch11
    M.i46.ch6
    M.i57.ch3
    M.BBi52.ch27
    M.Aai42.ch4
    K.i40.ch3
    K.i35.ch4
    M.i47.ch8
    M.BBi52.ch14
    M.i58.ch20
  }
}
module K {
deployment topology Top61 {
  instance M.i49
  instance K.i31
  instance M.i30
  instance M.i46
  instance M.i59
  instance M.i32
  instance M.Aai42
  connections G0 {
    M.i49.po12[0] -> M.i49.pi19
    M.i30.po5 -> M.i30.x4i13
    M.i59.x1o4 -> M.Aai42.x4i10
    M.i32.x4o5 -> M.i30.x4i1
    M.i32.x4o6 -> M.i32.x4i7[2]
    M.i59.po1 -> M.i32.pi4[4]
    M.i32.x4o6[1] -> M.i49.pi24[2]
    K.i31.po2 -> K.i31.pi7[1]
    M.Aai42.po1[0] -> M.i59.x4i10[0]
    M.i59.x4o6 -> M.i49.pi0
    M.i32.x4o16[0] -> K.i31.pi24[1]
    M.Aai42.x4o9[0] -> M.i46.pi4[2]
    M.i59.x4o11 -> M.i46.x4i1
    K.i31.po26[0] -> K.i31.pi29
    M.i32.x4o16[1] -> K.i31.pi20
    M.Aai42.x4o3[0] -> K.i31.pi23
    K.i31.po4[0] -> M.i46.pi2[0]
    M.Aai42.x4o14[0] -> M.i59.x1i5[1]
    M.i49.po1 -> K.i31.pi29
    M.i32.x4o14 -> M.i30.pi6
    M.i59.x4o16 -> K.i31.pi24[5]
    M.i49.po9[0] -> M.i46.pi4[2]
    M.i49.po28 -> K.i31.pi29
    M.i30.x4o2 -> M.i59.pi2[1]
    M.i46.x4o6 -> K.i31.pi31[1]
    M.i46.x4o9 -> M.i46.x4i12
    M.i30.x4o2 -> M.i32.x0i0
    M.i32.x4o15[0] -> M.i32.x0i3
    K.i31.po6 -> M.i59.pi8[0]
    M.i30.po1 -> M.i30.x1i3[1]
  }
  connections G1 {

  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      K.i31.ch20
    }
    packet Pk1 id 2 group 3 {
      M.i46.ch8
    }
    packet Pk2 group 1 {
      M.i49.ch0
    }
    packet Pk3 group 0 {
      K.i31.ch5
    }
    packet Pk4 group 2 {
      K.i31.ch2
    }
    packet Pk5 id 10 group 1 {
      M.i30.ch2
      M.i30.ch2
    }
    packet Pk6 group 3 {
      
    }
    packet Pk7 group 2 {
      
    }
    packet Pk8 id 16 group 0 {
      
    }
  } omit {
    M.i46.ch3
    M.i49.ch28
    K.i31.ch13
    M.i30.ch4
    M.i32.ch2
    K.i31.ch28
    M.i49.ch11
    M.i30.ch3
    M.i49.ch29
    M.i49.ch21
    M.i32.ch0
    K.i31.ch16
    K.i31.ch0
    M.i46.ch5
    M.i49.ch31
    M.i49.ch15
    M.i49.ch18
    K.i31.ch1
    K.i31.ch22
    M.i49.ch13
    M.i46.ch0
    M.i49.ch8
    M.i49.ch4
    K.i31.ch25
    M.i49.ch20
    M.i32.ch9
    K.i31.ch18
    M.i49.ch30
    K.i31.ch30
    M.i46.ch1
    M.i49.ch26
    K.i31.ch15
    M.i49.ch23
    M.i32.ch3
    M.i49.ch27
    K.i31.ch9
    M.i30.ch1
    M.Aai42.ch1
    M.i49.ch32
    M.Aai42.ch0
    K.i31.ch4
    M.i49.ch10
    M.i49.ch14
    M.i49.ch1
    M.i49.ch22
    M.i46.ch10
    M.i49.ch16
    K.i31.ch17
    M.i49.ch24
    M.i32.ch5
    M.i49.ch5
    K.i31.ch31
    M.i46.ch4
    K.i31.ch29
    M.i49.ch2
    M.i49.ch25
    M.i32.ch11
    M.Aai42.ch2
    M.i46.ch2
    M.i49.ch7
    M.Aai42.ch4
    K.i31.ch14
    M.i32.ch4
    M.i59.ch2
    M.i49.ch3
    M.i59.ch0
    K.i31.ch19
    K.i31.ch7
    M.i46.ch9
    K.i31.ch3
    M.i49.ch6
    M.i59.ch4
    M.i59.ch1
    K.i31.ch26
    M.i46.ch11
    M.i46.ch6
    M.i59.ch3
    K.i31.ch32
    M.i49.ch9
    K.i31.ch27
    K.i31.ch6
    M.i32.ch10
    K.i31.ch24
    M.i49.ch19
    K.i31.ch21
    K.i31.ch23
    K.i31.ch8
    M.Aai42.ch3
    K.i31.ch11
    M.i49.ch17
    K.i31.ch10
    M.i49.ch12
    M.i46.ch7
    M.i32.ch8
    M.i32.ch7
    M.i32.ch1
    M.i30.ch0
    K.i31.ch12
    M.i32.ch6
  }
}
}
module M {
deployment topology Top62 {
  instance M.i51
  instance M.Aai42
  instance M.i59
  instance i50
  instance K.i35
  instance M.i58
  instance M.N.i44
  instance M.i36
  instance M.i53
  instance M.i30
  instance M.i46
  instance M.BBi52
  instance K.i54
  instance M.Aai27
  instance M.i56
  instance M.i57
  instance K.i40
  instance BBi38
  instance M.N.i55
  instance M.i28
  instance M.i45
  instance M.i32
  instance M.N.i34
  instance M.i48
  instance M.i26
  instance M.i39
  instance M.i33
  instance K.i31
  instance M.i47
  instance M.i29
  instance i43
  instance M.i49
  instance M.N.i41
  instance M.N.i37
  connections G0 {
    i50.x4o16 -> M.i36.pi3[0]
    M.i47.po9[0] -> M.i48.x4i12
    M.i49.po2 -> M.i39.pi20
    i43.x1o7 -> BBi38.x4i12
    M.N.i37.x1o6 -> M.i26.pi2
    M.i26.x4o15 -> K.i54.pi0
  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      M.i49.ch32
      M.i39.ch0
    }
    packet Pk1 id 2 group 3 {
      M.i51.ch13
      M.i39.ch1
    }
    packet Pk2 group 3 {
      M.i58.ch31
      K.i54.ch4
    }
    packet Pk3 id 6 group 3 {
      M.i58.ch32
      M.i45.ch1
    }
    packet Pk4 id 8 group 1 {
      K.i31.ch0
      M.i33.ch14
    }
    packet Pk5 id 10 group 0 {
      K.i35.ch2
    }
    packet Pk6 group 2 {
      M.i47.ch5
    }
    packet Pk7 group 2 {
      M.i39.ch32
    }
    packet Pk8 group 2 {
      M.i58.ch1
    }
    packet Pk9 group 1 {
      M.i47.ch3
    }
    packet Pk10 id 20 group 2 {
      K.i54.ch0
    }
    packet Pk11 id 22 group 3 {
      K.i31.ch13
    }
  } omit {
    M.i51.ch23
    M.i58.ch4
    M.i47.ch6
    M.i33.ch31
    M.i49.ch29
    M.i39.ch29
    M.i39.ch11
    M.i28.ch0
    M.i51.ch15
    M.i39.ch24
    K.i31.ch27
    M.i39.ch25
    M.i33.ch10
    M.i39.ch14
    K.i35.ch26
    M.i33.ch6
    M.i30.ch2
    M.i33.ch1
    M.N.i34.ch4
    M.i46.ch6
    K.i35.ch7
    M.N.i37.ch7
    M.i26.ch5
    M.i33.ch13
    K.i40.ch11
    M.i33.ch12
    M.i49.ch19
    K.i31.ch29
    M.i53.ch7
    M.i47.ch30
    K.i31.ch21
    M.i47.ch15
    M.i51.ch10
    M.BBi52.ch22
    K.i31.ch32
    K.i31.ch2
    M.i58.ch14
    M.i56.ch2
    M.i49.ch3
    M.i39.ch5
    M.i51.ch12
    M.i47.ch26
    M.i59.ch1
    M.i47.ch9
    M.i30.ch0
    M.N.i37.ch6
    M.i57.ch0
    K.i35.ch27
    M.i47.ch28
    M.i59.ch2
    M.BBi52.ch19
    M.i58.ch7
    K.i35.ch9
    M.i58.ch25
    M.BBi52.ch14
    M.i33.ch0
    K.i40.ch2
    M.i46.ch8
    M.i56.ch7
    M.N.i44.ch4
    K.i35.ch20
    K.i40.ch8
    M.N.i41.ch1
    M.i26.ch6
    M.N.i34.ch7
    M.i32.ch6
    M.i58.ch20
    M.i26.ch1
    M.N.i41.ch6
    K.i35.ch19
    M.i26.ch4
    M.BBi52.ch3
    M.N.i41.ch9
    M.BBi52.ch29
    M.i39.ch28
    M.i33.ch25
    M.i39.ch23
    M.i56.ch11
    M.BBi52.ch24
    M.i32.ch1
    M.i57.ch3
    M.i33.ch21
    M.i51.ch21
    K.i35.ch16
    M.i58.ch16
    i50.ch1
    M.i56.ch1
    M.i45.ch4
    M.i51.ch11
    M.N.i44.ch0
    M.i49.ch5
    M.N.i41.ch5
    M.i58.ch6
    M.i26.ch11
    K.i35.ch29
    M.i45.ch0
    M.BBi52.ch12
    K.i40.ch3
    M.i45.ch2
    M.i51.ch9
    M.i33.ch22
    K.i35.ch6
    M.N.i34.ch0
    K.i31.ch5
    M.i39.ch17
    M.i46.ch1
    K.i40.ch1
    M.i26.ch10
    M.i51.ch2
    M.BBi52.ch1
    M.i49.ch20
    M.i58.ch15
    M.i47.ch12
    M.BBi52.ch17
    M.BBi52.ch13
    M.i47.ch1
    K.i40.ch4
    M.i32.ch8
    M.BBi52.ch21
    M.i26.ch3
    M.Aai42.ch2
    M.i29.ch0
    M.i39.ch15
    M.i46.ch3
    M.i47.ch11
    M.i32.ch11
    M.i47.ch8
    M.i33.ch17
    M.i28.ch4
    M.i49.ch18
    M.i56.ch0
    M.i51.ch7
    M.i33.ch15
    M.i53.ch10
    M.i51.ch19
    M.i59.ch4
    M.BBi52.ch26
    K.i35.ch15
    M.N.i34.ch5
    M.BBi52.ch20
    K.i35.ch11
    M.i47.ch14
    M.i47.ch31
    M.i28.ch3
    M.i39.ch2
    K.i35.ch30
    M.i39.ch3
    K.i35.ch1
    M.BBi52.ch9
    M.i49.ch10
    M.i58.ch22
    M.i33.ch3
    K.i31.ch3
    M.i51.ch5
    K.i40.ch6
    M.i58.ch12
    M.i47.ch17
    M.i33.ch16
    M.i47.ch19
    M.i51.ch26
    K.i35.ch25
    M.i39.ch16
    M.i47.ch22
    M.i39.ch19
    K.i31.ch16
    M.i39.ch6
    M.i58.ch0
    M.i51.ch1
    M.i47.ch23
    M.i32.ch2
    K.i35.ch5
    K.i31.ch24
    M.i51.ch29
    M.BBi52.ch30
    M.N.i37.ch1
    M.i26.ch7
    M.i47.ch0
    M.i32.ch10
    M.i58.ch11
    M.i49.ch27
    M.Aai42.ch3
    M.i30.ch4
    M.i58.ch5
    K.i35.ch12
    M.i39.ch26
    M.i46.ch11
    M.i56.ch8
    K.i31.ch4
    M.i39.ch18
    M.N.i34.ch6
    M.i49.ch21
    K.i35.ch28
    M.i51.ch31
    M.i56.ch9
    M.i47.ch18
    M.BBi52.ch5
    M.i39.ch27
    K.i35.ch0
    M.i33.ch2
    M.i58.ch19
    M.i47.ch32
    M.i47.ch21
    M.i51.ch24
    M.i49.ch15
    K.i31.ch6
    K.i40.ch9
    M.i33.ch8
    M.i58.ch29
    M.N.i41.ch4
    M.N.i41.ch8
    M.i51.ch3
    M.N.i37.ch3
    M.i33.ch11
    K.i35.ch22
    M.N.i41.ch0
    M.i51.ch22
    M.i33.ch32
    M.i53.ch3
    M.i47.ch16
    M.i47.ch7
    M.i56.ch3
    M.i46.ch4
    M.i53.ch9
    M.i53.ch2
    M.i49.ch25
    M.i59.ch3
    M.i49.ch23
    M.i33.ch24
    M.BBi52.ch15
    M.i39.ch30
    M.N.i37.ch5
    M.i49.ch31
    M.i58.ch13
    M.i53.ch0
    i50.ch4
    M.i46.ch7
    M.i51.ch30
    K.i31.ch30
    K.i31.ch18
    M.i47.ch2
    M.i51.ch4
    K.i31.ch19
    K.i35.ch21
    M.i58.ch28
    M.BBi52.ch27
    M.i49.ch4
    M.N.i41.ch7
    M.BBi52.ch0
    M.i46.ch9
    M.i32.ch3
    M.i26.ch0
    M.i39.ch20
    M.i53.ch11
    M.N.i37.ch4
    K.i54.ch2
    M.i32.ch9
    M.i51.ch16
    i50.ch3
    M.BBi52.ch32
    K.i35.ch13
    M.N.i44.ch3
    M.i33.ch9
    K.i31.ch15
    M.i33.ch28
    M.i51.ch14
    K.i35.ch17
    M.i51.ch25
    M.i57.ch2
    M.i33.ch18
    M.i39.ch12
    K.i40.ch5
    K.i31.ch25
    K.i35.ch10
    M.i33.ch26
    M.i51.ch8
    M.i46.ch0
    K.i31.ch8
    M.i39.ch8
    M.i33.ch5
    K.i31.ch9
    M.N.i41.ch3
    M.i33.ch19
    M.i58.ch23
    M.N.i37.ch0
    M.i46.ch2
    M.i51.ch28
    M.N.i34.ch1
    K.i31.ch23
    M.i58.ch18
    M.i30.ch3
    M.i58.ch3
    M.i58.ch10
    M.i47.ch27
    M.i46.ch5
    M.i49.ch17
    M.N.i34.ch2
    M.i53.ch1
    M.i32.ch5
    M.BBi52.ch25
    M.i53.ch6
    K.i35.ch31
    M.i58.ch8
    M.BBi52.ch18
    M.N.i41.ch2
    M.BBi52.ch31
    M.i49.ch7
    M.i51.ch17
    M.i51.ch18
    M.i26.ch9
    M.i39.ch21
    M.BBi52.ch8
    M.N.i41.ch11
    K.i31.ch14
    K.i35.ch18
    M.i53.ch8
    M.N.i41.ch10
    M.i49.ch28
    M.i49.ch12
    M.Aai42.ch0
    M.i29.ch4
    K.i40.ch10
    K.i31.ch26
    M.i47.ch20
    M.i58.ch24
    M.i51.ch32
    M.i28.ch2
    i50.ch2
    M.i57.ch4
    i50.ch0
    M.i33.ch20
    M.i49.ch0
    M.i33.ch30
    K.i35.ch32
    M.i39.ch10
    M.i33.ch7
    K.i31.ch17
    M.i29.ch1
    M.i53.ch4
    M.i39.ch22
    M.N.i34.ch3
    M.i32.ch0
    M.i58.ch27
    M.i49.ch9
    M.i26.ch2
    M.i33.ch4
    M.N.i44.ch2
    M.i39.ch31
    M.N.i37.ch8
    K.i31.ch10
    M.i39.ch13
    M.BBi52.ch16
    M.i49.ch24
    M.i47.ch10
    M.i58.ch2
    M.i59.ch0
    M.Aai42.ch1
    M.i49.ch13
    K.i31.ch1
    M.i56.ch10
    M.i47.ch4
    M.i51.ch20
    M.i26.ch8
    M.i32.ch7
    M.i58.ch26
    K.i31.ch31
    M.i30.ch1
    M.i39.ch9
    M.BBi52.ch2
    M.N.i34.ch8
    M.i49.ch6
    M.i47.ch24
    M.i49.ch14
    M.i49.ch26
    M.i47.ch29
    M.i58.ch17
    M.i33.ch29
    M.i49.ch1
    M.N.i37.ch2
    M.BBi52.ch28
    M.i29.ch3
    M.i33.ch27
    M.i49.ch30
    K.i31.ch22
    M.i58.ch21
    M.i53.ch5
    M.i45.ch3
    K.i54.ch3
    M.i33.ch23
    M.i49.ch11
    M.BBi52.ch7
    M.i58.ch30
    M.N.i44.ch1
    M.i28.ch1
    M.i51.ch6
    M.Aai42.ch4
    K.i35.ch8
    K.i31.ch20
    K.i35.ch4
    K.i35.ch3
    K.i31.ch28
    K.i31.ch11
    M.i51.ch0
    M.BBi52.ch10
    M.i47.ch25
    M.i56.ch5
    K.i35.ch14
    M.i29.ch2
    M.i49.ch2
    M.i51.ch27
    M.i57.ch1
    M.i39.ch7
    M.i49.ch22
    K.i40.ch0
    K.i35.ch23
    M.i46.ch10
    M.BBi52.ch4
    M.BBi52.ch11
    K.i31.ch7
    M.i58.ch9
    K.i31.ch12
    M.i32.ch4
    K.i54.ch1
    M.BBi52.ch23
    M.i49.ch16
    M.BBi52.ch6
    K.i40.ch7
    M.i56.ch4
    K.i35.ch24
    M.i39.ch4
    M.i47.ch13
    M.i56.ch6
    M.i49.ch8
  }
  telemetry packets PS1 {
    packet Pk0 group 2 {
      M.i33.ch12
      M.N.i34.ch8
      M.i39.ch21
      K.i35.ch14
      M.i47.ch17
      K.i40.ch4
      M.i33.ch0
      M.i49.ch3
      M.i49.ch10
      M.N.i41.ch3
      M.i56.ch2
      M.i33.ch2
      K.i35.ch5
      K.i54.ch2
      M.i45.ch4
      M.i39.ch13
      K.i31.ch2
      K.i31.ch22
      M.BBi52.ch12
      K.i31.ch29
      M.i49.ch16
      M.i49.ch1
      M.i58.ch26
      K.i40.ch1
      M.i30.ch0
      M.BBi52.ch2
      M.i33.ch14
      M.N.i34.ch5
      M.i53.ch3
      M.i49.ch29
      M.i56.ch7
      M.i33.ch26
      M.i46.ch6
      K.i35.ch6
      M.N.i41.ch7
      M.i49.ch21
      M.i49.ch7
      M.i58.ch16
      M.i58.ch9
      K.i54.ch4
      M.BBi52.ch11
      M.N.i34.ch2
      K.i31.ch25
      K.i35.ch17
      M.i57.ch2
      K.i35.ch1
      M.i29.ch2
      M.i58.ch32
      K.i31.ch1
      M.BBi52.ch6
      K.i35.ch18
      M.N.i37.ch5
      M.i59.ch4
      M.i26.ch7
      M.i51.ch16
      M.BBi52.ch27
      M.i51.ch21
      M.i51.ch6
      M.BBi52.ch9
      M.i58.ch17
      M.i49.ch13
      M.i57.ch0
      M.i33.ch15
      M.i47.ch26
      M.i46.ch0
      M.i56.ch11
      K.i31.ch6
      M.i33.ch4
      M.N.i37.ch1
      M.i59.ch2
      M.i51.ch7
      M.i32.ch8
      M.i53.ch10
      M.i58.ch29
      M.i51.ch23
      M.i53.ch4
      M.N.i37.ch8
      M.i39.ch14
      M.i49.ch14
      M.i33.ch31
      M.i28.ch4
      M.i47.ch23
      M.i39.ch16
      M.i49.ch26
      M.N.i34.ch6
      M.i56.ch1
      M.BBi52.ch32
      M.i47.ch19
      M.i58.ch15
      M.i39.ch29
      M.Aai42.ch1
      M.BBi52.ch29
    }
  } omit {
    M.BBi52.ch5
    M.BBi52.ch13
    M.i39.ch7
    M.i51.ch27
    M.i51.ch31
    M.i53.ch1
    M.i39.ch18
    K.i35.ch31
    M.i58.ch7
    K.i35.ch24
    M.i46.ch9
    M.BBi52.ch30
    M.i45.ch2
    K.i35.ch2
    M.i58.ch2
    K.i40.ch6
    M.i57.ch1
    M.BBi52.ch14
    M.i57.ch3
    M.i47.ch0
    M.i51.ch22
    M.N.i41.ch0
    M.BBi52.ch31
    M.i49.ch24
    M.i49.ch4
    M.i33.ch1
    M.i29.ch0
    K.i35.ch16
    M.i47.ch12
    M.i58.ch13
    M.i58.ch21
    M.i33.ch24
    M.i39.ch10
    M.i39.ch2
    M.BBi52.ch22
    M.N.i34.ch7
    M.BBi52.ch20
    M.i39.ch20
    M.i47.ch5
    M.i39.ch27
    M.i46.ch2
    M.N.i44.ch4
    M.i32.ch9
    K.i31.ch14
    M.i49.ch32
    M.i47.ch20
    M.BBi52.ch25
    M.i59.ch0
    M.N.i41.ch9
    M.i26.ch11
    M.i32.ch4
    M.BBi52.ch0
    K.i35.ch30
    M.i56.ch0
    K.i35.ch32
    M.BBi52.ch1
    M.N.i41.ch4
    M.i39.ch31
    M.i47.ch13
    M.i47.ch14
    M.i33.ch16
    M.i46.ch11
    M.i53.ch0
    M.i49.ch8
    M.BBi52.ch3
    M.Aai42.ch3
    M.Aai42.ch4
    M.N.i41.ch1
    M.N.i44.ch3
    M.i56.ch3
    M.i51.ch0
    M.i46.ch8
    M.i49.ch11
    M.i56.ch8
    M.i51.ch24
    M.i58.ch18
    M.i30.ch2
    M.i49.ch31
    M.i33.ch19
    K.i35.ch11
    M.i58.ch1
    M.i45.ch3
    M.i39.ch28
    K.i40.ch8
    M.N.i41.ch5
    K.i35.ch29
    M.i58.ch4
    K.i31.ch27
    K.i35.ch26
    M.i32.ch2
    M.N.i44.ch1
    K.i31.ch5
    M.N.i44.ch2
    K.i31.ch24
    M.N.i41.ch6
    M.i58.ch25
    M.i33.ch29
    M.i51.ch14
    M.i33.ch18
    M.i58.ch11
    M.BBi52.ch24
    K.i31.ch3
    M.i47.ch24
    K.i31.ch18
    M.N.i37.ch7
    M.BBi52.ch10
    M.BBi52.ch26
    M.i51.ch32
    M.i33.ch30
    M.i33.ch10
    M.i39.ch30
    M.i47.ch28
    M.i46.ch4
    M.i26.ch3
    M.i32.ch5
    M.BBi52.ch8
    M.BBi52.ch17
    M.i47.ch31
    K.i40.ch9
    M.N.i34.ch0
    K.i54.ch1
    M.N.i41.ch2
    M.i26.ch1
    i50.ch2
    M.i49.ch27
    M.i47.ch25
    M.i39.ch0
    M.i39.ch25
    M.i33.ch21
    M.i56.ch10
    M.i49.ch6
    K.i40.ch0
    M.i39.ch17
    M.i53.ch7
    M.i56.ch9
    M.i47.ch29
    K.i35.ch21
    M.i46.ch1
    K.i35.ch19
    M.i51.ch4
    M.i47.ch32
    M.i39.ch5
    M.i58.ch8
    i50.ch1
    M.i58.ch12
    K.i35.ch20
    M.i49.ch19
    K.i31.ch8
    M.i39.ch32
    K.i31.ch9
    M.i51.ch15
    M.i57.ch4
    K.i31.ch4
    M.N.i34.ch1
    M.i26.ch9
    M.i26.ch10
    M.N.i41.ch10
    M.i32.ch7
    K.i31.ch17
    M.i47.ch4
    M.i49.ch0
    M.i53.ch9
    M.i58.ch10
    M.i28.ch1
    M.i49.ch22
    M.N.i34.ch3
    M.i58.ch28
    M.i53.ch6
    M.i58.ch0
    K.i35.ch23
    M.i49.ch25
    M.i29.ch4
    M.i49.ch28
    K.i40.ch11
    M.i58.ch6
    M.i51.ch1
    K.i54.ch3
    M.i39.ch22
    K.i35.ch13
    M.i58.ch22
    M.i58.ch31
    M.i26.ch0
    M.i39.ch1
    M.i46.ch10
    K.i31.ch26
    M.i33.ch25
    i50.ch0
    M.i53.ch2
    M.i49.ch12
    M.i56.ch4
    M.BBi52.ch7
    K.i35.ch27
    M.i58.ch5
    M.i39.ch11
    M.i47.ch3
    K.i31.ch19
    M.i51.ch13
    M.i33.ch22
    K.i31.ch16
    M.i33.ch32
    M.i58.ch14
    M.i49.ch2
    M.N.i37.ch4
    K.i35.ch7
    K.i35.ch12
    M.i47.ch6
    M.i51.ch9
    M.i46.ch7
    M.N.i37.ch2
    M.i47.ch18
    i50.ch3
    M.i51.ch30
    M.i58.ch30
    M.i47.ch30
    M.i51.ch20
    K.i31.ch32
    M.i30.ch4
    M.i29.ch3
    i50.ch4
    M.BBi52.ch16
    M.i28.ch2
    M.i58.ch3
    M.i51.ch26
    M.i51.ch28
    M.i49.ch23
    M.i51.ch10
    M.i47.ch9
    M.Aai42.ch2
    M.i53.ch5
    K.i31.ch10
    M.i33.ch13
    K.i31.ch7
    M.i49.ch18
    M.BBi52.ch18
    M.i51.ch5
    K.i40.ch3
    M.i59.ch1
    M.i26.ch2
    M.i39.ch15
    M.i47.ch15
    M.i49.ch20
    K.i31.ch11
    M.i47.ch8
    K.i31.ch28
    M.i30.ch3
    M.i39.ch12
    M.i51.ch29
    K.i40.ch5
    M.i26.ch4
    M.i49.ch15
    M.Aai42.ch0
    M.BBi52.ch21
    M.i39.ch23
    M.i45.ch1
    K.i31.ch15
    M.i39.ch24
    M.i33.ch27
    M.i46.ch3
    M.i49.ch5
    M.i33.ch23
    M.i59.ch3
    M.i51.ch18
    K.i35.ch4
    M.i45.ch0
    M.i32.ch3
    M.i39.ch6
    M.i47.ch10
    M.i47.ch27
    M.i47.ch21
    K.i35.ch25
    M.N.i37.ch3
    M.i56.ch5
    M.i58.ch20
    K.i40.ch10
    K.i35.ch8
    K.i40.ch7
    M.i53.ch11
    M.i33.ch8
    M.i47.ch11
    M.i47.ch1
    M.i47.ch7
    M.i51.ch12
    M.BBi52.ch19
    M.i26.ch8
    M.i47.ch22
    M.i58.ch19
    M.N.i44.ch0
    K.i54.ch0
    M.i51.ch8
    M.i39.ch19
    M.i33.ch9
    M.i51.ch2
    M.i49.ch30
    K.i31.ch13
    M.BBi52.ch4
    M.BBi52.ch15
    M.i33.ch3
    M.i47.ch2
    M.i49.ch17
    M.i46.ch5
    M.i32.ch6
    M.N.i37.ch0
    M.N.i41.ch8
    K.i31.ch30
    M.i51.ch3
    M.N.i37.ch6
    M.i39.ch8
    M.i26.ch5
    K.i35.ch9
    K.i31.ch20
    K.i35.ch15
    M.i32.ch11
    M.i32.ch10
    K.i31.ch21
    M.i32.ch1
    M.BBi52.ch23
    K.i35.ch10
    M.i49.ch9
    M.i32.ch0
    M.i39.ch9
    M.i33.ch5
    M.i33.ch11
    M.i58.ch27
    M.i28.ch0
    M.i39.ch4
    M.i51.ch19
    M.i33.ch7
    M.N.i34.ch4
    K.i35.ch22
    M.i33.ch20
    K.i35.ch28
    M.i39.ch3
    K.i40.ch2
    M.i29.ch1
    M.i26.ch6
    M.i33.ch28
    M.N.i41.ch11
    M.i28.ch3
    M.i33.ch6
    M.i51.ch17
    M.i39.ch26
    K.i31.ch31
    M.i51.ch25
    M.i30.ch1
    M.i56.ch6
    K.i35.ch3
    M.i53.ch8
    M.i47.ch16
    M.i51.ch11
    M.i58.ch23
    K.i31.ch0
    K.i31.ch12
    M.BBi52.ch28
    M.i33.ch17
    K.i31.ch23
    M.i58.ch24
    K.i35.ch0
  }
  telemetry packets PS2 {
    packet Pk0 group 3 {
      M.i26.ch10
      M.i51.ch31
      M.i32.ch7
      M.N.i41.ch2
      M.i49.ch6
      M.i33.ch6
      M.N.i37.ch4
      M.i51.ch14
      K.i35.ch25
      M.i33.ch22
      M.i33.ch25
      K.i35.ch19
      M.i26.ch3
      M.i32.ch11
      M.i47.ch5
      M.i33.ch10
      M.i51.ch18
      K.i54.ch4
      M.i29.ch4
      i50.ch1
      M.BBi52.ch5
      M.i33.ch28
      M.i39.ch25
      K.i35.ch16
      M.i58.ch13
      M.i49.ch31
      M.i28.ch3
      K.i35.ch2
      M.i47.ch23
      M.BBi52.ch24
      M.i29.ch2
      M.i32.ch1
      M.i53.ch7
      M.i32.ch8
      M.i39.ch10
      M.i46.ch1
      M.i58.ch9
      M.N.i41.ch5
      M.i39.ch20
      M.i49.ch22
      M.i59.ch3
      K.i40.ch0
      K.i35.ch24
      M.i28.ch2
      M.i46.ch0
      M.i53.ch6
      K.i31.ch20
      M.i51.ch17
      K.i31.ch1
      M.i58.ch14
      M.BBi52.ch8
      M.Aai42.ch2
      M.i28.ch1
      M.i51.ch16
      M.i33.ch16
      M.i47.ch26
      M.i51.ch12
      K.i40.ch1
      M.i39.ch28
      K.i31.ch3
      M.i49.ch19
      K.i31.ch8
      M.N.i37.ch8
      M.i30.ch2
      M.BBi52.ch9
      K.i35.ch30
      M.i56.ch2
      M.i49.ch32
      M.i47.ch31
      K.i31.ch30
      K.i40.ch6
      M.i46.ch2
      K.i54.ch2
      M.i58.ch30
      M.i46.ch10
      M.i33.ch29
      M.BBi52.ch23
      M.i51.ch2
      M.i58.ch4
      M.i26.ch0
      M.i57.ch1
      M.i47.ch32
      M.N.i37.ch7
      M.BBi52.ch0
      M.i58.ch6
      M.i39.ch6
      M.i45.ch3
      M.N.i41.ch11
      M.i47.ch21
      M.i47.ch19
      M.i47.ch16
      K.i31.ch28
      M.i51.ch0
      M.i53.ch4
      K.i31.ch21
      K.i31.ch26
      K.i54.ch3
      M.i47.ch14
      M.i33.ch20
      K.i31.ch27
      M.i49.ch4
      M.N.i37.ch3
      M.i58.ch24
      M.i58.ch32
      M.i33.ch31
      K.i31.ch10
      M.i46.ch7
      M.N.i37.ch6
      K.i35.ch11
      K.i31.ch16
      i50.ch4
      M.i33.ch13
      M.i30.ch0
      K.i35.ch27
      M.i51.ch11
      M.i58.ch29
      K.i35.ch3
      M.i59.ch4
      i50.ch3
      M.BBi52.ch29
      M.i33.ch0
      K.i35.ch1
      M.i47.ch17
      M.i33.ch21
      K.i35.ch9
      M.i56.ch10
      M.i49.ch5
      K.i31.ch13
      M.i39.ch24
      i50.ch0
      K.i31.ch23
      M.BBi52.ch13
      M.BBi52.ch20
      M.N.i37.ch2
      K.i31.ch11
      M.i39.ch12
      M.i32.ch2
      M.N.i34.ch2
      M.i39.ch11
      M.N.i41.ch4
      M.i51.ch1
      M.i56.ch4
      M.i53.ch11
      M.i56.ch11
      M.i39.ch21
      M.i58.ch31
      M.i51.ch30
      M.i33.ch24
      M.BBi52.ch22
      M.i49.ch14
      K.i31.ch29
      M.i39.ch1
      M.i46.ch8
      K.i35.ch21
      M.BBi52.ch3
      M.i53.ch5
      M.i47.ch10
      K.i31.ch6
      M.i26.ch1
      M.i58.ch26
      M.N.i34.ch4
      M.BBi52.ch28
      M.i39.ch2
      M.i49.ch10
      M.N.i34.ch3
      M.i26.ch9
      M.i32.ch10
      M.i47.ch30
      i50.ch2
      M.i39.ch30
      M.i53.ch8
      K.i31.ch32
      M.BBi52.ch1
      M.i39.ch9
      K.i35.ch32
      M.N.i41.ch7
      M.BBi52.ch6
      M.i53.ch10
      K.i35.ch22
      M.i33.ch26
      M.N.i34.ch7
      M.i33.ch3
      M.i51.ch23
      M.BBi52.ch26
      M.i47.ch25
      K.i40.ch10
      M.i33.ch2
      M.N.i34.ch6
      K.i31.ch12
      K.i40.ch2
      M.BBi52.ch19
      M.i51.ch15
      M.i51.ch5
      M.i47.ch13
      K.i40.ch11
      M.i39.ch7
      M.i49.ch30
      M.i56.ch0
      M.i51.ch24
      K.i31.ch2
      K.i54.ch0
      M.i56.ch5
      M.i33.ch7
      M.BBi52.ch4
    }
  } omit {
    M.i33.ch5
    K.i35.ch8
    K.i35.ch0
    M.i47.ch9
    M.i47.ch29
    M.i58.ch11
    M.i53.ch1
    M.i58.ch22
    K.i31.ch14
    M.i33.ch4
    M.i51.ch20
    M.i39.ch13
    M.i56.ch8
    M.i45.ch0
    M.BBi52.ch16
    M.i39.ch17
    K.i40.ch8
    K.i35.ch18
    M.N.i41.ch3
    M.N.i37.ch1
    M.i51.ch21
    M.N.i34.ch5
    M.i28.ch4
    M.BBi52.ch15
    M.N.i44.ch4
    M.i33.ch1
    M.i26.ch6
    M.i56.ch1
    M.i58.ch16
    M.i39.ch16
    K.i35.ch26
    K.i35.ch29
    M.i33.ch11
    M.i32.ch5
    M.i26.ch2
    M.i49.ch11
    M.i28.ch0
    M.N.i41.ch9
    M.i53.ch2
    M.i39.ch18
    K.i35.ch6
    M.i32.ch9
    M.i51.ch8
    M.i26.ch5
    M.i29.ch1
    M.i49.ch28
    M.i33.ch12
    K.i31.ch18
    K.i40.ch9
    M.i46.ch9
    M.i46.ch5
    M.i39.ch19
    M.i47.ch28
    K.i40.ch7
    M.i39.ch5
    M.i33.ch19
    M.i59.ch0
    M.BBi52.ch25
    M.i39.ch23
    M.i30.ch4
    M.i58.ch1
    M.BBi52.ch12
    M.Aai42.ch0
    M.i26.ch7
    K.i40.ch3
    M.i51.ch10
    M.i26.ch11
    K.i40.ch5
    M.i45.ch1
    M.i33.ch30
    M.i57.ch0
    M.i47.ch1
    M.i51.ch19
    K.i31.ch4
    K.i31.ch22
    M.i47.ch6
    M.i46.ch11
    M.BBi52.ch21
    M.N.i41.ch10
    M.i46.ch3
    M.i58.ch18
    M.i47.ch7
    K.i35.ch14
    M.i58.ch21
    M.i58.ch2
    M.i33.ch17
    K.i31.ch25
    M.i58.ch10
    K.i31.ch9
    M.i39.ch0
    M.i32.ch0
    K.i35.ch12
    M.i47.ch18
    K.i35.ch5
    K.i35.ch17
    M.i49.ch24
    M.i59.ch1
    M.BBi52.ch27
    M.i49.ch29
    M.N.i41.ch8
    M.BBi52.ch18
    M.i39.ch4
    M.i47.ch0
    M.i49.ch25
    M.i39.ch26
    K.i40.ch4
    M.i57.ch3
    M.i51.ch9
    M.i51.ch22
    M.i51.ch26
    M.i47.ch22
    M.i56.ch3
    M.i51.ch3
    K.i31.ch31
    M.i47.ch20
    M.i51.ch28
    M.N.i41.ch0
    M.i58.ch20
    K.i35.ch10
    K.i31.ch17
    M.BBi52.ch11
    M.i49.ch1
    M.i47.ch27
    M.i49.ch23
    M.i47.ch2
    M.BBi52.ch7
    M.BBi52.ch32
    M.i49.ch8
    M.BBi52.ch17
    M.i32.ch6
    K.i35.ch13
    M.i29.ch3
    M.i58.ch27
    M.i32.ch4
    K.i35.ch7
    M.i26.ch8
    M.i49.ch13
    M.i58.ch8
    M.Aai42.ch3
    M.i33.ch15
    M.i39.ch14
    M.i39.ch31
    M.BBi52.ch30
    M.BBi52.ch10
    M.N.i44.ch1
    M.i45.ch2
    M.Aai42.ch4
    M.i49.ch7
    M.i49.ch12
    M.i56.ch7
    M.i49.ch9
    M.Aai42.ch1
    M.i49.ch16
    K.i31.ch19
    M.i46.ch6
    K.i35.ch31
    M.i57.ch2
    K.i35.ch28
    M.i49.ch15
    M.i49.ch3
    M.i39.ch15
    M.BBi52.ch14
    M.i39.ch27
    K.i54.ch1
    M.i58.ch19
    M.i58.ch28
    M.N.i44.ch0
    K.i35.ch23
    M.i47.ch3
    M.i47.ch12
    M.i51.ch6
    M.i51.ch32
    M.i58.ch25
    M.i29.ch0
    K.i31.ch24
    M.i33.ch27
    M.N.i41.ch6
    M.i39.ch22
    K.i35.ch4
    M.i32.ch3
    M.i51.ch27
    K.i31.ch5
    M.i58.ch23
    M.i49.ch0
    M.i51.ch29
    M.i53.ch9
    M.i49.ch2
    M.N.i34.ch8
    M.i47.ch15
    M.i33.ch32
    M.i39.ch8
    M.i51.ch25
    K.i31.ch0
    M.i59.ch2
    M.i57.ch4
    M.BBi52.ch31
    M.i33.ch8
    M.i51.ch13
    M.i49.ch20
    M.N.i44.ch2
    M.i30.ch3
    M.i56.ch9
    M.i45.ch4
    M.i33.ch18
    M.i58.ch7
    M.i49.ch17
    M.i53.ch3
    M.i33.ch9
    M.i58.ch15
    M.i58.ch12
    M.N.i37.ch0
    M.N.i37.ch5
    M.i58.ch5
    M.i46.ch4
    M.i47.ch11
    M.i39.ch3
    M.i39.ch32
    M.i49.ch21
    K.i31.ch15
    M.i30.ch1
    M.N.i44.ch3
    M.i47.ch8
    M.i49.ch26
    M.i58.ch0
    M.N.i34.ch1
    K.i35.ch15
    M.i51.ch4
    M.i39.ch29
    M.i47.ch24
    M.i26.ch4
    M.i53.ch0
    M.i49.ch27
    M.i51.ch7
    M.i58.ch17
    M.i49.ch18
    M.i33.ch23
    K.i35.ch20
    M.N.i34.ch0
    K.i31.ch7
    M.i47.ch4
    M.N.i41.ch1
    M.i58.ch3
    M.i56.ch6
    M.i33.ch14
    M.BBi52.ch2
  }
  telemetry packets PS3 {
    packet Pk0 group 0 {
      M.i58.ch1
      M.BBi52.ch8
      M.i32.ch8
      M.BBi52.ch9
      M.i58.ch23
      M.i53.ch4
      M.i39.ch24
      M.BBi52.ch27
      M.i47.ch20
      M.N.i37.ch6
      M.i39.ch0
    }
    packet Pk1 group 3 {
      M.i29.ch2
      M.i59.ch0
      K.i31.ch21
      M.i51.ch16
      M.i26.ch8
      M.i56.ch4
      M.i49.ch24
      K.i35.ch22
      M.i33.ch7
      M.i45.ch0
      M.i33.ch3
    }
    packet Pk2 group 2 {
      M.BBi52.ch11
      K.i31.ch14
      M.i58.ch29
      M.BBi52.ch1
      M.N.i44.ch1
      K.i31.ch3
      M.i58.ch28
      M.N.i44.ch0
      M.i33.ch28
      M.i58.ch32
      M.i39.ch12
    }
    packet Pk3 id 6 group 1 {
      M.i51.ch10
      M.i33.ch0
      K.i35.ch6
      M.i47.ch16
      M.i33.ch1
      M.BBi52.ch14
      M.i58.ch26
      M.i33.ch14
      M.BBi52.ch5
      M.i47.ch27
      M.i33.ch15
    }
    packet Pk4 group 0 {
      M.i26.ch5
      M.i26.ch7
      M.i47.ch31
      M.i33.ch5
      M.i26.ch0
      K.i35.ch14
      M.i33.ch11
      M.N.i41.ch2
      M.i58.ch3
      M.BBi52.ch19
      K.i35.ch0
    }
    packet Pk5 group 2 {
      M.Aai42.ch3
      M.i58.ch18
      M.i56.ch0
      K.i40.ch9
      M.i33.ch2
      M.BBi52.ch25
      M.i49.ch7
      M.i51.ch21
      M.i47.ch9
      M.Aai42.ch0
      M.BBi52.ch28
    }
    packet Pk6 id 12 group 3 {
      M.i32.ch7
      M.i33.ch22
      M.i28.ch4
      M.BBi52.ch7
      K.i40.ch10
      M.i47.ch15
      M.i46.ch1
      i50.ch3
      K.i35.ch9
      M.i33.ch26
      M.i58.ch14
    }
    packet Pk7 id 14 group 1 {
      M.i51.ch2
      M.N.i41.ch1
      M.i33.ch30
      M.i53.ch1
      M.N.i34.ch8
      M.N.i41.ch6
      M.i39.ch5
      M.N.i37.ch2
      M.i49.ch25
      M.i33.ch24
      M.i39.ch32
    }
    packet Pk8 id 16 group 1 {
      M.i47.ch28
      M.i58.ch12
      M.i49.ch0
      K.i31.ch11
      i50.ch4
      K.i31.ch2
      M.i39.ch26
      M.i32.ch5
      M.i51.ch22
      M.i58.ch25
      K.i31.ch8
    }
    packet Pk9 id 18 group 3 {
      M.i33.ch27
      M.i58.ch5
      M.i46.ch10
      M.i29.ch0
      M.N.i34.ch5
      M.i49.ch15
      M.i39.ch19
      M.i51.ch28
      M.i47.ch11
      M.i33.ch23
      M.i49.ch30
    }
    packet Pk10 group 3 {
      M.i56.ch2
      M.i58.ch24
      M.i51.ch14
      M.i53.ch2
      M.i51.ch26
      M.i28.ch0
      M.i32.ch3
      M.i29.ch1
      M.i49.ch20
      K.i40.ch2
      M.BBi52.ch26
    }
    packet Pk11 group 1 {
      K.i31.ch28
      M.i51.ch0
      M.i46.ch3
      M.i59.ch4
      M.i46.ch6
      M.i30.ch1
      K.i31.ch0
      M.i33.ch32
      M.i47.ch19
      K.i31.ch17
      M.i26.ch1
    }
    packet Pk12 group 3 {
      M.i56.ch3
      M.i39.ch23
      M.i39.ch27
      M.i47.ch12
      K.i35.ch32
      M.i49.ch6
      K.i35.ch25
      M.i39.ch10
      K.i40.ch4
      K.i40.ch1
      M.i58.ch10
    }
    packet Pk13 id 26 group 0 {
      M.i58.ch16
      M.i47.ch25
      M.N.i41.ch10
      K.i31.ch9
      M.i51.ch13
      M.i46.ch0
      K.i40.ch0
      M.N.i34.ch6
      M.i47.ch1
      M.i26.ch10
      M.i39.ch2
    }
    packet Pk14 id 28 group 2 {
      M.i58.ch8
      M.i51.ch23
      K.i35.ch5
      M.i58.ch19
      K.i35.ch10
      M.i49.ch32
      M.i47.ch0
      M.N.i34.ch7
      M.i47.ch17
      M.i46.ch11
      M.i51.ch8
    }
    packet Pk15 group 0 {
      M.i30.ch2
      M.N.i34.ch1
      K.i54.ch2
      K.i35.ch16
      M.i49.ch9
      M.i39.ch15
      K.i31.ch12
      M.N.i44.ch4
      M.i39.ch16
      K.i31.ch23
      K.i31.ch5
    }
    packet Pk16 id 32 group 3 {
      M.Aai42.ch4
      K.i35.ch17
      M.i49.ch28
      M.i51.ch1
      M.i33.ch31
      K.i31.ch30
      M.i39.ch18
      M.BBi52.ch20
      M.i49.ch14
      M.i51.ch30
      K.i35.ch26
      M.BBi52.ch20
    }
    packet Pk17 group 1 {
      M.i49.ch22
      M.i49.ch16
      M.i47.ch29
      M.i26.ch9
      M.i46.ch9
      M.i57.ch4
      M.N.i37.ch7
      M.i58.ch30
      K.i35.ch21
      M.N.i37.ch4
      K.i35.ch1
    }
    packet Pk18 id 36 group 0 {
      M.i49.ch10
      M.i39.ch8
      M.i57.ch3
      M.i56.ch11
      M.BBi52.ch6
      K.i40.ch5
      M.i47.ch8
      M.i58.ch2
      M.i39.ch13
      K.i35.ch27
      M.i58.ch13
    }
    packet Pk19 id 38 group 3 {
      M.i45.ch1
      M.BBi52.ch18
      M.i51.ch11
      K.i31.ch32
      M.i53.ch0
      M.i26.ch11
      K.i35.ch4
      M.i59.ch1
      M.BBi52.ch24
      M.i39.ch3
      M.i45.ch2
      M.i45.ch1
    }
    packet Pk20 id 40 group 0 {
      M.i49.ch18
      M.i33.ch10
      M.i47.ch24
      M.i33.ch9
      M.i47.ch14
      M.i33.ch17
      M.i47.ch32
      M.N.i37.ch5
      M.BBi52.ch10
      M.i51.ch19
      M.i39.ch30
    }
    packet Pk21 group 3 {
      M.i58.ch17
      M.N.i37.ch3
      K.i31.ch16
      M.i49.ch17
      M.i49.ch1
      M.i39.ch31
      M.N.i34.ch0
      K.i35.ch2
      M.i33.ch12
      K.i31.ch18
      M.i49.ch27
    }
    packet Pk22 group 1 {
      M.i53.ch3
      M.BBi52.ch22
      M.i39.ch17
      M.N.i44.ch2
      M.i46.ch4
      M.BBi52.ch3
      M.i29.ch3
      K.i31.ch13
      M.i51.ch17
      K.i31.ch1
      M.i53.ch8
    }
    packet Pk23 id 46 group 3 {
      M.N.i41.ch0
      M.i29.ch4
      M.i33.ch6
      K.i35.ch18
      M.i58.ch27
      M.i58.ch9
      K.i31.ch25
      M.i26.ch3
      M.i56.ch8
      K.i35.ch24
      M.i33.ch8
    }
    packet Pk24 id 48 group 1 {
      i50.ch0
      M.i47.ch5
      K.i31.ch10
      M.i49.ch12
      M.i47.ch18
      K.i35.ch20
      M.i28.ch2
      M.i58.ch6
      K.i35.ch12
      M.N.i41.ch5
      M.i32.ch11
    }
    packet Pk25 id 50 group 1 {
      M.i39.ch9
      M.i51.ch29
      M.i53.ch7
      M.i51.ch4
      M.i28.ch1
      K.i54.ch1
      M.i53.ch9
      M.i47.ch7
      K.i31.ch15
      M.i46.ch7
      M.i26.ch6
    }
    packet Pk26 group 1 {
      M.i32.ch10
      M.i32.ch6
      M.i30.ch0
      M.i56.ch9
      M.i49.ch4
      K.i35.ch31
      M.i49.ch8
      M.i39.ch20
      M.N.i37.ch1
      M.i51.ch32
      M.i58.ch15
      M.i49.ch8
    }
    packet Pk27 id 54 group 0 {
      M.i47.ch23
      M.BBi52.ch31
      M.i39.ch14
      M.i56.ch1
      M.i33.ch19
      M.i51.ch6
      M.i51.ch7
      M.i26.ch4
      M.i32.ch1
      K.i54.ch4
      M.i47.ch2
    }
    packet Pk28 id 56 group 1 {
      M.i58.ch22
      M.i33.ch29
      M.i51.ch3
      M.N.i41.ch4
      M.i47.ch22
      M.i45.ch3
      M.i51.ch24
      M.i33.ch25
      M.N.i34.ch3
      K.i35.ch30
      K.i40.ch7
      M.N.i41.ch4
    }
    packet Pk29 group 2 {
      i50.ch2
      M.i32.ch2
      K.i31.ch29
      M.N.i41.ch3
      M.i51.ch27
      M.i33.ch4
      K.i40.ch6
      M.i56.ch6
      K.i35.ch7
      M.i51.ch31
    }
    packet Pk30 group 1 {
      K.i31.ch6
      M.N.i44.ch3
      M.i47.ch30
      M.i57.ch0
      M.i57.ch2
      i50.ch1
      M.i39.ch4
      M.i58.ch21
      M.i58.ch0
      K.i31.ch4
    }
    packet Pk31 group 3 {
      K.i31.ch7
      M.i33.ch13
      M.i33.ch20
      M.i49.ch26
      M.i58.ch31
      K.i40.ch3
      M.i32.ch9
      K.i31.ch31
      M.BBi52.ch32
      M.N.i41.ch9
    }
    packet Pk32 group 0 {
      M.i33.ch21
      M.i51.ch12
      M.i53.ch6
      M.i49.ch13
      M.i51.ch9
      M.BBi52.ch29
      M.i46.ch8
      M.i59.ch3
      K.i31.ch22
      M.i30.ch4
    }
  } omit {
    M.Aai42.ch2
    K.i35.ch11
    K.i54.ch0
    M.i39.ch6
    M.BBi52.ch2
    M.i47.ch21
    M.i51.ch25
    M.i32.ch4
    M.i45.ch4
    M.i53.ch5
    M.BBi52.ch12
    M.i28.ch3
    M.i47.ch4
    M.N.i37.ch0
    K.i31.ch26
    M.i51.ch18
    K.i35.ch28
    M.N.i41.ch8
    M.i39.ch25
    M.i56.ch7
    M.i47.ch6
    M.i39.ch7
    M.i39.ch11
    M.BBi52.ch30
    M.BBi52.ch16
    K.i31.ch27
    M.i51.ch20
    M.i51.ch15
    M.BBi52.ch4
    M.i58.ch11
    M.i47.ch10
    M.i49.ch21
    M.i49.ch3
    M.i33.ch16
    M.i26.ch2
    K.i31.ch20
    M.i57.ch1
    K.i35.ch15
    M.i56.ch5
    M.i39.ch28
    M.i39.ch22
    K.i40.ch8
    M.BBi52.ch0
    M.i39.ch1
    M.i53.ch11
    K.i35.ch23
    M.i30.ch3
    M.BBi52.ch23
    M.i53.ch10
    M.N.i41.ch11
    M.i49.ch5
    M.i58.ch7
    M.i49.ch23
    K.i40.ch11
    M.i49.ch19
    M.Aai42.ch1
    M.i49.ch11
    M.i33.ch18
    M.N.i37.ch8
    M.i49.ch2
    M.i47.ch26
    M.BBi52.ch13
    K.i31.ch19
    K.i35.ch3
    K.i35.ch13
    M.i58.ch20
    M.N.i34.ch2
    M.N.i41.ch7
    M.BBi52.ch17
    K.i35.ch8
    M.i47.ch3
    M.BBi52.ch21
    K.i35.ch19
    M.i49.ch31
    M.i32.ch0
    M.i58.ch4
    M.BBi52.ch15
    M.i49.ch29
    M.N.i34.ch4
    M.i46.ch5
    M.i47.ch13
    M.i39.ch21
    M.i56.ch10
    M.i51.ch5
    K.i54.ch3
    M.i59.ch2
    M.i46.ch2
    K.i35.ch29
    M.i39.ch29
    K.i31.ch24
  }
  telemetry packets PS4 {
    packet Pk0 group 1 {
      M.i47.ch5
      M.i51.ch7
      M.i32.ch9
      M.i58.ch24
      M.BBi52.ch9
      M.i51.ch17
      M.i47.ch12
      M.i51.ch21
      M.BBi52.ch15
      M.i39.ch27
      M.i26.ch5
      M.i32.ch10
      M.BBi52.ch2
      K.i40.ch3
      K.i35.ch7
      M.i58.ch4
      M.i49.ch15
      K.i35.ch27
      M.i57.ch2
      M.i32.ch1
      M.N.i34.ch0
      K.i31.ch22
      M.i51.ch2
      M.i33.ch24
      K.i31.ch24
      M.i49.ch20
      M.i47.ch22
      M.i30.ch4
      M.i57.ch0
      M.i49.ch20
    }
    packet Pk1 id 2 group 3 {
      M.BBi52.ch19
      M.i28.ch2
      M.i49.ch1
      M.i47.ch17
      M.i47.ch8
      M.i26.ch9
      K.i31.ch3
      M.i46.ch6
      M.i58.ch31
      K.i31.ch18
      M.i33.ch8
      M.i33.ch16
      M.i39.ch23
      M.i58.ch26
      M.N.i37.ch4
      K.i35.ch26
      M.i45.ch3
      M.N.i41.ch0
      M.i58.ch14
      K.i31.ch17
      M.i47.ch32
      M.i49.ch31
      M.i51.ch16
      K.i31.ch29
      M.BBi52.ch8
      M.i58.ch5
      M.i46.ch4
      M.i49.ch24
      M.i33.ch17
    }
    packet Pk2 id 4 group 0 {
      M.i51.ch25
      M.i47.ch23
      M.i39.ch14
      M.N.i37.ch6
      M.i58.ch17
      K.i35.ch3
      M.i53.ch3
      M.N.i41.ch2
      K.i35.ch20
      M.i58.ch25
      M.i51.ch18
      M.BBi52.ch24
      M.i29.ch3
      M.BBi52.ch21
      M.i26.ch7
      K.i31.ch7
      K.i31.ch28
      M.i32.ch5
      M.i49.ch25
      M.i39.ch10
      M.i56.ch7
      M.i39.ch6
      M.i47.ch19
      M.BBi52.ch22
      M.i58.ch19
      M.i32.ch0
      i50.ch2
      M.i49.ch29
      M.Aai42.ch4
    }
    packet Pk3 id 6 group 0 {
      M.i56.ch10
      M.i58.ch1
      M.i51.ch10
      K.i35.ch13
      M.i47.ch1
      M.i51.ch28
      M.i32.ch7
      K.i40.ch5
      M.i59.ch0
      M.i49.ch17
      K.i31.ch19
      M.BBi52.ch13
      K.i35.ch32
      M.i47.ch10
      M.i58.ch30
      M.i26.ch3
      M.i46.ch2
      M.i33.ch31
      M.N.i41.ch4
      M.i33.ch15
      M.i33.ch2
      M.i33.ch19
      M.Aai42.ch1
      M.i39.ch8
      M.i57.ch1
      M.BBi52.ch20
      M.i49.ch18
      K.i31.ch23
      M.i39.ch3
    }
    packet Pk4 group 1 {
      M.N.i34.ch4
      M.N.i44.ch2
      M.i51.ch3
      K.i54.ch1
      M.i47.ch14
      K.i40.ch4
      M.BBi52.ch3
      K.i31.ch15
      M.i45.ch1
      M.BBi52.ch10
      M.i45.ch0
      M.i47.ch20
      M.i51.ch6
      M.i56.ch5
      M.i51.ch14
      M.i32.ch11
      M.N.i44.ch4
      M.i53.ch10
      M.N.i37.ch7
      M.i47.ch31
      M.i39.ch2
      M.N.i44.ch3
      M.N.i44.ch1
      M.i28.ch0
      K.i31.ch14
      M.i51.ch23
      M.i58.ch0
      K.i31.ch16
      K.i31.ch13
    }
    packet Pk5 group 1 {
      M.i39.ch16
      M.i51.ch29
      M.i30.ch1
      K.i31.ch11
      M.i58.ch21
      M.i59.ch4
      K.i54.ch4
      M.i28.ch1
      M.i51.ch8
      M.N.i41.ch6
      M.i49.ch7
      M.N.i34.ch1
      M.i32.ch4
      M.N.i41.ch5
      M.i47.ch30
      M.i58.ch28
      K.i40.ch6
      M.i33.ch29
      M.i39.ch28
      M.i56.ch11
      M.i56.ch4
      M.N.i37.ch1
      M.i32.ch8
      M.i57.ch3
      M.i58.ch12
      M.i53.ch0
      M.i49.ch19
      M.i49.ch23
      M.i45.ch2
    }
    packet Pk6 group 0 {
      K.i35.ch1
      M.i33.ch11
      M.i58.ch16
      M.i39.ch5
      K.i35.ch12
      M.i47.ch16
      M.i39.ch17
      M.BBi52.ch14
      K.i31.ch1
      K.i35.ch6
      K.i40.ch10
      M.i39.ch20
      M.i46.ch5
      M.i51.ch20
      M.i58.ch15
      K.i31.ch21
      M.BBi52.ch28
      M.i58.ch20
      M.i33.ch22
      M.i47.ch25
      M.i39.ch1
      M.i28.ch4
      M.i46.ch9
      M.i58.ch18
      M.i47.ch4
      K.i40.ch2
      M.i56.ch1
      M.i49.ch22
    }
    packet Pk7 group 2 {
      K.i31.ch0
      M.i47.ch21
      M.N.i37.ch0
      M.i47.ch27
      M.i45.ch4
      M.i51.ch22
      M.i49.ch28
      M.N.i37.ch3
      K.i35.ch31
      M.N.i34.ch7
      K.i35.ch30
      M.i47.ch28
      M.BBi52.ch32
      M.i57.ch4
      M.Aai42.ch2
      M.i46.ch0
      K.i40.ch9
      M.BBi52.ch12
      M.BBi52.ch25
      M.i39.ch0
      M.i33.ch23
      M.i49.ch0
      M.BBi52.ch0
      M.i51.ch1
      M.BBi52.ch1
      M.i28.ch3
      K.i40.ch11
      M.i33.ch3
    }
    packet Pk8 group 2 {
      M.BBi52.ch6
      M.i26.ch0
      M.i49.ch14
      M.i33.ch12
      M.i29.ch2
      K.i35.ch15
      M.i58.ch3
      M.i33.ch7
      M.i58.ch22
      M.i58.ch11
      K.i54.ch0
      M.i51.ch0
      M.i46.ch10
      M.i46.ch8
      M.i46.ch7
      M.i51.ch9
      M.i56.ch9
      M.N.i34.ch3
      M.i49.ch10
      M.i33.ch0
      M.i49.ch30
      M.i46.ch11
      M.i39.ch9
      M.i46.ch1
      M.i49.ch16
      M.i26.ch4
      M.i56.ch3
      K.i31.ch6
    }
  } omit {
    M.i49.ch5
    K.i31.ch26
    M.i39.ch32
    M.BBi52.ch27
    K.i31.ch30
    M.i33.ch5
    M.i49.ch6
    M.i39.ch15
    M.BBi52.ch5
    M.i51.ch19
    M.i53.ch4
    M.i33.ch18
    M.BBi52.ch7
    M.N.i41.ch7
    M.i33.ch27
    M.i47.ch13
    M.i49.ch27
    M.BBi52.ch26
    M.i26.ch10
    M.i49.ch21
    K.i35.ch14
    M.i53.ch5
    M.i53.ch9
    M.i51.ch13
    M.i58.ch8
    M.i49.ch32
    M.i47.ch2
    M.N.i37.ch8
    M.i33.ch30
    M.i53.ch11
    K.i35.ch23
    M.i33.ch14
    K.i35.ch21
    M.i39.ch12
    M.i49.ch9
    K.i31.ch5
    M.N.i41.ch1
    M.i49.ch26
    M.i56.ch0
    M.i58.ch10
    M.i47.ch7
    M.i58.ch9
    K.i54.ch3
    M.i49.ch8
    K.i31.ch31
    M.i51.ch30
    M.i51.ch26
    M.i33.ch21
    M.i49.ch12
    M.N.i41.ch11
    M.i47.ch18
    M.i39.ch7
    K.i40.ch0
    M.i59.ch2
    M.i32.ch2
    M.Aai42.ch0
    M.i32.ch6
    M.i33.ch20
    K.i35.ch29
    M.i33.ch6
    M.i30.ch2
    i50.ch1
    K.i31.ch9
    M.N.i37.ch5
    M.i58.ch27
    K.i35.ch4
    M.i26.ch11
    K.i31.ch27
    M.i58.ch13
    M.i53.ch2
    K.i40.ch8
    K.i54.ch2
    M.i39.ch31
    M.i59.ch1
    M.i47.ch6
    M.i33.ch9
    M.i39.ch19
    M.i39.ch30
    M.i33.ch26
    M.i29.ch0
    M.i47.ch11
    M.BBi52.ch16
    M.i46.ch3
    M.N.i44.ch0
    K.i31.ch32
    M.i33.ch32
    M.N.i41.ch8
    M.i51.ch32
    M.N.i34.ch5
    M.i47.ch29
    M.BBi52.ch23
    K.i31.ch8
    K.i31.ch4
    K.i31.ch25
    M.i39.ch13
    K.i35.ch22
    K.i35.ch5
    M.i51.ch31
    M.i26.ch6
    M.i51.ch27
    M.i58.ch32
    M.i33.ch1
    M.i58.ch7
    i50.ch4
    M.BBi52.ch18
    M.i33.ch4
    M.i47.ch26
    M.i47.ch24
    M.i51.ch11
    M.BBi52.ch31
    K.i35.ch19
    M.i47.ch3
    M.N.i34.ch2
    M.i49.ch11
    K.i35.ch2
    M.i39.ch22
    M.i53.ch6
    i50.ch3
    M.i26.ch8
    M.i32.ch3
    M.i59.ch3
    M.i30.ch0
    M.i49.ch13
    M.i56.ch6
    K.i31.ch10
    K.i35.ch17
    K.i35.ch28
    M.i39.ch11
    i50.ch0
    M.N.i41.ch3
    M.i29.ch1
    K.i35.ch10
    M.i58.ch6
    M.BBi52.ch4
    M.i26.ch2
    M.N.i34.ch8
    M.i53.ch8
    K.i35.ch18
    M.N.i41.ch9
    M.i47.ch0
    M.i53.ch1
    M.BBi52.ch11
    M.i56.ch2
    M.i39.ch21
    M.i49.ch3
    M.i33.ch28
    M.i39.ch29
    K.i35.ch25
    M.i33.ch10
    M.i39.ch25
    M.i47.ch9
    K.i35.ch8
    M.i49.ch4
    M.i39.ch18
    K.i31.ch2
    M.i58.ch29
    M.Aai42.ch3
    M.N.i41.ch10
    K.i35.ch11
    K.i35.ch9
    K.i31.ch12
    M.BBi52.ch17
    M.i58.ch23
    M.i53.ch7
    K.i40.ch1
    M.i51.ch12
    K.i40.ch7
    K.i35.ch16
    M.i49.ch2
    M.i26.ch1
    M.BBi52.ch30
    M.i33.ch13
    M.i51.ch4
    M.i47.ch15
    M.i58.ch2
    M.i29.ch4
    M.N.i34.ch6
    K.i31.ch20
    M.N.i37.ch2
    M.i39.ch24
    K.i35.ch0
    M.i51.ch5
    M.i39.ch4
    M.i33.ch25
    M.i56.ch8
    M.i51.ch15
    M.i30.ch3
    M.i51.ch24
    M.BBi52.ch29
    K.i35.ch24
    M.i39.ch26
  }
}
}
topology Top63 {
  instance M.i56
  instance K.i35
  instance M.i58
  instance M.i36
  instance M.i49
  instance M.i33
  instance i50
  instance M.i51
  instance M.i57
  connections G0 {
    M.i36.x3o12 -> K.i35.pi15[0]
    M.i56.x4o3[0] -> K.i35.pi17
    i50.po1[0] -> M.i58.pi32
    M.i49.po11 -> i50.pi8
    M.i57.x1o7 -> i50.pi6[1]
    M.i57.x4o3[0] -> i50.x1i2[0]
    M.i51.po11 -> M.i56.pi4
    M.i58.po25 -> M.i56.x4i7
    M.i56.x4o0 -> M.i56.x4i13[0]
  }
  connections G1 {
    M.i56.x4o11[0] -> K.i35.pi22[1]
    K.i35.po25 -> K.i35.pi7
    i50.po4 -> M.i57.x4i1[0]
  }
  connections G2 {
    M.i49.po25[0] -> M.i58.pi20
    M.i51.po18[0] -> M.i58.pi10[0]
    M.i51.po21[0] -> M.i51.pi10[0]
    i50.x4o5 -> M.i36.x3i0
    M.i49.po1 -> M.i56.x0i4[2]
    K.i35.po12 -> M.i36.x1i2[0]
    M.i57.x4o3[1] -> M.i33.pi17
    M.i49.po11[1] -> M.i49.pi32
    i50.x4o16[0] -> M.i51.pi31[0]
    M.i57.x4o6[0] -> M.i58.pi0
    M.i58.po21 -> M.i36.x4i8[2]
    M.i49.po4[0] -> i50.x4i13
    M.i51.po1 -> M.i51.pi29
    i50.x4o0 -> K.i35.pi29
    K.i35.po4 -> M.i56.x4i13
    M.i51.po2[0] -> M.i56.x4i4
    i50.po3[0] -> M.i36.x4i10
    M.i49.po4 -> M.i58.pi10[0]
    M.i58.po26 -> M.i49.pi13[1]
    M.i36.x4o0[0] -> K.i35.pi13[1]
    M.i33.po26[0] -> M.i33.pi29
    M.i49.po1[1] -> K.i35.pi29[1]
    M.i51.po25 -> M.i56.x4i1
    M.i58.po27[0] -> M.i49.pi23[0]
    i50.x4o14 -> M.i56.x4i10
    M.i57.x4o9 -> i50.pi6[0]
    M.i33.po3 -> M.i57.x4i13[0]
    M.i58.po27 -> M.i58.pi8[1]
    M.i56.po1 -> M.i33.pi17
    M.i58.po6 -> M.i36.x1i5[1]
    K.i35.po28 -> M.i36.x3i14
  }
  connections G3 {
    M.i33.po28 -> M.i33.pi29
    K.i35.po18 -> M.i51.pi13[0]
    M.i36.x4o9 -> M.i36.x4i12
  }
  connections G4 {
    K.i35.po26 -> M.i51.pi10[1]
    M.i57.x4o0 -> i50.x4i8
    M.i58.po3 -> M.i36.x4i13
  }
}
module M {
deployment topology Top64 {
  instance i50
  instance M.i28
  instance M.i33
  instance M.i58
  instance M.i59
  instance M.N.i55
  instance M.i32
  instance M.BBi52
  instance M.i47
  import Top63
  instance M.i29
  instance M.i57
  instance K.i40
  instance M.N.i34
  instance i43
  instance M.i26
  instance M.i51
  instance M.Aai42
  instance M.i49
  instance K.i31
  instance M.i48
  instance M.N.i41
  instance M.i46
  instance M.i56
  instance M.i36
  instance M.N.i44
  instance M.i45
  instance M.i30
  instance BBi38
  instance M.i53
  instance M.N.i37
  instance M.i39
  instance K.i54
  instance M.Aai27
  connections G0 {
    M.Aai27.x4o9[0] -> M.i46.x4i12[1]
    M.N.i44.x1o6[0] -> M.N.i55.x3i7
  }
  connections G1 {
    M.i26.x4o15[0] -> M.N.i41.pi3
    M.N.i41.x4o5 -> M.Aai42.x4i7
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.i45.ch1
      K.i40.ch10
      M.i58.ch32
      M.i58.ch15
      M.Aai42.ch1
      M.i32.ch3
      M.i39.ch8
      M.i39.ch29
      M.i39.ch26
      M.i59.ch2
      M.i58.ch30
      M.i51.ch29
      M.i45.ch3
      M.N.i44.ch3
      K.i35.ch16
      K.i35.ch24
      M.i56.ch5
      M.i33.ch15
      M.N.i41.ch5
      M.i26.ch0
      M.i49.ch9
      M.i33.ch25
      M.N.i37.ch2
      M.i39.ch31
      K.i54.ch2
      M.i58.ch14
      M.i26.ch11
      K.i54.ch0
      M.i58.ch2
      M.N.i37.ch4
      M.i33.ch17
      K.i35.ch25
    }
    packet Pk1 id 2 group 1 {
      M.i51.ch30
      K.i31.ch28
      K.i40.ch1
      M.i53.ch0
      M.i26.ch8
      M.i58.ch9
      M.i33.ch9
      M.i39.ch0
      M.i51.ch31
      K.i35.ch0
      M.i39.ch24
      M.i58.ch29
      M.i47.ch11
      M.i33.ch14
      M.i53.ch2
      M.i47.ch10
      M.i29.ch2
      K.i35.ch5
      K.i31.ch32
      K.i35.ch1
      M.BBi52.ch17
      M.i49.ch28
      i50.ch2
      M.N.i41.ch10
      M.i47.ch20
      M.i47.ch9
      M.i51.ch8
      M.i33.ch20
      M.i39.ch2
      K.i40.ch0
      M.i33.ch10
    }
    packet Pk2 id 4 group 3 {
      M.i39.ch6
      M.i51.ch16
      M.i28.ch4
      M.i47.ch13
      M.BBi52.ch18
      K.i31.ch21
      M.i53.ch11
      K.i31.ch17
      M.i39.ch12
      K.i40.ch5
      M.N.i44.ch1
      M.i59.ch1
      M.i56.ch4
      M.i33.ch21
      M.i39.ch5
      M.i51.ch21
      M.i33.ch32
      M.i32.ch6
      K.i35.ch31
      M.i45.ch4
      M.i33.ch8
      M.i58.ch18
      M.i51.ch12
      K.i35.ch19
      i50.ch1
      K.i31.ch10
      M.N.i34.ch5
      K.i40.ch7
      M.i29.ch3
      M.i51.ch5
      M.BBi52.ch3
    }
    packet Pk3 id 6 group 3 {
      M.i49.ch5
      K.i40.ch8
      M.i49.ch17
      M.i26.ch6
      M.i51.ch15
      M.N.i37.ch6
      M.i56.ch7
      M.N.i34.ch6
      M.i26.ch10
      M.i51.ch24
      M.i47.ch27
      M.i49.ch24
      M.i49.ch12
      K.i31.ch26
      M.i47.ch7
      M.i32.ch8
      M.i58.ch5
      M.i47.ch0
      M.i49.ch14
      M.i28.ch2
      M.i49.ch10
      M.N.i34.ch0
      M.i49.ch1
      M.N.i41.ch1
      M.N.i37.ch8
      M.i46.ch9
      M.i49.ch15
      M.i56.ch2
      K.i31.ch5
      M.i56.ch8
      M.i51.ch9
    }
    packet Pk4 id 8 group 2 {
      M.i46.ch4
      M.i47.ch17
      M.i51.ch32
      M.i39.ch17
      M.N.i37.ch7
      K.i35.ch13
      M.N.i41.ch9
      M.i33.ch2
      M.N.i44.ch4
      M.i51.ch22
      K.i31.ch27
      M.BBi52.ch31
      M.i59.ch4
      M.N.i41.ch4
      K.i31.ch31
      M.i49.ch26
      M.i49.ch4
      K.i31.ch11
      M.i56.ch11
      M.i58.ch28
      M.i47.ch14
      M.BBi52.ch8
      M.BBi52.ch6
      K.i35.ch26
      M.BBi52.ch24
      M.i46.ch3
      M.i59.ch0
      M.i39.ch7
      M.i46.ch0
      M.i32.ch2
      M.i47.ch25
    }
    packet Pk5 group 2 {
      M.Aai42.ch0
      M.i49.ch11
      M.i32.ch0
      M.i47.ch2
      M.i39.ch10
      M.i33.ch13
      M.N.i41.ch7
      M.i58.ch27
      K.i40.ch2
      M.i30.ch1
      M.N.i34.ch8
      M.i39.ch13
      M.i58.ch12
      M.N.i37.ch3
      M.i56.ch1
      K.i31.ch29
      M.i26.ch2
      M.i33.ch26
      M.i39.ch32
      M.i58.ch22
      M.i47.ch15
      M.i32.ch7
      M.i49.ch0
      M.i58.ch31
      K.i31.ch3
      M.BBi52.ch11
      i50.ch3
      M.i58.ch25
      M.i49.ch30
      M.i58.ch11
      M.i47.ch16
    }
    packet Pk6 id 12 group 3 {
      K.i31.ch8
      M.N.i34.ch4
      M.BBi52.ch10
      M.i32.ch11
      M.i32.ch5
      M.i58.ch6
      M.i51.ch10
      M.BBi52.ch29
      M.i57.ch3
      M.i39.ch27
      M.i39.ch22
      M.i49.ch8
      M.N.i41.ch11
      K.i35.ch8
      M.i47.ch26
      K.i31.ch19
      M.N.i34.ch3
      M.i47.ch5
      M.Aai42.ch4
      M.i39.ch23
      M.i33.ch1
      K.i35.ch28
      M.i51.ch14
      M.i47.ch18
      M.i49.ch7
      K.i35.ch2
      M.i49.ch21
      K.i31.ch4
      M.i49.ch13
      M.BBi52.ch1
      M.i28.ch1
    }
  } omit {
    M.i26.ch3
    K.i54.ch3
    M.i33.ch6
    M.i46.ch10
    M.N.i41.ch8
    K.i35.ch6
    M.i39.ch11
    M.i39.ch3
    M.i47.ch6
    M.i47.ch4
    M.i47.ch24
    M.BBi52.ch14
    M.i58.ch21
    M.i33.ch19
    M.i33.ch22
    K.i35.ch18
    K.i31.ch0
    K.i35.ch14
    M.BBi52.ch28
    K.i31.ch30
    M.Aai42.ch2
    M.i51.ch1
    M.i33.ch31
    M.i39.ch20
    K.i35.ch9
    M.i46.ch6
    M.BBi52.ch25
    M.i46.ch8
    K.i35.ch20
    K.i31.ch2
    M.i39.ch1
    M.i51.ch28
    K.i31.ch23
    M.i33.ch24
    M.N.i41.ch2
    M.i46.ch11
    M.i47.ch30
    M.i47.ch32
    M.Aai42.ch3
    M.i58.ch7
    M.BBi52.ch12
    M.i46.ch5
    M.i39.ch18
    M.i45.ch2
    M.i33.ch12
    M.i39.ch16
    M.i58.ch3
    K.i31.ch22
    M.BBi52.ch5
    K.i35.ch7
    M.i26.ch4
    K.i31.ch12
    K.i40.ch9
    K.i35.ch23
    M.i32.ch4
    M.i51.ch13
    M.i33.ch28
    M.BBi52.ch16
    M.i39.ch14
    M.BBi52.ch9
    M.i51.ch7
    K.i31.ch13
    M.i29.ch4
    M.N.i41.ch3
    K.i35.ch32
    M.i58.ch20
    M.i53.ch1
    K.i31.ch9
    i50.ch0
    M.i33.ch4
    M.i49.ch18
    M.i47.ch8
    K.i31.ch25
    M.i51.ch27
    M.i51.ch17
    M.i28.ch0
    M.i33.ch11
    M.i57.ch4
    M.i53.ch3
    M.i46.ch7
    M.i56.ch6
    K.i35.ch4
    M.i32.ch10
    M.i58.ch13
    M.i49.ch3
    K.i35.ch15
    M.BBi52.ch7
    M.BBi52.ch20
    M.i47.ch22
    M.i32.ch1
    K.i40.ch3
    M.i33.ch16
    M.i46.ch1
    M.i53.ch4
    K.i35.ch17
    K.i35.ch30
    M.i58.ch4
    M.i33.ch30
    M.i47.ch31
    M.i39.ch19
    K.i35.ch12
    M.N.i34.ch7
    M.i51.ch2
    M.i53.ch8
    K.i40.ch11
    M.i53.ch5
    M.i58.ch24
    M.N.i34.ch2
    M.i49.ch16
    M.N.i37.ch0
    M.i39.ch4
    M.i58.ch19
    M.i30.ch4
    K.i35.ch3
    M.i58.ch16
    K.i35.ch21
    M.BBi52.ch0
    M.i49.ch22
    M.i33.ch23
    M.i47.ch28
    M.i51.ch11
    K.i35.ch22
    K.i31.ch18
    K.i31.ch7
    M.BBi52.ch26
    K.i31.ch14
    M.BBi52.ch22
    M.i33.ch0
    M.i39.ch28
    M.i51.ch3
    M.N.i34.ch1
    M.i58.ch0
    K.i31.ch6
    M.i49.ch31
    M.i49.ch19
    M.i49.ch20
    K.i31.ch16
    M.i47.ch29
    M.i49.ch25
    M.i51.ch23
    M.i56.ch3
    M.i28.ch3
    M.i56.ch0
    M.BBi52.ch23
    K.i40.ch4
    M.i51.ch18
    M.i30.ch3
    M.BBi52.ch21
    M.BBi52.ch13
    M.N.i44.ch0
    M.i33.ch5
    M.i39.ch25
    M.i58.ch26
    M.N.i37.ch1
    M.i47.ch1
    K.i31.ch24
    M.i29.ch0
    M.i33.ch29
    M.i51.ch20
    K.i40.ch6
    M.i49.ch6
    M.i47.ch3
    M.BBi52.ch19
    M.i49.ch2
    M.i47.ch12
    M.i30.ch0
    M.i57.ch2
    M.i56.ch10
    M.i58.ch17
    M.BBi52.ch4
    K.i31.ch1
    M.i47.ch23
    K.i35.ch29
    K.i54.ch1
    K.i35.ch27
    M.i49.ch29
    M.BBi52.ch30
    M.i53.ch10
    K.i35.ch11
    M.i39.ch15
    M.i51.ch25
    M.BBi52.ch2
    M.i47.ch19
    K.i31.ch20
    M.i30.ch2
    M.N.i41.ch0
    M.i51.ch19
    K.i35.ch10
    M.i53.ch9
    M.i58.ch1
    M.i32.ch9
    M.i29.ch1
    M.i56.ch9
    M.i58.ch8
    M.i58.ch23
    M.i33.ch3
    M.i57.ch1
    M.i26.ch5
    M.N.i44.ch2
    M.i49.ch32
    M.i49.ch27
    M.i39.ch30
    K.i54.ch4
    M.i51.ch0
    M.BBi52.ch27
    M.i33.ch18
    M.i47.ch21
    M.N.i41.ch6
    M.i51.ch6
    M.i53.ch6
    M.i53.ch7
    M.i26.ch7
    M.N.i37.ch5
    M.i39.ch9
    M.i26.ch1
    M.i26.ch9
    M.i33.ch7
    i50.ch4
    M.i39.ch21
    M.i49.ch23
    M.i58.ch10
    M.i51.ch4
    M.BBi52.ch15
    M.i46.ch2
    M.i57.ch0
    M.BBi52.ch32
    M.i45.ch0
    M.i59.ch3
    M.i33.ch27
    M.i51.ch26
    K.i31.ch15
  }
}
}
deployment topology Top65 {
  instance M.i59
  instance K.i54
  instance M.i45
  import Top63
  instance M.i57
  instance M.i53
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  event connections instance Fx.evLog { M.i59, M.i45, K.i54, M.i57, M.i53 }
  telemetry connections instance Fx.tlmDb
  text event connections instance Fx.txtLog
  time connections instance Fx.timeSrc { K.i54, M.i45, M.i59, M.i57, M.i53 }
  connections G0 {
    M.i59.x4o0 -> K.i54.x4i13
    M.i45.x1o6[0] -> M.i53.pi0
  }
  connections G1 {
    M.i59.x4o11 -> K.i54.x4i4
    M.i45.x4o0[0] -> M.i45.x4i8[4]
    M.i53.po1[0] -> K.i54.pi7[1]
    K.i54.x4o2 -> M.i59.pi0
    K.i54.x4o15[0] -> M.i53.pi3
    K.i54.po3 -> K.i54.x1i8[0]
    M.i59.x4o16[0] -> M.i45.x4i1
    M.i53.x4o3 -> M.i57.pi7[0]
    M.i53.x4o0[0] -> M.i53.pi0
    M.i45.x4o5[0] -> K.i54.x1i1
    M.i57.po1 -> M.i59.x4i12[1]
    M.i45.x1o6 -> K.i54.x4i8
    M.i53.x4o15 -> M.i59.pi7
    M.i53.x4o15 -> M.i53.pi3[0]
    M.i59.x4o2[0] -> M.i57.pi7[0]
    K.i54.po1[0] -> M.i45.pi6[2]
    M.i53.x4o2 -> M.i59.pi2
    M.i45.po1 -> K.i54.pi8
    M.i45.x1o0 -> M.i53.pi3
    K.i54.x4o2 -> M.i45.x1i2
    M.i53.x4o5 -> M.i53.x4i7
    M.i59.x4o15[0] -> M.i45.pi7
    M.i53.x4o16[0] -> M.i53.x4i4[1]
    M.i45.x4o11[0] -> M.i45.x4i7
    M.i53.x4o16[1] -> M.i59.x1i1[1]
    M.i45.po5[0] -> M.i59.x4i13
    M.i53.x4o0 -> M.i53.pi2[0]
    M.i59.x4o3 -> M.i59.pi2
    M.i45.x4o14[0] -> M.i53.x4i10
    M.i53.x4o0 -> K.i54.x4i8
  }
  connections G2 {
    M.i53.x4o9 -> K.i54.pi6
    K.i54.x4o5[0] -> M.i59.x4i4
    M.i59.x1o0 -> M.i45.x1i2
  }
  connections G3 {
    M.i45.x4o2[0] -> M.i57.pi2
    M.i59.po5 -> M.i59.x4i8
    K.i54.x4o2[2] -> M.i45.x1i2
    M.i57.x4o2[0] -> M.i59.pi0
    K.i54.x1o6[0] -> K.i54.x4i13
    M.i59.po4[0] -> M.i45.x4i4[1]
    M.i53.x4o6 -> M.i59.x4i1
    M.i53.x4o2 -> M.i45.x1i2[0]
    M.i59.x4o16[1] -> M.i53.x4i1[0]
    M.i59.po4 -> M.i53.x4i1
    M.i45.x4o3[0] -> M.i45.pi2
    K.i54.x4o0 -> M.i53.x4i8
    M.i45.x1o6[2] -> M.i45.x4i8
    M.i53.x4o15[2] -> K.i54.x1i2[0]
    K.i54.x1o7[0] -> M.i57.x1i8[3]
    M.i59.x1o6[0] -> K.i54.x4i8[2]
    K.i54.x4o6 -> M.i53.x4i7
    M.i59.po4 -> M.i53.x4i1[0]
    M.i53.x4o11[0] -> M.i57.x4i1
    M.i57.x4o14[0] -> M.i59.x1i3
    M.i45.x4o14 -> M.i45.x4i12[1]
    K.i54.x4o6 -> K.i54.x1i1
    M.i57.po4 -> M.i57.x4i4
  }
  connections G4 {
    M.i53.x4o6 -> M.i59.x1i1
    M.i57.x4o15 -> K.i54.pi2
    M.i59.x4o14[0] -> M.i57.pi6[0]
    M.i59.x4o6 -> M.i45.x4i1[0]
  }
  connections G5 {
    M.i45.po3 -> M.i53.x4i10[0]
    M.i45.x4o9[0] -> M.i53.x4i10
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      K.i35.ch25
      M.i49.ch21
      M.i56.ch8
      M.i33.ch18
      M.i58.ch10
      K.i35.ch11
      M.i53.ch3
      M.i51.ch17
      M.i51.ch32
      M.i51.ch17
    }
    packet Pk1 id 2 group 3 {
      M.i51.ch10
      M.i51.ch5
      M.i58.ch23
      M.i58.ch9
      K.i35.ch18
      M.i59.ch4
      M.i49.ch32
      M.i33.ch27
      M.i58.ch12
    }
    packet Pk2 id 4 group 0 {
      M.i49.ch4
      M.i51.ch28
      M.i49.ch11
      M.i49.ch27
      M.i49.ch1
      M.i49.ch20
      M.i49.ch16
      K.i35.ch1
      M.i49.ch8
    }
    packet Pk3 id 6 group 3 {
      M.i58.ch21
      M.i53.ch7
      K.i54.ch2
      M.i49.ch10
      M.i49.ch23
      K.i35.ch30
      M.i45.ch0
      M.i58.ch7
      K.i35.ch22
    }
    packet Pk4 group 2 {
      M.i33.ch4
      M.i51.ch19
      M.i33.ch30
      M.i33.ch25
      M.i58.ch31
      K.i35.ch19
      K.i54.ch3
      M.i58.ch6
      M.i49.ch12
      M.i58.ch6
    }
    packet Pk5 group 2 {
      M.i58.ch4
      M.i49.ch6
      K.i54.ch0
      M.i49.ch29
      M.i53.ch4
      M.i56.ch3
      M.i57.ch1
      M.i58.ch18
      M.i53.ch11
    }
    packet Pk6 id 12 group 1 {
      M.i33.ch7
      i50.ch2
      M.i49.ch26
      M.i51.ch9
      M.i56.ch10
      M.i45.ch2
      M.i51.ch6
      M.i51.ch18
    }
    packet Pk7 id 14 group 1 {
      M.i51.ch14
      M.i58.ch17
      M.i49.ch3
      M.i51.ch8
      M.i53.ch6
      M.i58.ch16
      M.i49.ch19
      M.i58.ch29
    }
    packet Pk8 id 16 group 2 {
      M.i59.ch1
      M.i51.ch12
      M.i33.ch21
      M.i56.ch4
      K.i35.ch32
      M.i59.ch3
      M.i56.ch11
      M.i49.ch25
    }
  } omit {
    i50.ch3
    M.i58.ch15
    K.i35.ch8
    M.i33.ch3
    M.i58.ch22
    M.i51.ch16
    K.i35.ch10
    M.i51.ch1
    K.i35.ch16
    M.i58.ch32
    M.i33.ch24
    i50.ch0
    M.i45.ch1
    M.i53.ch9
    M.i51.ch22
    M.i51.ch4
    M.i58.ch8
    M.i58.ch1
    M.i58.ch20
    M.i49.ch13
    M.i51.ch25
    M.i33.ch0
    K.i35.ch29
    M.i57.ch3
    M.i51.ch26
    M.i49.ch24
    M.i33.ch20
    M.i58.ch14
    K.i54.ch4
    M.i33.ch32
    M.i51.ch29
    M.i33.ch11
    M.i49.ch31
    M.i49.ch0
    M.i33.ch17
    M.i58.ch3
    K.i35.ch27
    M.i49.ch5
    M.i58.ch24
    M.i51.ch27
    K.i35.ch0
    M.i58.ch19
    M.i58.ch2
    M.i33.ch29
    K.i35.ch9
    M.i51.ch13
    M.i33.ch26
    M.i49.ch2
    M.i53.ch2
    M.i49.ch14
    M.i58.ch5
    M.i49.ch7
    M.i33.ch1
    M.i33.ch15
    M.i59.ch2
    K.i35.ch28
    M.i49.ch15
    M.i33.ch16
    i50.ch4
    K.i35.ch2
    M.i33.ch14
    M.i56.ch1
    M.i56.ch5
    K.i35.ch13
    M.i51.ch0
    M.i49.ch9
    M.i33.ch12
    M.i56.ch9
    M.i57.ch2
    M.i51.ch7
    M.i51.ch2
    M.i56.ch2
    K.i35.ch14
    M.i49.ch17
    M.i58.ch11
    M.i53.ch0
    M.i56.ch0
    M.i51.ch3
    K.i35.ch31
    M.i58.ch13
    M.i58.ch26
    M.i33.ch28
    K.i35.ch7
    K.i35.ch17
    M.i51.ch31
    M.i49.ch22
    M.i57.ch4
    M.i33.ch6
    M.i53.ch10
    K.i35.ch24
    M.i51.ch23
    M.i53.ch8
    M.i51.ch24
    M.i45.ch3
    K.i35.ch12
    M.i53.ch1
    M.i49.ch28
    M.i56.ch7
    K.i35.ch3
    M.i51.ch11
    K.i54.ch1
    M.i58.ch28
    M.i33.ch23
    M.i33.ch31
    M.i51.ch30
    K.i35.ch23
    M.i49.ch30
    M.i51.ch15
    M.i33.ch8
    i50.ch1
    M.i33.ch13
    M.i58.ch0
    M.i51.ch20
    M.i58.ch25
    K.i35.ch26
    M.i49.ch18
    M.i33.ch2
    M.i33.ch5
    M.i59.ch0
    K.i35.ch6
    M.i53.ch5
    M.i51.ch21
    M.i45.ch4
    M.i56.ch6
    K.i35.ch20
    K.i35.ch21
    M.i58.ch30
    M.i33.ch10
    M.i33.ch22
    K.i35.ch4
    M.i58.ch27
    K.i35.ch15
    M.i33.ch9
    M.i57.ch0
    K.i35.ch5
    M.i33.ch19
  }
  telemetry packets PS1 {
    packet Pk0 group 0 {
      K.i35.ch30
      K.i35.ch12
      M.i51.ch6
      K.i35.ch32
    }
    packet Pk1 group 3 {
      M.i45.ch3
      M.i49.ch30
      M.i56.ch3
      M.i33.ch15
    }
    packet Pk2 group 3 {
      K.i35.ch19
      M.i56.ch5
      M.i33.ch17
      M.i53.ch7
    }
    packet Pk3 id 6 group 1 {
      M.i51.ch5
      M.i49.ch20
      K.i35.ch27
      M.i49.ch13
    }
    packet Pk4 id 8 group 0 {
      M.i51.ch27
      K.i35.ch3
      M.i33.ch32
      M.i56.ch2
    }
    packet Pk5 id 10 group 1 {
      M.i59.ch4
      M.i49.ch16
      K.i54.ch1
      M.i53.ch10
    }
    packet Pk6 id 12 group 3 {
      M.i58.ch30
      M.i33.ch0
      M.i49.ch23
      M.i59.ch3
      M.i49.ch23
    }
    packet Pk7 group 3 {
      M.i58.ch17
      M.i49.ch1
      M.i49.ch5
      M.i59.ch0
    }
    packet Pk8 id 16 group 2 {
      M.i51.ch24
      M.i33.ch31
      K.i54.ch3
      M.i51.ch9
    }
    packet Pk9 id 18 group 1 {
      M.i33.ch14
      M.i53.ch0
      K.i35.ch11
      M.i33.ch23
    }
    packet Pk10 group 1 {
      M.i33.ch12
      M.i33.ch24
      M.i49.ch26
      M.i56.ch11
    }
    packet Pk11 id 22 group 3 {
      i50.ch2
      M.i51.ch10
      M.i51.ch32
      M.i49.ch24
    }
    packet Pk12 id 24 group 3 {
      K.i35.ch0
      M.i49.ch12
      M.i53.ch5
    }
    packet Pk13 group 3 {
      M.i45.ch0
      M.i58.ch2
      M.i45.ch2
    }
    packet Pk14 id 28 group 1 {
      i50.ch3
      M.i49.ch4
      K.i35.ch4
    }
    packet Pk15 group 0 {
      M.i51.ch18
      i50.ch0
      M.i56.ch9
    }
    packet Pk16 group 1 {
      K.i35.ch1
      M.i49.ch6
      M.i51.ch12
    }
    packet Pk17 id 34 group 0 {
      M.i49.ch0
      M.i53.ch9
      M.i33.ch22
    }
    packet Pk18 id 36 group 1 {
      M.i53.ch11
      M.i56.ch0
      M.i33.ch29
    }
    packet Pk19 group 1 {
      M.i58.ch1
      M.i49.ch15
      M.i58.ch29
    }
    packet Pk20 id 40 group 0 {
      M.i51.ch7
      M.i58.ch8
      M.i58.ch4
    }
    packet Pk21 group 0 {
      M.i53.ch2
      M.i51.ch26
      M.i51.ch23
    }
    packet Pk22 id 44 group 3 {
      M.i51.ch25
      M.i49.ch25
      M.i49.ch9
    }
    packet Pk23 group 0 {
      M.i33.ch13
      K.i54.ch4
      M.i49.ch18
    }
    packet Pk24 group 0 {
      M.i49.ch32
      M.i58.ch3
      M.i51.ch8
    }
    packet Pk25 group 1 {
      K.i35.ch21
      M.i56.ch8
      M.i49.ch22
    }
    packet Pk26 id 52 group 1 {
      M.i58.ch31
      M.i58.ch26
      M.i51.ch4
    }
    packet Pk27 group 3 {
      M.i56.ch4
      M.i58.ch11
      M.i58.ch6
      M.i58.ch6
    }
    packet Pk28 group 1 {
      M.i57.ch2
      K.i35.ch16
      M.i56.ch6
    }
    packet Pk29 id 58 group 2 {
      M.i58.ch9
      M.i51.ch3
      M.i33.ch30
    }
    packet Pk30 id 60 group 2 {
      K.i35.ch15
      M.i58.ch27
      M.i45.ch4
      M.i58.ch27
    }
    packet Pk31 id 62 group 1 {
      M.i58.ch19
      M.i49.ch8
      M.i33.ch20
      M.i58.ch19
    }
    packet Pk32 group 1 {
      M.i53.ch1
      M.i33.ch10
      K.i35.ch8
    }
  } omit {
    M.i59.ch1
    M.i49.ch28
    M.i58.ch23
    M.i58.ch25
    M.i58.ch15
    K.i35.ch24
    K.i35.ch6
    M.i33.ch5
    M.i51.ch21
    M.i53.ch8
    K.i54.ch0
    M.i49.ch27
    M.i51.ch22
    M.i51.ch11
    M.i51.ch19
    M.i49.ch14
    K.i35.ch9
    M.i33.ch26
    M.i57.ch0
    M.i53.ch6
    K.i35.ch20
    M.i49.ch21
    M.i51.ch14
    K.i35.ch14
    M.i51.ch13
    M.i33.ch8
    M.i33.ch16
    M.i33.ch6
    M.i49.ch31
    M.i56.ch10
    i50.ch1
    M.i51.ch1
    M.i58.ch21
    M.i49.ch7
    M.i33.ch1
    M.i49.ch17
    M.i51.ch17
    M.i51.ch16
    M.i58.ch20
    K.i35.ch5
    K.i35.ch25
    M.i59.ch2
    i50.ch4
    K.i35.ch26
    M.i57.ch1
    K.i54.ch2
    M.i33.ch19
    M.i33.ch7
    M.i33.ch27
    M.i58.ch13
    M.i58.ch5
    M.i33.ch11
    M.i49.ch11
    M.i51.ch28
    K.i35.ch29
    M.i58.ch12
    M.i57.ch3
    M.i58.ch10
    K.i35.ch2
    M.i49.ch10
    M.i56.ch1
    K.i35.ch28
    M.i33.ch25
    M.i51.ch0
    K.i35.ch10
    M.i58.ch24
    K.i35.ch13
    M.i58.ch28
    M.i45.ch1
    M.i53.ch4
    M.i58.ch22
    M.i49.ch3
    M.i58.ch7
    M.i58.ch18
    M.i49.ch29
    M.i49.ch19
    M.i56.ch7
    M.i33.ch3
    M.i33.ch4
    M.i51.ch2
    K.i35.ch7
    M.i53.ch3
    M.i33.ch28
    M.i51.ch20
    M.i49.ch2
    M.i57.ch4
    M.i58.ch16
    K.i35.ch23
    M.i33.ch18
    K.i35.ch17
    M.i58.ch0
    M.i33.ch21
    K.i35.ch22
    M.i33.ch2
    M.i51.ch30
    M.i33.ch9
    M.i58.ch14
    M.i51.ch29
    K.i35.ch31
    M.i51.ch31
    K.i35.ch18
    M.i51.ch15
    M.i58.ch32
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 3 {
      M.i58.ch22
      M.i33.ch13
      M.i33.ch18
      K.i35.ch3
    }
    packet Pk1 id 2 group 0 {
      M.i51.ch6
      M.i51.ch19
      M.i51.ch24
      M.i58.ch2
      M.i51.ch24
    }
    packet Pk2 id 4 group 2 {
      K.i35.ch13
      M.i49.ch31
      M.i53.ch7
      K.i54.ch1
    }
    packet Pk3 id 6 group 2 {
      K.i35.ch29
      M.i49.ch10
      M.i49.ch21
      K.i35.ch26
    }
    packet Pk4 id 8 group 0 {
      M.i49.ch2
      M.i49.ch4
      M.i33.ch28
      M.i59.ch1
    }
    packet Pk5 id 10 group 3 {
      M.i49.ch24
      M.i58.ch26
      M.i33.ch7
      M.i58.ch19
    }
    packet Pk6 id 12 group 1 {
      M.i51.ch16
      M.i33.ch4
      K.i35.ch8
      M.i58.ch25
    }
    packet Pk7 group 0 {
      M.i51.ch11
      M.i53.ch2
      K.i35.ch15
      K.i35.ch31
    }
    packet Pk8 group 1 {
      M.i33.ch5
      K.i35.ch12
      M.i49.ch20
      M.i49.ch23
    }
    packet Pk9 group 2 {
      M.i49.ch25
      M.i33.ch9
      M.i58.ch9
      M.i51.ch18
    }
    packet Pk10 id 20 group 3 {
      M.i59.ch2
      M.i58.ch21
      M.i57.ch4
      K.i35.ch14
      M.i59.ch2
    }
    packet Pk11 group 3 {
      M.i49.ch7
      K.i35.ch2
      M.i33.ch1
      M.i45.ch4
    }
    packet Pk12 group 0 {
      M.i49.ch12
      K.i35.ch7
      M.i58.ch31
      M.i51.ch21
    }
    packet Pk13 id 26 group 0 {
      M.i58.ch5
      M.i59.ch4
      M.i58.ch12
      M.i53.ch4
    }
    packet Pk14 id 28 group 3 {
      M.i58.ch6
      M.i56.ch3
      M.i45.ch2
      M.i58.ch30
    }
    packet Pk15 group 3 {
      M.i33.ch12
      M.i49.ch13
      M.i51.ch13
      M.i49.ch16
    }
    packet Pk16 id 32 group 3 {
      M.i56.ch8
      M.i53.ch3
      K.i35.ch16
      M.i33.ch20
    }
    packet Pk17 group 1 {
      K.i35.ch10
      M.i49.ch22
      M.i58.ch32
      M.i51.ch28
    }
    packet Pk18 group 1 {
      M.i58.ch0
      M.i51.ch31
      M.i53.ch1
      M.i33.ch17
    }
    packet Pk19 group 1 {
      M.i57.ch1
      M.i58.ch23
      M.i58.ch18
      M.i45.ch0
      M.i58.ch23
    }
    packet Pk20 id 40 group 2 {
      M.i51.ch26
      M.i33.ch6
      K.i35.ch6
      M.i49.ch0
    }
    packet Pk21 id 42 group 2 {
      M.i33.ch15
      M.i51.ch10
      K.i54.ch2
      i50.ch3
    }
    packet Pk22 id 44 group 0 {
      M.i49.ch9
      M.i33.ch14
      i50.ch4
      i50.ch0
    }
    packet Pk23 group 3 {
      M.i33.ch2
      K.i35.ch18
      M.i33.ch25
      M.i33.ch30
    }
    packet Pk24 group 0 {
      M.i57.ch0
      M.i53.ch9
      M.i51.ch1
    }
    packet Pk25 group 1 {
      M.i51.ch0
      K.i54.ch0
      M.i45.ch1
    }
    packet Pk26 id 52 group 2 {
      K.i35.ch24
      i50.ch2
      M.i33.ch11
    }
    packet Pk27 id 54 group 2 {
      M.i59.ch3
      M.i33.ch10
      M.i49.ch30
    }
    packet Pk28 id 56 group 1 {
      M.i33.ch8
      M.i51.ch9
      M.i49.ch14
    }
    packet Pk29 group 3 {
      M.i49.ch17
      M.i58.ch8
      M.i51.ch30
    }
    packet Pk30 group 3 {
      M.i33.ch31
      M.i33.ch26
      M.i33.ch3
    }
    packet Pk31 group 0 {
      K.i35.ch27
      M.i51.ch23
      M.i33.ch27
    }
    packet Pk32 group 0 {
      M.i58.ch15
      M.i33.ch22
      M.i53.ch8
    }
  } omit {
    M.i58.ch3
    M.i58.ch4
    M.i49.ch6
    M.i53.ch5
    M.i53.ch0
    K.i35.ch20
    M.i33.ch23
    M.i58.ch28
    M.i33.ch16
    M.i49.ch27
    K.i35.ch21
    K.i35.ch4
    M.i51.ch3
    M.i56.ch9
    M.i51.ch32
    M.i56.ch5
    M.i51.ch5
    M.i49.ch28
    K.i35.ch1
    K.i35.ch22
    M.i51.ch20
    M.i49.ch32
    M.i51.ch17
    M.i33.ch29
    M.i58.ch13
    M.i33.ch19
    i50.ch1
    M.i57.ch3
    M.i51.ch25
    K.i35.ch32
    M.i58.ch17
    M.i51.ch27
    K.i54.ch4
    M.i49.ch1
    M.i49.ch18
    M.i51.ch22
    M.i33.ch0
    M.i33.ch32
    K.i54.ch3
    M.i45.ch3
    K.i35.ch30
    K.i35.ch5
    M.i56.ch0
    M.i58.ch14
    K.i35.ch11
    M.i33.ch24
    M.i58.ch16
    M.i56.ch1
    M.i49.ch11
    M.i58.ch27
    M.i49.ch15
    M.i51.ch2
    M.i58.ch10
    M.i49.ch3
    M.i51.ch14
    M.i51.ch15
    M.i53.ch10
    M.i53.ch6
    M.i59.ch0
    K.i35.ch19
    M.i51.ch29
    M.i57.ch2
    M.i56.ch10
    K.i35.ch9
    M.i49.ch26
    M.i49.ch8
    K.i35.ch17
    K.i35.ch28
    K.i35.ch23
    M.i58.ch24
    M.i33.ch21
    M.i56.ch7
    M.i51.ch4
    K.i35.ch25
    M.i51.ch12
    M.i58.ch20
    K.i35.ch0
    M.i49.ch29
    M.i58.ch1
    M.i56.ch2
    M.i56.ch4
    M.i56.ch11
    M.i49.ch19
    M.i58.ch29
    M.i51.ch7
    M.i49.ch5
    M.i53.ch11
    M.i56.ch6
    M.i51.ch8
    M.i58.ch7
    M.i58.ch11
  }
  telemetry packets PS3 {
    packet Pk0 group 2 {
      M.i58.ch20
      M.i49.ch25
      M.i49.ch24
      M.i58.ch7
      M.i51.ch28
      M.i33.ch9
      M.i56.ch4
      M.i58.ch23
      i50.ch4
      M.i57.ch3
      M.i33.ch23
      M.i58.ch3
      M.i33.ch1
      M.i58.ch0
      M.i58.ch4
      M.i56.ch8
      M.i53.ch0
      M.i58.ch16
      M.i51.ch16
      K.i35.ch15
      M.i56.ch1
      M.i49.ch28
      K.i35.ch1
      M.i49.ch4
      M.i51.ch24
      K.i35.ch22
      K.i35.ch4
      K.i35.ch28
      K.i35.ch28
    }
    packet Pk1 id 2 group 0 {
      K.i35.ch3
      K.i35.ch29
      M.i49.ch22
      M.i56.ch9
      K.i54.ch4
      M.i58.ch6
      M.i49.ch9
      M.i51.ch0
      M.i53.ch3
      M.i49.ch2
      M.i49.ch18
      M.i58.ch21
      M.i58.ch27
      M.i51.ch22
      M.i33.ch18
      M.i33.ch17
      M.i49.ch10
      M.i45.ch4
      M.i53.ch8
      i50.ch3
      M.i49.ch1
      M.i51.ch11
      M.i33.ch22
      M.i49.ch29
      K.i35.ch24
      M.i51.ch8
      M.i33.ch3
      M.i49.ch12
    }
    packet Pk2 group 3 {
      M.i51.ch15
      M.i58.ch29
      M.i51.ch6
      M.i51.ch12
      M.i49.ch0
      M.i45.ch2
      M.i33.ch8
      K.i35.ch13
      M.i33.ch7
      M.i58.ch15
      M.i33.ch5
      M.i58.ch1
      M.i58.ch9
      M.i49.ch19
      M.i51.ch7
      M.i51.ch32
      M.i51.ch30
      M.i51.ch25
      M.i56.ch0
      M.i51.ch4
      M.i58.ch30
      M.i51.ch27
      K.i35.ch30
      M.i49.ch32
      K.i35.ch12
      M.i59.ch0
      K.i35.ch11
      M.i33.ch2
    }
    packet Pk3 group 2 {
      M.i58.ch8
      M.i49.ch23
      M.i59.ch4
      K.i35.ch9
      M.i58.ch32
      M.i33.ch16
      M.i53.ch11
      M.i51.ch14
      M.i33.ch12
      M.i51.ch29
      M.i51.ch17
      M.i53.ch2
      M.i53.ch10
      M.i33.ch20
      M.i53.ch5
      K.i54.ch2
      M.i58.ch17
      M.i58.ch13
      M.i51.ch9
      M.i51.ch1
      M.i58.ch19
      K.i35.ch0
      M.i33.ch25
      M.i33.ch27
      M.i33.ch24
      M.i49.ch15
      K.i35.ch10
      M.i49.ch14
    }
    packet Pk4 group 3 {
      M.i33.ch28
      M.i49.ch17
      M.i49.ch27
      M.i57.ch4
      K.i54.ch0
      M.i58.ch31
      M.i49.ch3
      M.i58.ch2
      M.i58.ch12
      K.i35.ch5
      M.i49.ch11
      i50.ch0
      M.i33.ch21
      M.i33.ch19
      K.i35.ch21
      M.i58.ch28
      M.i49.ch21
      M.i49.ch5
      K.i35.ch8
      M.i58.ch11
      M.i33.ch0
      M.i51.ch2
      M.i53.ch7
      K.i35.ch25
      M.i51.ch5
      K.i35.ch32
      K.i35.ch17
    }
  } omit {
    K.i35.ch2
    M.i33.ch32
    M.i45.ch1
    M.i33.ch30
    i50.ch2
    M.i58.ch14
    M.i53.ch9
    M.i33.ch29
    M.i56.ch5
    M.i33.ch14
    K.i35.ch7
    M.i51.ch13
    M.i49.ch16
    M.i51.ch19
    M.i53.ch6
    K.i35.ch31
    M.i56.ch6
    M.i45.ch3
    K.i54.ch1
    M.i33.ch11
    K.i35.ch14
    M.i51.ch20
    M.i51.ch18
    M.i57.ch2
    M.i57.ch0
    M.i49.ch13
    M.i51.ch26
    M.i33.ch4
    M.i33.ch10
    M.i58.ch5
    M.i49.ch30
    K.i35.ch20
    M.i33.ch26
    M.i49.ch7
    M.i53.ch1
    M.i56.ch11
    K.i35.ch16
    M.i58.ch22
    M.i59.ch1
    M.i51.ch10
    M.i49.ch20
    M.i51.ch3
    K.i35.ch19
    M.i59.ch3
    i50.ch1
    K.i35.ch23
    M.i33.ch13
    M.i49.ch8
    M.i45.ch0
    M.i58.ch10
    M.i51.ch23
    M.i58.ch18
    K.i54.ch3
    M.i57.ch1
    M.i58.ch26
    M.i58.ch24
    K.i35.ch26
    K.i35.ch27
    M.i56.ch10
    M.i33.ch6
    M.i53.ch4
    M.i49.ch26
    M.i56.ch2
    K.i35.ch18
    M.i33.ch31
    M.i51.ch21
    M.i33.ch15
    K.i35.ch6
    M.i49.ch6
    M.i51.ch31
    M.i56.ch7
    M.i59.ch2
    M.i49.ch31
    M.i58.ch25
    M.i56.ch3
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 3 {
      M.i33.ch30
      K.i35.ch29
      K.i54.ch1
      K.i35.ch6
      M.i51.ch28
      M.i33.ch23
      M.i33.ch26
      i50.ch4
      M.i58.ch17
    }
    packet Pk1 group 1 {
      M.i51.ch21
      M.i58.ch21
      M.i33.ch7
      M.i51.ch27
      K.i35.ch2
      M.i56.ch8
      M.i49.ch13
      M.i51.ch23
      M.i49.ch1
    }
    packet Pk2 id 4 group 0 {
      M.i33.ch22
      K.i35.ch10
      M.i33.ch32
      M.i56.ch2
      M.i57.ch1
      K.i35.ch30
      M.i51.ch19
      M.i56.ch11
      M.i58.ch27
    }
    packet Pk3 id 6 group 1 {
      M.i58.ch29
      M.i51.ch12
      K.i35.ch21
      M.i49.ch26
      M.i58.ch31
      K.i35.ch17
      M.i58.ch11
      M.i53.ch3
      K.i35.ch1
    }
    packet Pk4 id 8 group 2 {
      K.i35.ch9
      K.i35.ch18
      M.i45.ch1
      M.i33.ch29
      M.i51.ch22
      M.i33.ch3
      M.i56.ch9
      M.i58.ch0
    }
    packet Pk5 group 3 {
      M.i49.ch7
      K.i35.ch16
      M.i58.ch13
      M.i58.ch26
      M.i53.ch2
      M.i51.ch16
      M.i49.ch23
      K.i35.ch3
    }
    packet Pk6 group 1 {
      M.i51.ch0
      M.i59.ch4
      M.i49.ch10
      M.i49.ch27
      K.i35.ch22
      M.i49.ch16
      M.i58.ch22
      K.i35.ch4
      M.i58.ch22
    }
    packet Pk7 id 14 group 1 {
      M.i49.ch4
      M.i58.ch8
      M.i49.ch0
      M.i57.ch3
      M.i53.ch4
      K.i35.ch5
      M.i33.ch0
      M.i58.ch30
    }
    packet Pk8 group 1 {
      M.i33.ch10
      K.i35.ch26
      M.i51.ch32
      M.i49.ch12
      i50.ch0
      M.i51.ch14
      M.i51.ch1
      M.i49.ch11
    }
    packet Pk9 id 18 group 0 {
      M.i49.ch15
      M.i58.ch4
      K.i35.ch14
      M.i58.ch15
      M.i59.ch1
      M.i33.ch11
      M.i57.ch0
      M.i45.ch4
    }
    packet Pk10 group 3 {
      M.i53.ch7
      M.i58.ch20
      M.i49.ch29
      M.i58.ch3
      M.i51.ch11
      K.i54.ch4
      M.i33.ch13
      M.i33.ch5
      K.i54.ch4
    }
    packet Pk11 id 22 group 1 {
      M.i58.ch23
      M.i58.ch24
      M.i58.ch18
      M.i49.ch3
      M.i53.ch5
      M.i33.ch1
      M.i51.ch10
      M.i33.ch31
    }
  } omit {
    M.i51.ch20
    M.i49.ch31
    M.i49.ch20
    M.i33.ch19
    M.i58.ch6
    M.i58.ch5
    i50.ch1
    M.i51.ch5
    M.i56.ch0
    M.i45.ch3
    M.i49.ch30
    M.i57.ch4
    M.i56.ch4
    M.i33.ch8
    M.i49.ch9
    M.i51.ch8
    M.i58.ch1
    K.i54.ch3
    K.i35.ch7
    M.i49.ch5
    K.i35.ch15
    M.i33.ch2
    K.i54.ch0
    K.i35.ch0
    M.i53.ch9
    M.i49.ch21
    K.i35.ch32
    M.i51.ch25
    M.i33.ch17
    M.i56.ch6
    M.i58.ch10
    M.i49.ch8
    M.i51.ch31
    M.i56.ch5
    M.i51.ch29
    K.i35.ch8
    M.i58.ch2
    i50.ch3
    M.i45.ch2
    K.i35.ch25
    M.i33.ch24
    M.i51.ch9
    M.i33.ch18
    M.i58.ch14
    M.i58.ch7
    M.i58.ch16
    M.i51.ch24
    M.i58.ch32
    M.i49.ch24
    M.i51.ch6
    M.i33.ch6
    M.i33.ch15
    M.i58.ch12
    M.i45.ch0
    M.i59.ch2
    M.i58.ch9
    M.i51.ch15
    M.i33.ch20
    K.i54.ch2
    K.i35.ch24
    M.i51.ch2
    K.i35.ch19
    M.i51.ch7
    M.i57.ch2
    M.i51.ch26
    M.i33.ch16
    i50.ch2
    M.i51.ch18
    M.i49.ch25
    M.i49.ch17
    M.i49.ch2
    K.i35.ch31
    M.i49.ch28
    M.i59.ch0
    M.i51.ch4
    M.i49.ch14
    K.i35.ch28
    M.i33.ch27
    M.i56.ch1
    K.i35.ch20
    M.i56.ch3
    M.i51.ch3
    M.i49.ch32
    M.i53.ch6
    M.i51.ch30
    M.i33.ch12
    K.i35.ch27
    M.i51.ch17
    M.i33.ch21
    M.i49.ch22
    M.i49.ch6
    M.i56.ch7
    K.i35.ch11
    K.i35.ch23
    M.i49.ch19
    M.i51.ch13
    M.i33.ch25
    K.i35.ch13
    M.i33.ch28
    M.i49.ch18
    M.i33.ch9
    M.i59.ch3
    M.i53.ch8
    M.i58.ch25
    M.i53.ch10
    M.i56.ch10
    M.i58.ch28
    M.i33.ch14
    M.i53.ch1
    M.i33.ch4
    K.i35.ch12
    M.i58.ch19
    M.i53.ch0
    M.i53.ch11
  }
}
