module K {
port P15(a0: string)
}
module M {
instance i24: M.AaC20 base id 0x30000 queue size 10 stack size 1024 priority 5
}
dictionary struct BBS10 { f0: I64, f4: I8, f2: I64, f1: I16, f5: U16, f3: I32 }
module M {
passive component C17 {
  product request port productRequestOut
  sync product recv port productRecvIn
  time get port timeGetOut
  product send port productSendOut
  event port eventOut
  text event port textEventOut
  product get port productGetOut
  param set port prmSetOut
  command recv port cmdIn
  param get port prmGetOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  command reg port cmdRegOut
  output port po0: K.P15
  sync input port pi1: [2] K.P15
  output port po2: [6] K.P15
  output port po3: [2] K.P15
  telemetry ch0: U64 update on change
  telemetry ch1: K.E1 id 0x3
  telemetry ch2: U64 id 0x6
  telemetry ch3: U32 id 0x9
  telemetry ch4: F32 update on change
  telemetry ch5: U8 id 0xF update on change
  telemetry ch6: U8
  telemetry ch7: M.S3 id 0x15
  telemetry ch8: I8 id 0x18 update on change
  telemetry ch9: F32
  telemetry ch10: U8 update on change
  telemetry ch11: I8 id 0x21
  telemetry ch12: U8
  telemetry ch13: M.A7 id 0x27
  telemetry ch14: I8 id 0x2A update on change
  telemetry ch15: F64 id 0x2D
  telemetry ch16: F32
  telemetry ch17: M.N.BBS5
  telemetry ch18: I8 update on change
  telemetry ch19: U32 id 0x39 update on change
  telemetry ch20: M.N.S8 id 0x3C
  telemetry ch21: string size 17 update on change
  telemetry ch22: F32 id 0x42
  telemetry ch23: M.N.BBS5 update on change
  telemetry ch24: F32
  telemetry ch25: I16 update on change
  telemetry ch26: U16
  telemetry ch27: I64 update on change
  telemetry ch28: BBS10 id 0x54 update on change
  telemetry ch29: U16 id 0x57 update on change
  telemetry ch30: U8 id 0x5A
  telemetry ch31: I32 id 0x5D update on change
  telemetry ch32: M.N.BBS5 update on change
  event ev0(a0: K.E1) severity activity high id 0x0 format "e {}"
  event ev1(a0: M.N.BBS5, a1: U64) severity diagnostic id 0x3 format "e {} {}"
  event ev2(a0: bool) severity activity high format "e {}"
  sync command cmd0(a0: string, a1: I16) opcode 0x1
  sync command cmd1(a0: U64) opcode 0x4
  guarded command cmd2(a0: I16, a1: M.T9)
  sync command cmd3()
  guarded command cmd4() opcode 0xD
  guarded command cmd5(a0: I16, a1: M.N.BBS5) opcode 0x10
  guarded command cmd6(a0: BBS10, a1: M.N.BBS5)
  guarded command cmd7()
  guarded command cmd8(a0: U32, a1: M.S3)
  guarded command cmd9()
  guarded command cmd10(a0: M.A7, a1: BBS10)
  guarded command cmd11(a0: I16) opcode 0x22
  param prm0: U16 default 1 id 0x0
  param prm1: I64 default 1
  param prm2: F32 default 1 id 0x6
  param prm3: F32 default 1
  param prm4: I8 default 1
  param prm5: I32 default 1 id 0xF
  param prm6: U64 default 1 id 0x12
  param prm7: U8 default 1 id 0x15
  param prm8: U32 default 1 id 0x18
  param prm9: U8 default 1
  param prm10: F32 default 1 id 0x1E
  param prm11: I16 default 1
  param prm12: U32 default 1
  param prm13: F64 default 1 id 0x27
  param prm14: I32 default 1
  param prm15: U64 default 1 id 0x2D
  param prm16: I32 default 1
  param prm17: U32 default 1
  param prm18: U32 default 1 id 0x36
  param prm19: F64 default 1
  param prm20: I32 default 1 id 0x3C
  param prm21: U16 default 1 id 0x3F
  param prm22: F32 default 1 id 0x42
  param prm23: U16 default 1
  param prm24: U8 default 1
  param prm25: U16 default 1
  param prm26: I16 default 1
  param prm27: U16 default 1
  param prm28: I32 default 1
  param prm29: U8 default 1 id 0x57
  param prm30: U16 default 1 id 0x5A
  param prm31: U8 default 1 id 0x5D
  param prm32: I32 default 1 id 0x60
  param prm33: U64 default 1
  product record rec0: I32 id 0x0
  product record rec1: M.N.S8
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7
  product container cont8 id 0x18
}
}
module M {
dictionary constant c6 = M.Aac2 + 1
}
module M {
port BBP13(a0: M.S3)
}
module M {
deployment topology Top28 {
  instance M.BBi23
  instance M.i24
  instance BBi26
  instance M.i22
  instance M.N.i27
  instance M.N.i25
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc
  command connections instance Fx.cmdDisp { BBi26, M.N.i25, M.i24, M.N.i27, M.i22, M.BBi23 }
  event connections instance Fx.evLog
  text event connections instance Fx.txtLog { M.i22, BBi26, M.N.i27, M.BBi23, M.i24, M.N.i25 }
  telemetry connections instance Fx.tlmDb { M.BBi23, M.i22, M.i24, M.N.i27, M.N.i25, BBi26 }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.N.i27.ch2
      M.BBi23.ch11
    }
    packet Pk1 id 2 group 3 {
      M.BBi23.ch3
      M.BBi23.ch2
    }
    packet Pk2 group 0 {
      M.i22.ch4
      M.N.i27.ch4
    }
    packet Pk3 group 2 {
      M.N.i25.ch4
    }
    packet Pk4 id 8 group 0 {
      M.N.i25.ch3
    }
  } omit {
    M.i24.ch4
    M.N.i27.ch0
    M.BBi23.ch9
    M.i24.ch3
    M.i22.ch3
    M.BBi23.ch4
    M.N.i25.ch2
    M.BBi23.ch7
    M.BBi23.ch6
    M.i22.ch2
    M.BBi23.ch10
    M.BBi23.ch5
    M.N.i27.ch1
    M.BBi23.ch0
    M.i22.ch0
    M.N.i25.ch1
    M.BBi23.ch1
    M.i24.ch1
    M.i22.ch1
    M.N.i27.ch3
    M.i24.ch2
    M.N.i25.ch0
    M.BBi23.ch8
    M.i24.ch0
  }
  telemetry packets PS1 {
    packet Pk0 group 2 {
      
    }
    packet Pk1 id 2 group 2 {
      
    }
    packet Pk2 id 4 group 3 {
      
    }
    packet Pk3 group 3 {
      
    }
    packet Pk4 id 8 group 0 {
      
    }
  } omit {
    M.N.i25.ch3
    M.BBi23.ch2
    M.i24.ch0
    M.i22.ch2
    M.i24.ch2
    M.N.i27.ch0
    M.N.i27.ch2
    M.i24.ch3
    M.i24.ch1
    M.N.i27.ch3
    M.BBi23.ch7
    M.N.i25.ch4
    M.BBi23.ch9
    M.BBi23.ch5
    M.BBi23.ch10
    M.N.i27.ch1
    M.i22.ch4
    M.BBi23.ch11
    M.BBi23.ch3
    M.BBi23.ch6
    M.i22.ch1
    M.BBi23.ch8
    M.BBi23.ch1
    M.N.i25.ch1
    M.N.i25.ch2
    M.BBi23.ch0
    M.i22.ch0
    M.BBi23.ch4
    M.N.i25.ch0
    M.N.i27.ch4
    M.i24.ch4
    M.i22.ch3
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 2 {
      M.BBi23.ch8
      M.BBi23.ch11
    }
    packet Pk1 id 2 group 0 {
      M.i22.ch2
      M.N.i25.ch2
    }
    packet Pk2 id 4 group 3 {
      M.i22.ch1
      M.i24.ch3
    }
    packet Pk3 id 6 group 0 {
      M.N.i25.ch4
      M.N.i25.ch0
    }
    packet Pk4 group 3 {
      M.i24.ch2
      M.N.i25.ch1
    }
    packet Pk5 id 10 group 1 {
      M.BBi23.ch0
      M.i22.ch4
    }
    packet Pk6 group 0 {
      M.BBi23.ch9
      M.BBi23.ch1
    }
    packet Pk7 group 0 {
      M.N.i27.ch1
      M.i24.ch1
    }
    packet Pk8 group 2 {
      M.i22.ch0
    }
  } omit {
    M.BBi23.ch5
    M.N.i27.ch0
    M.N.i27.ch2
    M.N.i27.ch3
    M.i24.ch4
    M.i24.ch0
    M.BBi23.ch4
    M.i22.ch3
    M.BBi23.ch6
    M.BBi23.ch3
    M.BBi23.ch7
    M.BBi23.ch10
    M.N.i25.ch3
    M.BBi23.ch2
    M.N.i27.ch4
  }
  telemetry packets PS3 {
    packet Pk0 group 2 {
      M.BBi23.ch6
    }
    packet Pk1 id 2 group 2 {
      M.N.i25.ch2
    }
    packet Pk2 group 1 {
      M.BBi23.ch9
    }
    packet Pk3 group 0 {
      M.i24.ch0
    }
    packet Pk4 id 8 group 1 {
      M.BBi23.ch7
    }
    packet Pk5 group 2 {
      M.i22.ch2
    }
    packet Pk6 group 2 {
      M.i22.ch4
    }
    packet Pk7 group 2 {
      M.i22.ch0
    }
    packet Pk8 id 16 group 1 {
      M.BBi23.ch8
    }
    packet Pk9 id 18 group 0 {
      M.i24.ch3
    }
    packet Pk10 group 0 {
      M.N.i27.ch0
    }
    packet Pk11 group 2 {
      M.i24.ch4
    }
    packet Pk12 group 3 {
      M.BBi23.ch3
    }
    packet Pk13 id 26 group 3 {
      M.BBi23.ch5
    }
    packet Pk14 group 1 {
      M.N.i25.ch0
    }
    packet Pk15 id 30 group 0 {
      M.N.i25.ch4
    }
    packet Pk16 group 3 {
      M.N.i27.ch2
    }
    packet Pk17 group 1 {
      M.N.i27.ch3
    }
    packet Pk18 group 0 {
      M.N.i27.ch4
    }
    packet Pk19 group 0 {
      M.N.i27.ch1
    }
    packet Pk20 id 40 group 1 {
      M.i22.ch1
    }
    packet Pk21 group 0 {
      M.BBi23.ch2
    }
    packet Pk22 group 1 {
      M.i24.ch2
    }
    packet Pk23 id 46 group 3 {
      M.N.i25.ch3
    }
    packet Pk24 group 3 {
      M.BBi23.ch10
    }
    packet Pk25 id 50 group 3 {
      M.i24.ch1
    }
    packet Pk26 group 3 {
      M.i22.ch3
    }
    packet Pk27 id 54 group 1 {
      M.BBi23.ch4
    }
    packet Pk28 group 2 {
      M.BBi23.ch11
    }
    packet Pk29 id 58 group 3 {
      M.BBi23.ch1
    }
    packet Pk30 group 1 {
      
    }
    packet Pk31 id 62 group 2 {
      M.i22.ch1
    }
    packet Pk32 id 64 group 2 {
      
    }
    packet Pk33 id 66 group 0 {
      
    }
  } omit {
    M.N.i25.ch1
    M.BBi23.ch0
  }
  telemetry packets PS4 {
    packet Pk0 group 2 {
      M.BBi23.ch9
      M.i24.ch3
    }
    packet Pk1 group 0 {
      M.i22.ch2
    }
    packet Pk2 id 4 group 3 {
      M.N.i27.ch4
    }
    packet Pk3 id 6 group 2 {
      M.N.i27.ch2
    }
    packet Pk4 id 8 group 1 {
      M.i22.ch0
    }
    packet Pk5 id 10 group 3 {
      M.BBi23.ch10
    }
    packet Pk6 id 12 group 2 {
      M.i24.ch1
    }
    packet Pk7 id 14 group 3 {
      M.N.i25.ch3
    }
    packet Pk8 group 2 {
      M.i24.ch4
    }
  } omit {
    M.i22.ch3
    M.BBi23.ch3
    M.N.i27.ch3
    M.BBi23.ch6
    M.BBi23.ch4
    M.N.i25.ch2
    M.BBi23.ch0
    M.i24.ch0
    M.BBi23.ch8
    M.BBi23.ch11
    M.i24.ch2
    M.N.i25.ch1
    M.BBi23.ch7
    M.BBi23.ch1
    M.i22.ch4
    M.BBi23.ch2
    M.i22.ch1
    M.N.i27.ch1
    M.BBi23.ch5
    M.N.i25.ch0
    M.N.i27.ch0
    M.N.i25.ch4
  }
}
}
module K {
topology Top29 {
  instance M.i22
  instance BBi26
  instance M.i24
  instance M.BBi23
  instance M.N.i27
  instance M.N.i25
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    M.N.i25.po6[0] -> M.BBi23.pi1[0]
    M.N.i25.po0 -> M.N.i27.pi7
    M.i22.po1[0] -> M.BBi23.pi1
    BBi26.po2 -> M.i24.pi4
    M.i22.po3 -> M.BBi23.pi4
    BBi26.po0[0] -> M.BBi23.pi0
    M.N.i25.po6[1] -> M.BBi23.pi0[0]
    M.N.i27.po0 -> M.N.i27.pi7
    M.i24.po3[0] -> BBi26.pi4
    M.N.i27.po5 -> M.N.i27.pi3[1]
    M.N.i25.po6 -> M.BBi23.pi0
    M.BBi23.po2 -> M.N.i25.pi8
    M.N.i27.po6 -> M.BBi23.pi0[1]
    M.i24.po1 -> M.BBi23.pi1
    M.i24.po1[1] -> M.BBi23.pi0
    M.N.i25.po5[0] -> M.N.i27.pi3[0]
    BBi26.po0 -> M.BBi23.pi1
    M.BBi23.po5 -> M.BBi23.pi0
    BBi26.po0 -> M.BBi23.pi0[0]
    BBi26.po0 -> M.BBi23.pi0
  }
  connections G1 {
    BBi26.po0[4] -> M.BBi23.pi1
    M.N.i27.po6 -> M.BBi23.pi0
    BBi26.po0[5] -> M.BBi23.pi1
  }
  connections G2 {
    M.BBi23.po5[1] -> M.BBi23.pi1
    M.i22.po2 -> M.N.i27.pi8[2]
  }
  connections G3 {
    M.BBi23.po5 -> M.BBi23.pi1
    M.N.i25.po5[1] -> M.N.i27.pi8
  }
  connections G4 {
    M.i22.po2 -> M.N.i25.pi8
    M.i22.po1[1] -> M.BBi23.pi0
    M.i24.po2[0] -> BBi26.pi4
    M.N.i27.po6 -> M.BBi23.pi0
    M.N.i25.po5 -> M.BBi23.pi4
    M.i22.po0 -> M.N.i27.pi8[1]
  }
  connections G5 {
    M.N.i25.po5 -> M.N.i27.pi3
    M.N.i25.po5[4] -> M.N.i27.pi3
    M.i24.po0 -> BBi26.pi4
    M.N.i27.po5 -> M.N.i25.pi3[0]
    M.i22.po2[2] -> M.BBi23.pi4
    M.i24.po2 -> M.N.i25.pi3
    M.N.i27.po5 -> M.N.i25.pi3
  }
}
}
module M {
module N {
struct S8 { f5: M.N.BBS5, f6: [2] I8, f7: [1] U32, f4: M.N.BBS5, f3: M.N.BBS5, f8: F32, f1: F32, f2: M.A7, f0: F64 }
}
}
port AaP14(a0: M.N.BBS5, ref a1: U32)
module M {
instance BBi23: M.N.C18 base id 0x20000 queue size 10
}
module M {
constant c11 = K.E1.K0
}
module M {
module N {
instance i27: C19 base id 0x60000
}
}
module M {
dictionary constant Aac2 = 5
}
module M {
module N {
queued component C18 {
  param get port prmGetOut
  command resp port cmdResponseOut
  product request port productRequestOut
  product send port productSendOut
  text event port textEventOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  telemetry port tlmOut
  time get port timeGetOut
  product get port productGetOut
  event port eventOut
  command recv port cmdIn
  param set port prmSetOut
  sync input port pi0: [2] AaP14
  sync input port pi1: AaP14
  output port po2: P12
  async input port pi3: M.BBP13
  sync input port pi4: [2] P12
  output port po5: [3] AaP14
  telemetry ch0: I64 id 0x0 update on change
  telemetry ch1: BBS10
  telemetry ch2: U64 update on change
  telemetry ch3: I8 update on change
  telemetry ch4: K.E1 id 0xC update on change
  telemetry ch5: U64 id 0xF update on change
  telemetry ch6: U16 id 0x12
  telemetry ch7: I32 update on change
  telemetry ch8: U16 id 0x18
  telemetry ch9: F64 id 0x1B
  telemetry ch10: U8 update on change
  telemetry ch11: BBS10 id 0x21
  event ev0(a0: bool, a1: M.T9) severity warning low id 0x0 format "e {} {}"
  event ev1(a0: I16) severity activity high id 0x3 format "e {}"
  event ev2() severity diagnostic id 0x6 format "e"
  event ev3() severity warning low id 0x9 format "e"
  event ev4(a0: F64) severity activity high id 0xC format "e {}"
  guarded command cmd0()
  sync command cmd1(a0: M.N.S8, a1: BBS10)
  guarded command cmd2(a0: M.N.BBS5, a1: F32)
  guarded command cmd3()
  guarded command cmd4()
  async command cmd5()
  sync command cmd6(a0: M.A7, a1: M.N.S8)
  guarded command cmd7(a0: I32)
  guarded command cmd8(a0: bool)
  param prm0: I32 default 1 id 0x0
  param prm1: F32 default 1 id 0x3
  param prm2: I32 default 1
  param prm3: I64 default 1
  param prm4: I8 default 1 id 0xC
  param prm5: U8 default 1
  param prm6: F32 default 1
  param prm7: I32 default 1 id 0x15
  param prm8: I64 default 1 id 0x18
  param prm9: U64 default 1
  param prm10: U16 default 1 id 0x1E
  param prm11: U16 default 1
  product record rec0: I8 array
  product record rec1: M.S3
  product record rec2: M.N.BBS5 id 0x6
  product record rec3: I16 id 0x9
  product record rec4: M.S3
  product record rec5: M.N.BBS5 id 0xF
  product record rec6: M.N.S8 array id 0x12
  product record rec7: M.A7 array
  product record rec8: M.S3 id 0x18
  product container cont0
  state machine instance smi0: AaSM16
}
}
}
module M {
active component AaC20 {
  text event port textEventOut
  sync product recv port productRecvIn
  event port eventOut
  param get port prmGetOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  product get port productGetOut
  product request port productRequestOut
  time get port timeGetOut
  command reg port cmdRegOut
  product send port productSendOut
  command recv port cmdIn
  param set port prmSetOut
  output port po0: [6] P12
  output port po1: [2] AaP14
  output port po2: [3] P12
  output port po3: P12
  async input port pi4: M.BBP13
  telemetry ch0: I64 update on change
  telemetry ch1: string size 34
  telemetry ch2: U8 id 0x6 update on change
  telemetry ch3: F64 update on change
  telemetry ch4: I32 id 0xC
  async command cmd0(a0: M.T9, a1: M.S3)
  guarded command cmd1(a0: U64)
  async command cmd2(a0: K.E1)
  sync command cmd3(a0: bool)
  async command cmd4(a0: M.A7)
  sync command cmd5()
  async command cmd6(a0: M.N.S8)
  guarded command cmd7(a0: U64, a1: M.N.BBS5)
  sync command cmd8(a0: BBS10, a1: M.T9)
  param prm0: F64 default 1 id 0x0
  param prm1: U32 default 1 id 0x3
  param prm2: U8 default 1
  param prm3: I16 default 1
  param prm4: I64 default 1
  param prm5: I8 default 1
  param prm6: I64 default 1 id 0x12
  param prm7: U32 default 1
  param prm8: I16 default 1
  product record rec0: U32
  product record rec1: M.A7 array id 0x3
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  match po3 with pi4
}
}
module M {
dictionary type T9 = K.E1
}
module M {
topology Top30 {
  instance M.N.i27
  instance BBi26
  instance M.i24
  instance M.i22
  instance M.N.i25
  instance M.BBi23
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog { M.N.i25, M.i24, M.i22, M.BBi23, BBi26, M.N.i27 }
  telemetry connections instance Fx.tlmDb
  connections G0 {
    M.BBi23.po5[0] -> M.BBi23.pi1
    BBi26.po0 -> M.BBi23.pi1[0]
    M.N.i27.po5 -> M.N.i25.pi3
    M.i24.po0 -> M.N.i25.pi8
  }
  connections G1 {

  }
}
}
instance BBi26: M.C21 base id 0x50000 queue size 10 stack size 1024 priority 5
passive component C19 {
  command reg port cmdRegOut
  time get port timeGetOut
  text event port textEventOut
  event port eventOut
  command recv port cmdIn
  command resp port cmdResponseOut
  param get port prmGetOut
  param set port prmSetOut
  telemetry port tlmOut
  product request port productRequestOut
  product send port productSendOut
  sync product recv port productRecvIn
  product get port productGetOut
  output port po0: K.P15
  sync input port pi1: [3] K.P15
  sync input port pi2: [1] M.BBP13
  guarded input port pi3: [3] P12
  guarded input port pi4: [2] K.P15
  output port po5: [6] P12
  output port po6: [3] AaP14
  sync input port pi7: [2] K.P15
  sync input port pi8: [3] P12
  telemetry ch0: I32 id 0x0 update on change
  telemetry ch1: BBS10 update on change
  telemetry ch2: M.N.BBS5 id 0x6
  telemetry ch3: I16 id 0x9 update on change
  telemetry ch4: string size 35 id 0xC
  event ev0() severity activity high id 0x0 format "e"
  event ev1(a0: bool) severity diagnostic format "e {}"
  event ev2() severity activity high format "e"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4() severity diagnostic format "e"
  event ev5(a0: K.E1) severity activity high format "e {}"
  event ev6(a0: F64, a1: BBS10) severity warning low format "e {} {}"
  event ev7(a0: U16) severity activity high id 0x15 format "e {}"
  event ev8(a0: BBS10, a1: M.N.BBS5) severity diagnostic format "e {} {}"
  guarded command cmd0(a0: M.N.BBS5)
  guarded command cmd1(a0: I64, a1: U32)
  sync command cmd2()
  sync command cmd3(a0: U8)
  guarded command cmd4(a0: I16, a1: M.N.BBS5)
  sync command cmd5()
  guarded command cmd6(a0: string)
  guarded command cmd7(a0: M.N.S8, a1: M.N.S8)
  sync command cmd8()
  sync command cmd9()
  guarded command cmd10(a0: K.E1, a1: F64)
  guarded command cmd11()
  sync command cmd12(a0: M.A7)
  guarded command cmd13(a0: U32)
  guarded command cmd14()
  guarded command cmd15()
  sync command cmd16(a0: M.A7)
  param prm0: I32 default 1
  param prm1: U8 default 1 id 0x3
  param prm2: U8 default 1
  param prm3: I64 default 1 id 0x9
  param prm4: I32 default 1
  param prm5: I64 default 1
  param prm6: U64 default 1
  param prm7: I16 default 1
  param prm8: I64 default 1
  param prm9: U8 default 1
  param prm10: U32 default 1 id 0x1E
  param prm11: U32 default 1 id 0x21
  param prm12: U16 default 1
  param prm13: U32 default 1
  param prm14: I32 default 1
  param prm15: U32 default 1 id 0x2D
  param prm16: U8 default 1
  param prm17: F32 default 1 id 0x33
  param prm18: F64 default 1
  param prm19: F64 default 1 id 0x39
  param prm20: I16 default 1 id 0x3C
  param prm21: I8 default 1
  param prm22: U8 default 1
  param prm23: U64 default 1
  param prm24: I64 default 1
  param prm25: U32 default 1 id 0x4B
  param prm26: I32 default 1
  param prm27: U8 default 1
  param prm28: F64 default 1
  param prm29: U64 default 1 id 0x57
  param prm30: U32 default 1 id 0x5A
  param prm31: I64 default 1 id 0x5D
  param prm32: I16 default 1 id 0x60
  param prm33: F32 default 1 id 0x63
  product record rec0: K.E1 id 0x0
  product record rec1: M.N.S8 array id 0x3
  product record rec2: bool array id 0x6
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10
  product container cont11
  product container cont12 id 0x24
  product container cont13
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18
  product container cont19 id 0x39
  product container cont20
  product container cont21
  product container cont22
  product container cont23 id 0x45
  product container cont24
  product container cont25 id 0x4B
  product container cont26
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29
  product container cont30
  product container cont31 id 0x5D
  product container cont32
}
module M {
instance i22: M.AaC20 base id 0x10000 queue size 10 stack size 1024 priority 5
}
module M {
dictionary constant c4 = 1.5
}
module M {
module N {
instance i25: C19 base id 0x40000
}
}
port P12(a0: M.S3)
module K {
enum E1: I32 { K0 }
}
module M {
dictionary array A7 = [4] U8
}
module M {
active component C21 {
  product get port productGetOut
  sync product recv port productRecvIn
  command recv port cmdIn
  param set port prmSetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  time get port timeGetOut
  param get port prmGetOut
  telemetry port tlmOut
  text event port textEventOut
  event port eventOut
  product request port productRequestOut
  product send port productSendOut
  output port po0: [6] AaP14
  async input port pi1: [3] M.BBP13
  output port po2: [1] M.BBP13
  async input port pi3: K.P15
  guarded input port pi4: P12
  event ev0(a0: M.A7) severity activity high format "e {}"
  event ev1(a0: bool) severity diagnostic format "e {}"
  event ev2(a0: M.A7) severity diagnostic format "e {}"
  event ev3(a0: string size 31) severity activity high id 0x9 format "e {}"
  event ev4(a0: F32) severity activity high format "e {}"
  event ev5(a0: M.T9, a1: U16) severity warning low format "e {} {}"
  event ev6() severity warning low id 0x12 format "e"
  event ev7(a0: K.E1, a1: M.N.S8) severity diagnostic id 0x15 format "e {} {}"
  event ev8(a0: M.N.S8) severity warning low id 0x18 format "e {}"
  sync command cmd0(a0: M.S3)
  async command cmd1()
  async command cmd2(a0: U8, a1: F64)
  param prm0: I16 default 1
  param prm1: I64 default 1 id 0x3
  param prm2: F32 default 1
  param prm3: U16 default 1 id 0x9
  param prm4: I8 default 1 id 0xC
  param prm5: U32 default 1 id 0xF
  param prm6: I32 default 1 id 0x12
  param prm7: U8 default 1 id 0x15
  param prm8: U32 default 1 id 0x18
  product record rec0: U32 array
  product record rec1: string id 0x3
  product record rec2: M.S3 array id 0x6
  product record rec3: I64
  product record rec4: U32
  product record rec5: bool array id 0xF
  product record rec6: I64
  product record rec7: M.S3
  product record rec8: K.E1 id 0x18
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  internal port ip0()
  internal port ip1()
  internal port ip2(a0: F32, a1: M.N.BBS5)
  internal port ip3(a0: K.E1)
  internal port ip4()
  state machine instance smi0: AaSM16
  state machine instance smi1: AaSM16
  state machine instance smi2: AaSM16
  state machine instance smi3: AaSM16
  state machine instance smi4: AaSM16
  state machine instance smi5: AaSM16
  state machine instance smi6: AaSM16
  state machine instance smi7: AaSM16
  state machine instance smi8: AaSM16
}
}
module M {
struct S3 { f1: I64, f7: U8, f5: U16, f4: U64, f2: U32, f8: I8, f0: I64, f3: [1] U8, f6: I64 } default { f3 = 3, f8 = 3, f0 = 3, f5 = 3 }
}
state machine AaSM16 {
  guard g0
  guard g1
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
  choice C0 { if g1 enter C1 else enter S3 }
  choice C1 { if g0 enter S0 else enter S7 }
  state S0 { on s4 enter S1
    on s2 if g0 enter C0
    on s8 enter S4
    on s1 if g0 enter C0
    on s3 enter C1
    on s6 enter C0 }
  state S1 { on s0 enter S2
    on s7 enter S1
    on s4 if g1 enter C0
    on s5 enter S5
    on s3 enter S5
    on s8 enter C0 }
  state S2 { on s4 enter S3
    on s0 enter C0 }
  state S3 { on s0 enter S4
    on s6 enter S4 }
  state S4 { on s1 enter S5 }
  state S5 { on s0 enter S6 }
  state S6 { on s4 enter S7
    on s2 if g0 enter S7
    on s0 enter S4
    on s1 if g1 enter S7
    on s5 enter S6
    on s3 enter S7 }
  state S7 { on s1 enter S8 }
  state S8 { on s7 enter C0
    on s6 if g0 enter C1 }
}
module M {
module N {
dictionary struct BBS5 { f0: M.S3 }
}
}
