module K {
constant c9 = [0, 1, 2, 3, 4]
}
module M {
dictionary constant c13 = true
}
module M {
state machine SM23 {
  action a0
  action a1
  guard g0
  signal s0
  signal s1
  signal s2
  initial enter S0
  choice C0 { if g0 enter C1 else enter C5 }
  choice C1 { if g0 enter C2 else enter S2 }
  choice C2 { if g0 do { a0 } enter C3 else do { a1, a0 } enter S5 }
  choice C3 { if g0 do { a1, a0 } enter C4 else do { a1 } enter C4 }
  choice C4 { if g0 enter C5 else do { a1, a0 } enter S3 }
  choice C5 { if g0 enter S0 else enter S5 }
  state S0 { on s0 enter S1
    on s2 do { a0 }
    on s1 do { a0 } enter C0 }
  state S1 { on s1 enter S2 }
  state S2 { on s1 do { a0, a0 } enter S3 }
  state S3 { on s2 enter S4
    on s1 do { a1, a0 } enter S5
    on s0 if g0 enter C2 }
  state S4 { on s2 enter S5
    on s0 enter C5
    on s1 do { a0 } }
  state S5 { on s0 enter C0
    on s1 if g0 enter C2
    initial enter Sub5
    state Sub5 }
}
}
module K {
passive component C26 {
  product get port productGetOut
  product send port productSendOut
  command reg port cmdRegOut
  product request port productRequestOut
  telemetry port tlmOut
  event port eventOut
  command resp port cmdResponseOut
  param get port prmGetOut
  command recv port cmdIn
  time get port timeGetOut
  param set port prmSetOut
  text event port textEventOut
  sync product recv port productRecvIn
  event ev12(a0: M.N.A2, a1: M.N.A6) severity activity high format "e {} {}"
  guarded input port pi0: M.P19
  event ev0(a0: M.A7) severity activity high format "e {}"
  event ev9() severity diagnostic format "e"
  event ev29(a0: bool, a1: M.T12) severity warning low format "e {} {}"
  event ev23() severity warning low format "e"
  param prm4: U16 default 1
  event ev24(a0: M.N.S4, a1: M.N.A2) severity diagnostic format "e {} {}"
  event ev4(a0: F32) severity activity high format "e {}"
  sync input port pi1: [6] M.P19
  event ev14(a0: F64) severity diagnostic format "e {}"
  param prm5: I32 default 1
  event ev17(a0: I16) severity warning low format "e {}"
  event ev30(a0: M.T12, a1: M.T12) severity activity high format "e {} {}"
  event ev10() severity activity high format "e"
  event ev6() severity activity high format "e"
  telemetry ch1: U32
  event ev21() severity activity high format "e"
  event ev18() severity activity high format "e"
  product container cont4
  event ev20() severity diagnostic format "e"
  product container cont3
  event ev22(a0: I8, a1: M.N.S4) severity diagnostic format "e {} {}"
  param prm2: U16 default 1
  output port po2: M.P19
  event ev1(a0: U16, a1: bool) severity warning low format "e {} {}"
  output port po5: [2] M.P21
  param prm1: I8 default 1
  event ev19(a0: M.S5, a1: M.S3) severity warning low format "e {} {}"
  event ev13(a0: U16, a1: I16) severity activity high format "e {} {}"
  product container cont5
  guarded command cmd0(a0: M.S8, a1: M.N.A6)
  event ev25(a0: M.A10, a1: I32) severity activity high format "e {} {}"
  event ev5(a0: F64) severity activity high format "e {}"
  guarded input port pi3: [6] M.P20
  event ev16() severity activity high format "e"
  product container cont1
  event ev15(a0: string size 30, a1: M.N.A2) severity activity high format "e {} {}"
  event ev2() severity diagnostic format "e"
  event ev27(a0: M.S8) severity diagnostic format "e {}"
  event ev11(a0: M.N.E15) severity warning low format "e {}"
  param prm0: F32 default 1
  event ev8(a0: M.S5, a1: M.N.A2) severity warning low format "e {} {}"
  product container cont0
  event ev31() severity activity high format "e"
  product record rec0: I8
  param prm3: I32 default 1
  product container cont2
  event ev28(a0: M.N.A6) severity warning low format "e {}"
  event ev33() severity activity high format "e"
  telemetry ch0: I16 update on change
  guarded input port pi4: M.P20
  event ev32(a0: M.N.S11) severity diagnostic format "e {}"
  sync command cmd1(a0: M.A10, a1: string)
  sync command cmd3()
  sync command cmd2(a0: M.A10)
  event ev3(a0: I32) severity warning low format "e {}"
  event ev7(a0: M.N.A6, a1: M.T12) severity warning low format "e {} {}"
  event ev26(a0: U32) severity diagnostic format "e {}"
}
}
module M {
module N {
queued component BBC27 {
  event port eventOut
  telemetry port tlmOut
  product request port productRequestOut
  param set port prmSetOut
  text event port textEventOut
  command recv port cmdIn
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  time get port timeGetOut
  param get port prmGetOut
  command reg port cmdRegOut
  product send port productSendOut
  product get port productGetOut
  guarded input port pi0: [6] M.P21
  sync input port pi1: M.P21
  guarded input port pi2: [3] M.P21
  output port po3: [3] M.N.P18
  guarded input port pi4: [1] M.P17
  sync input port pi5: [6] M.P21
  guarded input port pi6: M.N.P18
  import M.If25
  async command NOP
  telemetry ch0: U8 id 0x0 update on change
  sync command cmd0(a0: U32)
  guarded command cmd1(a0: U32, a1: M.A10)
  sync command cmd2(a0: M.A7)
  async command cmd3(a0: bool, a1: M.A7)
  guarded command cmd4()
  guarded command cmd5(a0: U64)
  guarded command cmd6()
  guarded command cmd7()
  sync command cmd8(a0: I64)
  async command cmd9(a0: U64)
  guarded command cmd10(a0: M.S8)
  guarded command cmd11()
  async command cmd12()
  guarded command cmd13(a0: M.S8)
  sync command cmd14(a0: F64)
  sync command cmd15(a0: M.N.S11)
  async command cmd16(a0: M.N.E15)
  sync command cmd17(a0: I32)
  async command cmd18()
  async command cmd19(a0: string, a1: F32)
  guarded command cmd20(a0: M.N.E15, a1: M.N.A6)
  sync command cmd21(a0: M.S3)
  sync command cmd22()
  sync command cmd23(a0: string size 32)
  async command cmd24(a0: M.S8)
  sync command cmd25(a0: M.N.S11, a1: M.N.A6)
  sync command cmd26(a0: U32, a1: M.N.S11)
  sync command cmd27(a0: M.S3, a1: U32)
  sync command cmd28(a0: M.N.A2, a1: M.A7)
  sync command cmd29()
  sync command cmd30(a0: bool, a1: M.S3)
  sync command cmd31()
  sync command cmd32(a0: U16)
  param prm0: I32 default 1 id 0x0
  param prm1: I16 default 1
  param prm2: I64 default 1 id 0x6
  param prm3: I32 default 1 id 0x9
  product record rec0: M.S8 array
  product record rec1: M.A10 array id 0x3
  product record rec2: M.S3
  product record rec3: M.S8 array id 0x9
  product record rec4: M.A10
  product record rec5: M.N.A2 id 0xF
  product record rec6: M.S5 array
  product record rec7: M.S8 id 0x15
  product record rec8: I8
  product record rec9: string size 30
  product record rec10: M.N.E15
  product record rec11: U32
  product record rec12: U64 id 0x24
  product record rec13: I16
  product record rec14: U32 array
  product record rec15: F64 id 0x2D
  product record rec16: M.S5 id 0x30
  product record rec17: U32
  product record rec18: M.T12 array id 0x36
  product record rec19: I64 array
  product record rec20: M.S8
  product record rec21: M.T12 id 0x3F
  product record rec22: M.N.A2 array
  product record rec23: I32 array
  product record rec24: M.T12
  product record rec25: M.N.S11
  product record rec26: M.S5
  product record rec27: I16 id 0x51
  product record rec28: I64 id 0x54
  product record rec29: M.S5
  product record rec30: M.N.S4 id 0x5A
  product record rec31: I32
  product record rec32: F32 id 0x60
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
  internal port ip0(a0: U16, a1: M.N.E15)
  internal port ip1(a0: M.T12, a1: M.N.A6)
  internal port ip2()
  internal port ip3(a0: I16, a1: string)
  internal port ip4(a0: U32, a1: I64)
  internal port ip5(a0: M.A10, a1: string)
  internal port ip6(a0: U16, a1: M.S5)
  internal port ip7(a0: I64)
  internal port ip8(a0: F32)
  match x1o1 with pi2
}
}
}
module K {
instance i32: K.C26 base id 0x50000
}
