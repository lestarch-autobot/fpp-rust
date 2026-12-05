module M {
module N {
dictionary type T1 = U32
}
}
module K {
dictionary array AaA2 = [3] M.N.T1
}
constant c3 = 36
module M {
module N {
dictionary struct S4 { f12: I8, f27: string, f6: M.N.T1, f0: I64, f15: [1] I32, f14: U16, f31: I16, f3: U32, f11: I32, f19: I16, f28: U64, f8: U8, f25: F32, f32: K.AaA2, f5: [2] K.AaA2, f22: [2] I16, f9: U64, f29: U8, f21: I8, f10: K.AaA2, f26: M.N.T1, f4: K.AaA2, f18: I8, f16: I16, f24: M.N.T1, f20: F32, f1: string, f17: K.AaA2, f2: K.AaA2, f30: [2] K.AaA2, f13: [1] I64, f7: M.N.T1, f23: M.N.T1 }
}
}
module M {
dictionary constant c7 = 2
}
module M {
port P13(a0: M.N.S4)
}
module M {
state machine SM16 {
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
  choice C0 { if g0 enter C1 else do { a0 } enter C2 }
  choice C1 { if g0 do { a2, a1 } enter C2 else do { a2 } enter S8 }
  choice C2 { if g0 enter C3 else do { a1 } enter S5 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 enter S0 else enter S27 }
  state S0 { on s0 enter S1
    on s2 if g0 enter S0
    on s1 do { a1 }
    on s4 do { a2 }
    on s3 enter C0 }
  state S1 { on s1 enter S2
    on s4 do { a2 }
    on s3 enter S16
    on s0 enter S4 }
  state S2 { on s3 enter S3 }
  state S3 { on s1 enter S4 }
  state S4 { on s1 do { a1 } enter S5
    on s2 if g0 enter S22
    on s4 do { a1, a0 } enter C4
    on s0 enter S14 }
  state S5 { on s0 enter S6
    on s1 do { a2 } }
  state S6 { on s0 enter S7 }
  state S7 { on s1 enter S8 }
  state S8 { on s1 do { a1, a0 } enter S9
    on s4 if g0 do { a0, a1 } enter C0
    on s2 do { a0 }
    on s0 do { a1, a2 } enter S9
    on s3 enter C1
    initial enter Sub8
    state Sub8 }
  state S9 { on s3 enter S10
    on s2 do { a1 }
    on s0 enter S13
    on s1 if g0 enter S30
    initial enter Sub9
    state Sub9 }
  state S10 { on s0 enter S11
    on s2 do { a0 } enter S26
    on s3 if g0 enter S18 }
  state S11 { on s4 enter S12 }
  state S12 { on s0 do { a2, a2 } enter S13
    on s3 do { a0 }
    on s2 if g0 do { a2 } enter S3
    on s4 if g0 do { a2 } enter S26
    on s1 if g0 enter C4 }
  state S13 { on s1 enter S14
    on s3 do { a2, a2 } enter S5
    on s2 enter S10
    on s4 do { a2 } enter S1
    on s0 enter C1
    initial enter Sub13
    state Sub13 }
  state S14 { on s0 do { a2, a0 } enter S15
    on s3 if g0 enter S8
    on s2 do { a1 }
    on s4 do { a1, a2 } enter S32 }
  state S15 { on s3 enter S16 }
  state S16 { on s1 do { a1 } enter S17
    on s3 enter C4
    on s0 do { a0, a1 } enter S2
    on s4 do { a1 }
    on s2 enter S2 }
  state S17 { on s0 enter S18
    on s2 if g0 do { a1 } enter S7
    on s4 do { a0 } enter C2
    on s3 enter C3
    on s1 enter S23 }
  state S18 { on s3 enter S19
    on s2 enter C1 }
  state S19 { on s2 enter S20 }
  state S20 { on s3 do { a1, a0 } enter S21
    on s2 enter C0
    on s4 enter S22
    on s0 do { a2, a2 } enter C4
    initial enter Sub20
    state Sub20 }
  state S21 { on s2 enter S22
    on s0 do { a1, a1 } enter S21 }
  state S22 { on s4 enter S23
    on s1 if g0 do { a2 } enter S14 }
  state S23 { on s4 enter S24
    on s2 do { a1 }
    on s3 if g0 enter S5 }
  state S24 { on s0 enter S25 }
  state S25 { on s1 enter S26
    on s2 if g0 do { a1, a0 } enter S23
    on s4 enter S16
    on s0 if g0 enter C3 }
  state S26 { on s2 enter S27
    on s1 enter S26
    on s0 do { a1 }
    on s3 do { a1 }
    on s4 if g0 enter C3 }
  state S27 { on s2 enter S28
    on s0 if g0 enter S13
    on s1 do { a1 }
    on s3 do { a2, a0 } enter S2
    on s4 do { a1 } }
  state S28 { on s3 do { a2, a2 } enter S29
    on s0 do { a1, a0 } enter S26
    on s1 do { a1 }
    on s2 enter C3
    on s4 if g0 do { a0 } enter S14 }
  state S29 { on s4 enter S30
    on s3 if g0 enter C2
    on s0 if g0 enter S14
    on s1 if g0 enter C4
    on s2 enter S4 }
  state S30 { on s1 enter S31 }
  state S31 { on s0 do { a2 } enter S32 }
  state S32 { on s3 enter S33
    on s1 enter S20 }
  state S33 { on s0 enter C0
    on s1 if g0 enter S20
    on s4 enter C1 }
}
}
module M {
active component C24 {
  product send port productSendOut
  product request port productRequestOut
  text event port textEventOut
  param get port prmGetOut
  param set port prmSetOut
  command reg port cmdRegOut
  event port eventOut
  time get port timeGetOut
  product get port productGetOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  command recv port cmdIn
  telemetry port tlmOut
  output port po0: [1] M.P13
  output port po1: M.P14
  async command NOP
  telemetry ch0: K.AaA2 update on change
  telemetry ch1: M.T6
  telemetry ch2: U16 id 0x6 update on change
  telemetry ch3: bool id 0x9
  telemetry ch4: M.N.T1 id 0xC update on change
  telemetry ch5: U64 id 0xF
  telemetry ch6: U8
  telemetry ch7: M.T6
  telemetry ch8: I8 id 0x18
  event ev0() severity warning low format "e"
  event ev1(a0: string) severity warning low id 0x3 format "e {}"
  event ev2(a0: M.S11) severity warning low format "e {}"
  event ev3() severity warning low format "e"
  async command cmd0(a0: M.S11, a1: string)
  guarded command cmd1(a0: M.N.S9, a1: U32)
  param prm0: I32 default 1 id 0x0
  param prm1: I16 default 1
  product record rec0: M.N.S9 id 0x0
  product container cont0
  product container cont1
  product container cont2
  product container cont3
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7 id 0x15
  product container cont8
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13
  product container cont14 id 0x2A
  product container cont15
  product container cont16 id 0x30
  product container cont17
  product container cont18 id 0x36
  product container cont19
  product container cont20 id 0x3C
  product container cont21 id 0x3F
  product container cont22
  product container cont23
  product container cont24
  product container cont25
  product container cont26 id 0x4E
  product container cont27
  product container cont28
  product container cont29 id 0x57
  product container cont30
  product container cont31
  product container cont32
}
}
module M {
queued component C26 {
  param get port prmGetOut
  command resp port cmdResponseOut
  product get port productGetOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  param set port prmSetOut
  command recv port cmdIn
  event port eventOut
  time get port timeGetOut
  text event port textEventOut
  command reg port cmdRegOut
  product send port productSendOut
  product request port productRequestOut
  output port po0: M.N.P12
  guarded input port pi1: M.N.P12
  sync input port pi2: [6] M.P14
  output port po3: [6] M.P14
  output port po4: [6] M.P13
  async input port pi5: [6] M.P13
  guarded input port pi6: [1] M.P13
  guarded input port pi7: M.P14
  async input port pi8: [2] M.P13
  telemetry ch0: U16 update on change
  telemetry ch1: M.S11 id 0x3
  telemetry ch2: M.N.S4 update on change
  telemetry ch3: M.N.T1
  telemetry ch4: M.N.S9
  event ev0(a0: I8) severity warning low format "e {}"
  event ev1() severity diagnostic format "e"
  event ev2() severity activity high id 0x6 format "e"
  event ev3() severity activity high id 0x9 format "e"
  event ev4(a0: M.N.T1) severity diagnostic id 0xC format "e {}"
  guarded command cmd0()
  guarded command cmd1(a0: bool, a1: M.N.T1)
  sync command cmd2(a0: K.AaA2)
  sync command cmd3(a0: I8)
  sync command cmd4(a0: U64)
  sync command cmd5()
  sync command cmd6(a0: U8)
  async command cmd7(a0: M.N.S9)
  async command cmd8(a0: M.T6, a1: M.N.T1)
  param prm0: F64 default 1
  param prm1: F32 default 1 id 0x3
  param prm2: U64 default 1
  param prm3: U8 default 1
  param prm4: I64 default 1
  param prm5: F32 default 1
  param prm6: F64 default 1 id 0x12
  param prm7: I32 default 1
  param prm8: I64 default 1 id 0x18
  param prm9: F32 default 1 id 0x1B
  param prm10: F32 default 1 id 0x1E
  param prm11: I16 default 1 id 0x21
  product record rec0: U64 array
  product record rec1: F32 id 0x3
  product record rec2: M.S11 id 0x6
  product record rec3: M.N.S9 array
  product record rec4: M.T6 array id 0xC
  product record rec5: U64
  product record rec6: M.N.S9 id 0x12
  product record rec7: M.N.S9
  product record rec8: M.N.T1
  product record rec9: M.N.S9
  product record rec10: M.N.T1 id 0x1E
  product record rec11: M.N.S9 id 0x21
  product record rec12: string id 0x24
  product record rec13: U32 id 0x27
  product record rec14: U64 id 0x2A
  product record rec15: M.N.T1 id 0x2D
  product record rec16: K.AaA2 array id 0x30
  product record rec17: M.T6 array id 0x33
  product record rec18: bool
  product record rec19: F64 id 0x39
  product record rec20: K.AaA2 array
  product record rec21: M.N.T1 array id 0x3F
  product record rec22: I16 id 0x42
  product record rec23: M.T6
  product record rec24: I16 array id 0x48
  product record rec25: M.T6
  product record rec26: M.N.T1 array id 0x4E
  product record rec27: M.N.S4 array id 0x51
  product record rec28: F32 id 0x54
  product record rec29: string size 38
  product record rec30: bool array
  product record rec31: M.N.S9 id 0x5D
  product record rec32: I64 id 0x60
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18 id 0x36
  product container cont19 id 0x39
  product container cont20 id 0x3C
  product container cont21
  product container cont22 id 0x42
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25
  product container cont26
  product container cont27
  product container cont28 id 0x54
  product container cont29
  product container cont30 id 0x5A
  product container cont31
  product container cont32
  internal port ip0()
  state machine instance smi0: M.SM15
  state machine instance smi1: M.SM15
  state machine instance smi2: M.SM16
  state machine instance smi3: M.SM15
  state machine instance smi4: M.SM15
}
}
module M {
module N {
instance i28: C23 base id 0x20000
}
}
module M {
module N {
instance i29: M.C22 base id 0x30000
}
}
module K {
instance i33: M.C22 base id 0x70000
}
