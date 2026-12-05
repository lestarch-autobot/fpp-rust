struct S3 { f1: M.S1, f3: [1] M.S1, f4: M.S1, f5: U8, f0: U16, f2: M.S1 }
module M {
module N {
port P9()
}
}
state machine SM13 {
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
  initial enter S0
  choice C0 { if g0 enter S0 else enter S4 }
  state S0 { on s20 do { a1 } enter S1 }
  state S1 { on s8 enter S2
    on s16 do { a1, a1 } enter S0
    on s15 enter S8 }
  state S2 { on s11 do { a2, a1 } enter S3
    on s5 do { a2 }
    on s26 enter S4
    on s21 enter C0
    on s32 enter C0 }
  state S3 { on s2 enter S4 }
  state S4 { on s14 enter S5
    on s31 enter S6
    on s27 enter S4
    on s30 if g0 enter S8
    on s26 enter S6 }
  state S5 { on s19 enter S6
    on s0 enter C0
    on s1 do { a2, a2 } enter S1 }
  state S6 { on s10 do { a0, a0 } enter S7
    on s17 if g0 enter C0
    on s5 enter C0
    on s0 do { a0 } enter S4
    on s9 do { a0 } }
  state S7 { on s5 enter S8
    on s19 enter S3
    on s4 do { a2 } }
  state S8 { on s19 do { a0, a1 } enter C0
    on s33 do { a2 }
    on s31 do { a2 }
    on s23 if g0 enter S4
    on s32 do { a2, a1 } enter S5 }
}
module M {
state machine SM14 {
  action a0
  guard g0
  guard g1
  signal s0
  initial enter S0
  choice C0 { if g1 enter C1 else enter C2 }
  choice C1 { if g0 enter C2 else enter S1 }
  choice C2 { if g0 enter C3 else enter C3 }
  choice C3 { if g1 do { a0, a0 } enter C4 else enter S2 }
  choice C4 { if g1 enter S0 else do { a0, a0 } enter S8 }
  state S0 { on s0 enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3
    initial enter Sub2
    state Sub2 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 do { a0 } enter S5 }
  state S5 { on s0 do { a0 } enter S6 }
  state S6 { on s0 enter S7
    initial enter Sub6
    state Sub6 }
  state S7 { on s0 enter S8 }
  state S8 { on s0 enter C0 }
}
}
module K {
interface If18 {
  output port x1o0: M.N.P9
  sync input port x1i1: [3] P10
  guarded input port x1i2: M.N.P9
  guarded input port x1i3: M.N.P9
  output port x1o4: [6] M.P11
  output port x1o5: [6] M.N.P9
  output port x1o6: [3] M.P11
  guarded input port x1i7: P10
  guarded input port x1i8: P10
}
}
module M {
interface If21 {
  output port x4o0: M.P11
  output port x4o1: [2] M.P11
  output port x4o2: [6] M.P8
  guarded input port x4i3: [6] M.P11
  output port x4o4: [2] M.N.P9
  output port x4o5: M.P11
  output port x4o6: [2] M.P11
  import If20
}
}
module M {
module N {
active component C23 {
  text event port textEventOut
  param get port prmGetOut
  command reg port cmdRegOut
  product send port productSendOut
  product get port productGetOut
  sync product recv port productRecvIn
  command recv port cmdIn
  event port eventOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  param set port prmSetOut
  time get port timeGetOut
  product request port productRequestOut
  param prm2: U16 default 1
  telemetry ch3: U64 update on change
  product container cont1
  param prm7: I32 default 1
  product container cont0
  product container cont8
  product container cont4
  product container cont7
  telemetry ch7: I16
  guarded input port pi6: [2] P10
  param prm0: U16 default 1
  state machine instance smi2: M.SM14
  product record rec0: S6 array
  event ev3() severity diagnostic format "e"
  state machine instance smi1: M.N.SM12
  output port po8: [2] M.P8
  output port po2: [2] M.N.P9
  telemetry ch2: U64
  event ev0(a0: I16, a1: bool) severity diagnostic format "e {} {}"
  product container cont5
  telemetry ch5: M.S1
  telemetry ch8: I32 update on change
  product container cont2
  param prm4: I16 default 1
  import M.If19
  guarded input port pi0: [3] M.P8
  telemetry ch6: F32 update on change
  output port po4: [1] M.P11
  telemetry ch0: I8
  param prm1: I32 default 1
  param prm6: U64 default 1
  event ev1(a0: S3, a1: U64) severity warning low format "e {} {}"
  product container cont6
  param prm5: U8 default 1
  param prm3: F64 default 1
  async input port pi7: [3] M.P11
  param prm8: I16 default 1
  state machine instance smi3: SM16
  async input port pi1: [2] M.N.P9
  product record rec1: U32
  sync input port pi3: M.N.P9
  product record rec3: M.E7
  telemetry ch4: string update on change
  sync input port pi5: [2] M.P11
  import M.If21
  state machine instance smi4: SM13
  state machine instance smi0: M.SM15
  event ev2(a0: S3) severity warning low format "e {}"
  product container cont3
  telemetry ch1: S3
  product record rec2: U64
}
}
}
module M {
queued component BBC24 {
  command resp port cmdResponseOut
  command recv port cmdIn
  command reg port cmdRegOut
  param set port prmSetOut
  text event port textEventOut
  sync product recv port productRecvIn
  product get port productGetOut
  event port eventOut
  telemetry port tlmOut
  param get port prmGetOut
  product request port productRequestOut
  product send port productSendOut
  time get port timeGetOut
  telemetry ch23: U64
  telemetry ch3: string size 1 update on change
  product record rec15: F32
  output port po5: M.P11
  telemetry ch11: F64
  telemetry ch25: I32 update on change
  output port po10: [3] P10
  internal port ip2()
  telemetry ch16: U16
  output port po8: [2] M.P11
  telemetry ch6: U16
  guarded input port pi24: [6] M.P11
  telemetry ch14: I32 update on change
  output port po32: [2] M.N.P9
  product record rec10: M.E7
  telemetry ch7: F32
  event ev1(a0: S3) severity diagnostic format "e {}"
  guarded input port pi31: [6] M.P8
  product record rec6: S6
  telemetry ch32: I32 update on change
  product container cont1
  guarded input port pi25: [2] M.P8
  product container cont8
  import M.If21
  output port po6: [3] M.N.P9
  output port po30: M.P11
  product container cont0
  async input port pi12: [2] M.P11
  telemetry ch31: F32
  telemetry ch5: M.E7 update on change
  product record rec9: M.E7
  internal port ip4(a0: M.S1, a1: U8)
  product record rec13: M.T4
  telemetry ch15: U16 update on change
  product container cont5
  event ev2() severity diagnostic format "e"
  guarded input port pi26: [3] M.N.P9
  telemetry ch8: S6
  telemetry ch20: I64 update on change
  output port po14: [3] P10
  guarded input port pi28: [2] P10
  telemetry ch0: U64
  telemetry ch22: I64 update on change
  import K.If18
  product record rec8: M.T4
  output port po9: M.N.P9
  product record rec1: I32 array
  telemetry ch17: M.T4
  telemetry ch21: U32
  telemetry ch13: U8 update on change
  guarded input port pi7: M.N.P9
  telemetry ch1: M.T4
  telemetry ch9: U16 update on change
  telemetry ch30: U32 update on change
  telemetry ch18: I16
  event ev3(a0: U8, a1: M.E7) severity activity high format "e {} {}"
  output port po22: [6] M.P11
  telemetry ch24: M.E7 update on change
  telemetry ch12: S6 update on change
  telemetry ch28: S6
  guarded input port pi16: [6] M.P11
  guarded input port pi20: [3] P10
  event ev0(a0: M.T4) severity warning low format "e {}"
  internal port ip0(a0: F32)
  telemetry ch27: U16 update on change
  event ev4() severity diagnostic format "e"
  product container cont4
  product container cont3
  sync input port pi19: [2] P10
  output port po2: [2] P10
  output port po27: M.P11
  output port po0: [3] M.P11
  telemetry ch29: S3 update on change
  product container cont2
  guarded input port pi1: M.N.P9
  sync input port pi18: M.P8
  product record rec5: F64
  product record rec14: S3
  telemetry ch4: F32 update on change
  sync input port pi15: M.N.P9
  output port po11: [3] M.N.P9
  product record rec16: string
  guarded input port pi29: [3] M.P11
  product record rec7: S6
  output port po4: P10
  output port po23: [3] M.P8
  product record rec2: M.T4
  sync input port pi13: [6] P10
  internal port ip1()
  sync input port pi3: [2] P10
  product container cont6
  output port po17: M.N.P9
  product record rec11: M.T4 array
  telemetry ch2: M.T4 update on change
  product record rec3: M.T4
  product container cont7
  guarded input port pi21: [1] P10
  product record rec12: S3
  telemetry ch19: I64
  internal port ip3(a0: U16)
  telemetry ch10: I32
  product record rec4: I32 array
  telemetry ch26: I64
  product record rec0: M.S1 array
}
}
module M {
module N {
instance i25: M.BBC24 base id 0x10000 queue size 10
}
}
instance i26: M.N.C23 base id 0x20000 queue size 10 stack size 1024 priority 5
module M {
deployment topology Top35 {
  instance i28
  instance M.i29
  instance i26
  instance M.N.i30
  instance M.N.i27
  instance M.N.i25
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog
  connections G0 {
    M.N.i27.po2[0] -> M.N.i25.x3i6[0]
    i28.po23 -> i26.x3i10[1]
    M.N.i30.po32 -> M.N.i25.x3i6
    M.i29.x3o7[0] -> i26.x0i2[0]
    i28.po30[0] -> M.N.i27.x3i4
    M.N.i25.po5[0] -> M.N.i30.pi29[1]
    i26.x3o7 -> M.i29.x4i3
    M.N.i30.po22 -> i28.x3i4
    M.N.i30.po2 -> M.i29.x2i0
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.N.i30.ch14
      M.N.i30.ch15
      M.N.i30.ch27
      M.N.i25.ch20
      M.N.i27.ch8
      M.N.i30.ch13
      i28.ch10
      M.N.i30.ch11
      M.N.i30.ch23
      M.N.i30.ch22
      M.N.i25.ch15
      M.N.i30.ch19
      i28.ch21
      M.N.i30.ch30
      M.N.i27.ch7
      M.N.i25.ch16
      M.N.i27.ch6
      i28.ch14
      i28.ch18
      M.i29.ch6
      M.N.i30.ch8
      M.N.i25.ch8
      M.N.i25.ch3
      M.N.i30.ch18
      M.N.i25.ch28
      i28.ch11
      i28.ch0
      M.N.i25.ch25
      M.N.i30.ch24
      i28.ch31
      M.N.i27.ch1
      M.N.i30.ch0
      M.N.i27.ch2
      i26.ch5
      i26.ch3
      M.N.i30.ch9
      i28.ch6
      M.N.i30.ch5
      M.N.i27.ch4
      i28.ch3
      M.N.i25.ch30
      M.N.i30.ch10
      i26.ch4
      M.N.i30.ch12
      M.N.i25.ch2
      i28.ch19
      M.i29.ch8
      M.N.i30.ch31
      M.N.i27.ch5
      i28.ch29
      i28.ch22
      M.i29.ch5
      M.N.i25.ch14
      i26.ch2
      i28.ch9
      M.N.i25.ch12
      i26.ch1
      M.i29.ch0
      M.N.i25.ch22
      M.N.i30.ch21
      M.N.i25.ch18
      i26.ch7
      i26.ch6
      M.N.i30.ch32
      M.i29.ch1
      i28.ch4
      M.N.i25.ch29
      i28.ch2
      M.i29.ch3
      M.N.i30.ch28
      i28.ch32
      i28.ch16
      M.N.i25.ch31
      M.N.i25.ch5
      i28.ch15
      i26.ch0
      M.i29.ch4
      i28.ch25
      M.N.i25.ch32
      i28.ch17
      M.N.i25.ch17
      i28.ch26
      M.N.i25.ch19
      M.N.i30.ch29
      M.N.i25.ch26
      M.N.i25.ch11
      M.N.i30.ch16
      i28.ch12
      M.N.i30.ch20
      M.N.i30.ch3
      M.N.i30.ch17
      M.N.i25.ch10
      i28.ch24
      M.N.i25.ch23
    }
  } omit {
    i28.ch8
    i28.ch7
    i26.ch8
    M.N.i25.ch7
    M.N.i25.ch0
    i28.ch5
    M.N.i30.ch7
    M.N.i30.ch4
    M.N.i25.ch9
    i28.ch28
    M.N.i25.ch6
    M.N.i30.ch1
    M.N.i30.ch25
    i28.ch13
    M.N.i30.ch6
    M.N.i25.ch13
    M.N.i27.ch0
    i28.ch23
    M.N.i25.ch27
    M.N.i30.ch26
    M.N.i30.ch2
    i28.ch20
    M.i29.ch2
    M.N.i25.ch1
    i28.ch30
    M.N.i25.ch24
    M.i29.ch7
    M.N.i25.ch4
    M.N.i27.ch3
    i28.ch1
    M.N.i25.ch21
    i28.ch27
  }
}
}
deployment topology Top39 {
  instance M.N.i25
  instance M.N.i30
  instance M.i29
  instance M.N.i27
  instance i26
  instance i28
  connections G0 {
    M.N.i27.x2o1[0] -> M.N.i30.x1i2
    M.i29.po4[0] -> i28.x3i4
    i28.po4 -> i28.pi21
    i26.x4o5 -> M.N.i30.x4i3
    i28.po17[0] -> i28.pi7
  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      i28.ch31
      M.N.i30.ch8
      i26.ch1
      i28.ch20
      M.N.i30.ch16
      M.N.i30.ch11
      M.N.i30.ch14
      i28.ch9
      M.N.i25.ch7
      i26.ch8
      M.N.i30.ch31
      i26.ch7
      M.N.i25.ch9
      M.N.i25.ch1
      M.N.i27.ch0
      i28.ch24
      i28.ch11
      M.N.i25.ch23
      M.N.i25.ch6
      M.N.i30.ch3
      M.N.i25.ch13
      i28.ch14
      M.N.i30.ch21
      M.N.i27.ch6
      i28.ch4
      i28.ch3
      M.i29.ch5
      i28.ch27
      M.N.i25.ch30
    }
    packet Pk1 id 2 group 2 {
      M.N.i27.ch7
      M.N.i30.ch15
      i28.ch7
      M.i29.ch4
      M.N.i25.ch19
      i28.ch10
      M.N.i27.ch5
      M.N.i25.ch5
      M.N.i30.ch20
      i28.ch26
      M.i29.ch1
      M.N.i30.ch6
      i28.ch25
      M.N.i25.ch31
      M.i29.ch7
      i28.ch29
      M.N.i27.ch8
      M.N.i25.ch25
      M.N.i25.ch8
      M.N.i25.ch12
      i28.ch1
      i28.ch22
      M.N.i27.ch4
      M.i29.ch6
      M.N.i25.ch27
      M.N.i25.ch18
      i28.ch15
      M.N.i27.ch1
    }
    packet Pk2 id 4 group 3 {
      i28.ch30
      M.N.i25.ch14
      M.N.i30.ch23
      M.i29.ch8
      M.N.i27.ch3
      i28.ch17
      M.N.i25.ch0
      M.N.i30.ch25
      M.N.i30.ch27
      M.N.i25.ch3
      M.N.i25.ch15
      M.N.i30.ch1
      i26.ch4
      i28.ch6
      M.N.i30.ch5
      i28.ch5
      M.N.i30.ch12
      M.i29.ch0
      M.i29.ch3
      i26.ch6
      M.N.i25.ch10
      i28.ch21
      M.N.i25.ch29
      M.N.i30.ch13
      M.N.i30.ch7
      i28.ch19
      M.N.i25.ch26
      M.N.i30.ch19
    }
  } omit {
    i26.ch3
    i26.ch2
    M.N.i25.ch24
    M.N.i30.ch2
    i28.ch32
    M.N.i25.ch22
    i28.ch16
    M.N.i30.ch22
    i28.ch23
    M.N.i25.ch28
    M.N.i30.ch32
    i28.ch8
    M.N.i25.ch2
    M.N.i25.ch21
    M.N.i30.ch17
    M.N.i30.ch24
    i26.ch0
    M.N.i30.ch29
    i28.ch0
    M.N.i30.ch18
    i28.ch12
    M.N.i25.ch11
    M.N.i25.ch16
    M.N.i25.ch17
    M.N.i30.ch4
    i28.ch18
    M.i29.ch2
    M.N.i25.ch4
    M.N.i30.ch0
    i28.ch13
    M.N.i25.ch32
    M.N.i30.ch28
    M.N.i27.ch2
    M.N.i25.ch20
    i28.ch28
    M.N.i30.ch9
    i28.ch2
    M.N.i30.ch10
    i26.ch5
    M.N.i30.ch26
    M.N.i30.ch30
  }
  telemetry packets PS1 {
    packet Pk0 group 2 {
      M.N.i25.ch14
    }
    packet Pk1 group 0 {
      M.N.i25.ch7
    }
    packet Pk2 group 3 {
      M.N.i30.ch29
    }
    packet Pk3 group 0 {
      M.N.i25.ch23
    }
    packet Pk4 group 0 {
      M.N.i30.ch2
    }
    packet Pk5 id 10 group 2 {
      M.N.i25.ch16
    }
    packet Pk6 group 0 {
      i28.ch23
    }
    packet Pk7 group 2 {
      i26.ch1
    }
    packet Pk8 id 16 group 0 {
      i28.ch3
      i28.ch3
    }
    packet Pk9 id 18 group 3 {
      i28.ch26
    }
    packet Pk10 id 20 group 3 {
      M.N.i30.ch1
    }
    packet Pk11 group 1 {
      i28.ch27
    }
    packet Pk12 id 24 group 0 {
      i28.ch0
    }
    packet Pk13 id 26 group 1 {
      i28.ch4
    }
    packet Pk14 id 28 group 0 {
      
    }
    packet Pk15 id 30 group 2 {
      
    }
    packet Pk16 id 32 group 3 {
      i28.ch27
    }
  } omit {
    i28.ch22
    M.N.i27.ch3
    i28.ch21
    i28.ch7
    M.N.i25.ch21
    M.N.i30.ch31
    i26.ch4
    M.N.i27.ch1
    M.N.i30.ch10
    M.N.i30.ch23
    M.N.i25.ch17
    M.N.i25.ch11
    M.N.i30.ch0
    M.N.i30.ch14
    M.N.i27.ch4
    M.N.i27.ch0
    M.N.i27.ch8
    M.N.i25.ch5
    M.N.i30.ch3
    M.N.i25.ch20
    i28.ch11
    M.i29.ch0
    M.N.i30.ch27
    i28.ch10
    M.N.i30.ch8
    M.N.i25.ch2
    i28.ch17
    i28.ch15
    M.N.i25.ch28
    i28.ch14
    M.N.i25.ch1
    M.N.i25.ch18
    M.N.i30.ch11
    M.N.i25.ch29
    M.N.i25.ch6
    M.N.i25.ch8
    M.i29.ch2
    M.i29.ch6
    i28.ch12
    i28.ch2
    M.N.i30.ch19
    M.N.i30.ch21
    i28.ch20
    i28.ch32
    i28.ch9
    M.N.i30.ch26
    M.N.i30.ch17
    M.N.i30.ch9
    i28.ch24
    i26.ch6
    M.N.i25.ch27
    M.N.i30.ch22
    M.N.i25.ch4
    i28.ch5
    M.i29.ch4
    M.N.i30.ch24
    i26.ch3
    i26.ch8
    M.N.i25.ch9
    i26.ch0
    M.N.i30.ch4
    M.N.i30.ch6
    i26.ch2
    i26.ch5
    M.N.i25.ch13
    M.N.i25.ch32
    i28.ch30
    M.N.i30.ch30
    i28.ch31
    M.N.i25.ch3
    M.i29.ch1
    M.N.i25.ch15
    i28.ch28
    M.i29.ch8
    i28.ch25
    M.N.i30.ch16
    M.N.i25.ch12
    M.i29.ch5
    M.N.i25.ch31
    M.N.i30.ch12
    i28.ch18
    M.N.i30.ch28
    M.N.i25.ch0
    M.N.i27.ch6
    M.N.i27.ch7
    M.N.i27.ch5
    M.N.i30.ch7
    M.N.i30.ch13
    M.N.i25.ch24
    M.N.i25.ch22
    M.N.i27.ch2
    M.N.i30.ch32
    M.N.i25.ch19
    i28.ch16
    i28.ch6
    M.N.i25.ch26
    i28.ch1
    i28.ch19
    M.N.i30.ch5
    M.i29.ch7
    M.N.i25.ch10
    M.N.i30.ch15
    M.N.i30.ch25
    i28.ch29
    i28.ch13
    M.N.i25.ch30
    i26.ch7
    M.i29.ch3
    M.N.i30.ch18
    M.N.i30.ch20
    M.N.i25.ch25
    i28.ch8
  }
  telemetry packets PS2 {
    packet Pk0 group 0 {
      M.N.i25.ch13
      M.N.i25.ch8
      M.N.i30.ch24
      M.N.i25.ch20
      i28.ch29
    }
    packet Pk1 group 2 {
      M.N.i25.ch29
      M.N.i25.ch26
      M.N.i30.ch5
      i26.ch6
      M.N.i27.ch5
    }
    packet Pk2 id 4 group 2 {
      M.N.i30.ch4
      i28.ch22
      i28.ch11
      i26.ch4
      i28.ch24
    }
    packet Pk3 group 2 {
      M.N.i30.ch26
      M.N.i30.ch3
      M.N.i30.ch8
      M.N.i25.ch19
      M.N.i30.ch1
    }
    packet Pk4 id 8 group 0 {
      M.N.i30.ch15
      i28.ch0
      i28.ch4
      M.N.i30.ch17
      M.N.i30.ch18
    }
    packet Pk5 group 3 {
      M.N.i30.ch31
      M.N.i27.ch0
      M.N.i25.ch32
      M.N.i25.ch0
      i26.ch5
    }
    packet Pk6 id 12 group 2 {
      M.N.i25.ch7
      M.N.i25.ch15
      M.N.i30.ch6
      i28.ch3
      M.N.i30.ch21
    }
    packet Pk7 id 14 group 3 {
      M.i29.ch7
      M.N.i25.ch2
      i28.ch14
      M.N.i30.ch25
      M.N.i30.ch22
    }
    packet Pk8 id 16 group 2 {
      i28.ch23
      i28.ch30
      i28.ch15
      M.N.i25.ch23
      M.N.i30.ch32
    }
    packet Pk9 group 1 {
      M.i29.ch2
      M.N.i25.ch31
      i26.ch7
      M.N.i25.ch21
      i26.ch1
    }
    packet Pk10 id 20 group 2 {
      M.i29.ch5
      i26.ch3
      M.N.i30.ch19
      M.N.i25.ch4
      M.N.i30.ch23
    }
    packet Pk11 group 2 {
      M.N.i30.ch30
      i28.ch17
      i28.ch19
      i28.ch20
      M.N.i30.ch13
    }
    packet Pk12 id 24 group 3 {
      i26.ch0
      M.N.i27.ch2
      M.N.i27.ch4
      M.N.i25.ch9
      M.N.i30.ch2
    }
    packet Pk13 group 2 {
      i28.ch6
      i28.ch2
      i28.ch5
      M.N.i25.ch11
      M.N.i30.ch29
    }
    packet Pk14 id 28 group 1 {
      i28.ch18
      M.N.i25.ch10
      M.N.i25.ch14
      i26.ch8
    }
    packet Pk15 id 30 group 1 {
      M.N.i27.ch7
      M.N.i27.ch8
      M.N.i30.ch0
      M.N.i25.ch27
    }
    packet Pk16 id 32 group 0 {
      M.N.i25.ch28
      M.N.i30.ch28
      M.i29.ch8
      M.N.i30.ch11
    }
  } omit {
    M.i29.ch6
    i28.ch16
    M.N.i27.ch3
    M.N.i25.ch1
    M.i29.ch1
    i28.ch9
    M.N.i25.ch25
    M.i29.ch0
    i28.ch26
    i28.ch1
    i28.ch31
    M.N.i30.ch14
    M.i29.ch3
    i28.ch8
    M.N.i30.ch16
    M.i29.ch4
    i28.ch21
    M.N.i30.ch10
    i28.ch25
    i28.ch13
    M.N.i25.ch16
    M.N.i30.ch7
    M.N.i25.ch30
    i28.ch27
    i26.ch2
    M.N.i30.ch27
    M.N.i25.ch12
    M.N.i25.ch17
    i28.ch12
    M.N.i25.ch18
    i28.ch32
    M.N.i25.ch22
    M.N.i25.ch6
    M.N.i25.ch24
    M.N.i27.ch1
    M.N.i25.ch3
    M.N.i30.ch12
    M.N.i30.ch9
    i28.ch10
    M.N.i25.ch5
    M.N.i30.ch20
    i28.ch7
    M.N.i27.ch6
    i28.ch28
  }
  telemetry packets PS3 {
    packet Pk0 group 3 {
      M.i29.ch8
      i28.ch18
      M.N.i25.ch8
      M.N.i30.ch17
      M.N.i25.ch26
      M.N.i27.ch1
      M.N.i25.ch18
      M.N.i25.ch31
    }
    packet Pk1 id 2 group 2 {
      i26.ch3
      M.N.i30.ch14
      M.N.i30.ch5
      i28.ch10
      i28.ch25
      M.N.i25.ch24
      i28.ch30
      i28.ch28
    }
    packet Pk2 id 4 group 2 {
      M.N.i25.ch0
      i28.ch32
      M.i29.ch5
      i28.ch22
      i28.ch2
      i28.ch3
      i26.ch5
      i28.ch21
    }
    packet Pk3 id 6 group 2 {
      M.N.i30.ch2
      M.N.i30.ch1
      i28.ch26
      M.N.i30.ch16
      M.N.i27.ch5
      M.N.i30.ch32
      M.N.i25.ch30
      M.N.i25.ch4
    }
    packet Pk4 id 8 group 1 {
      i26.ch2
      i28.ch4
      M.N.i30.ch22
      M.N.i30.ch30
      M.N.i30.ch11
      M.N.i30.ch29
      M.N.i27.ch4
      M.N.i30.ch10
    }
    packet Pk5 group 3 {
      M.N.i30.ch8
      M.N.i30.ch15
      M.N.i30.ch26
      M.N.i25.ch9
      i28.ch15
      M.N.i25.ch11
      i26.ch4
      M.N.i30.ch20
    }
    packet Pk6 id 12 group 2 {
      M.N.i25.ch13
      i26.ch8
      i28.ch1
      M.N.i25.ch29
      M.N.i25.ch15
      M.N.i30.ch23
      M.N.i30.ch31
      M.N.i25.ch22
    }
    packet Pk7 id 14 group 3 {
      i28.ch20
      M.N.i30.ch3
      M.N.i30.ch7
      M.N.i27.ch2
      M.N.i25.ch14
      M.N.i25.ch20
      M.N.i30.ch18
      M.N.i27.ch8
    }
    packet Pk8 id 16 group 1 {
      M.i29.ch4
      i28.ch17
      M.N.i30.ch4
      i28.ch14
      i28.ch8
      M.i29.ch7
      i28.ch11
      i26.ch0
    }
  } omit {
    M.N.i25.ch5
    i28.ch16
    M.N.i25.ch16
    i28.ch6
    M.N.i27.ch3
    M.N.i25.ch27
    M.N.i30.ch27
    M.N.i27.ch7
    M.N.i25.ch25
    M.i29.ch1
    i28.ch0
    M.N.i25.ch32
    i26.ch6
    M.N.i25.ch10
    i28.ch27
    M.N.i25.ch17
    M.N.i25.ch2
    M.N.i30.ch12
    i28.ch19
    M.N.i25.ch12
    M.N.i25.ch1
    M.N.i30.ch13
    i28.ch31
    M.i29.ch0
    M.N.i27.ch6
    M.N.i30.ch9
    M.N.i25.ch21
    M.N.i25.ch3
    M.N.i27.ch0
    M.N.i30.ch25
    i26.ch1
    i28.ch13
    M.i29.ch2
    M.N.i25.ch23
    i26.ch7
    i28.ch23
    M.N.i25.ch28
    M.N.i30.ch0
    M.N.i30.ch19
    i28.ch7
    M.N.i25.ch7
    M.N.i25.ch6
    M.N.i30.ch6
    i28.ch12
    i28.ch9
    M.N.i30.ch28
    M.N.i25.ch19
    i28.ch24
    i28.ch29
    M.N.i30.ch24
    M.i29.ch6
    M.i29.ch3
    i28.ch5
    M.N.i30.ch21
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 0 {
      i28.ch13
      M.N.i30.ch7
      i28.ch4
      i28.ch12
      M.N.i30.ch12
      i28.ch23
      M.N.i25.ch29
      M.N.i25.ch14
      M.N.i25.ch6
      M.N.i25.ch4
      i28.ch2
      i28.ch30
      i28.ch16
      i26.ch3
      M.N.i25.ch7
      M.N.i25.ch1
      M.N.i25.ch11
      M.N.i27.ch6
      M.N.i25.ch27
      M.N.i30.ch28
      M.i29.ch0
    }
    packet Pk1 group 1 {
      M.N.i25.ch28
      i28.ch11
      M.N.i25.ch26
      M.N.i30.ch27
      i28.ch18
      M.i29.ch1
      M.N.i25.ch19
      M.i29.ch8
      i28.ch21
      i28.ch10
      M.N.i25.ch5
      M.N.i30.ch3
      M.N.i30.ch11
      M.N.i27.ch1
      M.N.i30.ch29
      M.N.i27.ch7
      M.N.i30.ch5
      M.i29.ch7
      M.i29.ch4
      i28.ch14
      i28.ch22
    }
    packet Pk2 id 4 group 2 {
      i28.ch20
      M.N.i30.ch8
      i28.ch8
      M.N.i30.ch21
      M.N.i30.ch22
      M.N.i30.ch31
      i28.ch7
      M.N.i30.ch32
      i28.ch26
      M.N.i30.ch10
      M.i29.ch2
      i28.ch3
      M.N.i25.ch23
      M.N.i25.ch24
      i28.ch28
      M.N.i30.ch9
      M.i29.ch6
      M.N.i27.ch8
      M.N.i25.ch0
      i28.ch15
    }
  } omit {
    M.N.i27.ch3
    M.N.i30.ch6
    i28.ch6
    i28.ch9
    M.N.i30.ch13
    M.N.i30.ch15
    M.N.i27.ch4
    M.N.i25.ch17
    i28.ch29
    i28.ch25
    M.N.i25.ch2
    M.N.i27.ch0
    i26.ch6
    M.N.i30.ch4
    M.N.i25.ch21
    i26.ch7
    M.N.i27.ch5
    M.N.i30.ch1
    i28.ch31
    M.i29.ch3
    M.N.i25.ch10
    i28.ch27
    M.N.i30.ch23
    M.N.i25.ch13
    M.N.i25.ch18
    M.N.i30.ch24
    M.N.i25.ch3
    i26.ch1
    M.N.i25.ch20
    M.N.i30.ch14
    i28.ch32
    i28.ch24
    M.N.i25.ch22
    M.N.i30.ch2
    i28.ch0
    i26.ch8
    M.N.i30.ch20
    i26.ch0
    M.N.i30.ch26
    i26.ch4
    M.N.i30.ch17
    i26.ch2
    i26.ch5
    M.N.i30.ch0
    M.N.i25.ch32
    M.N.i25.ch16
    M.N.i27.ch2
    M.N.i30.ch16
    M.N.i30.ch19
    M.N.i25.ch8
    i28.ch17
    M.N.i30.ch25
    M.N.i25.ch9
    M.N.i25.ch15
    M.N.i25.ch25
    i28.ch1
    M.N.i25.ch12
    i28.ch5
    i28.ch19
    M.N.i30.ch18
    M.i29.ch5
    M.N.i30.ch30
    M.N.i25.ch31
    M.N.i25.ch30
  }
}
