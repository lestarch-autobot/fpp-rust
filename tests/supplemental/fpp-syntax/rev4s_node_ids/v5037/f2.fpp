module M {
dictionary struct S8 { f2: I16, f1: I8, f0: M.N.A2 }
}
module K {
dictionary constant c14 = 4
}
module M {
module N {
enum E15 { K0, K1, K2, K3, K4, K5 }
}
}
module M {
module N {
port P18(ref a0: U8, ref a1: M.S8)
}
}
instance i29: K.C26 base id 0x20000
module M {
instance i37: M.N.BBC27 base id 0xA0000 queue size 10
}
module K {
instance i38: M.N.BBC27 base id 0xB0000 queue size 10
}
module M {
deployment topology Top41 {
  instance M.i36
  instance K.i30
  instance M.i35
  instance M.i37
  instance i39
  instance M.i28
  instance K.i34
  connections G0 {
    i39.po5 -> K.i30.pi1
    M.i28.x1o1 -> M.i36.pi5
    M.i28.po3[0] -> M.i37.pi6
    K.i34.po5 -> M.i28.pi0
    K.i34.po2 -> i39.pi0[0]
    M.i37.po3[0] -> M.i36.pi6
  }
  connections G1 {
    M.i28.x1o1 -> K.i30.pi5
    M.i37.po3[1] -> M.i36.pi6[0]
    K.i30.po3[0] -> M.i37.pi6
    M.i37.x1o1 -> M.i37.pi1[0]
    K.i34.po5 -> M.i36.pi0[1]
    i39.po2[0] -> i39.pi0
  }
  connections G2 {
    M.i28.x1o1 -> M.i37.pi1[0]
    M.i36.x1o1[0] -> M.i28.pi0[1]
    M.i28.x1o0 -> M.i36.x1i2[0]
    M.i36.x1o1 -> M.i28.pi0[3]
    M.i35.x1o1 -> M.i36.pi2
    K.i30.x1o1[0] -> K.i30.pi1
    M.i35.x1o0[0] -> M.i37.x1i3
    M.i36.po3 -> M.i36.pi6
  }
  connections G3 {
    M.i35.po3[0] -> M.i36.pi6[0]
    i39.po5[1] -> K.i30.pi1
    M.i36.po3 -> M.i37.pi6
  }
  connections G4 {
    M.i35.po3 -> M.i28.pi6[0]
    K.i30.x1o1 -> M.i36.pi0
  }
  connections G5 {
    M.i28.po3 -> M.i37.pi6[0]
    M.i36.x1o0 -> M.i35.x1i2
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      K.i34.ch1
    }
    packet Pk1 group 3 {
      M.i35.ch0
    }
    packet Pk2 id 4 group 1 {
      
    }
    packet Pk3 id 6 group 0 {
      
    }
    packet Pk4 id 8 group 2 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 id 12 group 3 {
      
    }
    packet Pk7 id 14 group 3 {
      
    }
    packet Pk8 id 16 group 3 {
      M.i35.ch0
    }
    packet Pk9 group 0 {
      M.i35.ch0
    }
    packet Pk10 id 20 group 2 {
      
    }
    packet Pk11 id 22 group 1 {
      
    }
  } omit {
    i39.ch0
    K.i30.ch0
    M.i28.ch0
    M.i37.ch0
    K.i34.ch0
    i39.ch1
    M.i36.ch0
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      M.i37.ch0
    }
    packet Pk1 group 2 {
      i39.ch1
    }
    packet Pk2 group 0 {
      K.i30.ch0
    }
    packet Pk3 id 6 group 2 {
      M.i35.ch0
    }
    packet Pk4 group 1 {
      i39.ch0
    }
    packet Pk5 id 10 group 0 {
      
    }
    packet Pk6 id 12 group 3 {
      
    }
    packet Pk7 group 0 {
      
    }
    packet Pk8 id 16 group 0 {
      
    }
    packet Pk9 group 1 {
      
    }
    packet Pk10 group 0 {
      
    }
    packet Pk11 id 22 group 0 {
      M.i37.ch0
    }
    packet Pk12 group 3 {
      
    }
    packet Pk13 group 1 {
      
    }
    packet Pk14 group 0 {
      
    }
    packet Pk15 group 3 {
      
    }
    packet Pk16 id 32 group 0 {
      
    }
    packet Pk17 group 0 {
      
    }
    packet Pk18 group 0 {
      
    }
    packet Pk19 group 0 {
      
    }
    packet Pk20 id 40 group 1 {
      i39.ch1
    }
    packet Pk21 id 42 group 0 {
      
    }
    packet Pk22 id 44 group 1 {
      
    }
    packet Pk23 group 0 {
      i39.ch1
    }
    packet Pk24 id 48 group 1 {
      
    }
    packet Pk25 group 3 {
      
    }
    packet Pk26 group 3 {
      
    }
    packet Pk27 group 2 {
      
    }
    packet Pk28 group 3 {
      
    }
    packet Pk29 group 2 {
      
    }
    packet Pk30 group 2 {
      
    }
    packet Pk31 id 62 group 3 {
      
    }
    packet Pk32 id 64 group 2 {
      
    }
    packet Pk33 id 66 group 0 {
      
    }
  } omit {
    K.i34.ch0
    M.i28.ch0
    M.i36.ch0
    K.i34.ch1
  }
}
}
