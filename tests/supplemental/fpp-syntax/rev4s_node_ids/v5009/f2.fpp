module M {
module N {
dictionary type T8 = M.S1
}
}
module M {
deployment topology Top27 {
  import M.Top26
  instance M.i21
  instance K.i22
  instance i19
  instance BBi23
  instance M.N.i20
  connections G0 {
    M.N.i20.po2 -> BBi23.pi0
    K.i22.po13[0] -> M.N.i20.pi3[0]
    M.i21.po16 -> BBi23.pi2
    BBi23.po1[0] -> M.i21.pi15
    M.N.i20.po13[0] -> K.i22.pi0[0]
    K.i22.po6[0] -> BBi23.pi17[0]
    K.i22.po13[1] -> K.i22.pi7[0]
    i19.po11 -> BBi23.pi2
    i19.po11[1] -> M.N.i20.pi1[0]
    i19.po11[2] -> BBi23.pi4[0]
    K.i22.po5 -> M.N.i20.pi14[0]
    M.N.i20.po9[0] -> BBi23.x1i2
    BBi23.x1o4 -> M.N.i20.pi0[0]
    i19.po1 -> i19.pi8[0]
    BBi23.po12[0] -> i19.pi18[1]
    K.i22.po2[0] -> K.i22.pi11
    BBi23.po13 -> BBi23.pi32
    M.i21.po13[0] -> M.N.i20.pi3[2]
    M.N.i20.po13[1] -> i19.pi32
    i19.x1o5 -> BBi23.pi9[0]
    K.i22.po16[0] -> i19.x1i1
    M.i21.po4 -> BBi23.pi10
    BBi23.x1o3[0] -> i19.pi8[0]
  }
  connections G1 {
    M.i21.po2[0] -> K.i22.pi0
    i19.po7[0] -> BBi23.pi10
    M.N.i20.po5 -> i19.pi10[0]
    i19.po27 -> K.i22.pi12[4]
    i19.po12 -> i19.pi23[0]
    M.i21.po13 -> BBi23.pi22[2]
  }
  connections G2 {
    BBi23.x1o5 -> M.i21.pi11[0]
    i19.po29 -> i19.pi4
    i19.po6 -> BBi23.pi9
    K.i22.po9 -> M.i21.pi0
    i19.po6 -> BBi23.pi25
    M.N.i20.po16[0] -> M.N.i20.pi15
    BBi23.po29[0] -> BBi23.pi8[0]
    K.i22.po6[1] -> K.i22.pi12
    M.N.i20.po6 -> BBi23.pi0
    i19.po30 -> i19.pi2
    i19.x1o3[0] -> M.N.i20.pi7
    i19.x1o5 -> M.i21.pi10
    M.N.i20.po4 -> M.N.i20.pi14[0]
    M.N.i20.po6 -> BBi23.pi4[0]
    BBi23.po11 -> BBi23.pi4
    M.i21.po6 -> BBi23.pi18[0]
    i19.po31 -> K.i22.pi10
    M.N.i20.po6[2] -> i19.pi32[0]
    i19.po29[1] -> BBi23.pi10[0]
  }
  connections G3 {
    M.i21.po5 -> M.N.i20.pi11[0]
  }
  connections G4 {
    i19.x1o4 -> M.i21.pi12[2]
    i19.po21[0] -> i19.pi9
    M.N.i20.po9[1] -> BBi23.pi18
    i19.po27 -> BBi23.x1i1
    K.i22.po6 -> M.i21.pi1
    BBi23.po6[0] -> i19.x1i2
    i19.po31 -> BBi23.pi32
    BBi23.po26 -> BBi23.pi3[1]
    M.i21.po6 -> i19.pi14[1]
    K.i22.po9 -> BBi23.pi24
    BBi23.po31 -> i19.pi16
    BBi23.x1o5 -> i19.pi16[1]
    BBi23.po27[0] -> BBi23.pi3
  }
  connections G5 {
    BBi23.po11 -> i19.pi20[1]
    i19.po7 -> K.i22.pi7
  }
}
}
deployment topology Top29 {
  instance i19
  instance BBi23
  instance K.i22
  instance M.N.i20
  instance M.i21
  connections G0 {
    i19.po7 -> K.i22.pi10
    K.i22.po6[0] -> i19.pi23[0]
    K.i22.po2 -> BBi23.pi32[0]
    M.N.i20.po5 -> i19.pi3
    K.i22.po9[0] -> M.i21.pi12
    M.N.i20.po6[0] -> BBi23.pi20[0]
    i19.po11 -> i19.pi16[2]
    i19.x1o4 -> i19.pi20[0]
    i19.po11 -> BBi23.pi16
    K.i22.po4[0] -> BBi23.pi3
    i19.po30[0] -> K.i22.pi8
    M.N.i20.po13[0] -> M.N.i20.pi14[1]
    K.i22.po5[0] -> i19.pi9
    BBi23.po12[0] -> i19.pi20
    BBi23.po6[0] -> BBi23.pi8
    M.i21.po16 -> BBi23.pi17
    i19.po7 -> K.i22.pi0[2]
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      i19.ch11
      BBi23.ch29
      i19.ch3
      K.i22.ch1
    }
    packet Pk1 group 1 {
      BBi23.ch9
      BBi23.ch23
      BBi23.ch24
      i19.ch7
    }
    packet Pk2 group 1 {
      BBi23.ch25
      i19.ch0
      BBi23.ch3
      BBi23.ch0
    }
    packet Pk3 group 3 {
      M.i21.ch0
      M.i21.ch7
      i19.ch16
      M.i21.ch2
    }
    packet Pk4 group 3 {
      M.i21.ch3
      M.i21.ch5
      i19.ch29
      M.N.i20.ch7
    }
    packet Pk5 group 1 {
      BBi23.ch18
      K.i22.ch0
      M.N.i20.ch4
      BBi23.ch6
    }
    packet Pk6 group 1 {
      M.N.i20.ch2
      i19.ch20
      K.i22.ch3
      i19.ch4
    }
    packet Pk7 id 14 group 2 {
      i19.ch28
      M.i21.ch8
      M.i21.ch4
      i19.ch32
    }
    packet Pk8 group 1 {
      K.i22.ch2
      M.N.i20.ch0
      M.N.i20.ch5
      BBi23.ch16
    }
    packet Pk9 group 0 {
      M.i21.ch6
      i19.ch9
      K.i22.ch7
      BBi23.ch31
    }
    packet Pk10 group 1 {
      BBi23.ch7
      BBi23.ch2
      BBi23.ch11
      i19.ch2
    }
    packet Pk11 id 22 group 2 {
      i19.ch27
      M.N.i20.ch8
      K.i22.ch5
      i19.ch8
    }
    packet Pk12 id 24 group 2 {
      BBi23.ch26
      i19.ch22
      BBi23.ch1
      i19.ch21
    }
    packet Pk13 id 26 group 3 {
      i19.ch6
      M.i21.ch1
      i19.ch1
      i19.ch14
    }
    packet Pk14 group 1 {
      i19.ch10
      BBi23.ch14
      K.i22.ch6
      BBi23.ch17
    }
    packet Pk15 id 30 group 1 {
      i19.ch31
      BBi23.ch12
      BBi23.ch5
      BBi23.ch10
    }
    packet Pk16 id 32 group 0 {
      i19.ch15
      i19.ch18
      i19.ch5
    }
  } omit {
    BBi23.ch27
    K.i22.ch8
    BBi23.ch13
    i19.ch25
    i19.ch24
    BBi23.ch20
    i19.ch12
    BBi23.ch32
    K.i22.ch4
    M.N.i20.ch6
    i19.ch30
    BBi23.ch8
    BBi23.ch30
    i19.ch19
    BBi23.ch4
    M.N.i20.ch3
    BBi23.ch19
    i19.ch13
    i19.ch17
    BBi23.ch21
    BBi23.ch28
    i19.ch23
    BBi23.ch15
    i19.ch26
    M.N.i20.ch1
    BBi23.ch22
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      K.i22.ch0
    }
    packet Pk1 id 2 group 0 {
      i19.ch6
    }
    packet Pk2 group 3 {
      i19.ch23
    }
    packet Pk3 group 0 {
      BBi23.ch11
    }
    packet Pk4 id 8 group 3 {
      BBi23.ch0
    }
    packet Pk5 group 0 {
      i19.ch29
      i19.ch29
    }
    packet Pk6 id 12 group 1 {
      M.N.i20.ch0
    }
    packet Pk7 group 1 {
      BBi23.ch6
    }
    packet Pk8 group 2 {
      BBi23.ch1
    }
    packet Pk9 id 18 group 2 {
      BBi23.ch26
    }
    packet Pk10 id 20 group 0 {
      
    }
    packet Pk11 group 0 {
      
    }
    packet Pk12 id 24 group 3 {
      
    }
    packet Pk13 group 3 {
      
    }
    packet Pk14 group 3 {
      
    }
    packet Pk15 id 30 group 1 {
      
    }
    packet Pk16 group 2 {
      i19.ch29
    }
    packet Pk17 group 1 {
      
    }
    packet Pk18 id 36 group 2 {
      
    }
    packet Pk19 group 2 {
      
    }
    packet Pk20 id 40 group 1 {
      
    }
    packet Pk21 id 42 group 3 {
      
    }
    packet Pk22 id 44 group 1 {
      
    }
    packet Pk23 group 1 {
      
    }
    packet Pk24 group 3 {
      BBi23.ch26
    }
    packet Pk25 group 2 {
      
    }
    packet Pk26 group 0 {
      
    }
    packet Pk27 group 1 {
      
    }
    packet Pk28 id 56 group 0 {
      K.i22.ch0
    }
    packet Pk29 id 58 group 3 {
      
    }
    packet Pk30 group 2 {
      
    }
    packet Pk31 id 62 group 2 {
      
    }
    packet Pk32 group 1 {
      
    }
  } omit {
    BBi23.ch29
    i19.ch14
    K.i22.ch4
    i19.ch22
    BBi23.ch9
    i19.ch30
    BBi23.ch10
    BBi23.ch12
    BBi23.ch4
    M.N.i20.ch7
    K.i22.ch7
    BBi23.ch5
    BBi23.ch17
    i19.ch0
    BBi23.ch15
    i19.ch20
    i19.ch28
    M.i21.ch3
    i19.ch4
    i19.ch21
    M.N.i20.ch8
    M.i21.ch7
    i19.ch12
    BBi23.ch20
    M.N.i20.ch6
    M.i21.ch4
    i19.ch27
    K.i22.ch1
    M.i21.ch5
    i19.ch1
    K.i22.ch2
    i19.ch5
    BBi23.ch30
    M.i21.ch1
    M.i21.ch0
    M.N.i20.ch2
    i19.ch16
    i19.ch15
    BBi23.ch8
    BBi23.ch16
    i19.ch24
    M.N.i20.ch4
    M.N.i20.ch3
    M.i21.ch6
    BBi23.ch14
    BBi23.ch18
    BBi23.ch25
    BBi23.ch23
    i19.ch25
    i19.ch13
    i19.ch17
    i19.ch19
    BBi23.ch31
    BBi23.ch24
    i19.ch2
    BBi23.ch2
    i19.ch26
    BBi23.ch3
    BBi23.ch32
    M.N.i20.ch5
    BBi23.ch28
    BBi23.ch7
    i19.ch10
    M.i21.ch2
    BBi23.ch22
    BBi23.ch13
    M.N.i20.ch1
    BBi23.ch19
    M.i21.ch8
    i19.ch3
    K.i22.ch5
    BBi23.ch21
    i19.ch31
    K.i22.ch3
    i19.ch18
    K.i22.ch8
    i19.ch8
    i19.ch7
    K.i22.ch6
    i19.ch9
    i19.ch32
    i19.ch11
    BBi23.ch27
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 3 {
      BBi23.ch14
    }
    packet Pk1 id 2 group 0 {
      BBi23.ch24
    }
    packet Pk2 group 1 {
      i19.ch27
    }
    packet Pk3 id 6 group 2 {
      i19.ch25
    }
    packet Pk4 id 8 group 3 {
      M.i21.ch7
    }
    packet Pk5 group 3 {
      i19.ch13
    }
    packet Pk6 group 0 {
      M.N.i20.ch8
    }
    packet Pk7 group 3 {
      BBi23.ch17
    }
    packet Pk8 group 0 {
      M.i21.ch8
    }
    packet Pk9 id 18 group 0 {
      BBi23.ch30
    }
    packet Pk10 id 20 group 1 {
      i19.ch29
    }
    packet Pk11 id 22 group 3 {
      i19.ch20
    }
    packet Pk12 group 0 {
      K.i22.ch4
    }
    packet Pk13 id 26 group 1 {
      i19.ch14
    }
    packet Pk14 group 3 {
      K.i22.ch2
    }
    packet Pk15 group 2 {
      BBi23.ch27
    }
    packet Pk16 id 32 group 2 {
      i19.ch10
    }
    packet Pk17 id 34 group 0 {
      BBi23.ch20
    }
    packet Pk18 id 36 group 0 {
      BBi23.ch10
      BBi23.ch10
    }
    packet Pk19 group 0 {
      i19.ch30
    }
    packet Pk20 id 40 group 0 {
      i19.ch16
    }
    packet Pk21 id 42 group 2 {
      BBi23.ch12
    }
    packet Pk22 group 3 {
      i19.ch9
    }
    packet Pk23 group 1 {
      BBi23.ch13
      BBi23.ch13
    }
    packet Pk24 group 2 {
      K.i22.ch3
    }
    packet Pk25 id 50 group 1 {
      i19.ch11
    }
    packet Pk26 id 52 group 0 {
      BBi23.ch4
    }
    packet Pk27 group 2 {
      M.i21.ch4
    }
    packet Pk28 id 56 group 0 {
      
    }
    packet Pk29 group 1 {
      
    }
    packet Pk30 id 60 group 0 {
      
    }
    packet Pk31 id 62 group 0 {
      
    }
    packet Pk32 group 1 {
      
    }
  } omit {
    BBi23.ch21
    BBi23.ch16
    M.N.i20.ch4
    K.i22.ch5
    BBi23.ch7
    K.i22.ch8
    M.N.i20.ch0
    i19.ch0
    i19.ch32
    BBi23.ch8
    i19.ch4
    i19.ch3
    i19.ch19
    BBi23.ch0
    BBi23.ch1
    BBi23.ch3
    i19.ch15
    M.i21.ch5
    BBi23.ch32
    BBi23.ch23
    BBi23.ch2
    M.i21.ch0
    i19.ch26
    i19.ch12
    i19.ch18
    i19.ch17
    M.N.i20.ch5
    BBi23.ch29
    BBi23.ch26
    M.i21.ch1
    i19.ch2
    BBi23.ch19
    i19.ch8
    i19.ch22
    BBi23.ch5
    BBi23.ch31
    BBi23.ch28
    M.N.i20.ch6
    K.i22.ch0
    BBi23.ch22
    BBi23.ch6
    M.N.i20.ch1
    i19.ch5
    K.i22.ch1
    i19.ch31
    M.N.i20.ch3
    M.i21.ch2
    i19.ch6
    BBi23.ch25
    i19.ch21
    M.N.i20.ch2
    K.i22.ch7
    i19.ch7
    BBi23.ch9
    i19.ch28
    BBi23.ch11
    M.N.i20.ch7
    M.i21.ch6
    BBi23.ch15
    BBi23.ch18
    i19.ch1
    i19.ch24
    M.i21.ch3
    K.i22.ch6
    i19.ch23
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 2 {
      i19.ch12
      BBi23.ch29
      i19.ch14
      i19.ch12
    }
    packet Pk1 group 3 {
      i19.ch9
      M.i21.ch1
      i19.ch19
    }
    packet Pk2 id 4 group 1 {
      i19.ch5
      BBi23.ch21
      i19.ch27
    }
    packet Pk3 id 6 group 1 {
      i19.ch32
      BBi23.ch16
      BBi23.ch0
    }
    packet Pk4 id 8 group 3 {
      i19.ch26
      BBi23.ch26
      M.N.i20.ch0
    }
    packet Pk5 group 0 {
      M.i21.ch5
      i19.ch30
      M.i21.ch8
    }
    packet Pk6 group 0 {
      BBi23.ch13
      i19.ch20
      M.N.i20.ch5
      M.N.i20.ch5
    }
    packet Pk7 group 3 {
      M.N.i20.ch7
      M.i21.ch4
      i19.ch10
    }
    packet Pk8 group 2 {
      K.i22.ch2
      M.i21.ch2
      M.N.i20.ch6
      M.N.i20.ch6
    }
    packet Pk9 group 0 {
      M.i21.ch3
      K.i22.ch3
      i19.ch13
    }
    packet Pk10 id 20 group 0 {
      BBi23.ch30
      i19.ch24
      BBi23.ch9
    }
    packet Pk11 id 22 group 2 {
      BBi23.ch20
      M.N.i20.ch1
      M.i21.ch6
    }
    packet Pk12 group 1 {
      M.N.i20.ch8
      i19.ch29
      i19.ch22
    }
    packet Pk13 group 3 {
      BBi23.ch32
      K.i22.ch4
      K.i22.ch8
    }
    packet Pk14 group 1 {
      BBi23.ch23
      M.N.i20.ch4
      i19.ch21
      i19.ch21
    }
    packet Pk15 group 2 {
      i19.ch7
      BBi23.ch10
      BBi23.ch14
    }
    packet Pk16 group 1 {
      i19.ch25
      i19.ch6
      M.N.i20.ch2
    }
    packet Pk17 id 34 group 3 {
      BBi23.ch25
      i19.ch4
      BBi23.ch12
    }
    packet Pk18 id 36 group 0 {
      i19.ch1
      i19.ch2
    }
    packet Pk19 group 0 {
      BBi23.ch2
      K.i22.ch6
    }
    packet Pk20 group 3 {
      BBi23.ch4
      K.i22.ch5
      K.i22.ch5
    }
    packet Pk21 id 42 group 0 {
      i19.ch15
      BBi23.ch17
    }
    packet Pk22 group 0 {
      i19.ch28
      i19.ch18
    }
    packet Pk23 id 46 group 1 {
      BBi23.ch11
      i19.ch8
    }
    packet Pk24 id 48 group 3 {
      BBi23.ch24
      BBi23.ch1
    }
    packet Pk25 group 0 {
      BBi23.ch15
      K.i22.ch0
    }
    packet Pk26 group 0 {
      BBi23.ch6
      BBi23.ch22
    }
    packet Pk27 group 3 {
      BBi23.ch18
      i19.ch23
    }
    packet Pk28 group 3 {
      K.i22.ch1
      i19.ch3
      K.i22.ch1
    }
    packet Pk29 group 1 {
      BBi23.ch7
      BBi23.ch8
      BBi23.ch8
    }
    packet Pk30 id 60 group 2 {
      BBi23.ch28
      i19.ch16
    }
    packet Pk31 id 62 group 1 {
      BBi23.ch3
      i19.ch11
    }
    packet Pk32 id 64 group 0 {
      M.i21.ch7
      M.i21.ch0
    }
  } omit {
    BBi23.ch27
    M.N.i20.ch3
    BBi23.ch31
    i19.ch17
    K.i22.ch7
    BBi23.ch5
    i19.ch0
    BBi23.ch19
    i19.ch31
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 1 {
      BBi23.ch12
      BBi23.ch27
      i19.ch16
      BBi23.ch10
    }
    packet Pk1 group 0 {
      K.i22.ch5
      BBi23.ch24
      BBi23.ch11
      BBi23.ch25
    }
    packet Pk2 id 4 group 0 {
      BBi23.ch4
      i19.ch14
      M.i21.ch4
      i19.ch29
    }
    packet Pk3 id 6 group 3 {
      BBi23.ch8
      i19.ch17
      BBi23.ch15
      K.i22.ch3
    }
    packet Pk4 id 8 group 2 {
      BBi23.ch3
      BBi23.ch17
      M.i21.ch2
      i19.ch7
    }
    packet Pk5 id 10 group 2 {
      i19.ch19
      BBi23.ch20
      M.N.i20.ch6
      i19.ch21
    }
    packet Pk6 group 1 {
      M.N.i20.ch4
      BBi23.ch16
      i19.ch24
    }
    packet Pk7 group 0 {
      M.N.i20.ch2
      i19.ch10
      M.N.i20.ch7
    }
    packet Pk8 group 3 {
      BBi23.ch5
      i19.ch31
      BBi23.ch6
    }
    packet Pk9 group 1 {
      i19.ch3
      i19.ch30
      M.i21.ch0
    }
    packet Pk10 id 20 group 0 {
      i19.ch27
      i19.ch20
      M.i21.ch8
      i19.ch20
    }
    packet Pk11 id 22 group 3 {
      BBi23.ch7
      BBi23.ch14
      K.i22.ch7
    }
    packet Pk12 group 2 {
      M.i21.ch7
      BBi23.ch0
      K.i22.ch8
    }
    packet Pk13 id 26 group 1 {
      i19.ch13
      BBi23.ch22
      K.i22.ch2
      i19.ch13
    }
    packet Pk14 id 28 group 2 {
      i19.ch22
      M.N.i20.ch0
      i19.ch8
    }
    packet Pk15 id 30 group 0 {
      i19.ch2
      M.i21.ch1
      BBi23.ch21
    }
    packet Pk16 group 2 {
      M.N.i20.ch5
      i19.ch9
      i19.ch32
    }
  } omit {
    BBi23.ch13
    i19.ch28
    i19.ch18
    M.N.i20.ch1
    i19.ch1
    BBi23.ch2
    M.N.i20.ch3
    i19.ch6
    M.i21.ch5
    BBi23.ch9
    K.i22.ch0
    BBi23.ch19
    BBi23.ch28
    BBi23.ch26
    K.i22.ch1
    M.i21.ch6
    BBi23.ch30
    BBi23.ch18
    M.N.i20.ch8
    BBi23.ch23
    i19.ch23
    BBi23.ch31
    i19.ch4
    BBi23.ch29
    i19.ch15
    M.i21.ch3
    BBi23.ch1
    i19.ch5
    i19.ch26
    i19.ch0
    i19.ch12
    i19.ch11
    i19.ch25
    K.i22.ch4
    K.i22.ch6
    BBi23.ch32
  }
}
module M {
interface If15 {
  output port x0o0: P14
  output port x0o1: P14
  output port x0o2: [1] P14
  output port x0o3: P14
  output port x0o4: [6] P14
  output port x0o5: [1] P14
  guarded input port x0i6: [6] P14
  guarded input port x0i7: [2] P14
  output port x0o8: [3] P14
  output port x0o9: [2] P14
  sync input port x0i10: [3] P14
  guarded input port x0i11: [6] P14
  guarded input port x0i12: [3] P14
  output port x0o13: [3] P14
  sync input port x0i14: [1] P14
  guarded input port x0i15: [6] P14
  guarded input port x0i16: [2] P14
  output port x0o17: [2] P14
  guarded input port x0i18: P14
  output port x0o19: [2] P14
  output port x0o20: [3] P14
  guarded input port x0i21: [3] P14
  output port x0o22: [3] P14
  output port x0o23: [1] P14
  sync input port x0i24: [6] P14
  output port x0o25: [3] P14
  output port x0o26: P14
  output port x0o27: P14
  output port x0o28: P14
  guarded input port x0i29: P14
  guarded input port x0i30: [3] P14
  output port x0o31: [1] P14
  guarded input port x0i32: [6] P14
  output port x0o33: [2] P14
}
}
module K {
constant c12 = { m0 = [1,2] }
}
module M {
deployment topology Top24 {
  instance i19
  instance BBi23
  instance K.i22
  instance M.i21
  instance M.N.i20
  connections G0 {

  }
  connections G1 {
    M.i21.po5[0] -> M.N.i20.pi14[1]
    BBi23.po30[0] -> i19.pi23
    M.i21.po9[0] -> K.i22.pi15
    M.N.i20.po9 -> BBi23.pi32
    M.i21.po4 -> K.i22.pi10[1]
    BBi23.x1o4[0] -> BBi23.pi19[0]
    K.i22.po2[0] -> i19.pi14
    BBi23.po15 -> BBi23.pi23
    K.i22.po13 -> BBi23.x1i2
  }
  connections G2 {
    i19.po11 -> M.N.i20.pi3[0]
    i19.po1 -> BBi23.pi25[3]
    BBi23.po5[0] -> i19.x1i1[0]
  }
  connections G3 {

  }
  connections G4 {
    i19.po6[0] -> M.N.i20.pi10[1]
    i19.po21 -> BBi23.x1i2
    K.i22.po13[1] -> M.N.i20.pi8
    M.N.i20.po4 -> BBi23.pi22
    BBi23.po26 -> M.i21.pi14[1]
    M.N.i20.po6[0] -> K.i22.pi15
    M.N.i20.po13[0] -> i19.pi16
    M.i21.po6[0] -> M.i21.pi10
    M.i21.po13 -> K.i22.pi3[0]
    M.N.i20.po5[0] -> M.N.i20.pi15
    M.i21.po2 -> i19.pi20[0]
    i19.x1o4 -> M.N.i20.pi14
  }
}
}
module K {
instance i22: M.C17 base id 0x40000
}
module M {
instance i21: M.C17 base id 0x30000
}
module M {
dictionary array BBA2 = [6] M.S1
}
module M {
deployment topology Top28 {
  instance BBi23
  instance i19
  instance M.i21
  instance K.i22
  instance M.N.i20
  import M.Top26
  connections G0 {
    M.i21.po4 -> BBi23.pi3
    i19.po11 -> i19.pi25
    M.N.i20.po9[0] -> i19.pi23
    K.i22.po13 -> i19.x1i2
    BBi23.po11 -> K.i22.pi10[1]
    M.i21.po6 -> M.i21.pi8[0]
    BBi23.x1o3 -> K.i22.pi14[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      BBi23.ch25
      M.N.i20.ch3
      M.N.i20.ch7
    }
    packet Pk1 group 0 {
      i19.ch2
      M.N.i20.ch1
      i19.ch15
    }
    packet Pk2 group 1 {
      BBi23.ch11
      i19.ch8
    }
  } omit {
    BBi23.ch12
    K.i22.ch4
    BBi23.ch14
    i19.ch17
    BBi23.ch27
    BBi23.ch7
    K.i22.ch8
    i19.ch16
    BBi23.ch17
    i19.ch14
    M.N.i20.ch4
    M.i21.ch5
    BBi23.ch3
    M.N.i20.ch5
    i19.ch26
    i19.ch23
    M.i21.ch6
    i19.ch28
    i19.ch31
    i19.ch25
    M.N.i20.ch0
    K.i22.ch5
    M.i21.ch4
    i19.ch27
    BBi23.ch6
    K.i22.ch0
    BBi23.ch8
    K.i22.ch7
    M.i21.ch0
    M.i21.ch1
    BBi23.ch10
    BBi23.ch1
    i19.ch29
    BBi23.ch13
    BBi23.ch29
    BBi23.ch26
    BBi23.ch28
    M.i21.ch8
    K.i22.ch2
    i19.ch6
    BBi23.ch4
    BBi23.ch32
    K.i22.ch1
    i19.ch32
    BBi23.ch21
    i19.ch12
    i19.ch22
    M.N.i20.ch8
    i19.ch11
    BBi23.ch0
    BBi23.ch24
    M.N.i20.ch2
    i19.ch30
    i19.ch1
    i19.ch18
    BBi23.ch23
    i19.ch19
    i19.ch0
    i19.ch13
    i19.ch5
    BBi23.ch18
    i19.ch4
    BBi23.ch22
    M.i21.ch7
    BBi23.ch15
    M.i21.ch2
    BBi23.ch2
    i19.ch20
    BBi23.ch20
    BBi23.ch9
    BBi23.ch19
    BBi23.ch30
    BBi23.ch31
    i19.ch9
    K.i22.ch6
    BBi23.ch16
    K.i22.ch3
    i19.ch7
    M.i21.ch3
    BBi23.ch5
    i19.ch24
    M.N.i20.ch6
    i19.ch10
    i19.ch21
    i19.ch3
  }
}
}
