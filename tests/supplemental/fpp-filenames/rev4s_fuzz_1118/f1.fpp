module M {
module N {
dictionary enum E3: I32 { K0, K1, K2, K3, K4 }
}
}
module M {
dictionary struct S4 { f3: [3] bool, f6: I16, f29: M.T2, f11: I16, f7: U32, f30: U32, f5: string, f4: bool, f9: F64, f24: U64, f28: F32, f22: [3] I16, f17: AaS1, f1: M.N.E3, f14: [3] F64, f26: F64, f16: F32, f23: string, f12: [1] U8, f8: I8, f20: I16, f27: U16, f18: [1] AaS1, f10: F64, f21: [1] AaS1, f25: U32, f15: [1] I8, f32: F32, f0: U16, f19: [2] M.N.E3, f31: U8, f2: M.N.E3, f13: M.T2 }
}
module K {
dictionary constant c9 = 7
}
module M {
module N {
type T10 = M.T2
}
}
module K {
dictionary struct BBS11 { f27: I64, f1: AaS1, f29: I64, f18: I32, f4: I64, f21: U64, f0: U64, f9: M.A6, f24: F32, f5: [3] U8, f13: I64, f14: I8, f10: I64, f30: F32, f32: F64, f6: [3] U32, f31: M.S4, f15: M.A6, f33: M.T2, f25: F32, f22: U16, f3: [1] M.S4, f16: U16, f20: AaS1, f2: U32, f7: F64, f17: [2] I32, f28: U16, f19: F64, f11: F64, f26: F64, f23: M.A6, f12: I8, f8: M.A6 }
}
dictionary constant c21 = 86
module M {
port P22(a0: F32)
}
state machine SM28 {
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
  choice C0 { if g0 enter C1 else enter S0 }
  choice C1 { if g0 enter C2 else enter C5 }
  choice C2 { if g0 enter C3 else do { a1 } enter C3 }
  choice C3 { if g0 do { a1 } enter C4 else enter S0 }
  choice C4 { if g0 do { a0 } enter C5 else enter C5 }
  choice C5 { if g0 do { a1, a1 } enter S0 else do { a1, a2 } enter S0 }
  state S0 { on s7 do { a0, a1 } enter C0
    on s0 do { a2 }
    on s2 if g0 enter S0
    on s3 do { a0 } }
}
module M {
module N {
active component C36 {
  event port eventOut
  param get port prmGetOut
  sync product recv port productRecvIn
  param set port prmSetOut
  command reg port cmdRegOut
  product request port productRequestOut
  telemetry port tlmOut
  product send port productSendOut
  time get port timeGetOut
  text event port textEventOut
  command recv port cmdIn
  command resp port cmdResponseOut
  product get port productGetOut
  sync input port pi0: [3] M.P26
  output port po1: [3] M.N.P25
  async input port pi2: [3] M.P26
  output port po3: [6] M.P23
  output port po4: [3] M.P23
  output port po5: M.P23
  guarded input port pi6: [3] M.N.P25
  telemetry ch0: I16 id 0x0 update on change
  telemetry ch1: I32
  telemetry ch2: I32 id 0x6
  telemetry ch3: I64 id 0x9 update on change
  telemetry ch4: F64 id 0xC update on change
  event ev0(a0: F32) severity diagnostic id 0x0 format "e {}"
  event ev1(a0: U32) severity warning low id 0x3 format "e {}"
  event ev2(a0: S7) severity activity high format "e {}"
  event ev3(a0: I16, a1: I16) severity warning low format "e {} {}"
  event ev4(a0: M.A16) severity activity high id 0xC format "e {}"
  event ev5(a0: M.N.E3, a1: bool) severity activity high format "e {} {}"
  event ev6(a0: M.A5, a1: AaS1) severity warning low id 0x12 format "e {} {}"
  guarded command cmd0(a0: M.T2)
  sync command cmd1(a0: I8)
  guarded command cmd2()
  guarded command cmd3(a0: M.N.T10)
  sync command cmd4(a0: M.A16, a1: M.A16)
  param prm0: F32 default 1 id 0x0
  param prm1: I8 default 1
  param prm2: I8 default 1 id 0x6
  param prm3: F64 default 1 id 0x9
  param prm4: I16 default 1
  param prm5: I8 default 1
  param prm6: U32 default 1 id 0x12
  param prm7: F64 default 1
  param prm8: U16 default 1 id 0x18
  param prm9: I32 default 1
  param prm10: U16 default 1
  param prm11: U32 default 1 id 0x21
  param prm12: I32 default 1 id 0x24
  param prm13: I32 default 1 id 0x27
  param prm14: I16 default 1 id 0x2A
  param prm15: U32 default 1 id 0x2D
  param prm16: U64 default 1
  product record rec0: M.N.T10
  product record rec1: I16 array id 0x3
  product record rec2: M.T15
  product record rec3: I8 id 0x9
  product record rec4: K.BBS11 array
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4 id 0xC
  internal port ip0(a0: M.S4, a1: M.A6)
  state machine instance smi0: SM28
}
}
}
instance i37: M.BBC34 base id 0x10000 queue size 10
module M {
module N {
instance i40: M.C35 base id 0x40000
}
}
module M {
instance i42: M.C35 base id 0x60000
}
module M {
module N {
instance Aai45: M.N.C36 base id 0x90000 queue size 10 stack size 1024 priority 5
}
}
module M {
deployment topology Top46 {
  instance i37
  instance M.BBi38
  instance M.N.Aai45
  instance M.N.i40
  connections G0 {
    M.N.Aai45.po4 -> M.N.i40.pi7[0]
    M.N.Aai45.po1 -> i37.x0i1[0]
    i37.po0 -> M.N.i40.x2i1
    M.N.Aai45.po3 -> i37.x0i2
    M.BBi38.po4 -> M.N.i40.pi5[1]
    M.BBi38.po5 -> M.N.i40.x2i2
    M.N.i40.po8 -> M.N.i40.pi15[0]
    M.N.Aai45.po3 -> M.N.i40.pi5
    M.N.Aai45.po4 -> M.N.i40.pi5
    i37.x0o0[0] -> M.N.Aai45.pi2
    M.N.Aai45.po3 -> i37.x0i2[0]
    M.N.Aai45.po4[2] -> M.N.i40.pi7
    M.BBi38.po1 -> i37.x0i1
    M.N.i40.po2[0] -> M.N.i40.x2i5
    M.BBi38.po3 -> M.N.i40.pi5
    M.BBi38.po3[1] -> M.N.i40.x2i2
    M.BBi38.po4 -> M.N.i40.pi5[1]
  }
  connections G1 {
    M.BBi38.po3 -> M.N.i40.pi4[0]
    M.N.i40.po16 -> M.N.i40.pi10
    M.N.Aai45.po5 -> M.N.i40.pi4
    M.N.i40.po3[0] -> M.N.i40.pi13[2]
    M.N.Aai45.po1[1] -> i37.x1i0[0]
    M.N.i40.po8[1] -> M.N.i40.x2i6[0]
    M.N.i40.x2o3[0] -> M.N.i40.x2i6[0]
    i37.po0 -> M.N.i40.x2i0
    M.N.Aai45.po1[2] -> M.BBi38.pi6[1]
    M.N.i40.po3 -> i37.x1i0
    M.N.i40.po6 -> M.BBi38.pi0
    i37.po4[0] -> M.N.i40.pi4
    M.N.i40.po2[1] -> i37.pi1
    M.N.i40.po11 -> M.N.i40.x2i0
  }
  connections G2 {
    M.N.i40.po0[0] -> i37.pi1
    M.N.Aai45.po3[3] -> M.N.i40.pi5[0]
    M.BBi38.po3[3] -> M.N.i40.pi7[0]
    M.N.i40.po14 -> M.BBi38.pi0[1]
    i37.x0o0 -> M.N.i40.x2i0
    M.BBi38.po1 -> i37.x1i0[0]
    M.BBi38.po3 -> M.N.i40.x2i2
    i37.po7 -> M.N.Aai45.pi0
    M.BBi38.po3 -> i37.x0i2[0]
    i37.po6 -> M.BBi38.pi0
    M.N.i40.x2o4 -> i37.x0i3[0]
  }
  connections G3 {
    i37.po4 -> M.N.i40.pi7
    M.N.i40.po14[1] -> M.BBi38.pi2
    M.N.i40.po9 -> M.N.i40.pi12[0]
    i37.po5 -> i37.x0i2
    i37.x1o3[0] -> M.N.i40.x2i2
  }
  connections G4 {
    M.N.i40.x2o4 -> M.N.i40.pi15[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.N.Aai45.ch2
      i37.ch0
      i37.ch1
      M.N.Aai45.ch1
      M.N.Aai45.ch4
      M.N.Aai45.ch3
      M.BBi38.ch0
      M.BBi38.ch1
      M.BBi38.ch3
      M.BBi38.ch4
      M.N.i40.ch0
    }
  } omit {
    M.N.Aai45.ch0
    M.N.i40.ch2
    M.N.i40.ch1
    M.BBi38.ch2
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 3 {
      M.N.Aai45.ch4
      M.N.Aai45.ch1
    }
    packet Pk1 id 2 group 3 {
      M.N.i40.ch1
      M.BBi38.ch1
      M.N.i40.ch1
    }
    packet Pk2 id 4 group 1 {
      M.BBi38.ch4
      M.BBi38.ch2
    }
    packet Pk3 group 3 {
      M.N.i40.ch2
      M.BBi38.ch3
    }
    packet Pk4 group 2 {
      M.N.Aai45.ch2
      M.N.Aai45.ch3
    }
    packet Pk5 group 2 {
      i37.ch1
    }
    packet Pk6 group 0 {
      M.N.i40.ch0
    }
  } omit {
    i37.ch0
    M.N.Aai45.ch0
    M.BBi38.ch0
  }
  telemetry packets PS2 {
    packet Pk0 group 1 {
      M.BBi38.ch0
    }
    packet Pk1 id 2 group 0 {
      M.N.Aai45.ch0
    }
    packet Pk2 group 2 {
      i37.ch1
    }
    packet Pk3 group 3 {
      i37.ch0
      i37.ch0
    }
    packet Pk4 id 8 group 1 {
      
    }
    packet Pk5 group 3 {
      i37.ch1
    }
    packet Pk6 id 12 group 3 {
      M.BBi38.ch0
    }
  } omit {
    M.N.i40.ch0
    M.BBi38.ch4
    M.BBi38.ch1
    M.N.Aai45.ch3
    M.BBi38.ch3
    M.N.Aai45.ch2
    M.N.i40.ch1
    M.N.Aai45.ch1
    M.N.i40.ch2
    M.BBi38.ch2
    M.N.Aai45.ch4
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 3 {
      M.N.Aai45.ch0
    }
    packet Pk1 id 2 group 3 {
      i37.ch1
    }
    packet Pk2 group 0 {
      M.BBi38.ch1
    }
    packet Pk3 id 6 group 0 {
      i37.ch0
    }
    packet Pk4 id 8 group 1 {
      
    }
    packet Pk5 group 3 {
      
    }
    packet Pk6 group 3 {
      
    }
  } omit {
    M.N.Aai45.ch2
    M.N.i40.ch0
    M.N.Aai45.ch1
    M.N.Aai45.ch4
    M.BBi38.ch3
    M.BBi38.ch2
    M.BBi38.ch4
    M.N.i40.ch2
    M.N.Aai45.ch3
    M.BBi38.ch0
    M.N.i40.ch1
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 2 {
      M.N.Aai45.ch4
    }
    packet Pk1 group 1 {
      M.BBi38.ch2
    }
    packet Pk2 group 1 {
      M.N.Aai45.ch3
    }
  } omit {
    M.N.Aai45.ch0
    i37.ch1
    M.N.Aai45.ch2
    M.BBi38.ch4
    M.BBi38.ch3
    M.BBi38.ch1
    M.N.i40.ch1
    M.BBi38.ch0
    M.N.i40.ch0
    M.N.Aai45.ch1
    M.N.i40.ch2
    i37.ch0
  }
}
}
module M {
topology Top48 {
  instance i44
  instance M.N.Aai45
  instance M.N.i40
  instance M.N.i41
  instance M.Aai43
}
}
