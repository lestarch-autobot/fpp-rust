constant c4 = 3
module M {
queued component C31 {
  sync product recv port productRecvIn
  param get port prmGetOut
  product request port productRequestOut
  text event port textEventOut
  product send port productSendOut
  telemetry port tlmOut
  command reg port cmdRegOut
  event port eventOut
  time get port timeGetOut
  command resp port cmdResponseOut
  product get port productGetOut
  command recv port cmdIn
  param set port prmSetOut
  async input port pi0: M.N.P25
  guarded input port pi1: [1] M.P23
  guarded input port pi2: [2] M.P23
  output port po3: [6] M.P24
  output port po4: [6] M.N.P25
  async input port pi5: [6] M.P24
  sync input port pi6: M.P24
  async input port pi7: [6] M.P24
  output port po8: [2] M.P23
  output port po9: [3] M.N.P25
  output port po10: M.N.P25
  sync input port pi11: [2] M.N.P25
  guarded input port pi12: [2] M.P23
  output port po13: [2] M.N.P25
  guarded input port pi14: M.N.P25
  output port po15: M.N.P25
  guarded input port pi16: [6] M.P23
  sync input port pi17: [3] M.N.P25
  guarded input port pi18: M.N.P25
  output port po19: [1] M.N.P25
  output port po20: [2] M.P23
  output port po21: [2] M.P24
  output port po22: [2] M.P24
  sync input port pi23: [3] M.N.P25
  async input port pi24: [3] M.P23
  async input port pi25: M.P23
  sync input port pi26: [3] M.P24
  output port po27: [3] M.P23
  output port po28: M.N.P25
  output port po29: [3] M.P23
  output port po30: [3] M.P23
  guarded input port pi31: [6] M.N.P25
  sync input port pi32: [3] M.N.P25
  import If28
  telemetry ch0: K.S10
  telemetry ch1: I32 id 0x3 update on change
  telemetry ch2: I8 id 0x6
  event ev0(a0: M.N.S3) severity activity high format "e {}"
  event ev1() severity activity high id 0x3 format "e"
  event ev2(a0: M.N.S3) severity warning low format "e {}"
  event ev3() severity warning low format "e"
  event ev4() severity warning low id 0xC format "e"
  event ev5() severity diagnostic id 0xF format "e"
  event ev6() severity warning low format "e"
  event ev7() severity diagnostic id 0x15 format "e"
  event ev8() severity diagnostic id 0x18 format "e"
  sync command cmd0(a0: K.S10)
  async command cmd1()
  async command cmd2(a0: K.A8)
  sync command cmd3(a0: M.E16)
  guarded command cmd4(a0: M.E16)
  async command cmd5()
  sync command cmd6()
  async command cmd7(a0: M.N.T19, a1: K.S10)
  guarded command cmd8()
  param prm0: I8 default 1
  param prm1: U8 default 1
  param prm2: U32 default 1
  param prm3: U64 default 1 id 0x9
  param prm4: I32 default 1
  product record rec0: U64 id 0x0
  product record rec1: F32 array id 0x3
  product record rec2: K.S10
  product record rec3: I32
  product record rec4: U32 id 0xC
  product record rec5: K.S10 array id 0xF
  product container cont0 id 0x0
  internal port ip0()
  state machine instance smi0: M.SM26
  state machine instance smi1: M.SM26
  state machine instance smi2: K.SM27
  state machine instance smi3: M.SM26
  state machine instance smi4: M.SM26
  state machine instance smi5: K.SM27
}
}
module M {
state machine SM26 {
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
  initial enter S0
  state S0 { on s30 enter S1
    on s20 enter S3
    on s4 do { a0, a0 } enter S0
    on s17 enter S2 }
  state S1 { on s26 do { a0 } enter S2
    on s1 do { a0, a0 } enter S2
    on s30 enter S1 }
  state S2 { on s27 enter S3
    on s24 if g0 enter S3
    on s2 do { a0 }
    on s10 if g0 enter S4
    on s19 if g0 enter S4
    initial enter Sub2
    state Sub2 }
  state S3 { on s20 enter S4
    initial enter Sub3
    state Sub3 }
  state S4 { on s10 do { a0 }
    on s26 enter S4
    on s2 do { a0 }
    on s16 if g0 enter S1
    on s24 do { a0 }
    on s1 enter S0 }
}
}
module K {
constant c21 = [0, 1]
}
module M {
module N {
constant c5 = 51
}
}
module M {
deployment topology BBTop39 {
  instance M.N.i35
  instance M.i38
  instance M.i34
  instance M.N.i36
  instance K.i37
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  connections G0 {
    M.N.i36.po15 -> K.i37.x0i9
    M.i34.po22[0] -> K.i37.x0i30
    M.i38.po0 -> M.i34.pi27[1]
    M.N.i35.x0o31 -> K.i37.x0i12[1]
    M.N.i35.x0o25 -> M.N.i35.pi5
    M.N.i36.po29 -> K.i37.x0i19
    M.i34.po12[0] -> K.i37.x0i30[3]
    M.N.i35.x0o1 -> M.i34.pi16
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      K.i37.ch1
      M.N.i35.ch5
    }
    packet Pk1 group 2 {
      K.i37.ch26
      M.N.i35.ch7
      K.i37.ch26
    }
    packet Pk2 group 3 {
      K.i37.ch19
      K.i37.ch2
    }
    packet Pk3 group 0 {
      M.N.i35.ch10
      K.i37.ch7
    }
    packet Pk4 id 8 group 0 {
      K.i37.ch9
      K.i37.ch15
    }
    packet Pk5 id 10 group 0 {
      K.i37.ch31
      M.i38.ch0
    }
    packet Pk6 id 12 group 2 {
      M.N.i35.ch12
      M.N.i35.ch1
    }
    packet Pk7 id 14 group 1 {
      M.N.i35.ch21
      M.N.i35.ch28
    }
    packet Pk8 id 16 group 1 {
      M.N.i35.ch20
      K.i37.ch21
    }
    packet Pk9 group 0 {
      K.i37.ch23
    }
    packet Pk10 id 20 group 1 {
      M.N.i35.ch11
    }
    packet Pk11 id 22 group 0 {
      M.N.i35.ch6
    }
    packet Pk12 id 24 group 3 {
      M.N.i35.ch9
    }
    packet Pk13 id 26 group 3 {
      K.i37.ch29
    }
    packet Pk14 id 28 group 3 {
      M.i38.ch3
      M.i38.ch3
    }
    packet Pk15 id 30 group 0 {
      K.i37.ch13
    }
    packet Pk16 id 32 group 1 {
      M.N.i35.ch13
    }
  } omit {
    M.N.i35.ch29
    M.N.i35.ch23
    M.N.i35.ch31
    M.N.i35.ch27
    M.N.i35.ch17
    K.i37.ch18
    M.N.i35.ch14
    M.N.i35.ch30
    M.N.i35.ch18
    M.N.i35.ch22
    K.i37.ch24
    M.i38.ch5
    M.N.i35.ch16
    M.N.i35.ch0
    K.i37.ch27
    K.i37.ch17
    K.i37.ch5
    M.N.i35.ch24
    K.i37.ch4
    K.i37.ch3
    K.i37.ch22
    M.N.i35.ch8
    K.i37.ch12
    M.N.i35.ch2
    K.i37.ch28
    M.i38.ch1
    M.N.i35.ch19
    M.i38.ch4
    K.i37.ch14
    K.i37.ch8
    K.i37.ch10
    K.i37.ch11
    M.N.i35.ch4
    M.N.i35.ch25
    K.i37.ch25
    K.i37.ch6
    K.i37.ch0
    M.N.i35.ch32
    M.N.i35.ch3
    M.N.i35.ch15
    K.i37.ch30
    K.i37.ch20
    K.i37.ch16
    M.N.i35.ch26
    M.i38.ch2
    K.i37.ch32
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 3 {
      K.i37.ch27
    }
    packet Pk1 id 2 group 0 {
      K.i37.ch17
    }
    packet Pk2 group 0 {
      K.i37.ch8
    }
    packet Pk3 group 1 {
      K.i37.ch1
    }
    packet Pk4 id 8 group 1 {
      M.N.i35.ch6
      M.N.i35.ch6
    }
    packet Pk5 group 3 {
      
    }
    packet Pk6 group 1 {
      
    }
    packet Pk7 group 2 {
      
    }
    packet Pk8 id 16 group 0 {
      
    }
    packet Pk9 id 18 group 0 {
      
    }
    packet Pk10 id 20 group 1 {
      
    }
    packet Pk11 id 22 group 1 {
      
    }
    packet Pk12 id 24 group 3 {
      
    }
    packet Pk13 id 26 group 1 {
      
    }
    packet Pk14 id 28 group 1 {
      
    }
    packet Pk15 group 1 {
      
    }
    packet Pk16 group 2 {
      
    }
    packet Pk17 group 3 {
      
    }
    packet Pk18 id 36 group 2 {
      
    }
    packet Pk19 id 38 group 0 {
      
    }
    packet Pk20 id 40 group 3 {
      
    }
    packet Pk21 group 3 {
      
    }
    packet Pk22 group 1 {
      
    }
    packet Pk23 id 46 group 3 {
      
    }
    packet Pk24 group 3 {
      
    }
    packet Pk25 group 2 {
      
    }
    packet Pk26 group 0 {
      K.i37.ch1
    }
    packet Pk27 group 2 {
      
    }
    packet Pk28 id 56 group 2 {
      
    }
    packet Pk29 id 58 group 1 {
      
    }
    packet Pk30 group 3 {
      K.i37.ch8
    }
    packet Pk31 id 62 group 2 {
      
    }
    packet Pk32 id 64 group 1 {
      
    }
  } omit {
    M.N.i35.ch19
    K.i37.ch23
    M.N.i35.ch31
    M.N.i35.ch8
    K.i37.ch0
    K.i37.ch10
    K.i37.ch30
    K.i37.ch22
    K.i37.ch20
    M.N.i35.ch11
    K.i37.ch5
    M.N.i35.ch17
    M.N.i35.ch16
    M.N.i35.ch29
    K.i37.ch32
    K.i37.ch21
    K.i37.ch24
    K.i37.ch6
    M.N.i35.ch14
    K.i37.ch4
    K.i37.ch15
    K.i37.ch9
    M.i38.ch2
    M.i38.ch1
    K.i37.ch29
    M.i38.ch3
    M.N.i35.ch1
    K.i37.ch2
    M.N.i35.ch3
    M.i38.ch0
    M.i38.ch5
    K.i37.ch7
    M.N.i35.ch12
    M.N.i35.ch9
    K.i37.ch26
    M.N.i35.ch32
    K.i37.ch25
    M.N.i35.ch24
    M.N.i35.ch30
    K.i37.ch3
    M.N.i35.ch23
    M.N.i35.ch2
    M.N.i35.ch4
    M.N.i35.ch5
    K.i37.ch16
    M.N.i35.ch13
    M.N.i35.ch25
    M.N.i35.ch22
    K.i37.ch19
    M.N.i35.ch7
    K.i37.ch12
    M.N.i35.ch15
    M.N.i35.ch21
    M.N.i35.ch27
    M.i38.ch4
    M.N.i35.ch26
    K.i37.ch28
    M.N.i35.ch0
    K.i37.ch11
    K.i37.ch31
    K.i37.ch14
    M.N.i35.ch10
    K.i37.ch13
    M.N.i35.ch28
    M.N.i35.ch18
    M.N.i35.ch20
    K.i37.ch18
  }
  telemetry packets PS2 {
    packet Pk0 group 0 {
      M.N.i35.ch31
      K.i37.ch14
      K.i37.ch15
      M.N.i35.ch0
      K.i37.ch22
      M.N.i35.ch30
      M.N.i35.ch5
      M.N.i35.ch26
      K.i37.ch8
      M.N.i35.ch25
      K.i37.ch5
      M.N.i35.ch17
      M.N.i35.ch20
      M.N.i35.ch3
      M.N.i35.ch14
    }
    packet Pk1 id 2 group 0 {
      M.i38.ch0
      K.i37.ch20
      K.i37.ch3
      M.i38.ch4
      K.i37.ch0
      K.i37.ch23
      K.i37.ch32
      M.N.i35.ch13
      K.i37.ch1
      K.i37.ch12
      M.N.i35.ch29
      K.i37.ch4
      M.N.i35.ch11
      M.N.i35.ch9
      K.i37.ch13
      K.i37.ch0
    }
    packet Pk2 id 4 group 0 {
      M.N.i35.ch1
      M.N.i35.ch32
      M.N.i35.ch22
      M.N.i35.ch27
      M.N.i35.ch16
      M.N.i35.ch23
      K.i37.ch27
      M.N.i35.ch2
      M.N.i35.ch21
      M.i38.ch3
      M.N.i35.ch6
      K.i37.ch21
      K.i37.ch30
      M.N.i35.ch10
    }
    packet Pk3 group 2 {
      K.i37.ch28
      K.i37.ch11
      K.i37.ch26
      M.i38.ch1
      K.i37.ch9
      M.N.i35.ch8
      M.N.i35.ch7
      M.N.i35.ch15
      M.N.i35.ch12
      K.i37.ch7
      M.N.i35.ch28
      M.N.i35.ch19
      K.i37.ch25
      K.i37.ch19
    }
    packet Pk4 id 8 group 1 {
      M.i38.ch2
      K.i37.ch31
      K.i37.ch18
      K.i37.ch17
      K.i37.ch16
      M.N.i35.ch24
      K.i37.ch29
      K.i37.ch2
      K.i37.ch6
      K.i37.ch10
      M.N.i35.ch18
      M.i38.ch5
      K.i37.ch24
      M.N.i35.ch4
    }
  }
  telemetry packets PS3 {
    packet Pk0 group 1 {
      K.i37.ch15
    }
    packet Pk1 group 0 {
      K.i37.ch27
    }
    packet Pk2 group 2 {
      K.i37.ch25
    }
    packet Pk3 group 3 {
      M.N.i35.ch30
    }
    packet Pk4 id 8 group 2 {
      M.N.i35.ch4
    }
    packet Pk5 id 10 group 3 {
      M.N.i35.ch20
    }
    packet Pk6 group 1 {
      M.N.i35.ch31
    }
    packet Pk7 id 14 group 3 {
      M.N.i35.ch23
    }
    packet Pk8 id 16 group 3 {
      K.i37.ch31
    }
    packet Pk9 group 1 {
      M.N.i35.ch17
    }
    packet Pk10 group 0 {
      
    }
    packet Pk11 group 2 {
      
    }
    packet Pk12 id 24 group 0 {
      M.N.i35.ch4
    }
    packet Pk13 id 26 group 1 {
      
    }
    packet Pk14 id 28 group 3 {
      
    }
    packet Pk15 id 30 group 0 {
      
    }
    packet Pk16 group 1 {
      
    }
    packet Pk17 id 34 group 1 {
      
    }
    packet Pk18 group 2 {
      K.i37.ch31
    }
    packet Pk19 id 38 group 3 {
      
    }
    packet Pk20 group 1 {
      K.i37.ch31
    }
    packet Pk21 group 1 {
      
    }
    packet Pk22 id 44 group 3 {
      
    }
    packet Pk23 id 46 group 2 {
      M.N.i35.ch30
    }
    packet Pk24 group 0 {
      
    }
    packet Pk25 id 50 group 3 {
      
    }
    packet Pk26 group 3 {
      
    }
    packet Pk27 group 1 {
      
    }
    packet Pk28 id 56 group 0 {
      
    }
    packet Pk29 group 2 {
      
    }
    packet Pk30 id 60 group 1 {
      
    }
    packet Pk31 group 3 {
      
    }
    packet Pk32 id 64 group 0 {
      
    }
  } omit {
    M.N.i35.ch29
    K.i37.ch7
    M.i38.ch5
    M.N.i35.ch15
    M.i38.ch1
    M.i38.ch3
    M.N.i35.ch9
    M.N.i35.ch11
    K.i37.ch14
    K.i37.ch18
    K.i37.ch20
    M.N.i35.ch27
    K.i37.ch23
    M.N.i35.ch21
    K.i37.ch9
    M.i38.ch0
    M.N.i35.ch16
    K.i37.ch24
    K.i37.ch2
    K.i37.ch1
    M.N.i35.ch19
    M.N.i35.ch14
    K.i37.ch5
    M.N.i35.ch26
    M.N.i35.ch25
    K.i37.ch0
    K.i37.ch28
    K.i37.ch29
    M.N.i35.ch12
    K.i37.ch12
    K.i37.ch22
    K.i37.ch3
    M.N.i35.ch28
    M.N.i35.ch22
    K.i37.ch19
    K.i37.ch17
    M.N.i35.ch3
    M.N.i35.ch6
    K.i37.ch4
    K.i37.ch21
    K.i37.ch6
    K.i37.ch32
    M.i38.ch2
    M.N.i35.ch18
    K.i37.ch10
    K.i37.ch30
    M.N.i35.ch2
    M.N.i35.ch32
    M.N.i35.ch13
    K.i37.ch26
    M.N.i35.ch10
    M.N.i35.ch7
    M.N.i35.ch0
    M.N.i35.ch24
    K.i37.ch16
    M.N.i35.ch8
    K.i37.ch8
    M.N.i35.ch1
    K.i37.ch11
    K.i37.ch13
    M.N.i35.ch5
    M.i38.ch4
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 2 {
      M.N.i35.ch21
    }
    packet Pk1 id 2 group 3 {
      M.N.i35.ch4
    }
    packet Pk2 group 1 {
      K.i37.ch19
    }
    packet Pk3 group 0 {
      K.i37.ch7
    }
    packet Pk4 group 0 {
      K.i37.ch20
    }
    packet Pk5 id 10 group 3 {
      M.N.i35.ch29
    }
    packet Pk6 group 0 {
      K.i37.ch2
    }
    packet Pk7 group 2 {
      M.N.i35.ch13
      M.N.i35.ch13
    }
    packet Pk8 group 2 {
      M.N.i35.ch24
    }
    packet Pk9 group 1 {
      K.i37.ch12
    }
    packet Pk10 group 2 {
      K.i37.ch6
    }
    packet Pk11 id 22 group 0 {
      M.N.i35.ch5
      M.N.i35.ch5
    }
    packet Pk12 group 3 {
      K.i37.ch10
    }
    packet Pk13 group 3 {
      M.N.i35.ch25
    }
    packet Pk14 group 3 {
      M.N.i35.ch26
    }
    packet Pk15 group 1 {
      K.i37.ch11
    }
    packet Pk16 id 32 group 2 {
      K.i37.ch1
      K.i37.ch1
    }
    packet Pk17 id 34 group 2 {
      M.N.i35.ch6
    }
    packet Pk18 id 36 group 3 {
      
    }
    packet Pk19 id 38 group 1 {
      
    }
    packet Pk20 id 40 group 0 {
      
    }
    packet Pk21 id 42 group 1 {
      M.N.i35.ch24
    }
    packet Pk22 id 44 group 2 {
      
    }
    packet Pk23 group 3 {
      
    }
    packet Pk24 group 2 {
      
    }
    packet Pk25 group 0 {
      
    }
    packet Pk26 id 52 group 3 {
      M.N.i35.ch29
    }
    packet Pk27 id 54 group 0 {
      
    }
    packet Pk28 id 56 group 2 {
      
    }
    packet Pk29 id 58 group 3 {
      
    }
    packet Pk30 group 3 {
      
    }
    packet Pk31 group 2 {
      
    }
    packet Pk32 group 0 {
      
    }
  } omit {
    K.i37.ch9
    K.i37.ch0
    M.N.i35.ch31
    K.i37.ch25
    M.N.i35.ch9
    K.i37.ch14
    M.i38.ch4
    M.N.i35.ch1
    M.N.i35.ch32
    M.N.i35.ch18
    M.N.i35.ch16
    K.i37.ch30
    M.N.i35.ch19
    M.N.i35.ch2
    K.i37.ch3
    M.N.i35.ch14
    K.i37.ch15
    M.i38.ch3
    K.i37.ch4
    K.i37.ch27
    M.i38.ch1
    M.i38.ch5
    M.N.i35.ch27
    K.i37.ch17
    M.N.i35.ch0
    K.i37.ch29
    M.N.i35.ch15
    K.i37.ch13
    M.N.i35.ch11
    K.i37.ch24
    K.i37.ch5
    M.N.i35.ch20
    K.i37.ch31
    K.i37.ch21
    M.N.i35.ch3
    M.N.i35.ch12
    K.i37.ch8
    M.N.i35.ch7
    M.N.i35.ch28
    M.N.i35.ch23
    K.i37.ch28
    M.i38.ch0
    M.N.i35.ch8
    M.N.i35.ch10
    M.N.i35.ch22
    K.i37.ch32
    K.i37.ch26
    M.N.i35.ch17
    M.N.i35.ch30
    K.i37.ch23
    K.i37.ch18
    K.i37.ch16
    M.i38.ch2
    K.i37.ch22
  }
}
}
include "inc.fppi"
module M {
constant c13 = 40
}
dictionary constant Aac1 = 2
module K {
dictionary struct S10 { f7: F64, f5: F64, f8: I64, f3: I64, f4: I8, f1: F64, f2: F64, f6: I32, f0: I8 }
}
module K {
queued component C30 {
  command recv port cmdIn
  event port eventOut
  text event port textEventOut
  param set port prmSetOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  product send port productSendOut
  product get port productGetOut
  command reg port cmdRegOut
  param get port prmGetOut
  telemetry port tlmOut
  product request port productRequestOut
  time get port timeGetOut
  event ev7() severity diagnostic format "e"
  product record rec0: I64
  internal port ip1(a0: M.N.S3)
  event ev9(a0: M.A11, a1: F32) severity diagnostic format "e {} {}"
  telemetry ch0: U64 update on change
  internal port ip8(a0: M.A11, a1: T18)
  internal port ip5()
  event ev4(a0: I64) severity activity high format "e {}"
  event ev3(a0: K.A8, a1: T18) severity diagnostic format "e {} {}"
  event ev13(a0: K.A8) severity warning low format "e {}"
  product container cont1
  product record rec5: K.A8
  sync command cmd1()
  event ev6(a0: I32) severity diagnostic format "e {}"
  event ev11() severity diagnostic format "e"
  param prm2: I32 default 1
  event ev0() severity warning low format "e"
  event ev12(a0: T18) severity diagnostic format "e {}"
  param prm1: F32 default 1
  event ev2(a0: M.A11, a1: bool) severity activity high format "e {} {}"
  product container cont2
  internal port ip6(a0: I16)
  product record rec1: M.A11
  output port po1: M.N.P25
  event ev14(a0: F64) severity diagnostic format "e {}"
  product record rec3: M.N.T19 array
  event ev16(a0: M.N.T19) severity warning low format "e {}"
  event ev8(a0: I16) severity activity high format "e {}"
  param prm3: F32 default 1
  async input port pi0: [3] M.P24
  guarded command cmd0(a0: bool, a1: F32)
  product container cont0
  output port po2: [6] M.N.P25
  event ev1() severity diagnostic format "e"
  internal port ip0()
  internal port ip3()
  event ev15() severity warning low format "e"
  internal port ip7()
  product record rec2: T18 array
  param prm4: I32 default 1
  internal port ip4(a0: M.A11, a1: U16)
  event ev10(a0: M.E16) severity diagnostic format "e {}"
  product record rec4: M.A11 array
  param prm0: F32 default 1
  internal port ip2(a0: M.A11)
  event ev5(a0: M.N.S3) severity warning low format "e {}"
}
}
module M {
module N {
struct S3 { f20: [1] I32, f14: U64, f0: I32, f21: F32, f31: U64, f19: I64, f16: U8, f2: I16, f3: U16, f25: F64, f29: U16, f1: U16, f5: F64, f8: U64, f12: [3] I8, f11: U64, f15: U8, f7: [1] F64, f4: I8, f26: I64, f10: U16, f22: U16, f17: I16, f18: I16, f9: I64, f27: [3] I32, f23: I8, f32: U32, f30: I16, f28: U16, f24: U16, f13: I32, f6: F64 }
}
}
module K {
instance i37: M.C32 base id 0x40000 queue size 10 stack size 1024 priority 5
}
module M {
queued component C33 {
  product get port productGetOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  param get port prmGetOut
  text event port textEventOut
  command reg port cmdRegOut
  telemetry port tlmOut
  command recv port cmdIn
  product request port productRequestOut
  event port eventOut
  param set port prmSetOut
  product send port productSendOut
  time get port timeGetOut
  guarded command cmd7()
  sync command cmd0(a0: M.E16, a1: M.N.T19)
  guarded command cmd2(a0: I32, a1: U64)
  output port po30: M.N.P25
  param prm11: I32 default 1
  sync input port pi17: M.P23
  guarded command cmd8(a0: I16, a1: U32)
  product container cont27
  output port po22: [2] M.N.P25
  product container cont20
  product container cont13
  output port po14: M.P24
  output port po12: [2] M.N.P25
  output port po2: [6] M.P24
  output port po8: [3] M.P24
  guarded input port pi0: [6] M.N.P25
  async command cmd3(a0: K.S10)
  product container cont26
  product container cont31
  product container cont11
  product record rec3: F32
  product container cont8
  product container cont0
  product container cont15
  product container cont10
  product container cont14
  product container cont17
  param prm7: I8 default 1
  async input port pi4: M.P24
  output port po21: [3] M.P24
  guarded command cmd6()
  sync input port pi27: [6] M.N.P25
  product record rec8: U8
  param prm9: U8 default 1
  param prm5: U64 default 1
  sync command cmd5(a0: K.S10)
  param prm3: U8 default 1
  sync input port pi23: [2] M.P23
  async command cmd1(a0: K.A8, a1: string size 4)
  product container cont9
  product container cont16
  product container cont4
  async input port pi26: [3] M.P23
  product container cont3
  product record rec0: bool array
  sync input port pi1: [1] M.P24
  param prm1: U64 default 1
  product container cont2
  output port po29: [2] M.N.P25
  guarded command cmd4()
  param prm4: I8 default 1
  output port po3: [3] M.P24
  product container cont7
  param prm8: F64 default 1
  product container cont23
  param prm0: U8 default 1
  event ev2() severity activity high format "e"
  param prm2: U8 default 1
  output port po24: [3] M.N.P25
  guarded input port pi9: [6] M.P24
  product record rec4: U8 array
  product record rec1: I16
  output port po6: [2] M.N.P25
  async input port pi7: M.P24
  product container cont5
  async input port pi16: M.P24
  product container cont18
  product container cont21
  product record rec7: I64
  guarded input port pi10: M.P23
  product container cont1
  product container cont29
  product record rec2: K.S15
  output port po31: [6] M.N.P25
  guarded input port pi32: [3] M.P24
  output port po15: M.N.P25
  async input port pi28: [2] M.P24
  output port po11: M.N.P25
  event ev0(a0: M.N.S3) severity activity high format "e {}"
  product container cont6
  product container cont24
  output port po19: M.P23
  product container cont28
  product container cont19
  product container cont22
  guarded input port pi13: [1] M.P23
  output port po5: M.N.P25
  output port po18: [3] M.P23
  product record rec5: U32
  param prm6: U8 default 1
  product record rec6: M.N.S3
  output port po25: M.N.P25
  event ev1(a0: K.S15, a1: T18) severity warning low format "e {} {}"
  product container cont12
  output port po20: [1] M.P23
  product container cont30
  product container cont25
  product container cont32
  param prm10: F32 default 1
}
}
module K {
struct S15 { f5: U32, f26: I16, f19: [3] U16, f28: U8, f9: I8, f21: string, f14: I64, f4: I8, f6: I32, f23: U32, f24: I8, f15: [1] F64, f18: [3] I32, f32: [2] U16, f10: M.N.S3, f13: U32, f16: K.S10, f25: F32, f3: I16, f12: I8, f29: K.S10, f17: M.N.S3, f7: U16, f20: U8, f31: U16, f11: U32, f8: U16, f2: U8, f27: F64, f1: U32, f30: I64, f22: I64, f0: I8 }
}
module M {
array A11 = [c7 + 1] I32
}
module M {
dictionary constant c12 = 5
}
module M {
constant Aac17 = M.E16.K12
}
module M {
array A6 = [2] string size 20
}
module M {
module N {
deployment topology Top43 {
  instance M.N.i35
  instance M.i38
  instance M.N.i36
  import Top40
  import K.Top42
  instance K.i37
  instance M.i34
  connections G0 {
    M.N.i36.po14[0] -> K.i37.x0i8
    M.N.i36.po19 -> M.N.i35.x0i23[0]
    M.i38.po0 -> K.i37.pi1[0]
  }
  connections G1 {
    K.i37.po9[0] -> K.i37.x0i12
    M.N.i36.po30 -> M.N.i35.pi7
    M.i34.po5 -> M.i34.pi0[1]
    K.i37.x0o4 -> K.i37.x0i18[0]
    M.i34.po19 -> M.i34.pi13
    M.N.i35.po4[0] -> M.N.i35.pi5[2]
    M.N.i36.po8 -> M.i34.pi7
    M.N.i36.po18[0] -> M.N.i36.pi17[0]
    M.i34.po30 -> K.i37.x0i30
    M.i34.po21[0] -> K.i37.x0i33[0]
    M.N.i35.x0o24 -> M.N.i35.pi5
    M.i34.po6[0] -> K.i37.x0i19[1]
    K.i37.x0o26 -> M.N.i35.x0i30
    M.i34.po29[0] -> K.i37.x0i30
    K.i37.po9 -> M.i34.pi13
    M.N.i36.po24 -> M.i34.pi27[5]
    M.N.i36.po31 -> M.i34.pi0
    M.N.i36.po20 -> M.N.i36.pi23
    M.i34.po22 -> M.i34.pi27
    M.N.i35.x0o4[0] -> K.i37.x0i33[0]
    M.i34.po22[1] -> K.i37.x0i10
    K.i37.x0o16[0] -> M.i34.pi26
    M.N.i35.x0o26 -> M.N.i35.x0i19[5]
    K.i37.po14 -> K.i37.pi1
    K.i37.po9 -> K.i37.pi5[5]
    M.N.i36.po31[1] -> K.i37.x0i27
    M.N.i35.po12[0] -> M.N.i35.x0i21
    K.i37.x0o11[0] -> M.N.i35.x0i9[0]
    M.N.i36.po12 -> K.i37.x0i10[3]
    M.N.i36.po22 -> K.i37.x0i27
  }
  connections G2 {
    M.N.i35.x0o11[0] -> M.N.i35.pi7
    K.i37.x0o25 -> M.i34.pi10
    M.N.i35.x0o31 -> K.i37.pi13
    M.N.i35.x0o5 -> M.i34.pi17[0]
    K.i37.x0o31[0] -> M.i34.pi23[1]
    K.i37.x0o28[0] -> K.i37.pi6
    M.N.i36.po6[0] -> K.i37.x0i9
    M.N.i36.po29 -> K.i37.x0i10
    M.N.i35.x0o4 -> M.N.i35.x0i20
    M.N.i35.x0o0[0] -> K.i37.pi13
    M.i34.po14 -> M.N.i36.pi7
    M.N.i35.x0o1[0] -> K.i37.x0i29
    M.N.i36.po22 -> M.i34.pi0[1]
    M.N.i36.po8 -> M.i34.pi16
    M.N.i36.po18[1] -> M.i34.pi10
    M.N.i36.po15[0] -> M.N.i35.x0i30[3]
    M.i34.po21[1] -> M.N.i36.pi1[0]
    M.N.i35.po12 -> M.N.i35.pi8[0]
    M.N.i35.x0o3 -> M.N.i35.x0i13
    M.N.i35.x0o0[1] -> M.N.i36.pi23[0]
  }
  connections G3 {
    K.i37.x0o24[0] -> M.N.i35.x0i23
    M.i34.po18 -> K.i37.x0i22
    K.i37.x0o3[0] -> M.i34.pi0[1]
    K.i37.po4[0] -> K.i37.pi13
    K.i37.po16 -> K.i37.pi5
    M.i34.po3[0] -> M.i34.pi4[0]
    M.i34.po2 -> M.N.i35.x0i7[0]
    K.i37.po10 -> M.N.i36.pi32
    M.N.i36.po2[0] -> K.i37.pi0[0]
    K.i37.x0o3 -> M.N.i35.x0i13[0]
    M.N.i36.po29 -> K.i37.x0i14[0]
    M.N.i36.po11 -> M.i34.pi0[4]
    M.N.i36.po8 -> M.N.i35.pi15
    M.i34.po29 -> M.N.i35.x0i19
    M.i34.po24[0] -> K.i37.x0i14[1]
    K.i37.x0o26[1] -> K.i37.x0i27
    M.N.i35.x0o3 -> M.N.i35.x0i14[1]
    M.N.i35.po12 -> M.N.i35.x0i21
    M.N.i35.x0o26[1] -> M.N.i35.x0i19
  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      K.i37.ch22
    }
    packet Pk1 group 3 {
      K.i37.ch16
    }
    packet Pk2 group 1 {
      K.i37.ch4
    }
    packet Pk3 group 2 {
      K.i37.ch20
    }
    packet Pk4 id 8 group 0 {
      
    }
    packet Pk5 group 2 {
      
    }
    packet Pk6 group 2 {
      
    }
    packet Pk7 group 1 {
      
    }
    packet Pk8 id 16 group 3 {
      K.i37.ch20
    }
    packet Pk9 id 18 group 0 {
      
    }
    packet Pk10 group 0 {
      
    }
    packet Pk11 group 2 {
      
    }
    packet Pk12 group 1 {
      
    }
    packet Pk13 group 2 {
      K.i37.ch20
    }
    packet Pk14 group 2 {
      K.i37.ch20
    }
    packet Pk15 id 30 group 0 {
      
    }
    packet Pk16 id 32 group 0 {
      K.i37.ch16
    }
    packet Pk17 group 1 {
      
    }
    packet Pk18 id 36 group 0 {
      
    }
    packet Pk19 group 1 {
      
    }
    packet Pk20 group 2 {
      
    }
    packet Pk21 id 42 group 1 {
      
    }
    packet Pk22 group 0 {
      
    }
    packet Pk23 group 0 {
      
    }
    packet Pk24 id 48 group 3 {
      
    }
    packet Pk25 id 50 group 3 {
      
    }
    packet Pk26 group 3 {
      
    }
    packet Pk27 id 54 group 1 {
      K.i37.ch22
    }
    packet Pk28 id 56 group 1 {
      
    }
    packet Pk29 id 58 group 3 {
      
    }
    packet Pk30 id 60 group 3 {
      K.i37.ch22
    }
    packet Pk31 group 2 {
      K.i37.ch4
    }
    packet Pk32 group 2 {
      
    }
  } omit {
    M.N.i35.ch18
    M.N.i35.ch22
    M.N.i35.ch4
    M.N.i35.ch23
    M.i38.ch0
    K.i37.ch24
    K.i37.ch2
    K.i37.ch29
    M.N.i35.ch24
    K.i37.ch0
    M.N.i35.ch16
    M.N.i35.ch15
    K.i37.ch14
    M.N.i35.ch5
    M.i38.ch4
    K.i37.ch12
    K.i37.ch11
    M.N.i35.ch25
    K.i37.ch30
    M.N.i35.ch17
    K.i37.ch10
    M.N.i35.ch31
    K.i37.ch3
    M.N.i35.ch12
    M.N.i35.ch2
    K.i37.ch23
    K.i37.ch18
    M.N.i35.ch13
    M.N.i35.ch27
    K.i37.ch27
    M.N.i35.ch30
    M.N.i35.ch3
    K.i37.ch15
    K.i37.ch26
    K.i37.ch13
    M.N.i35.ch29
    M.N.i35.ch6
    K.i37.ch19
    M.N.i35.ch32
    K.i37.ch31
    K.i37.ch21
    K.i37.ch28
    K.i37.ch8
    M.N.i35.ch21
    M.N.i35.ch1
    M.N.i35.ch19
    K.i37.ch1
    M.i38.ch1
    M.N.i35.ch0
    M.N.i35.ch11
    M.N.i35.ch28
    K.i37.ch5
    M.N.i35.ch20
    M.N.i35.ch10
    K.i37.ch7
    M.N.i35.ch9
    K.i37.ch6
    K.i37.ch9
    M.N.i35.ch8
    M.N.i35.ch14
    K.i37.ch32
    M.i38.ch2
    M.i38.ch3
    M.i38.ch5
    K.i37.ch17
    K.i37.ch25
    M.N.i35.ch26
    M.N.i35.ch7
  }
}
}
}
module K {
dictionary constant c2 = 9
}
module M {
module N {
passive component C29 {
  param set port prmSetOut
  command recv port cmdIn
  time get port timeGetOut
  event port eventOut
  sync product recv port productRecvIn
  product send port productSendOut
  command reg port cmdRegOut
  product request port productRequestOut
  product get port productGetOut
  command resp port cmdResponseOut
  text event port textEventOut
  param get port prmGetOut
  telemetry port tlmOut
  output port po0: [1] M.N.P25
  telemetry ch0: M.A11 update on change
  telemetry ch1: M.N.T19 update on change
  telemetry ch2: F64 update on change
  telemetry ch3: string
  telemetry ch4: M.A6 id 0xC update on change
  telemetry ch5: I64 update on change
  event ev0(a0: U8, a1: I32) severity warning low id 0x0 format "e {} {}"
  event ev1(a0: U64, a1: U32) severity activity high format "e {} {}"
  event ev2(a0: F32) severity diagnostic format "e {}"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4() severity warning low id 0xC format "e"
  event ev5(a0: T18, a1: K.S10) severity activity high id 0xF format "e {} {}"
  event ev6() severity warning low format "e"
  guarded command cmd0()
  guarded command cmd1(a0: M.E16)
  sync command cmd2(a0: M.A11, a1: T18)
  sync command cmd3(a0: string, a1: M.N.T19)
  sync command cmd4(a0: M.N.T19, a1: K.S15)
  sync command cmd5(a0: M.N.S3, a1: I64)
  guarded command cmd6(a0: K.S15)
  sync command cmd7(a0: U8, a1: U32)
  sync command cmd8(a0: U8)
  sync command cmd9(a0: T18, a1: I16)
  sync command cmd10()
  guarded command cmd11(a0: K.S10)
  param prm0: I8 default 1 id 0x0
  param prm1: I32 default 1
  param prm2: I64 default 1 id 0x6
  param prm3: I16 default 1
  param prm4: U32 default 1 id 0xC
  param prm5: I32 default 1
  param prm6: U8 default 1
  param prm7: I32 default 1
  param prm8: U8 default 1 id 0x18
  param prm9: I16 default 1 id 0x1B
  param prm10: I16 default 1 id 0x1E
  param prm11: U32 default 1
  param prm12: U8 default 1 id 0x24
  param prm13: F64 default 1 id 0x27
  param prm14: U16 default 1 id 0x2A
  param prm15: U16 default 1 id 0x2D
  param prm16: F32 default 1 id 0x30
  param prm17: U8 default 1 id 0x33
  param prm18: F64 default 1
  param prm19: F64 default 1
  param prm20: U16 default 1 id 0x3C
  param prm21: I32 default 1 id 0x3F
  param prm22: F32 default 1
  param prm23: U32 default 1 id 0x45
  param prm24: F64 default 1 id 0x48
  param prm25: F32 default 1
  param prm26: I64 default 1
  param prm27: I64 default 1 id 0x51
  param prm28: I64 default 1 id 0x54
  param prm29: U64 default 1
  param prm30: I64 default 1
  param prm31: I8 default 1 id 0x5D
  param prm32: I16 default 1
  param prm33: F32 default 1
  product record rec0: F32 id 0x0
  product record rec1: M.A11 array
  product record rec2: I64 array
  product record rec3: M.N.T19 array
  product record rec4: M.N.S3
  product record rec5: M.N.S3 id 0xF
  product record rec6: F32 array id 0x12
  product record rec7: M.A6 id 0x15
  product record rec8: K.A8 id 0x18
  product record rec9: I32
  product record rec10: M.E16
  product record rec11: M.A6
  product record rec12: I8 id 0x24
  product record rec13: T18 array id 0x27
  product record rec14: M.N.S3 id 0x2A
  product record rec15: K.A8
  product record rec16: K.S10
  product record rec17: M.E16 array
  product record rec18: I64 array
  product record rec19: K.S15 id 0x39
  product record rec20: M.N.T19 id 0x3C
  product record rec21: U32 array
  product record rec22: M.A11
  product record rec23: I64 array id 0x45
  product record rec24: U8
  product record rec25: M.N.T19 array
  product record rec26: U8 id 0x4E
  product record rec27: K.S15
  product record rec28: I64 id 0x54
  product record rec29: I16
  product record rec30: I32
  product record rec31: F32 array id 0x5D
  product record rec32: U32 id 0x60
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12
  product container cont13
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16
  product container cont17
  product container cont18 id 0x36
  product container cont19 id 0x39
  product container cont20 id 0x3C
  product container cont21
  product container cont22 id 0x42
  product container cont23
  product container cont24 id 0x48
  product container cont25
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28
  product container cont29
  product container cont30 id 0x5A
  product container cont31 id 0x5D
  product container cont32 id 0x60
  product container cont33 id 0x63
}
}
}
deployment topology Top41 {
  instance K.i37
  instance M.N.i36
  instance M.N.i35
  import Top40
  instance M.i38
  instance M.i34
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  text event connections instance Fx.txtLog
  param connections instance Fx.prmDb
  command connections instance Fx.cmdDisp
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog { M.i38, M.N.i36, M.i34, M.N.i35 }
  connections G0 {
    M.N.i36.po20[0] -> M.i34.pi23
    M.N.i36.po2[0] -> K.i37.x0i20
    K.i37.x0o25[0] -> M.N.i35.pi13
    M.N.i35.x0o16[0] -> K.i37.x0i22
    M.N.i35.po10 -> K.i37.x0i20
    M.N.i36.po18 -> M.i34.pi17
    M.i34.po3[0] -> K.i37.pi6
    M.N.i36.po15 -> M.N.i36.pi27
    M.i34.po8 -> M.i34.pi9
    M.N.i35.x0o25 -> M.N.i35.pi13[0]
    M.N.i36.po30 -> K.i37.pi1
    K.i37.x0o26 -> K.i37.x0i27[0]
    M.N.i36.po11 -> K.i37.x0i10
    K.i37.x0o6 -> K.i37.x0i22[0]
    M.i34.po22 -> M.N.i35.x0i14[1]
    M.i34.po11 -> M.N.i35.x0i27[1]
    M.i34.po8[1] -> M.N.i36.pi7[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      K.i37.ch1
      K.i37.ch2
      M.i38.ch4
      M.i38.ch5
    }
    packet Pk1 group 2 {
      M.N.i35.ch13
      M.N.i35.ch2
      K.i37.ch29
      M.N.i35.ch4
    }
    packet Pk2 group 2 {
      M.N.i35.ch5
      M.N.i35.ch15
      K.i37.ch13
      M.N.i35.ch10
    }
    packet Pk3 id 6 group 3 {
      M.i38.ch3
      M.N.i35.ch30
      M.N.i35.ch32
    }
  } omit {
    K.i37.ch28
    K.i37.ch15
    M.N.i35.ch3
    K.i37.ch8
    K.i37.ch16
    M.N.i35.ch24
    M.N.i35.ch20
    K.i37.ch4
    K.i37.ch24
    K.i37.ch21
    K.i37.ch19
    M.N.i35.ch7
    K.i37.ch6
    M.N.i35.ch18
    K.i37.ch30
    K.i37.ch18
    K.i37.ch27
    K.i37.ch3
    K.i37.ch31
    K.i37.ch25
    M.N.i35.ch16
    M.i38.ch2
    M.i38.ch1
    M.N.i35.ch22
    M.N.i35.ch26
    M.N.i35.ch25
    K.i37.ch9
    K.i37.ch17
    M.N.i35.ch1
    K.i37.ch22
    K.i37.ch7
    K.i37.ch10
    M.i38.ch0
    M.N.i35.ch12
    M.N.i35.ch0
    M.N.i35.ch8
    K.i37.ch5
    K.i37.ch0
    K.i37.ch23
    M.N.i35.ch14
    M.N.i35.ch21
    M.N.i35.ch31
    M.N.i35.ch28
    M.N.i35.ch23
    K.i37.ch14
    M.N.i35.ch6
    K.i37.ch26
    M.N.i35.ch11
    M.N.i35.ch17
    K.i37.ch12
    K.i37.ch32
    K.i37.ch11
    M.N.i35.ch19
    K.i37.ch20
    M.N.i35.ch27
    M.N.i35.ch29
    M.N.i35.ch9
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      M.N.i35.ch16
      K.i37.ch17
    }
    packet Pk1 group 0 {
      M.N.i35.ch25
      M.N.i35.ch19
    }
    packet Pk2 id 4 group 2 {
      K.i37.ch0
      K.i37.ch10
    }
    packet Pk3 id 6 group 0 {
      M.i38.ch4
      M.N.i35.ch1
    }
    packet Pk4 group 2 {
      M.N.i35.ch15
      K.i37.ch12
      K.i37.ch12
    }
    packet Pk5 group 2 {
      M.i38.ch2
      M.N.i35.ch10
    }
    packet Pk6 id 12 group 0 {
      M.N.i35.ch14
      M.N.i35.ch12
    }
    packet Pk7 group 2 {
      K.i37.ch21
      M.i38.ch5
    }
    packet Pk8 group 3 {
      M.N.i35.ch7
      K.i37.ch3
    }
    packet Pk9 id 18 group 0 {
      K.i37.ch4
      M.N.i35.ch9
    }
    packet Pk10 id 20 group 1 {
      K.i37.ch24
      K.i37.ch5
    }
    packet Pk11 id 22 group 0 {
      M.N.i35.ch17
      M.N.i35.ch18
    }
    packet Pk12 group 0 {
      M.N.i35.ch32
      M.N.i35.ch26
    }
    packet Pk13 group 2 {
      M.N.i35.ch27
      K.i37.ch13
    }
    packet Pk14 id 28 group 1 {
      M.N.i35.ch30
      K.i37.ch15
    }
    packet Pk15 group 3 {
      K.i37.ch9
      M.N.i35.ch31
    }
    packet Pk16 id 32 group 0 {
      K.i37.ch19
      M.N.i35.ch6
    }
    packet Pk17 id 34 group 1 {
      K.i37.ch11
      K.i37.ch31
    }
    packet Pk18 group 1 {
      M.i38.ch3
      M.N.i35.ch2
    }
    packet Pk19 id 38 group 2 {
      K.i37.ch28
      M.N.i35.ch3
    }
    packet Pk20 id 40 group 0 {
      M.N.i35.ch29
      K.i37.ch1
    }
    packet Pk21 id 42 group 2 {
      M.N.i35.ch4
      K.i37.ch2
    }
    packet Pk22 group 3 {
      K.i37.ch27
      K.i37.ch25
    }
    packet Pk23 id 46 group 1 {
      K.i37.ch22
      M.i38.ch1
    }
    packet Pk24 id 48 group 2 {
      M.N.i35.ch24
      K.i37.ch30
    }
    packet Pk25 id 50 group 2 {
      K.i37.ch26
      M.N.i35.ch23
    }
    packet Pk26 group 3 {
      M.i38.ch0
      M.N.i35.ch8
    }
    packet Pk27 group 1 {
      K.i37.ch23
      M.N.i35.ch13
    }
    packet Pk28 group 2 {
      M.N.i35.ch5
      M.N.i35.ch0
    }
    packet Pk29 id 58 group 1 {
      K.i37.ch18
      K.i37.ch14
      K.i37.ch18
    }
    packet Pk30 id 60 group 3 {
      M.N.i35.ch28
      K.i37.ch6
    }
    packet Pk31 group 3 {
      K.i37.ch7
      K.i37.ch20
    }
    packet Pk32 id 64 group 3 {
      K.i37.ch8
      K.i37.ch16
    }
  } omit {
    K.i37.ch32
    M.N.i35.ch22
    K.i37.ch29
    M.N.i35.ch21
    M.N.i35.ch11
    M.N.i35.ch20
  }
}
interface If28 {
  output port x0o0: [2] M.P23
  output port x0o1: M.P24
  guarded input port x0i2: [2] M.P23
  output port x0o3: [6] M.N.P25
  output port x0o4: [6] M.P24
  output port x0o5: [2] M.P23
  output port x0o6: M.P23
  sync input port x0i7: [1] M.P24
  sync input port x0i8: [6] M.P24
  guarded input port x0i9: M.N.P25
  guarded input port x0i10: [6] M.N.P25
  output port x0o11: [3] M.N.P25
  sync input port x0i12: [6] M.P23
  sync input port x0i13: [3] M.N.P25
  sync input port x0i14: [2] M.N.P25
  output port x0o15: [6] M.P24
  output port x0o16: M.P23
  guarded input port x0i17: [6] M.P23
  guarded input port x0i18: M.P24
  sync input port x0i19: [6] M.N.P25
  guarded input port x0i20: M.P24
  sync input port x0i21: [6] M.P24
  guarded input port x0i22: [1] M.P23
  sync input port x0i23: M.P23
  output port x0o24: [3] M.P23
  output port x0o25: [3] M.P23
  output port x0o26: [3] M.N.P25
  guarded input port x0i27: [2] M.N.P25
  output port x0o28: M.P24
  guarded input port x0i29: M.P24
  sync input port x0i30: [6] M.N.P25
  output port x0o31: [2] M.P23
  output port x0o32: [3] M.P24
  sync input port x0i33: [2] M.P24
}
constant c7 = 4
module M {
module N {
dictionary type T19 = I8
}
}
module M {
active component C32 {
  product request port productRequestOut
  product get port productGetOut
  sync product recv port productRecvIn
  param get port prmGetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  text event port textEventOut
  event port eventOut
  time get port timeGetOut
  command recv port cmdIn
  product send port productSendOut
  telemetry port tlmOut
  param set port prmSetOut
  sync input port pi0: [2] M.P24
  sync input port pi1: M.N.P25
  sync input port pi2: M.P24
  sync input port pi3: [3] M.P24
  output port po4: [3] M.P23
  guarded input port pi5: [6] M.P23
  async input port pi6: M.P24
  guarded input port pi7: [2] M.N.P25
  guarded input port pi8: [2] M.P24
  output port po9: [3] M.P23
  output port po10: [3] M.P24
  output port po11: M.P24
  output port po12: [3] M.P24
  async input port pi13: M.P23
  output port po14: [2] M.N.P25
  sync input port pi15: [1] M.P24
  output port po16: M.P23
  import If28
  telemetry ch0: U64 update on change
  telemetry ch1: bool update on change
  telemetry ch2: M.N.S3
  telemetry ch3: U32
  telemetry ch4: K.S10 id 0xC
  telemetry ch5: I64 id 0xF
  telemetry ch6: I32 id 0x12
  telemetry ch7: I32 id 0x15
  telemetry ch8: I8 update on change
  telemetry ch9: M.E16
  telemetry ch10: K.A8
  telemetry ch11: M.N.T19 update on change
  telemetry ch12: T18
  telemetry ch13: U8 id 0x27
  telemetry ch14: T18 update on change
  telemetry ch15: M.A6
  telemetry ch16: T18 update on change
  telemetry ch17: I32 id 0x33
  telemetry ch18: K.S15 update on change
  telemetry ch19: M.N.T19 id 0x39
  telemetry ch20: U8 id 0x3C
  telemetry ch21: M.E16 id 0x3F
  telemetry ch22: I32 update on change
  telemetry ch23: T18
  telemetry ch24: U64 update on change
  telemetry ch25: M.A11
  telemetry ch26: K.S15
  telemetry ch27: I16
  telemetry ch28: U32
  telemetry ch29: I64 id 0x57
  telemetry ch30: F64 id 0x5A
  telemetry ch31: U16
  telemetry ch32: K.A8
  event ev0() severity activity high format "e"
  event ev1(a0: M.A6) severity warning low id 0x3 format "e {}"
  event ev2(a0: T18, a1: bool) severity activity high format "e {} {}"
  event ev3(a0: M.E16, a1: string) severity activity high id 0x9 format "e {} {}"
  event ev4(a0: F32, a1: M.E16) severity warning low id 0xC format "e {} {}"
  event ev5() severity diagnostic id 0xF format "e"
  event ev6() severity warning low id 0x12 format "e"
  event ev7() severity diagnostic id 0x15 format "e"
  event ev8() severity activity high format "e"
  event ev9(a0: string) severity diagnostic format "e {}"
  event ev10(a0: U64) severity diagnostic id 0x1E format "e {}"
  event ev11(a0: K.S15) severity activity high format "e {}"
  event ev12() severity diagnostic format "e"
  event ev13() severity activity high id 0x27 format "e"
  event ev14(a0: F32, a1: F64) severity diagnostic id 0x2A format "e {} {}"
  event ev15() severity activity high id 0x2D format "e"
  event ev16(a0: M.A6, a1: K.A8) severity activity high format "e {} {}"
  event ev17(a0: bool) severity warning low id 0x33 format "e {}"
  event ev18(a0: K.S10, a1: U32) severity warning low id 0x36 format "e {} {}"
  event ev19(a0: M.A11, a1: K.S15) severity activity high id 0x39 format "e {} {}"
  event ev20(a0: M.E16) severity diagnostic format "e {}"
  event ev21() severity warning low id 0x3F format "e"
  event ev22(a0: M.A6, a1: I16) severity diagnostic id 0x42 format "e {} {}"
  event ev23() severity diagnostic id 0x45 format "e"
  event ev24(a0: M.A11, a1: bool) severity diagnostic format "e {} {}"
  event ev25(a0: K.S15) severity diagnostic format "e {}"
  event ev26() severity activity high format "e"
  event ev27(a0: K.S10, a1: bool) severity warning low id 0x51 format "e {} {}"
  event ev28(a0: U32, a1: U16) severity diagnostic format "e {} {}"
  event ev29() severity diagnostic format "e"
  event ev30(a0: K.A8, a1: bool) severity warning low id 0x5A format "e {} {}"
  event ev31(a0: F32, a1: M.A6) severity diagnostic id 0x5D format "e {} {}"
  event ev32(a0: U16) severity warning low id 0x60 format "e {}"
  guarded command cmd0(a0: U16, a1: string size 20)
  async command cmd1(a0: I32, a1: F32)
  param prm0: I8 default 1 id 0x0
  param prm1: U16 default 1 id 0x3
  param prm2: F32 default 1
  param prm3: U16 default 1
  param prm4: I8 default 1
  param prm5: I32 default 1
  param prm6: I64 default 1 id 0x12
  param prm7: U32 default 1 id 0x15
  param prm8: F64 default 1 id 0x18
  param prm9: I16 default 1
  param prm10: I64 default 1 id 0x1E
  param prm11: I8 default 1
  param prm12: I64 default 1 id 0x24
  param prm13: U32 default 1 id 0x27
  param prm14: I64 default 1 id 0x2A
  param prm15: F32 default 1 id 0x2D
  param prm16: U64 default 1 id 0x30
  param prm17: U32 default 1
  param prm18: U64 default 1 id 0x36
  param prm19: U64 default 1
  param prm20: U32 default 1
  param prm21: I64 default 1 id 0x3F
  param prm22: U64 default 1 id 0x42
  param prm23: U16 default 1
  param prm24: I32 default 1
  param prm25: I32 default 1 id 0x4B
  param prm26: U32 default 1 id 0x4E
  param prm27: I8 default 1
  param prm28: I32 default 1 id 0x54
  param prm29: U8 default 1
  param prm30: U16 default 1
  param prm31: F64 default 1 id 0x5D
  param prm32: I64 default 1
  product record rec0: M.N.T19 array id 0x0
  product record rec1: bool id 0x3
  product record rec2: M.N.S3
  product record rec3: M.N.S3
  product record rec4: I64 id 0xC
  product record rec5: K.S10 array id 0xF
  product record rec6: U16
  product record rec7: string size 8 id 0x15
  product record rec8: M.E16
  product record rec9: K.S10
  product record rec10: string
  product record rec11: I32 id 0x21
  product record rec12: I16 array id 0x24
  product record rec13: K.A8 id 0x27
  product record rec14: I64
  product record rec15: I64 array id 0x2D
  product record rec16: K.S10 array id 0x30
  product record rec17: T18 array id 0x33
  product record rec18: U64
  product record rec19: I32
  product record rec20: M.E16 id 0x3C
  product record rec21: F64
  product record rec22: M.A6 array id 0x42
  product record rec23: K.A8
  product record rec24: I8 id 0x48
  product record rec25: I32 id 0x4B
  product record rec26: F64 id 0x4E
  product record rec27: M.N.T19 array
  product record rec28: M.E16 array
  product record rec29: U64 id 0x57
  product record rec30: string array id 0x5A
  product record rec31: M.E16 id 0x5D
  product record rec32: K.A8 array id 0x60
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7
  product container cont8 id 0x18
  product container cont9
  product container cont10
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13
  product container cont14
  product container cont15
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18
  product container cont19 id 0x39
  product container cont20
  product container cont21 id 0x3F
  product container cont22
  product container cont23
  product container cont24 id 0x48
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27
  product container cont28 id 0x54
  product container cont29 id 0x57
  product container cont30 id 0x5A
  product container cont31
  product container cont32
  product container cont33
  internal port ip0(a0: M.A6)
  internal port ip1()
  internal port ip2()
  internal port ip3(a0: T18)
  internal port ip4(a0: M.N.T19, a1: K.A8)
  internal port ip5(a0: K.S15, a1: U64)
  internal port ip6(a0: F32, a1: M.E16)
  internal port ip7()
  internal port ip8()
  state machine instance smi0: M.SM26
  state machine instance smi1: M.SM26
}
}
module M {
dictionary enum E16 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32 }
}
module M {
module N {
dictionary constant c14 = 3
}
}
module M {
module N {
constant c22 = { m24 = "s", m11 = true, m4 = 1, m26 = true, m32 = [1,2], m5 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m25 = "s", m21 = 1, m1 = "s", m9 = [1,2], m7 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m2 = "s", m20 = 1, m15 = "s", m31 = 2.5, m3 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m12 = [1,2], m17 = true, m27 = true, m16 = 1, m19 = true, m18 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m14 = 1, m10 = [1,2], m8 = 2.5, m28 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m30 = [1,2], m23 = [1,2], m29 = 2.5, m13 = true, m6 = 1, m0 = 1, m22 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 } }
}
}
module K {
topology Top42 {
  instance M.i38
  instance K.i37
  instance M.N.i35
  instance M.N.i36
  instance M.i34
  connections G0 {
    M.i34.po5[0] -> K.i37.x0i9
    M.N.i35.x0o3 -> K.i37.x0i13
    M.N.i35.po4 -> K.i37.x0i23[0]
    M.N.i35.po12 -> M.N.i35.pi15
    M.i38.po0 -> K.i37.pi7[1]
    M.N.i35.x0o3 -> K.i37.x0i19[5]
    M.N.i35.x0o5 -> K.i37.x0i12[4]
    K.i37.x0o24[0] -> K.i37.x0i17[1]
  }
  connections G1 {
    M.N.i35.x0o1 -> M.N.i35.pi8
    M.N.i36.po21[0] -> M.N.i35.x0i8[3]
    K.i37.po10 -> K.i37.pi2
    K.i37.x0o26 -> M.N.i35.x0i10[3]
    M.N.i35.po14 -> K.i37.pi7
    M.N.i36.po19[0] -> M.N.i36.pi23
    M.N.i36.po2[0] -> K.i37.x0i29
    M.N.i36.po24 -> M.N.i35.x0i14
    M.N.i36.po11 -> M.i34.pi0[5]
    K.i37.x0o26[1] -> M.N.i35.x0i9
    K.i37.x0o1 -> M.N.i35.x0i7
    M.i34.po14[0] -> M.N.i35.x0i18
    K.i37.po4 -> K.i37.x0i23
    K.i37.x0o31 -> K.i37.x0i17[0]
    M.i34.po3[0] -> M.N.i35.x0i21[1]
    M.N.i36.po3[0] -> K.i37.pi8
    M.i34.po30 -> K.i37.x0i13[1]
    M.N.i35.x0o31[0] -> K.i37.pi5[3]
    M.i34.po19 -> M.N.i35.x0i22
    M.N.i35.po12 -> M.i34.pi4[0]
    M.i34.po8 -> M.i34.pi32[2]
    M.N.i35.po4[1] -> M.N.i36.pi10[0]
    K.i37.po16 -> K.i37.x0i23
    M.N.i35.x0o11 -> M.N.i35.x0i30
  }
  connections G2 {
    M.i34.po3[1] -> K.i37.x0i21[3]
    M.N.i36.po20 -> M.i34.pi23
    K.i37.x0o11[0] -> M.N.i35.x0i27[0]
    M.N.i35.x0o3[2] -> M.N.i35.x0i10[2]
    K.i37.x0o11[1] -> M.N.i35.pi1
    M.N.i35.x0o0[0] -> M.N.i35.x0i23
    K.i37.x0o28[0] -> K.i37.x0i33[0]
    M.i34.po25 -> M.N.i35.x0i9[0]
    M.N.i36.po5 -> M.N.i35.x0i9
    M.N.i35.x0o15 -> M.N.i36.pi9
    M.N.i35.x0o28 -> K.i37.pi6
    M.N.i35.x0o26 -> M.N.i36.pi27
    M.N.i36.po18 -> K.i37.x0i22
    K.i37.x0o6 -> M.N.i35.x0i23
    M.N.i36.po6 -> K.i37.x0i13
    M.i34.po31[0] -> K.i37.pi7
    K.i37.po11 -> K.i37.pi2[0]
    M.N.i36.po3[1] -> K.i37.pi8
    M.N.i36.po3 -> M.i34.pi16
    M.N.i35.x0o4[0] -> K.i37.pi15
    M.N.i36.po6[1] -> K.i37.x0i19
    K.i37.po9 -> M.N.i35.x0i23[0]
  }
  connections G3 {
    M.N.i35.po12 -> K.i37.x0i8[3]
    M.i34.po22 -> M.N.i35.pi1[0]
    M.i34.po29 -> K.i37.x0i30
    M.i34.po8[1] -> M.i34.pi9
    K.i37.x0o31[1] -> M.N.i35.x0i23[0]
    K.i37.x0o24[1] -> M.N.i35.x0i12
    M.N.i35.x0o3[3] -> M.N.i36.pi0
    K.i37.x0o26[2] -> M.N.i35.x0i27
    K.i37.x0o32 -> M.i34.pi7
    M.N.i35.po4 -> K.i37.x0i2[0]
    M.N.i35.po10 -> M.N.i36.pi4[0]
    K.i37.x0o5[0] -> M.N.i35.x0i17[2]
    M.N.i35.x0o4[1] -> K.i37.pi2[0]
    M.N.i36.po24[1] -> K.i37.x0i30[3]
    M.N.i35.x0o15 -> M.N.i36.pi9[3]
  }
  connections G4 {

  }
}
}
module M {
port P24(a0: K.S15, ref a1: M.N.T19, a2: I64)
}
type T18 = I32
dictionary constant c9 = "x"
module K {
array A8 = [3] M.N.S3
}
topology Top40 {
  instance M.i38
  instance M.N.i35
  instance M.N.i36
}
module M {
module N {
instance i36: M.C33 base id 0x30000 queue size 10
}
}
module M {
port P23()
}
module M {
module N {
port P25(a0: K.A8, a1: K.S10, a2: F64)
}
}
module M {
module N {
instance i35: M.C32 base id 0x20000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i38: M.N.C29 base id 0x50000
}
module M {
module N {
constant c20 = { m0 = [1,2] }
}
}
module K {
state machine SM27 {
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
  initial enter C0
  choice C0 { if g0 enter C1 else enter S1 }
  choice C1 { if g0 do { a1, a1 } enter C2 else do { a0 } enter S1 }
  choice C2 { if g0 do { a1, a1 } enter C3 else enter S1 }
  choice C3 { if g0 enter C4 else enter S1 }
  choice C4 { if g0 enter C5 else enter S0 }
  choice C5 { if g0 do { a2, a0 } enter C6 else enter S0 }
  choice C6 { if g0 enter C7 else enter S1 }
  choice C7 { if g0 enter C8 else enter C8 }
  choice C8 { if g0 do { a1, a1 } enter S0 else do { a0, a2 } enter S0 }
  state S0 { on s4 enter S1 }
  state S1 { on s5 enter C0
    on s4 if g0 enter S1
    on s6 do { a2 }
    initial enter Sub1
    state Sub1 }
}
}
