module M {
struct S2 { f4: U16, f5: M.N.S1, f2: M.N.S1, f1: U8, f0: U16, f3: M.N.S1 }
}
module K {
constant c9 = "x"
}
module M {
enum E12: I32 { K0, K1, K2, K3, K4, K5 }
}
dictionary struct S13 { f2: U64, f1: [2] F64, f4: U64, f0: U64, f3: M.A5 }
module M {
enum E16 { K0, K1, K2, K3 }
}
module M {
type T23 = U8
}
module M {
port P24(a0: M.A7)
}
module M {
port P25()
}
interface If26 {
  sync input port x0i0: [3] M.P24
  output port x0o1: M.P24
  guarded input port x0i2: M.P24
  sync input port x0i3: M.P25
  output port x0o4: [3] M.P25
  output port x0o5: [3] M.P24
  sync input port x0i6: [2] M.P24
  output port x0o7: [2] M.P25
  sync input port x0i8: M.P25
  output port x0o9: [3] M.P24
  sync input port x0i10: [2] M.P25
  output port x0o11: [2] M.P25
  output port x0o12: M.P24
  guarded input port x0i13: [2] M.P25
  output port x0o14: [2] M.P24
  output port x0o15: [1] M.P24
  output port x0o16: [6] M.P24
  sync input port x0i17: [6] M.P24
  sync input port x0i18: [3] M.P25
  output port x0o19: [2] M.P24
  output port x0o20: [6] M.P25
  guarded input port x0i21: [6] M.P24
  guarded input port x0i22: [2] M.P25
  guarded input port x0i23: M.P25
  output port x0o24: M.P25
  sync input port x0i25: M.P24
  guarded input port x0i26: [6] M.P24
  output port x0o27: [2] M.P24
  output port x0o28: M.P25
  sync input port x0i29: [2] M.P25
  guarded input port x0i30: M.P25
  sync input port x0i31: [2] M.P24
  output port x0o32: [3] M.P24
}
module K {
passive component C32 {
  product request port productRequestOut
  product send port productSendOut
  command recv port cmdIn
  command resp port cmdResponseOut
  product get port productGetOut
  command reg port cmdRegOut
  text event port textEventOut
  param set port prmSetOut
  telemetry port tlmOut
  param get port prmGetOut
  sync product recv port productRecvIn
  event port eventOut
  time get port timeGetOut
  guarded input port pi0: [2] M.P24
  sync input port pi1: [2] M.P25
  output port po2: M.P24
  output port po3: [3] M.P25
  output port po4: [3] M.P24
  output port po5: M.P25
  sync input port pi6: M.P25
  sync input port pi7: [6] M.P24
  guarded input port pi8: [6] M.P24
  sync input port pi9: M.P25
  output port po10: M.P25
  output port po11: [3] M.P24
  sync input port pi12: [1] M.P24
  output port po13: [2] M.P24
  guarded input port pi14: M.P25
  sync input port pi15: [1] M.P25
  sync input port pi16: M.P24
  sync input port pi17: [6] M.P24
  sync input port pi18: [1] M.P25
  guarded input port pi19: [6] M.P24
  output port po20: M.P24
  output port po21: [3] M.P24
  sync input port pi22: M.P25
  sync input port pi23: M.P25
  output port po24: [2] M.P24
  output port po25: M.P24
  sync input port pi26: M.P24
  guarded input port pi27: [3] M.P25
  sync input port pi28: [3] M.P24
  guarded input port pi29: [6] M.P25
  guarded input port pi30: [3] M.P25
  output port po31: M.P24
  output port po32: [3] M.P25
  output port po33: [6] M.P25
  telemetry ch0: M.T23 update on change
  telemetry ch1: A4
  telemetry ch2: M.E16
  telemetry ch3: F32 id 0x9 update on change
  telemetry ch4: U32
  telemetry ch5: F64 update on change
  event ev0(a0: M.N.S1) severity diagnostic id 0x0 format "e {}"
  event ev1() severity warning low format "e"
  event ev2(a0: U64, a1: A14) severity warning low format "e {} {}"
  event ev3(a0: F64, a1: U32) severity diagnostic format "e {} {}"
  event ev4(a0: M.S6, a1: M.A5) severity diagnostic format "e {} {}"
  event ev5(a0: I32) severity warning low id 0xF format "e {}"
  guarded command cmd0(a0: U64, a1: U8)
  param prm0: U8 default 1
  product record rec0: M.S11
  product record rec1: M.S2
  product record rec2: M.S11 id 0x6
  product record rec3: M.S6 array id 0x9
  product record rec4: M.AaT8
  product record rec5: F32 id 0xF
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8
}
}
module M {
instance BBi34: C33 base id 0x10000
}
module M {
instance BBi36: C33 base id 0x30000
}
module M {
deployment topology Top40 {
  instance M.N.i37
  instance M.i38
  instance M.BBi34
  instance M.BBi36
  instance M.i39
  instance M.N.i35
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  event connections instance Fx.evLog { M.BBi34, M.i38, M.i39, M.BBi36, M.N.i37, M.N.i35 }
  command connections instance Fx.cmdDisp
  telemetry connections instance Fx.tlmDb
  time connections instance Fx.timeSrc
  text event connections instance Fx.txtLog
  connections G0 {
    unmatched M.N.i37.x0o4 -> M.N.i35.x0i10
    M.N.i37.x0o12 -> M.N.i37.x2i4[1]
    M.i39.po10 -> M.i39.x0i29[0]
    unmatched M.N.i35.x0o27 -> M.N.i37.x0i17[0]
    unmatched M.i39.po29 -> M.i39.x0i13
    unmatched M.i39.x0o24 -> M.i38.pi6[0]
    M.N.i37.x0o1 -> M.i39.x0i25[0]
    M.i38.po25 -> M.BBi36.x0i21
    M.BBi34.po10[0] -> M.i39.pi3[2]
    M.BBi34.x0o15 -> M.N.i37.x2i1[2]
    M.N.i37.x0o4[1] -> M.BBi36.x0i13
    M.N.i35.po10 -> M.BBi34.x0i22[0]
    unmatched M.N.i35.po10 -> M.i38.pi14
    M.N.i37.x0o7 -> M.i38.pi15
    unmatched M.N.i35.x0o24 -> M.BBi36.x0i22
    unmatched M.N.i37.x0o27 -> M.N.i35.pi27[1]
    M.BBi34.po17[0] -> M.i38.pi8[5]
    M.i38.po2 -> M.BBi34.x0i6
    M.i38.po5 -> M.BBi36.x0i18
    M.i39.po11 -> M.N.i35.pi22[0]
    M.N.i35.po11 -> M.BBi36.x0i21
    unmatched M.N.i37.x0o5 -> M.i38.pi28
    M.BBi34.x0o1 -> M.BBi36.x0i31[0]
    M.i39.x0o32[0] -> M.N.i37.x0i2
    unmatched M.i39.po10 -> M.i38.pi27
    unmatched M.BBi34.po13 -> M.i39.pi20
    unmatched M.i39.po16[0] -> M.BBi36.pi23
    M.N.i35.x0o27[1] -> M.i38.pi16[0]
    M.BBi34.po29 -> M.N.i37.x0i22
    unmatched M.N.i35.po15[0] -> M.i39.x0i2
    unmatched M.BBi36.x0o5 -> M.N.i37.x0i17
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.BBi36.ch5
      M.BBi36.ch5
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 id 8 group 0 {
      
    }
  } omit {
    M.BBi36.ch1
    M.N.i35.ch3
    M.i39.ch2
    M.BBi36.ch3
    M.N.i37.ch1
    M.N.i35.ch1
    M.i39.ch0
    M.BBi34.ch5
    M.N.i37.ch3
    M.i39.ch4
    M.N.i35.ch0
    M.i38.ch5
    M.BBi34.ch0
    M.BBi34.ch4
    M.i38.ch4
    M.i39.ch3
    M.BBi34.ch3
    M.N.i37.ch2
    M.N.i35.ch2
    M.i38.ch2
    M.N.i37.ch0
    M.i39.ch1
    M.i38.ch0
    M.BBi36.ch4
    M.N.i35.ch5
    M.N.i35.ch4
    M.BBi36.ch2
    M.N.i37.ch5
    M.BBi34.ch2
    M.i38.ch3
    M.BBi34.ch1
    M.i39.ch5
    M.N.i37.ch4
    M.BBi36.ch0
    M.i38.ch1
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      M.i39.ch3
      M.i38.ch1
      M.i38.ch3
      M.BBi36.ch1
    }
    packet Pk1 id 2 group 0 {
      M.N.i37.ch1
      M.N.i35.ch4
      M.N.i35.ch1
      M.i39.ch0
    }
    packet Pk2 group 3 {
      M.i38.ch5
      M.N.i35.ch3
      M.i38.ch4
      M.N.i37.ch5
    }
    packet Pk3 group 2 {
      M.BBi36.ch5
      M.BBi34.ch1
      M.BBi34.ch4
      M.N.i35.ch2
    }
    packet Pk4 group 0 {
      M.i38.ch2
      M.i39.ch5
      M.BBi36.ch3
      M.BBi36.ch4
    }
    packet Pk5 id 10 group 1 {
      M.i39.ch4
      M.N.i37.ch2
      M.N.i37.ch4
    }
  } omit {
    M.i39.ch1
    M.N.i37.ch3
    M.i39.ch2
    M.i38.ch0
    M.BBi34.ch5
    M.BBi36.ch0
    M.N.i35.ch0
    M.N.i35.ch5
    M.BBi34.ch3
    M.BBi34.ch0
    M.N.i37.ch0
    M.BBi34.ch2
    M.BBi36.ch2
  }
  telemetry packets PS2 {
    packet Pk0 group 0 {
      M.N.i37.ch5
      M.N.i35.ch2
      M.N.i35.ch3
    }
    packet Pk1 id 2 group 1 {
      M.N.i37.ch1
      M.i39.ch5
    }
    packet Pk2 id 4 group 2 {
      M.BBi34.ch4
      M.N.i35.ch4
    }
    packet Pk3 group 1 {
      M.N.i35.ch0
      M.i38.ch4
      M.i38.ch4
    }
    packet Pk4 id 8 group 3 {
      M.i38.ch1
      M.N.i37.ch2
    }
    packet Pk5 group 0 {
      M.BBi34.ch2
      M.BBi36.ch1
    }
  } omit {
    M.BBi36.ch3
    M.i38.ch0
    M.i39.ch0
    M.i38.ch5
    M.i39.ch2
    M.BBi36.ch4
    M.BBi36.ch2
    M.BBi36.ch5
    M.BBi34.ch0
    M.BBi34.ch3
    M.N.i35.ch5
    M.N.i37.ch3
    M.BBi34.ch5
    M.i38.ch2
    M.N.i37.ch0
    M.BBi34.ch1
    M.i38.ch3
    M.i39.ch3
    M.i39.ch4
    M.i39.ch1
    M.N.i35.ch1
    M.BBi36.ch0
    M.N.i37.ch4
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 2 {
      M.N.i35.ch3
      M.BBi34.ch3
      M.N.i35.ch1
      M.BBi34.ch2
    }
    packet Pk1 id 2 group 1 {
      M.N.i37.ch4
      M.N.i37.ch3
      M.BBi34.ch0
    }
    packet Pk2 group 1 {
      M.i38.ch0
      M.N.i35.ch0
      M.BBi36.ch0
    }
    packet Pk3 group 2 {
      M.i38.ch5
      M.N.i35.ch4
      M.i39.ch2
    }
    packet Pk4 id 8 group 3 {
      M.i39.ch4
      M.N.i37.ch1
      M.i39.ch3
    }
    packet Pk5 group 1 {
      M.i38.ch1
      M.i39.ch1
      M.N.i37.ch0
    }
  } omit {
    M.N.i35.ch2
    M.BBi34.ch4
    M.i38.ch4
    M.N.i37.ch2
    M.BBi34.ch1
    M.BBi36.ch2
    M.i38.ch2
    M.BBi36.ch4
    M.i39.ch5
    M.N.i35.ch5
    M.N.i37.ch5
    M.BBi34.ch5
    M.i39.ch0
    M.i38.ch3
    M.BBi36.ch1
    M.BBi36.ch5
    M.BBi36.ch3
  }
  telemetry packets PS4 {
    packet Pk0 group 0 {
      M.i38.ch3
    }
    packet Pk1 id 2 group 2 {
      M.i39.ch1
      M.i39.ch1
    }
    packet Pk2 id 4 group 3 {
      M.BBi36.ch0
    }
    packet Pk3 id 6 group 3 {
      M.BBi34.ch0
    }
    packet Pk4 group 0 {
      M.BBi36.ch5
    }
    packet Pk5 id 10 group 0 {
      M.i38.ch4
    }
    packet Pk6 group 0 {
      M.N.i37.ch1
    }
    packet Pk7 group 2 {
      M.N.i37.ch2
    }
    packet Pk8 group 2 {
      M.i39.ch2
      M.i39.ch2
    }
    packet Pk9 group 3 {
      M.N.i37.ch3
    }
    packet Pk10 group 2 {
      
    }
    packet Pk11 id 22 group 0 {
      
    }
  } omit {
    M.i38.ch2
    M.i39.ch3
    M.BBi34.ch5
    M.i38.ch0
    M.BBi34.ch4
    M.N.i35.ch2
    M.BBi34.ch3
    M.i39.ch4
    M.N.i37.ch5
    M.BBi36.ch1
    M.BBi34.ch1
    M.N.i35.ch4
    M.N.i37.ch4
    M.BBi36.ch4
    M.N.i35.ch3
    M.N.i35.ch1
    M.BBi36.ch2
    M.i38.ch1
    M.BBi34.ch2
    M.N.i37.ch0
    M.N.i35.ch5
    M.N.i35.ch0
    M.i38.ch5
    M.BBi36.ch3
    M.i39.ch5
    M.i39.ch0
  }
}
}
