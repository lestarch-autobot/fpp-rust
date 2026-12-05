struct S2 { f4: M.S1, f3: I64, f2: U64, f1: I8, f0: I8 }
type T5 = U32
module M {
module N {
dictionary struct S6 { f1: I8, f3: S2, f4: F64, f2: F64, f0: U8 }
}
}
module M {
dictionary enum E7: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
}
module M {
module N {
constant c10 = M.E7.K13
}
}
module K {
constant c12 = "x"
}
module M {
dictionary enum E13 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
dictionary struct BBS14 { f9: bool, f13: M.S8, f6: K.S11, f1: M.S8, f12: F32, f15: I32, f10: F32, f8: U16, f5: U16, f14: T5, f0: bool, f11: U8, f2: I32, f4: I32, f3: U64, f16: [3] S2, f7: U8 }
module M {
dictionary struct S15 { f1: S2, f0: U64 }
}
module M {
module N {
type BBT16 = F64
}
}
port P18(a0: M.N.S6)
module M {
module N {
state machine SM21 {
  action a0
  action a1
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 enter C1 else enter S3 }
  choice C1 { if g0 enter C2 else do { a0, a0 } enter C3 }
  choice C2 { if g0 enter C3 else do { a0 } enter S1 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 do { a0, a0 } enter S0 else do { a1 } enter S1 }
  state S0 { on s1 enter S1
    on s2 enter C4
    on s4 if g0 enter S1
    on s0 if g0 do { a1, a0 } enter S4 }
  state S1 { on s2 do { a1, a0 } enter S2
    on s4 enter C2
    on s0 enter C4
    on s1 if g0 enter S4 }
  state S2 { on s2 do { a0, a1 } enter S3
    on s1 do { a0 } }
  state S3 { on s1 enter S4 }
  state S4 { on s4 do { a0 } enter C0
    on s3 do { a1, a0 } enter C1
    on s2 enter C3 }
}
}
}
module K {
state machine SM23 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  initial enter S0
  choice C0 { if g1 enter C1 else enter S0 }
  choice C1 { if g1 enter S0 else enter S0 }
  state S0 { on s2 enter C0 }
}
}
module M {
state machine BBSM24 {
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
  signal s6
  initial do { a0 } enter S0
  state S0
}
}
module M {
module N {
state machine SM25 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g1 enter S0 else enter S1 }
  state S0 { on s3 enter S1
    on s1 enter S7
    on s4 if g0 enter C0
    on s0 if g0 enter C0
    on s2 if g1 enter S15 }
  state S1 { on s0 enter S2
    on s4 enter S15 }
  state S2 { on s2 enter S3
    on s0 enter S5
    on s4 if g1 enter S8 }
  state S3 { on s2 enter S4
    on s4 enter S13
    on s0 if g0 enter S13 }
  state S4 { on s0 enter S5
    on s3 enter C0
    on s4 enter C0 }
  state S5 { on s4 enter S6 }
  state S6 { on s1 enter S7
    on s4 if g1 enter C0
    on s0 enter S16
    on s3 enter C0 }
  state S7 { on s4 enter S8
    on s2 enter S13
    on s3 enter C0
    on s0 enter S8 }
  state S8 { on s0 enter S9
    initial enter Sub8
    state Sub8 }
  state S9 { on s0 enter S10 }
  state S10 { on s4 enter S11
    on s1 if g1 enter C0
    on s0 enter S12
    on s3 if g0 enter C0 }
  state S11 { on s4 enter S12
    on s2 enter C0
    on s0 enter C0
    on s3 enter C0
    on s1 enter C0 }
  state S12 { on s3 enter S13
    on s1 enter S13
    on s0 enter S10
    on s2 enter S12
    initial enter Sub12
    state Sub12 }
  state S13 { on s4 enter S14
    on s2 enter S1 }
  state S14 { on s2 enter S15
    on s4 if g1 enter C0
    on s1 enter S14
    on s3 if g0 enter C0 }
  state S15 { on s3 enter S16
    on s2 if g1 enter S6
    initial enter Sub15
    state Sub15 }
  state S16 { on s2 enter C0 }
}
}
}
module M {
module N {
interface If27 {
  sync input port x1i0: [3] P18
  guarded input port x1i1: [2] P17
  guarded input port x1i2: [6] P17
  output port x1o3: [2] M.P20
  guarded input port x1i4: [2] M.P20
  sync input port x1i5: P18
  output port x1o6: [6] M.P19
  output port x1o7: [3] M.P20
  output port x1o8: [3] P17
  output port x1o9: [2] M.P20
  output port x1o10: P17
  sync input port x1i11: [6] P17
  guarded input port x1i12: [3] M.P20
  guarded input port x1i13: [1] P17
  output port x1o14: [6] M.P19
  output port x1o15: [3] M.P20
  output port x1o16: [2] P17
}
}
}
interface If28 {
  output port x2o0: [3] M.P20
  sync input port x2i1: [1] M.P20
  sync input port x2i2: [2] M.P20
  guarded input port x2i3: [6] P18
  sync input port x2i4: [3] P17
  sync input port x2i5: [1] M.P20
  guarded input port x2i6: [6] P17
  output port x2o7: P17
  output port x2o8: P18
  output port x2o9: [3] P18
  sync input port x2i10: [6] P17
  guarded input port x2i11: [3] P18
}
module K {
interface If29 {
  output port x3o0: M.P20
  output port x3o1: [2] M.P20
  output port x3o2: P17
  guarded input port x3i3: M.P20
  output port x3o4: [6] P18
  output port x3o5: [6] P18
  output port x3o6: M.P19
  guarded input port x3i7: [2] P18
  output port x3o8: [2] M.P20
  guarded input port x3i9: [6] M.P19
  guarded input port x3i10: [2] P17
  output port x3o11: [3] P17
  output port x3o12: P18
  output port x3o13: M.P19
  output port x3o14: [3] P18
  output port x3o15: [3] M.P19
  output port x3o16: [2] M.P20
}
}
interface If31 {
  guarded input port x5i0: [6] P18
  sync input port x5i1: [1] P18
  guarded input port x5i2: M.P19
  sync input port x5i3: P18
  guarded input port x5i4: [3] M.P20
  output port x5o5: [2] M.P19
  sync input port x5i6: [2] M.P19
  guarded input port x5i7: M.P19
  sync input port x5i8: [3] M.P20
  output port x5o9: [6] M.P19
  output port x5o10: [3] P17
  guarded input port x5i11: [3] P18
  import If28
}
module K {
queued component C32 {
  command resp port cmdResponseOut
  param get port prmGetOut
  time get port timeGetOut
  event port eventOut
  text event port textEventOut
  product send port productSendOut
  telemetry port tlmOut
  product get port productGetOut
  param set port prmSetOut
  product request port productRequestOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  command recv port cmdIn
  output port po0: M.P19
  guarded input port pi1: P17
  guarded input port pi2: [2] P17
  async command NOP
  telemetry ch0: I64
  telemetry ch1: M.S15 id 0x3
  telemetry ch2: T5 update on change
  telemetry ch3: I32 update on change
  telemetry ch4: T5 update on change
  telemetry ch5: I16 id 0xF
  telemetry ch6: U64 id 0x12 update on change
  event ev0(a0: M.S15) severity diagnostic id 0x0 format "e {}"
  event ev1(a0: A3, a1: I64) severity warning low id 0x3 format "e {} {}"
  event ev2() severity warning low format "e"
  event ev3() severity warning low id 0x9 format "e"
  event ev4(a0: M.N.S6, a1: M.E13) severity activity high id 0xC format "e {} {}"
  event ev5(a0: M.S8) severity activity high id 0xF format "e {}"
  event ev6(a0: M.N.BBT16) severity activity high id 0x12 format "e {}"
  event ev7(a0: M.N.BBT16, a1: BBS14) severity warning low id 0x15 format "e {} {}"
  event ev8(a0: I64, a1: U32) severity activity high id 0x18 format "e {} {}"
  event ev9(a0: M.S1) severity warning low id 0x1B format "e {}"
  event ev10() severity activity high format "e"
  event ev11() severity diagnostic format "e"
  event ev12() severity warning low id 0x24 format "e"
  event ev13(a0: M.E13, a1: U16) severity warning low id 0x27 format "e {} {}"
  event ev14(a0: I64, a1: I16) severity activity high format "e {} {}"
  event ev15(a0: M.E7, a1: M.E13) severity diagnostic id 0x2D format "e {} {}"
  event ev16(a0: K.S11, a1: S2) severity warning low format "e {} {}"
  async command cmd0()
  guarded command cmd1(a0: T5, a1: M.N.BBT16)
  guarded command cmd2()
  sync command cmd3(a0: M.N.BBT16, a1: M.E13)
  param prm0: I8 default 1
  param prm1: U16 default 1 id 0x3
  param prm2: I64 default 1
  param prm3: U64 default 1 id 0x9
  param prm4: I16 default 1 id 0xC
  param prm5: U16 default 1
  param prm6: I8 default 1 id 0x12
  param prm7: I64 default 1
  param prm8: U64 default 1
  param prm9: I16 default 1
  param prm10: I32 default 1
  param prm11: F32 default 1 id 0x21
  product record rec0: M.N.BBT16 id 0x0
  product record rec1: BBS14
  product record rec2: F32 array
  product record rec3: U16
  product record rec4: M.S8 array id 0xC
  product record rec5: M.N.BBT16 array id 0xF
  product record rec6: M.E7
  product record rec7: BBS14 id 0x15
  product record rec8: U64 array
  product record rec9: M.N.BBT16 array
  product record rec10: M.N.S6
  product record rec11: A3 id 0x21
  product record rec12: bool id 0x24
  product record rec13: U32
  product record rec14: U16 id 0x2A
  product record rec15: M.S1 array
  product record rec16: M.S1 array
  product record rec17: F32 id 0x33
  product record rec18: U8 array
  product record rec19: M.E13 array id 0x39
  product record rec20: A3
  product record rec21: T5
  product record rec22: I64 array id 0x42
  product record rec23: M.S15 id 0x45
  product record rec24: M.S1 id 0x48
  product record rec25: M.S8 id 0x4B
  product record rec26: F64 id 0x4E
  product record rec27: M.N.BBT16 id 0x51
  product record rec28: A3 id 0x54
  product record rec29: U8 id 0x57
  product record rec30: F64
  product record rec31: U32
  product record rec32: S2 id 0x60
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  product container cont9 id 0x1B
  product container cont10
  product container cont11
  product container cont12
  product container cont13
  product container cont14
  product container cont15
  product container cont16
  internal port ip0(a0: bool, a1: S2)
  match po0 with pi1
}
}
module K {
queued component C36 {
  telemetry port tlmOut
  product send port productSendOut
  param set port prmSetOut
  product request port productRequestOut
  text event port textEventOut
  time get port timeGetOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  event port eventOut
  param get port prmGetOut
  product get port productGetOut
  command recv port cmdIn
  output port po0: [3] M.P19
  output port po1: M.P19
  async input port pi2: [3] M.P20
  output port po3: M.P19
  output port po4: [1] M.P20
  import K.If29
  import If28
  telemetry ch0: U16 update on change
  telemetry ch1: M.N.BBT16 id 0x3
  telemetry ch2: I64
  event ev0(a0: I8) severity activity high format "e {}"
  event ev1(a0: M.S8, a1: I32) severity activity high id 0x3 format "e {} {}"
  async command cmd0(a0: BBS14, a1: M.S15)
  async command cmd1()
  sync command cmd2()
  async command cmd3(a0: U64)
  guarded command cmd4(a0: F64, a1: M.E13)
  async command cmd5()
  guarded command cmd6()
  sync command cmd7(a0: T5, a1: A3)
  guarded command cmd8()
  sync command cmd9()
  guarded command cmd10()
  sync command cmd11()
  sync command cmd12(a0: T5, a1: M.E7)
  guarded command cmd13(a0: F32)
  async command cmd14()
  sync command cmd15()
  async command cmd16()
  param prm0: I16 default 1 id 0x0
  param prm1: U64 default 1 id 0x3
  param prm2: I32 default 1
  param prm3: I64 default 1
  param prm4: I32 default 1 id 0xC
  param prm5: U16 default 1 id 0xF
  param prm6: I32 default 1
  param prm7: F32 default 1 id 0x15
  param prm8: I16 default 1 id 0x18
  param prm9: I32 default 1
  param prm10: U8 default 1 id 0x1E
  param prm11: I32 default 1
  product record rec0: M.S1
  product record rec1: M.S8
  product record rec2: K.S11 array id 0x6
  product record rec3: U32 id 0x9
  product record rec4: M.S1
  product record rec5: M.S1 id 0xF
  product record rec6: U16 id 0x12
  product record rec7: M.E13
  product record rec8: string
  product record rec9: I32 array
  product record rec10: string array id 0x1E
  product record rec11: U16 array
  product record rec12: M.N.BBT16 id 0x24
  product record rec13: M.S1
  product record rec14: string size 32
  product record rec15: I8
  product record rec16: M.S1 id 0x30
  product record rec17: U64 array id 0x33
  product record rec18: I64 id 0x36
  product record rec19: bool id 0x39
  product record rec20: A3 id 0x3C
  product record rec21: U8
  product record rec22: M.E7 array
  product record rec23: M.S15 array
  product record rec24: U16 array
  product record rec25: M.S8
  product record rec26: F64 array id 0x4E
  product record rec27: M.S8
  product record rec28: I16 array id 0x54
  product record rec29: K.S11 array
  product record rec30: S2 array id 0x5A
  product record rec31: M.S15
  product record rec32: M.S8
  product record rec33: A3
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5
}
}
module M {
instance i38: K.C36 base id 0x20000 queue size 10
}
module M {
instance i39: K.C36 base id 0x30000 queue size 10
}
module M {
instance i41: M.C35 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module K {
instance i44: K.C33 base id 0x80000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i48: M.C35 base id 0xC0000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i49: M.N.C34 base id 0xD0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i50: K.C32 base id 0xE0000 queue size 10
}
instance i51: M.C35 base id 0xF0000 queue size 10 stack size 1024 priority 5
module M {
module N {
instance i54: M.N.C34 base id 0x120000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i55: K.C33 base id 0x130000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i58: M.C35 base id 0x160000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance BBi59: K.C36 base id 0x170000 queue size 10
}
instance i65: K.C36 base id 0x1D0000 queue size 10
module K {
instance i66: K.C33 base id 0x1E0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i67: M.N.C34 base id 0x1F0000 queue size 10 stack size 1024 priority 5
}
instance i68: K.C32 base id 0x200000 queue size 10
module K {
instance i70: K.C32 base id 0x220000 queue size 10
}
module K {
deployment topology BBTop72 {
  instance M.i63
  instance M.N.i54
  instance i37
  instance K.i53
  connections G0 {
    K.i53.x4o9 -> M.N.i54.pi0
    M.i63.po0[0] -> K.i53.x4i3
    M.N.i54.po4 -> i37.pi1
    M.N.i54.po4 -> M.N.i54.pi2
    K.i53.po3 -> i37.pi1
    i37.po4 -> K.i53.x4i3
    K.i53.po0 -> K.i53.pi16
    K.i53.po13 -> K.i53.pi16
    K.i53.x0o5 -> K.i53.x4i2[0]
  }
  connections G1 {
    i37.po4 -> K.i53.x0i11
    K.i53.po14[0] -> K.i53.x4i12
    K.i53.x0o6 -> K.i53.pi7[1]
    K.i53.x4o16 -> M.i63.pi1
    K.i53.po15 -> i37.pi1
    K.i53.x4o7 -> K.i53.x0i8[0]
    K.i53.x4o7 -> M.N.i54.pi0
  }
  connections G2 {
    K.i53.x4o4 -> K.i53.pi7[0]
    K.i53.x0o14[0] -> K.i53.x4i6
  }
  connections G3 {
    K.i53.x4o14 -> M.N.i54.pi3
    K.i53.x0o16 -> K.i53.pi11
    K.i53.po0[1] -> K.i53.pi6
  }
  connections G4 {
    K.i53.x0o6 -> K.i53.pi12
  }
  connections G5 {
    K.i53.x4o4[1] -> K.i53.x0i11
    K.i53.x0o15 -> K.i53.x0i8
    K.i53.x0o16 -> K.i53.pi16
    K.i53.x4o16 -> M.i63.pi2
    K.i53.x0o12[0] -> K.i53.x0i0[1]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.N.i54.ch11
      i37.ch25
      M.N.i54.ch30
    }
    packet Pk1 group 1 {
      i37.ch17
      K.i53.ch3
      i37.ch23
    }
    packet Pk2 id 4 group 2 {
      M.N.i54.ch5
      M.N.i54.ch31
      M.N.i54.ch25
    }
    packet Pk3 group 1 {
      M.N.i54.ch15
      M.i63.ch4
      M.N.i54.ch6
    }
    packet Pk4 id 8 group 0 {
      i37.ch0
      i37.ch4
      K.i53.ch2
    }
    packet Pk5 id 10 group 0 {
      i37.ch28
      i37.ch26
      M.i63.ch0
    }
    packet Pk6 id 12 group 0 {
      M.N.i54.ch16
      M.N.i54.ch21
      M.N.i54.ch23
    }
    packet Pk7 group 1 {
      i37.ch32
      i37.ch5
      i37.ch3
    }
    packet Pk8 id 16 group 3 {
      i37.ch1
      M.N.i54.ch2
      K.i53.ch0
    }
    packet Pk9 id 18 group 0 {
      M.N.i54.ch18
      i37.ch20
      M.N.i54.ch20
    }
    packet Pk10 group 3 {
      M.N.i54.ch27
      M.N.i54.ch29
    }
    packet Pk11 id 22 group 3 {
      M.N.i54.ch24
      M.N.i54.ch9
    }
    packet Pk12 group 2 {
      M.N.i54.ch7
      K.i53.ch1
    }
    packet Pk13 id 26 group 0 {
      i37.ch6
      i37.ch33
    }
    packet Pk14 group 3 {
      M.N.i54.ch8
      M.N.i54.ch14
      M.N.i54.ch8
    }
    packet Pk15 group 3 {
      i37.ch8
      M.i63.ch1
    }
    packet Pk16 id 32 group 3 {
      i37.ch2
      i37.ch11
      i37.ch11
    }
  } omit {
    M.N.i54.ch10
    M.N.i54.ch12
    i37.ch22
    M.i63.ch2
    i37.ch19
    i37.ch9
    M.i63.ch5
    M.N.i54.ch33
    M.N.i54.ch22
    i37.ch16
    i37.ch31
    M.N.i54.ch13
    M.N.i54.ch19
    M.N.i54.ch1
    i37.ch14
    M.N.i54.ch17
    i37.ch21
    M.N.i54.ch3
    i37.ch24
    M.i63.ch3
    M.N.i54.ch0
    M.i63.ch6
    M.N.i54.ch26
    i37.ch30
    M.N.i54.ch4
    i37.ch27
    i37.ch29
    i37.ch18
    i37.ch12
    M.N.i54.ch32
    i37.ch10
    i37.ch15
    i37.ch13
    i37.ch7
    M.N.i54.ch28
  }
}
}
