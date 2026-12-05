module M {
dictionary array A4 = [2] M.BBS2
}
port P9(a0: F32)
module M {
active component C16 {
  param set port prmSetOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  param get port prmGetOut
  product request port productRequestOut
  text event port textEventOut
  time get port timeGetOut
  command recv port cmdIn
  product get port productGetOut
  event port eventOut
  telemetry port tlmOut
  product send port productSendOut
  guarded input port pi0: [3] M.P10
  output port po1: M.P12
  output port po2: [1] M.P12
  sync input port pi3: [6] M.P11
  sync input port pi4: [3] M.P11
  async command NOP
  telemetry ch0: U16
  telemetry ch1: M.A6 update on change
  telemetry ch2: F32 id 0x6
  telemetry ch3: M.BBS1 id 0x9
  telemetry ch4: M.BBS2 update on change
  telemetry ch5: F64
  telemetry ch6: M.BBA8 update on change
  telemetry ch7: M.BBS2
  telemetry ch8: M.A6 id 0x18 update on change
  event ev0(a0: U64) severity diagnostic format "e {}"
  event ev1(a0: I16, a1: I8) severity activity high format "e {} {}"
  event ev2() severity diagnostic format "e"
  event ev3() severity activity high format "e"
  event ev4(a0: bool, a1: M.N.S3) severity activity high format "e {} {}"
  guarded command cmd0(a0: F32, a1: M.A6)
  guarded command cmd1(a0: F64)
  guarded command cmd2()
  sync command cmd3(a0: M.N.S3)
  guarded command cmd4(a0: M.BBA8, a1: M.A4)
  param prm0: F64 default 1 id 0x0
  param prm1: I64 default 1
  param prm2: I16 default 1 id 0x6
  param prm3: I16 default 1
  param prm4: U32 default 1 id 0xC
  param prm5: F32 default 1 id 0xF
  param prm6: U32 default 1
  param prm7: F64 default 1
  param prm8: U8 default 1 id 0x18
  product record rec0: M.BBS1 id 0x0
  product record rec1: U32
  product record rec2: M.A4 id 0x6
  product record rec3: I32
  product record rec4: M.BBA8 id 0xC
  product record rec5: F64 id 0xF
  product record rec6: F32
  product record rec7: M.BBA8 id 0x15
  product record rec8: M.BBS2 id 0x18
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5 id 0xF
  internal port ip0(a0: U8)
  internal port ip1(a0: M.BBA8, a1: M.A4)
  internal port ip2()
  internal port ip3()
  internal port ip4(a0: M.BBS2, a1: M.BBS2)
  state machine instance smi0: M.SM13
  state machine instance smi1: M.N.SM14
}
}
module M {
passive component C18 {
  command recv port cmdIn
  product get port productGetOut
  param set port prmSetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  event port eventOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  product request port productRequestOut
  param get port prmGetOut
  time get port timeGetOut
  text event port textEventOut
  product send port productSendOut
  param prm2: U16 default 1
  telemetry ch7: I16 update on change
  param prm24: F32 default 1
  product record rec4: U64
  output port po11: [2] M.P10
  event ev1(a0: F32, a1: M.BBS1) severity warning low format "e {} {}"
  param prm19: I64 default 1
  output port po9: [6] M.P12
  telemetry ch17: I16 update on change
  param prm27: U8 default 1
  telemetry ch31: F64
  param prm21: U64 default 1
  param prm18: U64 default 1
  param prm31: I8 default 1
  telemetry ch6: U32 update on change
  product record rec3: M.N.S3
  product record rec2: M.A4
  telemetry ch10: I32 update on change
  telemetry ch3: M.A4
  event ev3(a0: M.BBS1, a1: M.N.S3) severity activity high format "e {} {}"
  sync command cmd2(a0: I8)
  param prm8: F32 default 1
  telemetry ch16: F32
  product record rec5: M.BBS2
  guarded input port pi7: M.P10
  param prm12: I64 default 1
  output port po5: [6] M.P10
  telemetry ch11: I8 update on change
  param prm13: F64 default 1
  param prm22: I32 default 1
  param prm20: U8 default 1
  param prm4: I16 default 1
  telemetry ch14: F32 update on change
  telemetry ch4: M.BBS2 update on change
  telemetry ch25: I64 update on change
  event ev5() severity activity high format "e"
  telemetry ch15: I64
  telemetry ch0: M.BBA8 update on change
  telemetry ch2: U64
  telemetry ch5: M.N.S3 update on change
  param prm16: F64 default 1
  param prm6: I32 default 1
  telemetry ch23: I8 update on change
  telemetry ch12: M.BBS2
  telemetry ch1: F32 update on change
  telemetry ch13: M.N.S3
  guarded input port pi10: [6] P9
  telemetry ch8: U64
  telemetry ch28: M.BBS1 update on change
  param prm23: I32 default 1
  param prm30: F64 default 1
  telemetry ch32: I64 update on change
  sync command cmd1(a0: M.A6)
  telemetry ch30: M.A6 update on change
  sync input port pi1: [6] P9
  param prm33: U64 default 1
  telemetry ch24: M.BBS2
  sync input port pi3: [2] M.P11
  product container cont1
  guarded command cmd0(a0: M.N.S3)
  telemetry ch18: I8
  sync command cmd5(a0: M.BBS2, a1: M.N.S3)
  param prm10: I32 default 1
  event ev0() severity warning low format "e"
  param prm28: I64 default 1
  telemetry ch20: bool
  param prm9: F64 default 1
  telemetry ch26: M.A6 update on change
  event ev4() severity diagnostic format "e"
  param prm11: I8 default 1
  output port po2: [6] M.P11
  param prm5: F64 default 1
  telemetry ch27: I32 update on change
  sync command cmd4(a0: bool)
  guarded input port pi4: [2] M.P11
  param prm3: I16 default 1
  param prm25: U16 default 1
  product container cont2
  telemetry ch22: U64
  output port po0: P9
  telemetry ch19: U16
  param prm7: U16 default 1
  telemetry ch9: I64
  param prm26: U32 default 1
  param prm15: U32 default 1
  telemetry ch21: U8
  param prm32: U8 default 1
  param prm17: U32 default 1
  param prm0: F32 default 1
  product container cont0
  output port po6: [3] M.P10
  sync input port pi8: M.P12
  param prm29: U8 default 1
  product record rec1: bool
  event ev2(a0: U16, a1: F32) severity warning low format "e {} {}"
  param prm1: U64 default 1
  telemetry ch29: I8
  sync command cmd3(a0: I16)
  param prm14: I16 default 1
  product record rec0: M.N.S3 array
}
}
module M {
queued component C20 {
  param get port prmGetOut
  param set port prmSetOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  product send port productSendOut
  time get port timeGetOut
  product request port productRequestOut
  product get port productGetOut
  telemetry port tlmOut
  event port eventOut
  text event port textEventOut
  command recv port cmdIn
  command resp port cmdResponseOut
  output port po0: [1] M.P11
  output port po1: [6] P9
  output port po2: M.P11
  output port po3: [2] M.P12
  async input port pi4: [6] M.P12
  output port po5: M.P10
  import M.If15
  telemetry ch0: M.BBS1 id 0x0 update on change
  telemetry ch1: I64 id 0x3 update on change
  telemetry ch2: M.A6 id 0x6 update on change
  telemetry ch3: I16
  telemetry ch4: I64 update on change
  telemetry ch5: U16
  telemetry ch6: U16 id 0x12 update on change
  telemetry ch7: U16 id 0x15 update on change
  telemetry ch8: U8 id 0x18 update on change
  event ev0() severity warning low format "e"
  event ev1(a0: U64) severity activity high format "e {}"
  event ev2(a0: U16, a1: U16) severity warning low format "e {} {}"
  param prm0: F64 default 1 id 0x0
  param prm1: I64 default 1
  param prm2: U32 default 1
  param prm3: U16 default 1 id 0x9
  param prm4: F64 default 1 id 0xC
  param prm5: U64 default 1
  product record rec0: M.N.S3 array id 0x0
  product record rec1: I32 id 0x3
  product container cont0 id 0x0
  product container cont1 id 0x3
  internal port ip0(a0: M.BBS1, a1: M.BBS1)
  internal port ip1(a0: M.A4, a1: I8)
  internal port ip2()
  internal port ip3()
  internal port ip4()
}
}
module M {
active component C21 {
  product send port productSendOut
  time get port timeGetOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  command recv port cmdIn
  event port eventOut
  sync product recv port productRecvIn
  product request port productRequestOut
  text event port textEventOut
  param set port prmSetOut
  product get port productGetOut
  command reg port cmdRegOut
  param get port prmGetOut
  guarded input port pi1: [3] M.P12
  output port po2: [2] M.P12
  state machine instance smi6: M.N.SM14
  output port po16: [6] P9
  state machine instance smi0: M.SM13
  telemetry ch5: F64
  internal port ip5()
  output port po0: [1] M.P11
  param prm1: U32 default 1
  internal port ip7(a0: U16)
  product container cont0
  event ev1(a0: U8, a1: F64) severity warning low format "e {} {}"
  event ev0() severity warning low format "e"
  state machine instance smi3: M.SM13
  telemetry ch3: I8 update on change
  param prm0: U64 default 1
  internal port ip3(a0: I64, a1: bool)
  internal port ip6(a0: M.BBS2, a1: M.BBS1)
  param prm2: U32 default 1
  output port po15: [2] P9
  telemetry ch0: I32
  guarded command cmd0(a0: M.BBS2)
  output port po11: M.P11
  output port po14: [6] M.P10
  async input port pi10: P9
  guarded input port pi3: P9
  internal port ip0(a0: M.A6)
  state machine instance smi5: M.SM13
  internal port ip2(a0: U32)
  internal port ip1()
  output port po9: M.P12
  state machine instance smi4: M.N.SM14
  output port po8: [3] M.P11
  event ev3(a0: F64) severity warning low format "e {}"
  output port po12: [2] M.P10
  internal port ip4()
  telemetry ch4: U8 update on change
  state machine instance smi1: M.N.SM14
  output port po6: M.P11
  state machine instance smi8: M.N.SM14
  telemetry ch2: M.BBS1 update on change
  event ev5(a0: F64, a1: M.BBA8) severity warning low format "e {} {}"
  sync input port pi5: [1] P9
  product record rec0: M.A6 array
  event ev2() severity activity high format "e"
  telemetry ch1: U32 update on change
  import M.If15
  internal port ip8(a0: F32)
  guarded input port pi13: [2] P9
  guarded input port pi7: [6] P9
  guarded input port pi4: [1] M.P10
  state machine instance smi7: M.SM13
  state machine instance smi2: M.SM13
  event ev4(a0: M.N.S3) severity warning low format "e {}"
}
}
module M {
module N {
instance i22: M.C16 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
module M {
module N {
deployment topology Top23 {
  instance M.N.i22
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {

  }
  connections G1 {

  }
  connections G2 {

  }
  connections G3 {

  }
  connections G4 {

  }
  connections G5 {

  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.N.i22.ch3
    }
    packet Pk1 group 1 {
      M.N.i22.ch4
    }
    packet Pk2 group 1 {
      M.N.i22.ch6
    }
    packet Pk3 id 6 group 1 {
      M.N.i22.ch7
    }
    packet Pk4 id 8 group 3 {
      M.N.i22.ch0
    }
    packet Pk5 id 10 group 1 {
      M.N.i22.ch2
    }
    packet Pk6 id 12 group 1 {
      M.N.i22.ch5
    }
    packet Pk7 group 1 {
      M.N.i22.ch8
    }
    packet Pk8 id 16 group 0 {
      M.N.i22.ch1
    }
    packet Pk9 group 0 {
      
    }
    packet Pk10 group 1 {
      M.N.i22.ch4
    }
    packet Pk11 id 22 group 2 {
      
    }
    packet Pk12 id 24 group 3 {
      
    }
    packet Pk13 id 26 group 3 {
      
    }
    packet Pk14 id 28 group 1 {
      
    }
    packet Pk15 id 30 group 3 {
      
    }
    packet Pk16 group 3 {
      
    }
    packet Pk17 id 34 group 1 {
      M.N.i22.ch4
    }
    packet Pk18 group 3 {
      
    }
    packet Pk19 id 38 group 2 {
      M.N.i22.ch2
    }
    packet Pk20 group 1 {
      
    }
    packet Pk21 id 42 group 3 {
      
    }
    packet Pk22 id 44 group 2 {
      
    }
    packet Pk23 id 46 group 3 {
      
    }
    packet Pk24 id 48 group 3 {
      
    }
    packet Pk25 id 50 group 3 {
      
    }
    packet Pk26 group 0 {
      
    }
    packet Pk27 group 1 {
      
    }
    packet Pk28 group 3 {
      
    }
    packet Pk29 id 58 group 3 {
      
    }
    packet Pk30 id 60 group 1 {
      
    }
    packet Pk31 id 62 group 0 {
      
    }
    packet Pk32 id 64 group 2 {
      
    }
    packet Pk33 id 66 group 2 {
      
    }
  } omit {
    
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      M.N.i22.ch8
    }
    packet Pk1 id 2 group 3 {
      M.N.i22.ch2
    }
    packet Pk2 id 4 group 1 {
      M.N.i22.ch7
    }
    packet Pk3 id 6 group 1 {
      M.N.i22.ch3
    }
    packet Pk4 group 0 {
      
    }
    packet Pk5 group 0 {
      
    }
  } omit {
    M.N.i22.ch1
    M.N.i22.ch4
    M.N.i22.ch0
    M.N.i22.ch5
    M.N.i22.ch6
  }
  telemetry packets PS2 {
    packet Pk0 group 1 {
      M.N.i22.ch7
    }
    packet Pk1 group 0 {
      M.N.i22.ch3
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 group 1 {
      
    }
    packet Pk4 id 8 group 3 {
      
    }
    packet Pk5 group 0 {
      
    }
    packet Pk6 id 12 group 0 {
      
    }
    packet Pk7 id 14 group 3 {
      
    }
    packet Pk8 group 2 {
      
    }
    packet Pk9 group 3 {
      
    }
    packet Pk10 group 0 {
      
    }
    packet Pk11 id 22 group 1 {
      
    }
    packet Pk12 group 2 {
      
    }
    packet Pk13 id 26 group 3 {
      
    }
    packet Pk14 group 2 {
      
    }
    packet Pk15 id 30 group 2 {
      
    }
    packet Pk16 group 3 {
      
    }
  } omit {
    M.N.i22.ch1
    M.N.i22.ch8
    M.N.i22.ch2
    M.N.i22.ch0
    M.N.i22.ch5
    M.N.i22.ch4
    M.N.i22.ch6
  }
  telemetry packets PS3 {
    packet Pk0 group 3 {
      M.N.i22.ch7
      M.N.i22.ch7
    }
    packet Pk1 group 0 {
      M.N.i22.ch6
    }
    packet Pk2 id 4 group 1 {
      M.N.i22.ch5
    }
    packet Pk3 id 6 group 1 {
      M.N.i22.ch4
    }
    packet Pk4 id 8 group 2 {
      M.N.i22.ch3
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 group 3 {
      
    }
    packet Pk7 id 14 group 2 {
      
    }
    packet Pk8 group 1 {
      
    }
    packet Pk9 id 18 group 3 {
      
    }
    packet Pk10 id 20 group 3 {
      
    }
    packet Pk11 group 3 {
      
    }
    packet Pk12 id 24 group 2 {
      
    }
    packet Pk13 id 26 group 0 {
      
    }
    packet Pk14 group 1 {
      
    }
    packet Pk15 group 2 {
      
    }
    packet Pk16 id 32 group 3 {
      
    }
    packet Pk17 group 3 {
      
    }
    packet Pk18 group 3 {
      
    }
    packet Pk19 id 38 group 1 {
      
    }
    packet Pk20 id 40 group 2 {
      
    }
    packet Pk21 id 42 group 3 {
      
    }
    packet Pk22 group 3 {
      
    }
    packet Pk23 id 46 group 0 {
      
    }
    packet Pk24 group 3 {
      
    }
    packet Pk25 id 50 group 1 {
      
    }
    packet Pk26 id 52 group 2 {
      
    }
    packet Pk27 id 54 group 3 {
      
    }
    packet Pk28 group 0 {
      
    }
    packet Pk29 group 1 {
      
    }
    packet Pk30 id 60 group 2 {
      
    }
    packet Pk31 id 62 group 0 {
      
    }
    packet Pk32 group 3 {
      
    }
  } omit {
    M.N.i22.ch8
    M.N.i22.ch0
    M.N.i22.ch2
    M.N.i22.ch1
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 1 {
      M.N.i22.ch7
      M.N.i22.ch2
    }
    packet Pk1 id 2 group 2 {
      M.N.i22.ch6
      M.N.i22.ch3
    }
    packet Pk2 group 2 {
      M.N.i22.ch8
    }
    packet Pk3 id 6 group 3 {
      M.N.i22.ch5
    }
    packet Pk4 id 8 group 0 {
      M.N.i22.ch1
    }
    packet Pk5 id 10 group 3 {
      M.N.i22.ch0
    }
  } omit {
    M.N.i22.ch4
  }
}
}
}
