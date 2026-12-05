module K {
constant c1 = 34
}
module M {
dictionary struct S2 { f3: F32, f2: [1] U64, f1: I64, f0: F32 }
}
module K {
struct S3 { f0: M.S2, f1: U32, f3: M.S2, f2: M.S2 }
}
include "inc.fppi"
module M {
port P5(a0: M.S2, a1: U32, ref a2: I8)
}
module M {
port P6(a0: string, a1: I8, a2: string)
}
module K {
port P7(a0: M.S2, a1: K.S3, a2: M.S2)
}
state machine SM8 {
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
  signal s9
  signal s10
  signal s11
  initial enter S0
  state S0 { on s10 enter S1
    on s9 enter S3
    on s1 if g1 enter S2 }
  state S1 { on s0 enter S2
    on s6 enter S3
    on s7 if g1 enter S2
    on s11 if g1 enter S1
    on s3 enter S4 }
  state S2 { on s7 enter S3
    on s6 enter S3
    on s9 enter S1
    on s11 enter S4
    on s8 if g0 enter S2
    on s1 enter S3 }
  state S3 { on s1 enter S4 }
  state S4 { on s6 enter S4
    on s3 enter S0
    initial enter Sub4
    state Sub4 }
}
module M {
queued component C9 {
  product get port productGetOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  command recv port cmdIn
  time get port timeGetOut
  param set port prmSetOut
  product send port productSendOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  product request port productRequestOut
  command reg port cmdRegOut
  param get port prmGetOut
  output port po0: [6] K.P7
  output port po1: [1] K.P7
  guarded input port pi2: [3] M.P5
  output port po3: [3] M.P5
  guarded input port pi4: [3] M.P5
  output port po5: [3] M.P5
  guarded input port pi6: M.P6
  sync input port pi7: M.P5
  output port po8: K.P7
  sync input port pi9: [3] M.P6
  output port po10: [1] M.P6
  sync input port pi11: [6] K.P7
  async command NOP
  telemetry ch0: K.S3 id 0x0
  event ev0(a0: U64) severity activity high format "e {}"
  event ev1(a0: K.S3) severity warning low format "e {}"
  event ev2(a0: K.S3) severity warning low format "e {}"
  event ev3(a0: I16, a1: I16) severity activity high format "e {} {}"
  event ev4(a0: M.S2, a1: K.S3) severity diagnostic id 0xC format "e {} {}"
  event ev5() severity diagnostic id 0xF format "e"
  event ev6() severity diagnostic format "e"
  event ev7(a0: K.S3, a1: K.S3) severity warning low format "e {} {}"
  event ev8() severity activity high id 0x18 format "e"
  async command cmd0(a0: M.S2)
  guarded command cmd1(a0: M.S2, a1: M.S4)
  async command cmd2(a0: I64, a1: F32)
  guarded command cmd3(a0: I16, a1: K.S3)
  async command cmd4(a0: M.S4)
  sync command cmd5(a0: M.S4, a1: M.S4)
  async command cmd6()
  sync command cmd7(a0: M.S2)
  guarded command cmd8(a0: M.S4)
  param prm0: I16 default 1 id 0x0
  param prm1: I8 default 1
  param prm2: U8 default 1 id 0x6
  product record rec0: K.S3 array id 0x0
  product record rec1: M.S2
  product record rec2: I8 array
  product record rec3: bool array id 0x9
  product record rec4: M.S4 id 0xC
  product record rec5: M.S4 id 0xF
  product record rec6: M.S4
  product record rec7: M.S2
  product record rec8: K.S3 id 0x18
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
  product container cont9
  product container cont10 id 0x1E
  product container cont11
  state machine instance smi0: SM8
  state machine instance smi1: SM8
  state machine instance smi2: SM8
  state machine instance smi3: SM8
  state machine instance smi4: SM8
}
}
module M {
passive component C10 {
  param set port prmSetOut
  text event port textEventOut
  product send port productSendOut
  time get port timeGetOut
  event port eventOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  product request port productRequestOut
  command resp port cmdResponseOut
  product get port productGetOut
  param get port prmGetOut
  command recv port cmdIn
  command reg port cmdRegOut
  output port po0: [3] M.P5
  guarded input port pi1: [2] M.P6
  guarded input port pi2: [6] M.P5
  output port po3: [6] M.P6
  output port po4: K.P7
  guarded input port pi5: [2] M.P5
  sync input port pi6: M.P6
  output port po7: K.P7
  output port po8: K.P7
  sync input port pi9: [6] M.P5
  output port po10: [6] K.P7
  output port po11: [6] K.P7
  output port po12: [6] K.P7
  output port po13: [3] M.P5
  output port po14: [3] M.P5
  output port po15: [6] M.P5
  output port po16: [1] M.P5
  sync input port pi17: [3] M.P5
  guarded input port pi18: [1] K.P7
  sync input port pi19: [2] M.P6
  output port po20: [3] M.P6
  sync input port pi21: [3] M.P6
  output port po22: [1] M.P5
  sync input port pi23: [6] K.P7
  sync input port pi24: [6] M.P5
  output port po25: [2] K.P7
  output port po26: [1] M.P6
  output port po27: [6] M.P6
  guarded input port pi28: [2] M.P6
  output port po29: [6] K.P7
  sync input port pi30: [3] K.P7
  sync input port pi31: [6] K.P7
  guarded input port pi32: [6] M.P6
  telemetry ch0: I64 update on change
  telemetry ch1: U8 id 0x3
  telemetry ch2: M.S2 id 0x6
  event ev0(a0: M.S4) severity diagnostic format "e {}"
  event ev1() severity diagnostic format "e"
  event ev2() severity diagnostic id 0x6 format "e"
  event ev3(a0: M.S4) severity diagnostic format "e {}"
  event ev4(a0: I8, a1: I8) severity warning low id 0xC format "e {} {}"
  event ev5() severity activity high id 0xF format "e"
  guarded command cmd0(a0: M.S4)
  sync command cmd1(a0: F32)
  param prm0: F32 default 1
  param prm1: F32 default 1
  param prm2: F32 default 1 id 0x6
  param prm3: F32 default 1 id 0x9
  param prm4: I32 default 1 id 0xC
  param prm5: U16 default 1 id 0xF
  param prm6: I32 default 1 id 0x12
  param prm7: I32 default 1
  param prm8: F64 default 1 id 0x18
  product record rec0: M.S2 id 0x0
  product record rec1: M.S2 id 0x3
  product record rec2: I64 array
  product record rec3: M.S4 id 0x9
  product record rec4: K.S3 array id 0xC
  product record rec5: I16 id 0xF
  product record rec6: I8 id 0x12
  product record rec7: M.S4 array id 0x15
  product record rec8: M.S4 id 0x18
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8 id 0x18
}
}
module M {
active component C11 {
  param get port prmGetOut
  text event port textEventOut
  command reg port cmdRegOut
  product send port productSendOut
  time get port timeGetOut
  product request port productRequestOut
  command recv port cmdIn
  event port eventOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  param set port prmSetOut
  product get port productGetOut
  sync product recv port productRecvIn
  product record rec6: M.S4
  telemetry ch1: M.S4 update on change
  event ev1() severity warning low format "e"
  param prm10: I8 default 1
  param prm31: I16 default 1
  event ev6(a0: M.S4) severity diagnostic format "e {}"
  param prm29: U64 default 1
  param prm16: F64 default 1
  param prm27: I64 default 1
  param prm8: I64 default 1
  telemetry ch8: U16 update on change
  param prm2: U32 default 1
  param prm18: I32 default 1
  sync command cmd4(a0: F32, a1: M.S4)
  telemetry ch6: I8 update on change
  product record rec5: M.S2 array
  product record rec4: I32 array
  telemetry ch5: U8
  telemetry ch3: bool update on change
  output port po0: [6] M.P6
  event ev7() severity activity high format "e"
  product record rec9: M.S2
  product record rec8: K.S3 array
  param prm26: I8 default 1
  param prm28: I32 default 1
  param prm13: U8 default 1
  param prm23: F64 default 1
  product record rec11: M.S2 array
  param prm22: F64 default 1
  telemetry ch0: U32
  param prm14: I16 default 1
  event ev12() severity activity high format "e"
  param prm24: U32 default 1
  output port po5: [6] M.P6
  param prm21: U64 default 1
  param prm3: I16 default 1
  param prm12: U8 default 1
  telemetry ch7: bool
  telemetry ch2: I8
  async command cmd0(a0: M.S2, a1: I16)
  param prm15: I8 default 1
  product record rec3: U64 array
  event ev2() severity diagnostic format "e"
  event ev0(a0: string size 4) severity diagnostic format "e {}"
  output port po2: M.P5
  event ev5(a0: K.S3) severity diagnostic format "e {}"
  product record rec1: bool
  param prm11: U32 default 1
  product record rec13: I64
  event ev4() severity activity high format "e"
  product container cont0
  product record rec12: F32
  event ev16(a0: bool) severity activity high format "e {}"
  param prm0: I16 default 1
  event ev11() severity warning low format "e"
  guarded input port pi6: M.P6
  param prm1: F64 default 1
  event ev3() severity diagnostic format "e"
  guarded command cmd6(a0: M.S4)
  param prm9: U16 default 1
  product record rec14: I32
  sync command cmd8(a0: K.S3, a1: M.S4)
  event ev13(a0: I64) severity activity high format "e {}"
  param prm19: U32 default 1
  product record rec7: bool
  event ev15() severity diagnostic format "e"
  param prm6: U32 default 1
  product record rec15: U32 array
  param prm17: I8 default 1
  output port po1: [2] M.P5
  param prm20: I8 default 1
  param prm5: F32 default 1
  product record rec16: M.S4
  param prm30: U16 default 1
  event ev14(a0: M.S4, a1: I64) severity activity high format "e {} {}"
  output port po8: [2] K.P7
  guarded command cmd7()
  product record rec0: U16
  event ev8(a0: M.S4, a1: M.S4) severity diagnostic format "e {} {}"
  async command cmd1()
  sync command cmd5(a0: K.S3, a1: I64)
  event ev9(a0: I32) severity warning low format "e {}"
  event ev10() severity warning low format "e"
  param prm7: F64 default 1
  product record rec2: M.S4
  async command cmd3(a0: U8, a1: M.S4)
  param prm4: U16 default 1
  sync command cmd2()
  product record rec10: M.S2 array
  output port po3: M.P6
  guarded input port pi4: [3] M.P5
  internal port ip0(a0: U32, a1: M.S4)
  param prm32: U64 default 1
  output port po7: [6] K.P7
  async command NOP
  param prm25: F64 default 1
  telemetry ch4: I32 update on change
}
}
instance i12: M.C9 base id 0x10000 queue size 10
module M {
instance Aai13: M.C9 base id 0x20000 queue size 10
}
module M {
instance i14: M.C11 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module M {
instance i15: M.C10 base id 0x40000
}
instance i16: M.C9 base id 0x50000 queue size 10
module M {
deployment topology Top17 {
  instance i16
  instance M.Aai13
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp { M.Aai13, i16 }
  text event connections instance Fx.txtLog { i16, M.Aai13 }
  param connections instance Fx.prmDb { i16 }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      
    }
    packet Pk1 id 2 group 1 {
      
    }
    packet Pk2 id 4 group 3 {
      
    }
  } omit {
    M.Aai13.ch0
    i16.ch0
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      
    }
    packet Pk1 id 2 group 3 {
      
    }
    packet Pk2 id 4 group 1 {
      
    }
    packet Pk3 id 6 group 1 {
      
    }
    packet Pk4 id 8 group 0 {
      
    }
    packet Pk5 group 3 {
      
    }
    packet Pk6 id 12 group 3 {
      
    }
    packet Pk7 id 14 group 2 {
      
    }
    packet Pk8 group 2 {
      
    }
  } omit {
    i16.ch0
    M.Aai13.ch0
  }
  telemetry packets PS2 {
    packet Pk0 group 3 {
      M.Aai13.ch0
    }
    packet Pk1 id 2 group 1 {
      i16.ch0
    }
    packet Pk2 id 4 group 0 {
      
    }
    packet Pk3 group 2 {
      
    }
    packet Pk4 group 3 {
      
    }
    packet Pk5 id 10 group 3 {
      i16.ch0
    }
    packet Pk6 group 1 {
      
    }
    packet Pk7 id 14 group 3 {
      
    }
    packet Pk8 group 1 {
      
    }
  }
  telemetry packets PS3 {
    packet Pk0 group 0 {
      i16.ch0
    }
    packet Pk1 id 2 group 2 {
      
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 group 2 {
      
    }
    packet Pk4 group 0 {
      
    }
    packet Pk5 group 2 {
      i16.ch0
    }
    packet Pk6 group 3 {
      
    }
    packet Pk7 group 3 {
      
    }
    packet Pk8 id 16 group 1 {
      
    }
  } omit {
    M.Aai13.ch0
  }
  telemetry packets PS4 {
    packet Pk0 group 1 {
      
    }
    packet Pk1 id 2 group 0 {
      
    }
    packet Pk2 id 4 group 2 {
      
    }
    packet Pk3 id 6 group 3 {
      
    }
    packet Pk4 id 8 group 2 {
      
    }
    packet Pk5 group 1 {
      
    }
    packet Pk6 id 12 group 0 {
      
    }
    packet Pk7 id 14 group 1 {
      
    }
    packet Pk8 group 3 {
      
    }
    packet Pk9 id 18 group 0 {
      
    }
    packet Pk10 id 20 group 1 {
      
    }
    packet Pk11 group 0 {
      
    }
    packet Pk12 group 3 {
      
    }
    packet Pk13 group 2 {
      
    }
    packet Pk14 id 28 group 2 {
      
    }
    packet Pk15 id 30 group 1 {
      
    }
    packet Pk16 id 32 group 1 {
      
    }
    packet Pk17 id 34 group 2 {
      
    }
    packet Pk18 id 36 group 2 {
      
    }
    packet Pk19 id 38 group 0 {
      
    }
    packet Pk20 group 1 {
      
    }
    packet Pk21 group 0 {
      
    }
    packet Pk22 id 44 group 0 {
      
    }
    packet Pk23 id 46 group 1 {
      
    }
    packet Pk24 group 0 {
      
    }
    packet Pk25 group 2 {
      
    }
    packet Pk26 group 0 {
      
    }
    packet Pk27 group 3 {
      
    }
    packet Pk28 id 56 group 1 {
      
    }
    packet Pk29 group 0 {
      
    }
    packet Pk30 group 0 {
      
    }
    packet Pk31 id 62 group 0 {
      
    }
    packet Pk32 id 64 group 0 {
      
    }
    packet Pk33 id 66 group 2 {
      
    }
  } omit {
    M.Aai13.ch0
    i16.ch0
  }
}
}
module M {
module N {
deployment topology Top18 {
  instance M.Aai13
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp { M.Aai13 }
  telemetry connections instance Fx.tlmDb
  time connections instance Fx.timeSrc { M.Aai13 }
  text event connections instance Fx.txtLog
  param connections instance Fx.prmDb
  event connections instance Fx.evLog
  connections G0 {
    M.Aai13.po5 -> M.Aai13.pi2[1]
    M.Aai13.po0[0] -> M.Aai13.pi11[1]
    M.Aai13.po0 -> M.Aai13.pi11
    M.Aai13.po1 -> M.Aai13.pi11
    M.Aai13.po8[0] -> M.Aai13.pi11[5]
  }
  connections G1 {
    M.Aai13.po0[2] -> M.Aai13.pi11[4]
    M.Aai13.po10 -> M.Aai13.pi6[0]
    M.Aai13.po5 -> M.Aai13.pi7[0]
    M.Aai13.po0[3] -> M.Aai13.pi11[3]
  }
  connections G2 {
    M.Aai13.po5[2] -> M.Aai13.pi2
    M.Aai13.po3[0] -> M.Aai13.pi4
    M.Aai13.po3 -> M.Aai13.pi7[0]
  }
  connections G3 {
    M.Aai13.po3 -> M.Aai13.pi4
    M.Aai13.po0[4] -> M.Aai13.pi11[3]
    M.Aai13.po0 -> M.Aai13.pi11[4]
  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 group 1 {
      
    }
    packet Pk4 id 8 group 0 {
      
    }
    packet Pk5 id 10 group 2 {
      
    }
    packet Pk6 group 3 {
      
    }
    packet Pk7 group 0 {
      
    }
    packet Pk8 id 16 group 1 {
      
    }
  } omit {
    M.Aai13.ch0
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 id 6 group 3 {
      
    }
    packet Pk4 id 8 group 3 {
      
    }
    packet Pk5 group 0 {
      
    }
    packet Pk6 id 12 group 1 {
      
    }
  } omit {
    M.Aai13.ch0
  }
}
}
}
module K {
deployment topology BBTop19 {
  instance M.i14
  instance i16
  instance M.i15
  instance M.Aai13
  instance i12
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog { i16, M.i15, M.Aai13, M.i14 }
  connections G0 {
    M.i14.po5 -> M.i15.pi19[1]
    i12.po5 -> M.Aai13.pi2
    M.Aai13.po1[0] -> M.i15.pi18
    M.i14.po8[0] -> M.i15.pi23
    i12.po1 -> M.i15.pi30[2]
    M.i15.po0[0] -> M.Aai13.pi2
    M.i15.po16 -> M.Aai13.pi2[2]
    M.i14.po1[0] -> M.i14.pi4[0]
  }
  connections G1 {

  }
  connections G2 {
    i12.po5[1] -> M.i15.pi17
    M.i15.po20[0] -> i16.pi6
    M.i14.po8 -> M.Aai13.pi11
    M.i14.po5 -> M.i15.pi19[1]
    M.i15.po12 -> M.i15.pi23
    i12.po3 -> M.i15.pi5
    M.i14.po0[0] -> M.i15.pi1[1]
    M.Aai13.po0 -> M.i15.pi31[0]
    M.i14.po1 -> i16.pi7[0]
  }
  connections G3 {

  }
  connections G4 {
    i16.po0[0] -> M.i15.pi31
    M.Aai13.po8[0] -> i12.pi11
    M.i15.po22[0] -> i12.pi4[2]
    i16.po1[0] -> M.i15.pi18[0]
    M.i14.po5 -> M.i15.pi19[1]
    M.Aai13.po0 -> M.i15.pi18
    M.i14.po7 -> M.i15.pi31
  }
  connections G5 {
    i16.po5[0] -> M.i15.pi2
    i12.po5[2] -> M.i15.pi2
    M.i15.po15 -> i16.pi7
    M.i15.po0 -> i12.pi7
    M.i15.po14[0] -> M.Aai13.pi2[2]
  }
}
}
