module M {
dictionary enum E1 { K0, K1, K2, K3, K4 }
}
module M {
type T2 = M.E1
}
dictionary array A3 = [8] M.T2
module M {
dictionary struct S4 { f28: U64, f9: [2] M.E1, f31: U64, f17: I16, f16: A3, f32: I16, f13: I16, f25: U8, f29: A3, f18: [2] A3, f20: I32, f8: U32, f12: I64, f6: M.T2, f1: I64, f10: [1] M.E1, f21: I16, f24: [1] F32, f22: U16, f7: F64, f30: I16, f27: U8, f11: [3] F32, f4: U64, f3: U32, f26: F64, f23: [1] I64, f0: U32, f5: F32, f33: [2] I32, f14: [3] U64, f2: [3] F64, f19: U32, f15: I64 }
}
module M {
constant c5 = true
}
dictionary enum E6: U8 { K0, K1, K2, K3, K4, K5 }
module K {
constant c7 = 8
}
module M {
constant c8 = true
}
module M {
struct S9 { f2: U64, f1: U16, f0: M.S4, f3: U16, f4: [1] U16, f6: U8, f8: U32, f5: U16, f7: U32 }
}
module M {
dictionary struct S12 { f4: F32, f13: U16, f24: U16, f18: I64, f30: U16, f28: U32, f25: M.S9, f14: [2] U64, f5: M.S9, f12: U64, f32: U16, f7: F32, f22: M.S4, f1: [2] E6, f26: F32, f3: U64, f2: A3, f8: [2] I8, f23: U8, f10: I64, f17: K.S10, f16: F64, f21: [1] M.E1, f27: I16, f20: F32, f0: I16, f29: U32, f33: I32, f6: M.S4, f11: U32, f19: F64, f31: U16, f15: [1] A3, f9: U64 }
}
module M {
dictionary constant c13 = 59
}
module M {
module N {
enum E14 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32 }
}
}
module M {
module N {
dictionary enum E16 { K0, K1, K2, K3, K4, K5, K6 }
}
}
struct BBS17 { f20: I16, f5: U32, f0: I64, f4: K.S10, f32: I32, f28: F64, f10: [3] I64, f23: U32, f19: I64, f25: U16, f7: bool, f21: U64, f8: I32, f29: I32, f2: F64, f12: F64, f26: I32, f27: [1] F64, f22: U8, f30: U64, f9: I16, f15: U16, f13: [3] I8, f33: M.N.E16, f17: I16, f24: E6, f1: F32, f3: I32, f31: M.S4, f14: U32, f16: I8, f6: F64, f18: I16, f11: F32 }
module M {
dictionary constant BBc18 = 1
}
module K {
struct S19 { f6: U16, f1: F64, f5: I64, f4: U64, f2: M.N.A15, f0: F32, f3: I8 }
}
module M {
dictionary struct S20 { f1: [2] I32, f0: [2] M.S4, f11: I8, f10: U8, f7: M.S9, f5: I16, f4: I64, f8: [2] I16, f2: [3] I32, f3: U64, f6: I32, f9: U32 }
}
module K {
constant c22 = [0, 1, 2, 3]
}
module M {
dictionary constant c23 = K.c7 * 2
}
module M {
port P26(a0: I32, ref a1: I32)
}
module M {
port P27()
}
module M {
port P28()
}
module M {
state machine SM29 {
  action a0
  action a1
  guard g0
  signal s0
  initial do { a1 } enter S0
  state S0 { on s0 do { a1 } enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 do { a0, a0 } enter S5 }
  state S5 { on s0 enter S6 }
  state S6 { on s0 do { a0 } enter S7 }
  state S7 { on s0 do { a0 } enter S8 }
  state S8 { on s0 enter S9 }
  state S9 { on s0 enter S10 }
  state S10 { on s0 do { a1 } enter S11 }
  state S11 { on s0 if g0 enter S7 }
}
}
module M {
module N {
state machine SM30 {
  action a0
  action a1
  action a2
  guard g0
  guard g1
  signal s0
  initial enter C0
  choice C0 { if g1 enter C1 else enter S2 }
  choice C1 { if g1 do { a0 } enter C2 else do { a1 } enter C5 }
  choice C2 { if g0 do { a2, a2 } enter C3 else enter S1 }
  choice C3 { if g0 enter C4 else enter C7 }
  choice C4 { if g1 enter C5 else enter C8 }
  choice C5 { if g1 enter C6 else do { a2, a1 } enter C7 }
  choice C6 { if g0 enter C7 else do { a2 } enter S2 }
  choice C7 { if g1 enter C8 else do { a1, a1 } enter C8 }
  choice C8 { if g1 do { a0 } enter S0 else do { a1, a2 } enter S0 }
  state S0 { on s0 enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter C0 }
}
}
}
active component AaC32 {
  sync product recv port productRecvIn
  param set port prmSetOut
  command recv port cmdIn
  product send port productSendOut
  product get port productGetOut
  text event port textEventOut
  time get port timeGetOut
  product request port productRequestOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  param get port prmGetOut
  event port eventOut
  telemetry port tlmOut
  event ev7() severity activity high format "e"
  telemetry ch2: M.N.E14
  telemetry ch27: M.S12 update on change
  telemetry ch0: I16 update on change
  product record rec11: M.S12
  telemetry ch9: U8
  telemetry ch5: F64 update on change
  param prm5: I32 default 1
  internal port ip8()
  telemetry ch16: I8 update on change
  telemetry ch8: I32
  product record rec7: K.S24 array
  product container cont1
  telemetry ch21: M.S12
  async command cmd1()
  product record rec3: M.N.E16
  param prm2: U8 default 1
  event ev4() severity diagnostic format "e"
  telemetry ch29: string size 20
  telemetry ch30: F64 update on change
  output port po4: [2] M.P26
  product record rec5: M.N.E16
  param prm4: I16 default 1
  product container cont3
  event ev3(a0: F32) severity diagnostic format "e {}"
  sync command cmd6(a0: bool)
  output port po6: M.P27
  telemetry ch17: I32
  param prm1: U8 default 1
  telemetry ch22: A3
  event ev0() severity activity high format "e"
  param prm7: U64 default 1
  output port po7: M.P26
  state machine instance smi1: M.N.SM30
  internal port ip4()
  telemetry ch12: U8 update on change
  telemetry ch33: I32
  telemetry ch15: U8 update on change
  event ev16() severity activity high format "e"
  telemetry ch13: F32
  event ev5(a0: E6, a1: M.E1) severity diagnostic format "e {} {}"
  sync command cmd5()
  telemetry ch3: bool update on change
  event ev2() severity warning low format "e"
  internal port ip3()
  event ev8(a0: bool, a1: F32) severity diagnostic format "e {} {}"
  product record rec10: M.S9 array
  product container cont6
  event ev12() severity diagnostic format "e"
  internal port ip7(a0: K.S10)
  product container cont5
  state machine instance smi4: M.N.SM30
  state machine instance smi3: M.N.SM30
  param prm3: U8 default 1
  telemetry ch7: K.S24
  param prm6: U64 default 1
  telemetry ch24: K.S19 update on change
  guarded input port pi2: [6] M.P28
  async command cmd4()
  telemetry ch6: I64
  telemetry ch28: I32 update on change
  telemetry ch26: I16
  product record rec8: I32
  internal port ip5(a0: U8, a1: I8)
  event ev11(a0: K.S19) severity activity high format "e {}"
  event ev15(a0: I32) severity activity high format "e {}"
  internal port ip2(a0: I64)
  product container cont7
  guarded input port pi3: [3] M.P26
  telemetry ch1: string size 34 update on change
  event ev9(a0: bool, a1: M.E1) severity activity high format "e {} {}"
  state machine instance smi5: M.N.SM30
  product record rec1: U8
  event ev6(a0: U32, a1: I32) severity diagnostic format "e {} {}"
  product record rec4: I32
  telemetry ch19: I64 update on change
  telemetry ch20: M.N.A15 update on change
  product record rec0: BBS17
  product container cont11
  telemetry ch18: I8 update on change
  telemetry ch31: M.S20
  telemetry ch32: U32
  state machine instance smi0: M.SM29
  product record rec2: K.S24
  telemetry ch10: M.T2 update on change
  product container cont4
  internal port ip0(a0: F64)
  product container cont10
  internal port ip1(a0: K.S10, a1: U16)
  output port po8: M.P27
  event ev10(a0: I8) severity warning low format "e {}"
  product container cont8
  telemetry ch4: bool update on change
  telemetry ch25: I8 update on change
  product record rec9: M.S9 array
  async command cmd0(a0: M.N.E16)
  output port po5: [3] M.P27
  param prm8: U32 default 1
  product container cont0
  telemetry ch23: I64
  sync command cmd3(a0: bool)
  state machine instance smi2: M.SM29
  event ev1() severity warning low format "e"
  async command cmd2()
  param prm0: U32 default 1
  event ev14(a0: I64) severity warning low format "e {}"
  telemetry ch14: I8
  product container cont9
  async command NOP
  event ev13(a0: K.S19) severity activity high format "e {}"
  product record rec6: string
  guarded input port pi0: [3] M.P28
  telemetry ch11: I32
  output port po1: [3] M.P26
  product container cont2
  internal port ip6()
}
module K {
passive component C35 {
  sync product recv port productRecvIn
  product get port productGetOut
  product request port productRequestOut
  event port eventOut
  time get port timeGetOut
  command recv port cmdIn
  command reg port cmdRegOut
  text event port textEventOut
  telemetry port tlmOut
  param get port prmGetOut
  command resp port cmdResponseOut
  param set port prmSetOut
  product send port productSendOut
  output port po0: [3] M.P26
  sync input port pi1: [3] M.P25
  output port po2: [6] M.P28
  output port po3: [3] M.P28
  sync input port pi4: M.P27
  output port po5: [6] M.P28
  sync input port pi6: M.P25
  output port po7: [3] M.P28
  guarded input port pi8: [2] M.P26
  output port po9: [2] M.P25
  output port po10: [3] M.P25
  guarded input port pi11: [3] M.P27
  telemetry ch0: F32 update on change
  telemetry ch1: I8
  telemetry ch2: F32 update on change
  telemetry ch3: string size 38
  telemetry ch4: I32
  telemetry ch5: I8 update on change
  telemetry ch6: M.S12
  telemetry ch7: M.N.E14 update on change
  telemetry ch8: I16 id 0x18
  telemetry ch9: I16 id 0x1B update on change
  telemetry ch10: string update on change
  telemetry ch11: U32 id 0x21
  telemetry ch12: I16 id 0x24
  telemetry ch13: I8 id 0x27 update on change
  telemetry ch14: K.S10 id 0x2A
  telemetry ch15: F64 id 0x2D
  telemetry ch16: U64 id 0x30
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1(a0: K.S10, a1: U16) severity diagnostic format "e {} {}"
  event ev2() severity activity high format "e"
  event ev3() severity warning low format "e"
  event ev4(a0: M.E1) severity diagnostic format "e {}"
  event ev5(a0: M.N.E16) severity warning low id 0xF format "e {}"
  event ev6(a0: K.S24, a1: M.S20) severity warning low id 0x12 format "e {} {}"
  event ev7(a0: bool) severity activity high format "e {}"
  event ev8(a0: K.S10) severity diagnostic id 0x18 format "e {}"
  guarded command cmd0(a0: M.S20, a1: M.N.E16)
  param prm0: F32 default 1 id 0x0
  param prm1: F64 default 1
  param prm2: F32 default 1
  param prm3: U64 default 1 id 0x9
  param prm4: I8 default 1 id 0xC
  param prm5: I64 default 1
  param prm6: I32 default 1 id 0x12
  product record rec0: U16 id 0x0
  product record rec1: M.T2 id 0x3
  product record rec2: K.S10 array id 0x6
  product record rec3: I8
  product record rec4: K.S19 array
  product record rec5: M.N.E16
  product record rec6: I16
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6
  product container cont7
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11
}
}
module K {
instance i39: AaC32 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i40: K.C31 base id 0x40000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i41: M.N.C34 base id 0x50000
}
instance i42: K.C35 base id 0x60000
module M {
instance BBi45: M.N.C36 base id 0x90000 queue size 10 stack size 1024 priority 5
}
deployment topology Top46 {
  instance i44
  connections G0 {
    i44.po1 -> i44.pi6[0]
    i44.po3 -> i44.pi12
    i44.po1[1] -> i44.pi6
    i44.po3 -> i44.pi12[1]
    i44.po3[2] -> i44.pi12[0]
    i44.po15 -> i44.pi6[1]
    i44.po10 -> i44.pi5[0]
    i44.po14 -> i44.pi8[4]
    i44.po7[0] -> i44.pi12[0]
    i44.po2 -> i44.pi12
    i44.po7 -> i44.pi12[1]
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      i44.ch6
    }
    packet Pk1 id 2 group 3 {
      i44.ch0
    }
    packet Pk2 id 4 group 0 {
      i44.ch1
    }
    packet Pk3 id 6 group 3 {
      i44.ch3
    }
    packet Pk4 group 0 {
      i44.ch4
    }
    packet Pk5 id 10 group 0 {
      i44.ch8
    }
    packet Pk6 group 1 {
      i44.ch5
    }
    packet Pk7 group 2 {
      i44.ch2
    }
    packet Pk8 id 16 group 2 {
      i44.ch2
    }
    packet Pk9 group 0 {
      
    }
    packet Pk10 id 20 group 1 {
      
    }
    packet Pk11 id 22 group 2 {
      
    }
  } omit {
    i44.ch7
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      i44.ch2
    }
    packet Pk1 group 3 {
      i44.ch5
    }
    packet Pk2 id 4 group 1 {
      i44.ch1
    }
    packet Pk3 group 3 {
      i44.ch6
    }
    packet Pk4 id 8 group 1 {
      i44.ch4
    }
    packet Pk5 id 10 group 0 {
      i44.ch8
    }
    packet Pk6 id 12 group 3 {
      i44.ch0
      i44.ch0
    }
    packet Pk7 id 14 group 1 {
      i44.ch3
      i44.ch3
    }
    packet Pk8 group 2 {
      
    }
    packet Pk9 id 18 group 2 {
      
    }
    packet Pk10 group 3 {
      
    }
    packet Pk11 id 22 group 0 {
      
    }
  } omit {
    i44.ch7
  }
}
module M {
deployment topology Top48 {
  instance M.N.i40
  instance i38
  instance K.i39
  instance M.N.i37
  instance M.N.i43
  instance M.i41
  instance i44
  instance i42
  instance M.BBi45
  connections G0 {
    K.i39.po1 -> M.i41.pi1
    i42.po0[0] -> M.i41.pi1[1]
    M.i41.po10 -> M.N.i37.pi3
    M.N.i43.po11[0] -> M.N.i37.pi8[0]
  }
  connections G1 {
    i42.po10 -> M.N.i43.pi3
    K.i39.po1 -> i42.pi8[0]
    i42.po2 -> M.i41.pi2
  }
  connections G2 {
    i44.po14 -> i44.pi8
    M.N.i43.po10 -> M.N.i37.pi3
    K.i39.po1[2] -> M.i41.pi1
    M.N.i40.po14 -> i44.pi0
    i38.po4 -> M.N.i37.pi5
    K.i39.po7[0] -> i44.pi12
    i42.po0 -> M.i41.pi1
    M.N.i43.po10 -> M.N.i40.pi0[0]
    M.N.i37.po0 -> M.N.i40.pi6
    M.N.i43.po11[1] -> M.N.i37.pi8
    M.i41.po0 -> i42.pi4
  }
  connections G3 {
    M.i41.po10 -> i42.pi1
    K.i39.po5 -> M.i41.pi9[0]
    i38.po4 -> i38.pi3
    i38.po5[0] -> M.N.i37.pi9
    K.i39.po4 -> i38.pi3
    i42.po3[0] -> K.i39.pi0
    i38.po5 -> i44.pi6[1]
    K.i39.po5[1] -> M.i41.pi9
    M.N.i37.po11 -> M.N.i43.pi4
    K.i39.po6 -> M.N.i40.pi6[0]
  }
  connections G4 {
    M.i41.po11 -> M.i41.pi4[0]
    M.N.i43.po11[2] -> M.N.i37.pi2
  }
  connections G5 {
    M.N.i43.po0 -> i42.pi4
    i42.po0 -> M.N.i37.pi5[1]
    i44.po3[0] -> M.BBi45.pi0
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.N.i43.ch1
      M.N.i37.ch22
      M.i41.ch12
      i38.ch32
      i38.ch30
      i42.ch11
      M.i41.ch2
      i38.ch10
      i42.ch2
      M.N.i37.ch5
      i42.ch5
      M.i41.ch6
      M.BBi45.ch6
      M.N.i43.ch18
      K.i39.ch23
      M.N.i43.ch32
    }
    packet Pk1 id 2 group 3 {
      M.N.i43.ch19
      i44.ch1
      K.i39.ch28
      M.N.i37.ch1
      M.N.i37.ch27
      M.i41.ch17
      M.N.i37.ch6
      i38.ch15
      M.i41.ch25
      i38.ch26
      i44.ch5
      M.N.i37.ch17
      M.N.i37.ch23
      K.i39.ch6
      K.i39.ch19
      M.N.i37.ch3
    }
    packet Pk2 id 4 group 2 {
      i42.ch13
      i38.ch27
      M.i41.ch7
      M.N.i37.ch11
      M.i41.ch30
      M.N.i43.ch9
      M.i41.ch3
      i44.ch8
      M.i41.ch13
      K.i39.ch0
      i42.ch8
      M.N.i43.ch7
      M.N.i40.ch1
      M.N.i37.ch29
      i38.ch12
      i38.ch23
      M.N.i43.ch9
    }
    packet Pk3 group 3 {
      M.i41.ch0
      M.i41.ch28
      M.i41.ch21
      M.N.i37.ch13
      K.i39.ch31
      M.N.i43.ch11
      M.N.i40.ch6
      M.i41.ch15
      i38.ch2
      i42.ch1
      M.i41.ch26
      M.N.i37.ch28
      K.i39.ch17
      M.N.i40.ch5
      i42.ch4
      i38.ch33
    }
    packet Pk4 id 8 group 0 {
      i38.ch13
      K.i39.ch5
      M.N.i37.ch8
      M.N.i43.ch31
      K.i39.ch24
      M.i41.ch23
      M.BBi45.ch0
      M.i41.ch10
      K.i39.ch8
      i38.ch29
      K.i39.ch12
      M.N.i43.ch4
      K.i39.ch25
      M.N.i40.ch2
      M.BBi45.ch4
      M.i41.ch20
      M.i41.ch10
    }
    packet Pk5 group 1 {
      M.i41.ch29
      M.N.i40.ch8
      M.i41.ch16
      M.N.i37.ch15
      M.N.i43.ch0
      i38.ch11
      i44.ch7
      M.N.i43.ch20
      i42.ch9
      K.i39.ch32
      i38.ch9
      i38.ch28
      M.i41.ch27
      M.N.i37.ch30
      M.i41.ch19
      K.i39.ch22
    }
    packet Pk6 group 3 {
      K.i39.ch3
      i38.ch16
      M.N.i43.ch6
      M.i41.ch5
      M.N.i43.ch23
      i38.ch3
      K.i39.ch20
      M.i41.ch11
      M.N.i43.ch14
      i44.ch4
      i42.ch6
      M.N.i37.ch7
      M.N.i37.ch10
      K.i39.ch9
      i38.ch0
      K.i39.ch10
    }
    packet Pk7 group 3 {
      K.i39.ch26
      i38.ch6
      i38.ch31
      i44.ch3
      M.N.i40.ch3
      i38.ch19
      M.N.i43.ch24
      M.N.i43.ch13
      K.i39.ch4
      M.N.i43.ch33
      i42.ch0
      i42.ch16
      M.i41.ch24
      M.N.i37.ch12
      M.N.i37.ch0
      M.N.i43.ch28
    }
    packet Pk8 id 16 group 2 {
      i38.ch1
      M.N.i37.ch9
      i38.ch18
      i42.ch10
      i44.ch6
      M.BBi45.ch3
      M.BBi45.ch1
      M.N.i37.ch33
      M.N.i43.ch27
      K.i39.ch16
      M.N.i43.ch3
      M.N.i40.ch7
      i38.ch25
      M.N.i37.ch26
      M.N.i37.ch2
      M.N.i40.ch4
    }
    packet Pk9 id 18 group 3 {
      i38.ch4
      K.i39.ch29
      M.N.i43.ch21
      M.BBi45.ch2
      K.i39.ch1
      i38.ch17
      K.i39.ch15
      M.N.i37.ch32
      M.N.i37.ch31
      K.i39.ch33
      M.N.i37.ch21
      M.i41.ch22
      i44.ch0
      M.BBi45.ch5
      M.i41.ch32
    }
    packet Pk10 id 20 group 1 {
      M.i41.ch4
      K.i39.ch14
      i42.ch15
      M.N.i37.ch25
      i42.ch7
      K.i39.ch30
      i38.ch22
      K.i39.ch7
      K.i39.ch2
      i42.ch12
      i44.ch2
      i38.ch8
      M.i41.ch9
      M.N.i43.ch25
      i38.ch20
    }
    packet Pk11 id 22 group 1 {
      M.N.i43.ch22
      K.i39.ch11
      M.i41.ch31
      i38.ch21
      i42.ch14
      i38.ch5
      M.N.i40.ch0
      M.N.i43.ch5
      K.i39.ch21
      i38.ch14
      M.N.i43.ch17
      M.i41.ch1
      M.N.i43.ch16
      M.N.i37.ch18
      M.N.i43.ch2
    }
  } omit {
    M.N.i43.ch30
    M.N.i37.ch20
    K.i39.ch27
    M.N.i37.ch19
    K.i39.ch18
    i38.ch7
    M.N.i37.ch16
    M.N.i43.ch10
    M.N.i37.ch24
    i42.ch3
    K.i39.ch13
    M.N.i43.ch26
    M.i41.ch8
    M.N.i37.ch14
    M.N.i43.ch8
    M.i41.ch14
    M.i41.ch33
    M.N.i43.ch29
    M.N.i43.ch12
    i38.ch24
    M.N.i43.ch15
    M.i41.ch18
    M.N.i37.ch4
  }
}
}
module M {
deployment topology Top49 {
  instance M.BBi45
  instance i38
  instance M.i41
  instance i44
  instance M.N.i40
  instance K.i39
  instance i42
  instance M.N.i37
  instance M.N.i43
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  connections G0 {
    M.i41.po11 -> i38.pi2[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.N.i40.ch2
      M.i41.ch2
      M.N.i43.ch5
      K.i39.ch22
      K.i39.ch21
      M.N.i37.ch16
      K.i39.ch28
      K.i39.ch30
      M.N.i40.ch0
      M.N.i43.ch4
      K.i39.ch4
      M.i41.ch30
      M.N.i40.ch7
    }
    packet Pk1 id 2 group 2 {
      M.N.i43.ch25
      M.N.i43.ch20
      M.BBi45.ch3
      M.N.i37.ch10
      M.i41.ch33
      M.i41.ch8
      M.i41.ch13
      M.N.i40.ch6
      i42.ch10
      K.i39.ch13
      M.i41.ch19
      M.i41.ch25
      M.i41.ch3
    }
    packet Pk2 group 3 {
      M.i41.ch32
      i38.ch21
      i42.ch13
      i38.ch14
      i38.ch20
      K.i39.ch16
      K.i39.ch27
      K.i39.ch18
      i38.ch15
      M.i41.ch21
      K.i39.ch12
      M.N.i37.ch1
      i38.ch4
    }
    packet Pk3 id 6 group 0 {
      M.N.i43.ch31
      i38.ch3
      M.N.i43.ch33
      K.i39.ch8
      M.BBi45.ch6
      i38.ch33
      M.N.i37.ch3
      M.N.i43.ch26
      M.N.i43.ch24
      M.N.i37.ch33
      i38.ch2
      M.N.i37.ch25
    }
    packet Pk4 group 2 {
      M.i41.ch29
      K.i39.ch7
      K.i39.ch2
      i38.ch13
      M.N.i37.ch2
      M.N.i43.ch6
      M.N.i43.ch8
      K.i39.ch23
      M.i41.ch17
      K.i39.ch29
      M.i41.ch27
      M.N.i37.ch4
    }
    packet Pk5 group 2 {
      K.i39.ch31
      M.N.i40.ch4
      i42.ch6
      M.N.i43.ch27
      M.N.i43.ch13
      i44.ch6
      M.N.i43.ch0
      M.i41.ch15
      M.N.i43.ch29
      i38.ch1
      K.i39.ch10
      M.BBi45.ch1
    }
    packet Pk6 group 0 {
      K.i39.ch1
      K.i39.ch24
      M.N.i37.ch8
      M.N.i37.ch13
      K.i39.ch17
      M.N.i37.ch26
      M.BBi45.ch5
      M.i41.ch16
      i38.ch5
      M.N.i37.ch6
      K.i39.ch0
      i42.ch9
    }
    packet Pk7 id 14 group 0 {
      M.N.i40.ch3
      M.N.i40.ch8
      M.i41.ch14
      M.i41.ch4
      M.N.i37.ch9
      K.i39.ch32
      i38.ch6
      M.N.i43.ch10
      i38.ch27
      M.N.i43.ch11
      M.N.i37.ch30
      K.i39.ch5
    }
    packet Pk8 id 16 group 0 {
      M.i41.ch24
      K.i39.ch9
      i38.ch10
      M.N.i37.ch7
      M.N.i37.ch27
      i38.ch12
      M.i41.ch7
      M.i41.ch1
      i44.ch1
      M.N.i40.ch5
      M.N.i43.ch2
      i42.ch7
    }
  } omit {
    K.i39.ch25
    M.N.i43.ch9
    M.N.i37.ch32
    M.N.i43.ch21
    K.i39.ch11
    i38.ch23
    i38.ch17
    i42.ch5
    M.N.i43.ch30
    M.N.i37.ch17
    M.BBi45.ch4
    M.i41.ch28
    i42.ch4
    i42.ch11
    i44.ch2
    M.i41.ch6
    M.N.i37.ch0
    i42.ch2
    i38.ch11
    K.i39.ch33
    M.i41.ch18
    M.N.i37.ch11
    M.N.i37.ch28
    i42.ch12
    K.i39.ch15
    M.N.i43.ch1
    M.N.i37.ch20
    i38.ch16
    M.N.i43.ch16
    K.i39.ch14
    i42.ch3
    M.N.i43.ch18
    i38.ch26
    M.N.i43.ch23
    M.N.i37.ch18
    K.i39.ch3
    i42.ch14
    i44.ch5
    i42.ch1
    M.i41.ch9
    i38.ch29
    M.i41.ch10
    i42.ch16
    M.N.i37.ch21
    i38.ch9
    i38.ch32
    i42.ch15
    M.i41.ch20
    M.N.i37.ch22
    M.N.i40.ch1
    M.N.i37.ch23
    M.N.i43.ch15
    M.N.i43.ch7
    M.i41.ch22
    M.N.i37.ch15
    M.i41.ch5
    i38.ch7
    i38.ch18
    M.N.i43.ch19
    M.N.i37.ch29
    i38.ch8
    M.N.i37.ch12
    M.i41.ch11
    M.i41.ch31
    i44.ch4
    M.i41.ch23
    i44.ch0
    i44.ch3
    i38.ch30
    K.i39.ch19
    i38.ch25
    M.N.i43.ch12
    i38.ch19
    M.N.i43.ch3
    i38.ch28
    M.i41.ch0
    M.N.i43.ch17
    i38.ch0
    M.N.i37.ch5
    i44.ch7
    M.i41.ch12
    M.N.i43.ch22
    M.N.i37.ch24
    i38.ch24
    M.BBi45.ch2
    i44.ch8
    i42.ch0
    M.BBi45.ch0
    K.i39.ch26
    K.i39.ch6
    K.i39.ch20
    M.N.i43.ch32
    M.N.i37.ch31
    i38.ch22
    M.i41.ch26
    i42.ch8
    M.N.i43.ch28
    M.N.i37.ch19
    M.N.i37.ch14
    M.N.i43.ch14
    i38.ch31
  }
}
}
deployment topology Top50 {
  instance i44
  instance M.i41
  instance M.N.i40
  instance M.N.i37
  instance M.BBi45
  instance M.N.i43
  instance i38
  instance K.i39
  instance i42
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry packets PS0 {
    packet Pk0 group 1 {
      i38.ch21
      M.N.i37.ch20
      i38.ch23
      i42.ch1
      M.N.i43.ch10
      i42.ch8
      i38.ch10
      K.i39.ch23
      i38.ch19
      M.N.i37.ch14
      M.i41.ch14
      i38.ch11
      M.i41.ch9
      M.N.i43.ch29
      K.i39.ch0
      M.N.i43.ch23
      K.i39.ch27
      i42.ch4
      M.N.i43.ch15
      M.i41.ch23
      i38.ch24
      i42.ch11
      i42.ch10
      K.i39.ch24
      M.N.i37.ch18
      K.i39.ch2
      M.N.i37.ch3
    }
    packet Pk1 group 1 {
      M.N.i43.ch33
      M.N.i43.ch27
      M.i41.ch29
      M.BBi45.ch6
      M.BBi45.ch2
      M.i41.ch28
      i38.ch3
      M.N.i43.ch14
      K.i39.ch15
      i44.ch1
      M.N.i43.ch7
      i38.ch27
      K.i39.ch26
      M.BBi45.ch5
      M.N.i40.ch0
      i38.ch7
      M.N.i37.ch1
      M.N.i37.ch32
      M.N.i43.ch16
      M.N.i37.ch23
      M.i41.ch16
      M.N.i43.ch12
      K.i39.ch28
      M.i41.ch2
      M.i41.ch15
      M.N.i43.ch20
      M.N.i43.ch22
    }
    packet Pk2 group 0 {
      M.N.i37.ch16
      M.N.i43.ch6
      K.i39.ch33
      M.i41.ch12
      K.i39.ch1
      i42.ch13
      i38.ch29
      M.N.i43.ch18
      M.N.i37.ch19
      i42.ch6
      i38.ch25
      M.N.i43.ch17
      M.N.i37.ch15
      M.N.i37.ch7
      M.i41.ch3
      M.N.i37.ch2
      i38.ch18
      M.N.i40.ch7
      K.i39.ch3
      M.N.i43.ch9
      M.i41.ch18
      M.N.i40.ch1
      i42.ch14
      M.N.i37.ch5
      K.i39.ch22
      i44.ch2
      M.N.i37.ch30
    }
    packet Pk3 group 1 {
      M.N.i37.ch25
      M.N.i37.ch33
      K.i39.ch13
      M.N.i40.ch5
      M.BBi45.ch4
      M.N.i43.ch26
      M.N.i37.ch26
      M.N.i43.ch11
      i38.ch16
      M.N.i43.ch13
      i42.ch5
      M.N.i43.ch30
      M.N.i37.ch0
      M.N.i43.ch19
      M.N.i43.ch31
      i44.ch6
      M.N.i37.ch17
      i42.ch15
      M.N.i37.ch31
      M.N.i43.ch5
      i38.ch15
      i38.ch0
      K.i39.ch10
      M.N.i40.ch4
      i44.ch8
      M.i41.ch26
    }
  } omit {
    M.i41.ch24
    i44.ch7
    M.N.i37.ch24
    M.i41.ch11
    M.i41.ch8
    M.N.i37.ch8
    M.N.i37.ch10
    i42.ch16
    M.N.i40.ch3
    M.N.i43.ch3
    i38.ch33
    M.N.i37.ch12
    K.i39.ch8
    i38.ch14
    M.N.i43.ch1
    M.i41.ch13
    M.i41.ch19
    K.i39.ch14
    i42.ch9
    i42.ch7
    M.BBi45.ch1
    M.N.i40.ch8
    i44.ch3
    K.i39.ch29
    M.BBi45.ch0
    M.N.i37.ch21
    i38.ch8
    i38.ch1
    M.i41.ch33
    M.N.i37.ch29
    M.N.i37.ch28
    K.i39.ch20
    M.i41.ch0
    i42.ch12
    K.i39.ch31
    M.i41.ch7
    M.N.i43.ch4
    M.i41.ch22
    M.i41.ch1
    M.N.i40.ch6
    i38.ch22
    K.i39.ch4
    K.i39.ch32
    K.i39.ch19
    M.i41.ch4
    K.i39.ch30
    K.i39.ch11
    M.N.i43.ch8
    M.i41.ch5
    K.i39.ch6
    K.i39.ch21
    i42.ch3
    M.N.i37.ch13
    M.i41.ch25
    i38.ch4
    K.i39.ch17
    i38.ch20
    i38.ch32
    M.N.i43.ch28
    M.i41.ch17
    i44.ch4
    M.N.i40.ch2
    M.N.i43.ch32
    M.N.i43.ch21
    i38.ch2
    K.i39.ch7
    M.i41.ch31
    M.N.i37.ch11
    i38.ch9
    i38.ch5
    K.i39.ch18
    M.N.i37.ch9
    i42.ch0
    M.i41.ch27
    M.N.i43.ch2
    K.i39.ch5
    M.i41.ch21
    i38.ch13
    i38.ch30
    K.i39.ch12
    i38.ch31
    i38.ch6
    K.i39.ch16
    K.i39.ch25
    i42.ch2
    M.N.i37.ch22
    M.N.i43.ch25
    i38.ch26
    i38.ch17
    M.i41.ch30
    M.i41.ch20
    M.BBi45.ch3
    i44.ch5
    i38.ch12
    i44.ch0
    M.N.i43.ch0
    M.N.i43.ch24
    M.i41.ch6
    M.i41.ch10
    M.N.i37.ch27
    M.N.i37.ch6
    M.N.i37.ch4
    i38.ch28
    M.i41.ch32
    K.i39.ch9
  }
  telemetry packets PS1 {
    packet Pk0 group 0 {
      M.N.i43.ch30
      i42.ch14
      M.N.i37.ch13
      M.N.i43.ch11
      M.N.i37.ch20
      K.i39.ch27
      M.N.i43.ch29
      M.N.i43.ch2
      M.N.i37.ch23
      M.N.i37.ch7
      M.BBi45.ch4
      K.i39.ch7
      K.i39.ch22
      M.N.i43.ch25
      M.i41.ch6
      M.N.i40.ch1
      M.i41.ch29
      M.N.i37.ch14
      K.i39.ch20
      i42.ch7
      i44.ch5
      K.i39.ch23
      M.N.i37.ch12
      M.i41.ch9
      K.i39.ch11
      M.N.i43.ch12
      M.N.i43.ch19
      i44.ch6
      M.i41.ch23
      M.N.i43.ch3
      i38.ch14
      M.BBi45.ch3
      M.N.i37.ch10
      i38.ch6
      M.N.i43.ch4
      i38.ch25
      M.N.i43.ch13
      i44.ch7
      M.N.i43.ch31
      M.N.i43.ch24
      M.i41.ch32
      K.i39.ch12
      M.i41.ch15
      i38.ch8
      K.i39.ch19
      M.N.i37.ch4
      i42.ch4
      M.N.i40.ch5
      M.N.i43.ch18
      M.N.i37.ch0
      i38.ch12
      M.i41.ch4
      M.N.i43.ch6
      M.i41.ch19
      M.i41.ch22
      M.N.i37.ch21
      M.N.i43.ch27
      M.N.i37.ch15
      i38.ch7
      i38.ch24
      M.N.i40.ch6
      M.N.i37.ch8
      M.N.i37.ch30
      i38.ch28
      i42.ch2
      M.N.i43.ch8
      M.i41.ch3
      i44.ch0
      K.i39.ch14
      i42.ch5
      M.N.i40.ch7
      i42.ch15
      M.i41.ch10
      M.N.i37.ch11
      i44.ch3
      M.N.i37.ch26
      M.N.i43.ch10
      i38.ch1
      M.N.i37.ch25
      M.N.i43.ch33
      i38.ch22
      M.N.i37.ch29
      i42.ch6
      M.i41.ch7
      M.N.i40.ch0
      M.i41.ch18
      K.i39.ch10
      i44.ch4
      M.N.i40.ch2
      i38.ch9
      i38.ch33
      i42.ch8
      M.N.i37.ch32
      i42.ch3
      i42.ch0
      i42.ch11
      M.N.i37.ch18
      M.i41.ch20
      M.i41.ch27
      M.N.i43.ch15
      M.i41.ch25
      K.i39.ch31
      i38.ch15
      i38.ch11
      K.i39.ch6
      M.i41.ch17
      M.N.i37.ch24
      K.i39.ch24
      i38.ch31
      i38.ch13
      M.N.i43.ch0
      i38.ch10
      K.i39.ch25
      M.N.i37.ch5
      M.N.i40.ch8
      i44.ch1
      K.i39.ch17
      i38.ch20
      M.BBi45.ch5
      M.N.i43.ch21
      M.BBi45.ch6
      i42.ch16
      M.N.i37.ch9
      i44.ch2
      M.i41.ch11
      i38.ch17
      M.i41.ch8
      K.i39.ch18
      K.i39.ch5
      K.i39.ch21
      M.N.i43.ch1
      i38.ch18
      i38.ch26
      M.BBi45.ch2
      M.N.i37.ch2
      i38.ch19
      M.N.i37.ch19
      K.i39.ch9
      i38.ch23
      M.N.i37.ch22
      i42.ch9
      M.N.i37.ch27
      i38.ch5
      M.BBi45.ch0
      M.N.i40.ch4
      M.N.i43.ch32
      M.N.i40.ch3
      K.i39.ch15
      i42.ch10
      M.i41.ch5
      M.i41.ch24
      M.i41.ch13
      i38.ch2
      K.i39.ch16
      i38.ch21
      M.N.i43.ch7
      M.i41.ch12
      M.i41.ch33
      M.BBi45.ch1
      M.i41.ch14
      i38.ch16
      K.i39.ch29
      M.N.i43.ch28
      M.N.i43.ch26
      i38.ch0
      i38.ch29
      i38.ch3
      M.N.i37.ch17
      M.N.i43.ch20
      i38.ch30
      K.i39.ch0
      M.i41.ch1
      K.i39.ch4
      K.i39.ch32
      i42.ch1
      M.N.i37.ch28
      M.i41.ch26
      i44.ch8
      K.i39.ch30
      i38.ch27
      M.N.i43.ch9
      M.N.i37.ch33
      M.N.i37.ch1
      M.i41.ch31
      i38.ch4
      i42.ch12
      M.i41.ch0
      M.i41.ch21
      K.i39.ch3
      K.i39.ch1
      M.N.i43.ch5
      M.i41.ch16
      K.i39.ch28
      M.N.i37.ch6
      i42.ch13
      M.N.i43.ch14
      K.i39.ch33
      M.N.i37.ch16
      M.i41.ch28
      M.i41.ch2
    }
  } omit {
    M.N.i43.ch23
    M.N.i43.ch22
    K.i39.ch8
    M.N.i37.ch31
    K.i39.ch26
    K.i39.ch2
    M.i41.ch30
    K.i39.ch13
    M.N.i43.ch16
    M.N.i37.ch3
    i38.ch32
    M.N.i43.ch17
  }
  telemetry packets PS2 {
    packet Pk0 group 2 {
      K.i39.ch8
      M.N.i43.ch20
      i38.ch2
      i44.ch4
      M.i41.ch30
      M.N.i37.ch30
      M.N.i43.ch14
      i38.ch6
      M.i41.ch17
      M.N.i37.ch18
      i44.ch1
      M.i41.ch14
      M.N.i43.ch9
      M.N.i37.ch23
      K.i39.ch19
      M.N.i43.ch17
      i38.ch29
      M.BBi45.ch2
      M.N.i43.ch33
      M.N.i43.ch26
      K.i39.ch23
      K.i39.ch0
      M.N.i43.ch24
      M.i41.ch19
      i42.ch3
      i38.ch15
      M.N.i37.ch14
      M.N.i37.ch17
      M.N.i40.ch2
      M.N.i43.ch10
      K.i39.ch2
      i38.ch33
      M.i41.ch27
      M.N.i37.ch8
      i42.ch4
      M.i41.ch33
      M.N.i37.ch20
      M.i41.ch10
      i42.ch11
      M.N.i37.ch2
      K.i39.ch24
      M.N.i37.ch18
    }
    packet Pk1 group 0 {
      M.N.i43.ch2
      i44.ch6
      K.i39.ch4
      M.N.i37.ch24
      M.N.i40.ch6
      i42.ch13
      M.N.i43.ch7
      M.i41.ch29
      M.i41.ch23
      i38.ch26
      M.N.i37.ch31
      K.i39.ch26
      M.i41.ch24
      M.i41.ch5
      M.N.i43.ch31
      M.N.i37.ch29
      M.N.i43.ch0
      M.N.i43.ch32
      K.i39.ch5
      i38.ch24
      i38.ch3
      M.N.i40.ch8
      M.N.i43.ch25
      i38.ch7
      i38.ch16
      M.N.i43.ch22
      M.i41.ch31
      i38.ch28
      i38.ch25
      M.N.i37.ch13
      i44.ch2
      M.N.i43.ch16
      i38.ch22
      M.i41.ch25
      M.i41.ch20
      M.N.i43.ch1
      M.N.i40.ch5
      i42.ch7
      i42.ch0
      K.i39.ch27
      M.N.i43.ch12
    }
    packet Pk2 id 4 group 2 {
      M.N.i37.ch25
      i38.ch12
      K.i39.ch32
      i44.ch8
      i38.ch27
      M.N.i37.ch5
      M.i41.ch18
      K.i39.ch29
      M.N.i40.ch1
      i38.ch9
      M.N.i37.ch21
      i38.ch19
      M.N.i40.ch7
      i38.ch5
      M.i41.ch7
      M.N.i43.ch4
      M.N.i43.ch18
      M.N.i43.ch3
      i42.ch15
      M.i41.ch1
      M.N.i37.ch15
      K.i39.ch1
      i38.ch18
      M.N.i37.ch12
      i42.ch8
      M.i41.ch11
      M.N.i37.ch10
      i38.ch11
      i38.ch17
      M.N.i37.ch3
      K.i39.ch25
      M.i41.ch8
      M.N.i37.ch16
      M.i41.ch22
      M.N.i37.ch4
      M.N.i37.ch11
      i38.ch32
      K.i39.ch33
      M.N.i37.ch32
      M.N.i43.ch23
      K.i39.ch30
    }
    packet Pk3 id 6 group 1 {
      i42.ch6
      i38.ch13
      K.i39.ch3
      K.i39.ch14
      i38.ch4
      M.N.i37.ch6
      M.i41.ch26
      M.BBi45.ch5
      M.N.i37.ch1
      M.N.i37.ch27
      M.i41.ch2
      M.i41.ch15
      i44.ch3
      M.N.i40.ch4
      K.i39.ch16
      i38.ch14
      M.N.i43.ch6
      K.i39.ch18
      M.N.i40.ch0
      M.N.i43.ch5
      M.N.i37.ch33
      i42.ch10
      M.N.i43.ch11
      M.N.i43.ch28
      i38.ch20
      K.i39.ch9
      M.N.i43.ch29
      M.N.i40.ch3
      M.N.i37.ch26
      M.i41.ch9
      M.N.i37.ch19
      M.N.i37.ch28
      M.N.i43.ch21
      i44.ch0
      i42.ch14
      M.BBi45.ch0
      M.i41.ch3
      M.N.i43.ch19
      M.i41.ch21
      M.i41.ch4
    }
    packet Pk4 group 0 {
      K.i39.ch10
      M.i41.ch13
      M.i41.ch6
      i38.ch31
      K.i39.ch7
      M.i41.ch32
      K.i39.ch12
      i38.ch8
      K.i39.ch28
      i38.ch30
      K.i39.ch20
      i42.ch1
      M.i41.ch28
      M.BBi45.ch6
      M.N.i37.ch0
      i38.ch0
      M.BBi45.ch4
      M.i41.ch12
      M.N.i37.ch9
      K.i39.ch21
      M.N.i37.ch22
      i42.ch5
      i44.ch5
      M.N.i43.ch27
      K.i39.ch11
      M.N.i43.ch30
      M.BBi45.ch1
      i42.ch2
      K.i39.ch17
      M.N.i43.ch15
      M.N.i43.ch8
      K.i39.ch22
      i38.ch23
      M.N.i37.ch7
      i38.ch1
      M.BBi45.ch3
      i42.ch9
      K.i39.ch13
      K.i39.ch31
      i42.ch16
    }
  } omit {
    M.i41.ch0
    K.i39.ch6
    i38.ch21
    M.i41.ch16
    K.i39.ch15
    M.N.i43.ch13
    i44.ch7
    i38.ch10
    i42.ch12
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 3 {
      i38.ch29
      M.N.i43.ch28
      i42.ch5
      M.i41.ch12
      i38.ch10
      K.i39.ch29
      i44.ch1
      i44.ch6
    }
    packet Pk1 group 3 {
      K.i39.ch20
      i38.ch1
      M.N.i37.ch23
      M.N.i37.ch29
      M.N.i43.ch23
      M.N.i37.ch4
      M.N.i37.ch33
      i42.ch16
    }
    packet Pk2 id 4 group 2 {
      M.i41.ch23
      i42.ch0
      K.i39.ch23
      M.N.i37.ch30
      i38.ch0
      i38.ch22
      M.N.i43.ch24
      i38.ch31
    }
    packet Pk3 group 1 {
      M.i41.ch27
      K.i39.ch17
      M.i41.ch28
      M.N.i43.ch29
      M.N.i43.ch1
      M.i41.ch0
      M.i41.ch10
      M.N.i43.ch17
    }
    packet Pk4 group 0 {
      i38.ch2
      M.BBi45.ch6
      M.i41.ch3
      i38.ch3
      i44.ch8
      M.N.i43.ch13
      i38.ch24
      i38.ch2
    }
    packet Pk5 id 10 group 2 {
      i42.ch1
      M.i41.ch16
      M.i41.ch6
      i38.ch27
      M.N.i37.ch20
      i38.ch12
      K.i39.ch6
    }
    packet Pk6 group 0 {
      M.N.i43.ch0
      M.N.i43.ch11
      M.N.i37.ch16
      M.N.i40.ch3
      M.BBi45.ch4
      M.N.i43.ch3
      i42.ch10
      M.N.i37.ch16
    }
    packet Pk7 id 14 group 3 {
      M.N.i43.ch4
      M.N.i40.ch2
      M.N.i43.ch10
      i38.ch21
      M.i41.ch13
      M.N.i37.ch31
      M.N.i37.ch13
    }
    packet Pk8 group 1 {
      i42.ch14
      i38.ch5
      M.N.i43.ch9
      M.N.i37.ch14
      i38.ch9
      i38.ch25
      i38.ch23
    }
    packet Pk9 id 18 group 1 {
      i44.ch7
      M.N.i43.ch20
      K.i39.ch33
      K.i39.ch10
      M.N.i37.ch6
      M.N.i43.ch22
      M.N.i40.ch0
    }
    packet Pk10 id 20 group 0 {
      M.N.i37.ch21
      M.N.i37.ch0
      M.N.i37.ch19
      M.N.i40.ch6
      i42.ch15
      M.BBi45.ch5
      M.N.i43.ch14
      M.N.i37.ch0
    }
    packet Pk11 id 22 group 2 {
      M.i41.ch17
      K.i39.ch25
      M.i41.ch22
      M.N.i37.ch9
      K.i39.ch15
      M.i41.ch33
      K.i39.ch7
    }
    packet Pk12 group 2 {
      M.i41.ch9
      i38.ch6
      K.i39.ch11
      i44.ch2
      M.i41.ch29
      M.i41.ch14
      M.N.i40.ch7
    }
    packet Pk13 id 26 group 2 {
      i38.ch4
      i44.ch0
      M.N.i43.ch33
      M.N.i37.ch18
      K.i39.ch1
      M.N.i43.ch19
      K.i39.ch26
    }
    packet Pk14 group 1 {
      i38.ch16
      M.BBi45.ch1
      K.i39.ch8
      M.i41.ch4
      M.BBi45.ch2
      i42.ch4
      K.i39.ch0
    }
    packet Pk15 group 0 {
      M.N.i43.ch16
      M.N.i37.ch28
      i38.ch15
      K.i39.ch9
      K.i39.ch5
      M.i41.ch15
      M.i41.ch7
    }
    packet Pk16 id 32 group 2 {
      M.N.i43.ch31
      i38.ch28
      i38.ch17
      M.N.i43.ch6
      M.N.i37.ch1
      K.i39.ch21
      i42.ch13
    }
  } omit {
    i38.ch26
    i38.ch13
    M.i41.ch32
    i42.ch9
    i38.ch7
    M.N.i37.ch10
    M.N.i43.ch18
    M.N.i40.ch5
    K.i39.ch3
    i38.ch32
    i38.ch19
    K.i39.ch22
    M.i41.ch5
    K.i39.ch18
    M.N.i37.ch5
    M.N.i37.ch25
    i44.ch3
    K.i39.ch2
    K.i39.ch27
    M.N.i43.ch30
    i42.ch11
    K.i39.ch31
    M.N.i37.ch17
    i44.ch5
    M.N.i40.ch1
    i42.ch6
    M.N.i37.ch7
    K.i39.ch32
    M.N.i43.ch25
    M.N.i37.ch22
    M.i41.ch18
    M.N.i43.ch27
    M.N.i43.ch8
    i38.ch20
    M.N.i43.ch7
    M.N.i37.ch2
    M.N.i37.ch11
    i38.ch8
    K.i39.ch16
    K.i39.ch30
    M.N.i37.ch3
    M.i41.ch20
    M.i41.ch26
    M.N.i43.ch5
    M.BBi45.ch0
    M.N.i43.ch12
    i42.ch3
    K.i39.ch24
    M.i41.ch11
    M.N.i37.ch24
    i38.ch18
    M.i41.ch19
    M.i41.ch8
    i44.ch4
    M.N.i37.ch26
    i38.ch14
    M.i41.ch21
    M.N.i37.ch12
    M.i41.ch30
    K.i39.ch12
    M.N.i43.ch2
    i38.ch30
    K.i39.ch13
    M.N.i37.ch15
    M.N.i43.ch32
    M.N.i43.ch26
    i42.ch12
    M.N.i43.ch15
    K.i39.ch4
    K.i39.ch19
    M.N.i43.ch21
    M.N.i37.ch8
    i42.ch8
    M.N.i37.ch32
    i42.ch7
    M.i41.ch1
    M.BBi45.ch3
    M.N.i40.ch4
    K.i39.ch14
    i38.ch33
    i38.ch11
    i42.ch2
    M.i41.ch31
    M.i41.ch25
    K.i39.ch28
    M.i41.ch2
    M.N.i37.ch27
    M.i41.ch24
    M.N.i40.ch8
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 3 {
      M.i41.ch28
      i44.ch3
      M.N.i37.ch2
      M.N.i37.ch4
      M.i41.ch14
      M.i41.ch17
      K.i39.ch28
      M.i41.ch19
      M.N.i43.ch2
      i44.ch2
      M.N.i43.ch19
      M.N.i43.ch5
    }
    packet Pk1 id 2 group 1 {
      M.i41.ch22
      i38.ch18
      i38.ch22
      i38.ch27
      M.BBi45.ch6
      M.N.i43.ch16
      M.BBi45.ch1
      M.N.i37.ch19
      i38.ch24
      i42.ch0
      M.N.i37.ch10
      i42.ch3
    }
    packet Pk2 id 4 group 0 {
      i42.ch6
      K.i39.ch26
      M.N.i37.ch9
      M.N.i40.ch2
      K.i39.ch22
      i38.ch7
      M.i41.ch16
      K.i39.ch10
      K.i39.ch6
      i38.ch28
      M.BBi45.ch0
      i44.ch6
    }
    packet Pk3 group 0 {
      K.i39.ch12
      M.i41.ch31
      M.N.i37.ch7
      M.N.i43.ch25
      M.N.i37.ch5
      M.N.i43.ch0
      i38.ch13
      M.N.i37.ch32
      i42.ch2
      M.N.i43.ch9
      K.i39.ch23
    }
    packet Pk4 id 8 group 2 {
      i38.ch33
      i38.ch30
      M.i41.ch13
      K.i39.ch15
      M.i41.ch12
      i42.ch11
      M.N.i43.ch28
      M.i41.ch9
      M.i41.ch4
      i38.ch29
      M.i41.ch25
      M.i41.ch4
    }
    packet Pk5 group 0 {
      i38.ch5
      M.i41.ch10
      i38.ch26
      M.i41.ch20
      M.N.i43.ch14
      M.N.i43.ch33
      M.N.i37.ch27
      i38.ch21
      i44.ch1
      M.N.i43.ch11
      i38.ch17
    }
  } omit {
    i42.ch8
    M.i41.ch2
    K.i39.ch31
    i44.ch4
    M.N.i43.ch15
    M.N.i40.ch7
    i38.ch25
    i38.ch11
    M.N.i37.ch22
    i44.ch7
    M.N.i37.ch24
    M.i41.ch26
    M.i41.ch27
    M.N.i43.ch8
    M.i41.ch18
    M.i41.ch5
    M.N.i37.ch31
    M.i41.ch8
    M.N.i43.ch27
    M.N.i37.ch8
    K.i39.ch8
    M.BBi45.ch4
    K.i39.ch30
    K.i39.ch7
    i44.ch5
    i42.ch7
    M.N.i43.ch26
    M.N.i40.ch8
    M.N.i40.ch3
    i44.ch0
    i38.ch32
    M.N.i43.ch13
    M.N.i40.ch5
    M.BBi45.ch3
    K.i39.ch27
    M.BBi45.ch2
    M.BBi45.ch5
    i38.ch12
    i38.ch15
    M.N.i37.ch15
    M.i41.ch29
    M.N.i37.ch1
    M.N.i37.ch29
    M.N.i43.ch4
    i42.ch1
    M.N.i43.ch30
    i38.ch8
    i38.ch1
    M.N.i37.ch25
    i38.ch31
    M.i41.ch1
    M.N.i37.ch11
    M.N.i43.ch17
    K.i39.ch18
    i42.ch16
    K.i39.ch4
    M.i41.ch7
    K.i39.ch32
    M.N.i40.ch4
    K.i39.ch21
    M.N.i43.ch12
    i44.ch8
    M.N.i37.ch17
    K.i39.ch2
    i38.ch14
    M.i41.ch15
    M.N.i37.ch14
    M.N.i40.ch0
    K.i39.ch25
    K.i39.ch13
    K.i39.ch3
    M.i41.ch21
    K.i39.ch5
    M.N.i43.ch1
    i38.ch2
    M.i41.ch24
    M.N.i37.ch20
    K.i39.ch0
    i42.ch9
    M.N.i43.ch29
    M.N.i37.ch3
    i42.ch10
    i38.ch6
    M.N.i37.ch28
    M.i41.ch0
    i38.ch10
    K.i39.ch17
    i38.ch20
    K.i39.ch11
    M.i41.ch33
    M.i41.ch30
    M.N.i43.ch18
    i42.ch15
    M.N.i37.ch18
    M.N.i37.ch12
    M.N.i43.ch24
    K.i39.ch20
    i38.ch23
    i38.ch3
    i42.ch12
    M.N.i43.ch22
    K.i39.ch9
    M.N.i37.ch16
    i42.ch13
    M.i41.ch23
    M.N.i37.ch0
    M.N.i43.ch23
    i38.ch19
    K.i39.ch1
    K.i39.ch33
    K.i39.ch19
    M.i41.ch32
    M.N.i37.ch13
    i38.ch4
    M.N.i37.ch30
    M.N.i43.ch3
    K.i39.ch24
    M.i41.ch6
    M.N.i43.ch31
    M.N.i40.ch6
    M.N.i43.ch6
    i42.ch5
    M.N.i37.ch6
    i38.ch16
    M.i41.ch11
    K.i39.ch16
    i42.ch14
    M.N.i43.ch20
    i38.ch9
    M.N.i40.ch1
    K.i39.ch29
    i42.ch4
    M.N.i43.ch10
    M.N.i43.ch32
    i38.ch0
    M.N.i43.ch7
    M.i41.ch3
    M.N.i37.ch26
    K.i39.ch14
    M.N.i37.ch33
    M.N.i43.ch21
    M.N.i37.ch21
    M.N.i37.ch23
  }
}
module M {
deployment topology Top51 {
  instance M.N.i37
  instance M.N.i43
  instance M.BBi45
  instance M.N.i40
  instance K.i39
  instance i38
  instance i42
  instance i44
  instance M.i41
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  param connections instance Fx.prmDb { M.N.i43, M.N.i37, K.i39, M.i41, M.BBi45, i44, i38, i42, M.N.i40 }
  command connections instance Fx.cmdDisp { M.N.i43, K.i39, M.i41, i44, i38, M.N.i40, i42 }
  telemetry connections instance Fx.tlmDb
  time connections instance Fx.timeSrc
  event connections instance Fx.evLog { M.BBi45, M.N.i40, i38, M.i41, K.i39, M.N.i43, M.N.i37, i42, i44 }
  connections G0 {
    M.i41.po10[0] -> i42.pi1[0]
    i44.po13 -> i44.pi0
    M.N.i43.po11[0] -> i38.pi2
    M.N.i40.po1 -> M.N.i40.pi6
    i44.po14[0] -> i42.pi1
    M.N.i40.po13[0] -> M.N.i43.pi3[0]
    K.i39.po1[0] -> M.i41.pi5
    i44.po11[0] -> M.i41.pi8[0]
    i42.po5 -> M.N.i37.pi4
    M.i41.po11 -> M.N.i37.pi4[0]
    M.N.i40.po11 -> i38.pi0[1]
    M.N.i37.po10 -> M.N.i37.pi6
  }
  connections G1 {
    M.i41.po0 -> i42.pi4
    i42.po10 -> i42.pi1
    M.N.i43.po10 -> M.i41.pi3
    M.N.i40.po1[1] -> i44.pi6[1]
    i38.po6 -> M.N.i37.pi7[1]
    i44.po16 -> i44.pi6[1]
    M.N.i40.po11[1] -> M.i41.pi2
    i38.po8 -> i42.pi11
    i44.po11 -> M.N.i37.pi2
    K.i39.po4 -> i42.pi8
    M.N.i37.po11[0] -> M.N.i37.pi4
    M.N.i43.po0[0] -> i44.pi6[0]
    M.N.i43.po11[1] -> K.i39.pi2
    M.N.i40.po11[2] -> M.i41.pi4[0]
    i44.po7 -> M.N.i43.pi1
    i44.po13 -> M.i41.pi3[0]
    M.N.i40.po16[0] -> i42.pi4
    i42.po10 -> M.N.i43.pi3
    K.i39.po1 -> M.i41.pi5[2]
    M.N.i43.po11 -> M.N.i37.pi2
    i44.po11[2] -> i38.pi2
    i38.po7 -> M.N.i43.pi1[0]
    M.N.i43.po11 -> M.i41.pi4[0]
    M.N.i37.po11[1] -> M.N.i43.pi2
    M.N.i43.po10 -> M.N.i40.pi5[0]
    M.N.i43.po11[4] -> M.i41.pi8[0]
  }
  connections G2 {
    M.N.i37.po10 -> M.N.i40.pi8[0]
    M.i41.po11 -> M.N.i37.pi8
    M.i41.po10 -> i44.pi5
    i44.po2[0] -> M.N.i37.pi1
  }
  connections G3 {
    K.i39.po1 -> M.BBi45.pi0
    M.N.i40.po7[0] -> M.N.i43.pi1[1]
    i38.po1 -> M.BBi45.pi0[4]
    M.N.i40.po7[1] -> i42.pi8[1]
    i38.po4[0] -> M.N.i43.pi5
    i38.po1[1] -> K.i39.pi3
    M.N.i40.po1[2] -> M.N.i40.pi6
    i42.po10 -> M.N.i43.pi6[0]
  }
  connections G4 {
    i42.po0[0] -> M.i41.pi5[0]
    i42.po2 -> M.N.i43.pi2[0]
    i44.po15 -> M.i41.pi9[0]
    M.i41.po11[2] -> M.N.i43.pi8
  }
  connections G5 {
    M.i41.po11 -> M.i41.pi4[0]
    M.N.i43.po11 -> M.N.i37.pi2
    M.N.i40.po10 -> i44.pi8[3]
    M.N.i40.po13 -> i42.pi1
    M.i41.po11[4] -> M.N.i37.pi2
    i44.po9 -> M.N.i43.pi8[0]
    M.N.i37.po0 -> M.i41.pi7
    K.i39.po5 -> i44.pi6
  }
}
}
