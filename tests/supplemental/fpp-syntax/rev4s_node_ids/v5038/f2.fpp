module M {
deployment topology Top61 {
  instance M.i27
  instance i37
  instance M.Aai38
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  telemetry connections instance Fx.tlmDb { M.i27, M.Aai38, i37 }
  connections G0 {
    M.i27.po23 -> M.i27.pi21
    M.i27.po9 -> M.i27.pi3
    M.i27.po2[0] -> M.i27.pi4
    i37.po3[0] -> M.i27.pi15[0]
  }
  connections G1 {
    M.i27.po10[0] -> M.Aai38.pi0
    M.Aai38.po3 -> M.i27.pi22[0]
  }
  connections G2 {
    M.i27.po9 -> M.i27.pi3
    M.i27.po28 -> i37.pi2
    M.i27.po17[0] -> M.i27.pi0[0]
    M.i27.po19 -> M.i27.pi3
    M.i27.po28[1] -> M.i27.pi21
    M.i27.po19 -> M.i27.pi3
    M.i27.po20[0] -> M.i27.pi0[0]
    M.i27.po28 -> M.i27.pi26
  }
  connections G3 {
    M.i27.po12 -> M.i27.pi3
    M.i27.po31 -> M.i27.pi32[0]
    M.i27.po27[0] -> M.i27.pi11[0]
    M.i27.po23 -> M.i27.pi21
    M.i27.po28[3] -> M.i27.pi32
  }
  connections G4 {
    M.i27.po29 -> M.i27.pi3
    M.i27.po7[0] -> M.i27.pi3[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.Aai38.ch28
    }
    packet Pk1 group 1 {
      i37.ch32
    }
    packet Pk2 group 2 {
      M.Aai38.ch29
    }
    packet Pk3 group 0 {
      i37.ch20
    }
    packet Pk4 group 3 {
      M.Aai38.ch16
    }
    packet Pk5 id 10 group 3 {
      i37.ch12
    }
    packet Pk6 group 3 {
      M.Aai38.ch27
    }
    packet Pk7 id 14 group 2 {
      i37.ch21
    }
    packet Pk8 id 16 group 3 {
      M.i27.ch5
    }
    packet Pk9 id 18 group 3 {
      M.i27.ch27
      M.i27.ch27
    }
    packet Pk10 id 20 group 1 {
      M.Aai38.ch12
      M.Aai38.ch12
    }
    packet Pk11 group 2 {
      M.i27.ch20
    }
    packet Pk12 id 24 group 2 {
      i37.ch3
    }
    packet Pk13 id 26 group 1 {
      M.i27.ch18
    }
    packet Pk14 id 28 group 0 {
      i37.ch11
    }
    packet Pk15 group 3 {
      M.Aai38.ch22
    }
    packet Pk16 group 2 {
      i37.ch10
    }
    packet Pk17 group 2 {
      i37.ch29
    }
    packet Pk18 group 0 {
      M.Aai38.ch7
    }
    packet Pk19 id 38 group 0 {
      M.Aai38.ch20
    }
    packet Pk20 id 40 group 3 {
      M.i27.ch12
    }
    packet Pk21 group 0 {
      
    }
    packet Pk22 id 44 group 2 {
      
    }
    packet Pk23 group 0 {
      
    }
    packet Pk24 id 48 group 1 {
      i37.ch10
    }
    packet Pk25 id 50 group 0 {
      
    }
    packet Pk26 group 2 {
      
    }
    packet Pk27 group 2 {
      M.i27.ch27
    }
    packet Pk28 id 56 group 1 {
      
    }
    packet Pk29 group 1 {
      
    }
    packet Pk30 group 1 {
      
    }
    packet Pk31 group 1 {
      
    }
    packet Pk32 group 1 {
      
    }
  } omit {
    i37.ch30
    M.i27.ch29
    M.Aai38.ch21
    M.i27.ch11
    i37.ch6
    M.i27.ch23
    M.i27.ch21
    M.Aai38.ch30
    i37.ch1
    M.i27.ch0
    i37.ch24
    M.Aai38.ch5
    i37.ch14
    M.i27.ch19
    i37.ch0
    M.i27.ch28
    M.Aai38.ch10
    M.i27.ch26
    i37.ch17
    M.i27.ch17
    M.Aai38.ch2
    M.i27.ch22
    M.i27.ch4
    i37.ch13
    M.Aai38.ch11
    M.i27.ch32
    i37.ch4
    M.i27.ch15
    M.Aai38.ch14
    i37.ch18
    i37.ch16
    M.i27.ch14
    i37.ch5
    M.Aai38.ch3
    M.Aai38.ch25
    M.i27.ch2
    M.Aai38.ch13
    i37.ch33
    i37.ch27
    M.Aai38.ch0
    M.Aai38.ch8
    M.i27.ch30
    i37.ch26
    M.i27.ch1
    M.Aai38.ch33
    i37.ch22
    M.Aai38.ch26
    i37.ch2
    M.Aai38.ch4
    M.Aai38.ch24
    M.i27.ch6
    M.Aai38.ch32
    i37.ch9
    M.i27.ch7
    M.i27.ch24
    i37.ch23
    i37.ch19
    M.Aai38.ch31
    M.i27.ch10
    M.Aai38.ch17
    M.i27.ch13
    M.i27.ch31
    M.Aai38.ch1
    M.i27.ch3
    i37.ch8
    M.Aai38.ch18
    M.Aai38.ch6
    M.Aai38.ch9
    i37.ch31
    i37.ch15
    M.Aai38.ch15
    M.i27.ch25
    M.i27.ch9
    M.i27.ch8
    M.Aai38.ch23
    i37.ch25
    M.i27.ch16
    i37.ch28
    i37.ch7
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      i37.ch10
      M.i27.ch30
      M.Aai38.ch18
      M.i27.ch23
      i37.ch19
      i37.ch24
      i37.ch24
    }
    packet Pk1 id 2 group 2 {
      M.Aai38.ch23
      M.Aai38.ch5
      i37.ch33
      i37.ch28
      M.Aai38.ch12
      M.i27.ch27
    }
    packet Pk2 id 4 group 3 {
      M.Aai38.ch30
      M.Aai38.ch10
      M.i27.ch22
      i37.ch3
      M.Aai38.ch31
      M.i27.ch11
    }
    packet Pk3 group 1 {
      M.i27.ch17
      i37.ch26
      i37.ch23
      i37.ch8
      M.Aai38.ch24
      M.Aai38.ch15
    }
    packet Pk4 id 8 group 0 {
      i37.ch27
      M.Aai38.ch11
      i37.ch17
      i37.ch29
      M.i27.ch13
    }
    packet Pk5 group 1 {
      M.i27.ch18
      M.Aai38.ch14
      i37.ch14
      i37.ch11
      M.i27.ch8
    }
    packet Pk6 group 3 {
      i37.ch16
      M.i27.ch16
      M.i27.ch0
      i37.ch22
      M.Aai38.ch32
    }
    packet Pk7 group 0 {
      M.Aai38.ch7
      M.Aai38.ch4
      M.Aai38.ch3
      M.Aai38.ch2
      M.Aai38.ch20
    }
    packet Pk8 group 1 {
      i37.ch21
      i37.ch13
      M.i27.ch32
      M.Aai38.ch29
      M.i27.ch3
    }
    packet Pk9 group 2 {
      M.Aai38.ch0
      M.i27.ch5
      M.Aai38.ch1
      M.Aai38.ch16
      i37.ch25
      M.Aai38.ch1
    }
    packet Pk10 id 20 group 0 {
      M.Aai38.ch26
      M.Aai38.ch28
      M.Aai38.ch27
      M.Aai38.ch6
      M.i27.ch12
    }
    packet Pk11 group 0 {
      i37.ch31
      i37.ch12
      M.Aai38.ch25
      M.i27.ch21
      i37.ch32
    }
  } omit {
    M.i27.ch19
    M.i27.ch26
    M.Aai38.ch19
    M.i27.ch6
    M.Aai38.ch13
    M.Aai38.ch22
    M.i27.ch7
    M.i27.ch10
    i37.ch30
    M.Aai38.ch17
    M.Aai38.ch9
    M.Aai38.ch21
    i37.ch9
    i37.ch18
    M.i27.ch2
    i37.ch6
    i37.ch2
    M.i27.ch15
    M.Aai38.ch8
    M.i27.ch14
    i37.ch5
    M.i27.ch1
    M.Aai38.ch33
    M.i27.ch4
    M.i27.ch20
    i37.ch20
    M.i27.ch24
    M.i27.ch28
    i37.ch7
    M.i27.ch29
    i37.ch4
    M.i27.ch9
    i37.ch1
    M.i27.ch31
    i37.ch15
    M.i27.ch25
    i37.ch0
  }
}
}
module M {
topology Top63 {
  instance M.BBi50
  instance M.N.i56
  import M.Top60
  instance i30
  instance M.i32
  instance M.i53
  instance M.N.i48
  instance M.i26
  instance K.i40
  instance M.Aai49
  instance M.i29
  instance K.i51
  instance M.N.i41
  instance M.i25
  instance M.Aai38
  instance K.i39
  instance i57
  instance M.i27
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  param connections instance Fx.prmDb { M.N.i56, M.i29 }
  time connections instance Fx.timeSrc
  event connections instance Fx.evLog
  connections G0 {

  }
}
}
passive component BBC19 {
  telemetry port tlmOut
  event port eventOut
  sync product recv port productRecvIn
  product get port productGetOut
  time get port timeGetOut
  param set port prmSetOut
  command reg port cmdRegOut
  text event port textEventOut
  command resp port cmdResponseOut
  command recv port cmdIn
  param get port prmGetOut
  product request port productRequestOut
  product send port productSendOut
  sync input port pi0: [3] P11
  output port po1: [3] K.AaP10
  sync input port pi2: [6] M.N.P12
  output port po3: [1] P11
  output port po4: M.N.P9
  output port po5: M.P7
  output port po6: [3] M.P7
  output port po7: [6] M.N.P12
  output port po8: [2] P11
  output port po9: M.P8
  output port po10: [1] P11
  output port po11: M.N.P12
  guarded input port pi12: [3] P11
  sync input port pi13: [6] P11
  sync input port pi14: [1] P11
  sync input port pi15: M.N.P12
  guarded input port pi16: [3] M.P8
  telemetry ch0: I16 update on change
  telemetry ch1: K.S2
  telemetry ch2: M.E6 id 0x6
  telemetry ch3: U16 update on change
  telemetry ch4: K.S2
  sync command cmd0(a0: K.S2)
  sync command cmd1()
  sync command cmd2(a0: K.S2, a1: I8)
  sync command cmd3(a0: M.A5, a1: K.S2)
  sync command cmd4(a0: M.A5)
  sync command cmd5(a0: K.S2, a1: F64)
  sync command cmd6(a0: K.S2)
  sync command cmd7(a0: U16)
  sync command cmd8(a0: K.S2)
  sync command cmd9()
  guarded command cmd10()
  sync command cmd11()
  guarded command cmd12(a0: M.A5)
  guarded command cmd13(a0: F32)
  sync command cmd14(a0: I8, a1: K.S2)
  guarded command cmd15(a0: bool, a1: M.A3)
  sync command cmd16()
  sync command cmd17()
  sync command cmd18()
  guarded command cmd19(a0: I8, a1: M.N.A1)
  sync command cmd20()
  guarded command cmd21(a0: M.A3, a1: K.S2)
  guarded command cmd22(a0: U64, a1: M.N.A1)
  guarded command cmd23(a0: U32)
  sync command cmd24()
  sync command cmd25(a0: U8)
  guarded command cmd26(a0: I32)
  guarded command cmd27()
  guarded command cmd28(a0: I16, a1: I64)
  guarded command cmd29(a0: U32, a1: U8)
  guarded command cmd30(a0: M.A5)
  sync command cmd31()
  sync command cmd32()
  sync command cmd33(a0: bool)
  param prm0: F32 default 1
  param prm1: I16 default 1
  param prm2: I32 default 1 id 0x6
  param prm3: U16 default 1 id 0x9
  param prm4: U32 default 1
  param prm5: I16 default 1
  param prm6: U8 default 1 id 0x12
  param prm7: U16 default 1
  param prm8: U64 default 1
  param prm9: F64 default 1
  param prm10: U16 default 1 id 0x1E
  param prm11: I64 default 1 id 0x21
  param prm12: U32 default 1
  param prm13: I64 default 1 id 0x27
  param prm14: F64 default 1
  param prm15: F32 default 1
  param prm16: I8 default 1 id 0x30
  param prm17: F32 default 1
  param prm18: I32 default 1 id 0x36
  param prm19: I8 default 1
  param prm20: U64 default 1 id 0x3C
  param prm21: U8 default 1
  param prm22: I32 default 1 id 0x42
  param prm23: I64 default 1 id 0x45
  param prm24: I8 default 1
  param prm25: U16 default 1 id 0x4B
  param prm26: I16 default 1
  param prm27: U16 default 1 id 0x51
  param prm28: U64 default 1 id 0x54
  param prm29: U8 default 1 id 0x57
  param prm30: U8 default 1
  param prm31: I64 default 1 id 0x5D
  param prm32: I32 default 1
  param prm33: I64 default 1
  product record rec0: M.N.A1
  product record rec1: M.A3 array id 0x3
  product record rec2: M.A5 array
  product record rec3: M.N.A1 array id 0x9
  product record rec4: M.N.A1 array
  product container cont0
  product container cont1
  product container cont2 id 0x6
}
module M {
instance i26: M.C18 base id 0x30000 queue size 10
}
module M {
instance i25: BBC19 base id 0x20000
}
module M {
instance i45: M.N.C20 base id 0x160000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
active component C20 {
  event port eventOut
  command reg port cmdRegOut
  param get port prmGetOut
  text event port textEventOut
  product get port productGetOut
  product request port productRequestOut
  product send port productSendOut
  command recv port cmdIn
  telemetry port tlmOut
  time get port timeGetOut
  param set port prmSetOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  event ev6(a0: M.E6, a1: M.E6) severity warning low format "e {} {}"
  product record rec13: M.A3
  telemetry ch14: M.A5
  telemetry ch20: I64 update on change
  product record rec31: I32
  sync command cmd1(a0: U32)
  match x2o4 with x2i2
  sync command cmd0()
  telemetry ch27: I16 update on change
  product record rec27: K.S2
  event ev8(a0: K.S2) severity activity high format "e {}"
  product record rec19: I32
  telemetry ch26: I64
  product record rec14: M.A3 array
  telemetry ch10: M.A5 update on change
  telemetry ch15: U32
  guarded command cmd8()
  telemetry ch25: I8 update on change
  event ev4() severity diagnostic format "e"
  product record rec8: I16
  product record rec5: K.S2 array
  event ev5() severity diagnostic format "e"
  product record rec20: F64 array
  telemetry ch23: M.E6
  telemetry ch0: M.E6 update on change
  output port po1: [3] M.P8
  param prm2: U8 default 1
  telemetry ch9: F64 update on change
  event ev3(a0: U32, a1: M.A5) severity warning low format "e {} {}"
  product container cont2
  telemetry ch4: M.N.A1 update on change
  param prm0: I8 default 1
  async command cmd6()
  telemetry ch33: I64 update on change
  async input port pi2: [6] M.P7
  product record rec21: M.N.A1 array
  product record rec15: M.N.A1 array
  telemetry ch18: I64 update on change
  product record rec6: bool
  telemetry ch12: I16
  product record rec24: I32
  product record rec28: string
  product container cont4
  product record rec33: I8
  product record rec12: I64
  product record rec3: F64
  product record rec26: I16
  telemetry ch17: U64 update on change
  telemetry ch19: F64 update on change
  product container cont3
  event ev1(a0: U32) severity activity high format "e {}"
  event ev2(a0: U8, a1: U32) severity activity high format "e {} {}"
  telemetry ch11: M.A3
  product record rec4: U64
  product record rec10: M.A5
  param prm1: I16 default 1
  telemetry ch3: F64
  sync command cmd7(a0: M.E6, a1: M.A5)
  telemetry ch21: I16 update on change
  product record rec1: I8
  telemetry ch29: I32
  telemetry ch22: F32 update on change
  product record rec30: F32
  event ev7() severity diagnostic format "e"
  product record rec2: K.S2 array
  telemetry ch13: U8
  telemetry ch5: M.E6 update on change
  product record rec16: M.A5 array
  telemetry ch6: M.A5
  telemetry ch24: M.N.A1
  internal port ip0(a0: I8)
  product record rec18: M.A5
  match x2o1 with x2i0
  product record rec22: bool array
  output port po0: [6] K.AaP10
  sync command cmd5()
  telemetry ch32: M.E6 update on change
  telemetry ch28: I32
  product container cont1
  product record rec9: M.E6 array
  product record rec11: M.A3
  async command cmd3(a0: U32)
  telemetry ch30: U8
  product record rec7: I64 array
  product record rec23: M.E6
  telemetry ch7: I64 update on change
  product record rec29: M.A3
  product record rec25: M.N.A1 array
  product container cont0
  guarded command cmd4()
  sync command cmd2(a0: F64, a1: M.A5)
  event ev0() severity diagnostic format "e"
  telemetry ch2: I64 update on change
  telemetry ch8: M.A3
  match po0 with pi2
  telemetry ch1: bool
  product record rec0: M.A5 array
  import M.N.If15
  telemetry ch16: string size 15 update on change
  product record rec17: U32
  product record rec32: F32
  telemetry ch31: I8
}
}
}
module K {
instance i42: C23 base id 0x130000
}
instance i31: C23 base id 0x80000
module K {
port AaP10(a0: M.A5, ref a1: I64)
}
module M {
instance i27: M.N.C22 base id 0x40000 queue size 10
}
