module K {
dictionary array A9 = [2] F32
}
module M {
module N {
constant BBc13 = 3
}
}
module K {
enum E8: U8 { K0, K1, K2, K3, K4, K5, K6 }
}
module M {
module N {
dictionary struct S2 { f2: U64, f0: K.T1, f3: U64, f1: [3] U64 }
}
}
module M {
instance i22: C18 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module M {
constant c14 = K.E8.K1
}
module M {
constant c7 = 0
}
module K {
port P15(a0: A11)
}
instance i20: C18 base id 0x10000 queue size 10 stack size 1024 priority 5
module K {
instance i25: C18 base id 0x60000 queue size 10 stack size 1024 priority 5
}
module K {
dictionary type T1 = I32
}
module M {
module N {
constant c10 = { m14 = true, m4 = [1,2], m7 = [1,2], m0 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m9 = 2.5, m2 = [1,2], m16 = [1,2], m1 = 1, m6 = [1,2], m12 = 2.5, m11 = "s", m5 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m3 = "s", m8 = [1,2], m15 = "s", m10 = 2.5, m13 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 } }
}
}
module M {
instance i21: M.AaC19 base id 0x20000 queue size 10
}
deployment topology Top26 {
  instance M.i21
  instance K.i25
  instance i20
  instance M.N.i23
  instance M.i22
  instance M.i24
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    K.i25.po2[0] -> M.i22.pi0[1]
    i20.po2 -> K.i25.pi3
    M.i22.po5 -> M.i24.pi3[2]
    K.i25.po5 -> M.i24.pi0[1]
    K.i25.po1[0] -> M.i22.pi0
    M.i24.po5[0] -> i20.pi4[5]
    i20.po2[1] -> K.i25.pi0
    i20.po5[0] -> K.i25.pi3
    M.i24.po1 -> M.i24.pi0
    i20.po5 -> M.i24.pi3[0]
  }
  connections G1 {
    K.i25.po2 -> K.i25.pi3
    K.i25.po5[1] -> M.i22.pi6[0]
    M.i22.po2 -> i20.pi3[2]
    i20.po5 -> M.i22.pi3
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      K.i25.ch3
    }
    packet Pk1 id 2 group 3 {
      i20.ch4
    }
    packet Pk2 group 1 {
      M.i24.ch1
    }
    packet Pk3 group 3 {
      M.i21.ch0
    }
    packet Pk4 group 1 {
      M.i22.ch3
    }
    packet Pk5 id 10 group 2 {
      M.i24.ch4
    }
    packet Pk6 group 0 {
      M.i22.ch1
    }
    packet Pk7 group 3 {
      M.i24.ch2
    }
    packet Pk8 id 16 group 3 {
      M.N.i23.ch1
    }
    packet Pk9 id 18 group 1 {
      i20.ch3
    }
    packet Pk10 group 2 {
      
    }
    packet Pk11 group 3 {
      
    }
    packet Pk12 id 24 group 2 {
      
    }
    packet Pk13 group 3 {
      
    }
    packet Pk14 id 28 group 2 {
      
    }
    packet Pk15 id 30 group 3 {
      
    }
    packet Pk16 id 32 group 1 {
      
    }
    packet Pk17 group 3 {
      
    }
    packet Pk18 id 36 group 2 {
      
    }
    packet Pk19 id 38 group 2 {
      
    }
    packet Pk20 group 0 {
      
    }
    packet Pk21 group 0 {
      
    }
    packet Pk22 group 2 {
      
    }
    packet Pk23 id 46 group 1 {
      M.i21.ch0
    }
    packet Pk24 group 0 {
      
    }
    packet Pk25 id 50 group 1 {
      
    }
    packet Pk26 group 3 {
      
    }
    packet Pk27 id 54 group 0 {
      
    }
    packet Pk28 group 3 {
      
    }
    packet Pk29 id 58 group 2 {
      
    }
    packet Pk30 group 3 {
      M.N.i23.ch1
    }
    packet Pk31 id 62 group 3 {
      
    }
    packet Pk32 id 64 group 0 {
      
    }
    packet Pk33 id 66 group 2 {
      
    }
  } omit {
    K.i25.ch2
    M.i24.ch0
    K.i25.ch0
    M.N.i23.ch0
    M.i22.ch4
    M.i22.ch2
    K.i25.ch4
    K.i25.ch1
    M.i22.ch0
    i20.ch2
    M.i21.ch1
    i20.ch0
    M.i24.ch3
    i20.ch1
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      K.i25.ch0
      M.N.i23.ch1
    }
    packet Pk1 group 2 {
      M.i22.ch1
      M.i22.ch2
    }
    packet Pk2 id 4 group 3 {
      M.i24.ch0
      M.i24.ch3
    }
    packet Pk3 id 6 group 0 {
      i20.ch3
      i20.ch3
    }
    packet Pk4 id 8 group 3 {
      K.i25.ch4
    }
    packet Pk5 id 10 group 3 {
      i20.ch1
    }
    packet Pk6 id 12 group 1 {
      M.i22.ch3
    }
  } omit {
    i20.ch4
    i20.ch0
    K.i25.ch3
    K.i25.ch2
    M.N.i23.ch0
    M.i24.ch1
    M.i22.ch0
    i20.ch2
    M.i21.ch1
    M.i21.ch0
    K.i25.ch1
    M.i24.ch2
    M.i24.ch4
    M.i22.ch4
  }
  telemetry packets PS2 {
    packet Pk0 group 0 {
      M.N.i23.ch0
      M.N.i23.ch0
    }
    packet Pk1 id 2 group 3 {
      M.i21.ch1
    }
    packet Pk2 id 4 group 3 {
      M.i24.ch3
    }
    packet Pk3 id 6 group 0 {
      K.i25.ch1
    }
    packet Pk4 id 8 group 0 {
      i20.ch1
    }
    packet Pk5 id 10 group 1 {
      M.N.i23.ch1
    }
    packet Pk6 group 2 {
      i20.ch0
    }
    packet Pk7 group 2 {
      M.i24.ch2
      M.i24.ch2
    }
    packet Pk8 id 16 group 3 {
      M.i21.ch0
    }
    packet Pk9 id 18 group 3 {
      M.i22.ch0
    }
    packet Pk10 id 20 group 0 {
      
    }
    packet Pk11 id 22 group 1 {
      
    }
  } omit {
    M.i24.ch0
    M.i22.ch3
    K.i25.ch2
    M.i22.ch2
    i20.ch2
    i20.ch4
    M.i22.ch1
    M.i24.ch1
    K.i25.ch4
    M.i22.ch4
    K.i25.ch3
    i20.ch3
    K.i25.ch0
    M.i24.ch4
  }
  telemetry packets PS3 {
    packet Pk0 group 3 {
      M.i22.ch1
      M.i24.ch2
      M.i24.ch1
      M.N.i23.ch1
    }
    packet Pk1 id 2 group 3 {
      M.i22.ch4
      K.i25.ch0
      K.i25.ch3
      M.i24.ch3
    }
    packet Pk2 id 4 group 0 {
      K.i25.ch4
      M.i21.ch0
      M.i24.ch4
    }
    packet Pk3 group 0 {
      K.i25.ch2
      M.i22.ch2
      M.N.i23.ch0
    }
    packet Pk4 id 8 group 3 {
      i20.ch0
      M.i22.ch3
      i20.ch4
      i20.ch4
    }
  } omit {
    K.i25.ch1
    M.i21.ch1
    i20.ch2
    M.i22.ch0
    i20.ch3
    M.i24.ch0
    i20.ch1
  }
  telemetry packets PS4 {
    packet Pk0 group 3 {
      K.i25.ch4
    }
    packet Pk1 id 2 group 0 {
      M.i22.ch0
    }
    packet Pk2 id 4 group 3 {
      M.i22.ch2
    }
    packet Pk3 id 6 group 3 {
      i20.ch2
    }
    packet Pk4 group 2 {
      M.i24.ch1
    }
    packet Pk5 id 10 group 1 {
      M.N.i23.ch0
    }
    packet Pk6 group 0 {
      K.i25.ch1
    }
    packet Pk7 group 1 {
      i20.ch4
    }
    packet Pk8 group 2 {
      K.i25.ch3
    }
    packet Pk9 group 1 {
      M.i22.ch1
    }
    packet Pk10 id 20 group 1 {
      M.i21.ch0
    }
    packet Pk11 group 1 {
      i20.ch0
    }
    packet Pk12 id 24 group 2 {
      M.i22.ch3
    }
    packet Pk13 group 0 {
      M.N.i23.ch1
    }
    packet Pk14 group 2 {
      i20.ch3
    }
    packet Pk15 group 0 {
      M.i24.ch4
    }
    packet Pk16 group 0 {
      
    }
  } omit {
    M.i24.ch3
    K.i25.ch0
    M.i22.ch4
    M.i21.ch1
    i20.ch1
    K.i25.ch2
    M.i24.ch0
    M.i24.ch2
  }
}
module M {
module N {
interface If17 {
  sync input port x1i0: [2] K.P15
  guarded input port x1i1: K.P15
  output port x1o2: K.P15
  guarded input port x1i3: K.P15
  output port x1o4: K.P15
  sync input port x1i5: [2] K.P15
  output port x1o6: K.P15
}
}
}
