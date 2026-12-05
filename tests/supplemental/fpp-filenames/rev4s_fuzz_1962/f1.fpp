module M {
module N {
array A6 = [2] A4
}
}
port P7(ref a0: F64, a1: A4)
module M {
module N {
state machine AaSM9 {
  action a0
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  initial enter S0
  choice C0 { if g1 enter C1 else enter S0 }
  choice C1 { if g1 do { a0, a0 } enter C2 else enter S1 }
  choice C2 { if g1 enter C3 else enter S1 }
  choice C3 { if g1 enter C4 else enter S0 }
  choice C4 { if g0 enter C5 else enter S0 }
  choice C5 { if g1 enter C6 else enter S0 }
  choice C6 { if g1 enter C7 else enter S1 }
  choice C7 { if g0 enter C8 else enter S0 }
  choice C8 { if g0 enter S0 else enter S0 }
  state S0 { on s4 do { a0 } enter S1
    on s0 do { a0 }
    on s1 do { a0 } enter S1
    on s3 if g0 enter S1
    initial enter Sub0
    state Sub0 }
  state S1 { on s0 enter C0
    on s2 enter S1
    on s3 if g1 enter C8
    on s5 do { a0 } enter S0
    on s4 do { a0, a0 } enter C7
    on s1 enter S0 }
}
}
}
module K {
interface If14 {
  guarded input port x4i0: P8
  sync input port x4i1: [1] P7
  guarded input port x4i2: [6] P7
  sync input port x4i3: [3] P8
  guarded input port x4i4: [2] P8
  guarded input port x4i5: [1] P7
  guarded input port x4i6: P8
  guarded input port x4i7: [2] P7
  output port x4o8: P7
  output port x4o9: P8
  output port x4o10: [2] P8
  sync input port x4i11: [6] P7
  sync input port x4i12: [6] P7
  sync input port x4i13: [2] P7
  output port x4o14: [1] P7
  output port x4o15: P8
  guarded input port x4i16: [6] P7
  import M.If12
}
}
module M {
module N {
interface If15 {
  guarded input port x5i0: P7
  output port x5o1: [3] P8
  output port x5o2: [2] P7
  output port x5o3: [6] P8
  output port x5o4: [6] P7
  output port x5o5: [2] P8
  import K.If14
}
}
}
instance i19: M.C16 base id 0x30000
module M {
instance i20: M.C16 base id 0x40000
}
module K {
instance i21: M.C16 base id 0x50000
}
module M {
deployment topology Top23 {
  instance K.i18
  instance M.N.i22
  instance M.i20
  instance i19
  instance K.i21
  instance M.i17
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  text event connections instance Fx.txtLog { M.N.i22, K.i21, M.i20, K.i18, i19, M.i17 }
  command connections instance Fx.cmdDisp { M.i17 }
  event connections instance Fx.evLog
  param connections instance Fx.prmDb { M.i20, M.N.i22, M.i17, K.i18, i19, K.i21 }
}
}
module M {
deployment topology Top24 {
  instance i19
  instance M.N.i22
  instance M.i20
  instance K.i21
  instance M.i17
  instance K.i18
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog { K.i18, M.i20, i19, M.i17, K.i21 }
  time connections instance Fx.timeSrc { K.i21, M.i17, i19, M.i20, M.N.i22, K.i18 }
  param connections instance Fx.prmDb
  connections G0 {
    unmatched K.i18.po2 -> M.i17.x1i4
    unmatched M.i17.po2 -> i19.x1i4
    unmatched K.i18.x1o1 -> M.i20.x1i4
    unmatched K.i21.x1o5[0] -> i19.x1i2
    M.i17.po2 -> i19.x1i4
    unmatched M.N.i22.po2[0] -> K.i21.pi4
    unmatched M.i20.x1o0[0] -> M.N.i22.x1i4
    M.N.i22.x1o5[0] -> M.N.i22.x1i3
    unmatched M.i20.x1o1[0] -> M.i20.x1i4
    unmatched K.i18.x1o1 -> K.i21.pi4[1]
    K.i21.po2 -> K.i21.x1i4
    unmatched M.i17.x1o1 -> i19.pi4
  }
  connections G1 {
    unmatched M.i20.x1o1 -> M.i20.pi4[1]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      
    }
    packet Pk1 id 2 group 3 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 id 6 group 2 {
      
    }
    packet Pk4 id 8 group 2 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 id 12 group 3 {
      
    }
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      
    }
    packet Pk1 id 2 group 1 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 group 3 {
      
    }
    packet Pk4 group 1 {
      
    }
    packet Pk5 id 10 group 2 {
      
    }
    packet Pk6 group 1 {
      
    }
    packet Pk7 group 0 {
      
    }
    packet Pk8 id 16 group 1 {
      
    }
    packet Pk9 group 0 {
      
    }
    packet Pk10 id 20 group 0 {
      
    }
    packet Pk11 id 22 group 0 {
      
    }
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 1 {
      
    }
    packet Pk1 id 2 group 3 {
      
    }
    packet Pk2 id 4 group 0 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 group 1 {
      
    }
    packet Pk5 id 10 group 0 {
      
    }
    packet Pk6 group 0 {
      
    }
    packet Pk7 group 0 {
      
    }
    packet Pk8 id 16 group 3 {
      
    }
    packet Pk9 id 18 group 0 {
      
    }
    packet Pk10 id 20 group 2 {
      
    }
    packet Pk11 group 2 {
      
    }
    packet Pk12 id 24 group 2 {
      
    }
    packet Pk13 group 3 {
      
    }
    packet Pk14 group 1 {
      
    }
    packet Pk15 id 30 group 3 {
      
    }
    packet Pk16 group 0 {
      
    }
    packet Pk17 group 3 {
      
    }
    packet Pk18 group 3 {
      
    }
    packet Pk19 id 38 group 2 {
      
    }
    packet Pk20 id 40 group 0 {
      
    }
    packet Pk21 group 2 {
      
    }
    packet Pk22 group 3 {
      
    }
    packet Pk23 group 3 {
      
    }
    packet Pk24 group 2 {
      
    }
    packet Pk25 id 50 group 0 {
      
    }
    packet Pk26 group 3 {
      
    }
    packet Pk27 group 1 {
      
    }
    packet Pk28 group 3 {
      
    }
    packet Pk29 group 2 {
      
    }
    packet Pk30 group 3 {
      
    }
    packet Pk31 group 2 {
      
    }
    packet Pk32 group 2 {
      
    }
  } omit {
    
  }
  telemetry packets PS3 {
    packet Pk0 group 3 {
      
    }
    packet Pk1 group 1 {
      
    }
    packet Pk2 id 4 group 2 {
      
    }
    packet Pk3 id 6 group 0 {
      
    }
    packet Pk4 id 8 group 2 {
      
    }
  } omit {
    
  }
  telemetry packets PS4 {
    packet Pk0 group 3 {
      
    }
    packet Pk1 group 0 {
      
    }
    packet Pk2 group 3 {
      
    }
    packet Pk3 group 1 {
      
    }
    packet Pk4 id 8 group 3 {
      
    }
  } omit {
    
  }
}
}
module M {
deployment topology Top28 {
  instance M.i20
  instance M.i17
  import M.BBTop25
  instance i19
  connections G0 {
    M.i20.x1o1[0] -> M.i20.pi4
    M.i20.po2[0] -> M.i20.pi4
    M.i17.x1o1 -> M.i17.x1i4
    M.i20.x1o0 -> i19.x1i4[1]
    i19.x1o1 -> M.i20.pi4[0]
    i19.po3 -> i19.pi1[0]
    M.i20.po3 -> M.i20.pi0
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      
    }
    packet Pk1 id 2 group 2 {
      
    }
  }
  telemetry packets PS1 {
    packet Pk0 group 2 {
      
    }
    packet Pk1 group 1 {
      
    }
    packet Pk2 id 4 group 1 {
      
    }
    packet Pk3 id 6 group 3 {
      
    }
    packet Pk4 group 1 {
      
    }
    packet Pk5 group 3 {
      
    }
    packet Pk6 group 2 {
      
    }
  } omit {
    
  }
}
}
module M {
topology Top29 {
  instance K.i18
  instance K.i21
  instance i19
  import M.BBTop25
  instance M.i17
  instance M.N.i22
  instance M.i20
  connections G0 {
    M.N.i22.x1o1 -> K.i21.pi4
    i19.po3[0] -> K.i18.x1i2[1]
    K.i21.po3 -> K.i18.x1i2
    M.i20.x1o0 -> M.i20.pi4[1]
    M.i20.po2 -> K.i21.pi4[1]
    K.i21.x1o1 -> K.i18.pi4
  }
  connections G1 {
    M.i20.x1o1 -> M.i17.x1i4[2]
    K.i21.x1o0 -> K.i18.x1i4
    M.i17.x1o0 -> K.i18.x1i4
    i19.po2[0] -> K.i18.x1i4
    i19.po3 -> M.N.i22.pi0[0]
    K.i21.x1o5[0] -> i19.pi1[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      
    }
  } omit {
    
  }
}
}
module M {
deployment topology AaTop30 {
  instance K.i21
  import M.Top29
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      
    }
    packet Pk1 id 2 group 3 {
      
    }
    packet Pk2 id 4 group 3 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 id 8 group 1 {
      
    }
    packet Pk5 id 10 group 0 {
      
    }
  }
}
}
module M {
topology Top31 {
  instance M.N.i22
  instance K.i21
  instance M.i17
  instance K.i18
  instance M.i20
  import M.Top29
  instance i19
}
}
