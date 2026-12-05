module K {
enum E23 { K0, K1, K2, K3, K4, K5, K6 }
}
module M {
queued component C31 {
  product request port productRequestOut
  product send port productSendOut
  param get port prmGetOut
  param set port prmSetOut
  text event port textEventOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  product get port productGetOut
  command reg port cmdRegOut
  command recv port cmdIn
  event port eventOut
  time get port timeGetOut
  telemetry ch18: M.AaA22
  telemetry ch12: string size 9 update on change
  output port po6: M.P25
  telemetry ch4: I64
  telemetry ch11: string size 23
  output port po18: [2] K.P27
  event ev30() severity warning low format "e"
  product record rec9: M.N.A3
  telemetry ch29: I64
  guarded input port pi15: [1] M.P25
  telemetry ch24: U64
  product container cont0
  telemetry ch16: M.N.S5 update on change
  param prm31: I16 default 1
  product record rec6: M.N.S14 array
  output port po4: [2] M.P26
  event ev10(a0: M.N.A3) severity diagnostic format "e {}"
  param prm27: I16 default 1
  guarded input port pi16: M.N.P24
  event ev8(a0: M.N.E15) severity activity high format "e {}"
  sync input port pi31: M.P26
  output port po32: [2] M.P25
  telemetry ch10: string size 35
  param prm29: U16 default 1
  param prm30: I32 default 1
  import M.If29
  event ev25() severity activity high format "e"
  telemetry ch8: string size 5
  telemetry ch31: F32
  output port po30: M.P25
  output port po24: [2] M.P26
  event ev24(a0: K.E11, a1: F32) severity warning low format "e {} {}"
  event ev27() severity diagnostic format "e"
  sync input port pi33: [6] M.P25
  product record rec8: BBS16 array
  product record rec4: string
  telemetry ch30: I32
  telemetry ch6: bool update on change
  telemetry ch21: I64 update on change
  product record rec2: BBS16
  product record rec5: U8
  guarded input port pi13: [3] M.N.P24
  telemetry ch27: U64
  output port po23: [3] M.N.P24
  output port po9: [1] M.P26
  param prm3: I8 default 1
  param prm7: F64 default 1
  product record rec7: F64
  event ev22(a0: M.N.A3, a1: M.AaA22) severity warning low format "e {} {}"
  telemetry ch28: U32 update on change
  output port po28: M.N.P24
  sync input port pi26: [3] M.N.P24
  output port po19: [2] M.P26
  output port po12: [6] M.N.P24
  param prm13: F64 default 1
  telemetry ch0: M.N.S5
  param prm19: U8 default 1
  guarded input port pi0: [2] M.P25
  param prm8: I8 default 1
  guarded command cmd0(a0: U8, a1: string size 1)
  telemetry ch26: bool update on change
  telemetry ch3: I32
  event ev15() severity diagnostic format "e"
  param prm18: U16 default 1
  product record rec0: S18 array
  telemetry ch32: I64 update on change
  output port po7: [3] M.N.P24
  telemetry ch1: U64 update on change
  event ev7(a0: I16) severity activity high format "e {}"
  event ev23(a0: M.T6) severity diagnostic format "e {}"
  guarded command cmd2(a0: U8)
  param prm21: I8 default 1
  event ev17() severity diagnostic format "e"
  event ev32(a0: M.N.E15, a1: M.E7) severity warning low format "e {} {}"
  event ev9() severity activity high format "e"
  event ev26(a0: I8) severity activity high format "e {}"
  product record rec10: I64
  guarded input port pi11: [1] M.P25
  internal port ip0(a0: BBS16, a1: S18)
  internal port ip4(a0: M.E7)
  internal port ip3(a0: F64, a1: M.N.A9)
  output port po22: [3] M.N.P24
  param prm1: U16 default 1
  sync input port pi25: M.P25
  param prm20: U64 default 1
  event ev20(a0: I64) severity diagnostic format "e {}"
  event ev1(a0: S18) severity diagnostic format "e {}"
  sync input port pi29: M.N.P24
  output port po21: [3] M.P25
  import M.If30
  product container cont1
  event ev14() severity diagnostic format "e"
  telemetry ch17: U32
  internal port ip2(a0: I64, a1: I8)
  telemetry ch25: I32
  event ev0() severity warning low format "e"
  internal port ip1(a0: M.T6, a1: U32)
  param prm5: U32 default 1
  output port po3: [3] M.P26
  event ev19(a0: U16) severity warning low format "e {}"
  event ev11(a0: M.N.S14) severity warning low format "e {}"
  param prm10: F64 default 1
  param prm6: I32 default 1
  event ev21(a0: M.N.T10, a1: S18) severity warning low format "e {} {}"
  telemetry ch7: F64 update on change
  telemetry ch14: I64 update on change
  async input port pi5: [2] M.N.P24
  param prm16: I64 default 1
  param prm24: I16 default 1
  async input port pi2: [2] M.P25
  async input port pi10: K.P27
  product record rec1: M.N.S14 array
  param prm17: U8 default 1
  event ev4(a0: I64, a1: M.T6) severity warning low format "e {} {}"
  param prm26: U64 default 1
  param prm32: I16 default 1
  telemetry ch20: K.E23
  param prm11: U8 default 1
  event ev31(a0: M.S2, a1: I8) severity diagnostic format "e {} {}"
  async command cmd3(a0: S18)
  event ev16() severity warning low format "e"
  event ev29(a0: string, a1: K.T12) severity activity high format "e {} {}"
  event ev28(a0: I8, a1: U16) severity activity high format "e {} {}"
  param prm33: I16 default 1
  param prm25: U8 default 1
  event ev18() severity warning low format "e"
  param prm4: I8 default 1
  event ev3(a0: U16) severity warning low format "e {}"
  telemetry ch15: F32
  output port po8: [6] K.P27
  event ev13() severity activity high format "e"
  event ev12(a0: F32) severity warning low format "e {}"
  param prm28: I8 default 1
  param prm2: I16 default 1
  param prm12: F32 default 1
  telemetry ch5: M.N.T10
  telemetry ch33: I32
  telemetry ch2: U16
  product record rec3: U8 array
  telemetry ch13: U8 update on change
  telemetry ch9: I64 update on change
  param prm15: I64 default 1
  async input port pi27: [6] M.N.P24
  event ev2(a0: F64, a1: S18) severity warning low format "e {} {}"
  param prm14: U32 default 1
  product record rec11: M.S2 array
  telemetry ch22: I8 update on change
  telemetry ch19: BBS16
  param prm23: U8 default 1
  async command cmd1()
  async input port pi1: [3] M.N.P24
  param prm0: I8 default 1
  event ev5() severity activity high format "e"
  param prm9: U8 default 1
  output port po14: [6] M.N.P24
  param prm22: U64 default 1
  guarded input port pi17: M.P25
  telemetry ch23: K.T12 update on change
  output port po20: M.P26
  event ev6(a0: string, a1: K.E11) severity activity high format "e {} {}"
}
}
module M {
dictionary type T6 = M.N.S5
}
module K {
type T12 = M.E7
}
module M {
dictionary enum E7 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
state machine SM28 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g1 enter C1 else enter S1 }
  choice C1 { if g0 enter S0 else enter S2 }
  state S0 { on s3 enter S1 }
  state S1 { on s1 enter S2
    initial enter Sub1
    state Sub1 }
  state S2 { on s2 enter S3 }
  state S3 { on s2 enter C0
    on s1 enter C1
    on s4 enter S0
    on s0 enter C0
    on s3 enter C1 }
}
}
module M {
interface If29 {
  guarded input port x0i0: K.P27
  sync input port x0i1: [3] M.P26
  output port x0o2: [2] M.P25
  output port x0o3: M.P26
  output port x0o4: [6] M.N.P24
  guarded input port x0i5: [3] M.N.P24
  sync input port x0i6: K.P27
  output port x0o7: [2] M.N.P24
  output port x0o8: [2] M.P26
  sync input port x0i9: [6] M.N.P24
  guarded input port x0i10: M.N.P24
  guarded input port x0i11: M.P25
  output port x0o12: [6] K.P27
  output port x0o13: [3] K.P27
  guarded input port x0i14: [2] K.P27
  sync input port x0i15: M.P26
  output port x0o16: [2] M.P26
  output port x0o17: [2] M.P25
  guarded input port x0i18: [1] M.P26
  output port x0o19: [6] K.P27
  output port x0o20: [3] K.P27
  output port x0o21: [3] K.P27
  guarded input port x0i22: [6] M.N.P24
  output port x0o23: [2] M.P26
  guarded input port x0i24: [3] K.P27
  output port x0o25: M.P26
  output port x0o26: [2] M.N.P24
  output port x0o27: [2] M.P26
  output port x0o28: [3] K.P27
  output port x0o29: M.P25
  guarded input port x0i30: [3] K.P27
  sync input port x0i31: [6] M.P26
  sync input port x0i32: [3] M.P25
  output port x0o33: M.N.P24
}
}
module M {
module N {
constant c8 = "x"
}
}
module M {
dictionary struct S17 { f23: I64, f31: I8, f32: M.N.A3, f9: I64, f3: [1] M.E7, f17: U8, f19: M.S2, f20: K.T12, f18: F64, f25: BBS16, f4: [2] M.N.E15, f27: F64, f7: [1] M.S1, f26: F32, f29: M.S1, f21: U32, f2: [3] M.N.A3, f22: U16, f24: F32, f13: M.N.S5, f5: F64, f12: M.T6, f28: I64, f30: M.N.S5, f16: M.N.E15, f11: I32, f1: [3] M.N.A3, f10: U16, f0: I8, f14: [1] M.T6, f15: U16, f8: K.E11, f33: I64, f6: M.S2 }
}
