module M {
dictionary struct S23 { f9: F64, f4: M.E1, f13: F32, f16: F32, f15: M.N.S16, f11: I8, f6: [1] U64, f12: M.E1, f0: U32, f3: U32, f5: I16, f7: U16, f8: [1] I64, f10: [1] U16, f2: U32, f1: K.S6, f14: I64 }
}
module M {
state machine AaSM28 {
  action a0
  action a1
  action a2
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
  initial enter C0
  choice C0 { if g0 enter C1 else enter S0 }
  choice C1 { if g1 enter C2 else do { a0 } enter S1 }
  choice C2 { if g0 enter C3 else do { a2, a0 } enter S0 }
  choice C3 { if g0 enter C4 else enter C8 }
  choice C4 { if g1 do { a1 } enter C5 else enter S0 }
  choice C5 { if g1 enter C6 else do { a0 } enter S0 }
  choice C6 { if g1 enter C7 else enter C8 }
  choice C7 { if g0 enter C8 else enter S1 }
  choice C8 { if g0 do { a1 } enter S0 else enter S1 }
  state S0 { on s5 do { a2, a2 } enter S1
    on s13 enter S1
    on s16 do { a2 }
    on s7 if g0 enter S0
    on s15 enter C0
    on s11 if g1 enter C5 }
  state S1 { on s8 enter C0 }
}
}
state machine SM25 {
  action a0
  action a1
  action a2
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
  initial enter S0
  choice C0 { if g0 enter S0 else enter S32 }
  state S0 { on s4 enter S1 }
  state S1 { on s7 do { a1, a1 } enter S2
    on s4 enter C0
    on s8 if g1 do { a1 } enter C0 }
  state S2 { on s8 enter S3
    on s7 enter S28
    on s0 do { a0, a1 } enter S10 }
  state S3 { on s5 enter S4
    on s4 enter S14
    on s0 if g0 do { a1 } enter S13 }
  state S4 { on s6 do { a0, a1 } enter S5
    on s3 do { a2 }
    on s1 enter S32 }
  state S5 { on s0 enter S6
    on s5 do { a2, a1 } enter S20
    on s2 enter C0
    on s4 enter C0
    on s6 if g0 enter C0 }
  state S6 { on s5 enter S7
    on s0 enter C0
    on s2 do { a1 } }
  state S7 { on s1 do { a1 } enter S8
    on s4 if g0 enter C0
    on s2 if g1 do { a1, a0 } enter S32
    initial enter Sub7
    state Sub7 }
  state S8 { on s3 enter S9
    on s0 do { a2 } enter S16
    on s5 do { a2 }
    on s7 do { a1 }
    on s1 do { a0 } }
  state S9 { on s5 enter S10 }
  state S10 { on s5 enter S11
    on s6 enter S13
    on s3 if g0 enter C0
    on s4 do { a2 }
    on s1 if g1 enter C0 }
  state S11 { on s5 enter S12
    on s6 if g1 do { a1 } enter S7
    on s7 do { a2 } enter C0 }
  state S12 { on s3 enter S13
    on s0 if g1 do { a1, a0 } enter S20 }
  state S13 { on s1 enter S14
    initial enter Sub13
    state Sub13 }
  state S14 { on s6 enter S15 }
  state S15 { on s7 do { a2, a0 } enter S16 }
  state S16 { on s2 enter S17
    on s7 if g1 do { a2, a1 } enter S32
    on s5 do { a0 } enter C0 }
  state S17 { on s7 enter S18
    on s5 do { a2, a0 } enter C0
    on s3 enter S20 }
  state S18 { on s4 do { a0 } enter S19
    on s0 enter S3
    on s8 enter C0 }
  state S19 { on s4 do { a0, a2 } enter S20 }
  state S20 { on s2 enter S21
    on s5 if g1 enter C0
    on s4 if g0 enter S0 }
  state S21 { on s8 enter S22
    on s4 enter S18
    on s7 enter S10
    on s1 enter C0 }
  state S22 { on s5 enter S23
    on s0 do { a0 }
    on s1 do { a0, a1 } enter S28 }
  state S23 { on s1 do { a2, a1 } enter S24
    on s3 do { a1 }
    on s4 if g0 enter S4
    on s5 if g0 do { a1 } enter S24 }
  state S24 { on s4 enter S25
    on s8 do { a2 }
    on s6 do { a2 } enter S24
    on s2 do { a1 } }
  state S25 { on s1 enter S26
    on s3 do { a1, a1 } enter C0
    on s8 enter C0
    on s6 enter C0 }
  state S26 { on s4 enter S27
    on s0 enter C0
    on s6 do { a0 }
    on s7 do { a2 } }
  state S27 { on s4 enter S28
    on s8 enter C0
    on s6 enter C0
    on s0 if g0 enter C0
    on s2 enter C0
    on s1 enter S7
    initial enter Sub27
    state Sub27 }
  state S28 { on s3 enter S29
    on s2 do { a1, a2 } enter C0
    on s8 do { a0 } }
  state S29 { on s3 enter S30 }
  state S30 { on s5 enter S31
    on s1 do { a0 } enter C0
    on s6 enter S20
    on s4 do { a2 }
    on s0 do { a0 }
    on s7 do { a0, a2 } enter C0 }
  state S31 { on s8 do { a1, a0 } enter S32
    on s3 if g1 enter S8
    on s7 enter C0
    on s1 do { a2 } enter S14 }
  state S32 { on s1 do { a1 } enter S33
    on s7 do { a1 } }
  state S33 { on s1 enter C0
    on s7 do { a1 } enter S18
    on s8 if g1 enter C0
    on s3 if g0 do { a0 } enter S32
    on s4 enter S14
    on s6 do { a0 } }
}
module M {
type T22 = M.A15
}
module M {
module N {
dictionary type T19 = M.N.S16
}
}
module M {
topology Top73 {
  instance M.i67
  instance M.N.i53
}
}
module M {
module N {
instance i53: M.C35 base id 0x110000 queue size 10
}
}
module M {
interface If31 {
  sync input port x1i0: [2] M.N.P24
  output port x1o1: [6] M.N.P24
  output port x1o2: [2] M.N.P24
  sync input port x1i3: [2] M.N.P24
  output port x1o4: [6] M.N.P24
  import M.If30
}
}
dictionary struct S4 { f16: M.T3, f7: U16, f5: F64, f9: [3] U32, f23: F32, f15: I8, f11: I8, f13: F32, f3: F64, f0: F64, f19: M.T3, f32: M.T3, f10: I32, f20: I8, f28: bool, f8: M.E1, f18: M.E1, f27: U64, f6: [1] M.E1, f14: F32, f21: F32, f26: I8, f22: I16, f24: F64, f2: string size 33, f12: F32, f4: M.E1, f31: F64, f25: U16, f1: U64, f29: U16, f17: U16, f30: I64 }
module M {
instance i50: M.C33 base id 0xE0000
}
instance i70: M.C35 base id 0x220000 queue size 10
module M {
instance i54: M.C33 base id 0x120000
}
constant c2 = 7
module M {
interface If30 {
  guarded input port x0i0: M.N.P24
  output port x0o1: [1] M.N.P24
  output port x0o2: [1] M.N.P24
  output port x0o3: M.N.P24
}
}
module M {
module N {
active component C32 {
  product request port productRequestOut
  param get port prmGetOut
  event port eventOut
  text event port textEventOut
  param set port prmSetOut
  sync product recv port productRecvIn
  product get port productGetOut
  telemetry port tlmOut
  product send port productSendOut
  time get port timeGetOut
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  output port po0: [6] M.N.P24
  output port po1: [3] M.N.P24
  output port po2: [3] M.N.P24
  async input port pi3: M.N.P24
  async input port pi4: [1] M.N.P24
  output port po5: [6] M.N.P24
  sync input port pi6: M.N.P24
  output port po7: [6] M.N.P24
  output port po8: [3] M.N.P24
  output port po9: [2] M.N.P24
  output port po10: M.N.P24
  output port po11: M.N.P24
  guarded input port pi12: M.N.P24
  output port po13: [2] M.N.P24
  guarded input port pi14: M.N.P24
  output port po15: M.N.P24
  output port po16: [3] M.N.P24
  import M.If31
  telemetry ch0: M.S14 id 0x0
  telemetry ch1: I64 id 0x3
  telemetry ch2: F32 update on change
  telemetry ch3: F32 id 0x9
  telemetry ch4: I32 id 0xC
  telemetry ch5: M.N.T19 id 0xF
  telemetry ch6: M.S14 id 0x12 update on change
  telemetry ch7: I8
  telemetry ch8: F32
  telemetry ch9: F32 id 0x1B update on change
  telemetry ch10: I16 id 0x1E
  telemetry ch11: F32 id 0x21
  telemetry ch12: I32 update on change
  telemetry ch13: I8 id 0x27
  telemetry ch14: M.S23 update on change
  telemetry ch15: I8 id 0x2D
  telemetry ch16: I64 id 0x30
  event ev0() severity warning low format "e"
  event ev1(a0: M.A15, a1: M.A8) severity diagnostic format "e {} {}"
  event ev2() severity diagnostic format "e"
  event ev3(a0: M.A8) severity activity high id 0x9 format "e {}"
  event ev4() severity diagnostic id 0xC format "e"
  event ev5() severity diagnostic id 0xF format "e"
  event ev6(a0: U8) severity activity high id 0x12 format "e {}"
  event ev7(a0: M.A5) severity warning low id 0x15 format "e {}"
  event ev8(a0: M.T22, a1: M.S7) severity diagnostic format "e {} {}"
  event ev9(a0: K.S6) severity warning low format "e {}"
  event ev10() severity warning low format "e"
  event ev11(a0: K.S6, a1: I64) severity warning low id 0x21 format "e {} {}"
  event ev12() severity activity high format "e"
  event ev13(a0: M.A8) severity diagnostic format "e {}"
  event ev14(a0: I64, a1: M.E1) severity activity high format "e {} {}"
  event ev15() severity activity high id 0x2D format "e"
  event ev16(a0: M.A8, a1: M.S7) severity diagnostic id 0x30 format "e {} {}"
  event ev17(a0: U32) severity warning low id 0x33 format "e {}"
  event ev18() severity diagnostic format "e"
  event ev19() severity activity high id 0x39 format "e"
  event ev20(a0: I16) severity warning low id 0x3C format "e {}"
  event ev21(a0: I32) severity activity high id 0x3F format "e {}"
  event ev22() severity activity high id 0x42 format "e"
  event ev23() severity warning low format "e"
  event ev24() severity activity high format "e"
  event ev25(a0: string size 32) severity activity high format "e {}"
  event ev26(a0: I32) severity diagnostic format "e {}"
  event ev27() severity diagnostic id 0x51 format "e"
  event ev28(a0: bool, a1: M.N.T19) severity diagnostic id 0x54 format "e {} {}"
  event ev29(a0: M.N.S11, a1: U64) severity activity high id 0x57 format "e {} {}"
  event ev30(a0: K.S6, a1: K.A20) severity diagnostic format "e {} {}"
  event ev31(a0: M.E13) severity warning low format "e {}"
  event ev32() severity warning low id 0x60 format "e"
  sync command cmd0(a0: M.N.T19, a1: K.A20)
  async command cmd1(a0: M.N.S11, a1: string size 10)
  guarded command cmd2(a0: M.S23, a1: M.E13)
  sync command cmd3(a0: U16)
  sync command cmd4(a0: M.A5, a1: U32)
  guarded command cmd5(a0: M.N.T19, a1: U32)
  guarded command cmd6(a0: M.E1)
  guarded command cmd7(a0: I8, a1: M.S23)
  async command cmd8(a0: I8, a1: M.S7)
  async command cmd9(a0: U32)
  async command cmd10(a0: M.E1, a1: F32)
  guarded command cmd11(a0: F32, a1: I16)
  async command cmd12(a0: M.E1)
  sync command cmd13(a0: M.A15)
  sync command cmd14(a0: S4, a1: F32)
  sync command cmd15()
  guarded command cmd16(a0: I8, a1: M.E13)
  param prm0: I64 default 1
  param prm1: U16 default 1
  param prm2: U32 default 1 id 0x6
  param prm3: U32 default 1 id 0x9
  param prm4: U64 default 1
  param prm5: U32 default 1
  param prm6: U16 default 1
  product record rec0: M.A9 id 0x0
  product record rec1: M.N.S11 id 0x3
  product record rec2: M.S14 id 0x6
  product record rec3: F64 id 0x9
  product record rec4: U8 array id 0xC
  product record rec5: I64 id 0xF
  product record rec6: M.A15 id 0x12
  product record rec7: K.A20 id 0x15
  product record rec8: I16 array id 0x18
  product record rec9: M.S14 array id 0x1B
  product record rec10: bool
  product record rec11: I8
  product record rec12: U64 array id 0x24
  product record rec13: M.S7 id 0x27
  product record rec14: M.A9 id 0x2A
  product record rec15: M.S14
  product record rec16: K.T10 id 0x30
  product container cont0
  internal port ip0()
  internal port ip1()
  internal port ip2(a0: M.N.S16, a1: U64)
  internal port ip3(a0: M.S7)
  internal port ip4(a0: M.S7)
  state machine instance smi0: M.AaSM28
  state machine instance smi1: SM25
  state machine instance smi2: M.AaSM28
  state machine instance smi3: M.SM29
  state machine instance smi4: M.AaSM28
}
}
}
