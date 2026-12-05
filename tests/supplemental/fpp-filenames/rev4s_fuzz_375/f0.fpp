constant c1 = [0, 1]
module M {
type T3 = U8
}
module M {
struct S5 { f7: [1] I8, f4: [2] U8, f9: F64, f1: I64, f3: U16, f16: U64, f15: U32, f11: I32, f14: I32, f13: F64, f2: U8, f8: F64, f0: U64, f10: M.N.A4, f6: I8, f12: U8, f5: U32 }
}
dictionary struct S7 { f1: [2] I64, f0: M.T3, f2: I16, f3: U16 }
module M {
dictionary struct AaS8 { f0: I32, f1: U64 } default { f1 = 3, f0 = 4 }
}
module K {
dictionary enum E13: U8 { K0, K1, K2, K3, K4 }
}
module M {
port P15(a0: U64, ref a1: M.S5)
}
state machine SM19 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial do { a1, a0 } enter S0
  choice C0 { if g1 do { a0 } enter C1 else enter C2 }
  choice C1 { if g0 enter C2 else enter C2 }
  choice C2 { if g1 enter C3 else do { a0, a0 } enter S1 }
  choice C3 { if g1 enter C4 else do { a0 } enter S2 }
  choice C4 { if g1 do { a0 } enter S0 else enter S6 }
  state S0 { on s4 enter S1
    on s1 do { a0 }
    on s3 enter C3
    initial enter Sub0
    state Sub0 }
  state S1 { on s4 enter S2
    on s2 do { a0 } enter C3
    on s1 if g1 enter S2
    on s0 enter C4
    on s3 do { a1 } }
  state S2 { on s4 enter S3 }
  state S3 { on s3 enter S4
    on s0 do { a0, a0 } enter C3
    on s1 if g1 enter S4
    on s2 enter S5 }
  state S4 { on s4 enter S5 }
  state S5 { on s1 enter S6
    on s4 if g1 do { a1 } enter C1 }
  state S6 { on s1 do { a0 } enter S7
    on s4 do { a1 }
    on s0 enter S6
    on s2 enter S6 }
  state S7 { on s1 do { a0, a0 } enter S8 }
  state S8 { on s0 do { a1, a1 } enter C0 }
}
instance i25: M.C20 base id 0x30000 queue size 10 stack size 1024 priority 5
module K {
instance i28: M.N.C22 base id 0x60000
}
instance i29: M.C20 base id 0x70000 queue size 10 stack size 1024 priority 5
module M {
module N {
instance i31: M.C20 base id 0x90000 queue size 10 stack size 1024 priority 5
}
}
instance i34: M.C20 base id 0xC0000 queue size 10 stack size 1024 priority 5
module K {
instance i35: M.C20 base id 0xD0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i36: M.C20 base id 0xE0000 queue size 10 stack size 1024 priority 5
}
instance i39: M.C21 base id 0x110000 queue size 10
instance i40: M.C20 base id 0x120000 queue size 10 stack size 1024 priority 5
module M {
instance i43: M.C21 base id 0x150000 queue size 10
}
module M {
instance i44: M.N.C22 base id 0x160000
}
instance i45: M.N.C22 base id 0x170000
module K {
instance i47: M.C21 base id 0x190000 queue size 10
}
instance i48: M.C21 base id 0x1A0000 queue size 10
module M {
instance i49: M.C21 base id 0x1B0000 queue size 10
}
instance i50: M.C20 base id 0x1C0000 queue size 10 stack size 1024 priority 5
module M {
deployment topology Top57 {
  instance i32
  instance i24
  instance i45
  instance K.i28
  instance i48
  instance M.i33
  instance i52
  connections G0 {
    unmatched i45.po4 -> i48.pi9
    i52.po1 -> i48.pi32
    unmatched K.i28.po5[0] -> K.i28.pi0
    i32.po3 -> i48.pi21[0]
    i32.po2 -> i48.pi17
    unmatched i48.po19 -> i48.pi24[0]
    unmatched M.i33.po1 -> i48.pi21
    unmatched i32.po4 -> i48.pi29
    K.i28.po2[0] -> i48.pi17
    unmatched i24.po1[0] -> i48.pi21
    unmatched i45.po5[0] -> M.i33.pi0[0]
    i48.po6[0] -> K.i28.pi0[1]
    i45.po3 -> i48.pi32[5]
    unmatched i48.po8 -> i48.pi32
    K.i28.po4[0] -> i48.pi17[5]
    unmatched i48.po6[1] -> i24.pi0
    i32.po5 -> i48.pi20[1]
  }
  connections G1 {

  }
  connections G2 {
    i48.po15 -> i48.pi28
    i32.po1 -> i24.pi0[0]
  }
  connections G3 {
    unmatched i32.po1 -> i48.pi24[0]
    unmatched i32.po1[2] -> K.i28.pi0[1]
  }
  connections G4 {
    unmatched i48.po8 -> i48.pi9[0]
    unmatched i32.po1 -> i48.pi22[0]
    unmatched i45.po3 -> i48.pi29
    i48.po10[0] -> i45.pi6
    unmatched i45.po3 -> i48.pi31[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.i33.ch2
      i24.ch5
      i24.ch1
      i32.ch2
      M.i33.ch4
    }
    packet Pk1 id 2 group 1 {
      i45.ch2
      K.i28.ch1
      K.i28.ch3
      M.i33.ch6
      i45.ch4
    }
    packet Pk2 group 0 {
      M.i33.ch5
      i52.ch6
      i24.ch3
      i24.ch0
      i52.ch1
    }
    packet Pk3 id 6 group 3 {
      i32.ch4
      i45.ch3
      i52.ch3
      K.i28.ch4
      i24.ch4
      i24.ch4
    }
    packet Pk4 id 8 group 1 {
      M.i33.ch0
      i45.ch1
      K.i28.ch0
      i32.ch3
      i45.ch0
    }
    packet Pk5 group 2 {
      K.i28.ch2
      i32.ch1
      i52.ch2
      M.i33.ch1
      i48.ch0
    }
    packet Pk6 group 2 {
      i24.ch6
      i32.ch0
      i52.ch0
      i52.ch5
    }
  } omit {
    i24.ch2
    i52.ch4
    M.i33.ch3
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      
    }
    packet Pk1 id 2 group 2 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 id 6 group 1 {
      
    }
    packet Pk4 id 8 group 0 {
      
    }
    packet Pk5 group 2 {
      
    }
    packet Pk6 group 2 {
      
    }
  } omit {
    K.i28.ch3
    i24.ch3
    i52.ch2
    i32.ch1
    i45.ch4
    i48.ch0
    K.i28.ch2
    i32.ch2
    i45.ch1
    M.i33.ch0
    M.i33.ch2
    i52.ch1
    K.i28.ch4
    M.i33.ch5
    i45.ch0
    K.i28.ch1
    i52.ch6
    i52.ch0
    i24.ch5
    i32.ch3
    K.i28.ch0
    M.i33.ch1
    M.i33.ch4
    i52.ch5
    M.i33.ch6
    i52.ch4
    i45.ch2
    i32.ch4
    i45.ch3
    i24.ch2
    M.i33.ch3
    i52.ch3
    i24.ch6
    i24.ch0
    i32.ch0
    i24.ch4
    i24.ch1
  }
}
}
