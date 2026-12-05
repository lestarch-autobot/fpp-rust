module M {
dictionary enum E2: I32 { K0, K1, K2 }
}
module M {
queued component C16 {
  command recv port cmdIn
  param get port prmGetOut
  param set port prmSetOut
  command resp port cmdResponseOut
  event port eventOut
  product get port productGetOut
  product send port productSendOut
  sync product recv port productRecvIn
  product request port productRequestOut
  telemetry port tlmOut
  command reg port cmdRegOut
  time get port timeGetOut
  text event port textEventOut
  guarded input port pi0: [6] M.N.P9
  output port po1: M.N.P9
  guarded input port pi2: [6] M.N.P9
  guarded input port pi3: [1] M.N.P9
  output port po4: [3] M.N.P9
  sync input port pi5: [6] M.N.P9
  async input port pi6: [6] M.N.P9
  output port po7: [3] M.N.P9
  output port po8: [6] M.N.P9
  async input port pi9: [3] M.N.P9
  output port po10: [3] M.N.P9
  output port po11: M.N.P9
  telemetry ch0: U16
  telemetry ch1: U64 update on change
  telemetry ch2: I32 id 0x6
  telemetry ch3: I8 id 0x9 update on change
  telemetry ch4: U32 update on change
  telemetry ch5: M.S3 id 0xF update on change
  telemetry ch6: M.N.S5 id 0x12 update on change
  telemetry ch7: I8 id 0x15
  telemetry ch8: U8
  telemetry ch9: M.S3
  telemetry ch10: M.E2 id 0x1E
  telemetry ch11: F64 id 0x21 update on change
  event ev0() severity warning low format "e"
  event ev1() severity warning low format "e"
  event ev2(a0: M.S3, a1: M.E2) severity diagnostic format "e {} {}"
  event ev3(a0: F64) severity diagnostic id 0x9 format "e {}"
  event ev4(a0: M.A7) severity activity high id 0xC format "e {}"
  event ev5() severity activity high id 0xF format "e"
  event ev6(a0: M.A1, a1: I32) severity diagnostic format "e {} {}"
  event ev7(a0: string) severity warning low format "e {}"
  event ev8(a0: I16, a1: M.S3) severity warning low id 0x18 format "e {} {}"
  event ev9(a0: M.N.S5, a1: M.S3) severity activity high format "e {} {}"
  event ev10(a0: M.A7) severity warning low format "e {}"
  event ev11(a0: U32, a1: I16) severity warning low id 0x21 format "e {} {}"
  async command cmd0(a0: M.N.S5)
  sync command cmd1()
  sync command cmd2(a0: M.A1, a1: M.N.S5)
  async command cmd3()
  sync command cmd4(a0: U16)
  guarded command cmd5(a0: M.N.S5, a1: M.S3)
  async command cmd6()
  sync command cmd7(a0: U32, a1: M.S4)
  guarded command cmd8(a0: I64)
  async command cmd9(a0: U8)
  guarded command cmd10(a0: F64, a1: M.E6)
  async command cmd11(a0: M.N.S5)
  param prm0: U16 default 1
  param prm1: U8 default 1
  product record rec0: I8 array
  product record rec1: M.E6 id 0x3
  product record rec2: M.A1 id 0x6
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  internal port ip0(a0: F32)
  internal port ip1()
  internal port ip2()
  internal port ip3(a0: U16)
  internal port ip4(a0: M.E6, a1: M.E6)
  internal port ip5()
  internal port ip6(a0: I8)
  internal port ip7(a0: I32)
  internal port ip8(a0: M.A7)
  state machine instance smi0: SM10
}
}
module M {
array A1 = [1] I32
}
module M {
module N {
queued component C11 {
  time get port timeGetOut
  param get port prmGetOut
  text event port textEventOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  product send port productSendOut
  product request port productRequestOut
  command resp port cmdResponseOut
  event port eventOut
  param set port prmSetOut
  product get port productGetOut
  command reg port cmdRegOut
  command recv port cmdIn
  product container cont0
  telemetry ch0: M.N.S5
  output port po11: M.N.P9
  product record rec7: U8 array
  param prm5: U8 default 1
  telemetry ch1: U16
  param prm0: F64 default 1
  telemetry ch2: I16
  event ev6(a0: I8, a1: I16) severity activity high format "e {} {}"
  product container cont6
  product record rec3: M.S3 array
  output port po33: [3] M.N.P9
  event ev4(a0: M.N.S5, a1: F64) severity activity high format "e {} {}"
  product container cont5
  event ev7(a0: M.S3, a1: F32) severity warning low format "e {} {}"
  event ev3(a0: M.S3) severity warning low format "e {}"
  product record rec0: M.E6 array
  product container cont1
  output port po23: M.N.P9
  output port po4: M.N.P9
  guarded input port pi26: [6] M.N.P9
  event ev1() severity diagnostic format "e"
  sync input port pi21: [3] M.N.P9
  telemetry ch4: U8 update on change
  product record rec2: M.E2
  guarded input port pi32: [6] M.N.P9
  event ev5(a0: M.S3) severity diagnostic format "e {}"
  async input port pi10: M.N.P9
  output port po25: M.N.P9
  product container cont7
  sync input port pi22: [2] M.N.P9
  product record rec4: M.N.S5 array
  output port po7: [6] M.N.P9
  product record rec10: M.A1 array
  state machine instance smi0: SM10
  param prm4: I64 default 1
  param prm2: U8 default 1
  output port po1: [3] M.N.P9
  guarded input port pi5: [6] M.N.P9
  product container cont3
  event ev0(a0: I64, a1: U8) severity warning low format "e {} {}"
  output port po9: [2] M.N.P9
  event ev2(a0: string size 25, a1: M.S3) severity warning low format "e {} {}"
  sync input port pi19: M.N.P9
  guarded input port pi14: [1] M.N.P9
  output port po3: [1] M.N.P9
  guarded input port pi31: [3] M.N.P9
  output port po30: M.N.P9
  param prm6: I32 default 1
  telemetry ch3: M.E6
  output port po24: [2] M.N.P9
  product record rec9: string size 9 array
  guarded input port pi20: [2] M.N.P9
  product record rec5: M.A1
  output port po18: M.N.P9
  product record rec6: M.S4
  product container cont2
  product container cont11
  output port po2: [2] M.N.P9
  product record rec8: I64 array
  product record rec1: M.A1 array
  sync input port pi27: M.N.P9
  guarded input port pi0: [2] M.N.P9
  guarded input port pi16: [2] M.N.P9
  output port po17: [3] M.N.P9
  guarded input port pi15: [2] M.N.P9
  product container cont8
  output port po6: [3] M.N.P9
  output port po8: [3] M.N.P9
  output port po29: [3] M.N.P9
  product container cont9
  param prm3: F64 default 1
  event ev8() severity activity high format "e"
  product container cont10
  product record rec11: M.E2
  output port po28: [3] M.N.P9
  output port po12: [6] M.N.P9
  param prm1: U16 default 1
  output port po13: [3] M.N.P9
  product container cont4
}
}
}
deployment topology Top21 {
  instance M.i17
  instance K.i19
  instance M.i18
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  event connections instance Fx.evLog
  text event connections instance Fx.txtLog
  command connections instance Fx.cmdDisp
  time connections instance Fx.timeSrc
  connections G0 {
    K.i19.po1 -> M.i17.pi1[1]
    M.i18.po7 -> M.i18.pi2[0]
    M.i18.po10[0] -> K.i19.pi2
    K.i19.po1 -> M.i17.pi1[0]
    M.i18.po3[0] -> M.i17.pi1
    M.i18.po1 -> M.i18.pi2
    M.i18.po10 -> M.i18.pi9[1]
    M.i17.po2 -> M.i18.pi0[0]
    M.i17.po4[0] -> M.i17.pi1
  }
  connections G1 {
    M.i18.po6[0] -> K.i19.pi0
    M.i18.po7[1] -> M.i18.pi8[0]
  }
  connections G2 {
    M.i17.po0 -> M.i18.pi11[0]
  }
  connections G3 {
    M.i18.po10[2] -> M.i18.pi5
    M.i17.po2[1] -> M.i18.pi9
    M.i17.po2 -> M.i18.pi8
    M.i17.po4 -> M.i17.pi1[1]
  }
  connections G4 {
    M.i18.po3 -> M.i18.pi8
    M.i17.po2 -> K.i19.pi2[1]
    M.i17.po3[0] -> K.i19.pi2[0]
    M.i17.po2[4] -> K.i19.pi0
  }
  connections G5 {
    M.i17.po3[1] -> K.i19.pi2[5]
    M.i18.po6[1] -> K.i19.pi2
    M.i18.po6 -> M.i18.pi8
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      K.i19.ch2
    }
    packet Pk1 group 3 {
      M.i18.ch1
    }
    packet Pk2 group 1 {
      M.i18.ch8
    }
    packet Pk3 group 0 {
      M.i17.ch3
    }
    packet Pk4 id 8 group 3 {
      M.i18.ch3
    }
    packet Pk5 id 10 group 3 {
      M.i18.ch11
    }
    packet Pk6 group 0 {
      M.i17.ch0
    }
    packet Pk7 group 3 {
      M.i18.ch6
    }
    packet Pk8 id 16 group 2 {
      K.i19.ch0
    }
    packet Pk9 group 1 {
      M.i17.ch2
    }
    packet Pk10 id 20 group 0 {
      M.i17.ch4
    }
    packet Pk11 group 2 {
      M.i17.ch1
      M.i17.ch1
    }
    packet Pk12 id 24 group 1 {
      K.i19.ch1
    }
    packet Pk13 group 0 {
      M.i18.ch9
    }
    packet Pk14 id 28 group 3 {
      M.i18.ch4
    }
    packet Pk15 id 30 group 1 {
      
    }
    packet Pk16 group 3 {
      
    }
    packet Pk17 id 34 group 1 {
      
    }
    packet Pk18 group 0 {
      
    }
    packet Pk19 group 1 {
      
    }
    packet Pk20 id 40 group 2 {
      
    }
    packet Pk21 group 3 {
      
    }
    packet Pk22 group 1 {
      M.i18.ch11
    }
    packet Pk23 id 46 group 0 {
      
    }
    packet Pk24 group 0 {
      
    }
    packet Pk25 id 50 group 1 {
      
    }
    packet Pk26 id 52 group 0 {
      
    }
    packet Pk27 group 3 {
      
    }
    packet Pk28 id 56 group 2 {
      
    }
    packet Pk29 group 3 {
      
    }
    packet Pk30 id 60 group 2 {
      
    }
    packet Pk31 id 62 group 2 {
      
    }
    packet Pk32 group 0 {
      
    }
  } omit {
    M.i18.ch2
    M.i18.ch10
    M.i18.ch7
    M.i18.ch0
    K.i19.ch3
    M.i18.ch5
  }
}
topology Top23 {
  instance M.i18
  instance M.i17
  instance K.i19
}
module M {
module N {
port P9(ref a0: U32, a1: I16)
}
}
module M {
deployment topology Top20 {
  instance K.i19
  instance M.i17
  instance M.i18
  connections G0 {
    unmatched M.i17.po3 -> M.i18.pi2
    K.i19.po1 -> M.i18.pi0
    unmatched M.i18.po7 -> M.i18.pi8
    M.i17.po3 -> M.i18.pi8[0]
    unmatched M.i18.po10 -> M.i18.pi2
    K.i19.po1[1] -> M.i18.pi2[0]
    unmatched M.i18.po7 -> M.i17.pi1[0]
    M.i18.po3 -> K.i19.pi2[3]
    unmatched M.i18.po4 -> M.i18.pi9
  }
  connections G1 {
    M.i18.po4 -> M.i18.pi8
    unmatched M.i18.po10[1] -> M.i18.pi2
  }
  connections G2 {
    unmatched M.i17.po3[2] -> M.i18.pi0
    unmatched M.i18.po1 -> M.i18.pi11[0]
    M.i17.po0[0] -> M.i18.pi9
    M.i17.po4[0] -> M.i17.pi1
    unmatched M.i17.po2[0] -> M.i18.pi11
    M.i17.po3 -> M.i18.pi0
    unmatched M.i18.po6 -> M.i18.pi11
    unmatched M.i18.po4[2] -> K.i19.pi2[4]
  }
  connections G3 {
    unmatched M.i18.po3[1] -> K.i19.pi2
    unmatched M.i18.po10[2] -> M.i17.pi1
    unmatched M.i18.po3 -> M.i18.pi8
    unmatched M.i17.po4 -> K.i19.pi2[3]
    M.i17.po3 -> K.i19.pi0[0]
    unmatched M.i18.po6 -> M.i18.pi11
  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      K.i19.ch0
    }
    packet Pk1 group 3 {
      K.i19.ch2
    }
    packet Pk2 group 2 {
      M.i18.ch11
    }
    packet Pk3 id 6 group 0 {
      M.i17.ch4
    }
    packet Pk4 id 8 group 0 {
      M.i18.ch9
    }
    packet Pk5 id 10 group 3 {
      
    }
  } omit {
    M.i17.ch0
    M.i18.ch5
    K.i19.ch1
    K.i19.ch3
    M.i18.ch6
    M.i18.ch3
    M.i17.ch1
    M.i18.ch10
    M.i18.ch8
    M.i17.ch3
    M.i18.ch2
    M.i18.ch4
    M.i17.ch2
    M.i18.ch0
    M.i18.ch7
    M.i18.ch1
  }
}
}
module M {
dictionary struct S4 { f29: [1] I16, f4: I8, f18: U8, f14: U32, f5: M.S3, f10: I64, f1: I32, f20: F64, f15: [2] M.S3, f25: [3] U8, f13: M.A1, f28: [3] M.S3, f17: [2] I8, f30: [3] I64, f8: U64, f3: F32, f32: F32, f2: I64, f19: [2] U8, f9: M.S3, f6: U32, f23: I16, f21: M.A1, f33: I32, f24: I8, f22: bool, f7: F32, f12: [2] U64, f27: [1] U64, f0: [1] U8, f16: M.A1, f11: M.E2, f26: F64, f31: U16 }
}
module M {
deployment topology Top28 {
  instance M.i17
  instance K.i19
  connections G0 {
    K.i19.po1[0] -> M.i17.pi1[1]
    K.i19.po1 -> K.i19.pi2
    M.i17.po4 -> K.i19.pi0[2]
    M.i17.po2[0] -> M.i17.pi1
    M.i17.po2 -> K.i19.pi0[0]
    M.i17.po3 -> K.i19.pi0
    M.i17.po3 -> M.i17.pi1
    M.i17.po4 -> K.i19.pi0
    M.i17.po0[0] -> M.i17.pi1[1]
    M.i17.po2 -> K.i19.pi2
    M.i17.po2[3] -> K.i19.pi2[5]
    M.i17.po2 -> K.i19.pi2[1]
    M.i17.po2[5] -> K.i19.pi2[3]
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      K.i19.ch3
    }
    packet Pk1 group 1 {
      M.i17.ch2
    }
    packet Pk2 group 2 {
      K.i19.ch2
    }
    packet Pk3 id 6 group 0 {
      K.i19.ch1
    }
    packet Pk4 group 3 {
      M.i17.ch1
    }
    packet Pk5 group 3 {
      
    }
    packet Pk6 group 1 {
      
    }
    packet Pk7 group 0 {
      M.i17.ch1
    }
    packet Pk8 id 16 group 1 {
      
    }
    packet Pk9 group 0 {
      K.i19.ch1
    }
    packet Pk10 group 1 {
      
    }
    packet Pk11 id 22 group 3 {
      
    }
  } omit {
    K.i19.ch0
    M.i17.ch3
    M.i17.ch0
    M.i17.ch4
  }
}
}
module M {
instance i17: M.C14 base id 0x10000 queue size 10
}
