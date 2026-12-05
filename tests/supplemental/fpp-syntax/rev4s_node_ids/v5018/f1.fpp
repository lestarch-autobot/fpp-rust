module M {
port P13(ref a0: S9, a1: T2, a2: M.S7)
}
passive component C26 {
  event port eventOut
  time get port timeGetOut
  product send port productSendOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  product request port productRequestOut
  text event port textEventOut
  product get port productGetOut
  command reg port cmdRegOut
  param get port prmGetOut
  command recv port cmdIn
  param set port prmSetOut
  product container cont8
  sync command cmd1()
  product container cont4
  telemetry ch4: I8 update on change
  product record rec30: U64 array
  param prm10: U64 default 1
  event ev1(a0: U8) severity diagnostic format "e {}"
  product container cont7
  product container cont2
  product record rec8: F64 array
  param prm2: F64 default 1
  guarded command cmd0()
  telemetry ch2: F64 update on change
  product record rec15: I8
  product container cont6
  product record rec11: T2
  product record rec24: U8
  sync command cmd3(a0: U16, a1: I16)
  product record rec26: I64
  telemetry ch1: F32 update on change
  product record rec27: T2
  param prm7: F32 default 1
  param prm11: I8 default 1
  output port po2: M.P14
  telemetry ch0: I32 update on change
  product record rec7: M.T8 array
  product record rec13: M.A3 array
  param prm0: I64 default 1
  product record rec29: string
  event ev4(a0: I16, a1: U16) severity diagnostic format "e {} {}"
  guarded command cmd4(a0: M.A3)
  param prm6: I16 default 1
  product record rec20: M.S7
  product record rec9: I16 array
  param prm1: F64 default 1
  event ev0(a0: S9) severity diagnostic format "e {}"
  product record rec28: I64 array
  product record rec23: U32
  product record rec32: I32
  param prm8: U16 default 1
  param prm4: I16 default 1
  param prm3: F32 default 1
  event ev6(a0: M.AaE4) severity warning low format "e {}"
  event ev5(a0: U16) severity diagnostic format "e {}"
  product container cont0
  product record rec1: U64
  product record rec31: M.A3
  output port po3: [6] M.N.P12
  product record rec21: I64
  product container cont1
  param prm9: U64 default 1
  product record rec0: I32
  product record rec17: U8
  param prm5: U64 default 1
  output port po1: [3] M.P13
  product record rec16: T2
  product record rec18: M.S7
  event ev3(a0: S9, a1: U32) severity diagnostic format "e {} {}"
  guarded command cmd5()
  product record rec25: I64
  product container cont3
  product record rec22: K.AaE1
  sync command cmd2(a0: I64, a1: T2)
  product record rec6: M.S7 array
  product record rec3: T2
  product container cont5
  product record rec19: S9 array
  product record rec10: S9
  product record rec4: S9
  product record rec33: T2
  product record rec2: T2
  sync input port pi4: [1] M.P13
  product record rec5: U32 array
  product record rec14: S9
  guarded input port pi0: [3] K.P15
  telemetry ch3: F64
  product record rec12: I16
  event ev2() severity activity high format "e"
}
module M {
state machine SM16 {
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
  choice C0 { if g0 enter C1 else enter C2 }
  choice C1 { if g0 enter C2 else enter C4 }
  choice C2 { if g0 enter C3 else enter S2 }
  choice C3 { if g0 enter C4 else do { a0 } enter S1 }
  choice C4 { if g0 enter S0 else enter S3 }
  state S0 { on s21 do { a0 } enter S1
    on s28 do { a0 }
    on s4 if g0 enter S0
    on s0 do { a0, a0 } enter C2 }
  state S1 { on s9 enter S2
    on s26 enter C4
    on s11 enter C0
    on s28 enter S4
    on s22 enter S4 }
  state S2 { on s14 enter S3
    on s3 enter S2 }
  state S3 { on s2 enter S4
    on s28 if g0 enter S2
    on s29 do { a0, a0 } enter S1
    on s23 do { a0, a0 } enter S2
    on s27 enter S1
    on s22 do { a0 }
    initial enter Sub3
    state Sub3 }
  state S4 { on s6 do { a0, a0 } enter C0
    on s18 enter S4
    on s22 do { a0 } enter C0
    on s26 do { a0, a0 } enter S3
    on s29 do { a0 }
    on s2 do { a0 } enter S4 }
}
}
module M {
port P14()
}
deployment topology Top39 {
  import M.Top34
  import K.Top35
  instance M.i32
  import M.N.AaTop36
  instance M.i29
  instance i30
  instance M.Aai33
  instance M.BBi31
  connections G0 {
    M.i29.x1o2 -> M.Aai33.pi0
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      i30.ch23
    }
    packet Pk1 group 2 {
      i30.ch18
    }
    packet Pk2 id 4 group 3 {
      i30.ch7
    }
    packet Pk3 id 6 group 3 {
      i30.ch15
    }
    packet Pk4 group 3 {
      M.i32.ch1
    }
    packet Pk5 group 0 {
      M.Aai33.ch14
    }
    packet Pk6 id 12 group 2 {
      M.i32.ch3
    }
    packet Pk7 id 14 group 3 {
      M.Aai33.ch1
    }
    packet Pk8 id 16 group 2 {
      i30.ch27
    }
    packet Pk9 id 18 group 0 {
      M.Aai33.ch11
    }
    packet Pk10 id 20 group 2 {
      M.BBi31.ch0
      M.BBi31.ch0
    }
    packet Pk11 id 22 group 2 {
      i30.ch31
    }
    packet Pk12 id 24 group 3 {
      M.Aai33.ch3
      M.Aai33.ch3
    }
    packet Pk13 id 26 group 1 {
      M.Aai33.ch15
    }
    packet Pk14 group 2 {
      M.Aai33.ch30
    }
    packet Pk15 group 3 {
      M.i29.ch4
    }
    packet Pk16 group 1 {
      M.Aai33.ch12
    }
    packet Pk17 id 34 group 1 {
      i30.ch26
    }
    packet Pk18 group 1 {
      i30.ch30
      i30.ch30
    }
    packet Pk19 group 3 {
      
    }
    packet Pk20 group 3 {
      M.Aai33.ch12
    }
    packet Pk21 id 42 group 1 {
      
    }
    packet Pk22 id 44 group 3 {
      
    }
    packet Pk23 id 46 group 1 {
      
    }
    packet Pk24 group 1 {
      
    }
    packet Pk25 group 0 {
      M.Aai33.ch11
    }
    packet Pk26 id 52 group 1 {
      
    }
    packet Pk27 id 54 group 2 {
      
    }
    packet Pk28 group 1 {
      
    }
    packet Pk29 group 0 {
      
    }
    packet Pk30 group 1 {
      
    }
    packet Pk31 id 62 group 0 {
      
    }
    packet Pk32 group 1 {
      
    }
  } omit {
    M.Aai33.ch26
    M.Aai33.ch9
    M.BBi31.ch2
    M.BBi31.ch7
    i30.ch5
    i30.ch12
    M.Aai33.ch13
    i30.ch0
    M.i32.ch4
    M.Aai33.ch16
    M.BBi31.ch1
    M.Aai33.ch24
    i30.ch32
    M.Aai33.ch32
    M.i29.ch2
    i30.ch24
    i30.ch28
    i30.ch6
    i30.ch20
    i30.ch22
    M.BBi31.ch5
    M.i29.ch1
    i30.ch1
    i30.ch3
    M.Aai33.ch5
    i30.ch19
    M.Aai33.ch29
    i30.ch8
    i30.ch29
    M.Aai33.ch0
    i30.ch4
    i30.ch2
    M.Aai33.ch8
    M.Aai33.ch20
    M.Aai33.ch28
    M.Aai33.ch21
    i30.ch16
    M.Aai33.ch31
    M.i29.ch3
    M.BBi31.ch3
    M.Aai33.ch6
    M.Aai33.ch22
    i30.ch9
    M.Aai33.ch10
    i30.ch21
    M.BBi31.ch6
    M.Aai33.ch25
    i30.ch11
    M.i29.ch0
    i30.ch14
    M.Aai33.ch23
    i30.ch25
    i30.ch13
    M.i32.ch0
    M.BBi31.ch4
    M.Aai33.ch17
    M.Aai33.ch7
    M.BBi31.ch8
    M.Aai33.ch19
    i30.ch17
    i30.ch10
    M.i32.ch2
    M.Aai33.ch27
    M.Aai33.ch4
    M.Aai33.ch2
    i30.ch23
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 3 {
      i30.ch22
      M.Aai33.ch21
    }
    packet Pk1 group 2 {
      i30.ch14
      M.BBi31.ch7
    }
    packet Pk2 id 4 group 2 {
      i30.ch11
      M.i29.ch3
    }
    packet Pk3 group 2 {
      M.Aai33.ch16
      M.Aai33.ch14
    }
    packet Pk4 group 1 {
      i30.ch27
    }
    packet Pk5 group 3 {
      i30.ch31
    }
    packet Pk6 group 1 {
      i30.ch15
    }
    packet Pk7 id 14 group 0 {
      M.Aai33.ch23
    }
    packet Pk8 id 16 group 3 {
      i30.ch9
    }
    packet Pk9 group 3 {
      M.Aai33.ch24
    }
    packet Pk10 id 20 group 1 {
      i30.ch26
    }
    packet Pk11 id 22 group 0 {
      i30.ch12
    }
    packet Pk12 group 1 {
      i30.ch28
    }
    packet Pk13 group 1 {
      M.Aai33.ch1
    }
    packet Pk14 id 28 group 0 {
      M.BBi31.ch6
    }
    packet Pk15 group 0 {
      i30.ch16
    }
    packet Pk16 id 32 group 1 {
      i30.ch17
    }
  } omit {
    M.Aai33.ch0
    M.Aai33.ch3
    M.Aai33.ch6
    M.i32.ch1
    i30.ch24
    M.i29.ch2
    M.Aai33.ch10
    M.i32.ch2
    M.i29.ch1
    M.Aai33.ch28
    M.BBi31.ch2
    i30.ch4
    i30.ch23
    M.BBi31.ch0
    M.Aai33.ch11
    M.Aai33.ch29
    i30.ch7
    M.Aai33.ch17
    M.Aai33.ch5
    i30.ch0
    M.Aai33.ch8
    i30.ch32
    M.BBi31.ch8
    M.Aai33.ch19
    i30.ch18
    M.Aai33.ch25
    i30.ch5
    M.Aai33.ch31
    i30.ch6
    M.i32.ch3
    i30.ch29
    M.BBi31.ch5
    M.Aai33.ch26
    i30.ch20
    i30.ch13
    M.BBi31.ch3
    M.BBi31.ch1
    M.Aai33.ch30
    i30.ch3
    i30.ch21
    i30.ch30
    M.Aai33.ch27
    M.Aai33.ch22
    M.Aai33.ch13
    M.Aai33.ch7
    M.Aai33.ch9
    i30.ch8
    M.Aai33.ch4
    M.Aai33.ch12
    M.Aai33.ch32
    i30.ch10
    i30.ch25
    i30.ch2
    M.i32.ch0
    M.Aai33.ch20
    M.i29.ch4
    M.Aai33.ch15
    M.BBi31.ch4
    M.i32.ch4
    M.Aai33.ch18
    i30.ch1
    M.Aai33.ch2
    M.i29.ch0
    i30.ch19
    i30.ch22
  }
}
module M {
active component C24 {
  product request port productRequestOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  time get port timeGetOut
  param get port prmGetOut
  command recv port cmdIn
  telemetry port tlmOut
  product send port productSendOut
  command resp port cmdResponseOut
  product get port productGetOut
  event port eventOut
  param set port prmSetOut
  text event port textEventOut
  output port po0: M.N.P11
  import M.If21
  async command NOP
  telemetry ch0: U8 id 0x0 update on change
  telemetry ch1: U64 id 0x3 update on change
  telemetry ch2: F32 id 0x6 update on change
  telemetry ch3: M.A3 id 0x9 update on change
  telemetry ch4: I8 update on change
  event ev0(a0: U64, a1: M.S7) severity diagnostic id 0x0 format "e {} {}"
  event ev1(a0: K.AaE1) severity activity high format "e {}"
  event ev2() severity diagnostic id 0x6 format "e"
  sync command cmd0()
  async command cmd1(a0: F64, a1: M.S7)
  async command cmd2(a0: T2, a1: U32)
  sync command cmd3()
  async command cmd4()
  param prm0: U8 default 1 id 0x0
  param prm1: U16 default 1 id 0x3
  param prm2: I64 default 1 id 0x6
  param prm3: U64 default 1 id 0x9
  param prm4: U64 default 1 id 0xC
  param prm5: I32 default 1
  param prm6: U64 default 1
  param prm7: F64 default 1 id 0x15
  param prm8: I32 default 1
  param prm9: U32 default 1
  param prm10: I32 default 1 id 0x1E
  param prm11: U8 default 1
  product record rec0: M.S7
  product record rec1: M.T8 array id 0x3
  product container cont0
  product container cont1
  product container cont2
  product container cont3
  product container cont4
  internal port ip0(a0: I8)
  internal port ip1(a0: M.T8)
  internal port ip2(a0: I64, a1: M.A3)
  internal port ip3(a0: string, a1: M.A3)
  internal port ip4(a0: M.AaE4, a1: K.AaE1)
  internal port ip5()
  internal port ip6(a0: S9)
  internal port ip7(a0: I32, a1: T2)
  internal port ip8(a0: M.S7, a1: F32)
  state machine instance smi0: M.SM19
  state machine instance smi1: M.SM16
  state machine instance smi2: M.SM16
  state machine instance smi3: K.SM20
  state machine instance smi4: K.SM20
}
}
deployment topology BBTop42 {
  instance M.i29
  instance i30
  instance M.Aai33
  instance M.BBi31
  instance M.i32
  connections G0 {
    M.i29.x1o5 -> M.i29.pi4[0]
    M.i32.po1 -> M.i32.pi4
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.i29.ch3
      M.Aai33.ch16
      i30.ch10
      M.Aai33.ch8
      M.BBi31.ch0
      i30.ch12
      i30.ch4
      i30.ch31
      i30.ch26
      M.Aai33.ch28
      M.Aai33.ch27
      M.Aai33.ch22
      M.Aai33.ch29
      M.Aai33.ch15
      M.i32.ch0
      M.BBi31.ch2
      M.Aai33.ch25
    }
    packet Pk1 group 1 {
      M.Aai33.ch18
      M.Aai33.ch17
      M.i29.ch1
      M.BBi31.ch7
      M.Aai33.ch12
      M.Aai33.ch24
      M.BBi31.ch5
      M.i32.ch1
      M.Aai33.ch11
      M.Aai33.ch6
      M.Aai33.ch0
      i30.ch13
      i30.ch3
      M.i29.ch0
      i30.ch21
      i30.ch6
      M.BBi31.ch4
    }
    packet Pk2 group 3 {
      M.BBi31.ch8
      i30.ch16
      M.i32.ch2
      i30.ch2
      i30.ch20
      M.i32.ch4
      M.Aai33.ch23
      i30.ch5
      i30.ch30
      i30.ch27
      i30.ch0
      M.Aai33.ch5
      M.Aai33.ch30
      i30.ch1
      M.Aai33.ch31
      i30.ch7
      M.Aai33.ch9
    }
    packet Pk3 id 6 group 0 {
      M.Aai33.ch32
      M.i32.ch3
      i30.ch22
      M.BBi31.ch1
      M.Aai33.ch14
      M.Aai33.ch3
      M.Aai33.ch10
      i30.ch25
      M.i29.ch4
      i30.ch11
      M.Aai33.ch2
      M.BBi31.ch6
      M.BBi31.ch3
      i30.ch9
      i30.ch15
      M.Aai33.ch26
    }
    packet Pk4 id 8 group 3 {
      M.Aai33.ch19
      M.Aai33.ch4
      M.Aai33.ch7
      i30.ch28
      M.Aai33.ch13
      i30.ch24
      i30.ch17
      M.Aai33.ch1
      i30.ch23
      i30.ch32
      M.Aai33.ch20
      M.i29.ch2
      M.Aai33.ch21
      i30.ch19
      i30.ch18
      i30.ch29
    }
  } omit {
    i30.ch8
    i30.ch14
  }
  telemetry packets PS1 {
    packet Pk0 group 0 {
      i30.ch1
    }
    packet Pk1 id 2 group 2 {
      i30.ch22
    }
    packet Pk2 group 2 {
      i30.ch12
    }
    packet Pk3 id 6 group 0 {
      M.Aai33.ch14
    }
    packet Pk4 group 3 {
      i30.ch29
    }
    packet Pk5 id 10 group 2 {
      M.Aai33.ch2
    }
    packet Pk6 group 1 {
      M.Aai33.ch19
    }
    packet Pk7 group 2 {
      M.BBi31.ch2
    }
    packet Pk8 group 3 {
      M.Aai33.ch1
      M.Aai33.ch1
    }
    packet Pk9 group 0 {
      M.BBi31.ch8
      M.BBi31.ch8
    }
    packet Pk10 id 20 group 3 {
      M.BBi31.ch0
    }
    packet Pk11 id 22 group 2 {
      i30.ch25
    }
    packet Pk12 group 2 {
      i30.ch18
    }
    packet Pk13 id 26 group 2 {
      M.Aai33.ch9
    }
    packet Pk14 group 0 {
      M.Aai33.ch27
    }
    packet Pk15 id 30 group 2 {
      M.Aai33.ch31
    }
    packet Pk16 id 32 group 3 {
      M.Aai33.ch8
    }
    packet Pk17 id 34 group 0 {
      M.BBi31.ch5
    }
    packet Pk18 id 36 group 1 {
      i30.ch27
    }
    packet Pk19 id 38 group 1 {
      i30.ch9
    }
    packet Pk20 id 40 group 1 {
      
    }
    packet Pk21 id 42 group 0 {
      
    }
    packet Pk22 group 3 {
      
    }
    packet Pk23 group 3 {
      
    }
    packet Pk24 group 1 {
      
    }
    packet Pk25 group 0 {
      
    }
    packet Pk26 id 52 group 1 {
      
    }
    packet Pk27 group 0 {
      
    }
    packet Pk28 id 56 group 3 {
      
    }
    packet Pk29 id 58 group 0 {
      
    }
    packet Pk30 id 60 group 3 {
      
    }
    packet Pk31 id 62 group 1 {
      
    }
    packet Pk32 group 3 {
      
    }
    packet Pk33 id 66 group 3 {
      
    }
  } omit {
    i30.ch21
    M.Aai33.ch26
    i30.ch26
    i30.ch28
    i30.ch2
    i30.ch20
    M.Aai33.ch3
    i30.ch31
    i30.ch5
    M.i32.ch4
    i30.ch6
    i30.ch0
    M.i29.ch0
    M.i29.ch2
    M.Aai33.ch5
    M.Aai33.ch28
    M.BBi31.ch7
    M.i32.ch1
    M.i32.ch3
    M.Aai33.ch4
    M.Aai33.ch10
    M.Aai33.ch7
    M.Aai33.ch11
    i30.ch14
    M.i29.ch1
    M.Aai33.ch0
    i30.ch10
    i30.ch24
    i30.ch4
    M.Aai33.ch29
    M.Aai33.ch12
    i30.ch32
    M.Aai33.ch15
    i30.ch13
    i30.ch30
    M.Aai33.ch30
    M.Aai33.ch18
    M.i32.ch0
    M.Aai33.ch25
    M.i32.ch2
    M.Aai33.ch17
    i30.ch11
    M.BBi31.ch3
    M.BBi31.ch4
    M.i29.ch3
    i30.ch7
    M.Aai33.ch6
    M.i29.ch4
    i30.ch8
    M.Aai33.ch20
    M.Aai33.ch24
    i30.ch19
    i30.ch15
    M.BBi31.ch1
    M.Aai33.ch22
    i30.ch3
    M.Aai33.ch13
    M.Aai33.ch32
    M.Aai33.ch16
    i30.ch16
    M.Aai33.ch21
    M.Aai33.ch23
    i30.ch17
    i30.ch23
    M.BBi31.ch6
  }
}
module M {
instance Aai33: M.N.C28 base id 0x50000
}
module M {
deployment topology Top41 {
  import M.N.AaTop36
  instance M.i32
  instance M.BBi31
  instance M.i29
  instance i30
  import M.Top40
  instance M.Aai33
  connections G0 {
    M.i29.po0 -> M.BBi31.pi0
    M.BBi31.po7 -> M.i29.x1i6[0]
    M.i29.x0o5 -> M.BBi31.pi6
    M.i29.x1o5 -> M.i32.pi4[0]
    M.i32.po1 -> M.BBi31.pi0
    M.i32.po3[0] -> M.i29.x1i4
    M.BBi31.po7[1] -> M.i29.x0i1
    M.BBi31.po1[0] -> M.BBi31.pi3
  }
  connections G1 {
    M.i29.x1o3[0] -> M.Aai33.pi4
    M.i29.po1[0] -> M.BBi31.pi0[3]
    M.BBi31.po1[1] -> M.BBi31.pi3
  }
  connections G2 {
    M.i29.x0o2[0] -> M.i32.pi4[0]
  }
  connections G3 {
    M.i29.x0o5[1] -> M.Aai33.pi0
  }
  connections G4 {
    M.i32.po3[1] -> M.BBi31.pi8
    M.i32.po3 -> M.i29.x0i7
  }
  connections G5 {
    M.i32.po2[0] -> M.BBi31.pi3
  }
}
}
module K {
port P15(a0: T2)
}
active component C25 {
  telemetry port tlmOut
  command recv port cmdIn
  param set port prmSetOut
  product send port productSendOut
  time get port timeGetOut
  product request port productRequestOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  event port eventOut
  command resp port cmdResponseOut
  param get port prmGetOut
  product get port productGetOut
  text event port textEventOut
  output port po0: [1] M.P13
  output port po1: [1] M.P13
  output port po2: [2] M.P13
  output port po3: [3] K.P15
  guarded input port pi4: M.P13
  import M.If22
  async command NOP
  telemetry ch0: T2
  telemetry ch1: M.T8 update on change
  telemetry ch2: U32 id 0x6
  telemetry ch3: M.AaE4
  telemetry ch4: M.A3 update on change
  event ev0(a0: T2) severity diagnostic id 0x0 format "e {}"
  event ev1() severity warning low id 0x3 format "e"
  event ev2(a0: U16, a1: K.AaE1) severity diagnostic format "e {} {}"
  event ev3(a0: M.T8, a1: I8) severity activity high id 0x9 format "e {} {}"
  event ev4(a0: I64, a1: F32) severity warning low id 0xC format "e {} {}"
  event ev5(a0: M.AaE4) severity diagnostic format "e {}"
  event ev6() severity activity high format "e"
  event ev7(a0: string size 15) severity activity high id 0x15 format "e {}"
  event ev8(a0: string) severity warning low format "e {}"
  event ev9() severity diagnostic id 0x1B format "e"
  event ev10() severity activity high format "e"
  event ev11() severity warning low format "e"
  event ev12() severity diagnostic format "e"
  event ev13(a0: M.T8) severity diagnostic id 0x27 format "e {}"
  event ev14() severity warning low format "e"
  event ev15(a0: M.S7) severity warning low id 0x2D format "e {}"
  event ev16(a0: F64, a1: I32) severity warning low id 0x30 format "e {} {}"
  param prm0: I32 default 1
  param prm1: U16 default 1
  param prm2: I32 default 1 id 0x6
  product record rec0: U8 id 0x0
  product record rec1: I64
  product record rec2: U16 id 0x6
  product record rec3: U32 id 0x9
  product record rec4: M.AaE4
  product record rec5: K.AaE1
  product record rec6: T2 array
  product container cont0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  state machine instance smi0: M.N.SM18
  state machine instance smi1: K.SM20
  state machine instance smi2: K.SM20
  state machine instance smi3: K.SM17
  state machine instance smi4: K.SM20
  state machine instance smi5: M.SM16
  state machine instance smi6: M.SM16
  state machine instance smi7: M.SM16
  state machine instance smi8: K.SM17
}
module M {
module N {
topology AaTop36 {
  import K.Top35
  instance M.BBi31
  instance i30
  instance M.i29
  instance M.i32
  instance M.Aai33
  connections G0 {
    M.BBi31.po7[0] -> M.i29.x0i1[0]
    M.BBi31.po7 -> M.i29.x1i6
    M.i32.po3 -> M.i29.x0i1
    M.BBi31.po5 -> M.i29.x0i6[0]
    M.i32.po2[0] -> M.Aai33.pi0
    M.i32.po1 -> M.BBi31.pi0[5]
    M.i29.x0o4 -> M.BBi31.pi8[1]
    M.i32.po3 -> M.i29.x0i1[1]
    M.BBi31.po1 -> i30.pi0[0]
    M.i29.x0o5[0] -> M.BBi31.pi3
    M.i29.po3 -> M.BBi31.pi2[2]
    M.i29.x0o8 -> i30.pi4[0]
    M.i29.po0[0] -> M.i32.pi4
    M.i32.po3 -> M.i29.x0i1[0]
    M.i29.x0o2 -> M.i29.pi4[0]
    M.i29.x0o3 -> i30.pi1[0]
    M.i32.po3 -> M.BBi31.pi8[2]
  }
  connections G1 {
    M.BBi31.po1 -> i30.pi0[0]
    M.i29.x1o5[0] -> M.i32.pi4[0]
    M.i29.x1o3 -> M.Aai33.pi3
  }
}
}
}
module K {
deployment topology Top38 {
  instance M.i29
  instance i30
  instance M.BBi31
  connections G0 {
    M.BBi31.po1 -> M.BBi31.pi6
    M.i29.po1 -> M.BBi31.pi0[3]
    M.i29.x0o4 -> M.i29.x0i7
    M.i29.x1o2 -> i30.pi0
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      
    }
    packet Pk1 group 1 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 group 3 {
      
    }
    packet Pk4 id 8 group 3 {
      
    }
    packet Pk5 id 10 group 3 {
      
    }
    packet Pk6 group 2 {
      
    }
    packet Pk7 group 3 {
      
    }
    packet Pk8 id 16 group 0 {
      
    }
    packet Pk9 id 18 group 0 {
      
    }
    packet Pk10 group 1 {
      
    }
    packet Pk11 id 22 group 0 {
      
    }
    packet Pk12 id 24 group 0 {
      
    }
    packet Pk13 group 0 {
      
    }
    packet Pk14 id 28 group 2 {
      
    }
    packet Pk15 id 30 group 1 {
      
    }
    packet Pk16 group 1 {
      
    }
  } omit {
    i30.ch9
    i30.ch31
    i30.ch3
    i30.ch17
    i30.ch16
    i30.ch27
    M.BBi31.ch0
    M.BBi31.ch1
    i30.ch19
    M.BBi31.ch6
    i30.ch21
    i30.ch25
    M.BBi31.ch3
    i30.ch30
    i30.ch32
    M.BBi31.ch4
    i30.ch1
    i30.ch24
    i30.ch4
    i30.ch6
    M.i29.ch2
    i30.ch0
    i30.ch15
    M.i29.ch3
    i30.ch23
    i30.ch10
    M.i29.ch4
    i30.ch11
    i30.ch8
    i30.ch7
    i30.ch18
    i30.ch2
    M.BBi31.ch2
    i30.ch14
    i30.ch12
    M.BBi31.ch5
    i30.ch20
    i30.ch5
    i30.ch29
    i30.ch22
    M.BBi31.ch8
    M.i29.ch0
    i30.ch28
    i30.ch26
    M.i29.ch1
    i30.ch13
    M.BBi31.ch7
  }
  telemetry packets PS1 {
    packet Pk0 group 0 {
      i30.ch29
      i30.ch6
      i30.ch8
    }
    packet Pk1 group 0 {
      i30.ch2
      i30.ch10
      M.i29.ch4
    }
    packet Pk2 id 4 group 1 {
      i30.ch7
      M.BBi31.ch0
      i30.ch27
    }
    packet Pk3 id 6 group 2 {
      i30.ch32
      i30.ch22
      M.BBi31.ch4
    }
    packet Pk4 group 2 {
      i30.ch11
      i30.ch16
      M.BBi31.ch1
    }
    packet Pk5 group 2 {
      i30.ch23
      M.i29.ch2
      i30.ch24
    }
    packet Pk6 group 1 {
      i30.ch13
      i30.ch19
      M.i29.ch1
    }
    packet Pk7 group 3 {
      i30.ch20
      i30.ch0
      i30.ch17
    }
    packet Pk8 group 2 {
      i30.ch30
      i30.ch3
      i30.ch14
    }
    packet Pk9 id 18 group 0 {
      i30.ch26
      M.i29.ch3
      i30.ch4
    }
    packet Pk10 id 20 group 0 {
      M.BBi31.ch2
      M.BBi31.ch3
      i30.ch5
    }
    packet Pk11 id 22 group 0 {
      i30.ch31
      M.BBi31.ch5
    }
    packet Pk12 id 24 group 2 {
      i30.ch15
      i30.ch28
    }
    packet Pk13 group 0 {
      M.BBi31.ch6
      i30.ch1
    }
    packet Pk14 group 2 {
      i30.ch12
      M.i29.ch0
    }
    packet Pk15 id 30 group 3 {
      i30.ch9
      i30.ch21
    }
    packet Pk16 id 32 group 1 {
      i30.ch25
      M.BBi31.ch8
    }
  } omit {
    i30.ch18
    M.BBi31.ch7
  }
}
}
module M {
dictionary constant c5 = 2
}
module K {
state machine SM17 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  initial enter S0
  choice C0 { if g1 enter S0 else enter S19 }
  state S0 { on s0 enter S1
    on s1 if g0 enter S14 }
  state S1 { on s3 enter S2 }
  state S2 { on s2 enter S3 }
  state S3 { on s1 enter S4 }
  state S4 { on s3 enter S5 }
  state S5 { on s1 enter S6
    on s2 enter S14 }
  state S6 { on s3 enter S7
    on s1 enter S9
    on s2 enter S8
    on s0 enter S0 }
  state S7 { on s3 enter S8 }
  state S8 { on s0 enter S9
    on s2 if g1 enter S30
    on s1 enter S31
    on s3 enter C0 }
  state S9 { on s1 enter S10
    on s2 enter S11
    on s0 if g0 enter S7
    on s3 enter S10 }
  state S10 { on s1 enter S11 }
  state S11 { on s0 enter S12 }
  state S12 { on s2 enter S13 }
  state S13 { on s2 enter S14
    on s0 if g1 enter S15 }
  state S14 { on s3 enter S15
    on s2 enter S8
    on s1 enter S26 }
  state S15 { on s0 enter S16
    on s2 if g0 enter S24
    on s1 if g0 enter S6
    on s3 if g1 enter C0 }
  state S16 { on s0 enter S17 }
  state S17 { on s1 enter S18
    initial enter Sub17
    state Sub17 }
  state S18 { on s0 enter S19
    on s1 enter S18
    on s3 enter S1
    on s2 if g0 enter C0 }
  state S19 { on s1 enter S20
    on s0 enter S32
    on s3 if g1 enter S29
    on s2 enter C0 }
  state S20 { on s3 enter S21
    on s2 enter S11
    on s0 if g1 enter C0
    on s1 enter S2 }
  state S21 { on s3 enter S22 }
  state S22 { on s1 enter S23
    on s2 enter C0
    on s0 enter S16
    on s3 if g1 enter S18 }
  state S23 { on s1 enter S24
    on s3 if g1 enter S13
    on s2 enter C0
    on s0 if g1 enter S12 }
  state S24 { on s2 enter S25
    on s1 enter C0
    on s0 enter S7
    on s3 if g1 enter C0
    initial enter Sub24
    state Sub24 }
  state S25 { on s3 enter S26
    on s2 enter C0
    on s0 if g0 enter C0
    on s1 enter C0 }
  state S26 { on s2 enter S27
    on s0 enter S9 }
  state S27 { on s2 enter S28
    on s3 enter S3 }
  state S28 { on s3 enter S29
    on s1 enter S12
    on s0 if g1 enter C0
    on s2 enter C0 }
  state S29 { on s1 enter S30
    on s0 enter S10 }
  state S30 { on s3 enter S31
    on s2 if g0 enter S3
    on s0 enter S14 }
  state S31 { on s1 enter S32
    on s2 if g1 enter S18
    on s3 enter S28 }
  state S32 { on s1 enter C0
    initial enter Sub32
    state Sub32 }
}
}
module M {
topology Top40 {
  instance i30
  instance M.BBi31
  instance M.i29
  import K.Top35
  instance M.Aai33
  instance M.i32
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  command connections instance Fx.cmdDisp { i30, M.i32, M.BBi31, M.i29, M.Aai33 }
  telemetry connections instance Fx.tlmDb
  text event connections instance Fx.txtLog
  event connections instance Fx.evLog
  connections G0 {
    M.BBi31.po7 -> M.i29.x1i6[2]
    M.i32.po1[0] -> M.i32.pi4
    M.i29.x0o2[0] -> M.i32.pi4
  }
  connections G1 {
    M.i29.x1o3[0] -> M.Aai33.pi3
    M.BBi31.po7 -> M.i29.x0i7[0]
  }
  connections G2 {
    M.BBi31.po5[0] -> M.i29.x1i1
    M.i32.po3 -> M.i29.x1i4
  }
  connections G3 {
    M.i32.po2[0] -> M.BBi31.pi6[0]
    M.i29.x1o5 -> M.i32.pi4
    M.i29.x0o8 -> i30.pi4
    M.i32.po3[1] -> M.i29.x0i1[0]
  }
  connections G4 {

  }
}
}
module M {
topology Top34 {
  instance M.i32
  instance M.i29
  instance M.Aai33
  instance i30
  instance M.BBi31
  connections G0 {
    M.i29.po0 -> M.i32.pi4
    M.i32.po3 -> M.i29.x0i1
    M.i32.po3 -> M.i29.x0i1
    M.BBi31.po5 -> M.Aai33.pi2[5]
  }
}
}
module M {
module N {
port P11(ref a0: F32, a1: M.S7, ref a2: U64)
}
}
module M {
module N {
passive component C28 {
  sync product recv port productRecvIn
  time get port timeGetOut
  product get port productGetOut
  text event port textEventOut
  param get port prmGetOut
  param set port prmSetOut
  event port eventOut
  command resp port cmdResponseOut
  product send port productSendOut
  command recv port cmdIn
  telemetry port tlmOut
  command reg port cmdRegOut
  product request port productRequestOut
  guarded input port pi0: M.P14
  guarded input port pi1: [3] M.N.P11
  guarded input port pi2: [6] M.P10
  guarded input port pi3: [3] K.P15
  guarded input port pi4: [6] K.P15
  telemetry ch0: U8 id 0x0 update on change
  telemetry ch1: T2
  telemetry ch2: I8 update on change
  telemetry ch3: I8 id 0x9
  telemetry ch4: U8
  telemetry ch5: I16 update on change
  telemetry ch6: I64 update on change
  telemetry ch7: M.AaE4 id 0x15 update on change
  telemetry ch8: I16 id 0x18 update on change
  telemetry ch9: I8 update on change
  telemetry ch10: I16 id 0x1E
  telemetry ch11: M.S7
  telemetry ch12: T2 id 0x24
  telemetry ch13: M.AaE4
  telemetry ch14: I32 id 0x2A update on change
  telemetry ch15: U16 id 0x2D
  telemetry ch16: I64 id 0x30
  telemetry ch17: M.A3
  telemetry ch18: M.T8 update on change
  telemetry ch19: M.T8 id 0x39 update on change
  telemetry ch20: U64 id 0x3C update on change
  telemetry ch21: U16 update on change
  telemetry ch22: I32 id 0x42
  telemetry ch23: M.S7
  telemetry ch24: U64 update on change
  telemetry ch25: F64
  telemetry ch26: K.AaE1 id 0x4E update on change
  telemetry ch27: I16
  telemetry ch28: M.AaE4 update on change
  telemetry ch29: F32 id 0x57
  telemetry ch30: M.A3 update on change
  telemetry ch31: T2 id 0x5D
  telemetry ch32: I64 update on change
  event ev0(a0: bool) severity warning low id 0x0 format "e {}"
  event ev1() severity warning low format "e"
  event ev2(a0: string, a1: I8) severity activity high format "e {} {}"
  event ev3() severity activity high format "e"
  event ev4() severity diagnostic id 0xC format "e"
  event ev5() severity warning low format "e"
  event ev6() severity diagnostic id 0x12 format "e"
  event ev7(a0: M.T8, a1: I32) severity diagnostic format "e {} {}"
  event ev8(a0: U32) severity diagnostic format "e {}"
  event ev9(a0: U8, a1: S9) severity activity high id 0x1B format "e {} {}"
  event ev10() severity activity high format "e"
  event ev11(a0: I64) severity activity high id 0x21 format "e {}"
  event ev12(a0: M.T8, a1: K.AaE1) severity warning low id 0x24 format "e {} {}"
  event ev13(a0: M.S7) severity warning low format "e {}"
  event ev14(a0: M.A3, a1: K.AaE1) severity diagnostic id 0x2A format "e {} {}"
  event ev15(a0: M.S7) severity warning low id 0x2D format "e {}"
  event ev16(a0: K.AaE1, a1: M.S7) severity diagnostic format "e {} {}"
  event ev17(a0: K.AaE1, a1: M.AaE4) severity diagnostic id 0x33 format "e {} {}"
  event ev18(a0: I8) severity diagnostic format "e {}"
  event ev19(a0: T2) severity warning low format "e {}"
  event ev20() severity diagnostic format "e"
  event ev21(a0: K.AaE1) severity warning low id 0x3F format "e {}"
  event ev22() severity diagnostic id 0x42 format "e"
  event ev23() severity activity high format "e"
  event ev24(a0: M.S7, a1: K.AaE1) severity warning low format "e {} {}"
  event ev25(a0: U32) severity warning low format "e {}"
  event ev26(a0: M.AaE4, a1: M.T8) severity diagnostic format "e {} {}"
  event ev27(a0: S9) severity warning low id 0x51 format "e {}"
  event ev28() severity activity high id 0x54 format "e"
  event ev29(a0: K.AaE1) severity diagnostic id 0x57 format "e {}"
  event ev30() severity diagnostic id 0x5A format "e"
  event ev31(a0: K.AaE1) severity warning low id 0x5D format "e {}"
  event ev32(a0: M.A3, a1: U32) severity diagnostic format "e {} {}"
  event ev33() severity warning low id 0x63 format "e"
  sync command cmd0(a0: U32) opcode 0x1
  guarded command cmd1()
  sync command cmd2(a0: M.T8, a1: I8) opcode 0x7
  guarded command cmd3(a0: string, a1: M.T8) opcode 0xA
  guarded command cmd4(a0: M.AaE4)
  param prm0: I8 default 1
  param prm1: U32 default 1
  param prm2: U64 default 1 id 0x6
  param prm3: U64 default 1 id 0x9
  param prm4: I64 default 1 id 0xC
  param prm5: U8 default 1 id 0xF
  param prm6: I16 default 1 id 0x12
  product record rec0: I8
  product record rec1: T2 id 0x3
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
}
}
}
module K {
enum AaE1: U8 { K0, K1, K2, K3, K4 }
}
