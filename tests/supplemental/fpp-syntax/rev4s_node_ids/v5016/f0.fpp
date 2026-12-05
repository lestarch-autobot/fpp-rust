module M {
struct S1 { f9: F32, f7: U32, f3: U32, f2: I32, f11: U64, f10: [1] U64, f4: [2] I64, f5: I64, f8: I16, f1: string size 5, f0: U8, f6: [3] I8 }
}
module M {
struct S13 { f30: [3] U32, f14: I8, f18: F64, f29: I8, f21: [1] I8, f27: M.N.A3, f10: M.E7, f3: I16, f25: U64, f1: M.T6, f15: F64, f17: U8, f4: U32, f16: [1] F64, f26: M.N.A9, f28: [2] I32, f2: [2] I32, f32: I16, f19: [1] M.N.A3, f23: [3] M.N.A3, f20: [2] M.S2, f8: I16, f24: I8, f11: F32, f22: F64, f0: I32, f9: U8, f13: U8, f12: U16, f33: F32, f6: M.T6, f31: [2] U16, f7: M.E7, f5: I8 }
}
module K {
deployment topology BBTop44 {
  instance i41
  instance M.i38
  instance M.i37
  import M.N.Top43
  instance K.i39
  instance K.BBi42
  instance M.N.BBi40
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    K.BBi42.po4 -> K.BBi42.x0i1
    K.BBi42.x0o17[0] -> K.i39.pi19
    M.i38.po27 -> K.BBi42.x0i32
    M.i37.po19[0] -> K.BBi42.x0i15
    K.i39.po17[0] -> K.BBi42.x0i11
    K.i39.po21 -> M.N.BBi40.x0i11
    K.BBi42.po9 -> K.BBi42.x0i18
    K.BBi42.x1o1 -> M.N.BBi40.x0i14
    K.i39.x1o3[0] -> K.BBi42.x0i15
    i41.x0o17 -> M.i37.x0i32
    K.i39.po27 -> M.N.BBi40.x0i22
    K.BBi42.x0o19[0] -> M.N.BBi40.x0i14
    M.i38.po23[0] -> i41.x0i32
    K.BBi42.po21[0] -> M.i37.pi2[0]
    M.i38.po4 -> K.BBi42.x0i5
    i41.x0o3[0] -> K.i39.pi5
    M.i38.po27 -> K.BBi42.pi2
    K.i39.po30[0] -> M.i37.x0i10
    K.BBi42.x0o25[0] -> M.N.BBi40.x0i1
    M.i37.po7 -> K.i39.x1i0
    K.i39.po27[1] -> M.i37.x0i10
    M.i38.po1 -> K.BBi42.pi11[0]
    M.i37.po18[0] -> i41.pi5[0]
    i41.x0o12[0] -> K.BBi42.x0i0
    K.i39.po10[0] -> K.BBi42.pi17[0]
    i41.x0o17 -> M.i37.pi11[0]
    K.BBi42.po7[0] -> K.BBi42.x0i9
    M.i38.po11 -> K.BBi42.x0i9
    M.i37.x0o27 -> M.i38.pi18[1]
    M.N.BBi40.po4 -> M.i37.pi17
    i41.x0o26[0] -> i41.x0i10
    i41.x0o7 -> K.BBi42.x0i5[2]
    M.N.BBi40.x0o17[0] -> M.i37.pi2[1]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      K.BBi42.ch13
      K.i39.ch6
      K.BBi42.ch8
      K.BBi42.ch21
      K.BBi42.ch18
      i41.ch13
      K.BBi42.ch11
      M.N.BBi40.ch20
      M.i37.ch0
      i41.ch14
      K.BBi42.ch0
      i41.ch10
      M.i37.ch31
      M.i37.ch1
      K.BBi42.ch31
      M.N.BBi40.ch6
      i41.ch31
      i41.ch0
      M.i37.ch21
      K.i39.ch3
      M.i37.ch33
      M.i37.ch15
      K.BBi42.ch14
      i41.ch17
      K.BBi42.ch16
      K.BBi42.ch23
      i41.ch21
      M.N.BBi40.ch7
    }
    packet Pk1 id 2 group 3 {
      M.N.BBi40.ch29
      i41.ch28
      M.i37.ch7
      M.N.BBi40.ch18
      M.N.BBi40.ch14
      M.N.BBi40.ch5
      K.i39.ch1
      M.N.BBi40.ch10
      i41.ch24
      i41.ch15
      M.N.BBi40.ch30
      M.i37.ch14
      M.i37.ch10
      K.BBi42.ch26
      i41.ch26
      K.BBi42.ch27
      M.i37.ch13
      K.BBi42.ch6
      K.BBi42.ch20
      M.i37.ch11
      i41.ch11
      K.BBi42.ch32
      i41.ch32
      i41.ch22
      M.i37.ch28
      i41.ch3
      M.i37.ch24
      K.BBi42.ch3
    }
    packet Pk2 id 4 group 0 {
      M.i37.ch22
      i41.ch9
      K.BBi42.ch22
      M.N.BBi40.ch31
      K.BBi42.ch17
      K.i39.ch2
      M.i37.ch12
      K.BBi42.ch24
      M.N.BBi40.ch0
      M.i37.ch23
      i41.ch29
      K.BBi42.ch9
      i41.ch6
      M.i37.ch6
      M.N.BBi40.ch15
      i41.ch4
      K.BBi42.ch1
      M.N.BBi40.ch12
      M.N.BBi40.ch4
      K.i39.ch4
      i41.ch16
      K.BBi42.ch15
      i41.ch5
      i41.ch1
      M.i37.ch9
      M.N.BBi40.ch22
      M.N.BBi40.ch11
      M.i37.ch3
    }
    packet Pk3 group 3 {
      M.N.BBi40.ch9
      M.i37.ch8
      M.i37.ch2
      i41.ch23
      M.i37.ch4
      M.i37.ch16
      i41.ch27
      i41.ch12
      i41.ch30
      i41.ch8
      K.BBi42.ch4
      i41.ch20
      K.BBi42.ch28
      K.BBi42.ch19
      i41.ch18
      M.i37.ch20
      M.i37.ch29
      K.BBi42.ch5
      i41.ch19
      i41.ch33
      K.BBi42.ch2
      M.i37.ch26
      i41.ch2
      M.N.BBi40.ch23
      M.N.BBi40.ch19
      M.N.BBi40.ch1
      M.N.BBi40.ch2
    }
    packet Pk4 group 1 {
      M.N.BBi40.ch17
      M.N.BBi40.ch3
      M.N.BBi40.ch13
      K.BBi42.ch30
      i41.ch7
      K.BBi42.ch29
      M.i37.ch19
      K.BBi42.ch25
      M.N.BBi40.ch24
      M.i37.ch27
      M.i37.ch32
      K.BBi42.ch12
      M.i37.ch25
      M.N.BBi40.ch25
      M.i37.ch5
      M.N.BBi40.ch27
      M.N.BBi40.ch26
      M.i37.ch18
      M.N.BBi40.ch33
      M.i37.ch30
      M.i37.ch17
      M.N.BBi40.ch21
      K.BBi42.ch7
      K.BBi42.ch33
      M.N.BBi40.ch28
      K.i39.ch5
      M.N.BBi40.ch32
    }
  } omit {
    i41.ch25
    M.N.BBi40.ch16
    M.N.BBi40.ch8
    K.BBi42.ch10
    M.i38.ch0
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      i41.ch5
      M.N.BBi40.ch6
      M.i37.ch7
      M.i37.ch24
      M.i37.ch11
      M.i37.ch12
    }
    packet Pk1 id 2 group 0 {
      M.N.BBi40.ch15
      i41.ch27
      M.N.BBi40.ch33
      K.BBi42.ch6
      K.BBi42.ch11
      K.BBi42.ch27
    }
    packet Pk2 id 4 group 1 {
      K.BBi42.ch3
      i41.ch20
      i41.ch18
      M.N.BBi40.ch8
      K.BBi42.ch8
      K.BBi42.ch0
    }
    packet Pk3 id 6 group 0 {
      K.BBi42.ch2
      K.BBi42.ch7
      M.i37.ch5
      M.i37.ch31
      i41.ch25
      M.N.BBi40.ch1
    }
    packet Pk4 id 8 group 1 {
      M.i37.ch30
      M.i37.ch20
      K.BBi42.ch26
      M.i37.ch22
      M.N.BBi40.ch25
      i41.ch11
    }
    packet Pk5 id 10 group 0 {
      M.i37.ch15
      K.BBi42.ch1
      M.i37.ch2
      i41.ch10
      M.N.BBi40.ch32
      M.i37.ch9
    }
    packet Pk6 group 3 {
      M.N.BBi40.ch14
      K.BBi42.ch10
      i41.ch21
      i41.ch0
      M.i37.ch10
      i41.ch22
    }
    packet Pk7 group 0 {
      K.BBi42.ch33
      M.i37.ch4
      i41.ch13
      i41.ch6
      K.BBi42.ch28
    }
    packet Pk8 group 1 {
      i41.ch3
      M.i37.ch0
      M.i37.ch13
      M.i37.ch14
      M.N.BBi40.ch26
    }
  } omit {
    M.N.BBi40.ch7
    M.i37.ch8
    K.BBi42.ch9
    i41.ch33
    K.BBi42.ch22
    M.N.BBi40.ch13
    K.BBi42.ch23
    K.BBi42.ch5
    M.N.BBi40.ch27
    i41.ch26
    M.N.BBi40.ch24
    M.i37.ch3
    K.BBi42.ch21
    M.i37.ch29
    i41.ch30
    K.i39.ch6
    K.BBi42.ch15
    K.BBi42.ch32
    K.BBi42.ch18
    i41.ch15
    i41.ch24
    i41.ch2
    M.N.BBi40.ch2
    M.i38.ch0
    K.i39.ch3
    M.i37.ch32
    M.N.BBi40.ch22
    M.N.BBi40.ch29
    K.BBi42.ch25
    M.N.BBi40.ch0
    K.BBi42.ch24
    K.i39.ch5
    M.N.BBi40.ch3
    K.BBi42.ch13
    K.BBi42.ch31
    M.N.BBi40.ch5
    M.i37.ch17
    i41.ch17
    K.i39.ch2
    M.N.BBi40.ch30
    M.i37.ch26
    i41.ch19
    M.i37.ch18
    M.N.BBi40.ch20
    M.i37.ch23
    M.N.BBi40.ch23
    M.N.BBi40.ch16
    i41.ch8
    i41.ch32
    K.i39.ch4
    M.N.BBi40.ch18
    M.N.BBi40.ch12
    K.i39.ch0
    M.N.BBi40.ch11
    i41.ch4
    i41.ch9
    i41.ch16
    M.N.BBi40.ch19
    M.N.BBi40.ch28
    K.BBi42.ch29
    K.BBi42.ch16
    i41.ch7
    K.BBi42.ch17
    i41.ch28
    M.i37.ch19
    K.BBi42.ch20
    i41.ch29
    M.i37.ch25
    M.N.BBi40.ch31
    M.N.BBi40.ch10
    K.BBi42.ch4
    i41.ch31
    K.BBi42.ch14
    M.N.BBi40.ch9
    i41.ch1
    K.i39.ch1
    M.N.BBi40.ch4
    M.i37.ch21
    i41.ch14
    M.i37.ch28
    M.N.BBi40.ch21
    i41.ch23
    M.i37.ch6
    M.i37.ch16
    K.BBi42.ch12
    M.i37.ch33
    K.BBi42.ch19
    M.N.BBi40.ch17
    M.i37.ch1
    K.BBi42.ch30
    i41.ch12
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 0 {
      K.BBi42.ch16
      M.N.BBi40.ch27
      M.i37.ch28
    }
    packet Pk1 id 2 group 0 {
      M.N.BBi40.ch33
      i41.ch8
    }
    packet Pk2 group 3 {
      M.i37.ch20
      M.N.BBi40.ch15
      M.i37.ch20
    }
    packet Pk3 id 6 group 2 {
      i41.ch21
      K.BBi42.ch22
    }
    packet Pk4 id 8 group 1 {
      M.N.BBi40.ch30
      K.BBi42.ch29
    }
  } omit {
    K.i39.ch0
    K.BBi42.ch21
    M.i37.ch22
    K.BBi42.ch33
    i41.ch19
    K.i39.ch2
    K.BBi42.ch4
    M.N.BBi40.ch22
    i41.ch25
    K.BBi42.ch5
    M.N.BBi40.ch2
    K.BBi42.ch11
    M.N.BBi40.ch20
    M.N.BBi40.ch10
    M.N.BBi40.ch21
    M.N.BBi40.ch32
    M.i37.ch10
    K.BBi42.ch28
    i41.ch24
    i41.ch0
    M.N.BBi40.ch23
    i41.ch32
    K.BBi42.ch31
    M.i37.ch26
    M.i37.ch19
    K.BBi42.ch1
    i41.ch20
    M.N.BBi40.ch1
    i41.ch14
    i41.ch23
    K.BBi42.ch3
    M.i37.ch13
    K.i39.ch3
    M.i37.ch23
    K.BBi42.ch30
    K.BBi42.ch25
    M.N.BBi40.ch24
    M.i37.ch27
    K.BBi42.ch13
    M.N.BBi40.ch0
    M.N.BBi40.ch12
    i41.ch6
    K.i39.ch4
    M.N.BBi40.ch8
    i41.ch33
    K.BBi42.ch27
    M.N.BBi40.ch13
    M.i37.ch14
    i41.ch30
    K.BBi42.ch26
    i41.ch29
    M.N.BBi40.ch7
    M.i37.ch0
    M.N.BBi40.ch25
    K.BBi42.ch24
    M.i37.ch11
    i41.ch9
    M.i37.ch4
    i41.ch28
    M.i37.ch6
    M.N.BBi40.ch14
    M.i37.ch5
    M.N.BBi40.ch26
    M.i37.ch12
    i41.ch26
    M.i37.ch16
    K.BBi42.ch20
    M.N.BBi40.ch18
    i41.ch15
    M.i37.ch1
    i41.ch13
    M.i37.ch7
    i41.ch5
    M.N.BBi40.ch31
    K.BBi42.ch17
    M.i37.ch8
    i41.ch11
    i41.ch22
    M.N.BBi40.ch9
    M.i37.ch15
    i41.ch17
    M.i37.ch31
    M.i37.ch29
    K.BBi42.ch32
    M.i38.ch0
    i41.ch1
    M.i37.ch21
    K.BBi42.ch2
    i41.ch27
    M.i37.ch9
    i41.ch4
    K.BBi42.ch15
    M.N.BBi40.ch6
    M.i37.ch24
    K.i39.ch5
    K.BBi42.ch6
    M.N.BBi40.ch29
    M.N.BBi40.ch19
    i41.ch16
    i41.ch7
    i41.ch31
    i41.ch10
    i41.ch3
    i41.ch12
    M.i37.ch32
    K.i39.ch1
    i41.ch2
    M.N.BBi40.ch4
    K.BBi42.ch23
    i41.ch18
    K.BBi42.ch7
    K.BBi42.ch12
    M.i37.ch17
    K.i39.ch6
    K.BBi42.ch14
    K.BBi42.ch19
    M.N.BBi40.ch5
    K.BBi42.ch18
    M.i37.ch30
    M.i37.ch25
    K.BBi42.ch10
    M.i37.ch2
    M.N.BBi40.ch28
    M.i37.ch33
    M.N.BBi40.ch3
    K.BBi42.ch8
    K.BBi42.ch0
    K.BBi42.ch9
    M.i37.ch18
    M.N.BBi40.ch17
    M.N.BBi40.ch11
    M.i37.ch3
  }
  telemetry packets PS3 {
    packet Pk0 group 2 {
      i41.ch19
      M.N.BBi40.ch10
      M.N.BBi40.ch9
      M.i37.ch16
      M.i37.ch18
      i41.ch7
      M.i37.ch10
      M.i37.ch28
      i41.ch12
      M.i37.ch8
      M.i37.ch14
      i41.ch0
      M.N.BBi40.ch18
      K.BBi42.ch14
      i41.ch28
      M.N.BBi40.ch24
      i41.ch30
      M.N.BBi40.ch14
      M.i37.ch25
      K.BBi42.ch25
      K.i39.ch0
      M.N.BBi40.ch28
      K.BBi42.ch4
      i41.ch31
      i41.ch10
      i41.ch17
      i41.ch9
      M.i37.ch4
      M.i37.ch21
      i41.ch4
      K.BBi42.ch33
      M.i37.ch33
      M.i37.ch19
      K.BBi42.ch2
      i41.ch23
      M.N.BBi40.ch30
      K.BBi42.ch21
      M.N.BBi40.ch15
      K.BBi42.ch17
      K.BBi42.ch0
      K.BBi42.ch9
      K.BBi42.ch27
      K.BBi42.ch22
      M.N.BBi40.ch19
      K.BBi42.ch31
      M.i37.ch11
      i41.ch29
      K.BBi42.ch19
      M.i37.ch3
      M.N.BBi40.ch32
      M.N.BBi40.ch21
      M.i37.ch26
      M.i37.ch31
      K.i39.ch6
      M.N.BBi40.ch12
      M.N.BBi40.ch0
      K.i39.ch2
      K.BBi42.ch12
      K.BBi42.ch10
      i41.ch24
      M.N.BBi40.ch4
      K.i39.ch4
      i41.ch14
      M.i37.ch7
      M.N.BBi40.ch1
      M.i37.ch9
      M.i38.ch0
      i41.ch18
      i41.ch33
      K.BBi42.ch5
      i41.ch22
      M.N.BBi40.ch23
      i41.ch2
      M.N.BBi40.ch11
    }
  } omit {
    i41.ch20
    M.i37.ch30
    i41.ch11
    i41.ch3
    M.i37.ch12
    K.BBi42.ch6
    K.BBi42.ch20
    M.i37.ch32
    i41.ch21
    K.BBi42.ch3
    K.BBi42.ch13
    M.N.BBi40.ch7
    M.i37.ch13
    M.N.BBi40.ch17
    M.N.BBi40.ch2
    M.N.BBi40.ch31
    M.N.BBi40.ch27
    M.i37.ch20
    M.N.BBi40.ch3
    K.BBi42.ch29
    M.i37.ch6
    K.BBi42.ch7
    K.i39.ch5
    M.i37.ch15
    i41.ch13
    K.BBi42.ch23
    K.BBi42.ch1
    M.N.BBi40.ch6
    M.N.BBi40.ch29
    K.BBi42.ch15
    M.N.BBi40.ch13
    i41.ch32
    K.i39.ch3
    i41.ch8
    K.BBi42.ch8
    M.i37.ch5
    M.i37.ch23
    K.i39.ch1
    K.BBi42.ch11
    K.BBi42.ch24
    M.i37.ch2
    M.N.BBi40.ch33
    i41.ch1
    M.i37.ch27
    M.i37.ch0
    M.N.BBi40.ch20
    K.BBi42.ch28
    M.i37.ch1
    M.N.BBi40.ch8
    M.i37.ch29
    K.BBi42.ch32
    K.BBi42.ch16
    K.BBi42.ch18
    K.BBi42.ch30
    M.N.BBi40.ch26
    i41.ch26
    i41.ch5
    M.N.BBi40.ch16
    M.N.BBi40.ch5
    M.i37.ch22
    i41.ch25
    M.N.BBi40.ch25
    i41.ch6
    K.BBi42.ch26
    M.i37.ch24
    M.N.BBi40.ch22
    i41.ch15
    i41.ch16
    i41.ch27
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 3 {
      i41.ch17
      i41.ch8
      M.N.BBi40.ch0
      M.i37.ch30
      M.i37.ch7
      K.BBi42.ch12
      K.BBi42.ch25
      M.i38.ch0
      M.i37.ch23
      K.BBi42.ch0
      K.BBi42.ch16
      M.N.BBi40.ch13
      M.i37.ch25
      M.i37.ch12
    }
    packet Pk1 id 2 group 3 {
      M.N.BBi40.ch33
      K.BBi42.ch5
      i41.ch18
      i41.ch20
      K.BBi42.ch17
      M.i37.ch4
      M.N.BBi40.ch21
      M.i37.ch28
      M.N.BBi40.ch4
      M.i37.ch19
      M.N.BBi40.ch27
      i41.ch9
      K.i39.ch0
      M.N.BBi40.ch7
    }
    packet Pk2 group 0 {
      M.N.BBi40.ch2
      M.N.BBi40.ch31
      K.BBi42.ch4
      K.BBi42.ch6
      M.i37.ch26
      M.N.BBi40.ch12
      i41.ch25
      K.BBi42.ch10
      K.BBi42.ch11
      i41.ch15
      i41.ch5
      i41.ch3
      K.BBi42.ch31
      K.BBi42.ch1
    }
    packet Pk3 id 6 group 0 {
      M.i37.ch17
      M.i37.ch16
      K.BBi42.ch14
      K.BBi42.ch15
      M.N.BBi40.ch3
      i41.ch22
      M.N.BBi40.ch20
      K.BBi42.ch9
      M.N.BBi40.ch17
      K.BBi42.ch26
      M.i37.ch31
      M.i37.ch13
      M.i37.ch33
      i41.ch26
    }
    packet Pk4 id 8 group 2 {
      K.BBi42.ch2
      M.N.BBi40.ch5
      i41.ch30
      K.i39.ch6
      M.N.BBi40.ch8
      K.BBi42.ch13
      i41.ch12
      i41.ch31
      M.N.BBi40.ch28
      K.BBi42.ch19
      M.i37.ch9
      M.i37.ch32
      i41.ch6
      i41.ch16
    }
  } omit {
    M.i37.ch0
    M.i37.ch11
    K.i39.ch1
    i41.ch10
    K.BBi42.ch20
    i41.ch27
    M.N.BBi40.ch14
    K.BBi42.ch30
    M.N.BBi40.ch11
    i41.ch33
    i41.ch1
    M.i37.ch14
    i41.ch4
    M.N.BBi40.ch19
    M.N.BBi40.ch32
    M.N.BBi40.ch29
    i41.ch28
    K.BBi42.ch21
    K.BBi42.ch28
    M.i37.ch20
    M.i37.ch6
    M.N.BBi40.ch24
    K.i39.ch2
    i41.ch2
    i41.ch11
    i41.ch13
    i41.ch7
    K.i39.ch4
    i41.ch14
    M.N.BBi40.ch1
    M.i37.ch2
    K.BBi42.ch27
    M.N.BBi40.ch6
    K.BBi42.ch32
    K.BBi42.ch33
    M.N.BBi40.ch23
    M.i37.ch21
    K.BBi42.ch3
    M.N.BBi40.ch26
    i41.ch19
    K.BBi42.ch7
    K.i39.ch5
    K.BBi42.ch23
    i41.ch23
    M.i37.ch8
    M.i37.ch22
    i41.ch0
    M.i37.ch27
    M.i37.ch18
    M.i37.ch1
    M.N.BBi40.ch16
    M.N.BBi40.ch15
    i41.ch21
    M.N.BBi40.ch25
    i41.ch24
    M.N.BBi40.ch18
    M.i37.ch29
    M.N.BBi40.ch9
    M.i37.ch15
    M.i37.ch3
    i41.ch32
    i41.ch29
    K.BBi42.ch29
    K.BBi42.ch24
    M.N.BBi40.ch10
    K.BBi42.ch18
    K.i39.ch3
    M.i37.ch10
    M.i37.ch24
    K.BBi42.ch22
    M.i37.ch5
    M.N.BBi40.ch22
    K.BBi42.ch8
    M.N.BBi40.ch30
  }
}
}
module K {
dictionary enum E11 { K0 }
}
module M {
constant c20 = "x"
}
module M {
port P25(a0: M.S1, a1: U32)
}
