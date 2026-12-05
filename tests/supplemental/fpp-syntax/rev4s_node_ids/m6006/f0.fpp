module M {
dictionary array AaA2 = [7] M.AaA1
}
module M {
dictionary array A3 = [7] I16
}
state machine SM6 {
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
  initial enter C0
  choice C0 { if g1 enter C1 else enter C1 }
  choice C1 { if g1 do { a1, a0 } enter S0 else do { a1 } enter S4 }
  state S0 { on s5 enter S1
    initial enter Sub0
    state Sub0 }
  state S1 { on s2 do { a1, a1 } enter S2 }
  state S2 { on s6 enter S3
    on s0 do { a1 }
    on s1 if g1 enter C1
    on s2 do { a1, a1 } enter S1
    on s4 do { a2 } enter C0
    on s5 do { a1 } }
  state S3 { on s5 enter S4
    on s2 do { a2, a1 } enter S0
    on s6 if g1 enter S1
    on s3 if g1 do { a2 } enter S3 }
  state S4 { on s4 enter S5
    on s3 do { a1 }
    on s1 do { a0 } enter S2
    initial enter Sub4
    state Sub4 }
  state S5 { on s0 enter S6
    on s5 do { a0 } enter S2
    on s4 enter C0
    on s3 do { a0, a0 } enter S5
    initial enter Sub5
    state Sub5 }
  state S6 { on s6 do { a0 } enter S7
    on s5 do { a1 }
    on s0 enter S5
    on s3 enter C1
    on s2 enter C0
    on s4 enter S6 }
  state S7 { on s5 enter S8
    on s3 do { a2 } enter C0 }
  state S8 { on s5 do { a0 } enter C0
    on s2 if g0 do { a2, a2 } enter S5
    on s6 if g0 do { a2 } enter C1
    on s4 do { a0 }
    on s3 if g1 do { a2 } enter S6
    initial enter Sub8
    state Sub8 }
}
module M {
state machine SM7 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter C0
  choice C0 { if g0 enter C1 else enter S1 }
  choice C1 { if g0 enter C2 else enter C7 }
  choice C2 { if g1 enter C3 else do { a0, a1 } enter C6 }
  choice C3 { if g0 do { a0 } enter C4 else enter S1 }
  choice C4 { if g0 enter C5 else enter S1 }
  choice C5 { if g1 enter C6 else do { a1 } enter C7 }
  choice C6 { if g0 do { a0, a1 } enter C7 else enter S1 }
  choice C7 { if g1 enter C8 else enter S0 }
  choice C8 { if g0 do { a0 } enter S0 else enter S3 }
  state S0 { on s4 enter S1
    on s3 if g0 do { a1 } enter C5
    on s2 do { a1 }
    on s0 if g1 do { a1 } enter C0
    on s1 enter S1 }
  state S1 { on s3 do { a0, a1 } enter S2 }
  state S2 { on s4 do { a0, a1 } enter S3 }
  state S3 { on s2 enter S4
    on s3 enter S3
    on s1 enter S0
    on s0 enter C1
    on s4 do { a1, a1 } enter C5
    initial enter Sub3
    state Sub3 }
  state S4 { on s3 enter C0
    on s1 if g0 enter S1 }
}
}
module M {
module N {
state machine SM9 {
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
  initial do { a2 } enter C0
  choice C0 { if g0 enter C1 else enter C3 }
  choice C1 { if g1 enter C2 else enter S2 }
  choice C2 { if g0 enter C3 else enter C4 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g1 enter S0 else do { a2, a2 } enter S1 }
  state S0 { on s4 enter S1
    on s0 do { a1 } enter S4
    on s1 do { a0 } }
  state S1 { on s3 enter S2
    on s2 do { a0 } }
  state S2 { on s1 enter S3
    initial enter Sub2
    state Sub2 }
  state S3 { on s4 enter S4
    initial enter Sub3
    state Sub3 }
  state S4 { on s2 enter C0 }
}
}
}
interface If11 {
  output port x1o0: [6] M.P4
  guarded input port x1i1: M.P4
  sync input port x1i2: M.P4
  output port x1o3: [1] M.P4
  output port x1o4: M.P4
  output port x1o5: [1] M.P4
  sync input port x1i6: [3] M.P4
  guarded input port x1i7: [3] M.P4
  output port x1o8: [3] M.P4
  import M.N.If10
}
module K {
queued component C12 {
  time get port timeGetOut
  telemetry port tlmOut
  command reg port cmdRegOut
  param get port prmGetOut
  product request port productRequestOut
  event port eventOut
  sync product recv port productRecvIn
  product send port productSendOut
  text event port textEventOut
  product get port productGetOut
  command resp port cmdResponseOut
  param set port prmSetOut
  command recv port cmdIn
  output port po0: [3] M.P4
  sync input port pi1: [6] M.P4
  async command NOP
  telemetry ch0: M.AaA1 id 0x0
  telemetry ch1: U64 id 0x3
  telemetry ch2: M.AaA2 update on change
  telemetry ch3: M.AaA1
  telemetry ch4: M.AaA2 update on change
  event ev0() severity warning low format "e"
  event ev1() severity diagnostic id 0x3 format "e"
  guarded command cmd0(a0: M.AaA2, a1: M.AaA2)
  param prm0: I8 default 1 id 0x0
  param prm1: U32 default 1 id 0x3
  param prm2: I32 default 1
  param prm3: I16 default 1 id 0x9
  param prm4: U64 default 1
  param prm5: F32 default 1 id 0xF
  param prm6: F64 default 1 id 0x12
  param prm7: I8 default 1
  param prm8: U8 default 1
  param prm9: U8 default 1 id 0x1B
  param prm10: U32 default 1 id 0x1E
  param prm11: U32 default 1 id 0x21
  product record rec0: U64 array id 0x0
  product record rec1: bool
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14
  product container cont15 id 0x2D
  product container cont16
  product container cont17
  product container cont18 id 0x36
  product container cont19
  product container cont20
  product container cont21
  product container cont22
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25
  product container cont26
  product container cont27
  product container cont28 id 0x54
  product container cont29 id 0x57
  product container cont30
  product container cont31
  product container cont32
  internal port ip0()
  internal port ip1()
  internal port ip2(a0: U32)
  internal port ip3()
  internal port ip4(a0: M.AaA2)
  internal port ip5()
  internal port ip6(a0: I64)
  internal port ip7(a0: M.A3)
  internal port ip8(a0: M.A3)
  state machine instance smi0: M.SM8
  state machine instance smi1: SM6
  state machine instance smi2: SM6
  state machine instance smi3: M.SM7
  state machine instance smi4: M.N.SM9
  state machine instance smi5: SM6
}
}
module M {
module N {
instance BBi15: K.C12 base id 0x20000 queue size 10
}
}
module K {
instance i18: M.N.C13 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module M {
instance i19: K.C12 base id 0x60000 queue size 10
}
topology BBTop27 {
  instance M.i17
  instance M.i14
  instance M.i19
  instance K.i22
  instance M.i20
  instance K.i18
  instance K.i23
  instance M.N.BBi15
  instance M.i24
  connections G0 {
    M.i19.po0 -> M.N.BBi15.pi1
    M.i24.x1o4[0] -> K.i18.x1i6
    M.i24.po4[0] -> M.i20.x1i7
    M.i17.x0o1 -> M.i19.pi1
    K.i23.x1o8[0] -> K.i23.x1i6
    K.i18.po2[0] -> K.i22.x1i7
    K.i22.po2 -> M.i20.x1i7
    M.i17.po4 -> K.i18.x1i7
    K.i23.po1 -> M.i14.pi3[1]
    M.N.BBi15.po0[0] -> M.i14.pi0
    M.i14.x1o5 -> M.i24.x0i0
    M.i17.po2 -> K.i22.x1i7
  }
  connections G1 {
    M.i20.x1o4[0] -> M.i24.pi3
    K.i23.x1o5 -> M.i24.x1i1[0]
    M.i24.x0o1 -> M.i24.pi0
    M.i19.po0 -> M.i24.x1i6
    M.i20.po4 -> M.i24.x1i2
    M.i17.x1o0 -> M.i17.x0i0[4]
    M.i19.po0 -> M.i17.pi3[1]
  }
  connections G2 {
    M.i20.x1o0[0] -> M.i14.x1i2
    M.i17.x1o3[0] -> M.N.BBi15.pi1
    K.i18.x1o3 -> M.i17.x1i7[0]
    M.N.BBi15.po0 -> M.i14.pi0
  }
  connections G3 {
    K.i18.x1o4[0] -> M.i17.pi3
    M.i14.x1o8 -> K.i18.x1i2
    M.i20.po2 -> M.i14.x0i0
  }
  connections G4 {
    K.i18.x1o8[0] -> K.i18.pi0
    M.i20.x1o5 -> M.i24.x1i1
    K.i22.x1o4 -> K.i22.x1i6
  }
}
