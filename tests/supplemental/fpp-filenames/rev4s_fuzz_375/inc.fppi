module M {
topology Top61 {
  instance i52
  instance M.i36
  instance K.i28
  instance K.i35
  instance i39
  import M.Top58
  instance M.i33
  instance K.i47
  instance i34
  instance M.i46
  instance i24
  instance M.i42
  instance M.i54
  instance i25
  instance M.i30
  instance M.i23
  instance i32
  instance M.i37
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  connections G0 {
    M.i54.po1 -> i39.pi21
    M.i33.po1[0] -> M.i23.pi32
    i52.po1[0] -> i39.pi9
    M.i42.po1 -> i39.pi31
    M.i37.po5[0] -> i34.pi0
    M.i23.po14 -> i25.pi0[0]
  }
  connections G1 {
    M.i37.po3 -> i39.pi32
    i24.po1[0] -> K.i47.pi2
    i34.po1 -> i39.pi2[0]
    i39.po4 -> i39.pi12[0]
    M.i37.po2[0] -> M.i23.pi29
    M.i23.po30 -> K.i47.pi0[1]
  }
  connections G2 {
    M.i23.po3[0] -> K.i47.pi0
    K.i35.po1[0] -> K.i47.pi21
    M.i46.po3 -> K.i47.pi17
    i25.po1[0] -> K.i47.pi17
  }
  connections G3 {
    K.i28.po5 -> i39.pi20[0]
    M.i36.po1 -> i39.pi9[0]
    K.i47.po14 -> i32.pi0
    M.i37.po1 -> K.i47.pi26[0]
  }
  connections G4 {

  }
}
}
