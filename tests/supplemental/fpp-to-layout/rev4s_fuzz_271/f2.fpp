module K {
instance i44: M.C33 base id 0x80000
}
module M {
instance i49: M.C33 base id 0xD0000
}
module M {
instance i68: M.C36 base id 0x200000 queue size 10
}
module M {
module N {
dictionary struct S11 { f4: F32, f5: K.S6, f3: U8, f1: I32, f2: F64, f0: U16 }
}
}
module M {
dictionary array A15 = [4] F32
}
module M {
passive component C34 {
  event port eventOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  command reg port cmdRegOut
  command recv port cmdIn
  param get port prmGetOut
  product send port productSendOut
  telemetry port tlmOut
  product request port productRequestOut
  text event port textEventOut
  time get port timeGetOut
  product get port productGetOut
  param set port prmSetOut
  output port po0: [3] M.N.P24
  output port po1: M.N.P24
  output port po2: [6] M.N.P24
  guarded input port pi3: [3] M.N.P24
  guarded input port pi4: [2] M.N.P24
  sync input port pi5: M.N.P24
  guarded input port pi6: M.N.P24
  guarded input port pi7: [6] M.N.P24
  sync input port pi8: [6] M.N.P24
  guarded input port pi9: [1] M.N.P24
  output port po10: [2] M.N.P24
  output port po11: M.N.P24
  sync input port pi12: [2] M.N.P24
  sync input port pi13: [1] M.N.P24
  output port po14: [3] M.N.P24
  output port po15: M.N.P24
  output port po16: [6] M.N.P24
  import M.If30
  telemetry ch0: I16 id 0x0 update on change
  telemetry ch1: U16 id 0x3
  telemetry ch2: F64 update on change
  telemetry ch3: I8
  telemetry ch4: I32 id 0xC
  telemetry ch5: U64
  telemetry ch6: I32 id 0x12
  telemetry ch7: F64 update on change
  telemetry ch8: F32 id 0x18 update on change
  telemetry ch9: U8
  telemetry ch10: I32
  telemetry ch11: U32 id 0x21
  telemetry ch12: U16 id 0x24 update on change
  telemetry ch13: U64 id 0x27
  telemetry ch14: M.E1 id 0x2A update on change
  telemetry ch15: U64 update on change
  telemetry ch16: K.A18
  event ev0(a0: string, a1: K.T10) severity warning low format "e {} {}"
  event ev1() severity warning low format "e"
  event ev2(a0: M.A15) severity diagnostic format "e {}"
  event ev3(a0: I16) severity activity high id 0x9 format "e {}"
  event ev4() severity warning low id 0xC format "e"
  event ev5(a0: M.N.S16) severity warning low format "e {}"
  event ev6(a0: string, a1: bool) severity warning low id 0x12 format "e {} {}"
  event ev7() severity warning low format "e"
  event ev8(a0: K.A18) severity warning low id 0x18 format "e {}"
  event ev9() severity warning low format "e"
  event ev10(a0: bool) severity diagnostic id 0x1E format "e {}"
  event ev11(a0: U32, a1: F32) severity diagnostic id 0x21 format "e {} {}"
  event ev12(a0: U8) severity warning low id 0x24 format "e {}"
  event ev13() severity diagnostic id 0x27 format "e"
  event ev14() severity activity high id 0x2A format "e"
  event ev15(a0: bool) severity diagnostic format "e {}"
  event ev16(a0: M.T22, a1: string size 14) severity warning low format "e {} {}"
  guarded command cmd0() opcode 0x1
  guarded command cmd1()
  guarded command cmd2()
  sync command cmd3(a0: I16, a1: M.S14) opcode 0xA
  sync command cmd4(a0: F64, a1: F64)
  guarded command cmd5(a0: K.A18)
  guarded command cmd6(a0: M.S7, a1: M.N.S16) opcode 0x13
  sync command cmd7(a0: string size 9)
  sync command cmd8(a0: F32, a1: M.A5)
  sync command cmd9(a0: M.A8, a1: M.N.S16) opcode 0x1C
  sync command cmd10(a0: U8, a1: K.S6)
  sync command cmd11(a0: U8)
  guarded command cmd12(a0: U16)
  sync command cmd13(a0: M.N.S16, a1: I16)
  guarded command cmd14(a0: M.N.T19) opcode 0x2B
  guarded command cmd15(a0: M.T3) opcode 0x2E
  sync command cmd16(a0: bool, a1: M.A5) opcode 0x31
  guarded command cmd17(a0: I32)
  sync command cmd18() opcode 0x37
  sync command cmd19(a0: F64)
  guarded command cmd20(a0: M.A9, a1: F32)
  guarded command cmd21(a0: U8)
  guarded command cmd22(a0: F64)
  sync command cmd23()
  sync command cmd24(a0: M.N.T19)
  sync command cmd25()
  guarded command cmd26(a0: M.E13)
  sync command cmd27()
  sync command cmd28(a0: M.T22) opcode 0x55
  sync command cmd29(a0: M.A8, a1: I8) opcode 0x58
  sync command cmd30(a0: I64) opcode 0x5B
  guarded command cmd31() opcode 0x5E
  sync command cmd32() opcode 0x61
  guarded command cmd33(a0: M.A8, a1: K.S6)
  product record rec0: U16 id 0x0
  product record rec1: M.N.T19 id 0x3
  product record rec2: M.E13 id 0x6
  product record rec3: I8 id 0x9
  product record rec4: U32 array
  product record rec5: M.A5
  product record rec6: S4
  product record rec7: K.T10
  product record rec8: U8 id 0x18
  product record rec9: K.T10 id 0x1B
  product record rec10: M.A15 array id 0x1E
  product record rec11: M.A15
  product record rec12: I16 id 0x24
  product record rec13: M.A8 id 0x27
  product record rec14: S4
  product record rec15: I8
  product record rec16: F32
  product record rec17: M.A9
  product record rec18: F64 array
  product record rec19: bool array id 0x39
  product record rec20: I8 id 0x3C
  product record rec21: K.S6 array id 0x3F
  product record rec22: M.A15 array
  product record rec23: bool array id 0x45
  product record rec24: F32 array
  product record rec25: I16
  product record rec26: bool array
  product record rec27: U64
  product record rec28: M.A15
  product record rec29: M.N.S16 array
  product record rec30: M.E1 id 0x5A
  product record rec31: F64 id 0x5D
  product record rec32: M.N.S11
  product record rec33: S4 id 0x63
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
}
}
module K {
deployment topology Top72 {
  instance M.N.i62
  instance K.i37
  instance M.i67
  instance M.i39
  instance M.i38
  instance M.i64
  instance M.N.i53
  instance i65
  instance i70
  connections G0 {
    i65.x0o2[0] -> M.N.i62.pi3
    M.i67.po0 -> M.i39.x1i3
    i65.x1o2 -> M.N.i62.pi4
    M.i67.po14[0] -> M.i67.pi12
    M.i39.x0o3[0] -> M.N.i62.pi4[0]
    M.N.i62.x0o2[0] -> M.i67.pi13[0]
    i65.x1o2[1] -> M.i38.pi12
    i65.x1o4 -> M.i67.pi4[1]
    M.N.i62.po13[0] -> i65.x1i3
    M.i39.x1o2 -> M.i67.pi6
    M.i67.x0o2[0] -> M.i67.pi13[0]
    M.i38.x0o1[0] -> M.N.i62.pi3
    M.N.i62.x1o1[0] -> M.i39.x1i3[0]
    i65.po0 -> M.i67.pi7
    M.N.i62.po8[0] -> M.N.i62.pi14
    M.N.i62.po9 -> M.N.i62.x1i0[1]
    M.N.i62.po16[0] -> M.i67.pi5[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i38.ch14
      M.N.i62.ch15
      M.i38.ch10
      M.N.i62.ch11
      M.i38.ch6
      M.i38.ch9
      M.i67.ch2
      i70.ch0
      M.i67.ch7
      i65.ch4
      M.i67.ch2
    }
    packet Pk1 id 2 group 0 {
      M.i39.ch10
      i65.ch5
      M.i38.ch0
      i65.ch11
      M.i39.ch12
      M.i38.ch1
      M.i64.ch2
      M.N.i62.ch0
      K.i37.ch2
      M.i39.ch13
      M.i38.ch1
    }
    packet Pk2 id 4 group 3 {
      M.i67.ch1
      M.i67.ch10
      i65.ch8
      M.N.i62.ch14
      i65.ch6
      M.N.i62.ch8
      M.i38.ch11
      i70.ch1
      M.N.i62.ch6
      M.i38.ch2
    }
    packet Pk3 id 6 group 0 {
      M.N.i53.ch2
      M.N.i62.ch13
      K.i37.ch4
      M.i67.ch12
      M.i38.ch13
      M.i38.ch12
      M.N.i62.ch4
      M.i64.ch0
      i65.ch1
      K.i37.ch1
    }
    packet Pk4 id 8 group 2 {
      M.i38.ch3
      M.i39.ch1
      M.i38.ch15
      M.i39.ch8
      M.i38.ch16
      M.i38.ch4
      i65.ch16
      M.i64.ch1
      M.i39.ch11
      M.i67.ch15
    }
    packet Pk5 group 2 {
      M.N.i62.ch9
      i65.ch3
      M.i67.ch16
      M.i64.ch3
      M.N.i62.ch3
      M.i39.ch5
      M.i67.ch4
      i70.ch3
      M.i39.ch6
      i65.ch15
    }
    packet Pk6 group 0 {
      M.N.i53.ch0
      M.N.i62.ch5
      M.i39.ch0
      i65.ch0
      M.i39.ch16
      M.i39.ch3
      i65.ch7
      M.N.i62.ch2
      M.i39.ch14
      M.N.i53.ch4
      M.N.i53.ch0
    }
    packet Pk7 id 14 group 3 {
      M.N.i53.ch3
      K.i37.ch3
      M.i67.ch8
      i70.ch2
      M.i67.ch14
      M.i39.ch2
      M.N.i62.ch12
      M.i39.ch9
      M.i64.ch4
    }
    packet Pk8 group 0 {
      M.N.i62.ch7
      M.N.i62.ch10
      i65.ch12
      M.N.i62.ch16
      i65.ch9
      M.i38.ch5
      i65.ch14
      M.i67.ch5
      M.i38.ch7
    }
  } omit {
    M.i39.ch4
    M.N.i53.ch1
    i65.ch13
    M.i67.ch13
    i70.ch4
    M.i67.ch6
    M.i67.ch3
    K.i37.ch0
    M.i67.ch0
    i65.ch2
    M.N.i62.ch1
    M.i67.ch11
    M.i39.ch15
    i65.ch10
    M.i39.ch7
    M.i38.ch8
    M.i67.ch9
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      M.i38.ch16
      M.N.i53.ch1
      M.N.i62.ch16
      M.i39.ch5
      i70.ch1
      i65.ch11
      M.N.i62.ch5
      M.N.i62.ch13
      i65.ch2
      M.i67.ch10
      M.i38.ch10
      M.i67.ch2
      i65.ch1
      M.i67.ch7
      M.i39.ch2
      M.i67.ch12
    }
    packet Pk1 group 3 {
      i65.ch10
      M.i38.ch14
      M.i67.ch15
      M.i67.ch4
      M.i39.ch6
      i65.ch9
      M.i38.ch1
      M.i64.ch0
      M.N.i62.ch15
      K.i37.ch1
      i65.ch13
      M.i39.ch15
      M.N.i62.ch0
      M.i67.ch14
      K.i37.ch2
      M.i64.ch4
    }
    packet Pk2 group 0 {
      M.i39.ch16
      M.i38.ch7
      M.i38.ch15
      M.i39.ch7
      i65.ch3
      M.i38.ch12
      M.i67.ch13
      i65.ch0
      M.i38.ch3
      M.i39.ch9
      M.N.i53.ch0
      i65.ch15
      M.i67.ch5
      M.i39.ch13
      i65.ch5
      M.N.i62.ch8
    }
    packet Pk3 id 6 group 1 {
      M.i39.ch3
      M.N.i62.ch11
      M.i38.ch9
      M.i38.ch6
      K.i37.ch4
      M.N.i62.ch2
      i70.ch4
      M.N.i53.ch3
      M.N.i62.ch6
      i70.ch2
      M.i67.ch9
      K.i37.ch3
      M.i67.ch3
      M.N.i62.ch9
      i70.ch0
    }
  } omit {
    M.i67.ch1
    M.i38.ch11
    M.i38.ch0
    i65.ch14
    i65.ch6
    M.i39.ch8
    M.N.i62.ch1
    M.i67.ch11
    M.i38.ch4
    M.i39.ch14
    i65.ch8
    M.N.i53.ch4
    M.N.i53.ch2
    M.i39.ch11
    M.i38.ch5
    M.i39.ch4
    M.N.i62.ch14
    M.i39.ch1
    M.N.i62.ch4
    M.i67.ch16
    M.N.i62.ch3
    M.i67.ch8
    i70.ch3
    M.i38.ch13
    M.i39.ch10
    M.N.i62.ch12
    M.i67.ch0
    M.N.i62.ch10
    i65.ch4
    M.N.i62.ch7
    M.i64.ch2
    M.i64.ch3
    M.i67.ch6
    M.i38.ch2
    M.i64.ch1
    i65.ch12
    M.i38.ch8
    i65.ch7
    i65.ch16
    M.i39.ch0
    M.i39.ch12
    K.i37.ch0
  }
}
}
module M {
state machine SM29 {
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
  signal s17
  signal s18
  signal s19
  signal s20
  signal s21
  signal s22
  signal s23
  signal s24
  signal s25
  signal s26
  signal s27
  signal s28
  signal s29
  signal s30
  signal s31
  signal s32
  initial enter S0
  choice C0 { if g0 enter C1 else enter C3 }
  choice C1 { if g1 enter C2 else enter C5 }
  choice C2 { if g1 enter C3 else enter S4 }
  choice C3 { if g0 enter C4 else enter S5 }
  choice C4 { if g1 enter C5 else enter S2 }
  choice C5 { if g1 enter S0 else enter S0 }
  state S0 { on s11 enter S1 }
  state S1 { on s15 enter S2
    on s23 enter S4
    on s2 enter S1 }
  state S2 { on s26 enter S3
    on s8 enter S5
    on s16 enter C5 }
  state S3 { on s25 enter S4
    on s18 enter S5 }
  state S4 { on s20 enter S5
    on s16 enter C4
    on s6 enter S2 }
  state S5 { on s5 enter C0
    on s4 enter S0
    on s10 enter S2
    on s19 enter S0
    on s0 enter C3 }
}
}
instance BBi58: M.C34 base id 0x160000
instance i43: M.N.C32 base id 0x70000 queue size 10 stack size 1024 priority 5
module M {
module N {
instance i62: M.N.C32 base id 0x1A0000 queue size 10 stack size 1024 priority 5
}
}
module M {
module N {
instance i55: M.N.C32 base id 0x130000 queue size 10 stack size 1024 priority 5
}
}
