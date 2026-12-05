module M {
module N {
port P16(a0: M.T12)
}
}
module M {
module N {
topology Top44 {
  instance M.Aai37
  instance K.i35
  instance M.i29
  instance M.i38
  instance K.i30
  instance M.i33
  instance M.N.i39
  instance M.i31
  instance M.i36
  connections G0 {
    unmatched M.i33.po1[0] -> M.i33.pi0[1]
    unmatched M.Aai37.po1 -> M.i33.pi0[1]
  }
  connections G1 {
    K.i30.po4[0] -> M.N.i39.pi5
    K.i30.po4[1] -> K.i35.pi8[1]
    K.i30.po4 -> M.N.i39.pi5
    M.i38.po7 -> M.i31.pi10[4]
    M.i29.po1 -> M.i31.pi16[0]
  }
  connections G2 {
    M.i33.po1 -> M.Aai37.pi0
    unmatched M.i38.po2 -> M.i38.pi6
    K.i35.po7 -> M.i38.pi0
    M.i36.po2[0] -> M.i38.pi10[5]
    M.i38.po7[1] -> M.i38.pi10
    M.i31.po11[0] -> M.i36.pi8[0]
    unmatched M.Aai37.po1[1] -> M.i36.pi3
    M.i36.po4[0] -> M.N.i39.pi8
    unmatched K.i30.po4 -> K.i35.pi5
    K.i30.po7[0] -> K.i35.pi5[5]
    M.i31.po15 -> M.N.i39.pi2[0]
    unmatched M.N.i39.po4[0] -> M.i36.pi0
    unmatched M.i38.po3 -> M.i29.pi0
    unmatched M.i31.po5 -> M.i31.pi6
    unmatched M.i29.po1 -> M.i36.pi3
    M.i29.po1[2] -> M.i29.pi0
    unmatched K.i30.po7[1] -> M.N.i39.pi8
    M.i31.po13 -> M.N.i39.pi8[1]
    unmatched M.N.i39.po6 -> M.N.i39.pi5
    unmatched M.i33.po1[2] -> M.Aai37.pi0
    unmatched M.i38.po14[0] -> K.i35.pi8
    unmatched K.i35.po6 -> K.i35.pi5
    unmatched M.i36.po7 -> K.i35.pi8
    M.i38.po7[2] -> M.i38.pi0[0]
    unmatched M.i31.po8[0] -> M.i36.pi6
    M.i36.po2[1] -> M.i31.pi10
    unmatched M.i31.po4[0] -> K.i35.pi8
  }
  connections G3 {
    K.i30.po7[2] -> K.i35.pi5
    M.N.i39.po7 -> M.i31.pi0
    K.i35.po1[0] -> M.N.i39.pi2
    unmatched M.i36.po2 -> M.i38.pi10
    unmatched M.Aai37.po1[2] -> M.i36.pi3[0]
    unmatched M.i31.po14 -> K.i35.pi8
    unmatched M.i36.po4[1] -> K.i35.pi8
    unmatched M.N.i39.po0[0] -> M.N.i39.pi2
    unmatched M.i31.po12 -> M.i38.pi16
    M.N.i39.po6[1] -> M.N.i39.pi5[1]
    M.i38.po3 -> M.i31.pi16
    M.i36.po7[1] -> M.N.i39.pi8[0]
    unmatched M.i31.po7 -> M.i31.pi0[0]
    unmatched K.i35.po3 -> M.i36.pi6
    K.i35.po0[0] -> K.i35.pi2[0]
    K.i30.po2[0] -> M.i38.pi6
    unmatched K.i30.po2[1] -> M.i38.pi10
  }
  connections G4 {
    unmatched M.i36.po2 -> M.i31.pi10
    unmatched M.i38.po15 -> M.N.i39.pi2
  }
}
}
}
module M {
port P14(a0: U8, a1: M.S4, a2: U16)
}
state machine SM21 {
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
  choice C0 { if g0 enter S0 else enter S0 }
  state S0 { on s5 enter C0
    on s4 enter C0
    on s7 do { a2, a0 } enter C0
    initial enter Sub0
    state Sub0 }
}
active component C27 {
  command resp port cmdResponseOut
  telemetry port tlmOut
  time get port timeGetOut
  product request port productRequestOut
  param get port prmGetOut
  product get port productGetOut
  product send port productSendOut
  event port eventOut
  command recv port cmdIn
  sync product recv port productRecvIn
  text event port textEventOut
  command reg port cmdRegOut
  param set port prmSetOut
  async input port pi0: [1] BBP15
  output port po1: [2] M.P13
  output port po2: BBP15
  output port po3: [3] M.N.P16
  output port po4: M.P13
  output port po5: [1] BBP15
  sync input port pi6: [6] BBP15
  output port po7: [6] BBP15
  output port po8: [6] BBP15
  guarded input port pi9: [2] M.P14
  sync input port pi10: [6] BBP15
  output port po11: [1] M.P14
  output port po12: M.N.P16
  output port po13: M.P13
  output port po14: M.P13
  output port po15: [6] M.P14
  guarded input port pi16: M.N.P16
  telemetry ch0: I16
  telemetry ch1: U8 update on change
  telemetry ch2: S11 id 0x6
  telemetry ch3: U16 id 0x9
  telemetry ch4: U32 id 0xC
  telemetry ch5: M.S4 id 0xF update on change
  telemetry ch6: S11 update on change
  telemetry ch7: K.S9 id 0x15
  telemetry ch8: K.S9 id 0x18 update on change
  event ev0(a0: string size 25, a1: K.S9) severity diagnostic id 0x0 format "e {} {}"
  event ev1() severity warning low format "e"
  event ev2() severity diagnostic id 0x6 format "e"
  event ev3(a0: I16, a1: string size 25) severity warning low format "e {} {}"
  event ev4(a0: I32) severity activity high id 0xC format "e {}"
  event ev5(a0: U8, a1: K.S9) severity diagnostic id 0xF format "e {} {}"
  event ev6() severity activity high format "e"
  sync command cmd0(a0: M.S10, a1: M.T12)
  async command cmd1(a0: S11, a1: bool)
  sync command cmd2()
  sync command cmd3(a0: F64)
  sync command cmd4(a0: M.S4)
  guarded command cmd5()
  sync command cmd6(a0: string, a1: K.S5)
  param prm0: U32 default 1
  param prm1: I32 default 1
  param prm2: F32 default 1
  param prm3: U8 default 1 id 0x9
  param prm4: U16 default 1
  param prm5: F64 default 1
  param prm6: I8 default 1 id 0x12
  param prm7: I32 default 1 id 0x15
  param prm8: U64 default 1
  product record rec0: I16 id 0x0
  product record rec1: M.T12
  product record rec2: M.BBT8 array id 0x6
  product record rec3: U64 array id 0x9
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12
  product container cont13
  product container cont14
  product container cont15
  product container cont16
  product container cont17
  product container cont18
  product container cont19
  product container cont20
  product container cont21
  product container cont22 id 0x42
  product container cont23
  product container cont24 id 0x48
  product container cont25
  product container cont26
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29
  product container cont30
  product container cont31
  product container cont32 id 0x60
  internal port ip0(a0: bool, a1: M.S10)
  state machine instance smi0: M.SM17
  state machine instance smi1: M.SM19
  state machine instance smi2: M.SM19
  state machine instance smi3: M.SM19
  state machine instance smi4: M.SM17
}
module K {
dictionary struct S9 { f0: I64, f4: K.S3, f7: K.S3, f3: I8, f8: I64, f5: U32, f1: I8, f2: I64, f6: F32 }
}
module M {
state machine SM19 {
  action a0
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
  signal s33
  initial enter C0
  choice C0 { if g0 enter C1 else do { a0 } enter S8 }
  choice C1 { if g0 enter C2 else do { a0, a0 } enter S0 }
  choice C2 { if g0 enter C3 else enter C8 }
  choice C3 { if g0 enter C4 else enter C7 }
  choice C4 { if g0 enter C5 else enter S2 }
  choice C5 { if g0 enter C6 else enter C8 }
  choice C6 { if g0 enter C7 else do { a0, a0 } enter S3 }
  choice C7 { if g0 do { a0, a0 } enter C8 else enter S1 }
  choice C8 { if g0 enter S0 else enter S1 }
  state S0 { on s27 enter S1
    on s0 enter C7 }
  state S1 { on s24 enter S2
    on s3 enter C2
    on s0 do { a0 } enter S1
    on s11 if g0 enter C6
    on s4 if g0 do { a0, a0 } enter S1 }
  state S2 { on s26 enter S3
    on s17 if g0 enter C1
    on s0 do { a0, a0 } enter S8
    on s13 enter S4
    on s12 do { a0 } enter S1 }
  state S3 { on s17 enter S4
    on s22 do { a0 }
    on s3 enter C1
    on s20 enter S8
    on s16 do { a0, a0 } enter S5 }
  state S4 { on s2 do { a0, a0 } enter S5
    on s8 enter S7
    on s5 if g0 enter C6
    on s27 do { a0, a0 } enter S7 }
  state S5 { on s12 enter S6
    on s31 do { a0 }
    on s23 if g0 enter C1
    on s18 enter C7 }
  state S6 { on s22 do { a0, a0 } enter S7 }
  state S7 { on s3 enter S8
    on s25 do { a0, a0 } enter C5
    on s1 if g0 do { a0, a0 } enter C8
    on s15 do { a0, a0 } enter S1
    on s0 enter S6 }
  state S8 { on s31 enter C0 }
}
}
dictionary struct S11 { f8: I8, f2: U32, f7: M.S4, f4: I32, f5: I64, f1: [1] K.S9, f6: I16, f3: K.S5, f0: U64 }
module M {
instance i33: M.C25 base id 0x60000 queue size 10
}
module M {
deployment topology Top41 {
  instance M.Aai37
  instance K.i30
  instance M.i38
  import M.Top40
  instance M.i33
  instance M.i29
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  event connections instance Fx.evLog
  connections G0 {
    M.i38.po15 -> K.i30.pi0
    K.i30.po2[0] -> M.i38.pi10
    M.i33.po1 -> M.i38.pi16
    M.i29.po1 -> M.Aai37.pi0
    M.Aai37.po1 -> K.i30.pi5
    M.i33.po1[1] -> M.Aai37.pi0
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.i29.ch0
      K.i35.ch1
      K.i35.ch2
    }
    packet Pk1 id 2 group 2 {
      M.i33.ch0
      K.i30.ch1
      K.i30.ch0
    }
    packet Pk2 group 3 {
      M.i36.ch5
      M.N.i39.ch0
      M.i38.ch3
    }
    packet Pk3 group 2 {
      M.i38.ch0
      M.i31.ch2
      K.i30.ch8
    }
    packet Pk4 id 8 group 1 {
      M.N.i39.ch4
      M.N.i39.ch1
      M.i28.ch0
    }
    packet Pk5 id 10 group 1 {
      M.i38.ch2
      K.i35.ch0
      K.i30.ch7
    }
    packet Pk6 id 12 group 1 {
      M.i31.ch6
      M.i38.ch4
    }
    packet Pk7 group 3 {
      M.i31.ch3
      K.i30.ch6
    }
    packet Pk8 id 16 group 3 {
      M.i36.ch0
      M.i38.ch7
    }
  } omit {
    K.i30.ch2
    M.i31.ch4
    M.N.i39.ch3
    M.i31.ch8
    M.i31.ch7
    M.i36.ch6
    M.i36.ch2
    K.i30.ch5
    K.i35.ch4
    M.i31.ch5
    K.i30.ch3
    M.i29.ch1
    M.i38.ch8
    M.Aai37.ch0
    M.i38.ch1
    M.i36.ch3
    M.i36.ch1
    M.i36.ch7
    M.Aai37.ch1
    M.i36.ch8
    M.i28.ch1
    M.i36.ch4
    M.i31.ch0
    M.i33.ch1
    K.i35.ch3
    M.i38.ch5
    M.i31.ch1
    M.i38.ch6
    M.N.i39.ch2
    K.i30.ch4
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      M.i38.ch5
    }
    packet Pk1 group 0 {
      M.i38.ch2
    }
    packet Pk2 group 1 {
      M.i29.ch1
    }
    packet Pk3 id 6 group 3 {
      M.Aai37.ch0
    }
    packet Pk4 id 8 group 3 {
      M.i36.ch1
    }
    packet Pk5 group 0 {
      M.i38.ch7
    }
    packet Pk6 group 0 {
      K.i35.ch1
    }
    packet Pk7 group 1 {
      M.i38.ch6
      M.i38.ch6
    }
    packet Pk8 id 16 group 3 {
      K.i30.ch6
    }
    packet Pk9 id 18 group 2 {
      M.i31.ch0
    }
    packet Pk10 id 20 group 1 {
      M.i36.ch4
      M.i36.ch4
    }
    packet Pk11 id 22 group 0 {
      M.N.i39.ch0
    }
    packet Pk12 id 24 group 1 {
      K.i30.ch3
    }
    packet Pk13 id 26 group 2 {
      K.i30.ch4
      K.i30.ch4
    }
    packet Pk14 id 28 group 2 {
      K.i35.ch3
    }
    packet Pk15 group 1 {
      K.i35.ch2
    }
    packet Pk16 id 32 group 0 {
      K.i30.ch1
    }
    packet Pk17 id 34 group 0 {
      K.i30.ch5
    }
    packet Pk18 group 1 {
      M.i36.ch6
    }
    packet Pk19 id 38 group 0 {
      M.i31.ch4
    }
    packet Pk20 id 40 group 1 {
      M.i31.ch7
    }
    packet Pk21 group 1 {
      M.i28.ch1
    }
    packet Pk22 group 0 {
      M.i33.ch0
      M.i33.ch0
    }
    packet Pk23 id 46 group 0 {
      M.i33.ch1
    }
    packet Pk24 id 48 group 0 {
      
    }
    packet Pk25 group 2 {
      
    }
    packet Pk26 id 52 group 3 {
      
    }
    packet Pk27 group 0 {
      
    }
    packet Pk28 id 56 group 3 {
      M.i38.ch7
    }
    packet Pk29 id 58 group 2 {
      
    }
    packet Pk30 id 60 group 0 {
      M.i36.ch1
    }
    packet Pk31 group 2 {
      
    }
    packet Pk32 id 64 group 0 {
      
    }
    packet Pk33 id 66 group 3 {
      
    }
  } omit {
    M.i38.ch3
    M.i36.ch0
    M.N.i39.ch4
    M.i31.ch6
    M.N.i39.ch3
    K.i30.ch7
    K.i35.ch4
    M.i36.ch5
    M.N.i39.ch1
    M.i38.ch4
    M.i31.ch1
    M.i36.ch3
    M.i38.ch0
    M.i38.ch8
    M.N.i39.ch2
    M.i31.ch5
    M.i29.ch0
    M.i36.ch2
    M.Aai37.ch1
    M.i36.ch7
    M.i31.ch8
    K.i30.ch0
    M.i31.ch2
    M.i31.ch3
    M.i38.ch1
    M.i28.ch0
    K.i30.ch8
    M.i36.ch8
    K.i30.ch2
    K.i35.ch0
  }
  telemetry packets PS2 {
    packet Pk0 group 2 {
      M.i38.ch3
      K.i30.ch0
      M.i38.ch4
    }
    packet Pk1 id 2 group 1 {
      M.i31.ch4
      K.i30.ch3
      K.i35.ch1
    }
    packet Pk2 id 4 group 0 {
      M.i31.ch6
      M.i36.ch0
      M.i28.ch1
    }
    packet Pk3 group 1 {
      M.i31.ch5
      K.i30.ch2
      M.i29.ch0
    }
    packet Pk4 id 8 group 2 {
      M.i36.ch3
      K.i30.ch4
      M.i31.ch7
    }
    packet Pk5 group 2 {
      M.N.i39.ch0
      M.i38.ch5
      M.N.i39.ch2
    }
    packet Pk6 group 1 {
      M.i36.ch6
      K.i35.ch4
    }
    packet Pk7 id 14 group 0 {
      M.i36.ch8
      K.i35.ch3
    }
    packet Pk8 id 16 group 0 {
      M.i36.ch4
      M.i36.ch7
    }
  } omit {
    K.i35.ch2
    K.i30.ch1
    M.i31.ch0
    M.N.i39.ch1
    M.i31.ch2
    K.i30.ch6
    M.i38.ch1
    K.i35.ch0
    M.Aai37.ch0
    M.i33.ch0
    M.i38.ch8
    M.i36.ch2
    M.i38.ch0
    M.i31.ch1
    M.i29.ch1
    M.i31.ch3
    M.i38.ch7
    M.i28.ch0
    M.i38.ch2
    M.i36.ch5
    K.i30.ch5
    M.i31.ch8
    K.i30.ch8
    M.i38.ch6
    M.i36.ch1
    M.N.i39.ch3
    K.i30.ch7
    M.N.i39.ch4
    M.i33.ch1
    M.Aai37.ch1
  }
  telemetry packets PS3 {
    packet Pk0 group 0 {
      K.i35.ch2
      M.i31.ch1
      M.N.i39.ch2
      M.i38.ch7
      K.i30.ch6
      M.i29.ch1
    }
    packet Pk1 group 3 {
      K.i30.ch1
      K.i35.ch0
      M.i31.ch7
      M.i36.ch4
      M.N.i39.ch3
      K.i35.ch1
    }
    packet Pk2 group 3 {
      M.i36.ch6
      M.i31.ch0
      M.i38.ch5
      M.i29.ch0
      M.i36.ch2
      M.i33.ch1
    }
    packet Pk3 id 6 group 0 {
      M.i36.ch3
      K.i30.ch3
      K.i30.ch4
      M.i31.ch6
      M.i36.ch8
      M.i28.ch0
      M.i28.ch0
    }
    packet Pk4 group 0 {
      M.i38.ch4
      M.i38.ch1
      K.i30.ch8
      M.N.i39.ch4
      M.i31.ch8
      M.i38.ch1
    }
    packet Pk5 id 10 group 0 {
      M.i31.ch4
      K.i35.ch3
      K.i30.ch2
      M.Aai37.ch1
      K.i30.ch5
    }
    packet Pk6 group 1 {
      M.i36.ch5
      M.i28.ch1
      M.i31.ch2
      M.i38.ch0
      M.i38.ch8
    }
    packet Pk7 group 0 {
      K.i35.ch4
      M.i38.ch6
      M.i36.ch0
      M.i38.ch3
      M.i33.ch0
    }
    packet Pk8 group 2 {
      M.i36.ch1
      M.i31.ch5
      K.i30.ch0
      M.i36.ch7
      K.i30.ch7
    }
  } omit {
    M.Aai37.ch0
    M.i31.ch3
    M.N.i39.ch1
    M.i38.ch2
    M.N.i39.ch0
  }
  telemetry packets PS4 {
    packet Pk0 group 3 {
      M.i31.ch6
      M.Aai37.ch1
      M.i38.ch8
      K.i35.ch4
      M.N.i39.ch1
      M.i38.ch5
      M.i36.ch1
    }
    packet Pk1 id 2 group 0 {
      M.i36.ch3
      M.i38.ch2
      K.i30.ch7
      M.i38.ch7
      M.i36.ch6
      K.i30.ch6
      M.i31.ch4
    }
    packet Pk2 group 2 {
      M.i36.ch4
      M.i36.ch0
      M.i38.ch1
      M.N.i39.ch4
      K.i30.ch0
      M.i38.ch4
      K.i30.ch5
    }
    packet Pk3 id 6 group 0 {
      M.i36.ch7
      M.N.i39.ch0
      M.i31.ch7
      M.N.i39.ch2
      M.i31.ch8
      K.i30.ch8
      M.i28.ch0
    }
    packet Pk4 group 3 {
      K.i35.ch2
      M.i33.ch0
      K.i35.ch0
      M.i38.ch0
      M.i38.ch3
      M.i31.ch3
      K.i35.ch1
    }
  } omit {
    K.i30.ch2
    M.i31.ch5
    K.i30.ch4
    M.i31.ch2
    M.i36.ch2
    M.i33.ch1
    M.N.i39.ch3
    M.i31.ch1
    M.i36.ch5
    K.i35.ch3
    M.i36.ch8
    K.i30.ch3
    M.i29.ch1
    M.i29.ch0
    K.i30.ch1
    M.i31.ch0
    M.i38.ch6
    M.Aai37.ch0
    M.i28.ch1
  }
}
}
module M {
dictionary constant c7 = c2 * 2
}
module M {
instance i36: M.C23 base id 0x90000 queue size 10 stack size 1024 priority 5
}
module M {
instance i38: C27 base id 0xB0000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
state machine SM20 {
  action a0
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
  initial do { a0 } enter S0
  state S0 { on s2 if g0 do { a0 } enter S0
    on s6 if g0 enter S0 }
}
}
}
module K {
struct S3 { f6: U32, f3: I16, f4: F32, f1: [1] I16, f8: string size 21, f5: U16, f0: U16, f2: F32, f7: I64 }
}
module M {
dictionary constant c6 = c2 + 1
}
module M {
constant c1 = { m3 = 2.5, m2 = true, m4 = "s", m0 = 2.5, m5 = [1,2], m1 = true }
}
module M {
port P13(a0: K.S3, a1: K.S5)
}
module M {
instance i28: M.C25 base id 0x10000 queue size 10
}
active component C26 {
  product request port productRequestOut
  param get port prmGetOut
  event port eventOut
  command resp port cmdResponseOut
  text event port textEventOut
  sync product recv port productRecvIn
  command recv port cmdIn
  product get port productGetOut
  command reg port cmdRegOut
  telemetry port tlmOut
  param set port prmSetOut
  time get port timeGetOut
  product send port productSendOut
  output port po0: [2] M.P14
  output port po1: M.P14
  guarded input port pi2: [1] M.P14
  output port po3: [6] BBP15
  output port po4: [1] M.P14
  guarded input port pi5: [6] M.P13
  output port po6: [2] M.P13
  output port po7: BBP15
  sync input port pi8: [2] M.P13
  async command NOP
  telemetry ch0: F32
  telemetry ch1: string
  telemetry ch2: M.S4 update on change
  telemetry ch3: I16 update on change
  telemetry ch4: M.S10 id 0xC
  event ev0(a0: U32, a1: M.S10) severity activity high id 0x0 format "e {} {}"
  event ev1(a0: M.BBT8) severity activity high format "e {}"
  event ev2() severity activity high format "e"
  event ev3(a0: I32) severity diagnostic format "e {}"
  event ev4(a0: K.S5) severity activity high format "e {}"
  event ev5() severity warning low format "e"
  event ev6(a0: I64) severity warning low id 0x12 format "e {}"
  event ev7(a0: M.T12, a1: I32) severity activity high format "e {} {}"
  event ev8() severity activity high format "e"
  guarded command cmd0(a0: K.S9, a1: string)
  sync command cmd1(a0: M.BBT8)
  guarded command cmd2(a0: I8)
  async command cmd3(a0: M.BBT8)
  async command cmd4(a0: K.S3, a1: S11)
  guarded command cmd5(a0: I64)
  guarded command cmd6()
  guarded command cmd7()
  sync command cmd8(a0: U16)
  param prm0: I64 default 1
  param prm1: U16 default 1 id 0x3
  param prm2: U32 default 1
  param prm3: I64 default 1 id 0x9
  param prm4: I8 default 1 id 0xC
  param prm5: I64 default 1
  param prm6: F32 default 1
  param prm7: I32 default 1
  param prm8: I8 default 1 id 0x18
  param prm9: U32 default 1
  param prm10: F64 default 1 id 0x1E
  param prm11: U64 default 1
  product record rec0: F64
  product record rec1: I16 array id 0x3
  product record rec2: F32 id 0x6
  product record rec3: M.S10
  product record rec4: U16
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7
  product container cont8 id 0x18
  internal port ip0()
  internal port ip1(a0: K.S3)
  internal port ip2(a0: I32, a1: F32)
  internal port ip3(a0: M.BBT8, a1: string)
  internal port ip4()
  state machine instance smi0: M.N.SM20
  match po0 with pi8
  match po7 with pi2
}
module M {
struct S4 { f10: K.S3, f1: U16, f6: U16, f7: [3] I32, f2: U32, f0: U16, f5: I64, f4: I64, f9: K.S3, f3: U8, f11: K.S3, f8: K.S3 }
}
module M {
instance Aai37: M.C25 base id 0xA0000 queue size 10
}
module M {
deployment topology Top43 {
  instance M.i31
  instance M.i33
  instance K.i35
  instance M.i29
  instance K.Aai32
  instance M.i28
  instance M.i36
  instance M.i38
  instance K.i30
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  connections G0 {
    K.Aai32.po4 -> M.i31.pi9[0]
    M.i29.po1 -> M.i28.pi0[2]
    K.Aai32.po1[0] -> K.i35.pi2[0]
    M.i31.po5 -> M.i38.pi10
    M.i38.po1 -> K.Aai32.pi5[1]
    M.i36.po2[0] -> K.i30.pi1
    M.i29.po1 -> M.i28.pi0
    K.i30.po2 -> M.i36.pi1
    M.i36.po2[1] -> K.i30.pi1[4]
    M.i36.po4[0] -> K.Aai32.pi8[0]
    K.Aai32.po0[0] -> M.i38.pi9
    K.i35.po4 -> M.i38.pi9
    K.Aai32.po3 -> M.i38.pi10
    M.i28.po1 -> M.i33.pi0[1]
    M.i28.po1 -> M.i29.pi0[2]
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.i31.ch5
      M.i38.ch4
      M.i33.ch0
      K.i35.ch3
      K.i30.ch5
      K.i35.ch4
    }
    packet Pk1 group 2 {
      K.i30.ch1
      K.i35.ch2
      K.Aai32.ch1
      M.i36.ch0
      M.i38.ch3
    }
    packet Pk2 group 1 {
      M.i31.ch6
      M.i38.ch6
      K.i30.ch0
      K.i35.ch0
      M.i38.ch5
    }
    packet Pk3 group 3 {
      M.i36.ch8
      M.i38.ch0
      M.i31.ch4
      M.i38.ch7
      M.i38.ch8
    }
    packet Pk4 group 2 {
      M.i29.ch1
      M.i28.ch0
      K.i30.ch3
      M.i36.ch2
      M.i36.ch6
    }
    packet Pk5 id 10 group 2 {
      K.i30.ch8
      M.i31.ch2
      M.i36.ch3
      M.i36.ch1
      M.i38.ch1
    }
    packet Pk6 group 3 {
      M.i31.ch0
      M.i31.ch3
      K.i30.ch2
      M.i38.ch2
      M.i36.ch7
    }
    packet Pk7 id 14 group 1 {
      M.i29.ch0
      K.Aai32.ch4
      M.i36.ch5
      K.i30.ch7
      M.i31.ch1
    }
    packet Pk8 group 3 {
      M.i36.ch4
      M.i33.ch1
      K.Aai32.ch3
      K.i30.ch4
      K.Aai32.ch2
    }
  } omit {
    M.i31.ch8
    K.i35.ch1
    M.i28.ch1
    M.i31.ch7
    K.Aai32.ch0
    K.i30.ch6
  }
}
}
module M {
dictionary struct S10 { f0: [1] F32, f1: I8 }
}
module M {
state machine SM18 {
  action a0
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
  choice C0 { if g0 do { a0 } enter C1 else do { a0 } enter C5 }
  choice C1 { if g0 enter C2 else enter C4 }
  choice C2 { if g0 enter C3 else enter C5 }
  choice C3 { if g0 do { a0 } enter C4 else enter C4 }
  choice C4 { if g0 do { a0 } enter C5 else enter C5 }
  choice C5 { if g0 do { a0 } enter S0 else do { a0, a0 } enter S0 }
  state S0 { on s7 enter S1
    initial enter Sub0
    state Sub0 }
  state S1 { on s2 do { a0 } enter S2 }
  state S2 { on s5 enter S3 }
  state S3 { on s5 do { a0, a0 } enter S4
    on s1 if g0 enter S5
    on s8 do { a0 } enter S1
    on s0 if g0 enter S4 }
  state S4 { on s7 do { a0, a0 } enter S5
    on s5 do { a0 } enter C3
    on s6 enter C5
    on s2 if g0 enter S0
    on s0 if g0 enter S5
    on s3 enter S3 }
  state S5 { on s3 enter C0
    initial enter Sub5
    state Sub5 }
}
}
module M {
instance i31: C27 base id 0x40000 queue size 10 stack size 1024 priority 5
}
module K {
deployment topology Top45 {
  instance K.Aai32
  instance M.i29
  instance M.i31
  instance M.i34
  instance M.N.i39
  instance M.i36
  instance M.i33
  instance M.i38
  instance K.i30
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  text event connections instance Fx.txtLog
  time connections instance Fx.timeSrc { M.i33, M.i31, M.N.i39, K.Aai32, K.i30, M.i29, M.i36, M.i38, M.i34 }
  connections G0 {
    K.i30.po7[0] -> M.N.i39.pi5
    M.i36.po2 -> M.i36.pi6[3]
    M.i33.po1[0] -> M.i34.pi6
    M.i38.po13[0] -> K.Aai32.pi5
    M.i33.po1 -> M.i34.pi6
    M.i31.po2[0] -> M.i31.pi0
    M.i29.po1 -> K.i30.pi3[1]
  }
  connections G1 {
    M.i34.po7 -> K.Aai32.pi2[0]
    M.i33.po1 -> M.i33.pi0[0]
    M.i36.po4 -> K.Aai32.pi5
    M.i34.po7 -> K.Aai32.pi2
    M.i34.po2 -> K.i30.pi1
    M.i31.po5[0] -> K.i30.pi6
    M.i31.po14 -> M.i34.pi4[0]
    M.i36.po4 -> K.Aai32.pi5
    M.N.i39.po6 -> M.N.i39.pi5
    M.N.i39.po4 -> K.Aai32.pi2[0]
    K.Aai32.po7 -> M.i31.pi0[0]
    M.i38.po4 -> M.N.i39.pi8
    M.i31.po7[0] -> M.i38.pi10[0]
    M.i34.po8[0] -> M.N.i39.pi2[0]
    K.Aai32.po4 -> K.Aai32.pi2
    M.N.i39.po7 -> M.i38.pi10[2]
    M.i36.po4 -> K.Aai32.pi8[1]
    M.i29.po1 -> K.i30.pi5[0]
    M.i36.po4 -> K.Aai32.pi5[0]
    K.i30.po7[1] -> K.Aai32.pi5[4]
    M.i34.po5 -> M.i29.pi0
    M.i29.po1[2] -> M.i29.pi0[0]
    M.i38.po2 -> M.i31.pi0
    M.i31.po15 -> M.i36.pi8[0]
    K.i30.po4 -> K.Aai32.pi5
    M.i34.po0[0] -> M.i38.pi6
  }
  connections G2 {
    M.i36.po2[1] -> K.i30.pi6
    M.i34.po0 -> M.i36.pi1[1]
    K.i30.po7 -> M.N.i39.pi5
    M.i36.po7[0] -> K.Aai32.pi8
    M.i31.po8 -> K.i30.pi6
  }
  connections G3 {
    M.i31.po8 -> M.i31.pi6[4]
    M.i36.po2[2] -> M.i38.pi10[0]
  }
  connections G4 {
    K.Aai32.po6 -> K.Aai32.pi5[5]
    M.i38.po5[0] -> M.i31.pi6[2]
    M.i36.po7 -> M.i34.pi4
    M.i38.po15[0] -> M.N.i39.pi2[0]
  }
  connections G5 {
    K.i30.po2[0] -> K.i30.pi6
    M.N.i39.po3 -> M.i36.pi6
    K.i30.po4[1] -> K.Aai32.pi5
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.i36.ch4
      M.N.i39.ch3
      M.i38.ch6
      K.i30.ch7
      M.i38.ch6
    }
    packet Pk1 id 2 group 2 {
      K.i30.ch3
      K.i30.ch2
      M.i33.ch0
      M.i38.ch3
    }
    packet Pk2 group 1 {
      K.Aai32.ch1
      M.i36.ch5
      M.i38.ch4
      K.i30.ch6
    }
    packet Pk3 group 3 {
      M.N.i39.ch0
      M.i31.ch0
      M.i31.ch7
      M.i31.ch4
    }
  } omit {
    M.i36.ch1
    K.i30.ch5
    K.i30.ch4
    M.i31.ch8
    M.i36.ch6
    K.Aai32.ch4
    K.Aai32.ch3
    K.Aai32.ch2
    M.i38.ch2
    M.N.i39.ch1
    M.i38.ch7
    M.i36.ch0
    K.i30.ch8
    M.i36.ch2
    M.i29.ch1
    M.N.i39.ch2
    M.i31.ch6
    M.i36.ch3
    M.i38.ch1
    M.i36.ch8
    M.i38.ch8
    M.i33.ch1
    M.i31.ch5
    M.i31.ch2
    K.Aai32.ch0
    M.i36.ch7
    M.i31.ch1
    M.N.i39.ch4
    M.i31.ch3
    M.i38.ch0
    M.i38.ch5
    K.i30.ch0
    K.i30.ch1
    M.i29.ch0
  }
}
}
module M {
deployment topology Top42 {
  instance K.Aai32
  instance K.i35
  instance M.i36
  instance M.i28
  instance M.i29
  connections G0 {
    M.i28.po1[0] -> M.i28.pi0[2]
    K.i35.po4[0] -> M.i36.pi0[2]
    K.Aai32.po1 -> M.i36.pi0[4]
    M.i28.po1[1] -> M.i36.pi5
    M.i36.po7 -> K.i35.pi5[3]
    M.i29.po1[0] -> M.i28.pi0
    M.i28.po1 -> M.i36.pi5[0]
  }
  connections G1 {
    K.Aai32.po6[0] -> K.Aai32.pi5
    K.i35.po0[0] -> K.i35.pi2
    M.i36.po7 -> K.Aai32.pi5[1]
    M.i29.po1 -> M.i36.pi5
    K.i35.po7 -> M.i36.pi1[3]
    K.Aai32.po6[1] -> K.Aai32.pi5
    M.i36.po7[2] -> K.Aai32.pi8[0]
    M.i36.po2 -> M.i36.pi1[1]
    M.i36.po2[1] -> M.i36.pi6[4]
    K.i35.po0[1] -> K.i35.pi2[0]
    M.i29.po1[2] -> M.i36.pi5[0]
    K.Aai32.po3[0] -> M.i36.pi1[3]
    K.i35.po3[0] -> M.i36.pi6[3]
  }
  connections G2 {
    K.Aai32.po4 -> K.i35.pi2
    M.i36.po2 -> M.i36.pi1
  }
  connections G3 {

  }
  connections G4 {
    K.i35.po1[0] -> K.Aai32.pi2[0]
  }
  connections G5 {
    M.i36.po4 -> K.Aai32.pi5
    K.Aai32.po7 -> M.i36.pi6
  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      K.Aai32.ch3
      M.i36.ch7
      M.i36.ch0
    }
    packet Pk1 id 2 group 1 {
      M.i29.ch0
      M.i28.ch0
      M.i36.ch6
    }
    packet Pk2 group 2 {
      M.i36.ch3
      K.i35.ch4
      K.Aai32.ch4
    }
    packet Pk3 id 6 group 1 {
      M.i28.ch1
      K.Aai32.ch0
      K.i35.ch0
    }
    packet Pk4 group 3 {
      M.i36.ch2
      M.i36.ch1
      K.Aai32.ch1
    }
    packet Pk5 group 1 {
      K.Aai32.ch2
      M.i36.ch8
    }
  } omit {
    K.i35.ch1
    M.i36.ch4
    M.i29.ch1
    M.i36.ch5
    K.i35.ch3
    K.Aai32.ch3
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      M.i36.ch3
      K.Aai32.ch2
      K.i35.ch1
      M.i29.ch1
      M.i36.ch5
      K.Aai32.ch1
      M.i28.ch0
      K.i35.ch2
    }
    packet Pk1 id 2 group 3 {
      M.i36.ch1
      K.Aai32.ch4
      M.i28.ch1
      K.i35.ch3
      M.i36.ch6
      M.i36.ch8
      M.i36.ch4
      K.i35.ch0
    }
    packet Pk2 id 4 group 1 {
      M.i36.ch0
      M.i36.ch7
      M.i29.ch0
      K.i35.ch4
      M.i36.ch2
      K.Aai32.ch3
      K.Aai32.ch0
    }
  }
  telemetry packets PS2 {
    packet Pk0 group 0 {
      M.i36.ch7
    }
    packet Pk1 group 0 {
      K.i35.ch4
    }
    packet Pk2 id 4 group 2 {
      K.i35.ch0
    }
    packet Pk3 group 0 {
      M.i36.ch4
    }
    packet Pk4 group 3 {
      M.i36.ch8
    }
    packet Pk5 group 0 {
      M.i29.ch0
    }
    packet Pk6 group 2 {
      
    }
    packet Pk7 id 14 group 1 {
      
    }
    packet Pk8 group 2 {
      M.i29.ch0
    }
  } omit {
    M.i36.ch3
    M.i36.ch2
    M.i36.ch1
    K.i35.ch3
    K.Aai32.ch2
    M.i36.ch0
    M.i36.ch5
    K.i35.ch2
    K.Aai32.ch4
    M.i28.ch0
    M.i29.ch1
    K.Aai32.ch0
    K.Aai32.ch1
    K.Aai32.ch3
    K.i35.ch1
    M.i28.ch1
  }
  telemetry packets PS3 {
    packet Pk0 group 3 {
      K.i35.ch3
    }
    packet Pk1 group 0 {
      K.Aai32.ch1
      K.Aai32.ch1
    }
    packet Pk2 group 2 {
      M.i28.ch0
    }
    packet Pk3 group 0 {
      M.i29.ch1
    }
    packet Pk4 group 3 {
      M.i29.ch0
    }
    packet Pk5 group 1 {
      M.i36.ch0
    }
    packet Pk6 group 2 {
      M.i36.ch2
      M.i36.ch2
    }
    packet Pk7 group 3 {
      
    }
    packet Pk8 group 1 {
      
    }
  } omit {
    K.i35.ch1
    M.i36.ch8
    M.i36.ch4
    K.i35.ch2
    M.i28.ch1
    K.i35.ch4
    M.i36.ch3
    M.i36.ch1
    K.Aai32.ch2
    K.Aai32.ch0
    K.Aai32.ch3
    M.i36.ch6
    K.i35.ch0
    M.i36.ch5
    M.i36.ch7
    K.Aai32.ch4
    K.i35.ch3
  }
  telemetry packets PS4 {
    packet Pk0 group 3 {
      
    }
    packet Pk1 id 2 group 0 {
      
    }
    packet Pk2 group 1 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 group 2 {
      
    }
    packet Pk5 group 2 {
      
    }
    packet Pk6 id 12 group 1 {
      
    }
    packet Pk7 id 14 group 2 {
      
    }
    packet Pk8 id 16 group 3 {
      
    }
  } omit {
    M.i36.ch7
    M.i36.ch4
    K.Aai32.ch1
    K.i35.ch4
    K.Aai32.ch0
    K.i35.ch1
    M.i36.ch6
    M.i28.ch1
    M.i36.ch5
    M.i36.ch1
    M.i36.ch8
    M.i36.ch0
    K.i35.ch2
    M.i36.ch3
    K.i35.ch3
    K.Aai32.ch3
    K.Aai32.ch2
    M.i29.ch0
    M.i36.ch2
    K.i35.ch0
    K.Aai32.ch4
    M.i28.ch0
  }
}
}
module M {
module N {
instance i39: C26 base id 0xC0000 queue size 10 stack size 1024 priority 5
}
}
module M {
state machine SM17 {
  action a0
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
  initial enter S0
  choice C0 { if g0 enter C1 else enter C3 }
  choice C1 { if g1 enter C2 else enter S1 }
  choice C2 { if g1 enter C3 else do { a0, a0 } enter S0 }
  choice C3 { if g0 enter C4 else enter S8 }
  choice C4 { if g1 enter S0 else enter S3 }
  state S0 { on s7 enter S1
    on s0 if g0 enter C0 }
  state S1 { on s11 enter S2
    on s5 if g0 do { a0, a0 } enter S2
    on s4 if g1 enter S8
    on s1 if g1 enter C0
    on s6 do { a0 }
    initial enter Sub1
    state Sub1 }
  state S2 { on s10 enter S3 }
  state S3 { on s9 do { a0, a0 } enter S4 }
  state S4 { on s5 enter S5
    on s0 enter S5
    on s9 enter S1
    on s11 if g0 enter S0
    on s2 enter S5 }
  state S5 { on s1 enter S6
    on s9 if g1 enter S2
    on s5 enter S4
    on s7 do { a0 }
    on s3 enter C2 }
  state S6 { on s9 enter S7 }
  state S7 { on s11 enter S8
    on s7 enter S3
    on s4 if g1 enter C0
    on s2 enter S1
    on s10 enter S2 }
  state S8 { on s9 enter C0
    on s6 do { a0, a0 } enter S0
    on s0 enter S5
    on s5 enter S0 }
}
}
module M {
active component C23 {
  product get port productGetOut
  time get port timeGetOut
  product send port productSendOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  param set port prmSetOut
  text event port textEventOut
  command recv port cmdIn
  command resp port cmdResponseOut
  param get port prmGetOut
  telemetry port tlmOut
  product request port productRequestOut
  event port eventOut
  sync input port pi0: [6] M.P14
  guarded input port pi1: [6] BBP15
  output port po2: [6] BBP15
  sync input port pi3: [2] M.N.P16
  output port po4: [6] M.P13
  sync input port pi5: M.N.P16
  sync input port pi6: [6] BBP15
  output port po7: [3] M.P13
  sync input port pi8: M.P14
  async command NOP
  telemetry ch0: I64 id 0x0
  telemetry ch1: I64 id 0x3 update on change
  telemetry ch2: U64 id 0x6
  telemetry ch3: M.S4 id 0x9
  telemetry ch4: F32 id 0xC update on change
  telemetry ch5: U8 id 0xF
  telemetry ch6: F64 update on change
  telemetry ch7: I32 id 0x15 update on change
  telemetry ch8: U8 id 0x18 update on change
  event ev0(a0: U16, a1: S11) severity activity high id 0x0 format "e {} {}"
  event ev1(a0: U16) severity diagnostic id 0x3 format "e {}"
  event ev2(a0: I8) severity warning low format "e {}"
  event ev3(a0: U32, a1: S11) severity activity high format "e {} {}"
  event ev4(a0: M.S4) severity warning low id 0xC format "e {}"
  event ev5() severity warning low id 0xF format "e"
  event ev6() severity diagnostic id 0x12 format "e"
  guarded command cmd0(a0: U32)
  sync command cmd1(a0: K.S5)
  param prm0: U8 default 1
  param prm1: I32 default 1
  param prm2: U8 default 1
  param prm3: F32 default 1 id 0x9
  param prm4: U32 default 1 id 0xC
  param prm5: U32 default 1
  param prm6: I16 default 1
  param prm7: F32 default 1 id 0x15
  param prm8: U8 default 1 id 0x18
  product record rec0: K.S5
  product record rec1: U8 array id 0x3
  product record rec2: I16 array id 0x6
  product record rec3: U8 id 0x9
  product record rec4: M.S10
  product record rec5: K.S3
  product record rec6: K.S3
  product record rec7: I64 id 0x15
  product record rec8: K.S5 id 0x18
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5
  internal port ip0(a0: K.S3, a1: F64)
}
}
module M {
queued component C24 {
  command recv port cmdIn
  param get port prmGetOut
  time get port timeGetOut
  param set port prmSetOut
  event port eventOut
  product get port productGetOut
  product send port productSendOut
  telemetry port tlmOut
  command reg port cmdRegOut
  product request port productRequestOut
  text event port textEventOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  event ev8(a0: K.S3, a1: K.S9) severity activity high format "e {} {}"
  param prm2: U32 default 1
  async input port pi4: [3] M.P13
  async input port pi1: M.N.P16
  product record rec1: U8
  output port po7: [2] M.P14
  product container cont2
  product container cont4
  product container cont1
  param prm3: I64 default 1
  sync command cmd2()
  sync command cmd5(a0: M.BBT8, a1: K.S3)
  output port po8: [1] M.P14
  sync input port pi6: M.N.P16
  output port po0: [2] BBP15
  product container cont3
  sync input port pi3: M.P14
  product record rec6: K.S3 array
  product container cont0
  product container cont7
  event ev4(a0: M.BBT8) severity warning low format "e {}"
  product container cont5
  sync command cmd1()
  event ev0(a0: string size 31, a1: M.S4) severity warning low format "e {} {}"
  event ev2(a0: U32, a1: I8) severity diagnostic format "e {} {}"
  event ev7() severity diagnostic format "e"
  product record rec5: M.S10
  product record rec3: M.T12 array
  product container cont8
  event ev1(a0: M.BBT8, a1: S11) severity warning low format "e {} {}"
  state machine instance smi0: M.SM18
  product record rec2: M.T12
  product container cont6
  output port po5: M.N.P16
  event ev3(a0: I8) severity activity high format "e {}"
  guarded command cmd0()
  event ev5(a0: M.T12, a1: S11) severity diagnostic format "e {} {}"
  param prm1: I16 default 1
  guarded command cmd4()
  output port po2: BBP15
  product record rec4: S11
  product record rec0: K.S9
  param prm4: F64 default 1
  event ev6(a0: I8, a1: K.S3) severity warning low format "e {} {}"
  guarded command cmd3(a0: K.S9)
  param prm0: I8 default 1
}
}
module K {
instance Aai32: C26 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module M {
type BBT8 = string
}
module K {
instance i35: C26 base id 0x80000 queue size 10 stack size 1024 priority 5
}
include "inc.fppi"
active component C22 {
  product send port productSendOut
  telemetry port tlmOut
  product request port productRequestOut
  param get port prmGetOut
  param set port prmSetOut
  event port eventOut
  time get port timeGetOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  text event port textEventOut
  sync product recv port productRecvIn
  product get port productGetOut
  command recv port cmdIn
  output port po0: [6] M.P14
  guarded input port pi1: [2] M.N.P16
  output port po2: [6] M.P14
  output port po3: [6] M.N.P16
  async command NOP
  telemetry ch0: F32
  telemetry ch1: K.S3 id 0x3 update on change
  telemetry ch2: M.S10 id 0x6 update on change
  telemetry ch3: M.BBT8 id 0x9 update on change
  telemetry ch4: K.S3
  telemetry ch5: U64 update on change
  telemetry ch6: U32 id 0x12
  telemetry ch7: I16 id 0x15
  telemetry ch8: U8 id 0x18
  event ev0(a0: K.S9) severity warning low format "e {}"
  sync command cmd0()
  guarded command cmd1(a0: K.S3)
  guarded command cmd2(a0: I32, a1: K.S9)
  sync command cmd3()
  guarded command cmd4(a0: U8)
  sync command cmd5(a0: I32)
  guarded command cmd6()
  param prm0: U8 default 1 id 0x0
  param prm1: I8 default 1 id 0x3
  param prm2: U32 default 1
  param prm3: F32 default 1 id 0x9
  param prm4: I16 default 1 id 0xC
  param prm5: U16 default 1 id 0xF
  param prm6: U32 default 1 id 0x12
  product record rec0: M.S4 id 0x0
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  internal port ip0()
  internal port ip1(a0: U64)
  internal port ip2(a0: U32, a1: K.S3)
  internal port ip3(a0: string size 23, a1: F64)
  internal port ip4(a0: F64)
}
module K {
dictionary struct S5 { f2: I32, f1: M.S4, f6: F32, f5: bool, f3: K.S3, f8: I16, f0: I64, f4: [2] M.S4, f7: M.S4 }
}
module M {
instance i34: M.C24 base id 0x70000 queue size 10
}
module M {
instance i29: M.C25 base id 0x20000 queue size 10
}
module K {
instance i30: M.C23 base id 0x30000 queue size 10 stack size 1024 priority 5
}
constant c2 = 1
module M {
topology Top40 {
  instance M.i33
  instance M.i28
  instance K.i35
  instance M.i34
  instance M.Aai37
  instance M.i38
  instance M.i31
  instance M.i36
  instance M.N.i39
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
}
}
port BBP15(a0: U16, a1: M.T12, a2: S11)
module M {
queued component C25 {
  command reg port cmdRegOut
  param set port prmSetOut
  product send port productSendOut
  command recv port cmdIn
  command resp port cmdResponseOut
  telemetry port tlmOut
  text event port textEventOut
  product request port productRequestOut
  product get port productGetOut
  param get port prmGetOut
  sync product recv port productRecvIn
  event port eventOut
  time get port timeGetOut
  async input port pi0: [3] M.N.P16
  output port po1: [3] M.N.P16
  telemetry ch0: S11 update on change
  telemetry ch1: F32 update on change
  async command cmd0(a0: I8)
  async command cmd1()
  guarded command cmd2(a0: M.S10)
  guarded command cmd3()
  sync command cmd4(a0: M.T12)
  async command cmd5(a0: M.S4)
  async command cmd6(a0: K.S3)
  guarded command cmd7()
  guarded command cmd8(a0: I64)
  param prm0: I32 default 1 id 0x0
  param prm1: F64 default 1 id 0x3
  param prm2: F64 default 1 id 0x6
  param prm3: U8 default 1 id 0x9
  param prm4: F64 default 1
  product record rec0: K.S5
  product record rec1: bool id 0x3
  product record rec2: M.S10 id 0x6
  product record rec3: string
  product record rec4: I32 array id 0xC
  product record rec5: string array id 0xF
  product record rec6: bool id 0x12
  product record rec7: M.T12 id 0x15
  product record rec8: I8 id 0x18
  product record rec9: K.S3
  product record rec10: U16 array id 0x1E
  product record rec11: K.S3 id 0x21
  product record rec12: M.BBT8
  product record rec13: M.T12 id 0x27
  product record rec14: I64 id 0x2A
  product record rec15: U16
  product record rec16: F64 id 0x30
  product record rec17: string size 7 id 0x33
  product record rec18: M.S4
  product record rec19: K.S3 id 0x39
  product record rec20: M.S4 id 0x3C
  product record rec21: U16
  product record rec22: I8 array
  product record rec23: K.S5 id 0x45
  product record rec24: M.S10 array id 0x48
  product record rec25: K.S3
  product record rec26: M.BBT8 array id 0x4E
  product record rec27: M.S10
  product record rec28: M.S10 id 0x54
  product record rec29: K.S9 array id 0x57
  product record rec30: K.S5 id 0x5A
  product record rec31: K.S3 array id 0x5D
  product record rec32: I32 id 0x60
  product record rec33: S11 array
  product container cont0
  internal port ip0(a0: M.T12)
  internal port ip1(a0: I32, a1: F32)
  internal port ip2()
  internal port ip3(a0: K.S3, a1: bool)
  internal port ip4(a0: I32, a1: U8)
  state machine instance smi0: SM21
  state machine instance smi1: M.SM18
  state machine instance smi2: M.SM17
  state machine instance smi3: M.SM17
  state machine instance smi4: M.SM17
}
}
