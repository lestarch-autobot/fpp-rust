module M {
dictionary array A3 = [4] I16
}
module K {
instance i17: M.C11 base id 0x20000 queue size 10 stack size 1024 priority 5
}
deployment topology Top19 {
  instance i18
  instance M.i16
  instance K.i17
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  event connections instance Fx.evLog
  text event connections instance Fx.txtLog { K.i17, i18, M.i16 }
  connections G0 {
    M.i16.x0o20 -> i18.x0i28[1]
    i18.x0o10 -> M.i16.x0i16
    K.i17.po1 -> M.i16.pi1[0]
    i18.x0o20 -> i18.x0i23[1]
    i18.po1 -> M.i16.x0i22
    M.i16.po6 -> i18.x0i30[0]
    M.i16.x0o33 -> M.i16.pi7[0]
    M.i16.x0o32[0] -> i18.pi3
    K.i17.po0[0] -> i18.x0i1[0]
  }
  connections G1 {
    K.i17.po1[1] -> M.i16.x0i9
    K.i17.po1 -> M.i16.x0i16
    M.i16.po5[0] -> i18.x0i31
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i16.ch5
      M.i16.ch1
      K.i17.ch6
      M.i16.ch10
      K.i17.ch5
      M.i16.ch7
      i18.ch1
      i18.ch2
    }
    packet Pk1 id 2 group 0 {
      M.i16.ch3
      K.i17.ch4
      M.i16.ch9
      M.i16.ch2
      K.i17.ch7
      K.i17.ch3
      M.i16.ch11
      i18.ch3
    }
  } omit {
    M.i16.ch0
    K.i17.ch1
    M.i16.ch6
    i18.ch0
    K.i17.ch8
    M.i16.ch8
    K.i17.ch0
    M.i16.ch4
    K.i17.ch2
  }
}
