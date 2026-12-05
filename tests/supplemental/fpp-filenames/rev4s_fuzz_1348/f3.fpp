module M {
module N {
instance i38: M.C13 base id 0x190000
}
}
module M {
instance i45: M.C12 base id 0x200000
}
instance i37: M.C13 base id 0x180000
module M {
port P8()
}
state machine SM9 {
  action a0
  action a1
  action a2
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  initial enter C0
  choice C0 { if g0 enter S0 else do { a1 } enter S18 }
  state S0 { on s2 enter S1
    on s0 enter S32
    on s1 do { a0 }
    initial enter Sub0
    state Sub0 }
  state S1 { on s2 do { a0 } enter S2 }
  state S2 { on s2 do { a2 } enter S3
    on s1 if g0 enter C0
    on s0 do { a2 }
    initial enter Sub2
    state Sub2 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 enter S5 }
  state S5 { on s0 do { a0 } enter S6
    on s2 do { a2 } }
  state S6 { on s1 do { a0, a2 } enter S7
    initial enter Sub6
    state Sub6 }
  state S7 { on s0 enter S8
    on s2 enter C0
    on s1 enter C0 }
  state S8 { on s1 enter S9 }
  state S9 { on s1 enter S10 }
  state S10 { on s2 enter S11 }
  state S11 { on s0 enter S12
    on s1 do { a1 }
    on s2 do { a0 } enter C0 }
  state S12 { on s1 do { a0, a2 } enter S13 }
  state S13 { on s0 enter S14
    on s2 enter C0
    initial enter Sub13
    state Sub13 }
  state S14 { on s2 do { a1, a0 } enter S15 }
  state S15 { on s2 do { a0 } enter S16
    on s0 enter S26
    on s1 if g1 enter C0 }
  state S16 { on s1 do { a1 } enter S17
    on s2 if g1 enter S4
    on s0 enter S32 }
  state S17 { on s0 enter S18 }
  state S18 { on s0 enter S19
    on s1 enter C0 }
  state S19 { on s2 do { a2 } enter S20
    on s0 if g0 do { a2, a0 } enter C0
    on s1 enter C0 }
  state S20 { on s2 enter S21 }
  state S21 { on s2 enter S22
    on s0 if g0 enter S15 }
  state S22 { on s2 enter S23 }
  state S23 { on s2 enter S24 }
  state S24 { on s0 enter S25
    on s2 do { a1 }
    on s1 enter C0 }
  state S25 { on s0 do { a2, a1 } enter S26
    on s2 if g0 enter S21 }
  state S26 { on s2 enter S27 }
  state S27 { on s1 enter S28
    on s0 enter S33
    on s2 if g1 do { a2, a2 } enter S10 }
  state S28 { on s1 enter S29
    on s2 if g1 enter C0 }
  state S29 { on s0 enter S30
    on s1 do { a2 } }
  state S30 { on s0 enter S31 }
  state S31 { on s1 enter S32
    on s0 if g0 enter C0 }
  state S32 { on s0 enter S33 }
  state S33 { on s2 enter C0 }
}
module M {
deployment topology Top53 {
  instance i37
  instance i43
  instance i29
  instance K.i25
  instance M.Aai46
  instance M.i14
  instance i40
  instance M.i27
  instance M.i16
  instance M.Aai39
  instance i18
  instance M.N.i32
  connections G0 {
    i29.po6[0] -> i29.pi11[2]
    i18.po8[0] -> i40.x0i6
    i43.po4[0] -> M.i14.x0i8
    i40.x1o4[0] -> i40.pi3[2]
    M.i16.po11 -> M.i16.pi10
    i37.po7 -> i18.pi3
    M.Aai39.x1o4 -> i37.x0i6
    M.i16.x0o2 -> M.i16.x0i9[0]
    i37.po11 -> M.i14.x1i0[1]
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.Aai46.ch7
      M.N.i32.ch4
      M.Aai46.ch11
      M.Aai46.ch5
      i43.ch7
      M.i27.ch9
      M.Aai39.ch8
      i40.ch9
      i29.ch6
      i43.ch2
      M.Aai39.ch9
      i37.ch9
      i18.ch7
      i37.ch2
    }
    packet Pk1 id 2 group 0 {
      M.Aai39.ch0
      K.i25.ch2
      M.Aai46.ch6
      M.i27.ch6
      M.i27.ch3
      M.i14.ch4
      i40.ch6
      i37.ch1
      i29.ch10
      M.i27.ch11
      i18.ch10
      i29.ch9
      M.i27.ch7
      M.Aai39.ch6
    }
    packet Pk2 id 4 group 0 {
      i40.ch0
      M.Aai39.ch4
      M.i16.ch2
      M.i14.ch1
      M.i14.ch3
      M.i14.ch8
      M.N.i32.ch6
      i29.ch0
      i29.ch1
      M.Aai46.ch9
      i18.ch5
      M.Aai39.ch3
      K.i25.ch5
      M.Aai39.ch1
    }
    packet Pk3 id 6 group 2 {
      K.i25.ch1
      M.N.i32.ch7
      M.i16.ch6
      M.i14.ch9
      K.i25.ch9
      i43.ch5
      M.i14.ch5
      i37.ch4
      i37.ch0
      M.Aai39.ch2
      i40.ch7
      M.N.i32.ch8
      M.Aai39.ch10
      M.i14.ch10
    }
    packet Pk4 group 1 {
      i18.ch8
      i37.ch10
      M.i14.ch11
      M.i16.ch4
      i43.ch9
      M.i27.ch4
      i29.ch11
      M.Aai46.ch2
      M.N.i32.ch5
      K.i25.ch7
      i37.ch6
      M.i27.ch2
      i37.ch8
      i43.ch0
    }
  } omit {
    i18.ch11
    M.Aai39.ch11
    i37.ch3
    i18.ch6
    M.i27.ch10
    i40.ch1
    i18.ch9
    i29.ch7
    M.i14.ch2
    i18.ch2
    M.Aai46.ch1
    i37.ch7
    M.N.i32.ch9
    M.i27.ch8
    M.Aai39.ch7
    i18.ch1
    i18.ch0
    M.i14.ch6
    i40.ch5
    M.N.i32.ch11
    i43.ch8
    M.N.i32.ch3
    M.Aai46.ch10
    i29.ch2
    M.i16.ch0
    M.i14.ch0
    i40.ch4
    i40.ch10
    i43.ch10
    K.i25.ch11
    i37.ch5
    i43.ch11
    i43.ch4
    M.i16.ch8
    M.N.i32.ch10
    i18.ch3
    i29.ch5
    M.Aai39.ch5
    M.i16.ch1
    i37.ch11
    M.i16.ch3
    M.i27.ch5
    K.i25.ch4
    i29.ch8
    M.i27.ch0
    K.i25.ch10
    K.i25.ch8
    M.Aai46.ch0
    i18.ch4
    M.i27.ch1
    M.i16.ch9
    M.N.i32.ch2
    i40.ch11
    M.i16.ch7
    i43.ch1
    M.N.i32.ch1
    i43.ch3
    i40.ch2
    M.i16.ch10
    M.i16.ch11
    M.Aai46.ch3
    K.i25.ch6
    M.Aai46.ch4
    M.i16.ch5
    M.N.i32.ch0
    i29.ch4
    M.i14.ch7
    M.Aai46.ch8
    i40.ch3
    i29.ch3
    K.i25.ch0
    i43.ch6
    K.i25.ch3
    i40.ch8
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      M.Aai46.ch11
    }
    packet Pk1 group 3 {
      i29.ch5
    }
    packet Pk2 group 0 {
      M.i27.ch11
    }
    packet Pk3 group 2 {
      M.Aai39.ch9
    }
    packet Pk4 id 8 group 1 {
      M.Aai39.ch10
    }
    packet Pk5 id 10 group 2 {
      i43.ch6
      i43.ch6
    }
    packet Pk6 id 12 group 2 {
      
    }
    packet Pk7 id 14 group 2 {
      
    }
    packet Pk8 id 16 group 1 {
      
    }
  } omit {
    M.i14.ch1
    M.N.i32.ch1
    M.i27.ch1
    i29.ch8
    i37.ch7
    M.i16.ch7
    M.i14.ch4
    i40.ch1
    i40.ch2
    K.i25.ch10
    M.i16.ch5
    M.i27.ch3
    M.Aai46.ch1
    M.i14.ch5
    i40.ch8
    M.i16.ch8
    M.Aai46.ch2
    M.N.i32.ch8
    M.Aai39.ch0
    i18.ch9
    M.Aai39.ch7
    i18.ch11
    i40.ch4
    i40.ch3
    i29.ch10
    M.N.i32.ch4
    i29.ch0
    i18.ch2
    i37.ch8
    i43.ch1
    M.i14.ch9
    i43.ch3
    i37.ch2
    M.Aai46.ch5
    i29.ch6
    M.N.i32.ch9
    M.i14.ch10
    M.N.i32.ch2
    M.i16.ch0
    M.i14.ch2
    M.i14.ch0
    M.Aai39.ch11
    i18.ch4
    M.i16.ch6
    i43.ch10
    i37.ch0
    M.i27.ch0
    M.i27.ch6
    i40.ch0
    i18.ch5
    M.i27.ch4
    M.N.i32.ch7
    i29.ch3
    i37.ch11
    K.i25.ch0
    K.i25.ch4
    M.Aai46.ch7
    i29.ch9
    K.i25.ch9
    i18.ch0
    i37.ch10
    M.i27.ch7
    i18.ch7
    M.Aai46.ch0
    M.i27.ch10
    M.i14.ch3
    M.Aai39.ch1
    i43.ch11
    K.i25.ch5
    M.i14.ch8
    M.Aai39.ch3
    i18.ch8
    i43.ch7
    K.i25.ch8
    M.Aai46.ch4
    i37.ch9
    i37.ch6
    i37.ch3
    K.i25.ch3
    K.i25.ch11
    i43.ch2
    M.i16.ch3
    i37.ch5
    M.i16.ch9
    i40.ch5
    i43.ch5
    i37.ch4
    M.N.i32.ch10
    M.N.i32.ch11
    i40.ch10
    i18.ch1
    M.Aai46.ch8
    i43.ch0
    i18.ch3
    M.i16.ch11
    M.N.i32.ch5
    i29.ch2
    M.i16.ch2
    M.i14.ch7
    K.i25.ch7
    M.i16.ch1
    i40.ch6
    M.Aai46.ch9
    M.i27.ch2
    M.N.i32.ch3
    i40.ch7
    M.i16.ch10
    i29.ch7
    K.i25.ch2
    M.Aai46.ch3
    i29.ch1
    i18.ch6
    M.Aai39.ch8
    M.Aai46.ch6
    M.N.i32.ch0
    i29.ch11
    M.i27.ch9
    M.i14.ch6
    i40.ch11
    M.Aai39.ch6
    i43.ch4
    i40.ch9
    M.i27.ch8
    M.Aai39.ch5
    M.Aai39.ch2
    M.i16.ch4
    K.i25.ch6
    M.Aai39.ch4
    i29.ch4
    M.i27.ch5
    i18.ch10
    i43.ch9
    M.i14.ch11
    M.Aai46.ch10
    M.N.i32.ch6
    K.i25.ch1
    i37.ch1
    i43.ch8
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 0 {
      i37.ch7
      i37.ch7
    }
    packet Pk1 group 0 {
      M.Aai39.ch10
    }
    packet Pk2 group 0 {
      M.N.i32.ch0
    }
    packet Pk3 id 6 group 1 {
      K.i25.ch4
    }
    packet Pk4 id 8 group 1 {
      M.i27.ch8
    }
    packet Pk5 id 10 group 3 {
      M.Aai46.ch2
    }
    packet Pk6 id 12 group 2 {
      i37.ch9
    }
    packet Pk7 id 14 group 0 {
      i37.ch0
    }
    packet Pk8 group 2 {
      
    }
    packet Pk9 id 18 group 1 {
      
    }
    packet Pk10 group 0 {
      
    }
    packet Pk11 id 22 group 0 {
      
    }
  } omit {
    M.Aai39.ch9
    i37.ch6
    M.i16.ch7
    i18.ch10
    i37.ch10
    M.i27.ch9
    M.Aai46.ch3
    i40.ch10
    M.Aai39.ch11
    i29.ch0
    i40.ch4
    i43.ch11
    i37.ch8
    M.i14.ch10
    i18.ch7
    i29.ch1
    i29.ch10
    i29.ch5
    M.N.i32.ch5
    i40.ch5
    M.Aai46.ch5
    i37.ch5
    i43.ch1
    M.N.i32.ch4
    M.Aai46.ch9
    M.i14.ch6
    M.Aai39.ch5
    i18.ch1
    M.N.i32.ch11
    i18.ch5
    i29.ch4
    K.i25.ch2
    i37.ch3
    M.i16.ch4
    i18.ch2
    K.i25.ch9
    M.Aai46.ch7
    i40.ch0
    i29.ch7
    i37.ch4
    M.Aai46.ch0
    M.i27.ch4
    M.i27.ch10
    M.Aai46.ch8
    i40.ch7
    K.i25.ch7
    i43.ch7
    i18.ch6
    i43.ch3
    M.i27.ch5
    i40.ch11
    M.i16.ch8
    i40.ch1
    M.i14.ch9
    i40.ch9
    M.i16.ch10
    M.i14.ch0
    M.Aai46.ch4
    M.i14.ch4
    M.i27.ch6
    i43.ch8
    M.N.i32.ch8
    M.i14.ch1
    i40.ch3
    i43.ch5
    K.i25.ch11
    M.i14.ch2
    M.Aai46.ch10
    M.i16.ch6
    M.Aai39.ch2
    i18.ch8
    M.i14.ch3
    M.N.i32.ch6
    i37.ch2
    i29.ch11
    i43.ch6
    i29.ch2
    i37.ch11
    M.Aai46.ch11
    i18.ch9
    i18.ch3
    i29.ch3
    M.i27.ch1
    M.N.i32.ch2
    M.N.i32.ch10
    M.i16.ch9
    M.Aai39.ch0
    M.i16.ch11
    i37.ch1
    M.N.i32.ch9
    M.i16.ch5
    M.i16.ch3
    i18.ch4
    M.Aai46.ch6
    i43.ch2
    K.i25.ch10
    M.i14.ch8
    M.Aai39.ch3
    K.i25.ch3
    M.Aai39.ch7
    K.i25.ch1
    i29.ch6
    M.i14.ch7
    M.Aai39.ch1
    i18.ch11
    M.Aai39.ch6
    M.i27.ch2
    K.i25.ch8
    M.i16.ch1
    i43.ch9
    i43.ch4
    i40.ch8
    M.i27.ch11
    K.i25.ch0
    i29.ch8
    M.i27.ch3
    M.N.i32.ch3
    M.i14.ch11
    M.i27.ch7
    i40.ch2
    K.i25.ch5
    M.Aai39.ch4
    i29.ch9
    M.i16.ch0
    M.N.i32.ch1
    M.i16.ch2
    M.Aai39.ch8
    i18.ch0
    M.N.i32.ch7
    M.i27.ch0
    K.i25.ch6
    i40.ch6
    i43.ch10
    M.Aai46.ch1
    i43.ch0
    M.i14.ch5
  }
  telemetry packets PS3 {
    packet Pk0 group 1 {
      M.Aai39.ch8
      i40.ch8
      K.i25.ch2
      i29.ch6
      M.N.i32.ch5
      K.i25.ch8
      M.Aai46.ch11
      i29.ch3
      K.i25.ch10
      i40.ch4
      M.i27.ch9
      M.Aai39.ch9
      M.Aai39.ch5
      i40.ch2
      M.i14.ch1
      i43.ch6
      M.Aai46.ch7
      i18.ch10
      M.Aai39.ch6
      i29.ch5
      i43.ch9
      i43.ch4
    }
    packet Pk1 id 2 group 1 {
      i43.ch3
      i18.ch9
      M.i27.ch3
      i37.ch6
      M.i14.ch7
      M.i27.ch11
      i40.ch0
      M.N.i32.ch8
      M.Aai46.ch9
      K.i25.ch7
      i18.ch11
      i43.ch0
      M.Aai46.ch0
      M.N.i32.ch9
      M.i27.ch1
      M.Aai46.ch8
      i37.ch9
      i40.ch3
      M.i16.ch11
      M.i16.ch2
      i29.ch4
      i40.ch10
    }
    packet Pk2 id 4 group 0 {
      M.i14.ch10
      M.i14.ch9
      M.Aai46.ch4
      M.i14.ch6
      M.Aai46.ch3
      i43.ch2
      i37.ch5
      K.i25.ch3
      M.Aai46.ch10
      M.N.i32.ch11
      M.i27.ch0
      M.N.i32.ch6
      M.i27.ch7
      M.Aai39.ch2
      M.i27.ch4
      i43.ch1
      i18.ch8
      i29.ch10
      i29.ch2
      M.i16.ch1
      i40.ch11
      M.Aai46.ch6
      M.Aai46.ch4
    }
    packet Pk3 group 3 {
      M.N.i32.ch10
      i18.ch5
      i18.ch6
      M.i27.ch5
      i40.ch6
      i29.ch7
      M.i14.ch0
      K.i25.ch5
      K.i25.ch0
      i18.ch7
      i37.ch10
      M.i16.ch3
      i37.ch4
      M.Aai39.ch3
      M.i14.ch11
      M.Aai39.ch4
      M.N.i32.ch0
      i29.ch0
      i29.ch9
      M.N.i32.ch1
      M.i16.ch0
    }
    packet Pk4 group 2 {
      K.i25.ch1
      K.i25.ch11
      i43.ch5
      i40.ch7
      M.i16.ch4
      M.i27.ch8
      i40.ch9
      i37.ch1
      i43.ch11
      M.Aai46.ch1
      M.N.i32.ch2
      M.i16.ch6
      i18.ch2
      i37.ch11
      M.Aai46.ch2
      i43.ch7
      M.i16.ch8
      i40.ch5
      i43.ch10
      i40.ch1
      M.i14.ch3
    }
  } omit {
    M.N.i32.ch4
    M.Aai39.ch10
    M.N.i32.ch3
    K.i25.ch4
    i29.ch11
    M.Aai39.ch11
    i29.ch1
    i29.ch8
    M.i16.ch10
    M.i14.ch2
    M.i27.ch10
    M.i14.ch4
    M.i14.ch8
    K.i25.ch9
    M.i27.ch2
    i43.ch8
    i18.ch0
    M.Aai39.ch0
    M.Aai46.ch5
    M.i14.ch5
    M.Aai39.ch7
    M.i16.ch9
    i18.ch3
    M.Aai39.ch1
    K.i25.ch6
    M.i16.ch5
    M.i27.ch6
    i37.ch3
    M.i16.ch7
    i37.ch0
    i37.ch8
    i18.ch4
    i18.ch1
    M.N.i32.ch7
    i37.ch2
    i37.ch7
  }
  telemetry packets PS4 {
    packet Pk0 group 1 {
      i40.ch2
      M.N.i32.ch2
      K.i25.ch2
      M.i27.ch7
      i40.ch8
      K.i25.ch4
      M.Aai46.ch10
      M.i14.ch2
      M.i16.ch8
      K.i25.ch5
      M.i16.ch5
      M.i14.ch6
      M.Aai46.ch7
      M.Aai46.ch5
      i29.ch4
      M.N.i32.ch8
      K.i25.ch10
      M.i27.ch11
      i37.ch1
      M.i27.ch6
      i37.ch11
      i18.ch6
      i29.ch9
      M.Aai46.ch9
      M.i14.ch9
      M.i27.ch5
    }
    packet Pk1 group 2 {
      i29.ch0
      M.Aai39.ch2
      M.i14.ch3
      i40.ch5
      i37.ch4
      i18.ch9
      M.i14.ch8
      i40.ch0
      M.N.i32.ch11
      i43.ch5
      M.N.i32.ch5
      M.i27.ch1
      M.N.i32.ch0
      M.Aai39.ch5
      i18.ch8
      i43.ch11
      i43.ch3
      K.i25.ch0
      M.i14.ch4
      i29.ch6
      M.N.i32.ch6
      M.Aai46.ch2
      M.Aai46.ch8
      M.i27.ch9
      i29.ch2
    }
    packet Pk2 id 4 group 2 {
      M.Aai39.ch4
      i18.ch4
      i29.ch1
      M.i27.ch0
      M.i14.ch1
      M.i16.ch6
      M.i16.ch7
      i40.ch6
      M.i16.ch0
      M.Aai39.ch1
      i40.ch7
      M.i27.ch8
      M.i27.ch4
      M.Aai39.ch11
      i18.ch2
      K.i25.ch9
      i29.ch5
      i37.ch5
      i43.ch8
      M.i14.ch5
      i40.ch9
      i29.ch3
      i40.ch4
      M.i16.ch2
      i40.ch3
    }
    packet Pk3 id 6 group 1 {
      i43.ch2
      K.i25.ch1
      i40.ch1
      i40.ch11
      i43.ch9
      M.N.i32.ch1
      M.Aai39.ch0
      K.i25.ch3
      i43.ch1
      M.i16.ch3
      M.i14.ch11
      i43.ch10
      i43.ch4
      M.i27.ch10
      i37.ch7
      M.N.i32.ch9
      i37.ch2
      M.Aai46.ch1
      i18.ch3
      M.Aai46.ch4
      M.Aai39.ch9
      i37.ch3
      M.Aai46.ch3
      M.i27.ch3
      i18.ch11
      i43.ch10
    }
    packet Pk4 id 8 group 0 {
      i40.ch10
      M.N.i32.ch10
      M.Aai39.ch3
      M.N.i32.ch7
      M.i16.ch9
      i43.ch6
      M.i27.ch2
      M.i16.ch1
      i43.ch0
      i43.ch7
      M.i16.ch4
      M.N.i32.ch3
      i18.ch1
      M.Aai39.ch6
      i29.ch7
      i18.ch0
      M.Aai39.ch8
      i18.ch7
      i29.ch11
      i18.ch5
      i37.ch10
      M.Aai46.ch11
      i37.ch6
      M.i14.ch10
      i29.ch10
    }
  } omit {
    i37.ch0
    M.Aai39.ch7
    K.i25.ch11
    M.Aai46.ch0
    M.N.i32.ch4
    M.Aai39.ch10
    K.i25.ch8
    i29.ch8
    K.i25.ch6
    K.i25.ch7
    i37.ch9
    i37.ch8
    M.Aai46.ch6
    M.i14.ch7
    i18.ch10
    M.i14.ch0
    M.i16.ch10
    M.i16.ch11
  }
}
}
module M {
instance i17: M.C13 base id 0x40000
}
module M {
instance i19: M.C12 base id 0x60000
}
module M {
constant BBc6 = { m24 = true, m4 = 2.5, m25 = 2.5, m2 = 1, m19 = "s", m28 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m31 = 1, m20 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m26 = [1,2], m10 = 1, m8 = [1,2], m33 = [1,2], m18 = "s", m30 = 1, m3 = true, m17 = [1,2], m14 = "s", m16 = true, m22 = 2.5, m1 = true, m23 = true, m7 = 1, m11 = true, m6 = 1, m29 = [1,2], m9 = [1,2], m27 = true, m21 = "s", m32 = true, m15 = true, m13 = 1, m0 = 1, m5 = true, m12 = 2.5 }
}
module M {
module N {
instance i32: M.C12 base id 0x130000
}
}
module M {
deployment topology Top49 {
  instance M.BBi15
  instance i43
  instance M.N.i35
  instance M.N.i34
  instance M.N.i21
  instance M.i16
  instance i18
  instance M.i23
  instance M.i24
  instance K.i25
  instance i40
  instance K.i31
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog { i18, M.i24, M.N.i21, i40, M.N.i35, M.i23, M.BBi15, K.i25, M.N.i34, i43, M.i16, K.i31 }
  event connections instance Fx.evLog { M.i16, M.i24, i40, M.N.i34, K.i25, M.BBi15, M.N.i35, M.i23, i43, M.N.i21, i18, K.i31 }
  connections G0 {
    K.i31.po4 -> M.i16.pi4
    i40.x1o3[0] -> M.N.i35.pi11
    M.N.i34.po1 -> M.N.i21.pi8[0]
  }
}
}
