module M {
struct BBS14 { f0: M.N.T13, f1: U32 }
}
module K {
deployment topology Top55 {
  instance M.i41
  instance M.i47
  instance K.i39
  instance i43
  instance M.N.i49
  import M.N.Top51
  instance M.i42
  instance i45
  instance M.i40
  instance M.N.i48
  instance M.N.i44
  instance M.i46
  instance M.i50
  connections G0 {
    M.i40.po1[0] -> M.i42.x0i1[0]
    K.i39.po3 -> M.N.i44.x0i3
    M.N.i48.po17 -> M.N.i44.x0i3
    M.i40.po2[0] -> M.N.i44.x0i2[1]
    M.N.i44.x0o4 -> M.i41.pi1
  }
  connections G1 {
    M.i41.po4[0] -> M.N.i44.x0i3[0]
    M.N.i49.po4[0] -> M.i42.x0i3
    i45.po17[0] -> M.i42.x0i3
    M.i42.x0o6[0] -> M.N.i44.x0i3
    M.i41.po2 -> M.i42.x0i1
  }
  connections G2 {
    M.i50.po0 -> M.N.i44.x0i0
    M.i41.po3[0] -> M.N.i44.x0i3[0]
    i45.po27 -> M.i42.x0i9
    K.i39.po4 -> M.N.i44.x0i3
    M.i40.po1[1] -> M.N.i48.pi13
  }
  connections G3 {
    M.N.i48.po19 -> i45.pi32[0]
    M.N.i48.po15[0] -> M.N.i48.pi6
    M.N.i44.po1 -> M.N.i44.x0i8[3]
    M.i42.x0o6[1] -> M.i42.x0i3
  }
  connections G4 {
    M.i42.po1[0] -> M.N.i44.pi0
    M.N.i49.po0 -> M.i40.pi3
    M.i47.po2 -> M.N.i44.x0i2
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.i40.ch0
      M.i50.ch0
      M.N.i48.ch2
      i45.ch0
      i45.ch3
      M.N.i48.ch4
      M.N.i48.ch1
    }
    packet Pk1 id 2 group 1 {
      i43.ch0
      M.i41.ch1
      M.i47.ch3
      M.i46.ch2
      M.i40.ch4
      M.N.i49.ch2
      M.i46.ch3
    }
    packet Pk2 id 4 group 0 {
      M.i46.ch1
      M.i40.ch1
      M.i41.ch3
      M.i40.ch2
      M.N.i49.ch0
      M.i40.ch3
    }
    packet Pk3 id 6 group 0 {
      i43.ch2
      M.i46.ch0
      K.i39.ch0
      M.i50.ch3
      M.i47.ch2
      M.i47.ch1
    }
    packet Pk4 group 0 {
      i45.ch4
      M.N.i48.ch0
      M.N.i49.ch1
      M.i46.ch4
      K.i39.ch2
      M.i47.ch4
    }
  } omit {
    M.N.i48.ch3
    i43.ch1
    M.i41.ch2
    i45.ch1
    M.N.i49.ch3
    K.i39.ch3
    K.i39.ch1
    M.i50.ch2
    M.i50.ch1
    i45.ch2
    M.i47.ch0
    M.N.i44.ch0
    M.i41.ch0
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      M.i40.ch3
    }
    packet Pk1 id 2 group 0 {
      i45.ch0
    }
    packet Pk2 group 1 {
      M.N.i48.ch4
    }
    packet Pk3 id 6 group 1 {
      M.N.i48.ch1
    }
    packet Pk4 id 8 group 1 {
      M.N.i48.ch3
    }
    packet Pk5 group 1 {
      i43.ch2
    }
    packet Pk6 id 12 group 1 {
      M.i50.ch3
    }
    packet Pk7 group 1 {
      M.N.i48.ch0
      M.N.i48.ch0
    }
    packet Pk8 group 0 {
      M.i40.ch1
    }
    packet Pk9 group 0 {
      M.N.i48.ch4
    }
    packet Pk10 id 20 group 2 {
      
    }
    packet Pk11 group 2 {
      
    }
    packet Pk12 id 24 group 3 {
      
    }
    packet Pk13 group 1 {
      M.i40.ch1
    }
    packet Pk14 id 28 group 0 {
      
    }
    packet Pk15 group 2 {
      i45.ch0
    }
    packet Pk16 id 32 group 0 {
      
    }
  } omit {
    M.i50.ch2
    M.i47.ch4
    i45.ch3
    K.i39.ch2
    i45.ch1
    M.i47.ch2
    K.i39.ch3
    K.i39.ch1
    M.i50.ch1
    M.i46.ch1
    M.i40.ch0
    i45.ch4
    M.i47.ch0
    M.i40.ch2
    M.N.i48.ch2
    M.i41.ch2
    K.i39.ch0
    i43.ch1
    M.N.i49.ch3
    M.N.i49.ch1
    M.N.i44.ch0
    M.i40.ch4
    M.i46.ch3
    M.i41.ch1
    M.N.i49.ch2
    i43.ch0
    M.i46.ch0
    M.i41.ch0
    i45.ch2
    M.i50.ch0
    M.i46.ch4
    M.N.i49.ch0
    M.i41.ch3
    M.i47.ch1
    M.i46.ch2
    M.i47.ch3
  }
  telemetry packets PS2 {
    packet Pk0 group 0 {
      M.i50.ch2
      M.i46.ch2
      M.i50.ch2
    }
    packet Pk1 id 2 group 3 {
      M.i40.ch0
    }
    packet Pk2 group 0 {
      M.i47.ch2
    }
    packet Pk3 group 2 {
      M.i40.ch3
    }
    packet Pk4 id 8 group 3 {
      M.i47.ch3
    }
    packet Pk5 id 10 group 3 {
      K.i39.ch0
    }
    packet Pk6 group 2 {
      M.i41.ch3
    }
    packet Pk7 group 0 {
      i45.ch4
    }
    packet Pk8 id 16 group 1 {
      M.i50.ch3
    }
  } omit {
    M.N.i48.ch0
    i45.ch0
    M.N.i44.ch0
    M.i47.ch0
    M.i50.ch0
    M.N.i48.ch1
    M.N.i48.ch4
    M.N.i48.ch2
    i45.ch3
    M.i40.ch1
    K.i39.ch1
    M.N.i49.ch1
    M.i46.ch4
    M.i47.ch4
    M.i46.ch0
    M.i41.ch0
    i43.ch2
    i45.ch2
    M.N.i49.ch2
    M.i47.ch1
    M.i40.ch2
    M.i46.ch1
    M.i41.ch1
    M.i40.ch4
    i45.ch1
    M.i50.ch1
    M.i41.ch2
    i43.ch1
    M.N.i49.ch3
    M.i46.ch3
    M.N.i49.ch0
    K.i39.ch3
    i43.ch0
    M.N.i48.ch3
    K.i39.ch2
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 0 {
      K.i39.ch1
      M.i46.ch0
      M.i50.ch2
      M.N.i48.ch3
      M.N.i48.ch0
      M.N.i44.ch0
    }
    packet Pk1 id 2 group 3 {
      M.i46.ch2
      M.N.i49.ch0
      K.i39.ch2
      M.i47.ch1
      i45.ch1
      i45.ch4
      M.i46.ch2
    }
    packet Pk2 id 4 group 2 {
      M.i41.ch2
      M.i50.ch3
      M.i41.ch3
      M.N.i48.ch1
      K.i39.ch0
    }
    packet Pk3 id 6 group 1 {
      i43.ch1
      M.i47.ch0
      M.i40.ch1
      M.i40.ch0
      M.i41.ch1
    }
    packet Pk4 id 8 group 2 {
      M.i47.ch2
      M.i47.ch4
      M.N.i49.ch2
      i43.ch0
      M.i40.ch2
    }
    packet Pk5 id 10 group 2 {
      M.N.i49.ch1
      i45.ch2
      i43.ch2
      M.i47.ch3
      M.i41.ch0
    }
  } omit {
    M.i50.ch1
    M.i40.ch3
    i45.ch3
    M.N.i49.ch3
    M.i40.ch4
    M.N.i48.ch2
    M.i46.ch3
    M.i46.ch4
    M.i50.ch0
    i45.ch0
    K.i39.ch3
    M.i46.ch1
    M.N.i48.ch4
  }
  telemetry packets PS4 {
    packet Pk0 group 2 {
      i45.ch1
    }
    packet Pk1 id 2 group 0 {
      M.N.i49.ch1
      M.N.i49.ch1
    }
    packet Pk2 id 4 group 3 {
      M.i50.ch2
    }
    packet Pk3 group 1 {
      M.N.i48.ch1
    }
    packet Pk4 id 8 group 1 {
      M.i41.ch3
    }
    packet Pk5 group 3 {
      
    }
    packet Pk6 group 2 {
      
    }
    packet Pk7 id 14 group 1 {
      
    }
    packet Pk8 id 16 group 2 {
      
    }
    packet Pk9 group 2 {
      
    }
    packet Pk10 id 20 group 3 {
      
    }
    packet Pk11 id 22 group 0 {
      
    }
    packet Pk12 id 24 group 3 {
      i45.ch1
    }
    packet Pk13 group 1 {
      M.N.i48.ch1
    }
    packet Pk14 group 2 {
      
    }
    packet Pk15 group 1 {
      
    }
    packet Pk16 group 0 {
      M.i50.ch2
    }
    packet Pk17 group 2 {
      
    }
    packet Pk18 group 2 {
      
    }
    packet Pk19 group 3 {
      
    }
    packet Pk20 id 40 group 1 {
      
    }
    packet Pk21 group 0 {
      
    }
    packet Pk22 id 44 group 1 {
      
    }
    packet Pk23 group 2 {
      
    }
    packet Pk24 group 3 {
      
    }
    packet Pk25 group 3 {
      
    }
    packet Pk26 group 3 {
      
    }
    packet Pk27 id 54 group 2 {
      
    }
    packet Pk28 id 56 group 3 {
      
    }
    packet Pk29 id 58 group 3 {
      
    }
    packet Pk30 group 1 {
      M.N.i48.ch1
    }
    packet Pk31 group 0 {
      
    }
    packet Pk32 id 64 group 0 {
      
    }
  } omit {
    M.i46.ch0
    M.i40.ch3
    i45.ch0
    M.i41.ch1
    M.i47.ch3
    M.i40.ch2
    M.N.i49.ch0
    M.N.i49.ch2
    M.N.i44.ch0
    M.i41.ch0
    M.i47.ch0
    i45.ch4
    M.i46.ch2
    M.i46.ch4
    K.i39.ch2
    K.i39.ch3
    K.i39.ch1
    M.i41.ch2
    i43.ch0
    i45.ch2
    i43.ch1
    M.i46.ch1
    M.i46.ch3
    M.N.i48.ch0
    K.i39.ch0
    M.i47.ch1
    M.i40.ch1
    M.N.i48.ch4
    M.i50.ch3
    M.N.i48.ch3
    M.i40.ch0
    M.i47.ch2
    M.N.i48.ch2
    i45.ch3
    M.i50.ch0
    M.i40.ch4
    M.N.i49.ch3
    M.i50.ch1
    M.i47.ch4
    i43.ch2
  }
}
}
module M {
constant Aac7 = 3
}
module M {
constant c18 = M.N.E15.K1
}
module M {
port P26(a0: M.N.E15)
}
module M {
module N {
dictionary enum E15: I32 { K0, K1, K2 }
}
}
module M {
port P28(a0: I8)
}
