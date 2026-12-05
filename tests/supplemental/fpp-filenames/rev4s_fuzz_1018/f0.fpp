module M {
dictionary type T3 = bool
}
module M {
constant c4 = 7
}
module M {
constant c6 = true
}
module K {
dictionary array A7 = [7] M.E2
}
module K {
struct S10 { f0: U16, f5: I64, f4: [2] I32, f1: M.N.S9, f3: F64, f2: I16 }
}
module M {
struct BBS11 { f9: K.A7, f8: I64, f1: I8, f7: [3] U32, f2: [3] I64, f5: K.A8, f0: K.S5, f10: I32, f4: K.S5, f6: I16, f3: U64, f11: I16 }
}
module M {
module N {
struct S12 { f0: I64, f1: I16 } default { f0 = 2, f1 = 4 }
}
}
module M {
module N {
dictionary struct S14 { f3: I16, f4: U64, f0: U64, f2: U32, f1: U8 }
}
}
constant c15 = { m9 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m3 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m7 = true, m8 = 2.5, m2 = true, m5 = [1,2], m6 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m10 = "s", m0 = true, m11 = [1,2], m4 = "s", m1 = true }
module M {
constant c16 = { m5 = 2.5, m2 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m1 = "s", m9 = true, m8 = "s", m6 = 1, m0 = "s", m7 = 2.5, m4 = 2.5, m3 = true, m11 = true, m10 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 } }
}
module M {
constant c18 = M.E2.K2
}
module M {
module N {
dictionary constant c19 = "x"
}
}
module K {
dictionary struct S20 { f9: I32, f10: U16, f4: U8, f1: K.S5, f6: K.A7, f0: I32, f11: [2] I16, f3: F64, f8: K.S5, f7: [2] bool, f2: I32, f5: U64 }
}
module M {
module N {
struct S21 { f8: [2] K.A8, f10: I32, f2: U8, f7: F32, f15: U32, f11: U8, f12: [1] I32, f3: [1] M.N.S9, f6: K.S5, f4: U32, f16: [1] I32, f0: U32, f14: U64, f9: [1] U16, f1: [2] U8, f5: U32, f13: [2] M.N.S14 }
}
}
type BBT23 = K.S20
module M {
state machine SM25 {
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
  initial do { a0 } enter S0
  choice C0 { if g0 enter C1 else enter S6 }
  choice C1 { if g0 do { a2, a2 } enter C2 else enter C3 }
  choice C2 { if g0 enter C3 else enter S4 }
  choice C3 { if g0 enter C4 else enter S6 }
  choice C4 { if g0 enter S0 else enter S1 }
  state S0 { on s6 enter S1 }
  state S1 { on s11 do { a0 } enter S2
    on s5 enter S8
    on s8 enter S7
    on s7 do { a2 }
    on s3 if g0 enter C3
    on s6 do { a2 }
    initial enter Sub1
    state Sub1 }
  state S2 { on s9 enter S3
    on s10 if g0 enter C1 }
  state S3 { on s10 enter S4
    on s7 enter C1
    on s1 do { a2 }
    on s0 do { a0, a1 } enter S7
    on s4 enter S3 }
  state S4 { on s5 enter S5
    on s0 enter S9
    on s3 if g0 enter S8
    on s10 enter S8 }
  state S5 { on s5 enter S6
    on s4 enter S0
    on s9 if g0 do { a2 } enter S11
    on s8 enter C3
    initial enter Sub5
    state Sub5 }
  state S6 { on s3 enter S7
    on s8 do { a0 }
    on s0 enter C1
    on s6 do { a0 } }
  state S7 { on s1 enter S8 }
  state S8 { on s1 do { a0 } enter S9
    on s10 enter S1
    on s9 if g0 do { a0, a1 } enter S4
    on s4 enter S4
    on s3 enter S9
    on s5 enter C3 }
  state S9 { on s6 enter S10
    on s9 do { a0, a2 } enter C2 }
  state S10 { on s6 enter S11 }
  state S11 { on s0 enter C0 }
}
}
module M {
state machine SM26 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  initial do { a0 } enter S0
  choice C0 { if g1 enter S0 else do { a1, a1 } enter S4 }
  state S0 { on s1 enter S1
    on s3 enter C0
    on s0 do { a1 }
    on s2 if g1 enter S0
    on s4 do { a1, a0 } enter S1
    on s5 enter C0 }
  state S1 { on s5 do { a0 } enter S2
    on s4 do { a1 }
    on s0 do { a1 } enter C0
    on s2 if g1 enter S1
    on s1 if g0 do { a1, a1 } enter C0
    on s3 do { a0 } }
  state S2 { on s4 do { a0 } enter S3
    on s3 do { a1, a1 } enter C0
    on s0 if g1 enter C0
    on s2 do { a1 } enter C0 }
  state S3 { on s3 do { a1 } enter S4
    on s1 if g0 enter C0 }
  state S4 { on s5 enter C0 }
}
}
module M {
interface If27 {
  output port x0o0: [6] M.P24
  sync input port x0i1: [6] M.P24
  guarded input port x0i2: [2] M.P24
  guarded input port x0i3: M.P24
  guarded input port x0i4: [6] M.P24
  guarded input port x0i5: [6] M.P24
  output port x0o6: [3] M.P24
  sync input port x0i7: [3] M.P24
  output port x0o8: [6] M.P24
  output port x0o9: [3] M.P24
  guarded input port x0i10: [2] M.P24
  guarded input port x0i11: M.P24
}
}
module M {
interface If28 {
  guarded input port x1i0: [3] M.P24
  guarded input port x1i1: [2] M.P24
  output port x1o2: [3] M.P24
  output port x1o3: [3] M.P24
  guarded input port x1i4: M.P24
  output port x1o5: M.P24
  guarded input port x1i6: M.P24
  output port x1o7: [2] M.P24
  output port x1o8: [6] M.P24
  sync input port x1i9: [2] M.P24
  guarded input port x1i10: [3] M.P24
  guarded input port x1i11: M.P24
  guarded input port x1i12: [3] M.P24
  output port x1o13: [6] M.P24
  output port x1o14: [3] M.P24
  guarded input port x1i15: [3] M.P24
  guarded input port x1i16: [2] M.P24
  output port x1o17: [1] M.P24
  guarded input port x1i18: [1] M.P24
  sync input port x1i19: [3] M.P24
  output port x1o20: [3] M.P24
  output port x1o21: [3] M.P24
  output port x1o22: M.P24
  output port x1o23: [3] M.P24
  output port x1o24: M.P24
  output port x1o25: [6] M.P24
  output port x1o26: M.P24
  sync input port x1i27: M.P24
  sync input port x1i28: M.P24
  sync input port x1i29: [6] M.P24
  output port x1o30: M.P24
  guarded input port x1i31: M.P24
  output port x1o32: [6] M.P24
  output port x1o33: M.P24
}
}
module M {
active component C33 {
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  sync product recv port productRecvIn
  product send port productSendOut
  text event port textEventOut
  time get port timeGetOut
  command recv port cmdIn
  command reg port cmdRegOut
  product get port productGetOut
  product request port productRequestOut
  command resp port cmdResponseOut
  event port eventOut
  output port po0: [3] M.P24
  sync input port pi1: [6] M.P24
  guarded input port pi2: [3] M.P24
  output port po3: M.P24
  output port po4: M.P24
  output port po5: [2] M.P24
  output port po6: M.P24
  guarded input port pi7: [6] M.P24
  output port po8: [3] M.P24
  output port po9: [3] M.P24
  sync input port pi10: M.P24
  async input port pi11: [3] M.P24
  import M.If29
  telemetry ch0: U16
  telemetry ch1: U32 update on change
  telemetry ch2: bool id 0x6
  telemetry ch3: F32 id 0x9
  telemetry ch4: F32 id 0xC
  telemetry ch5: U64 id 0xF
  telemetry ch6: U64 id 0x12 update on change
  telemetry ch7: I64 id 0x15
  telemetry ch8: K.A7 update on change
  event ev0() severity warning low id 0x0 format "e"
  event ev1() severity diagnostic id 0x3 format "e"
  event ev2() severity diagnostic id 0x6 format "e"
  sync command cmd0()
  async command cmd1(a0: M.N.T1)
  guarded command cmd2(a0: M.T3)
  param prm0: I8 default 1 id 0x0
  param prm1: U64 default 1 id 0x3
  param prm2: F32 default 1
  param prm3: I8 default 1
  param prm4: F32 default 1 id 0xC
  param prm5: I64 default 1 id 0xF
  product record rec0: K.A8
  product record rec1: F64 array
  product record rec2: M.N.S14 id 0x6
  product record rec3: M.N.S9
  product record rec4: K.S5
  product record rec5: I16 array id 0xF
  product record rec6: M.A13 id 0x12
  product record rec7: K.S20 array
  product record rec8: M.N.S12
  product record rec9: M.T17
  product record rec10: F32 id 0x1E
  product record rec11: M.E2 id 0x21
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14
  product container cont15 id 0x2D
  product container cont16
  state machine instance smi0: M.SM26
  state machine instance smi1: M.SM26
}
}
module M {
queued component C34 {
  product request port productRequestOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  param get port prmGetOut
  command recv port cmdIn
  time get port timeGetOut
  text event port textEventOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  event port eventOut
  product get port productGetOut
  product send port productSendOut
  param set port prmSetOut
  sync input port pi0: [6] M.P24
  import M.If28
  import M.If32
  async command NOP
  telemetry ch0: M.BBS11 update on change
  telemetry ch1: F32 id 0x3
  telemetry ch2: M.E2 id 0x6 update on change
  telemetry ch3: string update on change
  telemetry ch4: K.A8
  telemetry ch5: string id 0xF
  telemetry ch6: M.T17 id 0x12
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1() severity warning low id 0x3 format "e"
  event ev2(a0: M.E2) severity diagnostic format "e {}"
  event ev3() severity activity high format "e"
  event ev4(a0: M.N.S14, a1: M.N.S12) severity warning low format "e {} {}"
  event ev5(a0: K.S5) severity warning low format "e {}"
  event ev6() severity activity high format "e"
  event ev7(a0: F64) severity diagnostic format "e {}"
  event ev8(a0: I8, a1: M.A13) severity activity high format "e {} {}"
  event ev9(a0: M.E2) severity diagnostic format "e {}"
  event ev10(a0: F32, a1: I64) severity warning low format "e {} {}"
  event ev11() severity activity high format "e"
  event ev12() severity activity high format "e"
  event ev13(a0: K.S10) severity warning low format "e {}"
  event ev14(a0: K.S20, a1: K.S20) severity warning low id 0x2A format "e {} {}"
  event ev15(a0: U16, a1: string) severity activity high id 0x2D format "e {} {}"
  event ev16(a0: M.T17, a1: K.A8) severity diagnostic id 0x30 format "e {} {}"
  event ev17() severity diagnostic format "e"
  event ev18() severity activity high id 0x36 format "e"
  event ev19() severity warning low id 0x39 format "e"
  event ev20() severity warning low format "e"
  event ev21() severity diagnostic format "e"
  event ev22() severity warning low id 0x42 format "e"
  event ev23(a0: M.T17) severity diagnostic id 0x45 format "e {}"
  event ev24(a0: M.N.S9, a1: K.S10) severity activity high id 0x48 format "e {} {}"
  event ev25(a0: U32) severity diagnostic format "e {}"
  event ev26() severity activity high id 0x4E format "e"
  event ev27(a0: I64, a1: K.A8) severity activity high format "e {} {}"
  event ev28(a0: M.N.S21) severity diagnostic format "e {}"
  event ev29() severity activity high id 0x57 format "e"
  event ev30(a0: M.N.T1, a1: BBT23) severity warning low format "e {} {}"
  event ev31(a0: M.N.S9, a1: M.N.S14) severity activity high format "e {} {}"
  event ev32() severity warning low id 0x60 format "e"
  guarded command cmd0()
  guarded command cmd1()
  guarded command cmd2(a0: M.E2, a1: M.BBS11)
  sync command cmd3(a0: K.A7)
  sync command cmd4(a0: M.T17, a1: M.BBS11)
  guarded command cmd5(a0: M.N.S21, a1: I8)
  param prm0: F64 default 1 id 0x0
  param prm1: U32 default 1
  param prm2: U16 default 1
  param prm3: I64 default 1
  param prm4: U8 default 1 id 0xC
  param prm5: U64 default 1
  param prm6: U64 default 1 id 0x12
  param prm7: U8 default 1 id 0x15
  param prm8: I16 default 1 id 0x18
  param prm9: F64 default 1
  param prm10: I8 default 1
  param prm11: U8 default 1 id 0x21
  product record rec0: string size 35 id 0x0
  product record rec1: U8 id 0x3
  product record rec2: BBT23
  product record rec3: string id 0x9
  product record rec4: M.N.S12
  product record rec5: M.T17 id 0xF
  product record rec6: M.A13 id 0x12
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8
  internal port ip0()
  internal port ip1()
  internal port ip2(a0: M.N.S12)
  internal port ip3(a0: U16, a1: I32)
  internal port ip4(a0: M.BBS11)
}
}
module M {
module N {
instance i36: M.C33 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i42: C35 base id 0x70000
}
module M {
instance i43: M.C33 base id 0x80000 queue size 10 stack size 1024 priority 5
}
module M {
instance i45: M.C34 base id 0xA0000 queue size 10
}
instance i48: M.C33 base id 0xD0000 queue size 10 stack size 1024 priority 5
instance i49: C35 base id 0xE0000
module K {
instance BBi50: M.C34 base id 0xF0000 queue size 10
}
module M {
module N {
instance i54: M.C33 base id 0x130000 queue size 10 stack size 1024 priority 5
}
}
module M {
module N {
instance i55: M.C34 base id 0x140000 queue size 10
}
}
module M {
module N {
instance i60: C35 base id 0x190000
}
}
module M {
instance i61: M.C33 base id 0x1A0000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i62: C35 base id 0x1B0000
}
}
module M {
instance i67: C35 base id 0x200000
}
module M {
instance i68: M.C34 base id 0x210000 queue size 10
}
module M {
deployment topology Top70 {
  instance M.i68
  connections G0 {
    M.i68.x0o8 -> M.i68.x1i0
    M.i68.x1o3 -> M.i68.x0i3
    M.i68.x1o5[0] -> M.i68.x5i1
    M.i68.x1o21 -> M.i68.x1i1[1]
    M.i68.x1o13 -> M.i68.pi0[3]
    M.i68.x1o22[0] -> M.i68.x0i4
    M.i68.x1o21 -> M.i68.x1i28
    M.i68.x0o6 -> M.i68.x0i11
    M.i68.x1o32 -> M.i68.x1i1
    M.i68.x1o17[0] -> M.i68.x1i6
    M.i68.x1o7 -> M.i68.x1i12
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      
    }
    packet Pk1 id 2 group 0 {
      
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 group 0 {
      
    }
    packet Pk5 id 10 group 3 {
      
    }
    packet Pk6 group 0 {
      
    }
    packet Pk7 group 0 {
      
    }
    packet Pk8 group 1 {
      
    }
  } omit {
    M.i68.ch4
    M.i68.ch2
    M.i68.ch6
    M.i68.ch0
    M.i68.ch1
    M.i68.ch3
    M.i68.ch5
  }
}
}
module M {
deployment topology Top71 {
  instance K.i39
  instance i59
  instance K.BBi50
  instance M.N.i54
  instance M.N.i38
  instance M.N.i64
  instance M.i69
  instance M.i66
  instance i53
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { M.N.i54, i53, M.i69, M.i66, K.i39, K.BBi50, i59, M.N.i38, M.N.i64 }
  text event connections instance Fx.txtLog { i59, M.i69, M.N.i64, M.i66, K.BBi50 }
  event connections instance Fx.evLog
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc { i53, M.N.i64, M.N.i54, M.N.i38 }
  command connections instance Fx.cmdDisp
  connections G0 {
    unmatched M.i69.x1o23[0] -> K.BBi50.x1i16[1]
    unmatched K.BBi50.x1o3 -> K.BBi50.x1i28
    unmatched K.i39.po3 -> K.BBi50.x1i31
    unmatched M.i66.x4o11 -> M.N.i38.x1i0[1]
    unmatched i59.po6[0] -> i59.pi10[0]
    M.i69.x1o17 -> M.N.i38.x1i1[0]
    unmatched M.N.i64.x1o5[0] -> M.N.i54.pi11[2]
    M.N.i54.po0 -> K.BBi50.x1i1
    unmatched i53.po0[0] -> K.BBi50.x0i4
    unmatched M.i66.x4o2[0] -> M.N.i38.x0i2[0]
    unmatched M.N.i64.x0o6 -> M.i69.x1i16[1]
    K.i39.po0 -> i59.pi1[2]
    unmatched M.i66.x4o7[0] -> M.N.i64.x1i12
    unmatched K.BBi50.x1o33[0] -> M.N.i64.x0i1
    K.BBi50.x1o3[1] -> K.BBi50.x1i16
    K.i39.po9 -> M.N.i64.x1i18[0]
    M.N.i38.x1o32 -> M.N.i38.pi0
    unmatched i59.po5 -> K.i39.pi11
    M.N.i54.po8 -> K.BBi50.pi0[4]
    M.N.i54.po4 -> M.N.i54.x2i0
    M.i69.x5o0 -> M.i69.x0i7
    M.N.i64.x1o13 -> K.i39.x2i0
    M.i66.x4o1 -> K.BBi50.x1i16
    unmatched i53.po8 -> i59.pi1
    M.N.i54.po3 -> i59.pi1[1]
    M.i69.x0o9 -> K.BBi50.x1i9
    unmatched K.BBi50.x0o6 -> M.N.i38.x0i5[4]
    i53.po3[0] -> M.N.i38.x1i12
    unmatched K.BBi50.x1o13[0] -> M.N.i64.pi0
    i59.po0 -> M.i69.x1i31
    unmatched M.i66.x4o0 -> M.N.i38.x5i1
    K.i39.po4 -> M.N.i64.x0i3
  }
  connections G1 {
    unmatched M.N.i54.po9[0] -> M.N.i38.x0i3
    unmatched M.N.i38.x1o13 -> M.N.i54.pi2
    K.BBi50.x1o22 -> K.BBi50.x1i11
    unmatched M.N.i54.po0[1] -> K.BBi50.x0i11[0]
    unmatched M.i66.x4o7 -> M.i69.x1i29[2]
    unmatched M.i66.x4o7 -> M.N.i38.x1i28[0]
    unmatched K.BBi50.x1o17[0] -> M.N.i38.x1i4
    M.N.i38.x1o14 -> M.N.i38.x0i4[5]
    unmatched K.i39.po6[0] -> M.i69.x5i1
    i59.po8 -> M.i69.x0i11
    unmatched i53.po0 -> M.N.i38.x1i27
  }
  connections G2 {
    i59.po5[1] -> M.N.i38.pi0[5]
    i59.po4 -> K.i39.pi7
    unmatched M.i66.x4o8 -> M.i69.x0i7
    unmatched i53.po4 -> M.N.i38.x1i0
    unmatched i59.po0 -> M.N.i38.x1i19[2]
  }
  connections G3 {
    M.i66.x4o4 -> K.BBi50.x1i19
    unmatched K.BBi50.x0o6 -> M.i69.x1i15[2]
    unmatched M.N.i54.po5 -> i59.pi1
    M.N.i64.x1o8 -> M.N.i38.x0i1[2]
    unmatched M.i69.x1o22[0] -> M.i69.x0i4
  }
  connections G4 {
    unmatched M.i69.x1o2 -> K.i39.pi10
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.N.i64.ch6
      i59.ch0
    }
    packet Pk1 group 0 {
      M.N.i54.ch4
      K.BBi50.ch2
    }
    packet Pk2 id 4 group 3 {
      K.i39.ch1
      M.N.i54.ch2
    }
    packet Pk3 id 6 group 1 {
      K.i39.ch6
      M.i66.ch11
    }
    packet Pk4 group 2 {
      i59.ch1
    }
    packet Pk5 group 0 {
      M.N.i38.ch3
    }
    packet Pk6 id 12 group 0 {
      K.i39.ch0
    }
    packet Pk7 id 14 group 1 {
      M.N.i64.ch0
    }
    packet Pk8 group 1 {
      M.i69.ch4
    }
    packet Pk9 id 18 group 3 {
      M.N.i64.ch2
    }
    packet Pk10 id 20 group 1 {
      M.N.i64.ch4
    }
    packet Pk11 id 22 group 1 {
      i53.ch6
    }
  } omit {
    i59.ch3
    K.BBi50.ch6
    M.N.i38.ch2
    i59.ch6
    i53.ch1
    M.i66.ch3
    M.N.i38.ch5
    K.i39.ch4
    K.i39.ch3
    K.BBi50.ch4
    M.N.i54.ch1
    i53.ch5
    M.i66.ch7
    M.N.i38.ch4
    i59.ch2
    i59.ch7
    i59.ch8
    M.N.i38.ch6
    i53.ch4
    M.N.i54.ch7
    i53.ch0
    M.i66.ch6
    M.i66.ch4
    K.i39.ch5
    M.N.i64.ch1
    K.i39.ch8
    K.i39.ch2
    M.N.i54.ch0
    M.N.i38.ch1
    i53.ch8
    i53.ch7
    M.N.i64.ch5
    M.i69.ch1
    M.i66.ch10
    M.N.i38.ch0
    M.i66.ch2
    i53.ch2
    M.i69.ch6
    M.i66.ch5
    K.BBi50.ch0
    M.i66.ch1
    M.i66.ch8
    M.i66.ch9
    M.i69.ch5
    M.N.i54.ch8
    i59.ch4
    K.BBi50.ch1
    M.N.i54.ch3
    K.BBi50.ch3
    M.N.i64.ch3
    i59.ch5
    M.i69.ch2
    M.i69.ch3
    M.i69.ch0
    K.BBi50.ch5
    i53.ch3
    M.N.i54.ch6
    M.i66.ch0
    M.N.i54.ch5
    K.i39.ch7
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      i59.ch1
      i53.ch4
      M.N.i64.ch6
      M.N.i64.ch2
      M.N.i38.ch3
      K.i39.ch2
      M.N.i64.ch4
      M.N.i64.ch1
    }
    packet Pk1 group 0 {
      M.N.i64.ch3
      K.BBi50.ch5
      M.i69.ch2
      K.i39.ch8
      M.N.i54.ch7
      K.BBi50.ch3
      M.N.i54.ch2
      i53.ch8
    }
    packet Pk2 group 3 {
      i59.ch3
      i53.ch6
      M.i66.ch5
      M.i66.ch9
      i59.ch4
      i59.ch5
      i53.ch5
      K.BBi50.ch4
    }
    packet Pk3 id 6 group 2 {
      M.N.i54.ch3
      M.i66.ch7
      M.N.i38.ch1
      M.i69.ch5
      M.i69.ch6
      M.i66.ch0
      M.N.i54.ch6
      M.i69.ch3
    }
    packet Pk4 id 8 group 2 {
      M.i66.ch4
      M.N.i38.ch6
      K.i39.ch7
      M.N.i54.ch5
      M.i66.ch2
      K.BBi50.ch2
      i53.ch7
      M.i69.ch1
      K.BBi50.ch2
    }
    packet Pk5 id 10 group 2 {
      M.N.i54.ch8
      i53.ch2
      i53.ch0
      K.i39.ch1
      i59.ch8
      M.i66.ch11
      i59.ch6
    }
    packet Pk6 id 12 group 1 {
      K.i39.ch4
      K.i39.ch6
      M.i69.ch4
      i53.ch3
      M.N.i38.ch0
      K.i39.ch0
      M.N.i54.ch4
    }
    packet Pk7 id 14 group 2 {
      K.i39.ch3
      M.i69.ch0
      M.i66.ch6
      M.N.i54.ch0
      M.N.i64.ch0
      i53.ch1
      M.i66.ch8
    }
    packet Pk8 id 16 group 0 {
      M.i66.ch10
      M.N.i38.ch4
      M.i66.ch3
      M.N.i38.ch2
      i59.ch7
      M.i66.ch1
      i59.ch0
    }
  } omit {
    K.i39.ch5
    K.BBi50.ch0
    K.BBi50.ch6
    M.N.i38.ch5
    M.N.i64.ch5
    K.BBi50.ch1
    M.N.i54.ch1
    i59.ch2
  }
}
}
module M {
deployment topology Top72 {
  instance i49
  instance K.BBi50
  instance M.i68
  instance M.i65
  instance K.i51
  instance M.N.i54
  instance K.i39
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    K.i39.po9[0] -> K.BBi50.x1i1
    K.i39.po3[0] -> i49.pi0[0]
    i49.x4o4[0] -> K.BBi50.x0i1[3]
    M.i68.x1o32[0] -> K.BBi50.x1i19
    i49.x4o11[0] -> M.i65.x0i5
    K.i39.po8 -> M.i65.x1i31
    M.i65.x1o26[0] -> i49.x4i6
    M.N.i54.po5 -> M.i65.x0i4[1]
    M.i65.x1o5 -> K.BBi50.x0i4
    M.i68.x0o8 -> M.i65.x1i19
    K.i39.po9 -> M.N.i54.pi10
    M.i68.x1o22 -> M.i65.x1i9[0]
    K.BBi50.x1o21 -> M.i65.x1i19
    M.N.i54.po3 -> M.i68.x1i11
    K.BBi50.x1o14 -> M.i68.x1i16
    K.i39.po0[0] -> M.i68.x1i0
    M.N.i54.po4 -> M.i65.x1i29
    M.i68.x1o17 -> i49.x4i3
    K.BBi50.x1o23[0] -> M.i65.x1i15
    M.i65.x5o0 -> M.i65.x1i0
    M.i68.x0o0[0] -> K.BBi50.x0i10
    K.i51.po6 -> M.i68.x0i3[0]
    M.N.i54.po5 -> M.i65.x1i27
    K.i51.po4 -> M.i68.x0i3[0]
    M.i65.x1o23 -> K.BBi50.pi0
    M.i65.x1o20 -> M.i68.x0i10
    K.i39.po5 -> M.i65.x1i19[2]
    M.i68.x1o7[0] -> M.i68.x5i2
    M.N.i54.po9[0] -> M.i68.x5i2
    K.BBi50.x1o22 -> M.i65.x0i1
  }
  connections G1 {
    K.i39.po5 -> K.BBi50.x1i19
    M.i65.x0o6 -> M.i65.x0i10
    K.i51.po0 -> M.i68.x1i11
    M.i68.x1o23[0] -> M.i65.x0i11[0]
    M.i65.x1o22[0] -> K.BBi50.x0i5[5]
    M.N.i54.po6 -> K.i39.pi11[1]
    M.N.i54.po8[0] -> K.i51.pi2
    M.i65.x1o8 -> M.i68.x1i0[0]
  }
  connections G2 {
    M.i65.x0o6[1] -> M.N.i54.pi1[5]
    K.BBi50.x1o24[0] -> K.BBi50.x1i6
    M.i65.x1o24[0] -> M.i65.x1i28[0]
    M.i68.x0o8[1] -> M.N.i54.pi11
    i49.x4o0 -> M.i65.x0i4
    M.i68.x1o7 -> M.N.i54.pi10
    M.i68.x1o26 -> M.i65.x1i31[0]
    K.i51.po9 -> M.i68.x0i7[1]
    K.BBi50.x1o21[1] -> M.i68.x1i16[0]
    i49.x4o1 -> M.i68.pi0
    K.i39.po6[0] -> K.BBi50.x1i31[0]
    K.i39.po4[0] -> M.i65.x0i11
  }
  connections G3 {
    M.i68.x1o30 -> K.BBi50.x1i4[0]
    K.BBi50.x1o23 -> M.i68.pi0
    M.i68.x1o25 -> K.BBi50.x1i19
    i49.x4o8 -> i49.x4i10[1]
    K.BBi50.x5o0[0] -> M.i65.x0i10[1]
    M.i65.x1o13[0] -> M.i68.x0i11[0]
    M.i68.x1o24 -> K.BBi50.x1i18[0]
    i49.x4o7[0] -> K.BBi50.x1i10[0]
  }
  connections G4 {

  }
  connections G5 {
    i49.x4o7 -> i49.pi2
    K.i51.po8 -> M.N.i54.pi11[2]
    K.BBi50.x1o20 -> K.i39.pi7
    M.N.i54.po9 -> M.i68.x1i11[0]
    K.BBi50.x0o9[0] -> K.BBi50.x1i11
    K.BBi50.x1o32 -> K.i39.pi2[2]
    K.i51.po9[1] -> K.BBi50.x1i10
    i49.x4o1[1] -> M.i68.x1i9[0]
    i49.x4o5 -> K.BBi50.x1i15[1]
    K.i51.po8[1] -> K.BBi50.x1i18[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      K.i51.ch5
      K.BBi50.ch3
      K.BBi50.ch3
    }
    packet Pk1 group 3 {
      K.i51.ch6
      M.i68.ch4
    }
    packet Pk2 id 4 group 1 {
      K.i39.ch8
      i49.ch9
    }
    packet Pk3 group 1 {
      M.N.i54.ch1
      K.i51.ch7
      M.N.i54.ch1
    }
    packet Pk4 id 8 group 3 {
      K.i39.ch2
      K.i51.ch4
    }
    packet Pk5 group 3 {
      M.i65.ch5
      M.i65.ch6
    }
    packet Pk6 id 12 group 2 {
      M.i68.ch0
      K.i39.ch7
    }
    packet Pk7 group 2 {
      i49.ch4
      i49.ch5
    }
    packet Pk8 group 2 {
      i49.ch3
    }
    packet Pk9 group 3 {
      M.N.i54.ch5
    }
    packet Pk10 group 2 {
      K.BBi50.ch1
    }
    packet Pk11 group 0 {
      M.i65.ch1
    }
  } omit {
    K.i51.ch0
    K.i51.ch3
    i49.ch8
    M.N.i54.ch4
    K.i39.ch1
    i49.ch7
    M.N.i54.ch0
    K.BBi50.ch2
    i49.ch0
    K.i39.ch5
    M.N.i54.ch6
    K.i51.ch8
    M.i68.ch5
    K.BBi50.ch4
    K.i51.ch1
    M.i68.ch1
    i49.ch2
    i49.ch11
    K.BBi50.ch0
    K.BBi50.ch5
    i49.ch1
    i49.ch10
    K.BBi50.ch6
    M.i65.ch4
    M.N.i54.ch3
    K.i39.ch3
    i49.ch6
    M.i65.ch2
    M.i65.ch0
    K.i39.ch4
    K.i39.ch0
    M.i68.ch2
    K.i39.ch6
    M.N.i54.ch7
    M.N.i54.ch2
    M.N.i54.ch8
    M.i68.ch3
    M.i65.ch3
    K.i51.ch2
    M.i68.ch6
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 3 {
      K.i51.ch3
      i49.ch2
      K.i39.ch7
      i49.ch8
      M.i65.ch3
      M.N.i54.ch4
      K.i51.ch0
      i49.ch4
      M.N.i54.ch8
      K.i39.ch2
    }
    packet Pk1 id 2 group 0 {
      M.i65.ch2
      M.N.i54.ch6
      K.i39.ch5
      K.i51.ch8
      M.i65.ch4
      K.i39.ch8
      M.i68.ch4
      K.BBi50.ch3
      K.i51.ch2
      K.i39.ch1
    }
    packet Pk2 id 4 group 1 {
      K.BBi50.ch1
      i49.ch0
      M.i68.ch2
      i49.ch6
      K.BBi50.ch5
      M.N.i54.ch2
      i49.ch1
      K.i51.ch7
      K.i39.ch0
      i49.ch11
    }
    packet Pk3 group 1 {
      M.i65.ch5
      i49.ch10
      i49.ch3
      M.N.i54.ch5
      M.i68.ch3
      M.N.i54.ch0
      M.N.i54.ch3
      K.i39.ch3
      M.i65.ch1
      K.BBi50.ch2
    }
    packet Pk4 id 8 group 3 {
      i49.ch9
      M.N.i54.ch1
      M.i68.ch6
      K.i39.ch4
      K.i51.ch1
      M.N.i54.ch7
      K.i51.ch6
      i49.ch7
      M.i65.ch0
      K.i51.ch4
    }
  } omit {
    K.BBi50.ch4
    i49.ch5
    M.i68.ch1
    K.i51.ch5
    M.i68.ch0
    K.BBi50.ch6
    K.i39.ch6
    K.BBi50.ch0
    M.i65.ch6
    M.i68.ch5
  }
}
}
