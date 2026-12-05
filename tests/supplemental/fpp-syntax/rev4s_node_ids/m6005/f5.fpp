module M {
dictionary struct S8 { f0: F64 }
}
module M {
module N {
port P13()
}
}
module M {
module N {
interface If19 {
  guarded input port x0i0: [6] P15
  output port x0o1: [3] M.N.P13
  sync input port x0i2: [6] M.P16
  output port x0o3: [2] M.N.P13
  output port x0o4: [2] M.P14
  guarded input port x0i5: [2] P15
  guarded input port x0i6: M.P14
  output port x0o7: [2] M.N.P13
  output port x0o8: [2] P15
  output port x0o9: [2] M.N.P13
  guarded input port x0i10: M.N.P13
  guarded input port x0i11: M.N.P13
}
}
}
module M {
instance i26: M.N.C20 base id 0x60000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance BBi27: M.N.C20 base id 0x70000 queue size 10 stack size 1024 priority 5
}
}
module M {
deployment topology Top33 {
  instance M.i28
  instance M.i26
  instance M.i29
  instance i31
  instance M.N.BBi27
  connections G0 {
    M.i29.po0 -> M.N.BBi27.pi1[2]
    M.N.BBi27.po0 -> M.i29.pi1[4]
  }
  connections G1 {
    M.i28.po0 -> i31.pi1
  }
  connections G2 {
    M.i28.po2 -> M.i28.pi3
    M.N.BBi27.po0 -> i31.pi1
    M.i29.po0[1] -> M.i29.pi1[2]
    M.i29.po2[0] -> M.N.BBi27.pi3
    M.i29.po2 -> M.i28.pi3
    M.i29.po2[2] -> M.i26.pi3
    M.i26.po0 -> i31.pi1[5]
    M.i28.po2[1] -> M.i29.pi3[0]
    i31.po2 -> M.N.BBi27.pi3[0]
    i31.po0 -> M.i28.pi1
  }
  connections G3 {
    M.i28.po0[1] -> i31.pi1
    i31.po0[1] -> M.N.BBi27.pi1[3]
  }
  connections G4 {
    i31.po2[1] -> i31.pi3[0]
    M.i28.po2[2] -> M.N.BBi27.pi3[0]
    M.i26.po2 -> M.N.BBi27.pi3
    M.i26.po0[1] -> M.i28.pi1
    M.i26.po2 -> i31.pi3
    i31.po2 -> i31.pi3
    M.N.BBi27.po2 -> M.N.BBi27.pi3
    M.N.BBi27.po2[1] -> M.i26.pi3
    M.N.BBi27.po2 -> M.i29.pi3[0]
  }
  connections G5 {
    M.i26.po2 -> M.i26.pi3
  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      
    }
    packet Pk1 group 0 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 id 6 group 0 {
      
    }
    packet Pk4 group 2 {
      
    }
    packet Pk5 group 2 {
      
    }
    packet Pk6 group 3 {
      
    }
    packet Pk7 id 14 group 0 {
      
    }
    packet Pk8 group 2 {
      
    }
    packet Pk9 id 18 group 1 {
      
    }
    packet Pk10 id 20 group 1 {
      
    }
    packet Pk11 group 0 {
      
    }
    packet Pk12 id 24 group 3 {
      
    }
    packet Pk13 group 2 {
      
    }
    packet Pk14 group 1 {
      
    }
    packet Pk15 group 2 {
      
    }
    packet Pk16 group 3 {
      
    }
    packet Pk17 group 3 {
      
    }
    packet Pk18 id 36 group 0 {
      
    }
    packet Pk19 id 38 group 1 {
      
    }
    packet Pk20 group 2 {
      
    }
    packet Pk21 id 42 group 1 {
      
    }
    packet Pk22 id 44 group 2 {
      
    }
    packet Pk23 group 3 {
      
    }
    packet Pk24 id 48 group 2 {
      
    }
    packet Pk25 group 0 {
      
    }
    packet Pk26 group 0 {
      
    }
    packet Pk27 id 54 group 2 {
      
    }
    packet Pk28 id 56 group 0 {
      
    }
    packet Pk29 group 3 {
      
    }
    packet Pk30 id 60 group 2 {
      
    }
    packet Pk31 id 62 group 3 {
      
    }
    packet Pk32 id 64 group 2 {
      
    }
    packet Pk33 id 66 group 2 {
      
    }
  } omit {
    M.i29.ch2
    M.N.BBi27.ch0
    i31.ch1
    M.N.BBi27.ch1
    M.i29.ch1
    M.i29.ch4
    M.i26.ch2
    M.i29.ch6
    M.i28.ch6
    M.i28.ch0
    M.i29.ch5
    M.i29.ch3
    M.i28.ch3
    M.i26.ch5
    M.N.BBi27.ch3
    M.N.BBi27.ch5
    M.i26.ch6
    M.i28.ch2
    i31.ch3
    i31.ch5
    i31.ch6
    i31.ch4
    M.N.BBi27.ch4
    M.i26.ch3
    M.i28.ch5
    M.i26.ch4
    i31.ch2
    M.N.BBi27.ch2
    M.i26.ch0
    i31.ch0
    M.i28.ch4
    M.i28.ch1
    M.i26.ch1
    M.N.BBi27.ch6
    M.i29.ch0
  }
}
}
module M {
deployment topology Top34 {
  instance M.i28
  instance M.i29
  instance M.N.i32
  instance K.i23
  instance M.i26
  instance M.N.BBi27
  instance K.i25
  connections G0 {

  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      M.i29.ch5
    }
    packet Pk1 group 3 {
      M.i28.ch3
    }
    packet Pk2 group 1 {
      K.i25.ch1
    }
    packet Pk3 id 6 group 0 {
      M.i29.ch6
    }
    packet Pk4 id 8 group 2 {
      M.N.BBi27.ch6
      M.N.BBi27.ch6
    }
  } omit {
    M.i28.ch5
    K.i23.ch1
    M.i26.ch0
    K.i25.ch0
    M.i29.ch0
    M.i26.ch5
    M.i26.ch2
    M.N.i32.ch5
    M.i28.ch2
    K.i25.ch6
    K.i23.ch6
    M.N.BBi27.ch0
    K.i25.ch4
    M.N.BBi27.ch3
    K.i23.ch2
    M.N.i32.ch1
    M.i26.ch3
    M.i29.ch2
    K.i23.ch4
    M.i26.ch4
    M.i28.ch4
    K.i23.ch0
    M.N.BBi27.ch1
    K.i25.ch2
    K.i23.ch3
    M.i28.ch1
    M.i26.ch1
    M.i29.ch3
    M.N.BBi27.ch4
    M.N.i32.ch3
    K.i23.ch5
    K.i25.ch3
    M.i29.ch4
    M.N.i32.ch4
    M.N.i32.ch0
    M.i29.ch1
    K.i25.ch5
    M.i28.ch6
    M.N.i32.ch2
    M.N.i32.ch6
    M.i26.ch6
    M.N.BBi27.ch2
    M.i28.ch0
    M.N.BBi27.ch5
  }
  telemetry packets PS1 {
    packet Pk0 group 0 {
      K.i23.ch2
      M.i29.ch3
    }
    packet Pk1 id 2 group 0 {
      M.N.BBi27.ch4
      M.i29.ch6
    }
    packet Pk2 id 4 group 3 {
      M.i29.ch5
      M.i29.ch4
    }
    packet Pk3 id 6 group 1 {
      M.N.BBi27.ch3
      M.i28.ch1
      M.N.BBi27.ch3
    }
    packet Pk4 id 8 group 2 {
      M.i26.ch2
      M.i26.ch2
    }
  } omit {
    M.N.BBi27.ch1
    M.i28.ch2
    M.i26.ch0
    M.i28.ch5
    K.i25.ch5
    M.i28.ch6
    M.i29.ch1
    M.N.BBi27.ch2
    M.i26.ch5
    M.i26.ch3
    M.i29.ch2
    M.i29.ch0
    K.i23.ch4
    M.N.i32.ch4
    K.i25.ch2
    M.N.i32.ch2
    M.N.BBi27.ch6
    K.i25.ch0
    M.i26.ch4
    M.N.i32.ch0
    M.i28.ch4
    K.i25.ch1
    M.N.i32.ch5
    M.N.i32.ch1
    M.N.i32.ch3
    M.N.BBi27.ch0
    M.N.i32.ch6
    K.i25.ch4
    M.i28.ch3
    K.i23.ch5
    K.i23.ch3
    K.i23.ch0
    K.i25.ch6
    M.i26.ch6
    M.i28.ch0
    K.i23.ch1
    M.i26.ch1
    K.i23.ch6
    K.i25.ch3
    M.N.BBi27.ch5
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 3 {
      K.i25.ch3
      M.i29.ch3
      K.i23.ch1
      K.i25.ch6
      M.N.BBi27.ch6
      M.i29.ch6
      M.N.i32.ch3
    }
    packet Pk1 group 2 {
      M.N.BBi27.ch5
      M.N.BBi27.ch1
      M.i26.ch1
      K.i23.ch3
      M.i28.ch2
      K.i23.ch6
      K.i23.ch0
    }
    packet Pk2 group 2 {
      K.i23.ch5
      M.i29.ch0
      M.i28.ch4
      M.i28.ch6
      M.i29.ch5
      M.N.i32.ch5
      K.i25.ch1
    }
    packet Pk3 id 6 group 1 {
      M.i28.ch1
      K.i25.ch0
      M.i26.ch6
      M.N.i32.ch0
      M.N.BBi27.ch3
      M.i26.ch2
      M.N.i32.ch2
    }
    packet Pk4 group 3 {
      M.i26.ch0
      K.i23.ch2
      M.i28.ch0
      M.N.i32.ch4
      K.i25.ch5
      M.N.i32.ch6
      M.i29.ch4
    }
    packet Pk5 group 3 {
      M.N.BBi27.ch4
      M.i26.ch3
      M.N.i32.ch1
      M.i29.ch1
      K.i25.ch4
      M.i26.ch4
      M.i29.ch2
    }
    packet Pk6 id 12 group 0 {
      K.i25.ch2
      M.i26.ch5
      M.N.BBi27.ch0
      M.i28.ch5
      M.N.BBi27.ch2
      K.i23.ch4
      M.i28.ch3
    }
  }
  telemetry packets PS3 {
    packet Pk0 group 3 {
      M.i26.ch3
    }
    packet Pk1 group 1 {
      M.i26.ch5
    }
    packet Pk2 id 4 group 1 {
      M.i29.ch5
    }
    packet Pk3 id 6 group 3 {
      M.N.i32.ch3
      M.N.i32.ch3
    }
    packet Pk4 id 8 group 0 {
      M.N.BBi27.ch3
    }
    packet Pk5 id 10 group 2 {
      K.i25.ch6
    }
    packet Pk6 id 12 group 3 {
      M.i28.ch2
    }
    packet Pk7 group 1 {
      M.N.i32.ch0
    }
    packet Pk8 group 0 {
      M.i28.ch1
    }
    packet Pk9 id 18 group 3 {
      M.i26.ch4
    }
    packet Pk10 group 2 {
      K.i23.ch1
      K.i23.ch1
    }
    packet Pk11 id 22 group 3 {
      M.i28.ch0
    }
    packet Pk12 id 24 group 1 {
      M.N.BBi27.ch2
    }
    packet Pk13 id 26 group 0 {
      K.i25.ch3
    }
    packet Pk14 group 1 {
      K.i23.ch2
    }
    packet Pk15 id 30 group 1 {
      M.i26.ch0
    }
    packet Pk16 id 32 group 0 {
      M.N.BBi27.ch6
    }
    packet Pk17 group 0 {
      M.N.i32.ch5
    }
    packet Pk18 id 36 group 1 {
      K.i23.ch4
    }
    packet Pk19 group 0 {
      M.N.BBi27.ch5
    }
    packet Pk20 group 3 {
      K.i23.ch5
    }
    packet Pk21 group 1 {
      M.i29.ch1
    }
    packet Pk22 group 1 {
      M.i26.ch2
    }
    packet Pk23 id 46 group 1 {
      K.i25.ch4
    }
    packet Pk24 id 48 group 1 {
      K.i25.ch1
      K.i25.ch1
    }
    packet Pk25 group 3 {
      M.i28.ch3
    }
    packet Pk26 id 52 group 3 {
      M.N.i32.ch6
    }
    packet Pk27 group 0 {
      M.i26.ch6
    }
    packet Pk28 id 56 group 2 {
      M.i29.ch0
    }
    packet Pk29 id 58 group 1 {
      K.i23.ch6
      K.i23.ch6
    }
    packet Pk30 group 0 {
      M.N.i32.ch4
    }
    packet Pk31 id 62 group 0 {
      M.i29.ch4
    }
    packet Pk32 group 2 {
      
    }
    packet Pk33 id 66 group 0 {
      
    }
  } omit {
    M.N.BBi27.ch0
    M.i28.ch6
    K.i25.ch5
    K.i23.ch0
    M.i28.ch5
    M.i29.ch3
    M.N.i32.ch2
    K.i23.ch3
    M.i28.ch4
    K.i25.ch2
    M.N.BBi27.ch1
    K.i25.ch0
    M.i29.ch6
    M.i29.ch2
    M.N.BBi27.ch4
    M.i26.ch1
    M.N.i32.ch1
  }
  telemetry packets PS4 {
    packet Pk0 group 2 {
      K.i23.ch6
      M.N.BBi27.ch5
      M.i26.ch1
      M.i26.ch2
      M.i26.ch4
      K.i25.ch2
      M.N.BBi27.ch4
    }
    packet Pk1 group 2 {
      K.i23.ch5
      M.i28.ch0
      M.i26.ch6
      M.i29.ch0
      M.i29.ch3
      K.i25.ch3
      M.N.i32.ch1
    }
    packet Pk2 id 4 group 3 {
      M.N.BBi27.ch3
      K.i23.ch0
      M.i29.ch1
      M.i28.ch3
      M.N.BBi27.ch6
      M.i28.ch4
      K.i23.ch2
    }
  } omit {
    M.i26.ch5
    M.i28.ch6
    M.i26.ch0
    M.N.i32.ch0
    M.i29.ch6
    K.i23.ch3
    K.i25.ch5
    M.i29.ch2
    M.i28.ch1
    M.i28.ch5
    K.i25.ch4
    M.i28.ch2
    M.N.i32.ch3
    K.i25.ch1
    M.N.BBi27.ch1
    M.i26.ch3
    K.i25.ch0
    M.N.i32.ch6
    M.N.i32.ch2
    K.i23.ch4
    M.N.BBi27.ch0
    M.N.i32.ch4
    M.i29.ch4
    M.N.BBi27.ch2
    M.N.i32.ch5
    K.i23.ch1
    K.i25.ch6
    M.i29.ch5
  }
}
}
module K {
topology Top41 {
  instance i31
  instance M.i22
  instance M.N.i32
  instance i21
  instance i24
  instance M.i30
  import M.N.Top38
  instance K.i23
  instance M.i28
  instance M.i29
  instance M.N.BBi27
  instance K.i25
  import K.Top35
  import M.Top39
  instance M.i26
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  param connections instance Fx.prmDb { M.N.BBi27, M.i28, i21, M.N.i32, K.i23 }
  connections G0 {
    i21.po0 -> M.i30.pi1
    i24.po2[0] -> M.i22.pi3
    M.N.BBi27.po2[0] -> M.N.BBi27.pi3
    i21.po0[1] -> M.i30.pi1
  }
}
}
