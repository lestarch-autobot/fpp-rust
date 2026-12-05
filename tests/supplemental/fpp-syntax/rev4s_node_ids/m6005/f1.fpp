module K {
state machine SM17 {
  action a0
  action a1
  action a2
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  initial enter S0
  choice C0 { if g0 enter C1 else do { a2 } enter S1 }
  choice C1 { if g1 enter C2 else do { a0, a0 } enter S2 }
  choice C2 { if g0 enter C3 else do { a0 } enter S3 }
  choice C3 { if g1 enter C4 else enter S4 }
  choice C4 { if g1 enter S0 else enter S4 }
  state S0 { on s2 do { a1 } enter S1
    on s1 if g0 enter C3 }
  state S1 { on s1 enter S2
    initial enter Sub1
    state Sub1 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 do { a0 } enter S4 }
  state S4 { on s2 enter C0
    on s1 if g1 enter S2 }
}
}
module M {
constant c3 = [0, 1]
}
module M {
constant c5 = 42
}
module M {
module N {
enum E10: U8 { K0 }
}
}
module M {
port P14(a0: string, a1: M.S6)
}
port P15()
module M {
port P16(ref a0: M.N.S9, a1: I64)
}
module M {
deployment topology Top40 {
  instance M.N.i32
  instance M.i29
  instance K.i23
  instance M.i28
  instance M.i30
  instance K.i25
  import M.Top39
  instance i31
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  event connections instance Fx.evLog
  param connections instance Fx.prmDb
  telemetry connections instance Fx.tlmDb
  text event connections instance Fx.txtLog { M.N.i32, K.i25, M.i30, i31 }
  command connections instance Fx.cmdDisp
  connections G0 {

  }
  connections G1 {
    K.i25.po0 -> K.i23.pi1
  }
  connections G2 {
    K.i23.po2 -> M.i29.pi3
    M.i29.po0 -> M.N.i32.pi1
    M.N.i32.po0 -> i31.pi1
    M.i28.po2 -> M.i28.pi3[0]
  }
  connections G3 {

  }
  connections G4 {
    M.N.i32.po2[0] -> K.i25.pi3[0]
    M.N.i32.po2 -> M.i29.pi3
    M.N.i32.po2 -> M.i29.pi3
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      i24.ch0
      M.i30.ch0
      K.i23.ch0
    }
    packet Pk1 id 2 group 3 {
      M.i29.ch1
      M.N.i32.ch6
      M.i28.ch0
    }
    packet Pk2 id 4 group 0 {
      i31.ch1
      M.N.i32.ch0
      K.i25.ch1
    }
    packet Pk3 id 6 group 0 {
      K.i23.ch6
      K.i23.ch3
      M.i22.ch1
    }
    packet Pk4 id 8 group 2 {
      M.i30.ch3
      K.i23.ch4
      M.i30.ch4
    }
    packet Pk5 group 2 {
      M.i22.ch0
      M.i29.ch6
    }
    packet Pk6 group 2 {
      M.i28.ch1
      K.i25.ch6
    }
    packet Pk7 id 14 group 0 {
      M.i28.ch6
      K.i23.ch5
      K.i23.ch5
    }
    packet Pk8 id 16 group 3 {
      M.i28.ch5
      M.i29.ch2
    }
    packet Pk9 group 1 {
      K.i25.ch2
      M.i29.ch4
    }
    packet Pk10 group 3 {
      i24.ch1
      M.N.i32.ch2
    }
    packet Pk11 group 1 {
      K.i25.ch4
      M.i22.ch5
    }
    packet Pk12 id 24 group 0 {
      M.i30.ch2
      M.N.i32.ch4
    }
    packet Pk13 id 26 group 0 {
      K.i23.ch2
      M.i22.ch2
    }
    packet Pk14 id 28 group 1 {
      M.i22.ch6
      M.i22.ch3
    }
    packet Pk15 id 30 group 1 {
      M.N.i32.ch1
      M.i30.ch1
    }
    packet Pk16 group 1 {
      K.i23.ch1
      i31.ch4
    }
  } omit {
    K.i25.ch0
    K.i25.ch5
    K.i25.ch3
    M.i29.ch5
    M.i30.ch6
    M.N.i32.ch3
    M.i28.ch4
    M.i30.ch5
    M.i29.ch0
    i31.ch3
    M.i22.ch4
    M.N.i32.ch5
    i24.ch4
    i31.ch6
    i24.ch6
    i31.ch2
    i24.ch5
    i24.ch2
    i31.ch0
    i24.ch3
    M.i29.ch3
    i31.ch5
    M.i28.ch3
    M.i28.ch2
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      M.N.i32.ch0
      i24.ch1
      M.i29.ch2
      M.i28.ch2
      M.i29.ch3
      M.N.i32.ch6
      M.i28.ch3
      M.N.i32.ch2
      M.i29.ch4
      i31.ch6
      M.i22.ch3
      K.i23.ch4
      M.i30.ch1
      K.i25.ch6
      K.i23.ch3
      K.i23.ch2
      M.N.i32.ch5
      i31.ch1
      M.i28.ch6
    }
  } omit {
    i24.ch5
    i31.ch5
    i31.ch2
    K.i25.ch0
    M.i30.ch0
    M.N.i32.ch1
    K.i23.ch1
    M.i28.ch5
    M.i30.ch4
    i24.ch2
    M.i22.ch0
    M.i29.ch1
    i24.ch4
    M.i30.ch5
    M.N.i32.ch3
    M.i22.ch4
    K.i25.ch1
    i24.ch0
    M.i28.ch1
    M.i22.ch1
    M.i28.ch0
    i24.ch6
    M.i30.ch2
    i31.ch0
    K.i25.ch3
    i24.ch3
    K.i25.ch5
    M.i29.ch5
    K.i23.ch5
    M.i29.ch6
    M.i22.ch5
    K.i25.ch2
    M.i30.ch6
    M.i22.ch2
    M.N.i32.ch4
    K.i23.ch0
    M.i29.ch0
    K.i25.ch4
    M.i30.ch3
    M.i28.ch4
    K.i23.ch6
    i31.ch3
    i31.ch4
    M.i22.ch6
  }
}
}
