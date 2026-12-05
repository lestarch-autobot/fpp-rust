module M {
array A5 = [2] string size 14
}
module M {
dictionary array A6 = [1] M.T2
}
constant c8 = 65
module M {
module N {
constant c12 = [0, 1]
}
}
module M {
module N {
topology Top47 {
  instance M.BBi39
  instance M.N.i40
  instance M.N.i41
  instance i37
  instance M.BBi38
  instance M.Aai43
  instance i44
  instance M.N.Aai45
  instance M.i42
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  connections G0 {
    M.N.Aai45.po1 -> M.N.Aai45.pi6
    i37.po0[0] -> i44.x2i1
    M.BBi39.po4 -> i44.pi7
    M.i42.po8 -> M.N.i41.x0i3
    M.i42.po8[1] -> i37.x0i3
    M.N.i41.x1o4 -> i37.pi2
    i44.po3 -> M.N.Aai45.pi6
  }
  connections G1 {
    i44.po8 -> i37.x0i3[0]
    i37.x1o4 -> M.i42.x2i0
    M.BBi39.po1 -> M.N.i41.x0i1
    M.N.i40.po14[0] -> M.N.i41.pi2
    i37.po8[0] -> i44.pi13
    M.i42.po11[0] -> M.i42.x2i1
    M.BBi39.po1[1] -> M.N.i41.x0i1
    i37.x1o1 -> M.N.i41.pi1
    i44.po2 -> M.Aai43.x2i5
  }
}
}
}
constant c14 = M.N.E3.K4
module M {
module N {
port P25(a0: M.S19, a1: I16)
}
}
module M {
port P26(a0: I64)
}
module M {
queued component BBC34 {
  product request port productRequestOut
  command reg port cmdRegOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  param set port prmSetOut
  product get port productGetOut
  param get port prmGetOut
  product send port productSendOut
  text event port textEventOut
  command resp port cmdResponseOut
  command recv port cmdIn
  event port eventOut
  time get port timeGetOut
  output port po0: [2] M.P26
  guarded input port pi1: [6] M.P22
  sync input port pi2: [6] M.P26
  async input port pi3: [2] M.P22
  output port po4: [2] M.P23
  output port po5: M.P23
  output port po6: M.P26
  output port po7: [6] M.P26
  output port po8: [3] M.N.P25
  sync input port pi9: [1] M.P22
  output port po10: [1] M.P23
  output port po11: [1] M.P22
  import M.If30
  telemetry ch0: U64
  telemetry ch1: M.T2 id 0x3 update on change
  event ev0(a0: string, a1: M.S19) severity diagnostic format "e {} {}"
  event ev1() severity warning low format "e"
  event ev2(a0: M.A16) severity activity high format "e {}"
  event ev3(a0: M.A16) severity diagnostic format "e {}"
  async command cmd0()
  guarded command cmd1(a0: BBE20)
  sync command cmd2(a0: M.N.A17, a1: S7)
  sync command cmd3(a0: M.S19)
  sync command cmd4(a0: M.S19, a1: U8)
  sync command cmd5(a0: S7)
  guarded command cmd6(a0: M.N.T10)
  param prm0: I16 default 1 id 0x0
  param prm1: I16 default 1 id 0x3
  param prm2: F64 default 1 id 0x6
  param prm3: U8 default 1
  param prm4: U16 default 1
  param prm5: I64 default 1
  param prm6: U32 default 1
  param prm7: F64 default 1 id 0x15
  param prm8: I32 default 1 id 0x18
  param prm9: U8 default 1 id 0x1B
  param prm10: F64 default 1 id 0x1E
  param prm11: F32 default 1 id 0x21
  param prm12: U16 default 1 id 0x24
  param prm13: I64 default 1 id 0x27
  param prm14: U8 default 1 id 0x2A
  param prm15: U16 default 1 id 0x2D
  param prm16: I16 default 1 id 0x30
  param prm17: F32 default 1 id 0x33
  param prm18: F32 default 1
  param prm19: I16 default 1
  param prm20: F64 default 1
  param prm21: F64 default 1
  param prm22: I8 default 1
  param prm23: I64 default 1
  param prm24: I32 default 1 id 0x48
  param prm25: I32 default 1 id 0x4B
  param prm26: F64 default 1
  param prm27: U64 default 1 id 0x51
  param prm28: I32 default 1 id 0x54
  param prm29: I64 default 1
  param prm30: I32 default 1 id 0x5A
  param prm31: U16 default 1 id 0x5D
  param prm32: F64 default 1
  param prm33: F64 default 1
  product record rec0: F64 id 0x0
  product record rec1: M.S19
  product record rec2: M.N.A13 id 0x6
  product record rec3: M.T15 array
  product record rec4: string
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3
  product container cont4
  product container cont5
  product container cont6 id 0x12
}
}
deployment topology Top50 {
  instance M.N.i40
  instance M.BBi39
  instance M.Aai43
  instance i44
  instance i37
  instance M.BBi38
  instance M.N.i41
  connections G0 {
    unmatched M.N.i41.x1o1[0] -> i37.pi3
    i44.x2o4[0] -> M.N.i41.x0i3
    M.BBi39.po5[0] -> i44.x2i2
    unmatched M.Aai43.po14[0] -> M.N.i41.pi2
    i37.po10[0] -> i44.pi7
    unmatched M.N.i40.po6[0] -> i44.x2i1[0]
    M.N.i41.po5 -> M.Aai43.pi5
  }
  connections G1 {
    M.BBi39.po3 -> M.Aai43.pi7
    M.N.i41.po10 -> M.N.i41.x0i2
  }
  connections G2 {
    unmatched i37.x1o3 -> M.Aai43.pi7
    M.Aai43.po6 -> M.N.i40.x2i0[1]
    M.N.i40.po11 -> M.Aai43.x2i0[1]
    M.BBi38.po1 -> M.N.i40.pi12[1]
    M.BBi39.po1 -> i37.x0i1
    M.Aai43.po2 -> i37.pi3
    unmatched M.N.i41.x1o4 -> M.Aai43.x2i1
  }
  connections G3 {
    M.N.i41.po4 -> M.N.i40.pi5
    unmatched i37.x1o4 -> M.N.i40.x2i0[0]
    unmatched M.BBi39.po1 -> M.N.i41.x1i0[0]
    unmatched M.Aai43.po14[1] -> M.BBi38.pi2
    M.Aai43.x2o4 -> M.N.i40.x2i6
    M.Aai43.x2o4 -> i37.x0i3[0]
    unmatched M.N.i40.po14 -> M.Aai43.x2i1
  }
  connections G4 {
    unmatched i37.po4 -> i44.pi5[0]
  }
  connections G5 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.BBi39.ch2
    }
    packet Pk1 group 2 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 id 6 group 1 {
      
    }
  } omit {
    M.BBi38.ch1
    M.N.i40.ch2
    M.BBi38.ch4
    M.Aai43.ch2
    M.N.i40.ch0
    M.Aai43.ch0
    M.BBi39.ch3
    i44.ch2
    M.BBi39.ch4
    i44.ch1
    M.BBi38.ch3
    M.Aai43.ch1
    i44.ch0
    M.BBi39.ch1
    M.N.i40.ch1
    M.BBi38.ch2
    i37.ch1
    M.BBi39.ch0
    M.N.i41.ch1
    M.N.i41.ch0
    i37.ch0
    M.BBi38.ch0
  }
}
