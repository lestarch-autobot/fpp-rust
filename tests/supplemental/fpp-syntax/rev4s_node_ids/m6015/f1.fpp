module K {
enum E3: I32 { K0, K1, K2, K3, K4 }
}
module M {
instance i22: C16 base id 0x60000 queue size 10
}
module K {
port BBP9(a0: F32)
}
module M {
deployment topology Top26 {
  instance M.i22
  import M.Top23
  instance M.i18
  instance M.i19
  instance M.i17
  instance M.i21
  instance M.N.i20
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.i19.ch7
      M.i19.ch10
      M.i18.ch14
    }
    packet Pk1 id 2 group 3 {
      M.i22.ch25
      M.i22.ch29
      M.i17.ch22
    }
    packet Pk2 group 0 {
      M.i19.ch6
      M.i18.ch28
      M.i22.ch30
    }
    packet Pk3 group 1 {
      M.i21.ch28
      M.i18.ch25
      M.N.i20.ch7
    }
    packet Pk4 id 8 group 1 {
      M.i21.ch22
      M.i19.ch18
      M.i22.ch3
    }
    packet Pk5 group 1 {
      M.i22.ch13
      M.i21.ch9
      M.i18.ch16
    }
    packet Pk6 group 2 {
      M.i18.ch6
      M.i22.ch14
      M.N.i20.ch1
    }
    packet Pk7 group 3 {
      M.i21.ch8
      M.i21.ch2
      M.i18.ch3
    }
    packet Pk8 id 16 group 0 {
      M.i17.ch31
      M.i19.ch0
      M.i18.ch8
    }
    packet Pk9 group 3 {
      M.i19.ch21
      M.N.i20.ch15
      M.i22.ch15
    }
    packet Pk10 id 20 group 3 {
      M.N.i20.ch17
      M.i19.ch14
      M.i22.ch28
    }
    packet Pk11 id 22 group 1 {
      M.i18.ch27
      M.i17.ch9
      M.N.i20.ch28
    }
    packet Pk12 group 2 {
      M.i19.ch2
      M.i22.ch23
      M.i22.ch9
    }
    packet Pk13 id 26 group 3 {
      M.i19.ch1
      M.i17.ch10
      M.i19.ch24
    }
    packet Pk14 id 28 group 3 {
      M.i22.ch12
      M.i21.ch10
      M.i21.ch5
      M.i22.ch12
    }
    packet Pk15 group 3 {
      M.i21.ch11
      M.i22.ch27
      M.i22.ch6
    }
    packet Pk16 group 2 {
      M.i18.ch10
      M.i19.ch8
      M.i18.ch23
    }
    packet Pk17 group 0 {
      M.i18.ch9
      M.N.i20.ch12
      M.i17.ch29
    }
    packet Pk18 group 3 {
      M.N.i20.ch20
      M.i21.ch20
      M.i19.ch31
    }
    packet Pk19 group 2 {
      M.i22.ch21
      M.i18.ch20
      M.N.i20.ch2
    }
    packet Pk20 id 40 group 1 {
      M.i19.ch5
      M.i22.ch11
      M.i22.ch19
    }
    packet Pk21 group 3 {
      M.i22.ch18
      M.i17.ch4
      M.i17.ch13
    }
    packet Pk22 id 44 group 1 {
      M.i21.ch27
      M.i18.ch24
      M.i17.ch27
    }
    packet Pk23 group 3 {
      M.i17.ch6
      M.i17.ch17
      M.N.i20.ch9
      M.i17.ch6
    }
    packet Pk24 group 0 {
      M.N.i20.ch16
      M.i22.ch31
      M.i21.ch24
    }
    packet Pk25 id 50 group 2 {
      M.N.i20.ch18
      M.i19.ch11
      M.i17.ch8
    }
    packet Pk26 group 1 {
      M.i21.ch12
      M.N.i20.ch4
      M.N.i20.ch8
    }
    packet Pk27 id 54 group 2 {
      M.i21.ch18
      M.i22.ch0
      M.i19.ch16
    }
    packet Pk28 id 56 group 2 {
      M.i19.ch23
      M.i17.ch21
      M.i18.ch2
    }
    packet Pk29 id 58 group 0 {
      M.i22.ch4
      M.i19.ch22
    }
    packet Pk30 group 1 {
      M.i19.ch19
      M.i19.ch29
    }
    packet Pk31 id 62 group 0 {
      M.i19.ch4
      M.i21.ch17
    }
    packet Pk32 id 64 group 2 {
      M.i18.ch26
      M.i18.ch31
    }
  } omit {
    M.i21.ch29
    M.i17.ch15
    M.i18.ch12
    M.i18.ch32
    M.i19.ch3
    M.i21.ch4
    M.i17.ch5
    M.i19.ch30
    M.i18.ch17
    M.i21.ch16
    M.i17.ch20
    M.i18.ch1
    M.i17.ch24
    M.i17.ch25
    M.i17.ch19
    M.N.i20.ch14
    M.i17.ch14
    M.i21.ch31
    M.N.i20.ch31
    M.i18.ch0
    M.i21.ch25
    M.i17.ch23
    M.i17.ch0
    M.N.i20.ch25
    M.i21.ch32
    M.i22.ch32
    M.i18.ch13
    M.i22.ch10
    M.i17.ch11
    M.i18.ch11
    M.i18.ch21
    M.N.i20.ch30
    M.i19.ch32
    M.i18.ch5
    M.N.i20.ch19
    M.i21.ch19
    M.i22.ch20
    M.i22.ch17
    M.i22.ch2
    M.i17.ch18
    M.i19.ch12
    M.N.i20.ch29
    M.i22.ch5
    M.i19.ch9
    M.i21.ch14
    M.i21.ch1
    M.i18.ch7
    M.i17.ch26
    M.i21.ch7
    M.N.i20.ch11
    M.N.i20.ch6
    M.i17.ch7
    M.i19.ch26
    M.i17.ch28
    M.i21.ch6
    M.i19.ch13
    M.i19.ch28
    M.i17.ch1
    M.i21.ch3
    M.i18.ch19
    M.N.i20.ch3
    M.i19.ch20
    M.N.i20.ch22
    M.i17.ch12
    M.N.i20.ch23
    M.i22.ch8
    M.i22.ch24
    M.i19.ch15
    M.i19.ch27
    M.i17.ch32
    M.i18.ch15
    M.i17.ch16
    M.i19.ch25
    M.i17.ch3
    M.i18.ch29
    M.i18.ch22
    M.i17.ch30
    M.i17.ch2
    M.N.i20.ch21
    M.i21.ch23
    M.i22.ch16
    M.N.i20.ch27
    M.i22.ch22
    M.N.i20.ch24
    M.i21.ch13
    M.i21.ch30
    M.i21.ch21
    M.i21.ch26
    M.i18.ch18
    M.i18.ch4
    M.i22.ch26
    M.N.i20.ch13
    M.i22.ch1
    M.i18.ch30
    M.N.i20.ch10
    M.i21.ch0
    M.i19.ch17
    M.N.i20.ch32
    M.i22.ch7
    M.N.i20.ch5
    M.N.i20.ch0
    M.N.i20.ch26
    M.i21.ch15
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      M.i19.ch21
      M.N.i20.ch13
    }
    packet Pk1 id 2 group 3 {
      M.i19.ch14
      M.i17.ch10
    }
    packet Pk2 id 4 group 3 {
      M.N.i20.ch5
      M.i19.ch27
    }
    packet Pk3 group 1 {
      M.N.i20.ch7
      M.i17.ch3
    }
    packet Pk4 group 2 {
      M.i21.ch12
      M.i19.ch10
    }
    packet Pk5 group 0 {
      M.i18.ch32
      M.i22.ch30
    }
    packet Pk6 id 12 group 0 {
      M.i19.ch8
      M.i17.ch7
    }
    packet Pk7 group 2 {
      M.i18.ch5
      M.N.i20.ch27
    }
    packet Pk8 id 16 group 2 {
      M.i21.ch23
      M.i21.ch22
    }
    packet Pk9 id 18 group 0 {
      M.N.i20.ch32
      M.i19.ch31
    }
    packet Pk10 group 3 {
      M.i22.ch4
      M.i19.ch0
    }
    packet Pk11 id 22 group 3 {
      M.i22.ch23
      M.i17.ch17
    }
    packet Pk12 id 24 group 3 {
      M.i19.ch7
      M.i17.ch0
    }
    packet Pk13 group 3 {
      M.i22.ch28
      M.i19.ch24
    }
    packet Pk14 id 28 group 2 {
      M.i21.ch5
      M.i22.ch32
    }
    packet Pk15 group 1 {
      M.N.i20.ch18
      M.N.i20.ch2
    }
    packet Pk16 id 32 group 3 {
      M.i19.ch13
      M.i21.ch28
    }
    packet Pk17 group 0 {
      M.i19.ch2
      M.i21.ch0
    }
    packet Pk18 group 1 {
      M.i22.ch26
      M.i21.ch18
    }
    packet Pk19 id 38 group 0 {
      M.i17.ch12
      M.i19.ch28
    }
    packet Pk20 id 40 group 1 {
      M.i22.ch22
      M.i22.ch27
    }
    packet Pk21 group 0 {
      M.i21.ch24
      M.i17.ch30
    }
    packet Pk22 id 44 group 1 {
      M.i22.ch17
      M.i17.ch26
    }
    packet Pk23 id 46 group 2 {
      M.i22.ch24
      M.i18.ch28
    }
    packet Pk24 group 1 {
      M.i22.ch18
      M.i19.ch12
    }
    packet Pk25 id 50 group 2 {
      M.i18.ch29
      M.i18.ch12
    }
    packet Pk26 group 3 {
      M.i21.ch21
      M.i18.ch1
    }
    packet Pk27 id 54 group 1 {
      M.i18.ch7
      M.N.i20.ch29
    }
    packet Pk28 group 0 {
      M.i17.ch5
      M.i22.ch8
    }
    packet Pk29 group 3 {
      M.i19.ch6
      M.i17.ch8
    }
    packet Pk30 id 60 group 2 {
      M.i17.ch31
      M.N.i20.ch24
    }
    packet Pk31 id 62 group 1 {
      M.i21.ch16
    }
    packet Pk32 group 2 {
      M.i21.ch7
    }
  } omit {
    M.i17.ch2
    M.N.i20.ch8
    M.i18.ch23
    M.i19.ch32
    M.i21.ch6
    M.N.i20.ch9
    M.N.i20.ch23
    M.N.i20.ch10
    M.i22.ch6
    M.N.i20.ch0
    M.i21.ch32
    M.i19.ch1
    M.i18.ch25
    M.i21.ch29
    M.i22.ch11
    M.i18.ch26
    M.i19.ch23
    M.N.i20.ch11
    M.N.i20.ch20
    M.i22.ch25
    M.i21.ch2
    M.i19.ch30
    M.i21.ch11
    M.N.i20.ch6
    M.i18.ch30
    M.i17.ch11
    M.i18.ch19
    M.N.i20.ch12
    M.i19.ch5
    M.i17.ch15
    M.i18.ch21
    M.N.i20.ch21
    M.i17.ch22
    M.i19.ch26
    M.i19.ch22
    M.i18.ch6
    M.i18.ch15
    M.i21.ch10
    M.i21.ch31
    M.i22.ch14
    M.i18.ch2
    M.i17.ch6
    M.i21.ch4
    M.i17.ch29
    M.i22.ch29
    M.N.i20.ch28
    M.i17.ch9
    M.i19.ch19
    M.N.i20.ch31
    M.i22.ch7
    M.i18.ch18
    M.i19.ch3
    M.i19.ch29
    M.i22.ch20
    M.i22.ch10
    M.i18.ch0
    M.i17.ch27
    M.i18.ch10
    M.i18.ch31
    M.i19.ch17
    M.i22.ch1
    M.i21.ch19
    M.i18.ch22
    M.i21.ch30
    M.i21.ch17
    M.N.i20.ch19
    M.i21.ch25
    M.i19.ch16
    M.i21.ch9
    M.i22.ch5
    M.i17.ch20
    M.i22.ch3
    M.i18.ch9
    M.N.i20.ch16
    M.i21.ch3
    M.i21.ch27
    M.i22.ch13
    M.N.i20.ch4
    M.i17.ch1
    M.i22.ch16
    M.N.i20.ch15
    M.i17.ch13
    M.i19.ch25
    M.i18.ch24
    M.i18.ch16
    M.i18.ch14
    M.i18.ch20
    M.i19.ch20
    M.i22.ch0
    M.i22.ch12
    M.i21.ch13
    M.i22.ch21
    M.i17.ch23
    M.i17.ch18
    M.i18.ch17
    M.i21.ch8
    M.i17.ch14
    M.i22.ch19
    M.i19.ch15
    M.N.i20.ch22
    M.i19.ch18
    M.N.i20.ch17
    M.i18.ch13
    M.i19.ch9
    M.i19.ch4
    M.i18.ch11
    M.i17.ch19
    M.i17.ch32
    M.i18.ch8
    M.i17.ch4
    M.i17.ch24
    M.i22.ch31
    M.N.i20.ch26
    M.i22.ch9
    M.i18.ch3
    M.i22.ch2
    M.i21.ch1
    M.i17.ch16
    M.N.i20.ch25
    M.i18.ch4
    M.N.i20.ch30
    M.i17.ch28
    M.i17.ch25
    M.N.i20.ch14
    M.i21.ch15
    M.N.i20.ch1
    M.i21.ch14
    M.i18.ch27
    M.i17.ch21
    M.i19.ch11
    M.N.i20.ch3
    M.i21.ch26
    M.i21.ch20
    M.i22.ch15
  }
}
}
module M {
instance i19: C16 base id 0x30000 queue size 10
}
module M {
topology Top23 {
  instance M.i19
  instance M.N.i20
  instance M.i22
  instance M.i17
  instance M.i18
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog
}
}
queued component C16 {
  event port eventOut
  product request port productRequestOut
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  product send port productSendOut
  param get port prmGetOut
  param set port prmSetOut
  sync product recv port productRecvIn
  time get port timeGetOut
  product get port productGetOut
  text event port textEventOut
  telemetry port tlmOut
  async input port pi0: [2] M.N.AaP11
  sync input port pi1: [2] M.N.BBP12
  guarded input port pi2: M.P8
  output port po3: M.P13
  output port po4: [2] M.P10
  output port po5: M.P13
  output port po6: M.P8
  async input port pi7: [3] M.P8
  output port po8: M.P13
  output port po9: M.N.BBP12
  sync input port pi10: [2] M.P13
  guarded input port pi11: M.P10
  output port po12: K.BBP9
  output port po13: [6] M.N.AaP11
  async input port pi14: M.P13
  sync input port pi15: [6] M.P10
  output port po16: [6] K.BBP9
  guarded input port pi17: M.P8
  output port po18: [2] M.P10
  guarded input port pi19: [6] M.N.BBP12
  output port po20: [3] K.BBP9
  guarded input port pi21: [6] M.P10
  output port po22: [3] K.BBP9
  output port po23: [6] K.BBP9
  sync input port pi24: M.P8
  output port po25: M.P13
  guarded input port pi26: [6] M.P10
  guarded input port pi27: [6] K.BBP9
  output port po28: [2] K.BBP9
  async input port pi29: [1] M.P10
  output port po30: [3] K.BBP9
  output port po31: [6] M.N.BBP12
  async input port pi32: [1] M.P13
  import If14
  import M.If15
  telemetry ch0: U16 id 0x0 update on change
  telemetry ch1: K.E3 update on change
  telemetry ch2: K.E3 id 0x6
  telemetry ch3: M.N.T5
  telemetry ch4: I8
  telemetry ch5: I16 update on change
  telemetry ch6: M.E2 id 0x12
  telemetry ch7: I16
  telemetry ch8: M.E2 update on change
  telemetry ch9: M.N.E4 id 0x1B update on change
  telemetry ch10: I32 id 0x1E update on change
  telemetry ch11: U16 id 0x21 update on change
  telemetry ch12: I8
  telemetry ch13: M.N.T5
  telemetry ch14: U8 id 0x2A update on change
  telemetry ch15: U16 id 0x2D update on change
  telemetry ch16: U32 id 0x30
  telemetry ch17: U64 id 0x33
  telemetry ch18: K.E3 id 0x36
  telemetry ch19: K.E3 id 0x39
  telemetry ch20: M.N.E4 id 0x3C update on change
  telemetry ch21: F64 update on change
  telemetry ch22: I32 id 0x42
  telemetry ch23: I64 update on change
  telemetry ch24: I16 id 0x48 update on change
  telemetry ch25: F64 id 0x4B update on change
  telemetry ch26: M.E2 id 0x4E update on change
  telemetry ch27: U8 update on change
  telemetry ch28: I64 id 0x54
  telemetry ch29: U64 id 0x57
  telemetry ch30: U16 update on change
  telemetry ch31: I8
  telemetry ch32: U8
  event ev0() severity activity high format "e"
  event ev1(a0: K.E3, a1: K.E3) severity warning low format "e {} {}"
  event ev2() severity warning low id 0x6 format "e"
  event ev3(a0: string) severity activity high format "e {}"
  event ev4(a0: M.N.E4, a1: M.N.T5) severity activity high id 0xC format "e {} {}"
  event ev5(a0: M.N.T5, a1: U8) severity diagnostic format "e {} {}"
  event ev6(a0: U32, a1: F32) severity diagnostic format "e {} {}"
  event ev7(a0: F32) severity activity high format "e {}"
  event ev8(a0: K.E3) severity warning low id 0x18 format "e {}"
  event ev9(a0: M.N.T5) severity warning low id 0x1B format "e {}"
  event ev10(a0: M.N.E4) severity diagnostic format "e {}"
  event ev11(a0: bool, a1: M.N.E4) severity warning low id 0x21 format "e {} {}"
  sync command cmd0(a0: I8)
  guarded command cmd1(a0: K.E3)
  guarded command cmd2()
  async command cmd3(a0: I16)
  async command cmd4()
  product record rec0: M.N.T5 array
  product record rec1: I32
  product record rec2: M.N.T5 id 0x6
  product record rec3: bool array id 0x9
  product record rec4: M.N.T5
  product record rec5: M.N.E4
  product record rec6: M.N.T5
  product record rec7: U8
  product record rec8: K.E3 id 0x18
  product record rec9: M.E2
  product record rec10: M.N.T5 id 0x1E
  product record rec11: M.N.E4 id 0x21
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14
  product container cont15
  product container cont16
  product container cont17
  product container cont18 id 0x36
  product container cont19 id 0x39
  product container cont20 id 0x3C
  product container cont21 id 0x3F
  product container cont22
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28
  product container cont29
  product container cont30
  product container cont31 id 0x5D
  product container cont32 id 0x60
}
module M {
topology AaTop27 {
  instance M.i21
  connections G0 {

  }
  connections G1 {
    M.i21.x1o2 -> M.i21.pi0
    M.i21.x0o5[0] -> M.i21.pi17
    M.i21.po20 -> M.i21.pi27[0]
    M.i21.po3 -> M.i21.pi32
    M.i21.po16[0] -> M.i21.pi27
    M.i21.x0o1[0] -> M.i21.x0i7[1]
    M.i21.x1o0 -> M.i21.pi10
    M.i21.po5 -> M.i21.pi14[0]
    M.i21.po16 -> M.i21.pi27[4]
    M.i21.po8 -> M.i21.pi32[0]
    M.i21.x1o7[0] -> M.i21.pi2
    M.i21.po20 -> M.i21.pi27[5]
    M.i21.po18 -> M.i21.pi29
    M.i21.x1o2 -> M.i21.pi0[1]
    M.i21.po9 -> M.i21.x0i9
    M.i21.po13[0] -> M.i21.pi0[0]
    M.i21.po12[0] -> M.i21.pi27[5]
    M.i21.x0o11[0] -> M.i21.pi27
    M.i21.x1o1[0] -> M.i21.pi17[0]
    M.i21.x1o6 -> M.i21.pi26
    M.i21.x1o3[0] -> M.i21.pi2
    M.i21.x1o1 -> M.i21.pi2
    M.i21.x0o1[1] -> M.i21.x1i8
    M.i21.x1o7 -> M.i21.pi7
    M.i21.po13 -> M.i21.x0i2
    M.i21.po22 -> M.i21.pi27[4]
  }
}
}
module M {
constant c6 = M.E2.K3
}
module M {
dictionary constant c7 = 1.5
}
module M {
module N {
instance i20: C16 base id 0x40000 queue size 10
}
}
module M {
module N {
type T5 = F64
}
}
module M {
instance i21: C16 base id 0x50000 queue size 10
}
module M {
port P13(a0: I64)
}
