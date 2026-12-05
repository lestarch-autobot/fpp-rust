module M {
deployment topology Top42 {
  instance M.i33
  instance M.i38
  instance BBi37
  instance M.Aai34
  instance M.N.i32
  instance M.BBi35
  instance K.i36
  instance M.i30
  instance M.i31
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.i33.ch7
      M.i33.ch6
      M.i33.ch19
      K.i36.ch2
      M.i33.ch16
      M.i31.ch0
      M.Aai34.ch0
      M.i31.ch27
      M.N.i32.ch3
      M.i31.ch25
      M.i33.ch32
      M.i38.ch5
      BBi37.ch1
      BBi37.ch2
      M.i31.ch15
      M.i31.ch26
      M.N.i32.ch1
      M.i31.ch4
      M.i33.ch31
      M.i33.ch29
      K.i36.ch3
    }
    packet Pk1 id 2 group 3 {
      M.i31.ch6
      M.i33.ch17
      M.i30.ch3
      M.Aai34.ch2
      M.Aai34.ch1
      M.i33.ch4
      BBi37.ch3
      M.i33.ch26
      M.i38.ch6
      M.i33.ch11
      M.i31.ch10
      M.i38.ch4
      M.i33.ch21
      M.i33.ch28
      M.i33.ch2
      M.i33.ch8
      M.i31.ch18
      M.i30.ch2
      M.i33.ch9
      M.i31.ch30
      M.i31.ch33
      M.i38.ch4
    }
    packet Pk2 group 1 {
      M.i33.ch3
      M.i31.ch14
      M.i31.ch5
      K.i36.ch0
      M.i38.ch7
      M.i33.ch27
      M.i31.ch24
      M.i38.ch0
      M.i31.ch11
      K.i36.ch1
      M.i33.ch22
      M.i33.ch15
      M.i33.ch23
      M.Aai34.ch4
      M.BBi35.ch4
      M.i33.ch13
      M.i31.ch29
      M.i31.ch23
      M.i31.ch22
      M.i38.ch3
      M.i31.ch2
    }
    packet Pk3 group 1 {
      M.BBi35.ch3
      M.i31.ch19
      M.N.i32.ch4
      M.i33.ch1
      M.i33.ch14
      M.N.i32.ch2
      M.BBi35.ch0
      M.i31.ch21
      M.i31.ch17
      M.i31.ch9
      M.i30.ch1
      M.i33.ch18
      M.i33.ch0
      M.i33.ch10
      M.i33.ch25
      M.i31.ch20
      M.BBi35.ch2
      M.i31.ch32
      BBi37.ch0
      M.i31.ch12
      M.i31.ch16
      M.i33.ch1
    }
    packet Pk4 group 1 {
      M.i33.ch33
      M.N.i32.ch0
      M.i31.ch8
      M.i38.ch8
      M.i30.ch0
      M.i31.ch31
      M.i31.ch13
      M.i33.ch5
      M.i33.ch30
      M.i33.ch20
      M.i31.ch3
      M.i30.ch4
      M.i38.ch1
      M.Aai34.ch3
      M.i33.ch24
      BBi37.ch4
      M.i31.ch28
      M.i31.ch1
      M.i33.ch12
      M.i38.ch2
      M.i31.ch7
    }
  } omit {
    M.BBi35.ch1
  }
}
}
module M {
interface If21 {
  guarded input port x2i0: [6] M.N.P15
  sync input port x2i1: [2] K.AaP17
  sync input port x2i2: [1] M.N.P15
  sync input port x2i3: [2] M.P13
  output port x2o4: [1] M.P13
  guarded input port x2i5: [3] K.AaP17
  output port x2o6: [3] M.P13
  output port x2o7: [6] M.P13
  output port x2o8: [2] K.AaP17
  output port x2o9: M.N.P14
  sync input port x2i10: K.AaP17
  guarded input port x2i11: [6] M.N.P14
  sync input port x2i12: M.P16
  output port x2o13: [3] M.N.P15
  guarded input port x2i14: [2] M.P16
  output port x2o15: [2] K.AaP17
  output port x2o16: M.P13
  sync input port x2i17: [6] M.N.P15
  sync input port x2i18: M.P13
  output port x2o19: M.N.P14
  output port x2o20: [6] K.AaP17
  output port x2o21: [3] M.P13
  sync input port x2i22: K.AaP17
  output port x2o23: [2] M.P16
  guarded input port x2i24: [3] M.N.P14
  output port x2o25: [1] M.P13
  output port x2o26: M.P16
  output port x2o27: [6] M.P13
  output port x2o28: [2] M.N.P14
  output port x2o29: M.N.P15
  sync input port x2i30: [3] M.P16
  guarded input port x2i31: [3] M.P16
  sync input port x2i32: [6] M.N.P14
  sync input port x2i33: [3] K.AaP17
}
}
module M {
module N {
array A6 = [5] K.E4
}
}
active component C27 {
  text event port textEventOut
  command resp port cmdResponseOut
  param set port prmSetOut
  param get port prmGetOut
  command recv port cmdIn
  event port eventOut
  command reg port cmdRegOut
  time get port timeGetOut
  product send port productSendOut
  product get port productGetOut
  sync product recv port productRecvIn
  product request port productRequestOut
  telemetry port tlmOut
  telemetry ch29: F32 update on change
  event ev27() severity activity high format "e"
  telemetry ch12: I16 update on change
  product record rec29: K.E4
  output port po0: M.N.P15
  event ev15(a0: E5) severity warning low format "e {}"
  product container cont2
  product record rec23: I16
  product record rec30: I16
  event ev14() severity activity high format "e"
  param prm8: F64 default 1
  product record rec33: F64 array
  event ev10(a0: M.N.A6) severity activity high format "e {}"
  event ev0() severity diagnostic format "e"
  telemetry ch4: M.AaS8 update on change
  telemetry ch26: U32 update on change
  event ev26(a0: M.N.A2, a1: M.AaS8) severity warning low format "e {} {}"
  product record rec27: M.E12
  event ev12(a0: M.N.A2) severity diagnostic format "e {}"
  telemetry ch18: I16 update on change
  product record rec8: bool
  param prm5: F64 default 1
  guarded command cmd0(a0: M.N.A2, a1: F64)
  event ev24(a0: M.AaS8, a1: U32) severity diagnostic format "e {} {}"
  product container cont6
  product record rec28: F32 array
  telemetry ch2: E5
  param prm4: I8 default 1
  product record rec1: U32
  event ev11() severity activity high format "e"
  product record rec3: E5
  event ev22(a0: U64, a1: I64) severity diagnostic format "e {} {}"
  product record rec11: E5
  event ev8(a0: I32) severity activity high format "e {}"
  param prm0: F32 default 1
  event ev2() severity activity high format "e"
  event ev32(a0: I8) severity diagnostic format "e {}"
  event ev21() severity diagnostic format "e"
  product record rec6: M.AaS8
  event ev30(a0: M.AaS8, a1: K.E4) severity activity high format "e {} {}"
  param prm13: I32 default 1
  sync command cmd1(a0: U8, a1: M.E12)
  product container cont8
  telemetry ch27: U32
  telemetry ch24: M.AaS8
  event ev18(a0: E5, a1: I64) severity warning low format "e {} {}"
  product record rec19: M.N.A6
  product container cont7
  param prm6: U8 default 1
  product record rec26: U64 array
  product record rec13: string
  param prm2: I32 default 1
  param prm3: I8 default 1
  event ev3() severity activity high format "e"
  param prm9: I32 default 1
  event ev13(a0: I16, a1: U16) severity diagnostic format "e {} {}"
  telemetry ch10: M.N.S1 update on change
  event ev33(a0: string) severity diagnostic format "e {}"
  param prm1: I64 default 1
  telemetry ch14: U16 update on change
  product container cont0
  product record rec18: M.AaA9 array
  product container cont4
  telemetry ch6: F32 update on change
  product record rec15: M.N.A2 array
  product record rec16: K.S3
  event ev28(a0: U8) severity diagnostic format "e {}"
  telemetry ch32: F64 update on change
  param prm7: U8 default 1
  telemetry ch3: I16 update on change
  state machine instance smi0: M.N.SM18
  product record rec20: K.S3
  event ev20() severity activity high format "e"
  event ev9(a0: F64) severity diagnostic format "e {}"
  event ev1(a0: F32, a1: M.AaS8) severity diagnostic format "e {} {}"
  telemetry ch17: I16 update on change
  product record rec2: K.S3
  event ev29(a0: U8, a1: M.N.A2) severity activity high format "e {} {}"
  telemetry ch9: U64 update on change
  product record rec10: M.N.S1
  product record rec32: M.E12
  event ev19(a0: string) severity diagnostic format "e {}"
  product record rec4: M.N.S1
  telemetry ch31: I64 update on change
  param prm12: U8 default 1
  event ev25() severity warning low format "e"
  telemetry ch0: U16 update on change
  telemetry ch21: E5
  product record rec7: M.N.A2
  param prm11: I8 default 1
  telemetry ch8: U32 update on change
  telemetry ch30: K.E4 update on change
  product record rec24: bool
  event ev16(a0: M.S11, a1: E5) severity activity high format "e {} {}"
  telemetry ch33: F32 update on change
  event ev7() severity warning low format "e"
  param prm10: U32 default 1
  product container cont3
  product record rec0: M.S11
  param prm15: F64 default 1
  telemetry ch28: F64
  telemetry ch13: U32
  telemetry ch25: I32
  product record rec22: U16 array
  telemetry ch1: I16 update on change
  event ev17(a0: E5, a1: M.AaS8) severity diagnostic format "e {} {}"
  async command NOP
  param prm16: U8 default 1
  telemetry ch20: F32
  event ev31() severity diagnostic format "e"
  event ev4(a0: M.E12, a1: K.E4) severity warning low format "e {} {}"
  product record rec21: F64 array
  telemetry ch15: M.S11
  product record rec9: M.S11
  telemetry ch19: I32
  product record rec17: U16
  product record rec12: E5
  product record rec14: I32
  event ev23(a0: K.E4, a1: K.S3) severity warning low format "e {} {}"
  param prm14: U32 default 1
  product record rec31: M.AaA9 array
  product record rec5: F32
  product container cont1
  product container cont5
  telemetry ch5: K.E4 update on change
  telemetry ch11: I8 update on change
  event ev6(a0: E5) severity diagnostic format "e {}"
  telemetry ch22: I32 update on change
  telemetry ch16: U8
  telemetry ch7: E5 update on change
  telemetry ch23: U16
  product record rec25: I32
  event ev5(a0: I64, a1: M.N.A2) severity activity high format "e {} {}"
}
module M {
module N {
port P14()
}
}
module K {
interface If20 {
  sync input port x1i0: [6] M.N.P15
  guarded input port x1i1: [2] M.N.P15
  sync input port x1i2: [2] M.N.P14
  sync input port x1i3: [6] M.N.P14
  sync input port x1i4: [6] M.P13
  output port x1o5: [3] M.P13
  output port x1o6: [3] M.N.P15
  output port x1o7: [6] M.N.P14
  output port x1o8: [6] M.P13
  sync input port x1i9: [6] M.N.P14
  sync input port x1i10: [6] M.N.P15
  output port x1o11: [3] M.N.P15
  output port x1o12: [6] M.P16
  guarded input port x1i13: [6] M.N.P14
  sync input port x1i14: [2] M.N.P15
  guarded input port x1i15: [3] M.P16
  guarded input port x1i16: [2] M.P16
  output port x1o17: [6] M.N.P14
  guarded input port x1i18: K.AaP17
  output port x1o19: M.P16
  sync input port x1i20: M.N.P15
  output port x1o21: [2] M.P16
  output port x1o22: [1] M.P16
  output port x1o23: [2] M.N.P14
  guarded input port x1i24: [2] K.AaP17
  guarded input port x1i25: M.N.P15
  sync input port x1i26: K.AaP17
  output port x1o27: [6] M.N.P15
  output port x1o28: M.P16
  output port x1o29: [2] M.N.P15
  guarded input port x1i30: [6] K.AaP17
  guarded input port x1i31: [1] M.N.P15
  guarded input port x1i32: [3] M.P13
  output port x1o33: [3] K.AaP17
}
}
module M {
deployment topology BBTop47 {
  instance M.i38
  instance M.i30
  instance M.N.i32
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i38.ch3
      M.i30.ch4
      M.i38.ch3
    }
    packet Pk1 id 2 group 0 {
      M.i38.ch6
      M.i30.ch3
    }
    packet Pk2 id 4 group 1 {
      M.N.i32.ch2
      M.N.i32.ch3
    }
    packet Pk3 id 6 group 1 {
      M.i38.ch4
      M.i30.ch2
    }
    packet Pk4 group 0 {
      M.N.i32.ch0
    }
    packet Pk5 group 0 {
      M.i30.ch1
    }
    packet Pk6 id 12 group 1 {
      M.i38.ch2
    }
    packet Pk7 id 14 group 1 {
      M.i38.ch0
    }
    packet Pk8 group 0 {
      M.i30.ch0
    }
    packet Pk9 id 18 group 3 {
      M.i38.ch7
    }
    packet Pk10 group 2 {
      M.N.i32.ch4
    }
    packet Pk11 id 22 group 0 {
      M.i38.ch1
      M.i38.ch1
    }
  } omit {
    M.i38.ch5
    M.N.i32.ch1
    M.i38.ch8
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      
    }
    packet Pk1 group 1 {
      
    }
    packet Pk2 id 4 group 2 {
      
    }
    packet Pk3 id 6 group 1 {
      
    }
    packet Pk4 id 8 group 3 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 id 12 group 2 {
      
    }
  } omit {
    M.i38.ch4
    M.i30.ch4
    M.i30.ch0
    M.N.i32.ch2
    M.i38.ch5
    M.i38.ch8
    M.i38.ch3
    M.i38.ch6
    M.i38.ch7
    M.i38.ch1
    M.i30.ch1
    M.N.i32.ch0
    M.i38.ch0
    M.N.i32.ch1
    M.N.i32.ch4
    M.i30.ch2
    M.N.i32.ch3
    M.i30.ch3
    M.i38.ch2
  }
}
}
deployment topology Top46 {
  instance M.Aai34
  instance M.i38
  instance M.i30
  instance K.i36
  instance M.N.i32
  instance M.BBi35
  instance BBi37
  instance M.i31
  instance M.i33
  connections G0 {
    K.i36.po12[0] -> M.i31.pi29
    K.i36.x1o7 -> M.i38.x1i9[3]
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i30.ch4
      M.i30.ch0
      M.i31.ch25
      M.i31.ch16
      M.Aai34.ch2
    }
    packet Pk1 group 0 {
      M.i31.ch8
      M.i38.ch7
      K.i36.ch2
      M.i33.ch26
      M.i31.ch4
    }
    packet Pk2 id 4 group 2 {
      M.i31.ch5
      M.i33.ch0
      M.i31.ch1
      M.i33.ch14
      M.i33.ch31
    }
    packet Pk3 group 2 {
      M.i33.ch21
      M.i31.ch6
      M.i31.ch24
      M.i31.ch17
      M.i31.ch27
      M.i33.ch21
    }
    packet Pk4 group 3 {
      M.i30.ch3
      M.i33.ch20
      BBi37.ch0
      M.i38.ch1
      M.i33.ch17
    }
    packet Pk5 id 10 group 2 {
      BBi37.ch3
      M.i33.ch3
      M.N.i32.ch1
      K.i36.ch0
      M.i33.ch16
    }
    packet Pk6 group 1 {
      M.N.i32.ch3
      M.i31.ch32
      M.i33.ch4
      M.i31.ch3
      M.i31.ch19
    }
    packet Pk7 id 14 group 2 {
      M.BBi35.ch2
      M.i33.ch5
      M.i33.ch22
      M.i33.ch32
      M.BBi35.ch0
    }
    packet Pk8 group 2 {
      M.i33.ch12
      M.i31.ch29
      M.i31.ch21
      M.i33.ch8
      M.i31.ch26
    }
    packet Pk9 group 0 {
      M.i33.ch7
      M.i33.ch27
      M.i38.ch4
      M.i31.ch7
      M.i33.ch18
    }
    packet Pk10 group 1 {
      BBi37.ch2
      M.i31.ch12
      M.Aai34.ch3
      M.BBi35.ch4
      M.N.i32.ch4
    }
    packet Pk11 id 22 group 3 {
      M.i31.ch15
      M.i33.ch15
      M.i33.ch13
      M.i33.ch10
      M.i31.ch28
    }
    packet Pk12 id 24 group 2 {
      K.i36.ch1
      M.i30.ch1
      M.i31.ch18
      M.i31.ch30
      M.i38.ch3
    }
    packet Pk13 id 26 group 0 {
      M.i38.ch2
      M.i31.ch13
      M.Aai34.ch0
      M.i33.ch33
      M.i33.ch29
    }
    packet Pk14 id 28 group 2 {
      M.i31.ch0
      M.i31.ch9
      M.i33.ch24
      M.N.i32.ch0
      M.i33.ch25
    }
    packet Pk15 group 3 {
      BBi37.ch4
      M.i33.ch9
      M.i38.ch8
      M.i38.ch5
      M.Aai34.ch4
    }
    packet Pk16 id 32 group 2 {
      M.i33.ch1
      M.i38.ch0
      M.i31.ch14
      M.i33.ch28
    }
  } omit {
    M.i38.ch6
    M.i31.ch11
    M.i30.ch2
    M.Aai34.ch1
    M.i31.ch2
    M.i31.ch33
    M.i33.ch2
    M.i33.ch23
    M.BBi35.ch3
    K.i36.ch3
    M.N.i32.ch2
    M.BBi35.ch1
    M.i33.ch30
    M.i31.ch22
    M.i33.ch19
    M.i31.ch23
    BBi37.ch1
    M.i33.ch11
    M.i31.ch20
    M.i31.ch31
    M.i31.ch10
    M.i33.ch6
  }
}
module M {
instance BBi35: C25 base id 0x60000
}
