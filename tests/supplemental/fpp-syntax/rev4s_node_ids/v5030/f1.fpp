module M {
struct S3 { f11: I16, f16: U16, f10: [3] I8, f8: F32, f9: F64, f3: I8, f12: U64, f6: S2, f5: F64, f14: U16, f15: F32, f2: U16, f1: I8, f4: I32, f0: U32, f13: I32, f7: F64 }
}
dictionary struct S4 { f7: I64, f8: F64, f5: F32, f0: U8, f1: I32, f2: U8, f4: M.S1, f3: I32, f6: F32 }
module K {
array A5 = [8] U8
}
module M {
module N {
dictionary enum AaE6: I32 { K0, K1, K2, K3, K4, K5, K6 }
}
}
module M {
struct S7 { f7: U32, f8: U32, f4: M.S3, f0: I32, f1: [3] I64, f5: F32, f3: I64, f2: I32, f6: I64 }
}
module M {
module N {
dictionary struct S8 { f6: M.S7, f5: I16, f10: S4, f11: M.N.AaE6, f4: [3] U64, f3: S2, f2: M.S3, f7: S2, f1: M.N.AaE6, f0: M.S3, f8: K.A5, f9: I32 }
}
}
dictionary struct S10 { f2: F64, f4: string size 23, f5: I8, f0: I64, f3: U8, f1: [1] S4 }
module K {
array A12 = [3] U32
}
module M {
constant c15 = M.N.AaE6.K3
}
module M {
dictionary enum E16 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
dictionary array A17 = [2] M.S9
module M {
dictionary struct S18 { f8: I64, f4: U64, f2: [1] U8, f7: I32, f3: F32, f0: F32, f1: U8, f6: I64, f5: U64 }
}
module M {
constant c21 = [0, 1]
}
module M {
port P23(a0: S10, ref a1: U64)
}
module M {
port P24(a0: M.E16, a1: K.A5, a2: string size 4)
}
module K {
port P25(ref a0: string size 36)
}
module M {
queued component C31 {
  param set port prmSetOut
  product get port productGetOut
  command reg port cmdRegOut
  product request port productRequestOut
  product send port productSendOut
  text event port textEventOut
  event port eventOut
  sync product recv port productRecvIn
  param get port prmGetOut
  command recv port cmdIn
  telemetry port tlmOut
  command resp port cmdResponseOut
  time get port timeGetOut
  output port po0: M.P23
  output port po1: K.P25
  guarded input port pi2: [2] K.P25
  output port po3: [3] M.BBP22
  output port po4: [6] M.P23
  sync input port pi5: [6] M.BBP22
  output port po6: [1] M.BBP22
  guarded input port pi7: [2] M.P24
  async input port pi8: [3] M.P23
  telemetry ch0: I8
  telemetry ch1: U32
  telemetry ch2: K.A5 id 0x6
  telemetry ch3: I32 id 0x9
  telemetry ch4: M.N.S8 id 0xC update on change
  event ev0(a0: U8) severity diagnostic id 0x0 format "e {}"
  event ev1() severity warning low format "e"
  event ev2(a0: F64, a1: I8) severity warning low id 0x6 format "e {} {}"
  event ev3(a0: F32, a1: I8) severity warning low format "e {} {}"
  event ev4(a0: U16, a1: M.E16) severity warning low id 0xC format "e {} {}"
  event ev5(a0: S4) severity diagnostic format "e {}"
  event ev6(a0: K.A5, a1: M.S11) severity activity high format "e {} {}"
  event ev7(a0: F32) severity diagnostic format "e {}"
  event ev8(a0: I16) severity diagnostic id 0x18 format "e {}"
  async command cmd0()
  async command cmd1(a0: bool, a1: F64)
  guarded command cmd2(a0: A17)
  guarded command cmd3(a0: M.S7, a1: F64)
  guarded command cmd4(a0: M.N.AaE6)
  async command cmd5(a0: U16, a1: U64)
  sync command cmd6(a0: M.E16)
  guarded command cmd7()
  guarded command cmd8(a0: M.S3)
  param prm0: I8 default 1 id 0x0
  param prm1: U64 default 1
  param prm2: U16 default 1
  param prm3: I32 default 1
  param prm4: I64 default 1 id 0xC
  param prm5: U8 default 1
  param prm6: I64 default 1 id 0x12
  param prm7: F64 default 1 id 0x15
  param prm8: U16 default 1 id 0x18
  product record rec0: K.A12
  product record rec1: S10 id 0x3
  product record rec2: S10
  product record rec3: K.A12
  product record rec4: M.S18 id 0xC
  product container cont0
  internal port ip0()
  internal port ip1(a0: bool)
  internal port ip2()
  internal port ip3(a0: I8, a1: bool)
  internal port ip4(a0: M.S9)
}
}
module M {
instance i33: M.C32 base id 0x10000
}
module K {
instance i34: M.C31 base id 0x20000 queue size 10
}
module M {
deployment topology Top36 {
  instance M.i35
  instance K.i34
  instance M.i33
  connections G0 {
    K.i34.po3 -> K.i34.pi5
    K.i34.po3[1] -> K.i34.pi5[1]
    K.i34.po4 -> M.i35.pi8
    K.i34.po0[0] -> M.i35.pi8
    M.i35.po0[0] -> M.i35.pi8[1]
    M.i35.po4 -> M.i35.pi8[1]
    K.i34.po3[2] -> K.i34.pi5[3]
    M.i33.po0 -> K.i34.pi2[0]
  }
  connections G1 {
    M.i35.po4[1] -> M.i35.pi8
    M.i33.po3 -> K.i34.pi7
    M.i35.po1 -> K.i34.pi2
    M.i35.po4 -> K.i34.pi8[0]
    M.i33.po2 -> K.i34.pi5[1]
    K.i34.po1 -> K.i34.pi2
    M.i33.po3 -> K.i34.pi7
  }
  connections G2 {
    M.i33.po2[1] -> M.i35.pi5[4]
    M.i35.po6[0] -> K.i34.pi5
    M.i33.po3 -> M.i35.pi7
    M.i33.po0 -> M.i33.pi1
    M.i35.po3 -> M.i35.pi5[3]
    M.i35.po4 -> K.i34.pi8
    M.i35.po4[4] -> M.i35.pi8[0]
    K.i34.po6[0] -> K.i34.pi5
    M.i33.po3[3] -> M.i35.pi7
    M.i33.po0 -> K.i34.pi2[0]
    M.i33.po0[3] -> K.i34.pi2
    M.i35.po3 -> K.i34.pi5[0]
    M.i33.po3[4] -> M.i35.pi7
    M.i35.po3 -> K.i34.pi5[1]
    M.i33.po3[5] -> M.i35.pi7
    M.i33.po0 -> K.i34.pi2
  }
  connections G3 {
    K.i34.po4[1] -> M.i35.pi8
  }
  connections G4 {
    M.i33.po0[5] -> M.i35.pi2[1]
    M.i35.po4 -> K.i34.pi8
  }
  connections G5 {
    K.i34.po4[2] -> M.i35.pi8
    K.i34.po4 -> M.i35.pi8[2]
  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      M.i35.ch2
      M.i35.ch2
    }
    packet Pk1 group 3 {
      M.i35.ch3
    }
    packet Pk2 id 4 group 1 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 id 8 group 2 {
      
    }
    packet Pk5 id 10 group 3 {
      
    }
  } omit {
    M.i35.ch1
    M.i35.ch0
    K.i34.ch4
    K.i34.ch0
    K.i34.ch2
    K.i34.ch3
    M.i33.ch0
    K.i34.ch1
    M.i35.ch4
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      M.i35.ch2
    }
    packet Pk1 group 2 {
      
    }
    packet Pk2 id 4 group 2 {
      
    }
    packet Pk3 group 1 {
      
    }
    packet Pk4 id 8 group 0 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 id 12 group 2 {
      
    }
    packet Pk7 group 0 {
      
    }
    packet Pk8 group 1 {
      M.i35.ch2
    }
  } omit {
    M.i35.ch1
    K.i34.ch3
    M.i35.ch0
    M.i33.ch0
    K.i34.ch1
    M.i35.ch3
    K.i34.ch4
    K.i34.ch0
    M.i35.ch4
    K.i34.ch2
  }
}
}
