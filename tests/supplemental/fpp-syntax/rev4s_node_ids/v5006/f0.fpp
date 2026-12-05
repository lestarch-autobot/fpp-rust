module M {
module N {
dictionary array A5 = [5] M.A3
}
}
module M {
module N {
dictionary struct S7 { f5: K.E4, f1: M.A3, f4: F32, f3: I32, f0: I64, f2: I16 }
}
}
module M {
dictionary constant c17 = 8
}
module K {
struct S19 { f2: U8, f4: I64, f1: string, f5: U32, f6: U32, f3: U64, f0: [3] I16 }
}
module M {
struct S20 { f13: K.S19, f4: F64, f15: F64, f1: [3] U32, f30: U32, f17: M.N.S7, f21: F64, f2: U64, f16: [3] I64, f3: I32, f14: I32, f5: I32, f0: [3] U16, f28: [1] string size 30, f12: I32, f26: U32, f29: E11, f23: F32, f25: U16, f11: I8, f32: [2] U8, f6: I32, f7: U16, f24: I64, f31: K.S15, f8: I64, f33: I32, f20: U32, f22: M.E12, f9: F32, f27: U64, f10: U8, f19: I16, f18: E11 }
}
module M {
dictionary type AaT23 = string size 12
}
module K {
state machine SM27 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 enter S0 else enter S1 }
  state S0 { on s3 enter S1
    on s0 enter C0 }
  state S1 { on s3 enter S2
    on s4 do { a2 }
    on s1 enter C0
    on s2 if g0 enter S3 }
  state S2 { on s4 enter S3 }
  state S3 { on s4 enter S4
    on s3 do { a0 }
    on s0 do { a1 } }
  state S4 { on s2 enter S5
    on s1 enter C0
    on s0 if g0 enter S3
    on s4 enter S1
    on s3 enter C0 }
  state S5 { on s4 do { a1 } enter C0 }
}
}
module M {
state machine SM30 {
  action a0
  action a1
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
  initial enter S0
  state S0 { on s2 enter S1
    on s1 enter S8
    initial enter Sub0
    state Sub0 }
  state S1 { on s7 do { a0 } enter S2
    on s0 enter S8
    on s3 enter S4
    on s2 do { a1, a1 } enter S1
    on s5 do { a0 } }
  state S2 { on s7 enter S3 }
  state S3 { on s8 do { a0 } enter S4
    on s2 if g0 enter S4
    on s4 enter S6
    on s3 enter S3
    on s7 do { a1, a0 } enter S0 }
  state S4 { on s5 enter S5
    on s0 enter S0 }
  state S5 { on s8 do { a1, a1 } enter S6 }
  state S6 { on s3 enter S7
    on s8 do { a0 }
    on s6 do { a0, a1 } enter S5
    on s2 do { a0, a1 } enter S8
    on s0 enter S5 }
  state S7 { on s5 enter S8
    on s1 do { a0 }
    on s7 do { a1, a1 } enter S2 }
  state S8 { on s6 do { a1, a1 } enter S8 }
}
}
module M {
interface If32 {
  guarded input port x0i0: P26
  output port x0o1: [1] P26
  sync input port x0i2: [1] P26
  output port x0o3: M.N.P25
  sync input port x0i4: [6] M.N.P25
  output port x0o5: [6] P26
  output port x0o6: P26
}
}
active component C33 {
  product send port productSendOut
  product get port productGetOut
  text event port textEventOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  param set port prmSetOut
  time get port timeGetOut
  product request port productRequestOut
  param get port prmGetOut
  command reg port cmdRegOut
  telemetry port tlmOut
  event port eventOut
  command recv port cmdIn
  async input port pi0: M.N.P25
  output port po1: M.N.P25
  output port po2: [3] M.N.P25
  sync input port pi3: [3] M.N.P25
  output port po4: [3] M.N.P25
  sync input port pi5: [6] P26
  output port po6: [3] M.N.P25
  output port po7: P26
  guarded input port pi8: [3] M.N.P25
  async input port pi9: [6] M.N.P25
  output port po10: [3] M.N.P25
  async input port pi11: M.N.P25
  guarded input port pi12: [3] P26
  sync input port pi13: [6] P26
  output port po14: [2] P26
  async input port pi15: [3] P26
  async input port pi16: [3] P26
  telemetry ch0: F64 id 0x0
  telemetry ch1: U16 id 0x3
  telemetry ch2: I16
  telemetry ch3: M.N.A21
  telemetry ch4: F32 id 0xC
  event ev0(a0: string) severity activity high id 0x0 format "e {}"
  event ev1() severity diagnostic format "e"
  event ev2() severity diagnostic format "e"
  event ev3() severity diagnostic format "e"
  event ev4() severity activity high id 0xC format "e"
  sync command cmd0(a0: M.A3)
  async command cmd1()
  sync command cmd2()
  sync command cmd3(a0: I8, a1: U64)
  guarded command cmd4(a0: I32, a1: M.E6)
  guarded command cmd5()
  async command cmd6(a0: F32, a1: U8)
  param prm0: U16 default 1 id 0x0
  param prm1: F32 default 1
  param prm2: U16 default 1 id 0x6
  param prm3: I16 default 1
  param prm4: I64 default 1
  param prm5: F64 default 1 id 0xF
  product record rec0: F64 id 0x0
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  internal port ip0()
  internal port ip1(a0: F64, a1: K.E4)
  internal port ip2(a0: U16, a1: F32)
  internal port ip3(a0: I16)
  internal port ip4(a0: U32, a1: M.E6)
  internal port ip5(a0: M.N.S7)
  internal port ip6(a0: K.S15, a1: M.N.S9)
  internal port ip7(a0: I32, a1: U32)
  internal port ip8()
  state machine instance smi0: SM28
  state machine instance smi1: M.N.SM31
  state machine instance smi2: M.N.SM31
  state machine instance smi3: M.N.SM31
  state machine instance smi4: M.N.SM31
  state machine instance smi5: M.N.SM31
  state machine instance smi6: K.SM27
  state machine instance smi7: SM28
  state machine instance smi8: M.N.SM31
}
module M {
passive component C35 {
  command recv port cmdIn
  sync product recv port productRecvIn
  product send port productSendOut
  telemetry port tlmOut
  text event port textEventOut
  event port eventOut
  command resp port cmdResponseOut
  product request port productRequestOut
  param get port prmGetOut
  time get port timeGetOut
  product get port productGetOut
  command reg port cmdRegOut
  param set port prmSetOut
  output port po0: M.N.P25
  sync input port pi1: [6] M.N.P25
  guarded input port pi2: [3] M.N.P25
  output port po3: [3] M.N.P25
  output port po4: [6] M.N.P25
  output port po5: [2] P26
  output port po6: M.N.P25
  sync input port pi7: [6] P26
  output port po8: M.N.P25
  import M.If32
  telemetry ch0: U16 id 0x0 update on change
  telemetry ch1: U8
  event ev0(a0: I32) severity activity high format "e {}"
  event ev1() severity activity high id 0x3 format "e"
  event ev2(a0: I32) severity warning low format "e {}"
  event ev3() severity warning low id 0x9 format "e"
  event ev4() severity activity high format "e"
  event ev5() severity diagnostic format "e"
  event ev6(a0: bool) severity diagnostic id 0x12 format "e {}"
  event ev7() severity warning low id 0x15 format "e"
  event ev8(a0: M.E6, a1: U64) severity warning low format "e {} {}"
  event ev9(a0: bool, a1: I8) severity diagnostic format "e {} {}"
  event ev10(a0: M.E6) severity diagnostic format "e {}"
  event ev11(a0: T24) severity diagnostic format "e {}"
  event ev12(a0: U16) severity diagnostic id 0x24 format "e {}"
  event ev13(a0: I8) severity warning low id 0x27 format "e {}"
  event ev14(a0: M.T2) severity warning low id 0x2A format "e {}"
  event ev15(a0: string, a1: string size 14) severity diagnostic id 0x2D format "e {} {}"
  event ev16() severity diagnostic format "e"
  event ev17(a0: I8) severity activity high id 0x33 format "e {}"
  event ev18(a0: M.N.A5, a1: M.E12) severity warning low format "e {} {}"
  event ev19(a0: M.N.A21) severity warning low id 0x39 format "e {}"
  event ev20(a0: I32) severity warning low id 0x3C format "e {}"
  event ev21() severity activity high format "e"
  event ev22(a0: M.AaT23, a1: M.E6) severity activity high format "e {} {}"
  event ev23() severity warning low id 0x45 format "e"
  event ev24() severity warning low id 0x48 format "e"
  event ev25() severity activity high format "e"
  event ev26(a0: M.E6) severity diagnostic id 0x4E format "e {}"
  event ev27(a0: M.A3) severity diagnostic id 0x51 format "e {}"
  event ev28(a0: I64) severity activity high id 0x54 format "e {}"
  event ev29(a0: string) severity activity high id 0x57 format "e {}"
  event ev30() severity activity high id 0x5A format "e"
  event ev31(a0: I8, a1: K.S15) severity activity high id 0x5D format "e {} {}"
  event ev32() severity warning low format "e"
  event ev33(a0: F64) severity diagnostic id 0x63 format "e {}"
  sync command cmd0(a0: E11)
  guarded command cmd1(a0: I64, a1: M.A3)
  guarded command cmd2(a0: M.N.A5)
  guarded command cmd3()
  sync command cmd4(a0: T24)
  sync command cmd5()
  guarded command cmd6()
  guarded command cmd7()
  guarded command cmd8(a0: M.N.A21)
  guarded command cmd9(a0: I16)
  guarded command cmd10()
  sync command cmd11()
  sync command cmd12(a0: E11, a1: E11)
  sync command cmd13()
  guarded command cmd14(a0: U64)
  sync command cmd15(a0: M.N.S9, a1: F64)
  guarded command cmd16(a0: I64)
  sync command cmd17()
  guarded command cmd18(a0: M.N.A21)
  guarded command cmd19(a0: F64, a1: M.N.A21)
  guarded command cmd20()
  guarded command cmd21()
  guarded command cmd22(a0: bool)
  sync command cmd23(a0: M.AaT23, a1: I64)
  guarded command cmd24(a0: U64)
  sync command cmd25(a0: M.AaT23, a1: T8)
  sync command cmd26(a0: T8, a1: M.E12)
  guarded command cmd27(a0: U32, a1: M.E12)
  sync command cmd28()
  sync command cmd29(a0: F64, a1: I8)
  sync command cmd30(a0: T24, a1: K.S15)
  guarded command cmd31()
  sync command cmd32(a0: M.A3, a1: U16)
  param prm0: U64 default 1 id 0x0
  param prm1: U16 default 1 id 0x3
  param prm2: U64 default 1 id 0x6
  param prm3: I8 default 1 id 0x9
  param prm4: I16 default 1
  param prm5: I8 default 1
  product record rec0: M.N.S7 array id 0x0
  product record rec1: K.E4
  product record rec2: M.N.A5 array id 0x6
  product record rec3: M.AaT23 array id 0x9
  product record rec4: F32
  product record rec5: F64
  product container cont0
  product container cont1 id 0x3
}
}
module M {
module N {
queued component AaC37 {
  sync product recv port productRecvIn
  product get port productGetOut
  telemetry port tlmOut
  command recv port cmdIn
  event port eventOut
  text event port textEventOut
  product request port productRequestOut
  param get port prmGetOut
  product send port productSendOut
  param set port prmSetOut
  command resp port cmdResponseOut
  time get port timeGetOut
  command reg port cmdRegOut
  output port po0: M.N.P25
  output port po1: [3] M.N.P25
  output port po2: M.N.P25
  guarded input port pi3: M.N.P25
  output port po4: [6] P26
  async input port pi5: M.N.P25
  output port po6: [3] M.N.P25
  import M.If32
  telemetry ch0: I8 id 0x0 update on change
  telemetry ch1: E11
  telemetry ch2: I8
  telemetry ch3: U64 id 0x9 update on change
  telemetry ch4: K.S19 id 0xC update on change
  telemetry ch5: F32 id 0xF update on change
  event ev0(a0: M.A3, a1: M.N.A5) severity diagnostic id 0x0 format "e {} {}"
  event ev1(a0: K.E4, a1: U64) severity warning low id 0x3 format "e {} {}"
  event ev2(a0: M.N.S7, a1: I64) severity diagnostic id 0x6 format "e {} {}"
  event ev3(a0: string size 9) severity warning low format "e {}"
  event ev4(a0: S1, a1: I8) severity warning low id 0xC format "e {} {}"
  event ev5(a0: E11) severity activity high id 0xF format "e {}"
  async command cmd0(a0: M.T2, a1: M.AaT23)
  sync command cmd1(a0: S1, a1: F32)
  sync command cmd2()
  sync command cmd3(a0: string, a1: U8)
  async command cmd4(a0: M.E6)
  guarded command cmd5()
  sync command cmd6(a0: M.N.A21)
  guarded command cmd7()
  async command cmd8()
  param prm0: U16 default 1
  param prm1: U8 default 1 id 0x3
  param prm2: F32 default 1 id 0x6
  param prm3: F64 default 1 id 0x9
  param prm4: I64 default 1 id 0xC
  param prm5: U32 default 1
  product record rec0: I16 id 0x0
  product record rec1: F64 id 0x3
  product record rec2: M.AaT23 array id 0x6
  product record rec3: F32 id 0x9
  product record rec4: I32 id 0xC
  product record rec5: T8 id 0xF
  product record rec6: M.AaT23
  product record rec7: S1 id 0x15
  product record rec8: I16 id 0x18
  product record rec9: K.S15 id 0x1B
  product record rec10: I8 array
  product record rec11: F64
  product record rec12: K.S15 array id 0x24
  product record rec13: I8 id 0x27
  product record rec14: I32
  product record rec15: M.N.S7 id 0x2D
  product record rec16: I8 id 0x30
  product record rec17: M.S20 id 0x33
  product record rec18: E11 id 0x36
  product record rec19: M.T2
  product record rec20: T8
  product record rec21: K.S19
  product record rec22: M.E12 id 0x42
  product record rec23: M.T2 id 0x45
  product record rec24: F32 id 0x48
  product record rec25: I8 array
  product record rec26: M.E12 id 0x4E
  product record rec27: T8 id 0x51
  product record rec28: M.E6
  product record rec29: I64 id 0x57
  product record rec30: F32
  product record rec31: I8
  product record rec32: I8 array
  product record rec33: T8
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4
  state machine instance smi0: SM28
}
}
}
instance i39: M.C35 base id 0x20000
module K {
instance i43: M.C34 base id 0x60000 queue size 10 stack size 1024 priority 5
}
module M {
instance i53: M.BBC36 base id 0x100000 queue size 10
}
module M {
instance i54: M.N.AaC37 base id 0x110000 queue size 10
}
instance i55: M.C34 base id 0x120000 queue size 10 stack size 1024 priority 5
instance BBi56: M.N.AaC37 base id 0x130000 queue size 10
module M {
instance i58: M.C35 base id 0x150000
}
module M {
module N {
instance i60: M.BBC36 base id 0x170000 queue size 10
}
}
instance i62: M.C34 base id 0x190000 queue size 10 stack size 1024 priority 5
module M {
instance i70: C33 base id 0x210000 queue size 10 stack size 1024 priority 5
}
module M {
instance i71: M.N.AaC37 base id 0x220000 queue size 10
}
