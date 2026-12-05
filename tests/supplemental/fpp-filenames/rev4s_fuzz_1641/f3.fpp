module M {
module N {
struct BBS1 { f2: F64, f1: F64, f0: F64, f3: F32, f5: F64, f4: [3] U32 }
}
}
module M {
array A6 = [8] I32
}
enum E9 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32 }
module M {
dictionary constant c10 = 7
}
module M {
port P16()
}
module M {
port P17(a0: A14, ref a1: U32, a2: AaT12)
}
port P19(a0: S8, a1: S15)
module M {
state machine SM23 {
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
  initial enter S0
  choice C0 { if g0 enter S0 else enter S8 }
  state S0 { on s4 enter S1
    on s3 enter S16
    on s7 enter S7 }
  state S1 { on s4 enter S2
    on s6 enter C0
    on s2 do { a0, a1 } enter S27
    on s7 enter S2
    on s5 enter C0 }
  state S2 { on s2 do { a1 } enter S3
    on s8 do { a2 } enter S3
    on s0 do { a0 }
    on s4 do { a2 }
    on s7 enter C0 }
  state S3 { on s5 do { a0, a1 } enter S4
    on s2 if g0 enter S17
    on s8 if g0 do { a1 } enter S20 }
  state S4 { on s4 do { a0 } enter S5 }
  state S5 { on s2 enter S6 }
  state S6 { on s2 do { a1 } enter S7
    on s5 if g0 do { a0 } enter S0
    on s3 if g0 enter C0
    on s8 enter C0
    on s4 enter C0
    on s0 do { a1 } }
  state S7 { on s2 enter S8
    on s8 do { a2, a0 } enter S12
    initial enter Sub7
    state Sub7 }
  state S8 { on s1 enter S9 }
  state S9 { on s3 do { a2, a1 } enter S10 }
  state S10 { on s5 enter S11 }
  state S11 { on s4 enter S12 }
  state S12 { on s7 do { a1, a0 } enter S13
    on s3 if g0 enter C0
    on s6 enter C0 }
  state S13 { on s7 do { a2 } enter S14
    on s1 enter S33
    on s8 enter S20
    on s2 if g0 do { a2, a1 } enter S21
    on s6 do { a2 } enter C0
    on s3 do { a0, a1 } enter S27 }
  state S14 { on s0 do { a0, a1 } enter S15
    on s8 do { a1 }
    on s5 do { a1 }
    on s4 if g0 enter C0
    on s7 enter C0
    on s1 if g0 enter S15 }
  state S15 { on s6 enter S16 }
  state S16 { on s7 enter S17
    on s0 do { a0 }
    on s2 do { a1 } enter C0
    on s3 enter S22
    on s5 if g0 enter S13 }
  state S17 { on s4 enter S18
    on s2 if g0 enter C0
    on s1 do { a1 } }
  state S18 { on s8 enter S19
    on s0 enter S29
    on s4 enter C0
    on s3 enter C0 }
  state S19 { on s3 enter S20
    on s1 enter S9 }
  state S20 { on s1 enter S21
    on s6 enter C0
    on s4 enter S6
    on s5 do { a1 }
    on s3 if g0 enter S14 }
  state S21 { on s2 enter S22
    on s8 enter S24
    on s0 do { a1 }
    on s6 enter S29
    on s5 if g0 enter C0
    on s4 do { a1 } }
  state S22 { on s6 enter S23 }
  state S23 { on s5 enter S24
    on s8 do { a0 }
    on s3 do { a2, a0 } enter C0 }
  state S24 { on s8 enter S25 }
  state S25 { on s4 do { a1, a1 } enter S26
    on s2 enter S17
    on s6 do { a1 }
    on s7 do { a1 }
    on s0 enter S20
    on s1 do { a0 } }
  state S26 { on s0 enter S27
    on s2 enter S10
    on s7 do { a1 } }
  state S27 { on s8 do { a2 } enter S28
    on s7 do { a1 } enter S10
    on s3 if g0 enter C0
    on s4 do { a1 }
    on s0 enter C0 }
  state S28 { on s0 enter S29
    on s5 if g0 enter S21
    on s7 do { a0, a1 } enter S13
    on s1 do { a1 }
    on s4 enter C0
    on s3 if g0 do { a2, a1 } enter S30 }
  state S29 { on s2 enter S30
    on s6 if g0 enter C0
    on s5 enter C0
    on s7 if g0 do { a2 } enter S28
    on s1 do { a1 } }
  state S30 { on s2 enter S31
    on s4 enter C0
    on s8 if g0 enter C0
    on s5 enter C0 }
  state S31 { on s6 enter S32
    on s0 enter S9
    on s3 do { a2 } enter C0
    on s5 do { a2, a0 } enter S26
    on s4 enter S13
    on s2 do { a0, a1 } enter S26 }
  state S32 { on s6 enter S33
    on s1 enter S10
    initial enter Sub32
    state Sub32 }
  state S33 { on s3 do { a0 } enter C0
    on s7 do { a1 } enter C0
    on s6 if g0 enter S12
    on s1 enter S30
    on s8 enter C0 }
}
}
active component C25 {
  time get port timeGetOut
  command reg port cmdRegOut
  event port eventOut
  product request port productRequestOut
  command recv port cmdIn
  telemetry port tlmOut
  command resp port cmdResponseOut
  param set port prmSetOut
  product get port productGetOut
  param get port prmGetOut
  product send port productSendOut
  sync product recv port productRecvIn
  text event port textEventOut
  telemetry ch26: S8 update on change
  telemetry ch15: U16 update on change
  telemetry ch16: U64 update on change
  event ev10(a0: I8) severity diagnostic format "e {}"
  state machine instance smi0: K.SM21
  event ev9(a0: S4) severity warning low format "e {}"
  event ev16(a0: M.N.BBS1, a1: bool) severity activity high format "e {} {}"
  telemetry ch31: M.A6
  output port po3: [6] M.P17
  event ev8(a0: M.S13) severity warning low format "e {}"
  internal port ip8(a0: M.A6)
  param prm0: I32 default 1
  telemetry ch28: M.S5 update on change
  telemetry ch7: I8
  internal port ip4(a0: E9, a1: U8)
  product record rec22: S4
  telemetry ch22: K.S3 update on change
  product record rec2: M.N.BBS1
  product record rec1: U16
  guarded command cmd6(a0: F32)
  telemetry ch12: M.S13 update on change
  product record rec9: M.N.BBS1
  output port po2: M.P16
  event ev7(a0: E9, a1: AaT12) severity warning low format "e {} {}"
  event ev11(a0: S4, a1: U8) severity activity high format "e {} {}"
  telemetry ch20: I16
  product record rec31: I64
  internal port ip1()
  product record rec16: M.S5
  product record rec20: E9
  telemetry ch3: I16 update on change
  product record rec7: I8
  output port po8: [6] P19
  product record rec8: M.S11
  guarded command cmd8()
  internal port ip2()
  param prm1: F64 default 1
  async input port pi4: P19
  product record rec29: M.S2 array
  telemetry ch21: I64 update on change
  telemetry ch1: U32
  sync input port pi0: M.P17
  event ev4() severity diagnostic format "e"
  product container cont2
  event ev6(a0: F32, a1: A14) severity warning low format "e {} {}"
  product container cont3
  telemetry ch17: M.N.BBS1
  product record rec6: U8 array
  telemetry ch18: I16
  product record rec30: bool
  telemetry ch19: M.S11
  telemetry ch27: M.A6 update on change
  event ev12(a0: U32) severity activity high format "e {}"
  async command cmd0()
  param prm2: U16 default 1
  state machine instance smi1: M.SM22
  guarded command cmd3(a0: M.N.BBS1, a1: M.N.BBS1)
  product record rec0: AaT12
  product record rec23: M.S11 array
  telemetry ch29: I8 update on change
  sync input port pi6: [2] M.P17
  telemetry ch14: U64 update on change
  product container cont1
  telemetry ch11: string
  guarded input port pi11: [1] M.P16
  product record rec25: A14
  product record rec19: F32
  product record rec27: M.S11
  product container cont0
  product container cont4
  event ev5(a0: U16) severity diagnostic format "e {}"
  event ev3(a0: I32, a1: U8) severity diagnostic format "e {} {}"
  event ev1(a0: M.S2, a1: M.S13) severity activity high format "e {} {}"
  telemetry ch4: M.S13 update on change
  event ev2() severity warning low format "e"
  event ev13(a0: M.A6) severity activity high format "e {}"
  guarded command cmd4(a0: string size 37)
  output port po5: P19
  product record rec26: M.S5 array
  telemetry ch33: I32 update on change
  async command cmd5()
  telemetry ch9: F64 update on change
  internal port ip6()
  product record rec32: U64
  product record rec17: U32
  internal port ip5(a0: U16)
  telemetry ch13: I32 update on change
  product record rec14: S4
  async input port pi7: [6] M.P17
  sync command cmd2()
  sync command cmd7(a0: U16, a1: U16)
  telemetry ch8: F32 update on change
  telemetry ch32: U16 update on change
  telemetry ch5: I32 update on change
  telemetry ch23: I32
  telemetry ch25: S15
  async input port pi1: P19
  product record rec21: M.S5
  internal port ip7(a0: AaT12)
  telemetry ch24: F64 update on change
  telemetry ch0: I16 update on change
  product record rec3: A14
  product record rec5: S8
  event ev15() severity warning low format "e"
  event ev14(a0: A14) severity diagnostic format "e {}"
  product record rec15: U64
  telemetry ch2: M.S13
  internal port ip0(a0: F64, a1: AaT12)
  telemetry ch30: S15
  product record rec18: F32
  telemetry ch10: string
  internal port ip3()
  product record rec11: S8 array
  product record rec4: U64
  product record rec12: M.S11
  product record rec10: bool
  async input port pi10: [1] P19
  product record rec13: M.S5
  product record rec24: U16
  product record rec28: M.S11
  event ev0() severity warning low format "e"
  sync command cmd1()
  sync input port pi9: [1] M.P16
  telemetry ch6: U32
}
module M {
module N {
instance i26: C25 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
module M {
module N {
instance Aai28: C25 base id 0x30000 queue size 10 stack size 1024 priority 5
}
}
instance i29: C25 base id 0x40000 queue size 10 stack size 1024 priority 5
module M {
instance i31: C25 base id 0x60000 queue size 10 stack size 1024 priority 5
}
module M {
deployment topology AaTop38 {
  instance M.i30
  connections G0 {
    M.i30.po2[0] -> M.i30.pi11[0]
    M.i30.po8 -> M.i30.pi4[0]
    M.i30.po5[0] -> M.i30.pi1[0]
    M.i30.po8[1] -> M.i30.pi1
    M.i30.po8[2] -> M.i30.pi4[0]
    M.i30.po3[0] -> M.i30.pi7[2]
    M.i30.po3[1] -> M.i30.pi6[0]
  }
  connections G1 {
    M.i30.po8[3] -> M.i30.pi1
    M.i30.po3[2] -> M.i30.pi7
    M.i30.po3 -> M.i30.pi6[0]
    M.i30.po8 -> M.i30.pi4
    M.i30.po3[4] -> M.i30.pi6[0]
    M.i30.po3 -> M.i30.pi0
  }
  connections G2 {
    M.i30.po8[5] -> M.i30.pi1[0]
  }
  connections G3 {

  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.i30.ch29
      M.i30.ch5
      M.i30.ch15
      M.i30.ch18
    }
  } omit {
    M.i30.ch7
    M.i30.ch4
    M.i30.ch8
    M.i30.ch32
    M.i30.ch17
    M.i30.ch6
    M.i30.ch16
    M.i30.ch2
    M.i30.ch13
    M.i30.ch24
    M.i30.ch12
    M.i30.ch21
    M.i30.ch33
    M.i30.ch3
    M.i30.ch14
    M.i30.ch25
    M.i30.ch9
    M.i30.ch11
    M.i30.ch22
    M.i30.ch30
    M.i30.ch26
    M.i30.ch23
    M.i30.ch31
    M.i30.ch20
    M.i30.ch1
    M.i30.ch10
    M.i30.ch27
    M.i30.ch28
    M.i30.ch0
    M.i30.ch19
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      M.i30.ch14
      M.i30.ch4
    }
    packet Pk1 group 3 {
      M.i30.ch32
      M.i30.ch33
    }
    packet Pk2 group 2 {
      M.i30.ch20
      M.i30.ch22
      M.i30.ch22
    }
    packet Pk3 id 6 group 3 {
      M.i30.ch2
      M.i30.ch0
    }
    packet Pk4 id 8 group 1 {
      M.i30.ch6
      M.i30.ch15
    }
    packet Pk5 id 10 group 2 {
      M.i30.ch28
      M.i30.ch13
    }
    packet Pk6 group 0 {
      M.i30.ch23
      M.i30.ch7
    }
    packet Pk7 id 14 group 1 {
      M.i30.ch31
      M.i30.ch17
    }
    packet Pk8 id 16 group 0 {
      M.i30.ch11
      M.i30.ch27
    }
    packet Pk9 id 18 group 0 {
      M.i30.ch1
      M.i30.ch3
    }
    packet Pk10 id 20 group 2 {
      M.i30.ch30
    }
    packet Pk11 group 1 {
      M.i30.ch26
    }
  } omit {
    M.i30.ch19
    M.i30.ch21
    M.i30.ch10
    M.i30.ch25
    M.i30.ch18
    M.i30.ch12
    M.i30.ch9
    M.i30.ch8
    M.i30.ch29
    M.i30.ch5
    M.i30.ch16
    M.i30.ch24
  }
  telemetry packets PS2 {
    packet Pk0 group 1 {
      M.i30.ch6
      M.i30.ch2
      M.i30.ch25
      M.i30.ch13
      M.i30.ch26
      M.i30.ch18
      M.i30.ch29
    }
    packet Pk1 id 2 group 1 {
      M.i30.ch32
      M.i30.ch10
      M.i30.ch8
      M.i30.ch0
      M.i30.ch23
      M.i30.ch12
      M.i30.ch30
    }
    packet Pk2 id 4 group 1 {
      M.i30.ch7
      M.i30.ch5
      M.i30.ch11
      M.i30.ch24
      M.i30.ch19
      M.i30.ch22
    }
    packet Pk3 group 0 {
      M.i30.ch27
      M.i30.ch15
      M.i30.ch28
      M.i30.ch31
      M.i30.ch9
      M.i30.ch1
    }
  } omit {
    M.i30.ch3
    M.i30.ch16
    M.i30.ch17
    M.i30.ch21
    M.i30.ch14
    M.i30.ch33
    M.i30.ch4
    M.i30.ch20
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 3 {
      M.i30.ch33
      M.i30.ch16
    }
    packet Pk1 id 2 group 3 {
      M.i30.ch7
      M.i30.ch21
    }
    packet Pk2 group 1 {
      M.i30.ch15
      M.i30.ch9
    }
    packet Pk3 id 6 group 3 {
      M.i30.ch6
      M.i30.ch8
    }
    packet Pk4 id 8 group 1 {
      M.i30.ch28
      M.i30.ch29
    }
    packet Pk5 group 3 {
      M.i30.ch3
      M.i30.ch27
    }
    packet Pk6 id 12 group 1 {
      M.i30.ch14
      M.i30.ch24
    }
    packet Pk7 id 14 group 0 {
      M.i30.ch30
      M.i30.ch23
    }
    packet Pk8 id 16 group 2 {
      M.i30.ch17
      M.i30.ch19
      M.i30.ch17
    }
    packet Pk9 group 0 {
      M.i30.ch1
      M.i30.ch25
    }
    packet Pk10 group 3 {
      M.i30.ch31
    }
    packet Pk11 id 22 group 0 {
      M.i30.ch2
    }
  } omit {
    M.i30.ch20
    M.i30.ch11
    M.i30.ch18
    M.i30.ch10
    M.i30.ch5
    M.i30.ch32
    M.i30.ch26
    M.i30.ch4
    M.i30.ch0
    M.i30.ch22
    M.i30.ch13
    M.i30.ch12
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 1 {
      M.i30.ch12
      M.i30.ch4
      M.i30.ch33
      M.i30.ch28
      M.i30.ch10
      M.i30.ch16
    }
    packet Pk1 group 2 {
      M.i30.ch2
      M.i30.ch24
      M.i30.ch14
      M.i30.ch29
      M.i30.ch22
      M.i30.ch15
      M.i30.ch15
    }
    packet Pk2 group 3 {
      M.i30.ch6
      M.i30.ch19
      M.i30.ch11
      M.i30.ch23
      M.i30.ch8
      M.i30.ch31
    }
    packet Pk3 group 2 {
      M.i30.ch32
      M.i30.ch26
      M.i30.ch9
      M.i30.ch25
      M.i30.ch7
      M.i30.ch17
    }
    packet Pk4 group 1 {
      M.i30.ch0
      M.i30.ch18
      M.i30.ch1
      M.i30.ch13
      M.i30.ch27
    }
  } omit {
    M.i30.ch21
    M.i30.ch5
    M.i30.ch20
    M.i30.ch3
    M.i30.ch30
  }
}
}
