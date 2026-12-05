module M {
port P8()
}
module M {
state machine SM10 {
  action a0
  guard g0
  guard g1
  signal s0
  signal s1
  initial enter S0
  state S0 { on s1 do { a0, a0 } enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s1 do { a0 } enter S3
    on s0 if g1 enter S15 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 do { a0 } enter S5 }
  state S5 { on s1 do { a0, a0 } enter S6 }
  state S6 { on s0 enter S7
    on s1 if g1 enter S15 }
  state S7 { on s1 enter S8
    initial enter Sub7
    state Sub7 }
  state S8 { on s0 enter S9
    on s1 enter S13 }
  state S9 { on s1 enter S10
    on s0 if g0 enter S16 }
  state S10 { on s0 enter S11 }
  state S11 { on s1 enter S12 }
  state S12 { on s1 do { a0, a0 } enter S13
    on s0 do { a0 } enter S12 }
  state S13 { on s1 enter S14
    on s0 enter S8 }
  state S14 { on s0 enter S15 }
  state S15 { on s1 do { a0 } enter S16 }
  state S16
}
}
instance i23: M.C18 base id 0x20000 queue size 10 stack size 1024 priority 5
module K {
instance i24: M.C17 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module K {
instance Aai25: M.C19 base id 0x40000
}
module K {
deployment topology Top31 {
  instance i23
  instance K.i28
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb { K.i28, i23 }
  text event connections instance Fx.txtLog { K.i28, i23 }
  telemetry connections instance Fx.tlmDb { K.i28, i23 }
  event connections instance Fx.evLog
  command connections instance Fx.cmdDisp { K.i28, i23 }
  time connections instance Fx.timeSrc { i23, K.i28 }
  connections G0 {
    i23.po4[0] -> K.i28.pi3[2]
    K.i28.po4 -> i23.pi2
    K.i28.po1 -> K.i28.pi0[0]
    i23.po1[0] -> i23.pi0[1]
  }
  connections G1 {
    i23.po1 -> K.i28.pi0[0]
    K.i28.po1 -> i23.pi0
    K.i28.po1[2] -> K.i28.pi0[1]
  }
  connections G2 {

  }
  connections G3 {
    i23.po1[2] -> K.i28.pi0
    K.i28.po1 -> K.i28.pi0
    i23.po1[3] -> K.i28.pi0
    i23.po1 -> K.i28.pi0[1]
    K.i28.po1 -> K.i28.pi0[0]
    K.i28.po1[5] -> K.i28.pi0[1]
  }
  connections G4 {
    i23.po1 -> i23.pi0
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      K.i28.ch1
    }
    packet Pk1 group 0 {
      K.i28.ch4
    }
    packet Pk2 id 4 group 3 {
      i23.ch4
      i23.ch4
    }
    packet Pk3 id 6 group 3 {
      K.i28.ch3
    }
    packet Pk4 group 0 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 id 12 group 0 {
      
    }
  } omit {
    i23.ch2
    i23.ch3
    i23.ch1
    i23.ch0
    K.i28.ch0
    K.i28.ch2
  }
}
}
module M {
module N {
topology Top33 {
  instance M.i26
  instance K.Aai25
  instance M.N.i22
  instance M.N.i27
  instance i29
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog
  telemetry connections instance Fx.tlmDb
  time connections instance Fx.timeSrc
  param connections instance Fx.prmDb
  text event connections instance Fx.txtLog
  connections G0 {
    i29.po1[0] -> i29.pi0
    i29.po1 -> i29.pi0
    M.N.i22.po0 -> i29.pi0[1]
    i29.po4 -> K.Aai25.x0i4[0]
    M.N.i22.po1[0] -> i29.pi0
    K.Aai25.x0o3[0] -> i29.pi0[1]
  }
  connections G1 {
    i29.po1 -> i29.pi0
    K.Aai25.po1 -> i29.pi0[1]
    M.N.i22.po0 -> i29.pi0
    i29.po1 -> i29.pi0
    M.N.i22.po1 -> i29.pi0
  }
  connections G2 {
    K.Aai25.x0o3 -> M.N.i22.pi4[0]
    M.N.i22.po1 -> M.N.i22.pi4[0]
    i29.po1 -> M.N.i22.pi4
  }
  connections G3 {
    K.Aai25.po1 -> M.N.i22.pi4
  }
  connections G4 {
    K.Aai25.po0 -> i29.pi0
    i29.po1 -> i29.pi0
    M.i26.po1 -> M.N.i22.pi4[0]
  }
  connections G5 {
    M.i26.po0 -> M.N.i22.pi4[0]
    M.i26.x0o3[0] -> i29.pi0
    K.Aai25.x0o3 -> i29.pi0[0]
    K.Aai25.po0[1] -> i29.pi0
    K.Aai25.x0o1[0] -> M.i26.x0i4[1]
  }
}
}
}
module M {
module N {
deployment topology Top38 {
  instance i23
  import M.N.Top33
  import M.Top34
  instance M.i26
  instance M.N.i27
  instance M.N.i22
  instance i29
  instance K.i24
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  event connections instance Fx.evLog { M.N.i22, M.i26, i23 }
  telemetry connections instance Fx.tlmDb
  connections G0 {
    M.i26.x0o1 -> M.N.i22.pi3
    M.N.i22.po0[0] -> i29.pi0[0]
    i29.po4[0] -> i29.pi2
    K.i24.po0 -> K.i24.pi4[0]
    M.i26.po0 -> i29.pi0
  }
  connections G1 {

  }
  connections G2 {
    K.i24.po1[0] -> i29.pi0[0]
    M.i26.po0[1] -> M.N.i22.pi4
    K.i24.po0 -> M.N.i22.pi4
  }
  connections G3 {
    i23.po4[0] -> i29.pi2[0]
    i29.po1 -> i23.pi0
    M.N.i22.po1[0] -> M.N.i22.pi4
    M.N.i22.po0[1] -> K.i24.pi4
  }
  connections G4 {
    M.i26.x0o1[1] -> i23.pi3[2]
    M.N.i22.po1 -> i29.pi0
    i29.po1 -> i29.pi0
    M.i26.po2[0] -> i23.pi0[0]
    M.N.i22.po1 -> M.N.i22.pi4
  }
}
}
}
module M {
deployment topology Top39 {
  instance i29
  instance i23
  instance K.i24
  instance M.i26
  instance K.i28
  import M.N.Top33
  import M.Top34
  connections G0 {
    K.i28.po4 -> i29.pi3[1]
    i29.po1[0] -> i23.pi0[1]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      K.Aai25.ch0
      K.i28.ch1
    }
    packet Pk1 group 0 {
      K.i28.ch2
      K.Aai25.ch10
    }
    packet Pk2 group 0 {
      M.i26.ch16
      K.Aai25.ch6
    }
    packet Pk3 id 6 group 2 {
      K.i28.ch0
    }
    packet Pk4 group 0 {
      K.Aai25.ch2
    }
  } omit {
    M.i26.ch4
    K.Aai25.ch12
    M.i26.ch13
    i29.ch4
    K.Aai25.ch8
    M.N.i22.ch0
    i23.ch0
    K.Aai25.ch9
    K.Aai25.ch16
    K.Aai25.ch11
    K.Aai25.ch1
    M.i26.ch11
    M.i26.ch5
    K.Aai25.ch3
    M.N.i27.ch0
    M.i26.ch2
    M.i26.ch0
    M.N.i27.ch2
    K.i24.ch2
    i23.ch4
    K.Aai25.ch14
    M.i26.ch8
    K.i28.ch4
    i23.ch1
    M.i26.ch6
    i23.ch3
    i29.ch3
    M.i26.ch9
    M.i26.ch14
    M.i26.ch3
    M.N.i27.ch1
    i29.ch1
    M.i26.ch7
    K.i24.ch3
    K.Aai25.ch5
    K.i28.ch3
    i29.ch2
    K.Aai25.ch7
    i29.ch0
    M.N.i22.ch3
    K.Aai25.ch13
    M.i26.ch1
    M.N.i22.ch1
    K.Aai25.ch15
    i23.ch2
    K.i24.ch0
    K.i24.ch1
    M.i26.ch15
    M.i26.ch10
    M.N.i22.ch2
    K.Aai25.ch4
    K.Aai25.ch0
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      K.i24.ch3
      K.Aai25.ch12
      M.i26.ch14
      M.i26.ch16
      K.Aai25.ch16
      i29.ch0
      M.i26.ch7
      i29.ch3
    }
    packet Pk1 group 0 {
      K.Aai25.ch0
      M.N.i22.ch3
      K.Aai25.ch7
      M.i26.ch11
      K.i24.ch2
      K.i28.ch2
      M.N.i27.ch2
    }
    packet Pk2 group 1 {
      K.Aai25.ch1
      M.N.i27.ch0
      K.i28.ch1
      K.Aai25.ch6
      K.i24.ch1
      i29.ch4
      K.i28.ch3
    }
    packet Pk3 id 6 group 3 {
      M.i26.ch13
      K.Aai25.ch3
      K.Aai25.ch4
      M.i26.ch9
      M.i26.ch10
      M.N.i27.ch1
      M.i26.ch6
    }
    packet Pk4 id 8 group 2 {
      M.i26.ch3
      K.i24.ch0
      M.N.i22.ch0
      i29.ch1
      i29.ch2
      i23.ch3
      M.i26.ch2
    }
  } omit {
    M.i26.ch5
    M.i26.ch1
    K.Aai25.ch5
    M.i26.ch0
    M.i26.ch8
    K.Aai25.ch11
    M.i26.ch4
    i23.ch0
    M.i26.ch15
    K.i28.ch0
    K.Aai25.ch10
    K.Aai25.ch2
    M.i26.ch12
    K.Aai25.ch8
    K.Aai25.ch15
    i23.ch4
    K.Aai25.ch13
    K.i28.ch4
    M.N.i22.ch1
    M.N.i22.ch2
    i23.ch1
    i23.ch2
    K.Aai25.ch14
  }
}
}
