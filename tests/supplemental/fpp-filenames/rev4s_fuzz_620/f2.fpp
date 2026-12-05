module M {
module N {
port P17(a0: bool)
}
}
module K {
deployment topology BBTop61 {
  instance M.i26
  instance M.i58
  instance M.N.i38
  import M.Top60
  instance M.i53
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  command connections instance Fx.cmdDisp
  event connections instance Fx.evLog
  text event connections instance Fx.txtLog
  time connections instance Fx.timeSrc
  connections G0 {
    M.N.i38.po1 -> M.i58.pi4
    M.N.i38.po3[0] -> M.i58.pi4
    M.i26.po3 -> M.N.i38.pi6
    M.N.i38.po2 -> M.i53.pi4[0]
    M.i26.po1 -> M.i58.pi5
  }
  connections G1 {
    M.i53.po2 -> M.i26.pi5
    M.i58.po0[0] -> M.i53.pi6[0]
    M.i26.po1[1] -> M.N.i38.pi4[0]
    M.i58.po3 -> M.N.i38.pi6[0]
  }
  connections G2 {
    M.i53.po1 -> M.N.i38.pi4
    M.i26.po1[2] -> M.i26.pi4
  }
  connections G3 {
    M.i53.po3 -> M.i53.pi6[0]
    M.i26.po2 -> M.N.i38.pi4
    M.i53.po1 -> M.i58.pi4
    M.N.i38.po1[1] -> M.i26.pi6
    M.i58.po2 -> M.N.i38.pi4
    M.i53.po1[2] -> M.i58.pi5[0]
    M.i26.po1[3] -> M.i26.pi5
    M.i58.po1[0] -> M.i58.pi4
    M.i53.po0 -> M.i58.pi6
    M.i26.po0 -> M.N.i38.pi4[0]
    M.i53.po1 -> M.i53.pi6
    M.N.i38.po0 -> M.i26.pi4[0]
    M.N.i38.po1 -> M.i58.pi4[0]
    M.i58.po1[1] -> M.N.i38.pi6[0]
  }
  connections G4 {
    M.N.i38.po1[3] -> M.i53.pi4
  }
  connections G5 {
    M.i26.po1[4] -> M.i58.pi6
    M.i58.po1 -> M.i53.pi4[0]
    M.i53.po1 -> M.i53.pi4[0]
    M.i26.po1 -> M.N.i38.pi5
    M.N.i38.po1[4] -> M.i58.pi4[0]
  }
}
}
instance i30: M.C25 base id 0x50000 queue size 10
module M {
topology Top60 {
  instance K.i55
  instance M.N.Aai59
  instance M.i46
  instance M.i26
  instance M.i31
  instance M.i40
  instance K.i57
  instance M.N.i38
  instance M.i50
  instance M.i44
  instance M.i51
  instance M.i47
  instance i30
  instance M.Aai28
  instance M.N.i41
  instance M.i36
  instance M.N.i29
  instance M.BBi42
  instance M.i27
  instance i37
  instance K.i39
  instance M.i43
  instance M.N.i35
  instance K.i49
  instance M.Aai34
  instance M.i58
  instance M.i33
  instance i56
  instance M.i45
  instance M.i52
  instance M.BBi32
  instance i54
  instance i48
  instance M.i53
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  connections G0 {
    unmatched M.i58.po0[0] -> M.BBi32.pi5[0]
    M.i27.po2 -> K.i57.pi5
    M.i53.po0[0] -> i54.pi6
    unmatched M.i31.po2[0] -> M.i43.pi6
    M.N.i38.po1 -> i54.pi5
    M.i44.po3[0] -> M.i44.pi6
    M.i31.po0[0] -> M.Aai28.pi4
  }
  connections G1 {
    i48.po3[0] -> M.i44.pi4
    unmatched K.i49.po3 -> M.i52.pi4
    unmatched M.i52.po2[0] -> M.N.i35.pi5[0]
    M.i44.po1 -> M.i45.pi6
    i56.po1 -> M.i33.pi5
    i56.po3[0] -> K.i39.pi4
    M.i50.po3 -> i48.pi4[0]
  }
  connections G2 {
    K.i57.po0[0] -> M.i40.pi5
    unmatched M.i53.po2 -> M.i40.pi5[1]
    K.i55.po2 -> M.i53.pi5
    M.N.Aai59.po0 -> M.i50.pi4
    M.i46.po2 -> M.i45.pi5
    M.N.i29.po1 -> M.i52.pi5
  }
  connections G3 {
    unmatched M.i52.po1[0] -> M.N.i29.pi4
    unmatched K.i49.po2 -> M.N.i35.pi6
    M.N.i41.po1[0] -> M.i46.pi6[1]
    K.i39.po1[0] -> M.N.i29.pi5
    M.BBi32.po2[0] -> M.Aai34.pi6
    unmatched M.i33.po3 -> M.Aai34.pi6[1]
  }
  connections G4 {
    M.i50.po1[0] -> M.BBi32.pi6
    unmatched M.i52.po3 -> i37.pi4
    M.N.Aai59.po1 -> M.N.i41.pi6[0]
    unmatched M.N.i29.po3 -> M.BBi42.pi5
    unmatched M.i43.po3[0] -> M.N.i29.pi6[1]
    unmatched K.i49.po0 -> i56.pi5[1]
    M.i40.po0[0] -> M.i26.pi5[0]
    unmatched i56.po1 -> i48.pi6[1]
  }
}
}
module M {
module N {
instance i41: M.C25 base id 0x100000 queue size 10
}
}
module M {
instance i46: M.C25 base id 0x150000 queue size 10
}
instance i48: M.C25 base id 0x170000 queue size 10
