module M {
module N {
dictionary type T8 = U8
}
}
module M {
dictionary struct S10 { f5: F64, f1: I16, f3: U64, f4: M.N.T8, f2: I16, f7: I8, f0: I16, f8: U64, f6: U16 }
}
module K {
array A15 = [7] M.S13
}
module M {
module N {
constant c18 = M.c14 + 1
}
}
module M {
module N {
dictionary struct S19 { f2: F32, f5: K.A15, f4: U64, f8: U16, f6: [1] U16, f7: I16, f0: I16, f1: I8, f3: U64 }
}
}
module M {
port P20(a0: U32)
}
module M {
port P21(a0: U64, a1: A17, ref a2: S3)
}
module M {
state machine SM22 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  signal s7
  signal s8
  initial enter S0
  state S0 { on s1 do { a0 } enter S1
    on s2 enter S0 }
  state S1 { on s5 enter S2
    on s2 enter S1
    on s0 if g0 do { a0 } enter S1
    on s8 do { a1, a0 } enter S2
    on s4 do { a1 }
    on s3 do { a1 } enter S1 }
  state S2 { on s1 enter S0
    on s6 if g0 do { a0, a2 } enter S1
    on s5 if g0 enter S1
    on s2 do { a1 }
    on s8 if g0 enter S2
    on s3 do { a2 } enter S0 }
}
}
module M {
interface If24 {
  output port x1o0: [1] M.P21
  output port x1o1: [6] M.P20
  output port x1o2: [6] M.P21
  output port x1o3: [6] M.P20
  sync input port x1i4: [3] M.P21
}
}
module M {
interface If26 {
  sync input port x3i0: M.P21
  sync input port x3i1: [2] M.P20
  output port x3o2: [2] M.P20
  output port x3o3: [3] M.P21
  sync input port x3i4: M.P20
  sync input port x3i5: [6] M.P21
  sync input port x3i6: [2] M.P21
  output port x3o7: [3] M.P20
  sync input port x3i8: [2] M.P21
  guarded input port x3i9: [2] M.P20
  output port x3o10: [2] M.P21
  output port x3o11: [2] M.P21
  output port x3o12: [2] M.P21
  sync input port x3i13: [3] M.P20
  guarded input port x3i14: [3] M.P20
  guarded input port x3i15: M.P20
  guarded input port x3i16: [2] M.P21
  guarded input port x3i17: [3] M.P20
  output port x3o18: [6] M.P21
  guarded input port x3i19: [6] M.P20
  output port x3o20: [2] M.P20
  output port x3o21: [2] M.P20
  output port x3o22: [3] M.P20
  sync input port x3i23: [6] M.P21
  output port x3o24: [1] M.P20
  output port x3o25: M.P21
  guarded input port x3i26: [1] M.P21
  sync input port x3i27: M.P20
  sync input port x3i28: M.P21
  output port x3o29: [2] M.P20
  output port x3o30: M.P21
  guarded input port x3i31: M.P20
  guarded input port x3i32: [2] M.P21
  output port x3o33: M.P20
  import M.N.AaIf23
}
}
module K {
interface If27 {
  output port x4o0: [2] M.P21
  output port x4o1: [3] M.P20
  output port x4o2: [3] M.P21
  sync input port x4i3: M.P21
  output port x4o4: [2] M.P21
}
}
module M {
deployment topology BBTop42 {
  instance K.i36
  instance i39
  instance M.i38
  instance i37
  instance i41
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.i38.ch0
      M.i38.ch0
    }
    packet Pk1 group 2 {
      i37.ch7
    }
    packet Pk2 group 2 {
      i37.ch22
    }
    packet Pk3 id 6 group 2 {
      i37.ch2
    }
    packet Pk4 id 8 group 1 {
      i37.ch8
    }
    packet Pk5 id 10 group 2 {
      M.i38.ch11
    }
    packet Pk6 id 12 group 1 {
      i37.ch3
    }
    packet Pk7 group 2 {
      
    }
    packet Pk8 id 16 group 1 {
      
    }
  } omit {
    i37.ch18
    i37.ch26
    K.i36.ch1
    M.i38.ch7
    M.i38.ch1
    i41.ch6
    i37.ch21
    M.i38.ch9
    i37.ch20
    K.i36.ch0
    M.i38.ch5
    M.i38.ch14
    i37.ch27
    M.i38.ch8
    i39.ch1
    M.i38.ch13
    i37.ch4
    M.i38.ch2
    i37.ch17
    i41.ch1
    i39.ch2
    M.i38.ch4
    i37.ch29
    i37.ch12
    i37.ch28
    M.i38.ch12
    i37.ch1
    i37.ch24
    i37.ch16
    M.i38.ch3
    i37.ch10
    i37.ch15
    i37.ch5
    i41.ch0
    i37.ch6
    i37.ch32
    M.i38.ch15
    i37.ch23
    i37.ch14
    M.i38.ch6
    i39.ch0
    i37.ch19
    i41.ch4
    i41.ch2
    i37.ch9
    i37.ch31
    i37.ch11
    M.i38.ch10
    i41.ch3
    i37.ch25
    K.i36.ch2
    i37.ch0
    M.i38.ch16
    i41.ch5
    i37.ch13
    K.i36.ch3
    i39.ch3
    i37.ch30
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      i37.ch25
      M.i38.ch2
      i39.ch0
      M.i38.ch10
    }
    packet Pk1 group 0 {
      i41.ch5
      K.i36.ch3
      i37.ch11
      i37.ch24
    }
    packet Pk2 group 3 {
      i37.ch16
      M.i38.ch9
      K.i36.ch0
      M.i38.ch14
    }
    packet Pk3 id 6 group 3 {
      i37.ch0
      i37.ch29
      i37.ch12
      M.i38.ch3
    }
    packet Pk4 group 3 {
      i37.ch32
      M.i38.ch0
      i37.ch10
      M.i38.ch16
    }
    packet Pk5 group 2 {
      i37.ch26
      i37.ch27
      M.i38.ch11
      K.i36.ch2
    }
    packet Pk6 id 12 group 3 {
      i39.ch2
      i41.ch2
      i37.ch7
      M.i38.ch7
    }
    packet Pk7 group 1 {
      i37.ch31
      M.i38.ch12
      M.i38.ch8
      i37.ch18
    }
    packet Pk8 group 0 {
      i37.ch14
      i37.ch22
      M.i38.ch4
      i37.ch9
    }
  } omit {
    i37.ch21
    i37.ch17
    i41.ch4
    i37.ch15
    M.i38.ch1
    i37.ch4
    i37.ch5
    i41.ch3
    M.i38.ch5
    i41.ch6
    i37.ch6
    i37.ch13
    i37.ch19
    i37.ch2
    i37.ch30
    M.i38.ch6
    i37.ch20
    i37.ch28
    M.i38.ch15
    K.i36.ch1
    i37.ch1
    i41.ch0
    i37.ch8
    i39.ch1
    i41.ch1
    M.i38.ch13
    i37.ch3
    i39.ch3
    i37.ch23
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 0 {
      i37.ch26
      i37.ch18
      M.i38.ch6
      i37.ch6
      K.i36.ch2
      i37.ch12
      i41.ch3
      M.i38.ch2
      M.i38.ch9
      i37.ch0
      i37.ch2
      M.i38.ch13
      i41.ch2
      i41.ch0
      M.i38.ch8
      i37.ch19
    }
  } omit {
    i37.ch23
    M.i38.ch11
    M.i38.ch15
    K.i36.ch3
    i41.ch6
    M.i38.ch12
    i37.ch3
    i41.ch5
    i37.ch13
    M.i38.ch3
    i39.ch3
    M.i38.ch1
    M.i38.ch16
    i37.ch9
    i37.ch30
    i37.ch25
    i37.ch32
    i37.ch24
    M.i38.ch10
    i37.ch17
    i37.ch5
    i37.ch31
    i39.ch0
    i37.ch29
    i37.ch10
    i37.ch15
    M.i38.ch5
    i37.ch21
    i37.ch22
    M.i38.ch4
    i37.ch28
    M.i38.ch7
    K.i36.ch0
    i37.ch14
    i37.ch11
    i41.ch1
    i37.ch27
    i37.ch1
    K.i36.ch1
    i37.ch20
    M.i38.ch0
    M.i38.ch14
    i37.ch7
    i41.ch4
    i37.ch4
    i39.ch2
    i37.ch16
    i37.ch8
    i39.ch1
  }
  telemetry packets PS3 {
    packet Pk0 group 3 {
      K.i36.ch1
      i37.ch11
      i37.ch5
    }
    packet Pk1 group 1 {
      i37.ch0
      i37.ch6
    }
    packet Pk2 id 4 group 0 {
      i37.ch22
      M.i38.ch3
    }
    packet Pk3 group 0 {
      i37.ch4
      M.i38.ch11
    }
    packet Pk4 id 8 group 3 {
      i41.ch0
      M.i38.ch5
    }
    packet Pk5 id 10 group 1 {
      M.i38.ch16
      i37.ch16
      M.i38.ch16
    }
    packet Pk6 id 12 group 1 {
      i37.ch32
      K.i36.ch0
    }
  } omit {
    i37.ch20
    i37.ch13
    i37.ch30
    M.i38.ch14
    M.i38.ch1
    i39.ch0
    i41.ch4
    i37.ch19
    i37.ch26
    i37.ch29
    i37.ch28
    i41.ch3
    M.i38.ch12
    i37.ch18
    i39.ch2
    i39.ch3
    M.i38.ch15
    i37.ch21
    K.i36.ch3
    i37.ch27
    i37.ch25
    M.i38.ch2
    i41.ch2
    i39.ch1
    i37.ch31
    M.i38.ch8
    M.i38.ch9
    M.i38.ch13
    i41.ch6
    i41.ch5
    M.i38.ch0
    i37.ch15
    i37.ch8
    i37.ch17
    K.i36.ch2
    M.i38.ch4
    M.i38.ch7
    i37.ch12
    i41.ch1
    i37.ch7
    i37.ch1
    M.i38.ch6
    i37.ch24
    i37.ch23
    i37.ch14
    i37.ch10
    i37.ch9
    i37.ch3
    i37.ch2
    M.i38.ch10
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 1 {
      i39.ch2
      i37.ch26
      M.i38.ch7
      i37.ch18
      i41.ch2
      M.i38.ch6
      i37.ch13
    }
    packet Pk1 id 2 group 2 {
      i37.ch12
      K.i36.ch0
      M.i38.ch15
      i41.ch4
      i37.ch25
      M.i38.ch13
      M.i38.ch12
      M.i38.ch12
    }
    packet Pk2 id 4 group 1 {
      i37.ch20
      i37.ch23
      i37.ch29
      i37.ch10
      i37.ch11
      i39.ch1
      i37.ch30
    }
    packet Pk3 id 6 group 3 {
      M.i38.ch11
      i37.ch17
      M.i38.ch5
      i37.ch5
      i37.ch16
      i37.ch22
    }
    packet Pk4 group 1 {
      M.i38.ch14
      i41.ch5
      i37.ch21
      M.i38.ch2
      i37.ch8
      i37.ch27
    }
    packet Pk5 group 2 {
      M.i38.ch8
      i37.ch15
      i37.ch2
      i37.ch1
      M.i38.ch16
      K.i36.ch2
    }
    packet Pk6 group 0 {
      i41.ch6
      M.i38.ch0
      i37.ch31
      i37.ch14
      i37.ch32
      i37.ch9
    }
    packet Pk7 group 2 {
      i41.ch0
      i37.ch28
      i37.ch24
      K.i36.ch3
      i37.ch6
      i37.ch7
    }
    packet Pk8 group 2 {
      i37.ch19
      M.i38.ch10
      i39.ch0
      i37.ch3
      i39.ch3
      M.i38.ch3
    }
  } omit {
    i37.ch4
    K.i36.ch1
    i41.ch1
    M.i38.ch4
    M.i38.ch1
    M.i38.ch9
    i37.ch0
    i41.ch3
  }
}
}
