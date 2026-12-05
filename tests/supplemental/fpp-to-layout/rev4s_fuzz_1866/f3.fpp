module K {
struct BBS8 { f2: F32, f1: [2] U8, f8: U32, f6: U8, f7: U8, f0: M.S6, f3: U16, f5: F64, f4: I64 }
}
module M {
constant c13 = { m0 = "s", m1 = true }
}
module M {
dictionary type T14 = U8
}
interface If22 {
  output port x0o0: [3] P21
  sync input port x0i1: [3] AaP20
  guarded input port x0i2: AaP20
  sync input port x0i3: AaP20
  output port x0o4: [6] M.N.P19
  output port x0o5: [6] AaP20
  output port x0o6: M.N.P19
  output port x0o7: [3] P21
  output port x0o8: [6] M.N.P19
  output port x0o9: [3] M.N.P19
  guarded input port x0i10: [3] P21
  sync input port x0i11: [3] M.N.P19
  sync input port x0i12: M.N.P19
  output port x0o13: [6] AaP20
  output port x0o14: [6] AaP20
  sync input port x0i15: AaP20
  output port x0o16: [1] M.N.P19
  sync input port x0i17: M.N.P19
  guarded input port x0i18: [2] P21
  sync input port x0i19: [2] AaP20
  output port x0o20: [1] AaP20
  output port x0o21: P21
  sync input port x0i22: [3] M.N.P19
  sync input port x0i23: [1] AaP20
  output port x0o24: [1] AaP20
  output port x0o25: [2] AaP20
  output port x0o26: AaP20
  output port x0o27: [2] P21
  output port x0o28: [6] M.N.P19
  output port x0o29: AaP20
  sync input port x0i30: [1] M.N.P19
  sync input port x0i31: [3] AaP20
  sync input port x0i32: [2] M.N.P19
  output port x0o33: [3] P21
}
queued component C24 {
  sync product recv port productRecvIn
  param set port prmSetOut
  time get port timeGetOut
  command recv port cmdIn
  text event port textEventOut
  product get port productGetOut
  param get port prmGetOut
  product send port productSendOut
  telemetry port tlmOut
  command reg port cmdRegOut
  event port eventOut
  command resp port cmdResponseOut
  product request port productRequestOut
  telemetry ch9: U8 update on change
  event ev32() severity warning low format "e"
  telemetry ch4: I64
  output port po7: [1] P21
  sync command cmd13(a0: K.BBS8, a1: M.AaS7)
  event ev25(a0: M.S6, a1: K.A9) severity activity high format "e {} {}"
  async command cmd27(a0: K.BBS8)
  telemetry ch12: M.S17
  async command cmd17(a0: string size 18, a1: I8)
  product record rec20: M.BBS10
  telemetry ch30: M.AaS7 update on change
  telemetry ch2: I8
  async command cmd9(a0: S16)
  sync command cmd10(a0: M.BBS10, a1: M.S6)
  event ev18(a0: M.BBS10) severity warning low format "e {}"
  product record rec23: U64
  event ev22() severity diagnostic format "e"
  telemetry ch13: U32 update on change
  telemetry ch6: E11 update on change
  sync command cmd29(a0: U32, a1: U32)
  product record rec14: K.BBS8
  output port po0: P21
  event ev17() severity activity high format "e"
  product record rec8: I16
  telemetry ch26: I64 update on change
  event ev24(a0: F64, a1: F64) severity activity high format "e {} {}"
  product record rec28: M.AaS7 array
  event ev23(a0: M.BBS10) severity diagnostic format "e {}"
  product record rec16: S16
  telemetry ch27: U16 update on change
  sync input port pi6: [6] P21
  telemetry ch19: I64 update on change
  product record rec32: string size 32
  telemetry ch16: I32 update on change
  telemetry ch21: I32
  sync command cmd30(a0: K.A9)
  product record rec21: M.S17
  async command cmd4(a0: string size 29)
  guarded command cmd0(a0: I8)
  telemetry ch8: F64
  product record rec31: U16
  async command cmd21()
  telemetry ch23: E11
  product container cont0
  async command cmd19(a0: K.A9, a1: U32)
  event ev27(a0: U8, a1: M.BBS10) severity diagnostic format "e {} {}"
  telemetry ch14: U32
  match po4 with pi3
  sync command cmd15()
  guarded command cmd6(a0: I16)
  event ev29(a0: F64) severity diagnostic format "e {}"
  telemetry ch17: K.BBS8
  telemetry ch5: M.S6 update on change
  event ev33(a0: I16, a1: F64) severity diagnostic format "e {} {}"
  event ev4(a0: U32, a1: M.S17) severity activity high format "e {} {}"
  guarded command cmd20()
  async command cmd18()
  telemetry ch20: I64 update on change
  telemetry ch11: U16 update on change
  telemetry ch24: K.BBS8
  product record rec11: M.N.E12
  sync command cmd3()
  output port po4: [3] M.N.P19
  telemetry ch1: S16 update on change
  event ev13(a0: I16) severity activity high format "e {}"
  telemetry ch28: U32 update on change
  product record rec0: K.BBS8
  product record rec33: M.S17
  event ev6(a0: A15, a1: F64) severity diagnostic format "e {} {}"
  event ev3(a0: S16, a1: U64) severity activity high format "e {} {}"
  telemetry ch32: M.AaS7
  async command cmd16()
  telemetry ch15: M.BBS10
  product record rec6: U32 array
  event ev30() severity warning low format "e"
  product record rec22: F64
  async command cmd33()
  event ev28(a0: S16) severity diagnostic format "e {}"
  product record rec5: K.E2 array
  product record rec3: M.S17 array
  guarded command cmd28()
  sync command cmd25()
  event ev7(a0: F32) severity activity high format "e {}"
  event ev19(a0: U32) severity activity high format "e {}"
  telemetry ch29: U16
  event ev10(a0: U16, a1: U16) severity diagnostic format "e {} {}"
  async command cmd32(a0: I32)
  product record rec24: A15
  telemetry ch10: U64 update on change
  telemetry ch25: M.S18 update on change
  event ev12(a0: U64, a1: K.BBS8) severity activity high format "e {} {}"
  async command cmd26(a0: bool, a1: U64)
  product record rec18: M.T14 array
  match po0 with pi2
  event ev15() severity diagnostic format "e"
  product record rec17: I16 array
  output port po8: M.N.P19
  telemetry ch18: U8 update on change
  sync command cmd14()
  product record rec7: M.S17
  sync command cmd1(a0: K.BBS8)
  telemetry ch31: F64
  product record rec25: U8 array
  event ev0(a0: E11) severity activity high format "e {}"
  product record rec27: M.S6
  event ev20(a0: A15, a1: string size 13) severity activity high format "e {} {}"
  event ev14(a0: I32) severity activity high format "e {}"
  telemetry ch7: M.BBS10 update on change
  guarded input port pi3: [3] M.N.P19
  internal port ip0(a0: I64, a1: M.BBS10)
  sync command cmd12()
  event ev31() severity warning low format "e"
  event ev1() severity activity high format "e"
  product record rec2: U32
  telemetry ch3: I16
  event ev2(a0: U32) severity warning low format "e {}"
  event ev8(a0: bool, a1: I16) severity activity high format "e {} {}"
  sync command cmd2()
  async command cmd23(a0: F64, a1: M.BBS10)
  event ev21(a0: A15, a1: M.S6) severity warning low format "e {} {}"
  product record rec1: K.E2
  event ev11() severity activity high format "e"
  sync command cmd8()
  async command cmd24()
  output port po5: [6] M.N.P19
  event ev16(a0: I8, a1: bool) severity activity high format "e {} {}"
  telemetry ch33: I16 update on change
  guarded command cmd22(a0: M.N.E12, a1: K.BBS8)
  product record rec10: U16
  product record rec13: I32
  product record rec30: M.N.E12
  event ev26(a0: I16, a1: M.S6) severity diagnostic format "e {} {}"
  event ev9() severity warning low format "e"
  product record rec9: bool
  product record rec15: M.S6
  async command cmd31(a0: U64, a1: I32)
  sync command cmd5(a0: F32)
  guarded input port pi1: [6] P21
  product record rec26: bool
  async command cmd11(a0: F32)
  product record rec4: I8 array
  guarded command cmd7(a0: I64)
  async input port pi2: M.N.P19
  product record rec29: M.S17
  telemetry ch22: I32 update on change
  event ev5() severity warning low format "e"
  product record rec19: U16
  telemetry ch0: U64 update on change
  product record rec12: I16 array
}
module M {
module N {
instance i31: C27 base id 0x40000
}
}
module M {
module N {
deployment topology Top33 {
  instance M.N.i31
  instance i29
  connections G0 {
    M.N.i31.po6[0] -> M.N.i31.pi2[0]
    i29.x0o9 -> M.N.i31.pi2
    M.N.i31.po5 -> i29.x0i23
    i29.po24[0] -> i29.x0i17
    M.N.i31.po7 -> i29.pi23
    i29.po2 -> i29.pi5
    M.N.i31.po3 -> i29.x0i23
    i29.po4[0] -> i29.pi20
    M.N.i31.po14[0] -> i29.x0i1
    i29.po14 -> i29.x0i19
    M.N.i31.po9 -> i29.pi31[0]
    i29.x0o13[0] -> i29.x0i23[0]
    M.N.i31.po12[0] -> i29.pi27
    i29.x0o20 -> i29.x0i3
    M.N.i31.po10 -> i29.pi8
    M.N.i31.po1 -> i29.pi5[1]
    M.N.i31.po7[1] -> i29.pi1[0]
    i29.po11 -> i29.x0i23[0]
    M.N.i31.po3[1] -> i29.x0i1
    M.N.i31.po15[0] -> i29.x0i18[0]
    M.N.i31.po12 -> i29.pi0
    M.N.i31.po9[1] -> i29.pi5
    i29.x0o26[0] -> i29.x0i15[0]
    M.N.i31.po3[2] -> M.N.i31.pi0[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.N.i31.ch10
      i29.ch22
      i29.ch15
      M.N.i31.ch5
    }
    packet Pk1 group 1 {
      M.N.i31.ch15
      M.N.i31.ch1
      i29.ch1
    }
    packet Pk2 id 4 group 0 {
      i29.ch14
      M.N.i31.ch9
      M.N.i31.ch7
    }
    packet Pk3 group 3 {
      i29.ch19
      i29.ch12
      i29.ch33
    }
    packet Pk4 group 3 {
      i29.ch0
      i29.ch10
      i29.ch5
    }
    packet Pk5 id 10 group 1 {
      i29.ch32
      M.N.i31.ch12
      i29.ch3
    }
    packet Pk6 id 12 group 3 {
      i29.ch24
      i29.ch30
      i29.ch23
    }
    packet Pk7 id 14 group 2 {
      M.N.i31.ch11
      i29.ch4
      i29.ch13
    }
    packet Pk8 id 16 group 3 {
      i29.ch21
      i29.ch9
      i29.ch28
    }
  } omit {
    M.N.i31.ch2
    i29.ch2
    i29.ch31
    M.N.i31.ch14
    M.N.i31.ch4
    M.N.i31.ch6
    i29.ch11
    M.N.i31.ch0
    i29.ch20
    i29.ch18
    i29.ch16
    i29.ch6
    M.N.i31.ch3
    i29.ch17
    M.N.i31.ch16
    i29.ch26
    i29.ch29
    i29.ch27
    i29.ch25
    M.N.i31.ch13
    M.N.i31.ch8
    i29.ch8
    i29.ch7
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      i29.ch23
    }
    packet Pk1 group 3 {
      i29.ch17
    }
    packet Pk2 group 1 {
      i29.ch10
    }
    packet Pk3 id 6 group 0 {
      i29.ch5
    }
    packet Pk4 group 1 {
      M.N.i31.ch16
    }
    packet Pk5 group 3 {
      i29.ch3
    }
    packet Pk6 id 12 group 2 {
      i29.ch14
    }
    packet Pk7 id 14 group 2 {
      M.N.i31.ch0
      M.N.i31.ch0
    }
    packet Pk8 group 2 {
      
    }
    packet Pk9 id 18 group 2 {
      i29.ch23
    }
    packet Pk10 group 3 {
      
    }
    packet Pk11 id 22 group 2 {
      
    }
    packet Pk12 id 24 group 2 {
      
    }
    packet Pk13 id 26 group 3 {
      
    }
    packet Pk14 group 2 {
      
    }
    packet Pk15 id 30 group 2 {
      
    }
    packet Pk16 id 32 group 0 {
      
    }
  } omit {
    M.N.i31.ch11
    M.N.i31.ch1
    i29.ch27
    M.N.i31.ch7
    i29.ch24
    i29.ch20
    i29.ch1
    M.N.i31.ch3
    M.N.i31.ch2
    M.N.i31.ch6
    i29.ch30
    i29.ch7
    M.N.i31.ch13
    i29.ch29
    M.N.i31.ch14
    M.N.i31.ch9
    i29.ch18
    i29.ch13
    i29.ch9
    i29.ch4
    i29.ch33
    i29.ch19
    i29.ch21
    i29.ch28
    M.N.i31.ch4
    i29.ch2
    M.N.i31.ch15
    M.N.i31.ch8
    i29.ch32
    i29.ch22
    M.N.i31.ch12
    i29.ch25
    i29.ch26
    i29.ch16
    M.N.i31.ch10
    i29.ch11
    i29.ch0
    i29.ch31
    M.N.i31.ch5
    i29.ch6
    i29.ch8
    i29.ch12
    i29.ch15
  }
  telemetry packets PS2 {
    packet Pk0 group 1 {
      i29.ch11
      i29.ch0
    }
    packet Pk1 group 1 {
      i29.ch6
      i29.ch10
    }
    packet Pk2 group 0 {
      i29.ch25
      i29.ch13
      i29.ch25
    }
    packet Pk3 id 6 group 3 {
      i29.ch1
      i29.ch32
    }
    packet Pk4 group 0 {
      i29.ch22
      M.N.i31.ch12
    }
    packet Pk5 id 10 group 3 {
      i29.ch15
      i29.ch19
    }
    packet Pk6 group 0 {
      i29.ch20
      M.N.i31.ch4
    }
    packet Pk7 group 0 {
      M.N.i31.ch11
      i29.ch16
    }
    packet Pk8 id 16 group 0 {
      i29.ch29
      M.N.i31.ch0
    }
    packet Pk9 group 0 {
      M.N.i31.ch9
    }
    packet Pk10 group 3 {
      M.N.i31.ch2
      M.N.i31.ch2
    }
    packet Pk11 group 1 {
      M.N.i31.ch13
    }
    packet Pk12 id 24 group 0 {
      i29.ch21
    }
    packet Pk13 group 2 {
      i29.ch30
    }
    packet Pk14 group 3 {
      i29.ch17
    }
    packet Pk15 id 30 group 3 {
      i29.ch5
      i29.ch5
    }
    packet Pk16 group 2 {
      i29.ch28
      i29.ch28
    }
    packet Pk17 group 1 {
      i29.ch2
    }
    packet Pk18 id 36 group 1 {
      M.N.i31.ch15
    }
    packet Pk19 id 38 group 1 {
      i29.ch23
    }
    packet Pk20 group 1 {
      i29.ch3
    }
    packet Pk21 id 42 group 1 {
      i29.ch33
    }
    packet Pk22 group 2 {
      i29.ch9
    }
    packet Pk23 id 46 group 1 {
      i29.ch12
    }
    packet Pk24 group 2 {
      i29.ch14
    }
    packet Pk25 id 50 group 3 {
      M.N.i31.ch14
    }
    packet Pk26 group 1 {
      M.N.i31.ch3
    }
    packet Pk27 id 54 group 2 {
      M.N.i31.ch5
    }
    packet Pk28 id 56 group 1 {
      M.N.i31.ch6
    }
    packet Pk29 id 58 group 0 {
      i29.ch26
    }
    packet Pk30 id 60 group 2 {
      M.N.i31.ch10
    }
    packet Pk31 group 1 {
      i29.ch18
    }
    packet Pk32 id 64 group 2 {
      i29.ch4
    }
    packet Pk33 group 3 {
      i29.ch27
    }
  } omit {
    i29.ch31
    i29.ch24
    M.N.i31.ch7
    i29.ch8
    M.N.i31.ch8
    i29.ch7
    M.N.i31.ch16
    M.N.i31.ch1
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 2 {
      i29.ch1
      i29.ch29
      i29.ch12
      i29.ch15
      i29.ch30
      i29.ch15
    }
    packet Pk1 id 2 group 0 {
      i29.ch19
      i29.ch11
      i29.ch26
      i29.ch2
      M.N.i31.ch15
    }
    packet Pk2 group 1 {
      M.N.i31.ch4
      i29.ch33
      i29.ch18
      i29.ch5
      i29.ch13
    }
    packet Pk3 id 6 group 2 {
      M.N.i31.ch1
      M.N.i31.ch8
      i29.ch28
      i29.ch3
    }
    packet Pk4 id 8 group 2 {
      i29.ch32
      i29.ch31
      i29.ch9
      M.N.i31.ch9
    }
    packet Pk5 group 1 {
      i29.ch21
      i29.ch25
      i29.ch0
      M.N.i31.ch5
    }
    packet Pk6 id 12 group 2 {
      M.N.i31.ch14
      i29.ch23
      i29.ch24
      M.N.i31.ch16
    }
    packet Pk7 id 14 group 1 {
      i29.ch4
      M.N.i31.ch0
      i29.ch10
      M.N.i31.ch13
    }
    packet Pk8 group 3 {
      M.N.i31.ch10
      i29.ch16
      i29.ch20
      i29.ch8
    }
  } omit {
    i29.ch14
    M.N.i31.ch6
    i29.ch22
    M.N.i31.ch12
    M.N.i31.ch11
    M.N.i31.ch2
    i29.ch7
    i29.ch27
    i29.ch17
    M.N.i31.ch7
    M.N.i31.ch3
    i29.ch6
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 0 {
      i29.ch8
      M.N.i31.ch11
      i29.ch22
      i29.ch14
      i29.ch15
      i29.ch21
    }
    packet Pk1 group 2 {
      M.N.i31.ch7
      i29.ch2
      i29.ch4
      M.N.i31.ch12
      i29.ch29
      i29.ch26
    }
    packet Pk2 group 1 {
      i29.ch0
      M.N.i31.ch13
      i29.ch12
      i29.ch9
      i29.ch27
    }
    packet Pk3 group 2 {
      M.N.i31.ch2
      M.N.i31.ch5
      i29.ch31
      M.N.i31.ch9
      i29.ch17
    }
    packet Pk4 id 8 group 1 {
      i29.ch24
      i29.ch32
      i29.ch33
      M.N.i31.ch4
      i29.ch10
    }
  } omit {
    i29.ch18
    i29.ch20
    i29.ch6
    i29.ch25
    M.N.i31.ch10
    i29.ch13
    i29.ch1
    i29.ch11
    M.N.i31.ch14
    i29.ch16
    i29.ch3
    M.N.i31.ch1
    M.N.i31.ch3
    i29.ch5
    M.N.i31.ch8
    i29.ch30
    i29.ch23
    i29.ch7
    M.N.i31.ch6
    M.N.i31.ch16
    i29.ch28
    M.N.i31.ch0
    M.N.i31.ch15
    i29.ch19
  }
}
}
}
module M {
module N {
deployment topology Top34 {
  instance K.i30
  instance M.i28
  instance i29
  instance M.N.i31
  instance K.i32
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  event connections instance Fx.evLog
  text event connections instance Fx.txtLog
  connections G0 {
    M.i28.po3[0] -> K.i32.pi8[0]
    M.i28.po12 -> i29.x0i19
    K.i30.x0o13[0] -> i29.x0i15[0]
    M.i28.po14 -> K.i32.pi2[0]
    K.i32.x0o24[0] -> i29.pi27
    M.N.i31.po10 -> i29.pi7[0]
    K.i32.x0o26 -> K.i30.pi4[0]
    i29.x0o8[0] -> K.i30.pi1[0]
    M.i28.po12[1] -> i29.pi27
    M.N.i31.po12[0] -> K.i32.pi8
    K.i30.x0o26 -> i29.x0i31
    M.i28.po10[0] -> i29.pi8
    M.N.i31.po1[0] -> K.i32.x0i18
    M.i28.po3 -> i29.x0i15[0]
    i29.po15[0] -> i29.x0i1[1]
    K.i30.x0o24 -> K.i32.x0i15
    K.i30.x0o7 -> i29.x0i18[0]
    K.i30.x0o7 -> K.i30.x0i18[0]
    i29.x0o4[0] -> i29.pi3
    M.N.i31.po5 -> K.i30.x0i15
    i29.x0o20 -> i29.pi16[0]
    i29.po2 -> i29.pi31[0]
    K.i30.x0o29[0] -> K.i30.x0i19
    K.i32.x0o28[0] -> i29.x0i30
    M.i28.po9 -> i29.pi8
    i29.po28[0] -> K.i30.x0i30[0]
    K.i32.po10[0] -> K.i30.pi3[0]
    K.i30.x0o21[0] -> i29.pi5[2]
    M.N.i31.po1[1] -> i29.pi7
    i29.po15 -> i29.pi18
    M.i28.po7 -> i29.pi8
  }
}
}
}
