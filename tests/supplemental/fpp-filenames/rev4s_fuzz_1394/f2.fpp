topology Top25 {
  instance M.i17
  instance K.i19
  import Top23
  instance M.i18
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc { M.i18 }
  telemetry connections instance Fx.tlmDb
  text event connections instance Fx.txtLog
  command connections instance Fx.cmdDisp { M.i18, M.i17, K.i19 }
  connections G0 {
    K.i19.po1 -> M.i18.pi2
    M.i18.po4 -> M.i18.pi0
    K.i19.po1 -> M.i18.pi5
  }
  connections G1 {
    M.i17.po3 -> M.i18.pi11
    M.i18.po4 -> M.i18.pi5
    M.i18.po4[2] -> M.i18.pi2[0]
    M.i17.po2 -> M.i18.pi11
    M.i17.po3[1] -> M.i18.pi0
  }
}
module M {
deployment topology BBTop22 {
  instance M.i18
  instance K.i19
  instance M.i17
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  event connections instance Fx.evLog
  connections G0 {
    M.i17.po2 -> K.i19.pi0
    K.i19.po1[0] -> K.i19.pi2[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i17.ch1
    }
    packet Pk1 group 2 {
      M.i18.ch1
    }
    packet Pk2 group 0 {
      K.i19.ch3
    }
    packet Pk3 id 6 group 2 {
      M.i17.ch4
    }
    packet Pk4 id 8 group 1 {
      M.i18.ch8
    }
    packet Pk5 id 10 group 3 {
      M.i18.ch0
    }
    packet Pk6 group 1 {
      M.i18.ch4
    }
    packet Pk7 group 2 {
      M.i18.ch3
    }
    packet Pk8 id 16 group 0 {
      
    }
    packet Pk9 group 1 {
      
    }
    packet Pk10 id 20 group 0 {
      M.i18.ch0
    }
    packet Pk11 id 22 group 0 {
      
    }
  } omit {
    M.i18.ch6
    M.i18.ch2
    M.i18.ch11
    K.i19.ch0
    M.i18.ch9
    M.i17.ch0
    M.i18.ch10
    K.i19.ch1
    M.i18.ch7
    K.i19.ch2
    M.i18.ch5
    M.i17.ch3
    M.i17.ch2
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      M.i18.ch6
    }
    packet Pk1 id 2 group 1 {
      K.i19.ch1
    }
    packet Pk2 group 1 {
      M.i18.ch8
    }
    packet Pk3 group 1 {
      M.i17.ch0
    }
    packet Pk4 id 8 group 2 {
      M.i17.ch2
    }
    packet Pk5 group 1 {
      
    }
    packet Pk6 group 2 {
      K.i19.ch1
    }
    packet Pk7 id 14 group 0 {
      
    }
    packet Pk8 id 16 group 3 {
      
    }
  } omit {
    M.i18.ch10
    M.i18.ch5
    M.i18.ch7
    M.i18.ch1
    M.i17.ch4
    K.i19.ch0
    M.i18.ch9
    M.i18.ch2
    M.i18.ch0
    K.i19.ch3
    M.i18.ch11
    M.i17.ch1
    M.i18.ch3
    M.i17.ch3
    M.i18.ch4
    K.i19.ch2
  }
}
}
module M {
enum E6 { K0, K1, K2, K3 }
}
module M {
module N {
struct S5 { f10: U32, f4: I16, f7: U64, f6: F64, f8: F64, f11: F64, f1: I16, f2: F32, f5: I64, f0: string size 13, f3: U8, f9: U64 }
}
}
module K {
queued component C15 {
  text event port textEventOut
  product send port productSendOut
  param set port prmSetOut
  event port eventOut
  telemetry port tlmOut
  product request port productRequestOut
  command recv port cmdIn
  product get port productGetOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  param get port prmGetOut
  command reg port cmdRegOut
  time get port timeGetOut
  guarded input port pi0: [6] M.N.P9
  output port po1: [2] M.N.P9
  async input port pi2: [6] M.N.P9
  telemetry ch0: U8 id 0x0
  telemetry ch1: M.A1 id 0x3
  telemetry ch2: I64 update on change
  telemetry ch3: U16 id 0x9 update on change
  async command cmd0()
  sync command cmd1(a0: M.S4)
  sync command cmd2(a0: M.A7, a1: F64)
  guarded command cmd3(a0: M.N.S5, a1: M.N.S5)
  async command cmd4(a0: M.E2, a1: U64)
  async command cmd5(a0: M.E2, a1: string size 28)
  sync command cmd6()
  async command cmd7()
  sync command cmd8()
  guarded command cmd9(a0: M.A7)
  sync command cmd10(a0: I32, a1: U16)
  async command cmd11()
  param prm0: I8 default 1
  param prm1: U16 default 1
  param prm2: U32 default 1 id 0x6
  param prm3: F64 default 1 id 0x9
  param prm4: I32 default 1 id 0xC
  param prm5: U32 default 1
  param prm6: U64 default 1 id 0x12
  param prm7: U32 default 1
  param prm8: U64 default 1
  param prm9: I64 default 1 id 0x1B
  param prm10: U16 default 1 id 0x1E
  param prm11: I16 default 1 id 0x21
  product record rec0: U8
  product record rec1: I8
  product record rec2: U32 array id 0x6
  product record rec3: M.A7
  product record rec4: M.A1 array
  product container cont0
  product container cont1
  product container cont2
  state machine instance smi0: SM10
  state machine instance smi1: SM10
}
}
