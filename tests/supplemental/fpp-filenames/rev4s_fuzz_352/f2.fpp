module M {
enum E7: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
module N {
interface If17 {
  guarded input port x0i0: [3] M.P8
  output port x0o1: M.P8
  sync input port x0i2: M.P11
  output port x0o3: [3] M.N.P9
  output port x0o4: M.P8
  guarded input port x0i5: [3] P10
  guarded input port x0i6: [2] M.P8
}
}
}
interface If20 {
  output port x3o0: [3] M.P11
  output port x3o1: [6] M.P11
  output port x3o2: [2] M.P11
  sync input port x3i3: M.P8
  guarded input port x3i4: [6] M.P11
  guarded input port x3i5: M.P8
  guarded input port x3i6: [3] M.N.P9
  output port x3o7: [3] M.P11
  guarded input port x3i8: [6] P10
  output port x3o9: [2] M.N.P9
  guarded input port x3i10: [2] M.P8
  sync input port x3i11: [2] M.N.P9
  sync input port x3i12: [2] M.P8
  guarded input port x3i13: P10
  output port x3o14: [3] M.N.P9
  output port x3o15: M.N.P9
  output port x3o16: P10
}
module M {
interface If22 {
  output port x5o0: [2] M.N.P9
  output port x5o1: [1] M.P8
  sync input port x5i2: [1] P10
}
}
module M {
deployment topology Top33 {
  instance M.i29
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  telemetry connections instance Fx.tlmDb
  connections G0 {
    unmatched M.i29.x2o7 -> M.i29.x2i0
    M.i29.x4o6 -> M.i29.x0i2
    M.i29.x2o3 -> M.i29.x3i8
    M.i29.x0o4 -> M.i29.x3i12
    M.i29.x2o2[0] -> M.i29.x0i2[0]
    M.i29.x3o7[0] -> M.i29.x0i2
    M.i29.x3o16 -> M.i29.x2i0
    unmatched M.i29.x3o15[0] -> M.i29.x2i6
  }
  connections G1 {
    M.i29.po8[0] -> M.i29.x0i6
    unmatched M.i29.x2o5[0] -> M.i29.pi5[1]
    unmatched M.i29.x2o2 -> M.i29.x3i4
    M.i29.x2o3[1] -> M.i29.x2i0
  }
  connections G2 {

  }
  connections G3 {
    unmatched M.i29.x4o1[0] -> M.i29.x3i4
    M.i29.x3o14 -> M.i29.pi1[0]
    unmatched M.i29.x3o1[0] -> M.i29.x3i4[4]
    M.i29.x2o5[1] -> M.i29.pi7
    M.i29.x2o5 -> M.i29.x3i4
    M.i29.x3o7[1] -> M.i29.x0i2
  }
  connections G4 {
    unmatched M.i29.x2o2 -> M.i29.pi5[0]
    M.i29.x3o2 -> M.i29.x0i2
    unmatched M.i29.x3o2 -> M.i29.pi5
    M.i29.x3o9[0] -> M.i29.x2i6
    unmatched M.i29.x2o1 -> M.i29.pi1
    unmatched M.i29.x3o9 -> M.i29.x2i6[2]
    M.i29.po2[0] -> M.i29.x2i6[1]
    M.i29.po8 -> M.i29.x3i5
    unmatched M.i29.x4o0 -> M.i29.pi7
  }
  connections G5 {
    unmatched M.i29.x3o0[0] -> M.i29.x3i4[4]
    M.i29.x3o7 -> M.i29.x0i2
    M.i29.x0o1[0] -> M.i29.x0i0[1]
    unmatched M.i29.x3o1 -> M.i29.x0i2[0]
    M.i29.x2o1[1] -> M.i29.x3i6[1]
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.i29.ch8
    }
    packet Pk1 id 2 group 1 {
      M.i29.ch5
    }
    packet Pk2 group 1 {
      M.i29.ch1
    }
    packet Pk3 id 6 group 3 {
      M.i29.ch4
    }
    packet Pk4 group 3 {
      M.i29.ch7
    }
    packet Pk5 id 10 group 0 {
      M.i29.ch2
    }
    packet Pk6 group 1 {
      M.i29.ch0
    }
    packet Pk7 id 14 group 0 {
      
    }
    packet Pk8 id 16 group 0 {
      
    }
  } omit {
    M.i29.ch3
    M.i29.ch6
  }
  telemetry packets PS1 {
    packet Pk0 group 0 {
      M.i29.ch1
      M.i29.ch8
    }
    packet Pk1 id 2 group 3 {
      M.i29.ch7
      M.i29.ch2
    }
    packet Pk2 id 4 group 3 {
      M.i29.ch6
      M.i29.ch0
    }
    packet Pk3 group 0 {
      M.i29.ch5
      M.i29.ch5
    }
    packet Pk4 id 8 group 1 {
      M.i29.ch4
    }
  } omit {
    M.i29.ch3
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 3 {
      M.i29.ch5
      M.i29.ch0
      M.i29.ch2
      M.i29.ch6
      M.i29.ch7
      M.i29.ch8
      M.i29.ch4
      M.i29.ch3
    }
  } omit {
    M.i29.ch1
  }
  telemetry packets PS3 {
    packet Pk0 group 0 {
      M.i29.ch3
    }
    packet Pk1 group 1 {
      M.i29.ch7
    }
    packet Pk2 group 1 {
      M.i29.ch0
    }
    packet Pk3 group 3 {
      
    }
    packet Pk4 group 3 {
      
    }
    packet Pk5 id 10 group 2 {
      
    }
    packet Pk6 group 3 {
      M.i29.ch7
    }
    packet Pk7 id 14 group 3 {
      
    }
    packet Pk8 group 1 {
      
    }
  } omit {
    M.i29.ch8
    M.i29.ch5
    M.i29.ch2
    M.i29.ch6
    M.i29.ch1
    M.i29.ch4
  }
  telemetry packets PS4 {
    packet Pk0 group 2 {
      M.i29.ch1
      M.i29.ch6
    }
  } omit {
    M.i29.ch7
    M.i29.ch2
    M.i29.ch8
    M.i29.ch3
    M.i29.ch0
    M.i29.ch4
    M.i29.ch5
  }
}
}
module K {
deployment topology Top34 {
  instance M.N.i30
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog { M.N.i30 }
  param connections instance Fx.prmDb
  text event connections instance Fx.txtLog { M.N.i30 }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.N.i30.ch20
    }
    packet Pk1 group 0 {
      M.N.i30.ch18
    }
    packet Pk2 id 4 group 1 {
      M.N.i30.ch25
    }
    packet Pk3 group 2 {
      M.N.i30.ch3
    }
    packet Pk4 id 8 group 1 {
      M.N.i30.ch11
    }
    packet Pk5 id 10 group 1 {
      M.N.i30.ch22
    }
    packet Pk6 id 12 group 0 {
      M.N.i30.ch16
    }
    packet Pk7 id 14 group 3 {
      M.N.i30.ch7
      M.N.i30.ch7
    }
    packet Pk8 group 1 {
      M.N.i30.ch8
    }
    packet Pk9 id 18 group 2 {
      M.N.i30.ch1
    }
    packet Pk10 id 20 group 3 {
      M.N.i30.ch30
    }
    packet Pk11 id 22 group 0 {
      M.N.i30.ch24
      M.N.i30.ch24
    }
    packet Pk12 id 24 group 2 {
      M.N.i30.ch29
    }
    packet Pk13 id 26 group 3 {
      M.N.i30.ch14
    }
    packet Pk14 group 2 {
      M.N.i30.ch21
    }
    packet Pk15 id 30 group 1 {
      M.N.i30.ch5
    }
    packet Pk16 id 32 group 1 {
      
    }
  } omit {
    M.N.i30.ch15
    M.N.i30.ch27
    M.N.i30.ch0
    M.N.i30.ch9
    M.N.i30.ch28
    M.N.i30.ch6
    M.N.i30.ch19
    M.N.i30.ch2
    M.N.i30.ch32
    M.N.i30.ch26
    M.N.i30.ch12
    M.N.i30.ch23
    M.N.i30.ch17
    M.N.i30.ch10
    M.N.i30.ch13
    M.N.i30.ch31
    M.N.i30.ch4
  }
}
}
module K {
deployment topology Top37 {
  instance M.N.i25
  instance M.N.i27
  instance M.N.i30
  instance M.i29
  instance i28
  instance i26
  connections G0 {
    i26.x3o14[0] -> M.N.i25.x1i2[0]
    M.N.i27.x3o0 -> M.N.i27.x0i2[0]
    i26.x0o1 -> i28.pi25
    M.i29.x3o14 -> M.N.i25.x1i3
    M.i29.x0o1 -> M.N.i30.x3i10
    M.N.i27.po2[0] -> i28.pi15
    M.N.i25.po9[0] -> M.N.i30.x3i11
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      i26.ch8
      M.N.i30.ch26
      M.N.i30.ch7
      M.N.i30.ch32
      M.N.i30.ch26
    }
    packet Pk1 group 1 {
      i28.ch25
      M.N.i30.ch15
      i28.ch4
      M.N.i30.ch29
    }
    packet Pk2 id 4 group 0 {
      M.N.i27.ch2
      M.i29.ch1
      M.N.i25.ch18
    }
    packet Pk3 id 6 group 0 {
      M.N.i30.ch6
      M.N.i25.ch26
      i28.ch10
    }
    packet Pk4 id 8 group 2 {
      M.N.i27.ch0
      M.N.i30.ch14
      M.N.i27.ch3
    }
    packet Pk5 id 10 group 3 {
      i28.ch31
      i28.ch19
      M.N.i25.ch2
    }
    packet Pk6 id 12 group 2 {
      M.N.i25.ch14
      i28.ch7
      i28.ch30
    }
    packet Pk7 id 14 group 1 {
      M.N.i25.ch12
      M.N.i25.ch7
      M.N.i25.ch11
    }
    packet Pk8 id 16 group 0 {
      M.N.i25.ch28
      i28.ch26
      M.N.i25.ch25
    }
    packet Pk9 id 18 group 1 {
      M.i29.ch7
      M.N.i25.ch17
      i28.ch23
    }
    packet Pk10 id 20 group 2 {
      M.N.i30.ch22
      M.N.i30.ch17
      M.N.i30.ch24
    }
    packet Pk11 group 3 {
      M.N.i25.ch23
      M.N.i30.ch23
      M.N.i25.ch15
    }
    packet Pk12 group 1 {
      M.i29.ch8
      M.N.i30.ch4
      M.N.i30.ch30
    }
    packet Pk13 id 26 group 2 {
      M.N.i30.ch25
      i26.ch3
      i28.ch12
    }
    packet Pk14 id 28 group 1 {
      i28.ch2
      M.N.i25.ch31
      i28.ch27
    }
    packet Pk15 id 30 group 1 {
      M.N.i30.ch9
      i26.ch5
      i28.ch8
    }
    packet Pk16 id 32 group 1 {
      i28.ch15
      i26.ch1
      i28.ch13
    }
    packet Pk17 group 3 {
      M.N.i30.ch8
      i26.ch4
      M.N.i25.ch6
    }
    packet Pk18 group 0 {
      M.N.i30.ch16
      M.N.i27.ch7
      M.N.i25.ch4
    }
    packet Pk19 id 38 group 0 {
      M.N.i25.ch16
      M.i29.ch4
      i28.ch11
    }
    packet Pk20 group 0 {
      M.N.i27.ch8
      M.N.i25.ch8
      i28.ch18
    }
    packet Pk21 id 42 group 1 {
      M.i29.ch0
      i28.ch24
      M.N.i25.ch10
    }
    packet Pk22 id 44 group 2 {
      M.N.i25.ch3
      i28.ch3
      M.N.i30.ch12
    }
    packet Pk23 id 46 group 1 {
      M.N.i25.ch9
      M.N.i30.ch13
      M.N.i30.ch18
    }
    packet Pk24 group 1 {
      M.i29.ch3
      M.N.i25.ch19
      i28.ch32
    }
    packet Pk25 id 50 group 0 {
      M.N.i30.ch21
      M.N.i27.ch1
      M.N.i25.ch13
    }
    packet Pk26 id 52 group 2 {
      i28.ch28
      i28.ch16
      M.i29.ch6
    }
    packet Pk27 id 54 group 1 {
      M.N.i30.ch1
      M.N.i25.ch27
      M.N.i30.ch28
    }
    packet Pk28 group 0 {
      M.N.i30.ch11
      M.N.i30.ch20
      M.N.i30.ch0
    }
    packet Pk29 group 1 {
      M.i29.ch2
      i28.ch20
      i28.ch1
    }
    packet Pk30 id 60 group 2 {
      M.N.i30.ch3
      i28.ch0
      i26.ch6
    }
    packet Pk31 id 62 group 3 {
      i28.ch22
      M.N.i27.ch4
      M.i29.ch5
    }
    packet Pk32 id 64 group 2 {
      M.N.i25.ch21
      M.N.i25.ch30
      M.N.i25.ch29
    }
  } omit {
    M.N.i30.ch2
    i26.ch2
    M.N.i30.ch27
    M.N.i27.ch6
    M.N.i25.ch24
    M.N.i25.ch22
    M.N.i30.ch31
    i28.ch14
    i26.ch0
    M.N.i30.ch5
    M.N.i27.ch5
    M.N.i30.ch10
    M.N.i25.ch32
    M.N.i25.ch20
    i26.ch7
    i28.ch9
    i28.ch29
    M.N.i25.ch1
    M.N.i25.ch0
    i28.ch6
    M.N.i30.ch19
    i28.ch5
    i28.ch17
    i28.ch21
    M.N.i25.ch5
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      M.i29.ch5
      M.N.i27.ch8
      M.N.i30.ch11
      M.N.i30.ch13
      M.N.i30.ch25
      M.N.i25.ch27
      M.N.i27.ch0
      i28.ch4
      M.N.i25.ch7
      M.i29.ch8
      M.N.i30.ch19
    }
    packet Pk1 id 2 group 0 {
      M.N.i30.ch16
      M.N.i25.ch21
      i28.ch2
      i26.ch0
      M.N.i30.ch10
      M.N.i25.ch19
      M.N.i30.ch5
      M.N.i30.ch7
      M.N.i30.ch30
      M.N.i25.ch14
      M.N.i30.ch22
    }
    packet Pk2 id 4 group 3 {
      i28.ch6
      M.N.i30.ch28
      M.N.i25.ch31
      i28.ch25
      M.N.i27.ch4
      i28.ch30
      M.N.i27.ch6
      M.N.i25.ch30
      M.i29.ch1
      M.N.i30.ch21
      M.N.i30.ch18
    }
    packet Pk3 group 3 {
      i26.ch8
      M.N.i25.ch5
      i28.ch16
      i26.ch2
      i28.ch12
      i28.ch20
      M.i29.ch4
      M.N.i25.ch13
      i28.ch14
      M.N.i25.ch6
      M.N.i25.ch17
    }
    packet Pk4 id 8 group 2 {
      i28.ch9
      i28.ch18
      i28.ch8
      M.N.i25.ch26
      M.i29.ch7
      M.N.i25.ch29
      M.N.i25.ch24
      M.N.i25.ch3
      M.N.i30.ch12
      M.N.i25.ch18
    }
    packet Pk5 group 2 {
      M.N.i30.ch8
      i28.ch3
      M.N.i25.ch2
      M.N.i25.ch22
      M.N.i25.ch9
      M.N.i30.ch15
      i28.ch1
      M.i29.ch2
      i28.ch23
      M.N.i27.ch3
    }
  } omit {
    i26.ch1
    M.i29.ch6
    M.N.i27.ch2
    i28.ch19
    i26.ch7
    M.N.i25.ch28
    i26.ch5
    M.N.i30.ch32
    i28.ch31
    i28.ch28
    i28.ch24
    i28.ch32
    i28.ch17
    M.N.i30.ch24
    M.N.i30.ch27
    M.N.i25.ch20
    M.N.i30.ch17
    M.N.i27.ch1
    i28.ch0
    M.N.i25.ch11
    M.N.i30.ch14
    i28.ch22
    M.i29.ch0
    M.N.i25.ch1
    i28.ch13
    M.N.i30.ch23
    M.N.i25.ch16
    M.N.i27.ch7
    i28.ch26
    i28.ch29
    M.N.i25.ch0
    i28.ch5
    i26.ch6
    M.N.i30.ch26
    M.N.i30.ch31
    i26.ch3
    M.N.i25.ch32
    M.N.i30.ch9
    i26.ch4
    M.N.i30.ch2
    M.N.i27.ch5
    M.N.i30.ch0
    M.N.i25.ch4
    i28.ch21
    M.N.i30.ch29
    M.N.i30.ch6
    i28.ch10
    M.N.i30.ch4
    M.N.i25.ch15
    M.N.i30.ch20
    M.N.i25.ch23
    i28.ch15
    M.N.i25.ch12
    i28.ch7
    i28.ch27
    M.N.i30.ch3
    M.i29.ch3
    i28.ch11
    M.N.i25.ch25
    M.N.i25.ch8
    M.N.i30.ch1
    M.N.i25.ch10
  }
}
}
topology Top38 {
  import M.N.Top36
  instance M.N.i27
  instance M.N.i25
  instance M.i29
  instance i26
  instance M.N.i30
  instance i28
  connections G0 {
    i26.x3o16 -> M.i29.x3i8[5]
    i28.x4o1[0] -> M.N.i25.x4i3
    i26.x0o1 -> M.i29.x3i12[0]
    M.i29.x0o4 -> M.N.i25.x3i10
    i26.x4o5 -> M.N.i25.pi16
    M.N.i25.x3o9 -> M.N.i25.pi15
    M.N.i30.x3o0 -> M.i29.x3i4
    M.i29.x2o5 -> M.i29.x4i3
    M.N.i30.x4o5[0] -> M.N.i27.pi5
  }
  connections G1 {

  }
}
