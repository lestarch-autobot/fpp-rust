module K {
dictionary struct S1 { f5: U64, f7: F32, f3: U64, f2: I8, f8: [3] F32, f4: F64, f6: I32, f0: U16, f1: F32 }
}
dictionary constant c2 = 1.5
module M {
module N {
dictionary constant c4 = 7
}
}
module M {
array A6 = [4] M.N.S5
}
module M {
dictionary array A7 = [3] string size 37
}
constant c8 = 3
module M {
dictionary struct BBS11 { f14: I8, f27: [2] bool, f11: [2] U16, f8: U64, f23: I8, f22: U64, f10: I32, f28: I32, f31: F32, f9: I32, f21: F32, f18: I16, f0: U16, f17: [2] K.S1, f29: [3] U32, f24: string, f19: [1] I64, f15: F64, f2: F64, f7: [2] U8, f16: U32, f4: I32, f32: U32, f12: F64, f20: I8, f25: F64, f1: U8, f5: I64, f3: U32, f26: [2] F64, f30: [3] M.N.S5, f6: I64, f13: I32 }
}
module M {
module N {
dictionary struct S14 { f11: [2] M.A6, f0: bool, f5: I8, f14: [1] I8, f9: U64, f4: I8, f10: F64, f7: I32, f13: F64, f15: U16, f8: U8, f16: M.N.S5, f12: [1] I64, f6: I64, f2: U16, f3: U32, f1: F32 }
}
}
module K {
struct S16 { f6: I64, f4: U8, f5: U8, f3: [2] M.BBS11, f2: I8, f1: K.S1, f0: M.N.S5 }
}
dictionary struct S17 { f32: I64, f0: K.A15, f26: [1] M.N.S5, f8: [3] M.BBS11, f3: I8, f28: M.N.S5, f4: I32, f15: F32, f9: F64, f16: [2] U16, f20: [2] I64, f21: U64, f24: F32, f1: K.S1, f27: U16, f2: U32, f12: [3] bool, f25: U8, f5: F64, f30: string size 18, f14: I32, f7: K.A15, f23: M.S10, f22: [1] K.A15, f31: U64, f29: U64, f18: I32, f33: U64, f17: M.BBS9, f6: I64, f13: [3] I32, f19: U32, f11: I32, f10: M.BBS11 }
module M {
struct S19 { f2: M.N.S5, f1: [1] I64, f0: [2] I64 }
}
module M {
port P22(a0: I64, a1: I32, ref a2: M.N.S5)
}
port P23(a0: M.N.S14, a1: M.S19, a2: U64)
module K {
state machine SM24 {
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
  signal s9
  signal s10
  signal s11
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  initial enter S0
  state S0 { on s12 enter S1
    on s5 if g0 enter S0
    on s15 enter S2 }
  state S1 { on s10 enter S2 }
  state S2 { on s11 enter S3 }
  state S3 { on s1 enter S4
    on s2 enter S1
    on s7 enter S2
    on s12 if g0 enter S3
    on s0 if g0 enter S2
    on s11 enter S4 }
  state S4
}
}
module M {
interface If28 {
  output port x3o0: [2] P23
  output port x3o1: [1] P23
  sync input port x3i2: [3] P23
  guarded input port x3i3: [6] P23
  sync input port x3i4: P23
  import If25
}
}
module M {
module N {
interface AaIf29 {
  guarded input port x4i0: [3] M.P22
  output port x4o1: M.P22
  sync input port x4i2: [1] P23
}
}
}
module M {
instance i36: M.N.C31 base id 0x10000 queue size 10
}
instance i42: C33 base id 0x70000 queue size 10 stack size 1024 priority 5
module M {
module N {
instance i44: K.C32 base id 0x90000 queue size 10 stack size 1024 priority 5
}
}
module M {
deployment topology Top45 {
  instance M.i41
  instance M.i40
  instance M.i36
  instance M.N.i38
  instance M.i43
  instance M.N.i44
  instance i39
  instance i42
  instance M.i37
  connections G0 {
    M.N.i38.po2[0] -> M.i36.pi5
    M.i41.x2o3 -> M.i41.x0i2[1]
    M.i36.po7[0] -> M.N.i44.pi0[0]
    M.N.i38.po8[0] -> M.N.i44.pi32
    M.N.i44.x0o3[0] -> M.i41.x2i1[0]
    i42.x2o4[0] -> M.N.i38.pi24[0]
    M.i41.x0o0[0] -> M.i37.pi1
    M.i36.po8[0] -> i42.pi16
    M.i41.x0o3 -> M.i41.x2i1
    M.N.i38.po17 -> M.i41.pi15
    i39.po6[0] -> M.i43.x1i2[0]
    i39.po8 -> M.i43.pi10[0]
    M.N.i38.po9 -> i42.pi13
    i39.po7 -> i42.x2i0[1]
    M.i40.po4 -> M.N.i44.pi12[4]
    M.N.i38.po19 -> M.N.i44.pi26
    i39.po13[0] -> M.i41.x2i1
  }
  connections G1 {
    M.N.i38.po30 -> i39.pi26
    M.N.i38.po18 -> M.i43.pi16
    M.N.i38.po6[0] -> i42.x2i1
    i42.po6 -> M.i36.pi0[0]
    M.i41.po4 -> i39.pi29
  }
  connections G2 {
    M.N.i38.po2 -> M.i40.pi0
    i42.x0o0 -> M.N.i44.pi3[0]
    M.N.i44.po7 -> M.N.i44.pi29
    M.N.i38.po9[1] -> i39.pi29
    M.N.i44.po15[0] -> M.N.i44.pi5
    M.i41.po9 -> i39.pi27
    i42.po9 -> M.i43.pi16[1]
    i39.po6[1] -> M.N.i44.pi29
    M.i37.po2 -> M.i41.pi15
    i42.po1 -> i39.pi20
    M.i36.po2[0] -> i39.pi32
    M.i43.po14[0] -> M.i41.pi5[0]
    M.i43.po2 -> i39.pi22
    M.i36.po2 -> M.i41.pi5
    i39.po17 -> M.N.i38.pi24[0]
    M.i41.po0[0] -> M.i41.pi11
    i39.po21[0] -> i39.pi32
    M.i37.po4[0] -> M.N.i44.pi22[3]
    i42.po14[0] -> M.N.i38.pi3[1]
    M.i36.po4[0] -> M.i43.pi4
    M.i40.po2[0] -> i39.x0i2[2]
    M.i41.po14[0] -> M.N.i44.pi0
    M.i36.po2 -> i39.pi14
    M.i41.po12 -> M.N.i38.pi4
    M.i41.x0o0[1] -> M.i41.pi7[0]
    M.N.i38.x0o3 -> M.i36.pi3
    M.N.i44.po19 -> M.N.i38.pi20
  }
  connections G3 {
    M.i43.po6[0] -> i39.pi27
    i42.po1 -> i42.x0i2[1]
  }
  connections G4 {
    i42.po14 -> M.N.i44.pi12
    M.N.i38.po11[0] -> M.N.i44.pi4
    M.N.i44.po30[0] -> M.N.i44.pi32[0]
    i39.po30 -> M.N.i44.pi4
    M.i41.po4[1] -> M.i36.pi3
    M.N.i44.po25[0] -> M.N.i38.pi33[0]
    i42.po9 -> i42.pi11
    M.i43.po13 -> M.i36.pi0[0]
    i42.po12 -> M.N.i44.pi20
    i39.po2[0] -> M.i43.pi16[4]
    M.N.i38.po11[1] -> i42.pi5
    i42.po4[0] -> M.N.i44.pi12
    i39.po9 -> i42.pi16[0]
    M.i41.po6 -> M.i40.pi1[1]
    M.i43.x1o1 -> M.i41.pi11[0]
    i39.po25[0] -> M.i40.pi3[0]
    M.N.i44.po6 -> i42.pi16
  }
}
}
module M {
topology Top46 {
  instance i39
  instance M.i40
  instance M.i41
  instance M.i43
  instance M.i36
  instance M.N.i44
  instance M.i37
  instance M.N.i38
  instance i42
  connections G0 {
    M.i36.po1 -> i39.pi14
    M.N.i44.x0o0 -> i42.pi10[5]
    i39.x0o3[0] -> M.N.i44.pi22
    i42.x0o3 -> M.i43.x1i2
    i42.po4 -> i39.pi29
    i42.po9 -> i39.pi20
    M.N.i38.po30[0] -> M.N.i44.x0i2[2]
    M.i37.po2[0] -> i39.pi27
    M.N.i38.po25[0] -> i42.x2i1[2]
    M.i43.po3 -> i39.pi0[4]
    M.N.i38.po21[0] -> M.N.i38.pi4[1]
    M.i40.po2 -> M.i40.pi0
    M.i43.po13[0] -> i39.pi22[0]
    i42.po2 -> i42.pi10[0]
    M.N.i44.x0o1 -> M.N.i44.x0i2
    M.N.i44.po11[0] -> M.N.i44.pi4
    M.N.i38.po21 -> M.i36.pi5[0]
    M.i43.x0o3 -> M.N.i44.pi29
    M.N.i38.x0o0 -> i42.x2i0[1]
    M.i37.po4 -> i42.x2i1
    M.i36.po7 -> M.N.i44.pi33
    M.i40.po4 -> i39.pi1
    M.i43.po0[0] -> M.N.i44.x0i2
    i39.po7[0] -> i42.x2i0
    i39.po11 -> M.N.i38.pi26[4]
    i39.po30 -> i42.x0i2[0]
  }
}
}
module K {
deployment topology Top49 {
  instance M.N.i44
  instance M.i40
  instance M.i41
  instance M.i37
  instance M.i36
  instance i39
  instance M.i43
  instance i42
  instance M.N.i38
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  command connections instance Fx.cmdDisp { M.i40 }
  telemetry connections instance Fx.tlmDb
  connections G0 {

  }
  connections G1 {
    M.N.i38.po9 -> M.i41.pi10
    M.i40.po4 -> M.i41.pi10[2]
    M.i43.po9[0] -> M.N.i38.pi4[4]
    i39.po10 -> i42.x2i0
    M.N.i44.po18 -> M.N.i44.pi32[5]
    M.N.i44.po28[0] -> M.N.i38.pi26[4]
  }
  connections G2 {
    M.i36.po2[0] -> i42.pi15[5]
    M.i36.po4 -> M.i43.pi4
    M.i41.po14 -> M.N.i38.pi1
    M.i41.po2 -> i42.pi13[0]
    M.N.i38.po21 -> M.N.i38.pi14[0]
    i42.po14[0] -> M.N.i44.pi12[4]
    M.i41.po3[0] -> M.i41.pi16[1]
    M.i43.po5[0] -> i42.pi13[0]
  }
  connections G3 {
    M.i36.po8 -> M.i40.pi3
    M.N.i38.x0o3 -> M.N.i38.pi29[0]
    M.N.i44.po7 -> i39.pi0[5]
    M.i36.po2 -> M.N.i38.pi4
    i42.x0o0[0] -> M.N.i44.pi33[0]
    i42.x0o0 -> M.i36.pi6[0]
    M.N.i44.po2 -> M.i41.pi5
    M.i43.po6 -> M.i41.x0i2[0]
    M.i36.po1[0] -> M.i41.x0i2
    M.i36.po7 -> M.i37.pi3
    i42.po12 -> M.N.i44.pi24
    M.N.i38.po13 -> M.i43.pi12
    M.N.i44.po11 -> M.N.i38.x0i2
  }
  connections G4 {
    i39.x0o0 -> M.N.i44.pi0[1]
    M.N.i44.po10[0] -> M.N.i38.pi12
    M.i41.x2o4 -> M.N.i44.pi14[0]
    M.i40.po2 -> i39.pi32[1]
    i42.po3 -> M.N.i38.pi33
  }
  connections G5 {
    i42.x2o4 -> i42.pi5
    M.i43.po8 -> i39.pi29
    M.N.i38.po9 -> M.N.i44.pi22
    M.i37.po2[0] -> M.N.i38.pi27[2]
    M.N.i44.po9 -> M.N.i44.pi1[2]
    M.N.i44.po11 -> i42.x0i2
    M.N.i38.po8[0] -> i39.pi14[0]
    M.i43.x0o1 -> M.N.i38.pi26
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.N.i44.ch1
    }
    packet Pk1 id 2 group 1 {
      M.N.i44.ch5
    }
    packet Pk2 group 1 {
      M.N.i44.ch7
    }
    packet Pk3 group 1 {
      i39.ch9
    }
    packet Pk4 id 8 group 2 {
      M.N.i38.ch4
    }
    packet Pk5 group 1 {
      M.N.i38.ch10
    }
    packet Pk6 id 12 group 3 {
      M.i40.ch2
    }
    packet Pk7 id 14 group 2 {
      M.i43.ch15
    }
    packet Pk8 id 16 group 3 {
      M.i36.ch7
    }
    packet Pk9 id 18 group 2 {
      M.N.i38.ch16
    }
    packet Pk10 id 20 group 1 {
      M.i36.ch13
    }
    packet Pk11 id 22 group 3 {
      M.i40.ch0
    }
    packet Pk12 id 24 group 3 {
      M.N.i44.ch15
    }
    packet Pk13 group 2 {
      M.i43.ch13
    }
    packet Pk14 id 28 group 0 {
      i39.ch0
      i39.ch0
    }
    packet Pk15 group 2 {
      
    }
    packet Pk16 id 32 group 3 {
      
    }
    packet Pk17 group 1 {
      
    }
    packet Pk18 group 3 {
      
    }
    packet Pk19 id 38 group 3 {
      
    }
    packet Pk20 group 0 {
      M.N.i38.ch4
    }
    packet Pk21 id 42 group 3 {
      
    }
    packet Pk22 group 2 {
      
    }
    packet Pk23 group 0 {
      
    }
    packet Pk24 group 1 {
      
    }
    packet Pk25 id 50 group 2 {
      
    }
    packet Pk26 id 52 group 3 {
      
    }
    packet Pk27 group 3 {
      
    }
    packet Pk28 id 56 group 0 {
      
    }
    packet Pk29 id 58 group 1 {
      M.i36.ch7
    }
    packet Pk30 group 0 {
      
    }
    packet Pk31 id 62 group 3 {
      
    }
    packet Pk32 id 64 group 2 {
      
    }
  } omit {
    M.i40.ch3
    M.N.i44.ch4
    i39.ch7
    M.N.i38.ch12
    M.i36.ch9
    M.i36.ch6
    M.N.i44.ch6
    M.i43.ch2
    M.i36.ch4
    M.i43.ch14
    i39.ch16
    M.N.i44.ch2
    M.i43.ch1
    i39.ch13
    M.N.i44.ch11
    i39.ch2
    M.N.i38.ch0
    M.N.i44.ch8
    M.N.i38.ch3
    M.N.i38.ch9
    i42.ch1
    M.i43.ch6
    i39.ch8
    M.i43.ch3
    M.i43.ch5
    i39.ch11
    M.N.i44.ch9
    M.i36.ch16
    M.i43.ch12
    M.i41.ch1
    M.N.i38.ch8
    M.N.i38.ch7
    M.i37.ch4
    M.N.i44.ch0
    M.N.i38.ch14
    i39.ch3
    M.i40.ch4
    M.i43.ch4
    i39.ch1
    M.N.i38.ch1
    M.N.i44.ch3
    M.i36.ch3
    M.N.i44.ch10
    M.i37.ch0
    M.N.i38.ch13
    i39.ch14
    M.i37.ch2
    M.i43.ch11
    M.N.i38.ch2
    M.N.i38.ch5
    M.i43.ch10
    M.N.i44.ch13
    i39.ch15
    i39.ch6
    i39.ch10
    M.i36.ch0
    M.i41.ch0
    M.i40.ch1
    M.i41.ch2
    i42.ch0
    M.i36.ch10
    M.i36.ch5
    M.N.i38.ch15
    M.i36.ch14
    M.i36.ch12
    M.N.i38.ch11
    M.i43.ch8
    M.i43.ch9
    M.i37.ch3
    M.i43.ch0
    M.i36.ch15
    i42.ch2
    i39.ch12
    M.i37.ch1
    M.i36.ch1
    M.i36.ch2
    M.N.i38.ch6
    M.N.i44.ch12
    M.N.i44.ch14
    M.i43.ch16
    M.i43.ch7
    i39.ch4
    M.i36.ch8
    M.i36.ch11
    i39.ch5
    M.N.i44.ch16
  }
}
}
module K {
deployment topology Top50 {
  instance i42
  instance i39
  instance M.i41
  instance M.i40
  import M.Top46
  instance M.N.i44
  instance M.i37
  instance M.i36
  instance M.N.i38
  instance M.i43
  connections G0 {
    unmatched i39.po10 -> M.N.i38.pi12[0]
    M.i41.po6[0] -> M.i43.pi1
    unmatched M.i36.po4[0] -> M.i43.pi1
    unmatched M.i37.po2 -> i39.pi4
    unmatched M.N.i38.po18[0] -> i42.x2i2
  }
  connections G1 {
    M.i37.po4 -> M.i36.pi3[0]
    i42.po14 -> M.i36.pi0
    M.i36.po7 -> M.i41.pi7[0]
  }
  connections G2 {
    M.N.i38.po23 -> i39.x0i2
    M.i36.po2 -> M.i41.x0i2[2]
    unmatched M.N.i44.po2 -> i39.pi26
    M.i40.po4 -> M.N.i38.pi0
    unmatched M.N.i44.po7 -> M.N.i44.pi33
    M.i41.po8[0] -> M.i43.x1i2[0]
    M.i43.po14[0] -> M.i40.pi0[0]
    unmatched i42.po2[0] -> M.i41.pi10
    M.i41.x0o0 -> M.i41.pi13[0]
    unmatched M.i41.po8 -> M.i41.pi7
    unmatched M.N.i38.x0o3 -> M.i37.pi1
    M.i43.x0o1[0] -> M.N.i38.pi26[1]
    unmatched i42.po4[0] -> M.i41.x2i0
    unmatched M.i36.po7[1] -> M.i41.pi10
    M.N.i38.po9[0] -> M.i43.pi1[0]
  }
  connections G3 {
    M.N.i38.po7[0] -> M.i41.pi16
    M.N.i44.po23 -> M.N.i38.pi32[3]
    i39.po10[1] -> M.i43.x1i2[0]
    M.N.i38.po21 -> i39.pi24[0]
    M.N.i38.po9[1] -> i39.pi3[0]
    unmatched M.N.i44.po8 -> M.i43.pi16[5]
    unmatched M.i36.po7 -> M.i41.x2i1[0]
    unmatched M.i41.po12[0] -> i42.x0i2
    unmatched M.i43.po13[0] -> M.N.i38.pi3
    M.i36.po8 -> M.N.i44.pi22
    i42.po9 -> i42.x0i2[0]
    i42.po6 -> M.i37.pi1[5]
  }
  connections G4 {
    i39.po9 -> M.i41.x2i0
    unmatched M.i41.po4 -> i39.pi0
    unmatched M.i43.po14[1] -> i42.x0i2
    M.i40.po2 -> M.i41.x0i2
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i43.ch2
      M.i43.ch3
      M.i36.ch13
      M.N.i38.ch7
      i39.ch5
      M.N.i44.ch2
    }
    packet Pk1 group 0 {
      i39.ch1
      i39.ch3
      i39.ch15
      i39.ch13
      M.i36.ch1
      M.i36.ch10
      i39.ch13
    }
    packet Pk2 id 4 group 0 {
      M.i36.ch5
      M.N.i44.ch12
      i39.ch7
      M.i43.ch0
      M.i43.ch15
      M.i40.ch3
    }
    packet Pk3 id 6 group 1 {
      i39.ch2
      M.i36.ch6
      i39.ch14
      M.i36.ch16
      M.N.i38.ch16
      M.N.i44.ch13
    }
    packet Pk4 id 8 group 1 {
      M.i36.ch11
      M.i43.ch7
      i39.ch9
      M.N.i44.ch7
      M.i43.ch11
      M.N.i44.ch6
    }
    packet Pk5 group 1 {
      M.N.i38.ch3
      M.N.i44.ch0
      M.i36.ch14
      i42.ch2
      M.i37.ch2
      M.N.i38.ch0
    }
    packet Pk6 group 3 {
      M.N.i38.ch12
      M.i36.ch8
      M.N.i44.ch10
      i39.ch11
      M.N.i44.ch9
      i39.ch6
    }
    packet Pk7 group 2 {
      M.N.i38.ch4
      M.N.i38.ch15
      M.i43.ch4
      M.i40.ch4
      i39.ch0
      M.i36.ch3
    }
    packet Pk8 id 16 group 2 {
      M.i36.ch2
      M.i43.ch16
      M.i41.ch0
      M.N.i44.ch8
      M.i37.ch3
      M.i36.ch7
    }
    packet Pk9 id 18 group 1 {
      M.N.i38.ch1
      M.N.i44.ch14
      M.N.i38.ch14
      M.i43.ch12
      M.N.i38.ch13
      M.N.i44.ch11
    }
    packet Pk10 group 2 {
      M.i37.ch4
      i39.ch16
      M.i43.ch8
      M.i36.ch12
      M.N.i44.ch5
      M.i43.ch10
    }
    packet Pk11 id 22 group 3 {
      i39.ch4
      M.i37.ch0
      M.i43.ch5
      M.i36.ch4
      M.N.i38.ch10
      M.i36.ch0
    }
  } omit {
    M.N.i38.ch9
    M.i36.ch15
    M.N.i44.ch15
    M.i40.ch1
    M.N.i44.ch4
    M.i37.ch1
    M.i40.ch0
    M.i43.ch13
    M.i43.ch9
    i39.ch12
    M.N.i44.ch1
    M.N.i38.ch6
    M.i41.ch2
    i39.ch10
    M.N.i38.ch5
    M.i43.ch6
    i42.ch0
    M.i36.ch9
    i39.ch8
    i42.ch1
    M.N.i38.ch11
    M.i43.ch1
    M.N.i44.ch16
    M.N.i44.ch3
    M.N.i38.ch2
    M.i40.ch2
    M.i43.ch14
    M.i41.ch1
    M.N.i38.ch8
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      M.N.i38.ch12
    }
    packet Pk1 group 2 {
      M.i43.ch14
    }
    packet Pk2 group 3 {
      M.N.i38.ch7
    }
    packet Pk3 group 0 {
      i42.ch0
      i42.ch0
    }
    packet Pk4 group 2 {
      M.i43.ch2
    }
    packet Pk5 id 10 group 1 {
      i39.ch5
    }
    packet Pk6 group 1 {
      M.i41.ch2
    }
    packet Pk7 id 14 group 2 {
      M.i36.ch12
    }
    packet Pk8 group 0 {
      M.N.i38.ch4
      M.N.i38.ch4
    }
    packet Pk9 id 18 group 1 {
      M.i36.ch0
    }
    packet Pk10 group 3 {
      M.i40.ch2
      M.i40.ch2
    }
    packet Pk11 id 22 group 1 {
      M.i40.ch3
    }
    packet Pk12 group 1 {
      M.i43.ch9
      M.i43.ch9
    }
    packet Pk13 id 26 group 0 {
      M.i43.ch16
    }
    packet Pk14 group 3 {
      M.i41.ch1
    }
    packet Pk15 group 2 {
      M.i43.ch8
    }
    packet Pk16 group 2 {
      M.N.i38.ch3
    }
    packet Pk17 group 0 {
      M.N.i44.ch4
      M.N.i44.ch4
    }
    packet Pk18 group 3 {
      M.N.i44.ch1
    }
    packet Pk19 id 38 group 2 {
      i39.ch3
    }
    packet Pk20 group 3 {
      M.i43.ch13
    }
    packet Pk21 group 1 {
      M.N.i44.ch14
    }
    packet Pk22 group 0 {
      M.N.i38.ch14
    }
    packet Pk23 group 1 {
      M.i36.ch5
    }
    packet Pk24 group 3 {
      M.i43.ch4
    }
    packet Pk25 group 0 {
      M.i36.ch16
    }
    packet Pk26 group 3 {
      
    }
    packet Pk27 id 54 group 2 {
      
    }
    packet Pk28 group 1 {
      
    }
    packet Pk29 id 58 group 2 {
      
    }
    packet Pk30 group 0 {
      
    }
    packet Pk31 group 3 {
      
    }
    packet Pk32 id 64 group 2 {
      
    }
  } omit {
    M.N.i38.ch2
    M.N.i38.ch10
    M.N.i44.ch12
    M.N.i44.ch6
    M.i36.ch8
    M.i36.ch9
    M.N.i44.ch0
    M.N.i38.ch9
    M.i36.ch15
    M.i36.ch3
    M.N.i38.ch15
    M.N.i38.ch13
    i39.ch15
    M.i37.ch1
    M.N.i38.ch16
    i39.ch10
    M.i37.ch2
    M.i36.ch2
    M.i36.ch10
    i39.ch14
    i39.ch9
    M.i36.ch1
    i42.ch1
    i39.ch1
    M.i43.ch1
    M.N.i44.ch9
    i39.ch8
    i39.ch2
    M.i43.ch7
    M.i41.ch0
    M.N.i44.ch16
    M.i37.ch3
    M.i36.ch13
    M.N.i38.ch5
    M.N.i44.ch15
    M.N.i38.ch8
    i39.ch11
    M.N.i44.ch11
    i42.ch2
    M.i43.ch10
    M.N.i44.ch8
    M.N.i44.ch10
    i39.ch0
    M.i36.ch7
    i39.ch7
    M.N.i38.ch11
    M.i43.ch11
    i39.ch4
    M.i37.ch0
    M.N.i44.ch5
    i39.ch16
    M.i37.ch4
    M.i43.ch12
    M.i36.ch6
    M.N.i44.ch2
    M.i43.ch6
    M.N.i44.ch3
    M.i36.ch11
    M.i40.ch1
    M.i36.ch4
    M.N.i38.ch0
    M.i40.ch0
    M.N.i44.ch7
    M.i43.ch3
    M.i43.ch5
    M.i43.ch15
    i39.ch13
    M.N.i38.ch1
    i39.ch12
    M.N.i38.ch6
    M.i43.ch0
    M.i36.ch14
    M.N.i44.ch13
    i39.ch6
    M.i40.ch4
  }
}
}
module M {
topology Top51 {
  instance M.N.i38
  instance M.i41
  instance M.i40
  instance M.i36
  instance M.i43
  instance M.i37
  instance i42
  instance i39
  import M.Top46
  instance M.N.i44
  connections G0 {
    i42.po12[0] -> M.i41.x2i2
    M.i36.po4 -> M.i43.x1i2[0]
    M.i41.x2o3 -> M.N.i44.pi4
    i39.po7 -> M.N.i38.pi12[0]
    M.N.i38.po17 -> M.i41.x0i2
    M.N.i44.po8[0] -> i39.pi27[0]
    M.N.i38.po25 -> M.i40.pi3[0]
    M.N.i38.po8 -> M.N.i44.pi4[2]
    M.i37.po2[0] -> M.N.i38.pi5[0]
    i42.po14[0] -> i39.pi29[0]
    i42.po4 -> M.i41.pi10
    M.N.i44.po16[0] -> i39.pi5
    M.N.i38.po19[0] -> i42.x2i2
    M.N.i38.po7[0] -> i42.x2i1
    i42.po0 -> M.i37.pi0
    M.i41.po1 -> i39.pi20
  }
  connections G1 {
    M.N.i44.x0o1 -> M.N.i44.pi32[4]
    i42.po1[0] -> M.N.i44.pi26
  }
}
}
module K {
deployment topology Top52 {
  instance i39
  instance M.i36
  instance M.N.i44
  instance i42
  instance M.i40
  instance M.i43
  instance M.N.i38
  instance M.i37
  instance M.i41
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  text event connections instance Fx.txtLog
  connections G0 {

  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      M.N.i44.ch0
      M.N.i38.ch2
      M.i43.ch0
      M.N.i44.ch10
    }
    packet Pk1 group 3 {
      i39.ch12
      M.i37.ch2
      M.N.i44.ch2
      M.i43.ch11
    }
    packet Pk2 group 2 {
      i39.ch11
      M.i37.ch1
      i39.ch2
      M.i37.ch0
    }
    packet Pk3 id 6 group 2 {
      M.N.i44.ch11
      M.i36.ch1
      i39.ch6
      M.N.i44.ch16
    }
    packet Pk4 id 8 group 3 {
      M.N.i38.ch16
      M.i37.ch3
      i39.ch1
      M.N.i38.ch7
    }
    packet Pk5 id 10 group 1 {
      M.N.i44.ch13
      M.i41.ch2
      M.i43.ch10
      i39.ch13
    }
    packet Pk6 group 2 {
      M.N.i38.ch8
      M.N.i44.ch6
      M.i40.ch2
      i39.ch7
    }
    packet Pk7 id 14 group 3 {
      M.i37.ch4
      M.N.i44.ch14
      M.i36.ch2
      M.i43.ch4
    }
    packet Pk8 group 3 {
      M.i36.ch12
      i39.ch4
      M.i43.ch1
      i39.ch0
    }
    packet Pk9 id 18 group 1 {
      M.i36.ch16
      M.N.i44.ch15
      M.i36.ch14
      M.i43.ch16
    }
    packet Pk10 group 3 {
      i39.ch10
      M.i36.ch3
      M.i36.ch5
      M.i36.ch7
    }
    packet Pk11 id 22 group 0 {
      M.i43.ch15
      i39.ch5
      M.N.i38.ch11
    }
    packet Pk12 group 1 {
      M.N.i38.ch12
      M.i43.ch12
      i42.ch1
      i42.ch1
    }
    packet Pk13 id 26 group 1 {
      i39.ch14
      M.i43.ch14
      M.i43.ch8
    }
    packet Pk14 id 28 group 2 {
      M.N.i38.ch3
      M.i41.ch1
      M.i36.ch13
    }
    packet Pk15 id 30 group 3 {
      M.i36.ch9
      M.i36.ch4
      i39.ch9
      i39.ch9
    }
    packet Pk16 id 32 group 1 {
      M.i43.ch5
      i42.ch0
      M.i43.ch7
    }
  } omit {
    M.N.i38.ch9
    M.N.i44.ch9
    M.i43.ch13
    M.N.i44.ch12
    M.i36.ch15
    M.N.i44.ch4
    M.i36.ch11
    M.N.i38.ch15
    M.i36.ch0
    M.i36.ch10
    M.i40.ch3
    M.N.i44.ch3
    M.i40.ch1
    M.N.i44.ch5
    i39.ch15
    i42.ch2
    M.i43.ch2
    M.i43.ch3
    i39.ch16
    M.i40.ch4
    M.N.i44.ch1
    M.i36.ch8
    M.N.i38.ch13
    M.N.i38.ch6
    M.N.i38.ch1
    M.i40.ch0
    M.N.i38.ch0
    M.i41.ch0
    M.N.i44.ch7
    i39.ch3
    M.i43.ch9
    M.N.i38.ch14
    M.N.i38.ch5
    M.N.i44.ch8
    M.N.i38.ch10
    i39.ch8
    M.i43.ch6
    M.N.i38.ch4
    M.i36.ch6
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      M.i40.ch3
      M.N.i38.ch2
      M.i43.ch2
      M.i36.ch8
      M.N.i38.ch7
      M.N.i38.ch8
      M.i36.ch11
      M.i36.ch0
      M.N.i44.ch2
      i39.ch9
      M.i41.ch2
      M.N.i44.ch6
    }
  } omit {
    M.i43.ch3
    M.N.i44.ch0
    M.i43.ch5
    M.N.i38.ch0
    M.N.i38.ch5
    M.i43.ch13
    M.i36.ch6
    M.i36.ch4
    M.i43.ch7
    i39.ch13
    i39.ch0
    M.i40.ch1
    i39.ch15
    M.N.i44.ch10
    M.i43.ch12
    M.N.i44.ch16
    M.N.i38.ch9
    M.N.i44.ch8
    M.i43.ch14
    M.N.i38.ch10
    M.i40.ch0
    M.i36.ch3
    i39.ch5
    M.N.i38.ch13
    i39.ch16
    i39.ch8
    M.i40.ch2
    M.i43.ch8
    M.i43.ch6
    i39.ch3
    M.i36.ch9
    i42.ch2
    M.N.i38.ch6
    M.N.i44.ch13
    M.i43.ch15
    M.N.i44.ch14
    M.N.i38.ch4
    M.i41.ch0
    M.N.i44.ch11
    M.i43.ch16
    M.N.i44.ch5
    M.N.i44.ch12
    i39.ch6
    M.N.i38.ch11
    M.i43.ch9
    M.i40.ch4
    M.N.i38.ch3
    i42.ch1
    M.N.i38.ch12
    M.N.i38.ch14
    M.N.i44.ch7
    i39.ch14
    i39.ch4
    M.N.i44.ch1
    M.i37.ch2
    M.i36.ch16
    M.i43.ch10
    M.i37.ch0
    M.i43.ch4
    i42.ch0
    M.i36.ch15
    M.N.i38.ch1
    i39.ch11
    M.N.i44.ch9
    M.N.i38.ch15
    M.N.i44.ch4
    M.i43.ch11
    i39.ch2
    M.i41.ch1
    M.i37.ch1
    M.i36.ch13
    M.i36.ch1
    M.i37.ch4
    i39.ch7
    M.N.i38.ch16
    M.N.i44.ch15
    M.i36.ch10
    M.i36.ch2
    i39.ch1
    M.i37.ch3
    M.i43.ch0
    M.i36.ch14
    i39.ch10
    M.i36.ch12
    M.i36.ch5
    i39.ch12
    M.N.i44.ch3
    M.i43.ch1
    M.i36.ch7
  }
}
}
deployment topology Top53 {
  instance i39
  instance M.i37
  instance M.i40
  import M.Top51
  instance M.i41
  instance M.N.i44
  instance M.i43
  instance M.i36
  instance M.N.i38
  import M.Top46
  instance i42
  connections G0 {
    M.i40.po4 -> M.i40.pi3
    i42.x2o4 -> M.N.i44.x0i2
    M.i37.po2 -> M.N.i38.pi26[4]
    i39.po21[0] -> i39.pi32[2]
    i42.po4 -> M.i40.pi3
    M.N.i38.po10 -> M.N.i44.pi33[0]
    i42.x2o3 -> M.N.i38.pi14
    M.i43.po5 -> M.N.i44.pi33
    i39.po19[0] -> i42.x0i2
    M.i37.po4[0] -> i42.pi10[5]
    M.N.i44.po19 -> i39.pi14
    M.i43.po8 -> M.N.i38.pi0[4]
    M.N.i44.x0o3[0] -> M.N.i44.pi0[5]
    M.i41.po8[0] -> M.N.i44.pi0[1]
    M.N.i38.po7 -> i42.pi10[0]
    i39.po8 -> M.N.i38.pi24[0]
    M.i43.x1o4 -> M.i40.pi3[0]
    M.i41.po14[0] -> i39.pi29[0]
    i39.po9[0] -> i39.pi0
    M.N.i38.x0o0[0] -> M.i43.x1i2[0]
    M.i41.x2o4 -> M.N.i44.x0i2
    M.N.i44.po18[0] -> M.N.i38.pi32
    M.N.i44.po10 -> M.i36.pi6
    M.i36.po2[0] -> M.N.i44.pi27
    M.N.i44.po11 -> i39.pi14
    i42.po4 -> M.N.i44.pi31[0]
    M.i36.po4 -> M.i41.pi10
    M.N.i44.po30 -> i39.pi24
    M.N.i44.po7 -> M.N.i38.pi22[2]
    M.i43.po14 -> M.N.i38.pi20
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.N.i38.ch2
      M.N.i44.ch0
      M.N.i38.ch2
    }
    packet Pk1 group 0 {
      M.N.i38.ch4
      M.N.i38.ch15
    }
    packet Pk2 id 4 group 2 {
      M.N.i44.ch10
    }
    packet Pk3 id 6 group 0 {
      M.N.i44.ch11
    }
    packet Pk4 group 0 {
      M.i43.ch14
      M.i43.ch14
    }
  } omit {
    M.N.i38.ch9
    M.i41.ch0
    M.i37.ch3
    M.i43.ch15
    M.i40.ch0
    M.i36.ch2
    M.i36.ch16
    M.i40.ch4
    M.i37.ch1
    M.N.i44.ch4
    M.i36.ch15
    M.N.i44.ch15
    M.i40.ch2
    M.N.i44.ch14
    M.N.i44.ch5
    M.N.i38.ch3
    M.i36.ch1
    i39.ch2
    i39.ch9
    M.i43.ch16
    M.i37.ch4
    M.N.i38.ch8
    M.i37.ch2
    M.i36.ch4
    M.i36.ch8
    i39.ch16
    M.i43.ch11
    i39.ch7
    M.i43.ch10
    i39.ch6
    M.i43.ch13
    i39.ch8
    M.N.i38.ch7
    M.i43.ch12
    M.i36.ch11
    M.i37.ch0
    M.N.i38.ch12
    i42.ch1
    i39.ch5
    M.i43.ch8
    M.i36.ch12
    i39.ch12
    M.N.i38.ch10
    M.N.i44.ch2
    M.N.i38.ch13
    i39.ch13
    M.i36.ch6
    M.N.i44.ch9
    i39.ch3
    M.N.i38.ch5
    M.i43.ch3
    M.i36.ch14
    M.N.i44.ch8
    i42.ch0
    M.N.i38.ch16
    M.i43.ch7
    i39.ch10
    i39.ch15
    M.i36.ch5
    M.i43.ch4
    i39.ch14
    M.N.i44.ch1
    M.N.i44.ch3
    i42.ch2
    M.N.i38.ch14
    M.i43.ch5
    i39.ch11
    M.N.i38.ch11
    M.i36.ch0
    M.i36.ch7
    M.N.i38.ch6
    M.N.i44.ch13
    M.i40.ch3
    M.i43.ch0
    M.i43.ch1
    M.i36.ch13
    M.i43.ch6
    M.N.i38.ch1
    M.i36.ch9
    M.N.i44.ch16
    M.i43.ch9
    i39.ch1
    M.N.i38.ch0
    M.i36.ch10
    M.i36.ch3
    M.i40.ch1
    M.i43.ch2
    M.N.i44.ch7
    M.i41.ch1
    i39.ch0
    M.N.i44.ch6
    M.i41.ch2
    M.N.i44.ch12
    i39.ch4
  }
}
