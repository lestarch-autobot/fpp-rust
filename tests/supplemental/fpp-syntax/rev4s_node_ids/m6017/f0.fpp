module M {
module N {
dictionary constant c4 = 7
}
}
struct S5 { f8: [3] M.T3, f2: F32, f7: I8, f5: M.T1, f0: U8, f3: [1] I32, f1: U64, f6: U64, f4: I8 }
module M {
dictionary enum BBE20: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module K {
dictionary type T8 = K.S7
}
module M {
dictionary array A13 = [8] S5
}
module K {
dictionary constant BBc15 = 4
}
module M {
dictionary struct S16 { f4: [2] U16, f2: U8, f5: [1] U64, f3: U16, f1: F32, f6: M.T11, f0: I64 }
}
type AaT17 = bool
struct S18 { f5: U64, f4: M.S16, f2: [1] K.S7, f0: U64, f6: M.T1, f3: U64, f1: I32 }
dictionary constant c19 = 1.5
module M {
enum E23: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
}
module M {
port P27(a0: F32, ref a1: F32)
}
module K {
interface If30 {
  output port x0o0: [2] M.P27
  output port x0o1: [1] M.P28
  sync input port x0i2: K.P29
  output port x0o3: K.P29
  guarded input port x0i4: [6] K.P29
}
}
module M {
instance i34: M.AaC31 base id 0x30000 queue size 10 stack size 1024 priority 5
}
instance i35: M.AaC31 base id 0x40000 queue size 10 stack size 1024 priority 5
module K {
instance BBi36: M.AaC31 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module M {
deployment topology Top38 {
  instance M.i33
  instance M.i34
  instance i37
  instance K.BBi36
  instance i32
  instance i35
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  command connections instance Fx.cmdDisp { M.i34, i35, K.BBi36, i37, M.i33, i32 }
  telemetry connections instance Fx.tlmDb { i37, M.i33, i35, i32, M.i34, K.BBi36 }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i33.ch4
    }
    packet Pk1 id 2 group 3 {
      M.i33.ch8
    }
    packet Pk2 group 0 {
      M.i34.ch10
    }
    packet Pk3 id 6 group 0 {
      M.i33.ch7
    }
    packet Pk4 group 3 {
      i35.ch4
      i35.ch4
    }
    packet Pk5 id 10 group 0 {
      i35.ch14
    }
    packet Pk6 id 12 group 2 {
      M.i33.ch11
    }
    packet Pk7 group 1 {
      
    }
    packet Pk8 id 16 group 0 {
      
    }
    packet Pk9 id 18 group 1 {
      
    }
    packet Pk10 id 20 group 2 {
      M.i33.ch8
    }
    packet Pk11 group 3 {
      
    }
    packet Pk12 group 1 {
      
    }
    packet Pk13 group 2 {
      
    }
    packet Pk14 group 2 {
      M.i34.ch10
    }
    packet Pk15 group 0 {
      
    }
    packet Pk16 id 32 group 1 {
      
    }
    packet Pk17 id 34 group 2 {
      
    }
    packet Pk18 id 36 group 2 {
      
    }
    packet Pk19 id 38 group 0 {
      
    }
    packet Pk20 id 40 group 0 {
      
    }
    packet Pk21 id 42 group 3 {
      
    }
    packet Pk22 id 44 group 0 {
      
    }
    packet Pk23 id 46 group 3 {
      
    }
    packet Pk24 id 48 group 0 {
      
    }
    packet Pk25 group 2 {
      
    }
    packet Pk26 group 0 {
      
    }
    packet Pk27 id 54 group 3 {
      
    }
    packet Pk28 group 0 {
      
    }
    packet Pk29 id 58 group 2 {
      
    }
    packet Pk30 group 0 {
      
    }
    packet Pk31 id 62 group 1 {
      
    }
    packet Pk32 id 64 group 3 {
      
    }
  } omit {
    M.i34.ch12
    i32.ch10
    i35.ch15
    i32.ch6
    M.i33.ch5
    M.i33.ch1
    M.i33.ch2
    i32.ch9
    M.i34.ch3
    M.i34.ch8
    M.i34.ch2
    M.i33.ch12
    M.i34.ch13
    K.BBi36.ch6
    i37.ch10
    i32.ch3
    i32.ch13
    i37.ch2
    i35.ch12
    i32.ch14
    K.BBi36.ch9
    K.BBi36.ch2
    K.BBi36.ch13
    i35.ch1
    i35.ch16
    M.i33.ch16
    M.i33.ch14
    i37.ch3
    i37.ch15
    K.BBi36.ch1
    K.BBi36.ch3
    M.i33.ch10
    i32.ch11
    i37.ch8
    M.i34.ch16
    M.i33.ch6
    i35.ch7
    M.i33.ch13
    M.i33.ch0
    i37.ch12
    M.i34.ch15
    i37.ch11
    K.BBi36.ch11
    i37.ch5
    K.BBi36.ch8
    K.BBi36.ch7
    i37.ch1
    i32.ch5
    M.i33.ch15
    M.i34.ch1
    i35.ch9
    K.BBi36.ch0
    i32.ch7
    M.i34.ch14
    K.BBi36.ch12
    K.BBi36.ch15
    i35.ch10
    i37.ch7
    M.i34.ch9
    M.i34.ch6
    M.i34.ch7
    i35.ch3
    i37.ch4
    K.BBi36.ch16
    K.BBi36.ch10
    i37.ch13
    K.BBi36.ch5
    i37.ch16
    M.i34.ch0
    M.i34.ch5
    i32.ch1
    i35.ch5
    i35.ch8
    i32.ch2
    K.BBi36.ch4
    i35.ch13
    i32.ch4
    i32.ch8
    i35.ch0
    i32.ch12
    M.i34.ch4
    M.i33.ch3
    K.BBi36.ch14
    M.i34.ch11
    i32.ch0
    i32.ch16
    i32.ch15
    i35.ch2
    i37.ch14
    i35.ch6
    i35.ch11
    i37.ch0
    i37.ch9
    i37.ch6
    M.i33.ch9
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      K.BBi36.ch5
    }
    packet Pk1 id 2 group 2 {
      K.BBi36.ch4
    }
    packet Pk2 id 4 group 0 {
      i32.ch10
    }
    packet Pk3 id 6 group 3 {
      i35.ch13
    }
    packet Pk4 group 1 {
      K.BBi36.ch13
    }
    packet Pk5 group 0 {
      M.i33.ch13
      M.i33.ch13
    }
    packet Pk6 id 12 group 3 {
      K.BBi36.ch6
    }
    packet Pk7 id 14 group 2 {
      K.BBi36.ch16
    }
    packet Pk8 group 0 {
      
    }
    packet Pk9 id 18 group 0 {
      
    }
    packet Pk10 group 2 {
      
    }
    packet Pk11 group 2 {
      
    }
    packet Pk12 group 0 {
      
    }
    packet Pk13 group 2 {
      
    }
    packet Pk14 group 3 {
      i35.ch13
    }
    packet Pk15 id 30 group 0 {
      
    }
    packet Pk16 id 32 group 0 {
      
    }
  } omit {
    M.i33.ch11
    M.i34.ch16
    i32.ch0
    M.i33.ch15
    i35.ch11
    i37.ch5
    i37.ch2
    i35.ch9
    K.BBi36.ch15
    M.i34.ch5
    i32.ch13
    M.i34.ch15
    i37.ch16
    K.BBi36.ch14
    i37.ch3
    i37.ch8
    M.i34.ch0
    i35.ch1
    i32.ch6
    i35.ch8
    i32.ch15
    M.i33.ch6
    M.i34.ch7
    i32.ch4
    i37.ch14
    K.BBi36.ch0
    K.BBi36.ch3
    M.i34.ch8
    i32.ch14
    M.i33.ch4
    M.i33.ch10
    i32.ch11
    i35.ch4
    i35.ch2
    i32.ch5
    i32.ch3
    K.BBi36.ch12
    K.BBi36.ch10
    K.BBi36.ch9
    i37.ch15
    K.BBi36.ch8
    M.i34.ch12
    M.i33.ch8
    i37.ch6
    i32.ch12
    i37.ch1
    M.i33.ch7
    M.i33.ch14
    i32.ch16
    i35.ch16
    i35.ch14
    i32.ch1
    i37.ch4
    i32.ch2
    i35.ch3
    i35.ch6
    i35.ch15
    K.BBi36.ch1
    i37.ch13
    i32.ch7
    M.i34.ch4
    M.i33.ch9
    i37.ch12
    M.i33.ch0
    M.i33.ch1
    i32.ch9
    M.i34.ch6
    M.i34.ch9
    M.i33.ch12
    i35.ch5
    M.i34.ch2
    i35.ch0
    M.i34.ch10
    M.i34.ch1
    M.i33.ch3
    M.i33.ch16
    i37.ch9
    i35.ch12
    i35.ch7
    M.i33.ch5
    i35.ch10
    M.i34.ch3
    M.i34.ch11
    M.i33.ch2
    i37.ch7
    i37.ch11
    i32.ch8
    K.BBi36.ch2
    i37.ch10
    K.BBi36.ch7
    K.BBi36.ch11
    M.i34.ch13
    M.i34.ch14
    i37.ch0
  }
  telemetry packets PS2 {
    packet Pk0 group 0 {
      i37.ch13
      i35.ch4
      M.i34.ch7
      i37.ch5
      i37.ch4
      i32.ch12
      M.i34.ch12
      K.BBi36.ch2
      i32.ch15
      i32.ch16
      M.i33.ch8
      i32.ch8
      i37.ch12
      i35.ch15
      i37.ch16
      i35.ch1
      M.i34.ch1
      M.i33.ch5
    }
  } omit {
    K.BBi36.ch6
    i32.ch13
    M.i33.ch4
    i37.ch7
    i32.ch6
    M.i33.ch10
    i32.ch0
    i35.ch11
    i35.ch2
    i35.ch14
    M.i34.ch14
    K.BBi36.ch11
    i32.ch5
    i32.ch7
    i35.ch16
    K.BBi36.ch8
    M.i34.ch5
    K.BBi36.ch4
    i32.ch2
    i35.ch10
    M.i34.ch13
    K.BBi36.ch15
    i37.ch2
    K.BBi36.ch10
    M.i33.ch15
    i37.ch8
    M.i33.ch7
    M.i34.ch10
    i37.ch6
    K.BBi36.ch5
    i37.ch1
    i32.ch1
    K.BBi36.ch9
    i35.ch8
    M.i33.ch16
    i37.ch14
    i32.ch10
    M.i33.ch6
    i32.ch3
    K.BBi36.ch1
    M.i34.ch0
    K.BBi36.ch14
    i37.ch11
    i32.ch4
    K.BBi36.ch12
    M.i33.ch14
    M.i34.ch15
    M.i34.ch2
    M.i34.ch8
    i32.ch9
    M.i34.ch11
    K.BBi36.ch0
    i35.ch5
    i37.ch3
    i37.ch10
    i35.ch3
    i35.ch7
    i37.ch15
    M.i33.ch11
    M.i33.ch0
    i37.ch9
    M.i33.ch3
    i32.ch11
    K.BBi36.ch13
    M.i33.ch12
    M.i33.ch1
    M.i33.ch2
    i35.ch0
    i32.ch14
    M.i34.ch3
    i35.ch13
    M.i34.ch6
    i35.ch6
    i35.ch12
    M.i33.ch9
    M.i33.ch13
    K.BBi36.ch7
    M.i34.ch9
    i35.ch9
    K.BBi36.ch16
    K.BBi36.ch3
    M.i34.ch16
    M.i34.ch4
    i37.ch0
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 3 {
      i35.ch14
      i35.ch10
      i37.ch8
      M.i34.ch9
    }
    packet Pk1 id 2 group 0 {
      M.i34.ch1
      K.BBi36.ch15
      i35.ch16
      i32.ch11
    }
    packet Pk2 group 1 {
      K.BBi36.ch11
      M.i33.ch6
      i32.ch6
      i32.ch9
    }
    packet Pk3 id 6 group 3 {
      i32.ch8
      M.i34.ch16
      i32.ch3
      K.BBi36.ch4
    }
    packet Pk4 id 8 group 2 {
      i37.ch6
      M.i34.ch11
      K.BBi36.ch5
      M.i33.ch12
    }
    packet Pk5 group 0 {
      M.i33.ch15
      M.i33.ch5
      i37.ch2
      i35.ch9
    }
    packet Pk6 group 2 {
      i37.ch14
      M.i33.ch1
      M.i34.ch6
      M.i33.ch16
    }
    packet Pk7 group 1 {
      i37.ch12
      i37.ch9
      i32.ch14
      i37.ch11
    }
    packet Pk8 group 2 {
      K.BBi36.ch6
      M.i33.ch14
      M.i34.ch7
      i37.ch7
    }
    packet Pk9 group 3 {
      M.i34.ch8
      i32.ch1
      M.i33.ch9
    }
    packet Pk10 group 2 {
      M.i34.ch15
      i37.ch5
      i35.ch8
    }
    packet Pk11 id 22 group 1 {
      K.BBi36.ch2
      i35.ch11
      K.BBi36.ch12
    }
    packet Pk12 group 0 {
      M.i34.ch4
      M.i33.ch4
      M.i33.ch7
    }
    packet Pk13 id 26 group 1 {
      M.i33.ch8
      M.i33.ch3
      i35.ch3
    }
    packet Pk14 group 1 {
      i37.ch3
      K.BBi36.ch10
      i35.ch13
    }
    packet Pk15 id 30 group 2 {
      i32.ch13
      i37.ch1
      i35.ch5
    }
    packet Pk16 id 32 group 1 {
      i32.ch4
      i35.ch4
      i32.ch5
    }
  } omit {
    M.i34.ch13
    K.BBi36.ch9
    K.BBi36.ch13
    i35.ch12
    K.BBi36.ch16
    i37.ch0
    i35.ch15
    M.i34.ch10
    i32.ch7
    K.BBi36.ch1
    i37.ch4
    M.i34.ch12
    i32.ch0
    i35.ch0
    M.i34.ch5
    M.i33.ch0
    M.i33.ch11
    M.i34.ch2
    K.BBi36.ch3
    M.i34.ch3
    M.i33.ch2
    i32.ch16
    i32.ch10
    K.BBi36.ch8
    M.i34.ch0
    i32.ch2
    i37.ch13
    i35.ch1
    i35.ch6
    K.BBi36.ch14
    i35.ch7
    i37.ch16
    i32.ch15
    K.BBi36.ch7
    M.i33.ch13
    K.BBi36.ch0
    M.i33.ch10
    i35.ch2
    i37.ch10
    i37.ch15
    M.i34.ch14
    i32.ch12
  }
  telemetry packets PS4 {
    packet Pk0 group 1 {
      M.i33.ch1
    }
    packet Pk1 group 1 {
      M.i34.ch10
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 group 3 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 id 12 group 1 {
      
    }
    packet Pk7 id 14 group 0 {
      
    }
    packet Pk8 group 3 {
      
    }
    packet Pk9 id 18 group 3 {
      
    }
    packet Pk10 group 1 {
      
    }
    packet Pk11 group 0 {
      
    }
    packet Pk12 id 24 group 3 {
      
    }
    packet Pk13 id 26 group 2 {
      
    }
    packet Pk14 id 28 group 0 {
      M.i33.ch1
    }
    packet Pk15 id 30 group 0 {
      
    }
    packet Pk16 group 3 {
      
    }
  } omit {
    M.i33.ch15
    i32.ch14
    i35.ch10
    i37.ch6
    M.i33.ch6
    i32.ch2
    M.i34.ch9
    i35.ch7
    i35.ch8
    K.BBi36.ch1
    i32.ch12
    K.BBi36.ch8
    M.i34.ch12
    K.BBi36.ch3
    K.BBi36.ch13
    i32.ch9
    M.i33.ch12
    K.BBi36.ch10
    M.i34.ch5
    K.BBi36.ch15
    M.i33.ch8
    i37.ch9
    M.i34.ch15
    M.i33.ch13
    i37.ch4
    M.i34.ch0
    M.i34.ch1
    i32.ch15
    K.BBi36.ch0
    i32.ch1
    i32.ch5
    K.BBi36.ch14
    K.BBi36.ch2
    M.i33.ch4
    i35.ch2
    M.i33.ch2
    i32.ch11
    M.i33.ch0
    M.i34.ch13
    i32.ch6
    M.i33.ch3
    i32.ch3
    i35.ch3
    i37.ch7
    i35.ch15
    K.BBi36.ch7
    K.BBi36.ch6
    M.i33.ch7
    i32.ch8
    i37.ch8
    i35.ch0
    i37.ch16
    i35.ch14
    M.i33.ch5
    i37.ch12
    i37.ch5
    M.i34.ch11
    M.i34.ch6
    K.BBi36.ch12
    i37.ch10
    i37.ch3
    i37.ch0
    i35.ch11
    M.i33.ch10
    M.i33.ch14
    M.i34.ch3
    i37.ch11
    M.i34.ch4
    i35.ch13
    i32.ch10
    M.i33.ch9
    i37.ch14
    i35.ch9
    K.BBi36.ch9
    i35.ch6
    i32.ch13
    M.i34.ch16
    M.i34.ch7
    M.i34.ch14
    K.BBi36.ch5
    i35.ch16
    M.i34.ch8
    M.i34.ch2
    i35.ch4
    i37.ch15
    i37.ch13
    M.i33.ch11
    i35.ch12
    i37.ch2
    i37.ch1
    K.BBi36.ch11
    K.BBi36.ch4
    K.BBi36.ch16
    M.i33.ch16
    i32.ch16
    i35.ch1
    i35.ch5
    i32.ch4
    i32.ch7
    i32.ch0
  }
}
}
module M {
deployment topology Top39 {
  instance M.i34
  instance i32
  instance K.BBi36
  instance M.i33
  instance i37
  instance i35
}
}
module M {
deployment topology Top40 {
  instance M.i33
  instance K.BBi36
  instance i37
  instance M.i34
  instance i32
  instance i35
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.i33.ch14
      M.i33.ch15
      K.BBi36.ch13
      M.i34.ch1
      i37.ch14
      i37.ch1
      M.i33.ch16
      i35.ch10
      M.i33.ch2
      i37.ch7
      i37.ch6
      i37.ch2
      M.i34.ch6
      M.i34.ch2
      M.i33.ch10
      K.BBi36.ch15
      i35.ch13
      M.i34.ch3
      K.BBi36.ch14
      M.i34.ch8
      i32.ch4
      i35.ch6
      M.i33.ch7
      M.i34.ch10
      i32.ch9
      i32.ch14
      M.i34.ch9
      M.i33.ch9
      K.BBi36.ch7
      i35.ch1
      i35.ch15
      K.BBi36.ch1
      i32.ch7
      i35.ch16
      i32.ch5
      i35.ch3
      M.i33.ch4
      i35.ch4
      i32.ch1
      i32.ch12
      i37.ch10
      M.i33.ch8
      i37.ch15
      i35.ch11
      M.i33.ch1
      i35.ch9
      K.BBi36.ch5
      i37.ch16
      K.BBi36.ch16
      M.i33.ch12
      K.BBi36.ch6
      M.i33.ch6
      i35.ch0
      K.BBi36.ch8
      i37.ch9
      i32.ch11
      M.i33.ch5
      M.i34.ch0
      M.i34.ch11
      M.i34.ch16
      M.i34.ch5
      i32.ch13
      M.i33.ch0
      i35.ch5
    }
  } omit {
    M.i33.ch11
    i35.ch2
    i37.ch11
    i37.ch13
    K.BBi36.ch3
    M.i34.ch15
    i32.ch15
    K.BBi36.ch2
    i32.ch16
    M.i34.ch4
    i35.ch14
    i37.ch5
    i32.ch3
    i32.ch0
    K.BBi36.ch10
    K.BBi36.ch0
    i37.ch8
    K.BBi36.ch4
    i37.ch4
    M.i33.ch13
    M.i34.ch7
    i32.ch10
    M.i34.ch13
    i35.ch12
    K.BBi36.ch9
    i35.ch8
    i32.ch6
    i32.ch8
    K.BBi36.ch12
    i37.ch3
    M.i33.ch3
    i37.ch12
    i37.ch0
    K.BBi36.ch11
    i35.ch7
    M.i34.ch14
    M.i34.ch12
    i32.ch2
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      i37.ch8
      i35.ch13
    }
    packet Pk1 id 2 group 1 {
      K.BBi36.ch11
    }
    packet Pk2 id 4 group 1 {
      K.BBi36.ch5
    }
    packet Pk3 id 6 group 2 {
      K.BBi36.ch0
    }
    packet Pk4 group 0 {
      K.BBi36.ch16
    }
    packet Pk5 group 3 {
      M.i33.ch6
    }
    packet Pk6 group 3 {
      M.i33.ch12
    }
    packet Pk7 id 14 group 0 {
      i32.ch7
    }
    packet Pk8 group 2 {
      M.i33.ch11
      M.i33.ch11
    }
    packet Pk9 id 18 group 1 {
      M.i34.ch11
    }
    packet Pk10 group 2 {
      K.BBi36.ch1
    }
    packet Pk11 id 22 group 2 {
      i35.ch3
    }
    packet Pk12 group 2 {
      K.BBi36.ch13
      K.BBi36.ch13
    }
    packet Pk13 group 0 {
      M.i34.ch10
    }
    packet Pk14 group 3 {
      i35.ch1
    }
    packet Pk15 group 3 {
      i37.ch3
    }
    packet Pk16 group 3 {
      i32.ch0
    }
  } omit {
    K.BBi36.ch10
    i37.ch4
    M.i34.ch4
    i37.ch16
    M.i33.ch15
    M.i34.ch2
    i37.ch11
    i35.ch6
    M.i34.ch15
    M.i34.ch7
    i32.ch5
    i35.ch16
    M.i33.ch7
    i35.ch8
    i35.ch11
    i32.ch3
    M.i33.ch4
    M.i33.ch8
    K.BBi36.ch2
    i37.ch15
    i32.ch11
    M.i34.ch9
    i32.ch15
    K.BBi36.ch3
    i35.ch0
    i35.ch7
    M.i33.ch5
    K.BBi36.ch8
    i35.ch10
    M.i33.ch1
    i37.ch12
    i37.ch10
    i32.ch2
    i32.ch10
    i32.ch6
    M.i34.ch12
    M.i33.ch2
    i32.ch9
    K.BBi36.ch12
    M.i33.ch13
    i35.ch12
    i35.ch14
    i37.ch13
    M.i33.ch0
    M.i33.ch10
    K.BBi36.ch4
    i37.ch9
    i37.ch7
    i37.ch1
    M.i33.ch9
    i32.ch13
    K.BBi36.ch15
    i32.ch14
    M.i33.ch3
    i35.ch4
    i32.ch1
    M.i34.ch0
    i32.ch16
    i37.ch5
    M.i34.ch5
    i35.ch2
    M.i34.ch8
    M.i34.ch6
    K.BBi36.ch6
    K.BBi36.ch7
    M.i33.ch16
    i37.ch0
    i37.ch6
    i32.ch8
    M.i33.ch14
    i35.ch15
    K.BBi36.ch14
    i37.ch14
    i32.ch12
    i35.ch9
    M.i34.ch13
    M.i34.ch14
    K.BBi36.ch9
    i35.ch5
    M.i34.ch1
    M.i34.ch16
    i32.ch4
    i37.ch2
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 0 {
      M.i33.ch3
      i35.ch5
      i35.ch16
      i32.ch0
      i32.ch9
      K.BBi36.ch3
    }
    packet Pk1 id 2 group 3 {
      M.i34.ch14
      i35.ch0
      M.i33.ch4
      i37.ch14
      M.i33.ch16
      K.BBi36.ch4
    }
    packet Pk2 id 4 group 2 {
      M.i33.ch6
      i35.ch11
      i37.ch16
      M.i33.ch7
      M.i33.ch2
    }
    packet Pk3 group 2 {
      K.BBi36.ch5
      i35.ch2
      i37.ch7
      i35.ch8
      K.BBi36.ch14
    }
    packet Pk4 id 8 group 1 {
      K.BBi36.ch2
      M.i34.ch9
      M.i33.ch14
      M.i33.ch5
      K.BBi36.ch11
    }
    packet Pk5 group 1 {
      K.BBi36.ch15
      M.i33.ch11
      i32.ch8
      M.i34.ch7
      i37.ch8
    }
    packet Pk6 group 1 {
      i35.ch9
      i37.ch5
      K.BBi36.ch16
      i32.ch2
      i37.ch15
    }
    packet Pk7 id 14 group 2 {
      M.i34.ch4
      M.i33.ch9
      i35.ch10
      i32.ch6
      i35.ch3
    }
    packet Pk8 id 16 group 2 {
      i37.ch12
      M.i33.ch12
      M.i34.ch10
      i35.ch14
      i35.ch13
    }
    packet Pk9 id 18 group 2 {
      i32.ch16
      K.BBi36.ch6
      i37.ch4
      M.i33.ch10
      M.i33.ch15
    }
    packet Pk10 group 2 {
      M.i34.ch0
      i35.ch6
      K.BBi36.ch0
      K.BBi36.ch12
      K.BBi36.ch7
    }
    packet Pk11 id 22 group 3 {
      i37.ch9
      i35.ch1
      i35.ch12
      i32.ch5
      M.i34.ch3
    }
    packet Pk12 id 24 group 2 {
      i37.ch10
      i32.ch11
      i32.ch1
      M.i34.ch8
      i32.ch10
    }
    packet Pk13 group 2 {
      M.i34.ch15
      M.i33.ch8
      i32.ch12
      M.i34.ch5
      M.i34.ch6
    }
    packet Pk14 group 0 {
      K.BBi36.ch9
      M.i34.ch12
      i37.ch0
      i37.ch6
      i37.ch1
    }
    packet Pk15 id 30 group 2 {
      i32.ch3
      i37.ch11
      K.BBi36.ch13
      K.BBi36.ch10
      M.i34.ch13
    }
    packet Pk16 id 32 group 0 {
      i32.ch7
      i32.ch13
      i37.ch3
      i32.ch4
      M.i34.ch1
    }
  } omit {
    M.i33.ch0
    M.i34.ch16
    M.i33.ch1
    i37.ch13
    i32.ch15
    K.BBi36.ch1
    M.i34.ch2
    M.i34.ch11
    i35.ch15
    K.BBi36.ch8
    i32.ch14
    M.i33.ch13
    i35.ch4
    i37.ch2
    M.i33.ch3
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 1 {
      i32.ch9
      K.BBi36.ch6
      i35.ch2
      i37.ch15
    }
    packet Pk1 group 3 {
      M.i33.ch1
      i35.ch16
      M.i33.ch5
      i32.ch13
    }
    packet Pk2 id 4 group 0 {
      M.i34.ch11
      M.i34.ch0
      M.i34.ch3
      M.i33.ch3
    }
    packet Pk3 id 6 group 1 {
      M.i33.ch14
      K.BBi36.ch10
      K.BBi36.ch8
    }
    packet Pk4 group 1 {
      i35.ch0
      i32.ch15
      i32.ch12
    }
    packet Pk5 id 10 group 3 {
      M.i33.ch16
      M.i33.ch6
      i35.ch9
    }
    packet Pk6 group 3 {
      i32.ch0
      i35.ch3
      K.BBi36.ch14
    }
  } omit {
    M.i34.ch16
    M.i33.ch0
    i37.ch11
    M.i34.ch6
    i35.ch13
    i37.ch12
    M.i33.ch4
    i37.ch0
    i35.ch15
    i32.ch1
    M.i33.ch9
    i37.ch10
    i32.ch2
    i37.ch16
    i37.ch9
    i32.ch7
    M.i34.ch13
    i37.ch4
    M.i33.ch11
    i32.ch6
    i32.ch3
    i32.ch8
    M.i33.ch15
    i35.ch10
    K.BBi36.ch7
    i37.ch8
    i32.ch16
    K.BBi36.ch0
    M.i34.ch7
    i35.ch11
    i32.ch10
    K.BBi36.ch13
    i35.ch4
    M.i33.ch12
    i32.ch11
    K.BBi36.ch15
    M.i34.ch2
    K.BBi36.ch16
    K.BBi36.ch4
    i37.ch3
    i35.ch1
    i35.ch12
    i37.ch7
    i37.ch1
    K.BBi36.ch12
    i35.ch8
    i37.ch5
    M.i34.ch9
    M.i34.ch8
    i35.ch14
    i37.ch6
    i37.ch2
    i37.ch13
    M.i33.ch8
    M.i34.ch4
    i32.ch4
    M.i34.ch1
    K.BBi36.ch9
    i32.ch5
    M.i34.ch12
    M.i33.ch13
    M.i34.ch14
    K.BBi36.ch5
    i35.ch6
    K.BBi36.ch11
    i35.ch5
    i35.ch7
    K.BBi36.ch1
    K.BBi36.ch3
    M.i34.ch10
    K.BBi36.ch2
    M.i33.ch7
    M.i34.ch15
    M.i33.ch2
    i32.ch14
    i37.ch14
    M.i34.ch5
    M.i33.ch10
  }
  telemetry packets PS4 {
    packet Pk0 group 3 {
      K.BBi36.ch2
      K.BBi36.ch6
      i37.ch6
      M.i34.ch11
      M.i33.ch8
      M.i33.ch4
      i35.ch14
      M.i34.ch14
      i35.ch12
      i35.ch10
      i37.ch11
      i35.ch4
      K.BBi36.ch8
      K.BBi36.ch7
      i35.ch2
      i32.ch10
      i32.ch1
      K.BBi36.ch5
      K.BBi36.ch16
      M.i33.ch9
      M.i34.ch7
      i37.ch7
      i37.ch13
      M.i34.ch5
      M.i34.ch13
      M.i33.ch2
      i35.ch16
      i37.ch4
    }
    packet Pk1 group 2 {
      i37.ch15
      M.i34.ch1
      M.i34.ch2
      K.BBi36.ch11
      M.i33.ch0
      i32.ch0
      M.i34.ch10
      i32.ch6
      M.i33.ch5
      M.i33.ch16
      K.BBi36.ch3
      M.i33.ch14
      i37.ch0
      i32.ch4
      i32.ch16
      i32.ch3
      i37.ch3
      M.i34.ch9
      M.i33.ch1
      i37.ch10
      M.i33.ch15
      i32.ch13
      i35.ch1
      i35.ch15
      K.BBi36.ch12
      i37.ch9
      K.BBi36.ch4
    }
  } omit {
    M.i33.ch10
    K.BBi36.ch14
    i35.ch11
    i37.ch2
    K.BBi36.ch9
    i32.ch14
    M.i34.ch6
    i37.ch16
    i37.ch12
    M.i33.ch11
    i35.ch8
    i32.ch2
    M.i33.ch3
    K.BBi36.ch10
    i37.ch1
    i35.ch5
    M.i34.ch12
    M.i33.ch7
    M.i34.ch4
    i37.ch14
    i32.ch9
    M.i34.ch8
    i35.ch6
    i35.ch13
    i37.ch8
    K.BBi36.ch1
    K.BBi36.ch13
    i35.ch3
    i32.ch12
    K.BBi36.ch15
    M.i34.ch15
    i32.ch8
    i37.ch5
    M.i34.ch3
    K.BBi36.ch0
    i32.ch5
    M.i34.ch16
    i32.ch11
    M.i33.ch13
    i32.ch15
    i35.ch0
    M.i33.ch6
    M.i34.ch0
    i35.ch9
    i35.ch7
    i32.ch7
  }
}
}
