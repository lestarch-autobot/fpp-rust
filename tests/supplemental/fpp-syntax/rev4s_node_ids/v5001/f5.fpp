module K {
port AaP17()
}
module M {
module N {
dictionary struct S1 { f0: F64 }
}
}
module M {
active component AaC26 {
  param get port prmGetOut
  param set port prmSetOut
  product get port productGetOut
  product send port productSendOut
  sync product recv port productRecvIn
  text event port textEventOut
  product request port productRequestOut
  event port eventOut
  command recv port cmdIn
  command resp port cmdResponseOut
  telemetry port tlmOut
  command reg port cmdRegOut
  time get port timeGetOut
  output port po0: [6] M.P16
  sync input port pi1: M.P16
  async input port pi2: [2] M.P13
  sync input port pi3: [6] M.P13
  output port po4: [3] M.N.P14
  output port po5: [1] M.N.P14
  output port po6: [3] M.N.P14
  output port po7: [3] M.P16
  output port po8: [3] M.P16
  guarded input port pi9: [6] K.AaP17
  output port po10: [2] M.P13
  output port po11: [3] K.AaP17
  sync input port pi12: [3] M.P16
  guarded input port pi13: [6] M.N.P15
  sync input port pi14: M.P16
  output port po15: K.AaP17
  output port po16: [2] M.N.P15
  guarded input port pi17: [2] K.AaP17
  output port po18: [3] M.N.P14
  sync input port pi19: [2] M.N.P15
  async input port pi20: M.N.P15
  guarded input port pi21: [6] M.N.P14
  sync input port pi22: M.N.P15
  async input port pi23: [6] M.P16
  guarded input port pi24: M.P13
  guarded input port pi25: [6] M.N.P15
  guarded input port pi26: [3] M.N.P15
  async input port pi27: [3] M.P16
  output port po28: M.N.P14
  output port po29: [1] M.N.P15
  async input port pi30: [3] M.P16
  output port po31: [6] K.AaP17
  output port po32: [3] M.N.P14
  output port po33: [2] M.P13
  import K.If23
  import K.If20
  telemetry ch0: M.AaS8 update on change
  telemetry ch1: bool id 0x3
  telemetry ch2: I8
  telemetry ch3: I32 id 0x9
  telemetry ch4: U32 id 0xC update on change
  telemetry ch5: I8 id 0xF update on change
  telemetry ch6: K.E4 id 0x12
  telemetry ch7: I64 id 0x15 update on change
  telemetry ch8: I16 update on change
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1() severity diagnostic format "e"
  event ev2(a0: K.S3, a1: K.S3) severity warning low format "e {} {}"
  event ev3(a0: I32, a1: I8) severity warning low format "e {} {}"
  event ev4() severity diagnostic id 0xC format "e"
  event ev5() severity activity high format "e"
  event ev6(a0: U16, a1: K.S3) severity diagnostic id 0x12 format "e {} {}"
  event ev7() severity warning low format "e"
  event ev8(a0: F32, a1: M.S11) severity warning low format "e {} {}"
  event ev9(a0: U16) severity diagnostic id 0x1B format "e {}"
  event ev10(a0: M.N.S1) severity activity high id 0x1E format "e {}"
  event ev11(a0: M.N.A6) severity diagnostic format "e {}"
  event ev12(a0: M.N.S1) severity activity high format "e {}"
  event ev13(a0: M.N.S1) severity diagnostic id 0x27 format "e {}"
  event ev14(a0: K.E4, a1: K.E4) severity warning low id 0x2A format "e {} {}"
  event ev15(a0: E5) severity diagnostic id 0x2D format "e {}"
  event ev16(a0: I16) severity warning low id 0x30 format "e {}"
  event ev17(a0: K.S3, a1: M.E12) severity warning low id 0x33 format "e {} {}"
  event ev18(a0: U64, a1: U16) severity warning low id 0x36 format "e {} {}"
  event ev19(a0: M.AaS8) severity diagnostic id 0x39 format "e {}"
  event ev20() severity diagnostic format "e"
  event ev21(a0: I8) severity diagnostic format "e {}"
  event ev22(a0: bool, a1: string) severity activity high format "e {} {}"
  event ev23(a0: M.AaS8, a1: I16) severity activity high format "e {} {}"
  event ev24() severity warning low id 0x48 format "e"
  event ev25(a0: I16, a1: K.E4) severity warning low format "e {} {}"
  event ev26() severity activity high id 0x4E format "e"
  event ev27() severity warning low format "e"
  event ev28() severity warning low format "e"
  event ev29(a0: K.E4, a1: M.N.A6) severity warning low format "e {} {}"
  event ev30(a0: U8) severity diagnostic id 0x5A format "e {}"
  event ev31(a0: U32, a1: M.E12) severity warning low id 0x5D format "e {} {}"
  event ev32() severity activity high format "e"
  event ev33() severity diagnostic format "e"
  guarded command cmd0()
  guarded command cmd1()
  sync command cmd2()
  async command cmd3(a0: M.E12)
  guarded command cmd4(a0: F32, a1: I32)
  param prm0: F64 default 1
  param prm1: I8 default 1 id 0x3
  param prm2: I64 default 1
  param prm3: F32 default 1 id 0x9
  param prm4: I32 default 1
  param prm5: F32 default 1
  product record rec0: E5
  product record rec1: F32
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  internal port ip0(a0: U64)
}
}
module K {
enum E4: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module K {
instance i36: M.C24 base id 0x70000
}
module M {
topology Top44 {
  instance M.Aai34
  instance M.BBi35
  instance M.i31
  instance M.i30
  instance BBi37
  instance M.i38
  instance M.N.i32
  instance M.i33
  instance K.i36
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  connections G0 {
    K.i36.x1o27 -> M.i38.x1i31
    K.i36.po2[0] -> M.i38.pi21
    M.N.i32.x3o1[0] -> M.i31.pi12[1]
    K.i36.po1[0] -> M.i31.pi25[0]
    M.i30.po11[0] -> M.i38.x4i3[2]
    M.i30.po11[1] -> BBi37.pi26
    M.i38.x1o19[0] -> M.i38.pi30
    M.i30.x3o1 -> M.i31.pi12[0]
    M.Aai34.po11 -> M.i38.pi23[0]
    K.i36.x1o29[0] -> K.i36.x1i10[3]
    BBi37.po1[0] -> M.i38.pi9
    BBi37.po23[0] -> M.i38.pi25[3]
    K.i36.x1o19 -> M.N.i32.pi4
    M.i30.po0 -> M.i38.pi24
    K.i36.po8[0] -> M.i38.x1i4[1]
    M.i33.po0[0] -> M.i38.pi13[2]
    M.N.i32.po5[0] -> M.i30.pi4[1]
    M.Aai34.po11[1] -> M.i30.pi4[0]
    M.i30.po5 -> M.i38.pi1
    K.i36.x1o21[0] -> M.BBi35.pi6
    BBi37.po5 -> M.i38.pi24
    M.N.i32.po3 -> M.i38.x1i30[3]
    M.BBi35.x3o1 -> M.i31.pi12[1]
    M.BBi35.po10[0] -> M.i31.pi3
    M.i30.po3 -> M.BBi35.pi2[0]
    M.i31.po28 -> M.BBi35.x3i0
    M.i31.po7[0] -> K.i36.x1i30
  }
  connections G1 {

  }
  connections G2 {
    K.i36.po6[0] -> K.i36.x1i3
  }
  connections G3 {
    M.i38.x1o6[0] -> M.i38.pi22
    M.BBi35.po5[0] -> BBi37.pi26
    M.N.i32.po0 -> M.i30.pi9[0]
    M.Aai34.po0[0] -> BBi37.pi30
    M.Aai34.po5 -> K.i36.pi0[0]
    M.BBi35.po10 -> M.i38.pi9
    M.i31.po8[0] -> M.i38.pi30
    M.N.i32.po0 -> M.Aai34.pi1
    M.N.i32.po11[0] -> M.i31.pi12[1]
    M.N.i32.po10 -> M.N.i32.pi2[0]
    M.i38.x4o4[0] -> K.i36.pi15[0]
    BBi37.po9 -> M.i38.pi17
    K.i36.x1o12[0] -> K.i36.x1i16[0]
    M.Aai34.po3 -> BBi37.pi18
    BBi37.po21 -> M.N.i32.pi2[0]
    M.Aai34.x3o1[0] -> K.i36.x1i15[2]
    M.i31.po0[0] -> K.i36.x1i24
    M.i31.po33[0] -> M.i38.pi9
    M.BBi35.po10[2] -> BBi37.pi14[1]
    M.i38.x1o7 -> BBi37.pi2[0]
    M.i30.po10[0] -> K.i36.x1i18[0]
    M.i31.po28 -> M.i31.pi1
    M.N.i32.po0[2] -> M.N.i32.pi1
    BBi37.po1 -> M.i31.pi32
    K.i36.x1o33[0] -> K.i36.x1i26[0]
    M.N.i32.po10[1] -> K.i36.x1i26
  }
  connections G4 {
    M.i30.po0 -> M.i31.pi24
    M.BBi35.po3 -> K.i36.x1i30
    K.i36.po7[0] -> K.i36.x3i0[5]
  }
  connections G5 {
    M.i38.po29[0] -> M.i38.pi19
    BBi37.po19 -> M.i38.pi3[4]
    M.Aai34.po0 -> K.i36.pi3
  }
}
}
module M {
deployment topology Top45 {
  import M.Top41
  instance M.i33
  instance M.N.i32
  instance M.i38
  instance BBi37
  instance M.i30
  instance M.BBi35
  instance K.i36
  instance M.i31
  instance M.Aai34
  connections G0 {
    M.i30.po11 -> M.BBi35.pi6
    M.Aai34.x3o1 -> K.i36.x1i16
    M.BBi35.po5 -> M.i30.pi6
    M.i31.po28 -> M.BBi35.x3i0[1]
    M.i31.po28 -> K.i36.x1i3
    K.i36.x1o29 -> M.i38.x1i25
    M.BBi35.po10[0] -> BBi37.pi18
    M.Aai34.po3[0] -> K.i36.x1i26[0]
    M.i38.x1o29[0] -> K.i36.x1i25
    BBi37.po3 -> M.i30.pi1[2]
    M.i31.po13 -> M.i38.x1i2
    M.i38.x1o23 -> M.i38.pi21
    M.i31.po17[0] -> K.i36.x1i32[1]
    M.i38.po29[0] -> M.i38.pi22
    M.i33.po0 -> K.i36.x1i31
    M.i38.x1o8 -> M.i31.pi31[0]
    M.BBi35.po10 -> M.i38.x1i18
    K.i36.x1o17 -> M.i31.pi14[1]
    M.Aai34.po5 -> M.BBi35.pi4[1]
    M.BBi35.po0 -> M.i31.pi6[0]
    BBi37.po33[0] -> M.i38.x1i16
    M.Aai34.po0 -> BBi37.pi0[0]
    M.Aai34.po10 -> M.i38.pi9[2]
    M.i38.po7 -> M.i30.pi4[1]
    M.i30.po10 -> BBi37.pi18[0]
    BBi37.po31[0] -> K.i36.pi13[0]
    M.i38.x1o22[0] -> M.i38.x1i16
    BBi37.po28 -> BBi37.pi30[0]
  }
  connections G1 {
    M.Aai34.po0 -> K.i36.x1i4[2]
    K.i36.x1o23 -> M.Aai34.x3i0
    M.BBi35.po0 -> M.BBi35.pi9
    M.i31.po21 -> M.i30.pi9
    M.N.i32.po11[0] -> K.i36.pi13
    K.i36.x1o17 -> M.Aai34.pi7[0]
    M.N.i32.po5[0] -> M.Aai34.pi4
    M.Aai34.po11[0] -> M.i38.pi12[0]
    M.i31.po19[0] -> K.i36.pi13
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.N.i32.ch4
      M.Aai34.ch0
      M.i31.ch0
      BBi37.ch4
      M.i31.ch11
      M.i33.ch2
      M.i33.ch8
    }
    packet Pk1 group 1 {
      M.Aai34.ch3
      M.i31.ch1
      M.i33.ch27
      M.i38.ch7
      M.i31.ch19
      M.i33.ch3
      M.i31.ch24
    }
    packet Pk2 id 4 group 3 {
      M.N.i32.ch1
      M.i31.ch12
      K.i36.ch0
      K.i36.ch2
      M.BBi35.ch4
      M.BBi35.ch0
    }
    packet Pk3 id 6 group 0 {
      M.i31.ch21
      M.i31.ch6
      M.i33.ch14
      M.i33.ch31
      M.i31.ch14
      M.i33.ch16
    }
    packet Pk4 id 8 group 1 {
      M.i33.ch22
      M.Aai34.ch4
      M.BBi35.ch2
      M.i30.ch2
      M.i38.ch8
      M.i38.ch1
    }
    packet Pk5 group 2 {
      M.i31.ch28
      M.i33.ch4
      M.i31.ch3
      BBi37.ch0
      M.i31.ch32
      M.i33.ch1
    }
    packet Pk6 group 2 {
      BBi37.ch3
      M.i33.ch10
      M.i33.ch24
      K.i36.ch1
      M.i33.ch33
      M.i33.ch19
    }
    packet Pk7 group 0 {
      M.i31.ch26
      M.i31.ch15
      M.BBi35.ch3
      M.BBi35.ch1
      M.i30.ch4
      M.i33.ch5
      M.BBi35.ch1
    }
    packet Pk8 group 0 {
      M.i31.ch9
      M.i38.ch4
      M.i33.ch7
      M.i31.ch4
      M.Aai34.ch1
      M.i33.ch17
    }
  } omit {
    M.i38.ch2
    M.i33.ch28
    M.i33.ch12
    M.i31.ch2
    M.i31.ch30
    M.i33.ch18
    M.i38.ch6
    M.i33.ch9
    M.i31.ch29
    M.i38.ch5
    M.i31.ch25
    M.i33.ch26
    M.i33.ch25
    M.i31.ch5
    M.i38.ch3
    M.i33.ch32
    M.i30.ch0
    M.i30.ch3
    M.i31.ch13
    M.i31.ch8
    BBi37.ch1
    M.i33.ch20
    M.N.i32.ch3
    M.i31.ch33
    M.i33.ch29
    M.i31.ch27
    M.i33.ch0
    M.i31.ch20
    M.i31.ch18
    M.i31.ch10
    M.i31.ch22
    M.i33.ch23
    M.N.i32.ch2
    K.i36.ch3
    M.i30.ch1
    M.N.i32.ch0
    M.i31.ch23
    M.i33.ch13
    M.i31.ch31
    M.i33.ch11
    M.Aai34.ch2
    M.i33.ch15
    M.i33.ch6
    M.i31.ch7
    M.i38.ch0
    M.i31.ch16
    M.i33.ch30
    M.i33.ch21
    BBi37.ch2
    M.i31.ch17
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      M.i31.ch15
      M.i33.ch7
      M.i33.ch12
      M.i31.ch12
      M.N.i32.ch4
      M.i38.ch8
      M.i33.ch20
      M.i31.ch6
      M.i31.ch8
      M.i33.ch3
      M.i31.ch5
      M.i31.ch12
    }
    packet Pk1 group 3 {
      M.i31.ch10
      M.i31.ch13
      M.BBi35.ch0
      M.i33.ch32
      M.N.i32.ch1
      M.i31.ch18
      M.BBi35.ch2
      M.i31.ch23
      M.BBi35.ch3
      M.i31.ch7
    }
    packet Pk2 id 4 group 2 {
      M.i38.ch4
      M.i33.ch8
      M.i38.ch0
      K.i36.ch2
      M.i33.ch19
      M.i38.ch7
      M.i31.ch9
      M.i33.ch17
      M.i33.ch9
      M.i33.ch14
    }
    packet Pk3 id 6 group 3 {
      M.i33.ch0
      M.i33.ch2
      M.Aai34.ch0
      M.i31.ch30
      M.i33.ch4
      BBi37.ch0
      M.i31.ch1
      BBi37.ch4
      BBi37.ch1
      M.i38.ch6
    }
    packet Pk4 group 3 {
      M.i31.ch14
      M.i33.ch30
      M.i33.ch28
      M.i31.ch3
      M.Aai34.ch2
      M.N.i32.ch0
      M.i31.ch24
      M.i38.ch5
      M.i30.ch1
      M.i31.ch20
    }
  } omit {
    M.Aai34.ch4
    BBi37.ch3
    M.i31.ch27
    M.i33.ch27
    M.i31.ch4
    M.i31.ch2
    K.i36.ch1
    M.i33.ch13
    M.i30.ch3
    M.i30.ch2
    M.BBi35.ch4
    M.i38.ch1
    K.i36.ch0
    M.i31.ch11
    M.i38.ch2
    M.i31.ch16
    M.i31.ch28
    M.i31.ch19
    M.i33.ch5
    M.i33.ch6
    M.i33.ch25
    M.i33.ch22
    M.i33.ch11
    M.i33.ch31
    M.i31.ch31
    M.i33.ch21
    M.i33.ch29
    BBi37.ch2
    M.i31.ch29
    K.i36.ch3
    M.i31.ch26
    M.BBi35.ch1
    M.i31.ch17
    M.i33.ch33
    M.i33.ch18
    M.i31.ch25
    M.i30.ch0
    M.i38.ch3
    M.i33.ch26
    M.i31.ch33
    M.i33.ch1
    M.i33.ch16
    M.i31.ch32
    M.N.i32.ch2
    M.i33.ch23
    M.i31.ch22
    M.Aai34.ch1
    M.i33.ch24
    M.i30.ch4
    M.i33.ch10
    M.i31.ch0
    M.Aai34.ch3
    M.i31.ch21
    M.N.i32.ch3
    M.i33.ch15
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 0 {
      M.i38.ch3
      M.i31.ch32
      M.i31.ch11
      M.i38.ch8
      M.i33.ch10
      M.Aai34.ch4
      K.i36.ch2
      M.i31.ch4
      M.i31.ch3
    }
    packet Pk1 group 2 {
      M.N.i32.ch4
      M.i31.ch29
      M.i33.ch18
      M.i31.ch25
      M.i33.ch7
      M.i33.ch31
      M.i31.ch30
      M.i31.ch13
      M.i33.ch31
    }
    packet Pk2 id 4 group 0 {
      M.i31.ch7
      M.i33.ch33
      M.i31.ch12
      M.i33.ch14
      M.i33.ch1
      M.i33.ch20
      M.i30.ch3
      M.i33.ch22
    }
    packet Pk3 group 3 {
      M.i33.ch19
      BBi37.ch4
      M.i33.ch16
      K.i36.ch3
      M.i33.ch13
      M.i31.ch28
      M.BBi35.ch2
      M.Aai34.ch3
    }
    packet Pk4 group 1 {
      M.i33.ch9
      M.i31.ch16
      M.Aai34.ch0
      M.i30.ch0
      BBi37.ch0
      M.BBi35.ch1
      M.Aai34.ch1
      M.i31.ch2
    }
    packet Pk5 id 10 group 1 {
      M.i33.ch12
      M.i33.ch28
      M.i31.ch21
      BBi37.ch3
      M.i31.ch24
      M.i30.ch2
      M.i33.ch17
      M.i33.ch24
    }
    packet Pk6 group 1 {
      M.i31.ch17
      M.i33.ch25
      M.i31.ch31
      M.i33.ch30
      M.i33.ch0
      M.i33.ch8
      M.i38.ch5
      M.i31.ch26
    }
    packet Pk7 id 14 group 2 {
      M.N.i32.ch2
      M.i33.ch3
      M.i33.ch11
      M.i31.ch23
      M.i33.ch29
      M.i30.ch1
      M.i31.ch8
      M.i31.ch5
      M.i33.ch3
    }
    packet Pk8 group 1 {
      M.i31.ch18
      M.i33.ch27
      M.i33.ch32
      M.i38.ch1
      M.i33.ch5
      M.i33.ch4
      M.i31.ch1
      BBi37.ch1
    }
    packet Pk9 id 18 group 0 {
      M.i31.ch19
      M.BBi35.ch4
      M.i31.ch0
      M.Aai34.ch2
      M.i33.ch26
      M.BBi35.ch3
      M.i30.ch4
      M.i31.ch22
    }
    packet Pk10 id 20 group 2 {
      M.i31.ch10
      M.i31.ch6
      M.i33.ch2
      M.i31.ch14
      M.N.i32.ch0
      K.i36.ch1
      M.i38.ch2
      M.i31.ch33
    }
    packet Pk11 group 2 {
      M.N.i32.ch3
      M.N.i32.ch1
      M.i31.ch9
      M.i33.ch21
      M.BBi35.ch0
      M.i33.ch23
      M.i31.ch27
      M.i31.ch15
      M.i31.ch9
    }
  } omit {
    M.i33.ch15
    M.i31.ch20
    M.i38.ch7
    M.i33.ch6
    M.i38.ch0
    BBi37.ch2
    M.i38.ch6
    K.i36.ch0
    M.i38.ch4
  }
  telemetry packets PS3 {
    packet Pk0 group 2 {
      M.i38.ch1
      M.i33.ch29
      M.i31.ch18
      M.N.i32.ch1
      M.i31.ch29
      M.i33.ch4
      M.i31.ch27
      M.i33.ch15
      BBi37.ch4
      M.i31.ch19
      M.i31.ch2
      M.i31.ch14
    }
    packet Pk1 group 2 {
      M.i33.ch7
      M.i33.ch23
      M.i33.ch1
      M.Aai34.ch0
      M.i33.ch21
      K.i36.ch2
      M.i33.ch9
      M.i31.ch30
      BBi37.ch2
      M.i31.ch1
      M.i33.ch6
      M.i31.ch3
    }
    packet Pk2 id 4 group 0 {
      M.i33.ch28
      M.i33.ch14
      M.BBi35.ch3
      M.i33.ch0
      M.i31.ch8
      M.i33.ch17
      M.i38.ch0
      M.i31.ch28
      M.i33.ch5
      M.Aai34.ch2
      M.i31.ch5
    }
    packet Pk3 id 6 group 1 {
      M.i33.ch32
      M.i33.ch25
      M.i38.ch8
      M.i31.ch24
      M.i33.ch16
      BBi37.ch1
      M.i31.ch23
      BBi37.ch3
      M.i31.ch31
      M.i30.ch4
      M.i30.ch2
    }
    packet Pk4 group 3 {
      M.i31.ch7
      K.i36.ch3
      M.Aai34.ch3
      M.BBi35.ch4
      M.i31.ch11
      M.i38.ch5
      M.i31.ch16
      M.i31.ch6
      K.i36.ch1
      M.i31.ch10
      M.i30.ch1
    }
    packet Pk5 id 10 group 3 {
      M.i33.ch13
      M.i33.ch30
      M.i38.ch2
      M.i31.ch4
      M.i33.ch10
      M.i33.ch12
      M.i31.ch26
      K.i36.ch0
      M.i33.ch24
      M.i38.ch6
      M.i33.ch22
    }
    packet Pk6 group 3 {
      M.i38.ch4
      M.i31.ch22
      M.i31.ch25
      M.i31.ch17
      M.N.i32.ch4
      M.i33.ch27
      M.i33.ch26
      M.i31.ch32
      M.i30.ch3
      M.i33.ch18
      M.i33.ch8
      M.i33.ch26
    }
    packet Pk7 group 0 {
      M.i33.ch11
      M.BBi35.ch1
      M.i38.ch7
      M.i31.ch12
      M.BBi35.ch0
      M.i30.ch0
      M.i33.ch2
      M.i33.ch33
      M.i33.ch31
      M.i33.ch3
      M.i31.ch33
    }
    packet Pk8 id 16 group 1 {
      M.i38.ch3
      M.BBi35.ch2
      M.i33.ch20
      BBi37.ch0
      M.i31.ch13
      M.Aai34.ch1
      M.i31.ch0
      M.N.i32.ch3
      M.i31.ch20
      M.i31.ch21
      M.Aai34.ch4
    }
  } omit {
    M.i31.ch15
    M.N.i32.ch0
    M.i31.ch9
    M.i33.ch19
    M.N.i32.ch2
  }
  telemetry packets PS4 {
    packet Pk0 group 2 {
      M.i33.ch15
      M.i33.ch3
      M.i31.ch15
      M.i33.ch23
      M.i31.ch14
      M.i33.ch19
      M.i33.ch5
      M.i31.ch4
      M.i33.ch4
      M.i31.ch2
      M.i33.ch31
      M.i31.ch9
      M.i31.ch24
      BBi37.ch2
    }
    packet Pk1 group 1 {
      M.i33.ch30
      M.i33.ch24
      M.N.i32.ch2
      M.i31.ch7
      M.BBi35.ch2
      M.i38.ch1
      M.i33.ch7
      M.i31.ch23
      BBi37.ch4
      M.Aai34.ch0
      M.i33.ch14
      M.i38.ch6
      M.i31.ch32
      M.i33.ch33
    }
    packet Pk2 group 0 {
      M.i30.ch3
      M.i33.ch11
      M.i38.ch4
      M.i31.ch18
      M.i31.ch33
      M.i31.ch10
      M.i33.ch2
      M.i38.ch5
      M.i31.ch19
      M.i33.ch21
      M.BBi35.ch0
      M.i31.ch1
      M.i38.ch7
    }
    packet Pk3 id 6 group 0 {
      M.i33.ch12
      M.i31.ch29
      M.i31.ch5
      M.N.i32.ch4
      M.i33.ch32
      M.i33.ch26
      M.Aai34.ch4
      M.i30.ch2
      M.i31.ch22
      M.i30.ch0
      M.i30.ch1
      M.i33.ch17
      M.i31.ch20
      M.i30.ch0
    }
    packet Pk4 group 3 {
      BBi37.ch0
      M.i31.ch0
      M.i31.ch12
      M.i33.ch25
      M.i33.ch0
      M.i33.ch6
      M.i33.ch22
      BBi37.ch1
      M.i33.ch8
      K.i36.ch1
      M.i33.ch29
      M.i31.ch21
      M.N.i32.ch3
    }
    packet Pk5 id 10 group 1 {
      M.i31.ch27
      M.BBi35.ch1
      M.i33.ch20
      M.i31.ch25
      BBi37.ch3
      M.Aai34.ch2
      M.Aai34.ch1
      K.i36.ch2
      M.i33.ch18
      M.i31.ch28
      M.i31.ch6
      M.i33.ch13
      K.i36.ch0
    }
    packet Pk6 group 1 {
      M.i33.ch10
      M.BBi35.ch3
      M.i30.ch4
      K.i36.ch3
      M.i38.ch3
      M.i31.ch26
      M.i38.ch8
      M.i33.ch16
      M.N.i32.ch0
      M.i38.ch2
      M.i31.ch11
      M.i33.ch28
      M.BBi35.ch4
      M.i38.ch3
    }
  } omit {
    M.Aai34.ch3
    M.i33.ch9
    M.i31.ch8
    M.i31.ch16
    M.i31.ch13
    M.i31.ch30
    M.i33.ch27
    M.i31.ch3
    M.i38.ch0
    M.N.i32.ch1
    M.i31.ch31
    M.i31.ch17
    M.i33.ch1
  }
}
}
dictionary enum E5 { K0, K1, K2, K3 }
