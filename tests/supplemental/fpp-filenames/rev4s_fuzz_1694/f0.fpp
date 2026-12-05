module M {
constant c2 = 65
}
module M {
dictionary struct S5 { f0: bool, f4: [3] I64, f2: F32, f3: F32, f1: M.T1 }
}
dictionary enum E7: U8 { K0, K1, K2, K3, K4, K5, K6 }
module M {
module N {
state machine SM11 {
  action a0
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter C0
  choice C0 { if g1 enter C1 else enter C3 }
  choice C1 { if g0 enter C2 else do { a0 } enter C3 }
  choice C2 { if g1 enter C3 else do { a0, a0 } enter S32 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g1 enter C5 else enter C5 }
  choice C5 { if g1 enter S0 else enter S24 }
  state S0 { on s2 enter S1
    on s4 enter C2
    on s3 enter S19
    on s1 enter S1
    on s0 enter C2 }
  state S1 { on s0 do { a0 } enter S2
    on s2 enter C1
    on s3 if g1 enter C2 }
  state S2 { on s1 enter S3
    on s4 if g0 enter C1 }
  state S3 { on s1 do { a0, a0 } enter S4
    on s2 do { a0 }
    on s3 if g0 enter S28
    on s0 if g1 do { a0, a0 } enter S16
    on s4 enter C0
    initial enter Sub3
    state Sub3 }
  state S4 { on s3 enter S5
    initial enter Sub4
    state Sub4 }
  state S5 { on s0 enter S6
    on s4 if g1 do { a0, a0 } enter C4
    on s3 enter S12 }
  state S6 { on s2 enter S7
    on s0 do { a0 }
    on s4 enter S21
    on s1 do { a0, a0 } enter C2
    on s3 enter S32 }
  state S7 { on s4 enter S8
    on s3 enter S3 }
  state S8 { on s2 do { a0, a0 } enter S9
    on s4 do { a0 }
    on s1 if g0 enter S19
    initial enter Sub8
    state Sub8 }
  state S9 { on s3 enter S10 }
  state S10 { on s0 enter S11
    on s4 enter S7
    initial enter Sub10
    state Sub10 }
  state S11 { on s2 do { a0 } enter S12
    on s1 do { a0, a0 } enter C2
    on s0 do { a0 } }
  state S12 { on s2 enter S13
    on s0 if g0 enter S0
    on s1 enter C5
    on s4 do { a0 }
    initial enter Sub12
    state Sub12 }
  state S13 { on s2 enter S14 }
  state S14 { on s2 enter S15
    on s4 if g1 enter C2
    on s1 enter C5 }
  state S15 { on s4 enter S16 }
  state S16 { on s3 enter S17
    on s0 do { a0 } enter S10
    on s2 enter S24
    on s1 do { a0 }
    on s4 enter S6 }
  state S17 { on s4 enter S18
    on s0 enter S29
    on s2 if g0 enter C3
    on s1 if g0 enter S24
    on s3 enter S0
    initial enter Sub17
    state Sub17 }
  state S18 { on s1 do { a0 } enter S19
    on s0 enter S28
    on s2 if g1 enter S27
    on s3 if g0 do { a0, a0 } enter S26
    on s4 do { a0 } enter S27 }
  state S19 { on s3 do { a0 } enter S20
    on s1 enter C2
    on s4 do { a0 } enter C5
    initial enter Sub19
    state Sub19 }
  state S20 { on s3 enter S21
    on s1 do { a0 }
    on s4 enter S24 }
  state S21 { on s1 enter S22
    on s3 do { a0 }
    on s0 enter S1
    on s2 enter C0 }
  state S22 { on s3 enter S23
    on s0 enter S2
    on s4 enter C4
    on s2 enter C4
    on s1 enter C5 }
  state S23 { on s4 enter S24 }
  state S24 { on s2 enter S25 }
  state S25 { on s0 enter S26 }
  state S26 { on s1 enter S27
    on s3 enter S17
    on s2 enter S6 }
  state S27 { on s3 enter S28 }
  state S28 { on s1 enter S29
    on s3 if g0 enter S12
    on s0 if g1 do { a0, a0 } enter C5
    on s4 if g0 enter C4
    on s2 enter C1 }
  state S29 { on s0 enter S30 }
  state S30 { on s3 enter S31
    on s4 do { a0 }
    on s1 enter S16
    on s2 do { a0 }
    on s0 do { a0, a0 } enter S2 }
  state S31 { on s0 enter S32
    on s4 enter S0
    on s2 enter S25
    on s3 enter S15
    on s1 enter C2 }
  state S32 { on s4 do { a0 } enter C0 }
}
}
}
module M {
passive component C19 {
  text event port textEventOut
  product send port productSendOut
  param get port prmGetOut
  event port eventOut
  command recv port cmdIn
  product request port productRequestOut
  param set port prmSetOut
  command resp port cmdResponseOut
  product get port productGetOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  time get port timeGetOut
  command reg port cmdRegOut
  output port po0: [2] M.P9
  output port po1: [2] M.P9
  output port po2: M.P9
  import M.If15
  telemetry ch0: I8 id 0x0
  telemetry ch1: F64 id 0x3
  telemetry ch2: F64 id 0x6
  telemetry ch3: I8 id 0x9
  telemetry ch4: U64
  telemetry ch5: M.T1 id 0xF
  telemetry ch6: I16
  telemetry ch7: F32 id 0x15 update on change
  telemetry ch8: I16
  telemetry ch9: U32
  telemetry ch10: I8
  telemetry ch11: M.T1
  telemetry ch12: M.S5 update on change
  telemetry ch13: I8 id 0x27 update on change
  telemetry ch14: F64
  telemetry ch15: I8 update on change
  telemetry ch16: I64 id 0x30 update on change
  event ev0(a0: bool) severity warning low id 0x0 format "e {}"
  event ev1() severity activity high id 0x3 format "e"
  event ev2(a0: M.AaS3, a1: M.T6) severity diagnostic id 0x6 format "e {} {}"
  event ev3(a0: M.N.S4) severity diagnostic id 0x9 format "e {}"
  event ev4(a0: bool, a1: I16) severity diagnostic id 0xC format "e {} {}"
  event ev5() severity warning low id 0xF format "e"
  event ev6(a0: U32) severity warning low format "e {}"
  event ev7(a0: F64, a1: M.N.S4) severity warning low id 0x15 format "e {} {}"
  event ev8(a0: M.T6) severity diagnostic format "e {}"
  event ev9(a0: M.AaS3, a1: M.N.S4) severity warning low format "e {} {}"
  event ev10(a0: I8, a1: U64) severity diagnostic id 0x1E format "e {} {}"
  event ev11(a0: M.T6) severity activity high format "e {}"
  event ev12(a0: string size 14, a1: U32) severity activity high format "e {} {}"
  event ev13(a0: M.S5) severity activity high id 0x27 format "e {}"
  event ev14(a0: string, a1: M.T6) severity warning low id 0x2A format "e {} {}"
  event ev15() severity warning low id 0x2D format "e"
  event ev16(a0: U32, a1: M.AaS3) severity diagnostic format "e {} {}"
  event ev17(a0: U64) severity activity high id 0x33 format "e {}"
  event ev18(a0: M.T6, a1: bool) severity activity high format "e {} {}"
  event ev19(a0: E7) severity diagnostic id 0x39 format "e {}"
  event ev20() severity activity high format "e"
  event ev21(a0: bool) severity warning low id 0x3F format "e {}"
  event ev22(a0: U64, a1: string size 5) severity activity high id 0x42 format "e {} {}"
  event ev23(a0: E7) severity activity high id 0x45 format "e {}"
  event ev24(a0: M.T1) severity activity high format "e {}"
  event ev25(a0: I16, a1: U8) severity diagnostic format "e {} {}"
  event ev26(a0: U64, a1: M.AaS3) severity diagnostic format "e {} {}"
  event ev27(a0: F32) severity warning low id 0x51 format "e {}"
  event ev28(a0: M.T1) severity warning low format "e {}"
  event ev29(a0: E7, a1: I32) severity diagnostic format "e {} {}"
  event ev30(a0: M.S5, a1: bool) severity diagnostic format "e {} {}"
  event ev31(a0: string, a1: I32) severity diagnostic format "e {} {}"
  event ev32() severity activity high id 0x60 format "e"
  guarded command cmd0()
  param prm0: U16 default 1
  param prm1: U32 default 1
  param prm2: I8 default 1 id 0x6
  param prm3: U8 default 1 id 0x9
  param prm4: I8 default 1
  param prm5: U8 default 1 id 0xF
  param prm6: I16 default 1
  param prm7: I8 default 1
  param prm8: F32 default 1 id 0x18
  product record rec0: M.AaS3 id 0x0
  product record rec1: string size 38 array id 0x3
  product record rec2: E7
  product record rec3: I64
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4
}
}
module M {
module N {
instance i22: M.C17 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
instance i29: M.C18 base id 0x80000 queue size 10 stack size 1024 priority 5
module M {
instance i30: M.N.C20 base id 0x90000 queue size 10 stack size 1024 priority 5
}
module M {
deployment topology Top32 {
  instance M.i30
  instance M.N.i22
  instance K.i24
  instance i29
  instance M.i26
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  time connections instance Fx.timeSrc { M.i26, M.N.i22, M.i30, K.i24, i29 }
  command connections instance Fx.cmdDisp { i29, M.N.i22, K.i24 }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.i26.ch1
    }
    packet Pk1 id 2 group 3 {
      M.i26.ch9
    }
    packet Pk2 group 3 {
      M.i30.ch1
    }
    packet Pk3 id 6 group 3 {
      i29.ch3
    }
    packet Pk4 id 8 group 1 {
      M.i30.ch2
    }
    packet Pk5 group 1 {
      K.i24.ch3
    }
    packet Pk6 group 0 {
      M.i26.ch6
    }
    packet Pk7 id 14 group 2 {
      M.N.i22.ch0
    }
    packet Pk8 group 2 {
      M.i30.ch0
    }
    packet Pk9 group 2 {
      M.i26.ch12
      M.i26.ch12
    }
    packet Pk10 id 20 group 3 {
      M.i26.ch15
    }
    packet Pk11 id 22 group 3 {
      M.i26.ch14
    }
    packet Pk12 group 3 {
      i29.ch2
    }
    packet Pk13 id 26 group 1 {
      M.N.i22.ch1
    }
    packet Pk14 group 1 {
      M.i26.ch7
    }
    packet Pk15 group 1 {
      i29.ch4
    }
    packet Pk16 group 0 {
      M.N.i22.ch2
    }
    packet Pk17 id 34 group 0 {
      M.i26.ch4
      M.i26.ch4
    }
    packet Pk18 group 3 {
      K.i24.ch2
    }
    packet Pk19 id 38 group 0 {
      K.i24.ch0
    }
    packet Pk20 group 0 {
      
    }
    packet Pk21 id 42 group 0 {
      K.i24.ch0
    }
    packet Pk22 id 44 group 1 {
      
    }
    packet Pk23 id 46 group 3 {
      
    }
    packet Pk24 group 1 {
      
    }
    packet Pk25 id 50 group 0 {
      
    }
    packet Pk26 group 2 {
      
    }
    packet Pk27 group 3 {
      
    }
    packet Pk28 id 56 group 2 {
      
    }
    packet Pk29 group 3 {
      
    }
    packet Pk30 id 60 group 3 {
      
    }
    packet Pk31 id 62 group 2 {
      
    }
    packet Pk32 group 0 {
      
    }
    packet Pk33 id 66 group 3 {
      
    }
  } omit {
    M.i26.ch13
    M.i26.ch3
    M.i26.ch11
    M.i26.ch5
    i29.ch1
    i29.ch0
    M.i26.ch2
    M.i26.ch8
    K.i24.ch1
    M.i26.ch0
    M.N.i22.ch3
    M.i26.ch10
    M.i26.ch16
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      M.i30.ch0
      M.N.i22.ch1
    }
    packet Pk1 id 2 group 2 {
      K.i24.ch3
      K.i24.ch3
    }
    packet Pk2 group 3 {
      i29.ch1
      i29.ch1
    }
    packet Pk3 group 1 {
      M.i26.ch7
    }
    packet Pk4 id 8 group 1 {
      M.i26.ch2
    }
  } omit {
    M.i26.ch5
    M.i26.ch0
    M.N.i22.ch2
    M.i26.ch3
    M.i26.ch10
    i29.ch0
    M.i26.ch1
    K.i24.ch0
    M.i26.ch11
    M.i26.ch13
    K.i24.ch1
    M.N.i22.ch3
    M.i26.ch15
    i29.ch4
    M.i26.ch9
    i29.ch2
    M.i26.ch12
    M.i26.ch8
    M.i26.ch14
    M.i26.ch6
    M.i30.ch1
    K.i24.ch2
    i29.ch3
    M.N.i22.ch0
    M.i26.ch4
    M.i26.ch16
    M.i30.ch2
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 0 {
      K.i24.ch0
      M.N.i22.ch2
      i29.ch3
      M.i26.ch7
      M.i26.ch5
      M.i26.ch2
    }
    packet Pk1 id 2 group 3 {
      M.N.i22.ch0
      M.i26.ch8
      M.i26.ch1
      M.i26.ch3
      M.N.i22.ch1
    }
    packet Pk2 group 0 {
      M.i26.ch4
      M.i26.ch9
      M.i26.ch12
      M.i26.ch15
      M.i30.ch1
    }
    packet Pk3 id 6 group 1 {
      i29.ch0
      K.i24.ch1
      K.i24.ch3
      M.i26.ch16
      M.i26.ch0
    }
    packet Pk4 id 8 group 2 {
      i29.ch1
      M.i26.ch13
      M.i30.ch0
      K.i24.ch2
      M.N.i22.ch3
    }
  } omit {
    M.i26.ch14
    M.i26.ch11
    i29.ch2
    M.i26.ch6
    i29.ch4
    M.i26.ch10
    M.i30.ch2
  }
  telemetry packets PS3 {
    packet Pk0 group 1 {
      M.N.i22.ch0
      M.i26.ch8
      M.i26.ch2
    }
    packet Pk1 group 1 {
      i29.ch1
      M.i26.ch15
      i29.ch4
      i29.ch1
    }
    packet Pk2 group 0 {
      M.i26.ch9
      M.i30.ch2
      i29.ch0
    }
    packet Pk3 group 0 {
      M.i26.ch6
      M.i26.ch1
      M.i26.ch4
    }
    packet Pk4 group 1 {
      K.i24.ch0
      M.i30.ch1
      M.i26.ch11
    }
  } omit {
    M.i26.ch16
    M.N.i22.ch1
    M.i30.ch0
    M.N.i22.ch2
    M.i26.ch12
    K.i24.ch2
    M.i26.ch14
    K.i24.ch1
    M.N.i22.ch3
    M.i26.ch10
    K.i24.ch3
    i29.ch3
    M.i26.ch0
    M.i26.ch3
    M.i26.ch7
    M.i26.ch5
    i29.ch2
    M.i26.ch13
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 1 {
      M.i26.ch11
    }
    packet Pk1 id 2 group 0 {
      
    }
    packet Pk2 group 2 {
      
    }
  } omit {
    M.i30.ch2
    M.i26.ch12
    i29.ch4
    M.N.i22.ch1
    M.i26.ch15
    M.i26.ch6
    M.i30.ch0
    M.i26.ch3
    M.i26.ch10
    M.i26.ch0
    i29.ch1
    K.i24.ch2
    M.i26.ch13
    M.N.i22.ch0
    M.i26.ch2
    i29.ch3
    M.N.i22.ch2
    M.i26.ch1
    M.N.i22.ch3
    M.i26.ch4
    K.i24.ch0
    M.i26.ch14
    M.i26.ch7
    M.i26.ch9
    K.i24.ch1
    i29.ch0
    K.i24.ch3
    M.i26.ch5
    M.i26.ch8
    M.i26.ch16
    i29.ch2
    M.i30.ch1
  }
}
}
module M {
topology Top34 {
  instance K.i28
  instance M.N.i22
  instance i29
  instance M.i26
  instance K.Aai25
  connections G0 {
    unmatched K.Aai25.x0o3 -> i29.pi0
  }
  connections G1 {
    unmatched K.Aai25.x0o1[0] -> M.N.i22.pi2
    K.i28.po4 -> M.N.i22.pi3
    unmatched K.Aai25.po0 -> K.i28.pi0
    M.i26.x0o3[0] -> K.i28.pi0
    unmatched M.i26.po2 -> M.N.i22.pi4[0]
    M.N.i22.po1[0] -> K.i28.pi0[0]
    unmatched K.i28.po1 -> i29.pi0
    unmatched K.i28.po1[1] -> K.i28.pi0[0]
    M.i26.x0o3 -> i29.pi0
    unmatched M.N.i22.po1 -> i29.pi0
    unmatched i29.po1 -> M.N.i22.pi4
    M.N.i22.po0 -> K.i28.pi0[1]
    K.Aai25.po0[1] -> M.N.i22.pi4[0]
    i29.po1 -> K.i28.pi0
    i29.po4 -> K.i28.pi2
    unmatched K.i28.po1[2] -> i29.pi0
    K.Aai25.x0o2[0] -> K.i28.pi3
    unmatched K.Aai25.x0o1 -> M.i26.x0i4
    K.i28.po1 -> M.N.i22.pi4
    K.i28.po1[4] -> M.N.i22.pi4[0]
    unmatched K.i28.po1[5] -> i29.pi0
    unmatched K.Aai25.x0o2 -> M.i26.x0i0
    unmatched M.N.i22.po0[1] -> M.N.i22.pi4
    M.i26.po1[0] -> M.N.i22.pi4[0]
    unmatched M.i26.po1[1] -> K.i28.pi0
  }
  connections G2 {
    unmatched K.Aai25.po2[0] -> i29.pi0[0]
    unmatched i29.po1[2] -> K.i28.pi0
  }
  connections G3 {
    unmatched M.N.i22.po1 -> M.N.i22.pi4[0]
    unmatched i29.po1 -> i29.pi0[1]
    unmatched M.i26.x0o3 -> K.i28.pi0
    unmatched M.i26.po0 -> K.i28.pi0
    i29.po1[4] -> K.i28.pi0
    i29.po1 -> K.i28.pi0
    M.i26.po0[1] -> M.N.i22.pi4
    M.i26.x0o1[0] -> K.i28.pi3
    K.Aai25.po1 -> i29.pi0[0]
  }
  connections G4 {
    K.Aai25.x0o2 -> M.N.i22.pi2[0]
  }
}
}
