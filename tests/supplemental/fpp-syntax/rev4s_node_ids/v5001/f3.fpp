module M {
dictionary constant c7 = 6
}
module M {
deployment topology Top40 {
  instance M.i33
  instance M.i38
  instance K.i36
  connections G0 {
    K.i36.x3o1 -> M.i38.pi23[4]
    M.i38.po11 -> M.i38.x1i18[0]
    K.i36.x1o8[0] -> M.i38.pi3
    M.i38.x1o28[0] -> M.i38.pi12[2]
    M.i38.x1o6[0] -> M.i38.x1i10
    M.i33.po0 -> M.i38.x1i20[0]
    M.i38.po29 -> K.i36.x1i10
    M.i38.x1o6 -> K.i36.pi15[0]
    M.i38.x1o33[0] -> K.i36.x1i24
    K.i36.x1o27[0] -> M.i38.pi25
    K.i36.po8 -> M.i38.pi24
    M.i38.x1o33 -> K.i36.x1i24[1]
    M.i38.po32[0] -> K.i36.pi16[0]
    M.i38.x1o7 -> K.i36.x3i0
    K.i36.x1o19 -> M.i38.pi14
    K.i36.x1o6[0] -> M.i38.pi22
    K.i36.x1o17 -> K.i36.x1i9
    M.i38.po10[0] -> M.i38.x4i6[2]
    M.i38.x1o17 -> K.i36.pi16[1]
    M.i38.x1o5[0] -> K.i36.pi3
    K.i36.x1o17[1] -> K.i36.x3i0
    M.i38.po6 -> K.i36.x1i3[4]
    M.i38.x1o12 -> M.i38.pi12[0]
    K.i36.po2 -> K.i36.x1i3
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.i33.ch12
      M.i33.ch25
      M.i38.ch6
      M.i33.ch24
      M.i38.ch8
      M.i33.ch11
      M.i33.ch7
      K.i36.ch0
      M.i33.ch18
      M.i38.ch2
      M.i33.ch28
      K.i36.ch3
      M.i38.ch7
    }
  } omit {
    M.i33.ch5
    M.i33.ch1
    K.i36.ch2
    M.i33.ch23
    M.i33.ch17
    M.i33.ch14
    M.i33.ch15
    M.i33.ch26
    M.i33.ch13
    M.i33.ch0
    M.i33.ch16
    M.i33.ch33
    M.i33.ch30
    M.i38.ch4
    M.i33.ch2
    M.i33.ch6
    M.i33.ch4
    M.i33.ch22
    M.i33.ch19
    M.i38.ch1
    M.i33.ch31
    M.i33.ch21
    M.i33.ch8
    K.i36.ch1
    M.i38.ch5
    M.i38.ch3
    M.i33.ch20
    M.i33.ch29
    M.i33.ch9
    M.i33.ch27
    M.i33.ch3
    M.i33.ch32
    M.i38.ch0
    M.i33.ch10
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      M.i38.ch0
      M.i33.ch28
    }
    packet Pk1 id 2 group 1 {
      M.i33.ch33
      M.i33.ch20
    }
    packet Pk2 id 4 group 3 {
      M.i33.ch14
      M.i33.ch18
    }
    packet Pk3 id 6 group 3 {
      M.i38.ch8
      M.i33.ch22
    }
    packet Pk4 id 8 group 2 {
      M.i33.ch1
      M.i33.ch17
    }
    packet Pk5 id 10 group 2 {
      M.i33.ch3
      M.i33.ch0
    }
    packet Pk6 id 12 group 1 {
      M.i38.ch3
      M.i38.ch6
    }
    packet Pk7 group 0 {
      M.i33.ch12
    }
    packet Pk8 id 16 group 0 {
      M.i33.ch32
    }
  } omit {
    M.i38.ch2
    M.i33.ch2
    M.i33.ch7
    K.i36.ch2
    M.i33.ch25
    K.i36.ch3
    M.i33.ch4
    M.i33.ch19
    M.i33.ch13
    M.i33.ch16
    M.i33.ch31
    M.i33.ch5
    M.i33.ch23
    M.i33.ch26
    M.i33.ch27
    K.i36.ch0
    M.i33.ch21
    M.i33.ch11
    M.i38.ch4
    M.i33.ch30
    M.i33.ch9
    M.i38.ch5
    M.i38.ch7
    M.i33.ch29
    M.i33.ch15
    M.i33.ch10
    K.i36.ch1
    M.i38.ch1
    M.i33.ch24
    M.i33.ch6
    M.i33.ch8
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 1 {
      M.i33.ch9
      M.i33.ch32
      M.i33.ch29
      K.i36.ch0
      M.i38.ch1
      M.i33.ch21
      M.i33.ch28
      M.i33.ch22
      K.i36.ch2
      M.i33.ch24
      M.i33.ch8
      M.i33.ch6
      M.i33.ch30
      M.i38.ch0
      M.i33.ch11
      M.i38.ch8
      M.i33.ch4
    }
    packet Pk1 group 2 {
      M.i33.ch20
      M.i33.ch27
      M.i38.ch6
      M.i38.ch5
      M.i38.ch7
      M.i33.ch17
      M.i38.ch3
      M.i33.ch26
      M.i38.ch4
      M.i33.ch31
      K.i36.ch3
      M.i33.ch0
      M.i33.ch1
      M.i33.ch33
      K.i36.ch1
      M.i33.ch15
      M.i33.ch10
    }
  } omit {
    M.i33.ch3
    M.i33.ch16
    M.i33.ch18
    M.i33.ch2
    M.i33.ch7
    M.i33.ch23
    M.i38.ch2
    M.i33.ch19
    M.i33.ch14
    M.i33.ch12
    M.i33.ch13
    M.i33.ch5
    M.i33.ch25
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 1 {
      M.i33.ch5
      M.i33.ch1
      M.i33.ch8
      M.i33.ch30
      M.i33.ch26
      M.i33.ch24
      M.i33.ch20
      M.i33.ch29
      M.i33.ch0
      M.i33.ch17
      M.i33.ch13
      M.i33.ch15
      M.i33.ch9
      M.i33.ch2
    }
    packet Pk1 id 2 group 2 {
      K.i36.ch1
      M.i33.ch11
      M.i38.ch0
      M.i33.ch21
      M.i38.ch4
      M.i33.ch3
      K.i36.ch0
      M.i38.ch7
      M.i33.ch10
      M.i33.ch6
      M.i38.ch1
      M.i33.ch14
      M.i33.ch12
      M.i33.ch25
    }
    packet Pk2 group 3 {
      M.i33.ch23
      M.i33.ch32
      M.i38.ch3
      M.i33.ch31
      M.i33.ch22
      M.i33.ch19
      M.i33.ch27
      M.i33.ch7
      M.i33.ch33
      M.i33.ch4
      M.i38.ch2
      K.i36.ch3
      M.i38.ch8
      M.i33.ch18
    }
  } omit {
    M.i33.ch28
    M.i38.ch6
    K.i36.ch2
    M.i33.ch16
    M.i38.ch5
  }
  telemetry packets PS4 {
    packet Pk0 group 0 {
      M.i33.ch3
      M.i33.ch2
      M.i33.ch24
      M.i33.ch1
      M.i33.ch0
    }
    packet Pk1 group 3 {
      M.i38.ch3
      M.i33.ch8
      M.i38.ch4
      M.i38.ch5
      M.i33.ch4
    }
    packet Pk2 id 4 group 0 {
      M.i33.ch11
      M.i33.ch20
      M.i33.ch5
      M.i33.ch31
      M.i33.ch21
    }
    packet Pk3 group 1 {
      M.i33.ch18
      M.i33.ch25
      M.i38.ch8
      K.i36.ch3
      M.i33.ch16
    }
    packet Pk4 group 1 {
      M.i38.ch1
      M.i33.ch19
      M.i33.ch10
      M.i38.ch6
      M.i33.ch28
    }
    packet Pk5 group 0 {
      M.i33.ch22
      K.i36.ch1
      M.i38.ch2
      K.i36.ch0
      M.i33.ch9
    }
    packet Pk6 group 0 {
      M.i33.ch32
      M.i33.ch33
      M.i33.ch6
      M.i33.ch26
      K.i36.ch2
    }
    packet Pk7 id 14 group 2 {
      M.i33.ch15
      M.i33.ch27
      M.i33.ch12
      M.i33.ch7
      M.i38.ch7
    }
    packet Pk8 id 16 group 2 {
      M.i33.ch13
      M.i38.ch0
      M.i33.ch29
      M.i33.ch14
    }
  } omit {
    M.i33.ch23
    M.i33.ch30
    M.i33.ch17
  }
}
}
module M {
passive component C24 {
  sync product recv port productRecvIn
  product get port productGetOut
  command resp port cmdResponseOut
  event port eventOut
  param set port prmSetOut
  product request port productRequestOut
  product send port productSendOut
  command recv port cmdIn
  param get port prmGetOut
  telemetry port tlmOut
  text event port textEventOut
  time get port timeGetOut
  command reg port cmdRegOut
  sync input port pi0: M.P16
  output port po1: M.P13
  output port po2: M.N.P14
  sync input port pi3: [6] M.P13
  sync input port pi4: M.P13
  output port po5: [6] M.N.P15
  output port po6: [2] M.N.P14
  output port po7: [2] M.N.P14
  output port po8: [6] M.P13
  output port po9: K.AaP17
  output port po10: [6] K.AaP17
  output port po11: K.AaP17
  output port po12: M.P13
  sync input port pi13: M.P16
  output port po14: [2] M.N.P14
  guarded input port pi15: M.N.P15
  guarded input port pi16: [2] M.N.P14
  import K.If20
  import M.If22
  telemetry ch0: M.E12
  telemetry ch1: U8 id 0x3
  telemetry ch2: F32 id 0x6 update on change
  telemetry ch3: F64
  event ev0(a0: F32, a1: M.AaA9) severity diagnostic id 0x0 format "e {} {}"
  event ev1(a0: M.S11) severity warning low format "e {}"
  event ev2() severity warning low format "e"
  event ev3(a0: string size 17) severity diagnostic id 0x9 format "e {}"
  event ev4(a0: M.AaS8, a1: U32) severity activity high format "e {} {}"
  event ev5(a0: M.N.A6, a1: F32) severity diagnostic id 0xF format "e {} {}"
  event ev6(a0: U64) severity warning low id 0x12 format "e {}"
  event ev7(a0: M.N.A6, a1: M.N.A2) severity activity high format "e {} {}"
  event ev8() severity warning low format "e"
  event ev9(a0: E5) severity activity high format "e {}"
  event ev10(a0: I32) severity activity high id 0x1E format "e {}"
  event ev11() severity activity high format "e"
  event ev12(a0: I64) severity warning low format "e {}"
  event ev13(a0: K.E4, a1: M.S11) severity diagnostic id 0x27 format "e {} {}"
  event ev14() severity activity high format "e"
  event ev15(a0: K.E4) severity warning low format "e {}"
  event ev16(a0: M.E12) severity activity high format "e {}"
  event ev17() severity warning low format "e"
  event ev18() severity warning low format "e"
  event ev19(a0: string, a1: F64) severity activity high format "e {} {}"
  event ev20() severity diagnostic format "e"
  event ev21() severity diagnostic format "e"
  event ev22(a0: M.AaA9) severity diagnostic format "e {}"
  event ev23() severity diagnostic format "e"
  event ev24(a0: M.AaS8, a1: F32) severity activity high format "e {} {}"
  event ev25() severity activity high format "e"
  event ev26() severity diagnostic format "e"
  event ev27(a0: U8) severity diagnostic format "e {}"
  event ev28() severity warning low format "e"
  event ev29(a0: U32, a1: K.S3) severity diagnostic format "e {} {}"
  event ev30(a0: bool, a1: M.N.A2) severity warning low id 0x5A format "e {} {}"
  event ev31(a0: K.E4, a1: U32) severity diagnostic format "e {} {}"
  event ev32() severity activity high id 0x60 format "e"
  event ev33(a0: K.E4, a1: M.AaS8) severity diagnostic id 0x63 format "e {} {}"
  sync command cmd0(a0: U16)
  sync command cmd1(a0: bool)
  sync command cmd2(a0: M.N.A6, a1: I8)
  guarded command cmd3(a0: bool, a1: M.AaS8)
  guarded command cmd4(a0: U64, a1: I16)
  guarded command cmd5(a0: U64, a1: I32)
  guarded command cmd6()
  sync command cmd7()
  sync command cmd8()
  param prm0: I64 default 1 id 0x0
  param prm1: U16 default 1 id 0x3
  param prm2: U32 default 1 id 0x6
  param prm3: U8 default 1
  param prm4: U64 default 1 id 0xC
  param prm5: I32 default 1
  param prm6: U16 default 1 id 0x12
  param prm7: I64 default 1 id 0x15
  param prm8: I16 default 1 id 0x18
  product record rec0: E5 array id 0x0
  product record rec1: U16 id 0x3
  product record rec2: bool array id 0x6
  product record rec3: string size 15 id 0x9
  product record rec4: I32
  product record rec5: F32 id 0xF
  product record rec6: M.N.S1
  product record rec7: K.S3 array
  product record rec8: M.N.A6 id 0x18
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14
  product container cont15
  product container cont16 id 0x30
  product container cont17
  product container cont18 id 0x36
  product container cont19 id 0x39
  product container cont20 id 0x3C
  product container cont21 id 0x3F
  product container cont22 id 0x42
  product container cont23
  product container cont24
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28
  product container cont29
  product container cont30
  product container cont31
  product container cont32
  product container cont33
}
}
module M {
module N {
instance i32: C25 base id 0x30000
}
}
module M {
module N {
port P15(ref a0: U64, a1: M.S11, ref a2: K.S3)
}
}
module M {
constant c10 = { m5 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m3 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m0 = [1,2], m6 = 2.5, m2 = "s", m1 = [1,2], m4 = true }
}
module M {
module N {
array A2 = [7] M.N.S1
}
}
module M {
topology Top41 {
  instance M.Aai34
  instance M.i38
  instance M.i31
  instance M.i33
  instance M.N.i32
  instance M.i30
  instance K.i36
  instance M.BBi35
  instance BBi37
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  connections G0 {
    K.i36.po7[0] -> M.i38.x1i3
    M.i31.po2 -> M.i31.pi4[0]
    M.Aai34.po5 -> M.i30.pi4
    BBi37.po31 -> K.i36.x1i15[2]
  }
  connections G1 {
    M.BBi35.x3o1 -> M.i30.pi6
    K.i36.po14 -> M.i31.pi15
    M.N.i32.po5[0] -> M.BBi35.pi6[0]
    M.Aai34.po10[0] -> M.i30.pi2[0]
    M.i30.po3 -> M.i31.pi32
  }
  connections G2 {
    BBi37.po29 -> M.Aai34.pi2[0]
    M.i31.po8 -> M.i38.pi12
  }
  connections G3 {
    M.i31.po5 -> K.i36.pi4[0]
    BBi37.po13[0] -> K.i36.pi16[1]
    M.i30.po5[0] -> K.i36.pi0[0]
    M.BBi35.po11[0] -> M.BBi35.pi4[1]
    M.BBi35.po0 -> M.i30.pi1[2]
    M.Aai34.po10[1] -> M.i38.pi17
    M.i38.po31 -> M.i38.x1i30[5]
    M.i33.po0 -> K.i36.x1i1
    M.BBi35.po3[0] -> M.N.i32.pi2[0]
    M.Aai34.po11 -> M.N.i32.pi6[0]
    M.i31.po13 -> M.i38.x1i9[3]
    M.Aai34.po11[1] -> K.i36.pi13[0]
    BBi37.po20 -> M.i38.x1i30
    M.i31.po17 -> M.i38.pi24
    M.BBi35.po11 -> M.i38.pi23
    K.i36.po11[0] -> K.i36.x1i26
    M.N.i32.po11[0] -> M.i30.pi6
    M.i38.x1o29[0] -> K.i36.x1i14[0]
    M.N.i32.x3o1[0] -> M.i30.pi4[0]
    M.i38.x4o5 -> M.i31.pi18
    M.BBi35.po0[1] -> K.i36.x1i4
    M.Aai34.po3 -> M.Aai34.pi2[0]
    M.Aai34.po10 -> K.i36.x1i30[2]
    M.N.i32.po10 -> M.i38.x1i26[0]
    BBi37.po10[0] -> M.i38.x1i4
    M.i38.po29 -> M.i38.x1i25
    M.i31.po33[0] -> M.i38.x1i26
    BBi37.po9[0] -> M.i30.pi2
    M.i30.x3o1 -> M.i38.x1i15
  }
  connections G4 {
    BBi37.po21[0] -> BBi37.pi14[1]
  }
  connections G5 {
    BBi37.po3 -> K.i36.x1i4
    M.i31.po19 -> M.N.i32.pi6
    M.i38.po16 -> M.i38.x1i25
    M.Aai34.po0[0] -> M.Aai34.pi1
    M.i31.po7 -> M.N.i32.pi2[0]
    K.i36.x1o8[0] -> M.i38.x1i32[0]
    M.i38.po10[0] -> M.i31.pi24[5]
    M.N.i32.po3 -> BBi37.pi18[0]
    M.Aai34.po0[1] -> M.i30.pi1
    M.i31.po7[1] -> M.i31.pi32
    M.i38.x1o33[0] -> M.i38.x1i18
    BBi37.po16[0] -> M.N.i32.pi4
    K.i36.po14[1] -> M.i38.x1i9[1]
    M.BBi35.po10[0] -> K.i36.x1i30
    M.i38.x1o33[1] -> BBi37.pi12
    K.i36.x1o17 -> BBi37.pi4
    BBi37.po23[0] -> M.i38.pi19[1]
    M.N.i32.po0 -> M.N.i32.pi9
    M.N.i32.po11 -> M.i30.pi6
    K.i36.po5 -> M.N.i32.pi8[4]
  }
}
}
module M {
passive component C28 {
  product get port productGetOut
  command recv port cmdIn
  command reg port cmdRegOut
  param get port prmGetOut
  text event port textEventOut
  sync product recv port productRecvIn
  param set port prmSetOut
  time get port timeGetOut
  event port eventOut
  product request port productRequestOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  product send port productSendOut
  guarded input port pi6: [6] M.N.P14
  product record rec31: I64 array
  sync input port pi24: [2] M.P16
  product container cont27
  product record rec19: E5
  product record rec15: I64
  product record rec11: F64 array
  output port po16: [3] M.P16
  product container cont0
  product container cont15
  event ev9(a0: E5) severity warning low format "e {}"
  product record rec30: M.N.A6
  product container cont19
  telemetry ch4: M.AaS8
  event ev10(a0: M.N.A6) severity diagnostic format "e {}"
  product container cont16
  product record rec0: M.E12
  product record rec6: E5
  event ev12(a0: bool) severity warning low format "e {}"
  output port po9: [3] K.AaP17
  telemetry ch3: I16
  product record rec16: U16
  product record rec28: M.AaA9 array
  product container cont3
  product record rec12: bool array
  guarded input port pi14: [6] K.AaP17
  product container cont6
  output port po10: [3] M.P13
  product record rec24: M.N.A2
  event ev8(a0: E5) severity warning low format "e {}"
  sync command cmd0(a0: K.S3, a1: F64)
  product record rec17: K.E4
  event ev7(a0: U16) severity activity high format "e {}"
  event ev2(a0: F64) severity activity high format "e {}"
  event ev0(a0: E5) severity warning low format "e {}"
  event ev4() severity activity high format "e"
  product container cont11
  product record rec33: M.N.A2 array
  product record rec32: M.S11
  output port po23: [1] M.N.P15
  product record rec18: K.S3 array
  product record rec7: string
  product container cont29
  product container cont20
  param prm2: I64 default 1
  event ev3() severity warning low format "e"
  product container cont22
  output port po20: K.AaP17
  product container cont30
  sync input port pi30: M.P13
  output port po33: [3] M.P16
  param prm4: I16 default 1
  output port po11: [6] M.N.P14
  output port po32: [3] K.AaP17
  guarded input port pi0: [2] M.P13
  product record rec27: I16
  event ev14() severity diagnostic format "e"
  param prm1: U32 default 1
  output port po29: [2] K.AaP17
  output port po3: [6] M.P13
  guarded input port pi8: [1] M.P13
  sync command cmd3()
  product container cont33
  event ev11() severity warning low format "e"
  product record rec2: K.S3
  guarded input port pi18: K.AaP17
  param prm0: U8 default 1
  product container cont24
  product container cont28
  output port po17: M.P13
  product record rec13: M.N.A2 array
  product record rec10: I16 array
  output port po13: M.N.P14
  product container cont14
  product record rec22: K.S3 array
  output port po1: [2] K.AaP17
  param prm3: F32 default 1
  product container cont18
  guarded command cmd7(a0: string size 21, a1: I8)
  product record rec1: M.S11
  product container cont9
  event ev6(a0: U64, a1: I64) severity diagnostic format "e {} {}"
  product record rec4: I32
  product container cont26
  product container cont4
  import M.If22
  product container cont2
  product container cont7
  product container cont21
  output port po22: M.N.P14
  sync input port pi25: [1] M.P13
  output port po21: K.AaP17
  telemetry ch1: U64
  product container cont10
  product container cont12
  product record rec3: I16 array
  sync command cmd1(a0: M.E12, a1: M.S11)
  guarded input port pi12: [2] K.AaP17
  sync input port pi26: [3] M.P16
  output port po28: [1] M.P13
  product record rec14: E5
  product container cont8
  product record rec29: K.E4
  product record rec9: K.S3
  product record rec25: string size 30
  output port po31: [3] M.P16
  telemetry ch0: M.N.A2 update on change
  event ev13(a0: U64) severity diagnostic format "e {}"
  output port po15: [6] M.N.P15
  product container cont31
  output port po19: M.P13
  output port po7: [6] M.P16
  product container cont1
  product container cont32
  product record rec21: U32
  event ev15(a0: M.E12, a1: M.N.A6) severity warning low format "e {} {}"
  product container cont25
  telemetry ch2: U32 update on change
  product container cont5
  product record rec23: M.N.A6
  product container cont17
  product container cont23
  output port po5: M.P13
  event ev16(a0: E5) severity diagnostic format "e {}"
  product record rec5: M.AaS8
  product record rec8: I8 array
  guarded input port pi4: [3] M.N.P14
  output port po27: K.AaP17
  event ev1(a0: E5, a1: M.S11) severity diagnostic format "e {} {}"
  guarded command cmd5(a0: I8, a1: M.N.A6)
  guarded command cmd4()
  product record rec20: bool
  product record rec26: I16
  sync command cmd8()
  guarded command cmd2(a0: F64, a1: M.N.S1)
  sync command cmd6()
  guarded input port pi2: [1] M.N.P14
  product container cont13
  event ev5() severity activity high format "e"
}
}
