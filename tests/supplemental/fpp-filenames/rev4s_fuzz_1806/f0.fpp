struct S7 { f1: M.E5, f0: I64, f4: string size 37, f2: [2] U16, f3: U32 }
module M {
constant BBc14 = K.E4.K7
}
module M {
port P20(a0: I16, a1: U16, a2: string size 18)
}
port P24(ref a0: S7, a1: U64)
module M {
instance i39: M.C31 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module M {
instance i42: M.C32 base id 0x80000 queue size 10 stack size 1024 priority 5
}
module M {
topology Top47 {
  import M.Top44
  instance M.i38
  import M.Top46
}
}
module M {
module N {
deployment topology Top48 {
  import M.Top46
  instance M.i41
  instance M.i42
  instance M.Aai37
  instance M.i35
  import M.Top44
  import M.Top47
  instance M.i39
  connections G0 {
    M.i39.po3 -> M.Aai37.pi0
    M.i39.po3 -> M.Aai37.pi17
    M.i41.po7 -> M.Aai37.pi20
    M.i42.po0[0] -> M.Aai37.pi20[1]
    M.i39.po3[2] -> M.Aai37.pi17
    M.i39.x1o1[0] -> M.Aai37.pi21[0]
    M.i42.po1 -> M.Aai37.pi23[1]
    M.i42.po0[1] -> M.Aai37.pi20
    M.i39.x1o3 -> M.i41.pi10[3]
  }
  connections G1 {
    M.i42.po1 -> M.i41.pi11
    M.Aai37.po28 -> M.Aai37.pi14
    M.i41.po6 -> M.Aai37.pi23
    M.i39.po4 -> M.i41.pi10[0]
    M.i39.x1o3 -> M.i41.pi10
    M.i41.po0 -> M.Aai37.pi17
    M.Aai37.po26 -> M.i41.pi10[5]
    M.Aai37.po15[0] -> M.i41.pi4
    M.i35.po0[0] -> M.Aai37.pi20[2]
    M.Aai37.po25 -> M.i41.pi11[0]
    M.i41.po2 -> M.i41.pi10[2]
    M.i39.x1o3 -> M.i41.pi10
    M.i42.po0 -> M.Aai37.pi20
    M.i41.po7[1] -> M.Aai37.pi20
    M.i39.po0 -> M.Aai37.pi0
    M.i39.x1o3 -> M.i41.pi10
    M.i41.po3[0] -> M.Aai37.x1i4[0]
    M.i39.x1o3[4] -> M.i41.pi10[3]
    M.i41.po3[1] -> M.Aai37.x1i0[4]
    M.Aai37.po3 -> M.i41.pi8
    M.Aai37.po10 -> M.i41.pi10[2]
    M.Aai37.po29[0] -> M.Aai37.pi16[0]
    M.i41.po3 -> M.i39.pi2
    M.i39.x1o2[0] -> M.i41.pi4
  }
  connections G2 {
    M.Aai37.x1o1 -> M.i39.x1i0[0]
    M.Aai37.po26 -> M.i41.pi10
    M.i35.po1 -> M.i41.pi8
    M.i39.x1o3 -> M.i41.pi10
  }
  connections G3 {
    M.i35.po1[1] -> M.i41.pi8[0]
  }
  connections G4 {
    M.i35.po0 -> M.Aai37.pi20
  }
  connections G5 {
    M.i39.po4 -> M.i41.pi10
    M.i39.po0 -> M.Aai37.pi0[0]
    M.i35.po0 -> M.Aai37.pi20
    M.Aai37.po8 -> M.Aai37.pi16[5]
    M.Aai37.po9 -> M.i41.pi4
    M.i41.po6[1] -> M.Aai37.pi23
    M.i41.po6 -> M.Aai37.pi23[2]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.Aai37.ch2
    }
    packet Pk1 id 2 group 1 {
      M.Aai36.ch0
    }
    packet Pk2 id 4 group 2 {
      
    }
    packet Pk3 id 6 group 2 {
      
    }
    packet Pk4 group 2 {
      
    }
    packet Pk5 group 1 {
      
    }
    packet Pk6 group 0 {
      
    }
    packet Pk7 group 3 {
      
    }
    packet Pk8 group 1 {
      
    }
  } omit {
    M.Aai37.ch3
    M.i42.ch4
    K.BBi40.ch0
    M.i41.ch1
    M.i35.ch1
    M.i35.ch4
    K.Aai43.ch2
    M.Aai37.ch1
    M.i39.ch1
    M.Aai36.ch3
    M.i42.ch3
    M.Aai37.ch4
    M.i42.ch0
    M.i35.ch3
    M.i38.ch1
    M.i39.ch2
    K.Aai43.ch0
    M.i39.ch0
    K.BBi40.ch1
    M.Aai36.ch1
    M.i41.ch0
    M.i35.ch2
    M.i35.ch0
    M.i42.ch1
    M.Aai36.ch4
    M.i38.ch0
    M.i42.ch2
    M.i38.ch2
    K.Aai43.ch1
    M.Aai37.ch0
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 3 {
      M.Aai37.ch0
      M.i38.ch1
      M.i35.ch1
      M.Aai36.ch4
      M.i39.ch1
      M.i42.ch4
      K.Aai43.ch1
      M.i35.ch2
      M.i35.ch3
      M.i39.ch0
    }
    packet Pk1 group 0 {
      M.i38.ch2
      M.Aai36.ch1
      M.i35.ch4
      M.i41.ch1
      M.Aai37.ch3
      K.Aai43.ch0
      M.Aai36.ch3
      M.i42.ch0
      M.i38.ch0
      M.i35.ch0
    }
    packet Pk2 id 4 group 0 {
      M.i42.ch2
      M.Aai36.ch2
      M.Aai37.ch1
      M.Aai36.ch0
      K.BBi40.ch1
      K.Aai43.ch2
      M.Aai37.ch4
      M.i42.ch3
      K.BBi40.ch0
      M.i41.ch0
    }
  } omit {
    M.i42.ch1
    M.i39.ch2
    M.Aai37.ch2
  }
  telemetry packets PS2 {
    packet Pk0 group 2 {
      M.Aai36.ch4
      M.i41.ch1
    }
    packet Pk1 id 2 group 3 {
      M.Aai36.ch1
      M.Aai36.ch2
    }
    packet Pk2 id 4 group 2 {
      M.i39.ch1
    }
    packet Pk3 id 6 group 2 {
      M.Aai37.ch3
      M.Aai37.ch3
    }
    packet Pk4 group 3 {
      M.Aai36.ch0
    }
  } omit {
    K.BBi40.ch0
    M.i35.ch0
    M.Aai37.ch4
    M.i35.ch4
    M.Aai37.ch0
    M.i35.ch2
    M.i38.ch1
    M.i39.ch0
    M.i35.ch1
    M.i41.ch0
    M.i42.ch2
    K.Aai43.ch1
    K.Aai43.ch0
    M.i38.ch0
    M.i39.ch2
    M.i42.ch0
    K.Aai43.ch2
    M.i42.ch3
    M.i42.ch1
    M.Aai36.ch3
    M.i38.ch2
    K.BBi40.ch1
    M.Aai37.ch2
    M.Aai37.ch1
    M.i35.ch3
    M.i42.ch4
  }
  telemetry packets PS3 {
    packet Pk0 group 0 {
      K.BBi40.ch1
      M.i35.ch3
      M.i35.ch2
      M.i41.ch0
    }
    packet Pk1 id 2 group 3 {
      M.Aai36.ch3
      M.i38.ch0
      M.i39.ch1
      M.Aai37.ch1
      M.i38.ch0
    }
    packet Pk2 group 2 {
      M.i39.ch0
      M.i42.ch4
      M.i42.ch0
      M.i35.ch4
    }
    packet Pk3 id 6 group 0 {
      K.BBi40.ch0
      K.Aai43.ch1
      K.Aai43.ch2
      M.Aai36.ch2
    }
    packet Pk4 id 8 group 3 {
      M.i42.ch1
      M.i35.ch0
      M.Aai37.ch3
    }
    packet Pk5 id 10 group 2 {
      M.Aai36.ch0
      M.i35.ch1
      M.i39.ch2
    }
    packet Pk6 id 12 group 3 {
      M.Aai36.ch4
      K.Aai43.ch0
      M.i42.ch2
    }
    packet Pk7 id 14 group 3 {
      M.Aai36.ch1
      M.Aai37.ch2
      M.Aai37.ch4
    }
    packet Pk8 id 16 group 3 {
      M.Aai37.ch0
      M.i41.ch1
      M.i38.ch2
    }
  } omit {
    M.i42.ch3
    M.i38.ch1
    K.BBi40.ch1
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 3 {
      K.BBi40.ch1
      M.i38.ch2
    }
    packet Pk1 id 2 group 1 {
      M.i35.ch0
      M.i42.ch3
    }
    packet Pk2 id 4 group 2 {
      M.Aai36.ch4
    }
    packet Pk3 id 6 group 1 {
      M.i42.ch0
    }
    packet Pk4 group 3 {
      M.Aai37.ch2
    }
  } omit {
    M.Aai37.ch3
    M.i35.ch3
    M.i35.ch1
    M.i39.ch0
    K.Aai43.ch1
    M.Aai36.ch3
    M.i38.ch1
    M.i42.ch2
    K.Aai43.ch2
    M.i39.ch2
    M.Aai37.ch1
    K.BBi40.ch0
    M.Aai37.ch0
    M.i39.ch1
    M.Aai36.ch1
    M.i35.ch2
    M.i42.ch4
    M.Aai36.ch2
    M.i38.ch0
    M.i42.ch1
    M.i35.ch4
    K.Aai43.ch0
    M.i41.ch0
    M.i41.ch1
    M.Aai36.ch0
    M.Aai37.ch4
  }
}
}
}
