module K {
constant c2 = true
}
module M {
module N {
array A4 = [2] M.T3
}
}
dictionary enum E6: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
module K {
dictionary enum E9: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
struct S10 { f1: F64, f8: I16, f0: I64, f4: I64, f3: S7, f5: [1] U8, f2: U8, f7: I16, f6: U16 }
}
module K {
constant c11 = { m2 = true, m1 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m3 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m0 = 2.5 }
}
module M {
enum E12: I32 { K0, K1, K2, K3, K4, K5, K6 }
}
module K {
constant c14 = M.E12.K0
}
module M {
module N {
port P16(a0: I32, a1: U8, a2: I64)
}
}
module M {
port P17()
}
module M {
state machine SM18 {
  action a0
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  state S0 { on s3 if g1 do { a0 } enter S0
    on s1 do { a0 } }
}
}
module M {
active component C20 {
  command recv port cmdIn
  command reg port cmdRegOut
  product get port productGetOut
  param get port prmGetOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  product send port productSendOut
  param set port prmSetOut
  product request port productRequestOut
  time get port timeGetOut
  event port eventOut
  text event port textEventOut
  sync input port pi0: M.P17
  output port po1: M.N.P16
  async command NOP
  telemetry ch0: M.AaS8
  telemetry ch1: U32 id 0x3 update on change
  telemetry ch2: U8
  telemetry ch3: I16 id 0x9
  telemetry ch4: K.E13 id 0xC update on change
  telemetry ch5: I64
  telemetry ch6: U32 update on change
  event ev0(a0: U32, a1: U16) severity activity high format "e {} {}"
  event ev1(a0: M.S10) severity diagnostic format "e {}"
  event ev2(a0: E6, a1: M.N.A4) severity diagnostic format "e {} {}"
  event ev3() severity diagnostic format "e"
  event ev4(a0: S7) severity activity high format "e {}"
  event ev5(a0: U16, a1: M.S5) severity warning low format "e {} {}"
  event ev6() severity activity high id 0x12 format "e"
  event ev7() severity diagnostic id 0x15 format "e"
  event ev8(a0: M.S10) severity warning low id 0x18 format "e {}"
  event ev9(a0: U32, a1: M.AaS8) severity activity high format "e {} {}"
  event ev10(a0: M.T3) severity activity high format "e {}"
  event ev11(a0: E6, a1: U8) severity warning low format "e {} {}"
  event ev12(a0: bool) severity warning low format "e {}"
  event ev13(a0: I32, a1: M.N.A4) severity diagnostic format "e {} {}"
  event ev14() severity warning low id 0x2A format "e"
  event ev15(a0: K.E9) severity diagnostic format "e {}"
  event ev16(a0: I16, a1: M.T3) severity warning low format "e {} {}"
  guarded command cmd0()
  async command cmd1()
  sync command cmd2()
  sync command cmd3(a0: I16)
  async command cmd4()
  param prm0: I16 default 1
  param prm1: I64 default 1 id 0x3
  param prm2: F64 default 1
  param prm3: U64 default 1
  param prm4: I32 default 1
  param prm5: U16 default 1 id 0xF
  param prm6: I64 default 1
  param prm7: U64 default 1
  param prm8: I64 default 1
  param prm9: U16 default 1
  param prm10: F32 default 1 id 0x1E
  param prm11: I16 default 1
  param prm12: I64 default 1
  param prm13: U32 default 1
  param prm14: U16 default 1 id 0x2A
  param prm15: U32 default 1 id 0x2D
  param prm16: I32 default 1 id 0x30
  product record rec0: F32
  product record rec1: U8
  product record rec2: F64 id 0x6
  product record rec3: S7 id 0x9
  product record rec4: M.S10
  product record rec5: M.E12 array
  product record rec6: I16
  product record rec7: E6 id 0x15
  product record rec8: M.S10 array id 0x18
  product container cont0 id 0x0
  product container cont1
  internal port ip0(a0: U64, a1: E6)
  state machine instance smi0: SM19
}
}
module M {
queued component C21 {
  product request port productRequestOut
  command resp port cmdResponseOut
  command recv port cmdIn
  product send port productSendOut
  time get port timeGetOut
  product get port productGetOut
  event port eventOut
  telemetry port tlmOut
  param set port prmSetOut
  param get port prmGetOut
  sync product recv port productRecvIn
  text event port textEventOut
  command reg port cmdRegOut
  async input port pi23: [6] M.P17
  output port po19: [3] M.P17
  product container cont26
  product record rec16: M.S10 array
  async input port pi5: [2] M.P17
  product container cont6
  async input port pi13: [3] M.P17
  product record rec2: I32 array
  async input port pi24: M.P17
  async command cmd1()
  sync command cmd3()
  sync input port pi32: [6] M.N.P16
  product container cont29
  guarded input port pi28: [2] M.P15
  product container cont1
  product record rec13: U64
  product container cont23
  async input port pi26: [2] M.P17
  product container cont20
  product container cont22
  internal port ip0(a0: U8)
  output port po30: [3] M.P15
  guarded command cmd2(a0: F64, a1: E6)
  product container cont10
  internal port ip7()
  product record rec9: M.E12
  product container cont32
  product record rec6: F64
  async command cmd5(a0: I64)
  product container cont13
  output port po14: [2] M.P17
  state machine instance smi0: M.SM18
  product record rec0: U16
  product container cont3
  product container cont4
  product record rec15: M.S5
  product record rec4: U32
  output port po16: [1] M.P17
  product record rec7: M.N.A4
  output port po27: [6] M.P15
  product container cont16
  async input port pi25: [1] M.P17
  output port po8: [2] M.N.P16
  async input port pi18: M.P15
  sync command cmd6(a0: U64, a1: E6)
  product record rec1: M.AaS8
  telemetry ch0: I8
  guarded command cmd0(a0: S7)
  internal port ip1(a0: M.AaS8)
  product container cont24
  async input port pi29: [2] M.N.P16
  output port po11: [2] M.P15
  product container cont14
  product container cont28
  event ev2(a0: M.S5, a1: K.E13) severity warning low format "e {} {}"
  internal port ip4(a0: E6)
  async input port pi0: [2] M.P15
  event ev3() severity activity high format "e"
  event ev0(a0: M.N.A4, a1: M.S5) severity diagnostic format "e {} {}"
  product record rec12: U8
  product container cont31
  internal port ip2(a0: string size 22, a1: M.E12)
  product container cont33
  product container cont12
  sync input port pi7: [2] M.P15
  product container cont17
  output port po10: [3] M.P15
  event ev1() severity warning low format "e"
  product container cont2
  product container cont11
  output port po3: [1] M.P15
  product container cont18
  output port po6: [6] M.P17
  sync input port pi20: [2] M.P17
  async input port pi31: M.N.P16
  product record rec5: M.N.A4 array
  param prm2: U8 default 1
  product container cont7
  product record rec14: S7
  product container cont0
  product container cont8
  output port po15: [3] M.P15
  product container cont27
  sync input port pi17: [6] M.N.P16
  guarded input port pi21: M.N.P16
  sync input port pi22: M.P17
  product record rec11: M.AaS8
  internal port ip8(a0: K.E13)
  param prm1: F64 default 1
  async command cmd4(a0: S7)
  product container cont9
  product container cont21
  product container cont30
  internal port ip6(a0: M.N.A4, a1: F64)
  product container cont5
  product container cont25
  internal port ip3(a0: K.E9)
  product record rec8: F64
  param prm0: I64 default 1
  sync input port pi9: M.N.P16
  internal port ip5(a0: U32, a1: I16)
  product container cont19
  sync input port pi1: [2] M.P17
  param prm3: U8 default 1
  output port po4: [2] M.P15
  async input port pi12: M.P15
  param prm4: U64 default 1
  product record rec10: U64
  guarded input port pi2: [1] M.N.P16
  product container cont15
  product record rec3: U8
}
}
module M {
module N {
passive component C22 {
  command reg port cmdRegOut
  sync product recv port productRecvIn
  event port eventOut
  telemetry port tlmOut
  product request port productRequestOut
  time get port timeGetOut
  command recv port cmdIn
  param get port prmGetOut
  product send port productSendOut
  param set port prmSetOut
  text event port textEventOut
  product get port productGetOut
  command resp port cmdResponseOut
  guarded input port pi0: [2] M.P17
  output port po1: [6] M.P17
  output port po2: M.N.P16
  output port po3: [3] M.N.P16
  output port po4: [1] M.N.P16
  output port po5: [1] M.P17
  guarded input port pi6: [2] M.P15
  telemetry ch0: E6 id 0x0
  telemetry ch1: I8 update on change
  telemetry ch2: E6 id 0x6 update on change
  telemetry ch3: U32 update on change
  telemetry ch4: F32
  event ev0(a0: U8, a1: S7) severity activity high format "e {} {}"
  event ev1() severity activity high format "e"
  event ev2(a0: S7) severity activity high format "e {}"
  event ev3(a0: U64, a1: I32) severity diagnostic format "e {} {}"
  event ev4() severity warning low format "e"
  event ev5() severity warning low id 0xF format "e"
  guarded command cmd0(a0: M.E12, a1: F32)
  sync command cmd1(a0: I32)
  sync command cmd2(a0: F64, a1: F64)
  sync command cmd3(a0: S7)
  sync command cmd4(a0: M.S5)
  guarded command cmd5(a0: M.E12)
  param prm0: F32 default 1 id 0x0
  param prm1: U8 default 1 id 0x3
  param prm2: U32 default 1 id 0x6
  param prm3: F64 default 1 id 0x9
  param prm4: I64 default 1 id 0xC
  param prm5: U16 default 1
  param prm6: I32 default 1
  product record rec0: M.AaS8 id 0x0
  product record rec1: U64 array id 0x3
  product record rec2: U8 id 0x6
  product record rec3: M.AaS8 id 0x9
  product record rec4: K.E9 id 0xC
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
}
}
}
module M {
instance i23: M.C21 base id 0x10000 queue size 10
}
instance i24: M.C20 base id 0x20000 queue size 10 stack size 1024 priority 5
module M {
instance i26: M.C21 base id 0x40000 queue size 10
}
instance i27: M.C20 base id 0x50000 queue size 10 stack size 1024 priority 5
module M {
instance i30: M.C20 base id 0x80000 queue size 10 stack size 1024 priority 5
}
instance i32: M.N.C22 base id 0xA0000
module M {
instance i33: M.C20 base id 0xB0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i37: M.N.C22 base id 0xF0000
}
module M {
instance i38: M.C21 base id 0x100000 queue size 10
}
instance i41: M.N.C22 base id 0x130000
module M {
instance i42: M.C20 base id 0x140000 queue size 10 stack size 1024 priority 5
}
module M {
instance i46: M.N.C22 base id 0x180000
}
module K {
instance i51: M.C20 base id 0x1D0000 queue size 10 stack size 1024 priority 5
}
instance i52: M.C20 base id 0x1E0000 queue size 10 stack size 1024 priority 5
module K {
instance i53: M.C20 base id 0x1F0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i54: M.C20 base id 0x200000 queue size 10 stack size 1024 priority 5
}
instance Aai55: M.C21 base id 0x210000 queue size 10
module M {
instance i56: M.C20 base id 0x220000 queue size 10 stack size 1024 priority 5
}
module M {
topology Top58 {
  instance M.i46
  instance M.i23
  instance K.i53
  instance M.i37
  connections G0 {
    M.i37.po2[0] -> M.i23.pi21[0]
    M.i23.po11[0] -> M.i23.pi12
    K.i53.po1[0] -> M.i23.pi21
    M.i37.po1[0] -> M.i23.pi23
    M.i37.po3 -> M.i23.pi17
    M.i37.po3[1] -> M.i23.pi17[5]
    M.i46.po5 -> M.i23.pi1
  }
  connections G1 {
    M.i23.po11 -> M.i23.pi0[0]
    M.i23.po14[0] -> M.i23.pi1
    M.i23.po6[0] -> M.i23.pi13[1]
    M.i37.po3[2] -> M.i23.pi21
    M.i46.po1[0] -> M.i37.pi0[0]
    M.i46.po1[1] -> M.i23.pi23[5]
    M.i46.po2 -> M.i23.pi32
    M.i37.po1 -> K.i53.pi0[0]
    M.i23.po6[1] -> M.i23.pi1[0]
    M.i23.po10 -> M.i23.pi12
    M.i46.po3[0] -> M.i23.pi2[0]
    M.i23.po3 -> M.i46.pi6
    M.i37.po1 -> M.i23.pi5[1]
    M.i46.po4[0] -> M.i23.pi21[0]
    M.i37.po4[0] -> M.i23.pi29[0]
    M.i23.po6 -> M.i23.pi13
    M.i37.po1 -> M.i23.pi1[0]
    M.i37.po1 -> M.i23.pi13
    M.i37.po5 -> M.i23.pi1
    M.i46.po1[2] -> M.i23.pi5
  }
}
}
deployment topology Top59 {
  instance M.i42
  instance K.i53
  instance Aai55
  instance M.i49
  instance M.i26
  instance i48
  instance i40
  instance K.i35
  instance M.i43
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog
  connections G0 {
    M.i42.po1 -> M.i43.pi9[0]
    K.i35.po1[0] -> M.i49.pi32
    Aai55.po6[0] -> M.i26.pi22[0]
    M.i26.po15 -> M.i26.pi0
    K.i53.po1 -> M.i26.pi2[0]
    i40.po1[0] -> M.i43.pi31[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.i42.ch3
      K.i53.ch0
      M.i42.ch5
    }
    packet Pk1 id 2 group 3 {
      K.i35.ch1
      i40.ch0
      M.i42.ch2
      i40.ch0
    }
    packet Pk2 group 0 {
      K.i53.ch3
      K.i35.ch4
      K.i53.ch4
    }
    packet Pk3 group 0 {
      M.i43.ch0
      M.i42.ch4
      K.i53.ch6
    }
    packet Pk4 id 8 group 0 {
      Aai55.ch0
      K.i53.ch1
      i40.ch5
    }
    packet Pk5 id 10 group 2 {
      i40.ch4
      M.i42.ch0
      K.i53.ch5
    }
    packet Pk6 group 0 {
      M.i42.ch1
      K.i35.ch5
      K.i53.ch2
    }
  } omit {
    i40.ch6
    M.i49.ch0
    i48.ch0
    K.i35.ch0
    M.i42.ch6
    i40.ch2
    i40.ch1
    K.i35.ch3
    K.i35.ch2
    K.i35.ch6
    M.i26.ch0
    i40.ch3
  }
}
module M {
topology Top60 {
  instance i40
  import M.Top58
  instance i34
  instance M.i30
  instance K.i51
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog
  time connections instance Fx.timeSrc
  command connections instance Fx.cmdDisp
  connections G0 {

  }
}
}
include "inc.fppi"
module M {
deployment topology Top62 {
  instance M.i33
  instance M.i44
  instance K.i47
  instance M.i26
  instance K.i35
  instance i50
  instance i45
  connections G0 {
    M.i33.po1 -> M.i26.pi32[5]
    M.i44.po5 -> K.i47.pi23[3]
    i50.po1 -> K.i47.pi29[1]
  }
  connections G1 {
    M.i26.po30[0] -> K.i47.pi0[0]
    K.i47.po16 -> M.i26.pi25
  }
  connections G2 {
    K.i47.po8 -> K.i47.pi2
    i45.po1 -> M.i44.pi0[0]
    K.i35.po1[0] -> K.i47.pi21
    M.i44.po3[0] -> M.i26.pi21
  }
  connections G3 {

  }
  connections G4 {
    K.i47.po11[0] -> M.i26.pi12[0]
    K.i47.po30 -> M.i26.pi12[0]
    K.i47.po8[1] -> M.i26.pi9[0]
    K.i47.po30 -> M.i44.pi6
    i45.po3 -> M.i26.pi29
    K.i47.po6 -> i50.pi0
    i45.po2 -> M.i26.pi2
    M.i26.po11[0] -> K.i47.pi18[0]
    M.i26.po30[1] -> M.i26.pi7[0]
    M.i26.po10[0] -> M.i44.pi6[1]
    M.i26.po6[0] -> K.i47.pi25
    M.i44.po3[1] -> M.i26.pi9[0]
    K.i47.po11 -> K.i47.pi7
    K.i47.po4 -> M.i44.pi6
    K.i47.po6 -> K.i47.pi24
    M.i44.po1 -> M.i26.pi5
    K.i47.po27 -> i45.pi6[0]
    K.i47.po14[0] -> K.i47.pi5
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      K.i35.ch3
      i50.ch6
    }
    packet Pk1 group 1 {
      M.i33.ch3
      K.i35.ch1
    }
    packet Pk2 group 0 {
      M.i44.ch3
      K.i35.ch2
    }
    packet Pk3 group 1 {
      K.i47.ch0
      M.i33.ch5
      K.i47.ch0
    }
    packet Pk4 group 3 {
      i45.ch2
      M.i33.ch0
    }
    packet Pk5 group 0 {
      i45.ch4
      i50.ch2
    }
    packet Pk6 id 12 group 0 {
      M.i26.ch0
      M.i33.ch2
    }
    packet Pk7 group 3 {
      i45.ch0
    }
    packet Pk8 id 16 group 1 {
      M.i44.ch4
    }
    packet Pk9 group 3 {
      i45.ch1
    }
    packet Pk10 id 20 group 1 {
      i45.ch3
    }
    packet Pk11 id 22 group 0 {
      M.i33.ch4
      M.i33.ch4
    }
  } omit {
    K.i35.ch6
    i50.ch5
    M.i44.ch1
    i50.ch4
    M.i33.ch1
    i50.ch1
    M.i44.ch2
    M.i44.ch0
    K.i35.ch4
    K.i35.ch5
    i50.ch3
    i50.ch0
    K.i35.ch0
    M.i33.ch6
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      i50.ch2
      i50.ch3
    }
    packet Pk1 group 3 {
      i45.ch2
      M.i44.ch3
    }
    packet Pk2 id 4 group 1 {
      i50.ch6
      K.i35.ch1
    }
    packet Pk3 id 6 group 3 {
      M.i33.ch0
    }
    packet Pk4 group 1 {
      K.i35.ch5
    }
    packet Pk5 group 3 {
      i45.ch3
    }
    packet Pk6 id 12 group 2 {
      M.i33.ch6
    }
  } omit {
    i50.ch0
    M.i33.ch4
    i45.ch4
    K.i35.ch0
    M.i44.ch4
    M.i44.ch0
    M.i26.ch0
    K.i47.ch0
    M.i33.ch1
    K.i35.ch6
    K.i35.ch3
    M.i44.ch2
    K.i35.ch4
    i50.ch4
    M.i33.ch3
    M.i33.ch5
    M.i44.ch1
    K.i35.ch2
    M.i33.ch2
    i45.ch1
    i50.ch5
    i50.ch1
    i45.ch0
  }
}
}
