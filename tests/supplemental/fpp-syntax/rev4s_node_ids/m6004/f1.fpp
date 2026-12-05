module M {
constant c5 = { m16 = [1,2], m12 = true, m3 = true, m10 = 1, m1 = "s", m6 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m7 = 1, m8 = "s", m14 = "s", m5 = [1,2], m15 = 1, m2 = 1, m9 = "s", m0 = "s", m11 = 1, m4 = true, m13 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 } }
}
module M {
module N {
port P12(a0: M.T6)
}
}
module M {
state machine SM15 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  initial do { a0, a2 } enter C0
  choice C0 { if g0 do { a0, a2 } enter C1 else do { a2, a1 } enter S27 }
  choice C1 { if g0 enter S0 else enter S20 }
  state S0 { on s0 do { a1, a1 } enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 enter S5
    initial enter Sub4
    state Sub4 }
  state S5 { on s0 enter S6 }
  state S6 { on s0 enter S7 }
  state S7 { on s0 do { a2 } enter S8 }
  state S8 { on s0 do { a2, a0 } enter S9 }
  state S9 { on s0 do { a1 } enter S10 }
  state S10 { on s0 enter S11
    initial enter Sub10
    state Sub10 }
  state S11 { on s0 enter S12 }
  state S12 { on s0 do { a2 } enter S13 }
  state S13 { on s0 do { a2 } enter S14
    initial enter Sub13
    state Sub13 }
  state S14 { on s0 enter S15
    initial enter Sub14
    state Sub14 }
  state S15 { on s0 enter S16 }
  state S16 { on s0 do { a0, a2 } enter S17 }
  state S17 { on s0 do { a1, a0 } enter S18 }
  state S18 { on s0 enter S19 }
  state S19 { on s0 do { a2 } enter S20 }
  state S20 { on s0 do { a0 } enter S21 }
  state S21 { on s0 enter S22 }
  state S22 { on s0 do { a2, a2 } enter S23 }
  state S23 { on s0 enter S24 }
  state S24 { on s0 do { a2, a1 } enter S25 }
  state S25 { on s0 do { a0, a0 } enter S26
    initial enter Sub25
    state Sub25 }
  state S26 { on s0 enter S27 }
  state S27 { on s0 enter S28 }
  state S28 { on s0 enter S29 }
  state S29 { on s0 enter S30 }
  state S30 { on s0 enter S31
    initial enter Sub30
    state Sub30 }
  state S31 { on s0 do { a0 } enter S32 }
  state S32 { on s0 enter C0 }
}
}
module K {
passive component C25 {
  param set port prmSetOut
  text event port textEventOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  time get port timeGetOut
  sync product recv port productRecvIn
  param get port prmGetOut
  product request port productRequestOut
  product send port productSendOut
  command reg port cmdRegOut
  product get port productGetOut
  event port eventOut
  command recv port cmdIn
  output port po1: M.P13
  telemetry ch3: I32 update on change
  product container cont24
  product container cont15
  guarded command cmd11(a0: I8, a1: F32)
  sync command cmd15(a0: I64, a1: U16)
  product container cont22
  output port po7: [3] M.N.P12
  sync command cmd2(a0: M.N.S4, a1: I64)
  guarded command cmd3(a0: bool, a1: M.N.T1)
  guarded command cmd23(a0: F32, a1: M.T6)
  product container cont6
  product container cont28
  guarded input port pi3: M.N.P12
  sync input port pi6: [3] M.N.P12
  product container cont0
  product container cont25
  output port po0: [3] M.P13
  guarded command cmd30()
  product container cont23
  product container cont9
  event ev0() severity warning low format "e"
  sync command cmd32(a0: F64, a1: M.N.S9)
  telemetry ch2: I8 update on change
  event ev2() severity warning low format "e"
  guarded command cmd1(a0: M.N.S4, a1: F64)
  sync input port pi8: [3] M.N.P12
  output port po2: [2] M.P14
  telemetry ch1: F64 update on change
  sync command cmd31(a0: I64)
  sync command cmd20(a0: M.N.T1, a1: M.N.S9)
  telemetry ch0: M.N.T1 update on change
  product container cont19
  product container cont20
  product container cont29
  guarded command cmd17(a0: M.N.S4)
  product record rec0: F32
  product container cont31
  product container cont4
  sync command cmd7()
  product container cont2
  product record rec1: U64
  product container cont14
  product container cont8
  product container cont10
  sync command cmd12(a0: I16)
  output port po4: M.N.P12
  product container cont5
  product container cont1
  product container cont32
  guarded command cmd25(a0: I64)
  sync command cmd28(a0: M.N.T1)
  guarded command cmd4(a0: U32, a1: F64)
  guarded command cmd6(a0: I32, a1: I8)
  guarded command cmd0(a0: I8, a1: U8)
  event ev1(a0: M.N.S9, a1: M.T6) severity diagnostic format "e {} {}"
  product container cont12
  sync command cmd10(a0: I8)
  guarded command cmd5(a0: M.S11, a1: M.N.S4)
  sync input port pi5: M.N.P12
  product container cont17
  guarded command cmd14(a0: F32)
  product container cont16
  sync command cmd19(a0: F64)
  sync command cmd26(a0: M.T6)
  sync command cmd21(a0: K.AaA2)
  product container cont7
  product container cont3
  product container cont11
  sync command cmd29(a0: F32)
  sync command cmd24()
  product record rec2: bool array
  product container cont18
  product container cont27
  guarded command cmd9(a0: M.N.S4, a1: M.N.T1)
  product container cont13
  product container cont21
  param prm1: U64 default 1
  param prm0: F32 default 1
  guarded command cmd22()
  guarded command cmd27(a0: M.N.S4)
  sync command cmd16()
  product container cont26
  sync command cmd13()
  product container cont30
  sync command cmd8(a0: U32, a1: I64)
  sync command cmd18()
}
}
module M {
instance i30: M.C22 base id 0x40000
}
instance i34: M.C24 base id 0x80000 queue size 10 stack size 1024 priority 5
instance Aai35: C23 base id 0x90000
