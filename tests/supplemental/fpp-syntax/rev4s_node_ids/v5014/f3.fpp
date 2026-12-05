module M {
interface If18 {
  output port x3o0: [2] M.N.P11
  sync input port x3i1: [2] M.P13
  output port x3o2: [6] M.N.P14
  guarded input port x3i3: M.P13
  output port x3o4: M.P12
  sync input port x3i5: [2] M.N.P11
}
}
module K {
constant c10 = M.N.AaE6.K10
}
module M {
interface If19 {
  guarded input port x4i0: M.P13
  output port x4o1: M.P13
  import M.If16
}
}
module M {
port P13(a0: M.T7, a1: I64)
}
module M {
dictionary struct BBS2 { f23: I32, f27: U64, f13: U16, f1: A1, f30: U32, f33: U32, f0: U64, f26: I16, f10: I32, f16: F64, f5: F64, f25: U32, f21: U8, f32: A1, f7: [1] U64, f11: I16, f9: U8, f22: I32, f12: F32, f24: A1, f17: A1, f31: F64, f3: U64, f4: A1, f15: A1, f29: U64, f6: U64, f20: U8, f28: I8, f14: A1, f2: I64, f18: string size 12, f8: I64, f19: [1] A1 }
}
module M {
module N {
instance i27: M.C25 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
module M {
module N {
deployment topology Top35 {
  instance K.i30
  instance i29
  instance M.N.i27
  instance M.N.i31
  instance i28
  connections G0 {
    M.N.i27.x0o3[0] -> M.N.i27.pi5
    i28.x0o5 -> M.N.i27.pi1
    i29.po5 -> i29.x5i0
    i28.x0o3[0] -> i29.pi2
  }
  connections G1 {
    K.i30.po3[0] -> M.N.i27.pi2
    M.N.i31.x0o5[0] -> K.i30.pi5
    i29.po4 -> M.N.i31.pi3
    M.N.i27.x0o0 -> M.N.i27.pi0[0]
    M.N.i31.x0o0 -> i28.pi0
    M.N.i31.x0o0 -> i28.pi1
    M.N.i27.x0o2[0] -> K.i30.pi0
    i28.po4 -> M.N.i31.pi3[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      i29.ch11
      i29.ch2
      i29.ch0
    }
    packet Pk1 group 2 {
      K.i30.ch7
      i29.ch6
      K.i30.ch5
    }
    packet Pk2 id 4 group 1 {
      i29.ch8
      i29.ch7
      i29.ch5
    }
    packet Pk3 group 0 {
      K.i30.ch0
      K.i30.ch2
      i29.ch9
    }
    packet Pk4 group 1 {
      K.i30.ch1
      K.i30.ch8
      K.i30.ch4
    }
    packet Pk5 group 2 {
      K.i30.ch3
      i29.ch3
    }
  } omit {
    i29.ch4
    K.i30.ch6
    i29.ch10
    i29.ch1
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      i29.ch8
      i29.ch4
    }
    packet Pk1 id 2 group 3 {
      i29.ch0
    }
    packet Pk2 group 1 {
      i29.ch2
    }
    packet Pk3 id 6 group 0 {
      K.i30.ch5
    }
    packet Pk4 id 8 group 3 {
      i29.ch11
    }
    packet Pk5 id 10 group 2 {
      K.i30.ch1
    }
  } omit {
    K.i30.ch2
    i29.ch10
    i29.ch7
    i29.ch5
    K.i30.ch3
    K.i30.ch4
    K.i30.ch7
    i29.ch1
    i29.ch6
    K.i30.ch8
    K.i30.ch0
    K.i30.ch6
    i29.ch3
    i29.ch9
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 0 {
      i29.ch11
      K.i30.ch7
      K.i30.ch0
      i29.ch5
      i29.ch4
      K.i30.ch3
      i29.ch6
    }
    packet Pk1 id 2 group 1 {
      i29.ch1
      K.i30.ch5
      i29.ch3
      K.i30.ch2
      K.i30.ch6
      K.i30.ch8
    }
  } omit {
    i29.ch2
    i29.ch10
    K.i30.ch4
    i29.ch0
    K.i30.ch1
    i29.ch8
    i29.ch9
    i29.ch7
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 2 {
      i29.ch8
      i29.ch8
    }
    packet Pk1 id 2 group 3 {
      i29.ch9
    }
    packet Pk2 group 3 {
      i29.ch6
    }
    packet Pk3 id 6 group 2 {
      i29.ch2
    }
    packet Pk4 group 0 {
      i29.ch3
    }
    packet Pk5 group 2 {
      K.i30.ch8
    }
    packet Pk6 group 2 {
      i29.ch5
    }
    packet Pk7 group 1 {
      K.i30.ch6
    }
    packet Pk8 group 2 {
      K.i30.ch1
    }
    packet Pk9 group 0 {
      K.i30.ch6
    }
    packet Pk10 id 20 group 2 {
      
    }
    packet Pk11 group 0 {
      
    }
    packet Pk12 id 24 group 2 {
      i29.ch6
    }
    packet Pk13 id 26 group 1 {
      
    }
    packet Pk14 group 1 {
      
    }
    packet Pk15 group 0 {
      
    }
    packet Pk16 group 2 {
      
    }
  } omit {
    i29.ch7
    K.i30.ch5
    K.i30.ch0
    K.i30.ch2
    K.i30.ch7
    i29.ch0
    K.i30.ch3
    K.i30.ch4
    i29.ch11
    i29.ch1
    i29.ch4
    i29.ch10
  }
  telemetry packets PS4 {
    packet Pk0 group 1 {
      K.i30.ch5
      i29.ch4
      i29.ch9
      K.i30.ch3
    }
    packet Pk1 group 2 {
      K.i30.ch7
      K.i30.ch8
      i29.ch2
      i29.ch5
    }
    packet Pk2 group 1 {
      i29.ch7
      i29.ch0
      i29.ch1
    }
    packet Pk3 id 6 group 3 {
      K.i30.ch1
      i29.ch11
      K.i30.ch0
    }
    packet Pk4 id 8 group 2 {
      K.i30.ch2
      K.i30.ch6
      i29.ch8
    }
    packet Pk5 id 10 group 1 {
      i29.ch3
      K.i30.ch4
      i29.ch6
    }
  } omit {
    i29.ch10
  }
}
}
}
module M {
dictionary constant c5 = 3
}
module K {
topology Top32 {
  instance K.i30
  instance i28
  instance M.N.i27
  instance M.N.i31
  connections G0 {
    M.N.i27.x0o2[0] -> K.i30.pi0
    i28.x0o2[0] -> M.N.i27.pi3
    M.N.i27.x0o5 -> M.N.i27.pi0
    K.i30.po7[0] -> M.N.i27.pi5
    M.N.i27.po4 -> i28.pi0
    i28.po4 -> K.i30.pi0
  }
  connections G1 {
    K.i30.x5o4 -> i28.x0i1
    M.N.i27.po4 -> i28.pi3[0]
    M.N.i31.x0o2[0] -> i28.pi0[2]
    i28.x0o4 -> M.N.i31.pi0
    M.N.i27.x0o0 -> M.N.i31.pi1
  }
}
}
module M {
module N {
dictionary enum AaE6: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
}
