module K {
port P28(a0: M.E12, a1: M.N.S22)
}
module M {
instance i76: M.C42 base id 0x220000
}
module K {
instance i62: K.C38 base id 0x140000 queue size 10 stack size 1024 priority 5
}
module K {
dictionary constant c17 = 8
}
module K {
active component C38 {
  telemetry port tlmOut
  command recv port cmdIn
  command reg port cmdRegOut
  param set port prmSetOut
  product request port productRequestOut
  text event port textEventOut
  event port eventOut
  command resp port cmdResponseOut
  param get port prmGetOut
  product get port productGetOut
  time get port timeGetOut
  product send port productSendOut
  sync product recv port productRecvIn
  telemetry ch4: M.E21 update on change
  event ev1() severity activity high format "e"
  event ev8(a0: I64) severity diagnostic format "e {}"
  product record rec3: U32
  import M.If35
  guarded command cmd3()
  event ev25(a0: I32) severity diagnostic format "e {}"
  event ev26(a0: M.T13, a1: M.N.AaA8) severity warning low format "e {} {}"
  event ev3() severity activity high format "e"
  event ev19(a0: E20, a1: U32) severity diagnostic format "e {} {}"
  state machine instance smi1: M.SM30
  product record rec1: M.N.AaA8
  event ev23(a0: I16, a1: bool) severity warning low format "e {} {}"
  event ev20(a0: T16) severity diagnostic format "e {}"
  event ev30(a0: M.E3, a1: T16) severity diagnostic format "e {} {}"
  telemetry ch3: I16 update on change
  event ev18(a0: M.N.AaA8) severity activity high format "e {}"
  product container cont4
  product record rec0: M.N.T9
  event ev11(a0: M.E12) severity activity high format "e {}"
  guarded command cmd2()
  product record rec6: T16 array
  event ev32(a0: T23) severity diagnostic format "e {}"
  event ev29(a0: U8) severity activity high format "e {}"
  param prm3: U16 default 1
  event ev12(a0: U32) severity diagnostic format "e {}"
  event ev2(a0: M.E21) severity diagnostic format "e {}"
  product container cont1
  sync input port pi4: [1] M.P27
  guarded input port pi2: M.P26
  sync command cmd0()
  param prm4: I64 default 1
  param prm5: F64 default 1
  product record rec5: U8
  state machine instance smi2: M.SM30
  state machine instance smi0: K.SM31
  event ev31() severity activity high format "e"
  product record rec7: M.N.AaA7
  async input port pi3: [3] M.P27
  product container cont0
  output port po0: [1] P25
  param prm0: I64 default 1
  telemetry ch1: I32 update on change
  event ev22(a0: M.N.T5, a1: F64) severity warning low format "e {} {}"
  telemetry ch0: I16
  event ev28(a0: U64, a1: M.S15) severity diagnostic format "e {} {}"
  event ev4() severity warning low format "e"
  event ev9(a0: T16, a1: bool) severity activity high format "e {} {}"
  event ev7() severity activity high format "e"
  event ev17(a0: M.E21, a1: U32) severity activity high format "e {} {}"
  async command cmd4()
  sync command cmd1(a0: U8, a1: M.AaE6)
  event ev21(a0: I32, a1: M.AaE6) severity diagnostic format "e {} {}"
  output port po1: K.P28
  product container cont2
  param prm8: U32 default 1
  event ev27() severity activity high format "e"
  event ev24(a0: M.N.T9, a1: M.N.AaA8) severity diagnostic format "e {} {}"
  param prm2: F64 default 1
  state machine instance smi3: M.SM30
  param prm7: F32 default 1
  event ev13(a0: S18, a1: U16) severity warning low format "e {} {}"
  telemetry ch2: U8 update on change
  event ev6() severity diagnostic format "e"
  event ev16(a0: E20, a1: M.E3) severity diagnostic format "e {} {}"
  event ev15(a0: bool) severity warning low format "e {}"
  product record rec8: F32
  state machine instance smi5: K.SM31
  state machine instance smi4: K.SM31
  param prm6: F32 default 1
  event ev14(a0: string) severity activity high format "e {}"
  product record rec2: bool
  event ev5(a0: bool, a1: F64) severity activity high format "e {} {}"
  param prm1: U16 default 1
  event ev10() severity warning low format "e"
  product container cont3
  event ev0(a0: string size 11, a1: E20) severity activity high format "e {} {}"
  product record rec4: M.E21
}
}
module M {
module N {
constant BBc11 = [0]
}
}
module M {
passive component C42 {
  command reg port cmdRegOut
  command recv port cmdIn
  event port eventOut
  sync product recv port productRecvIn
  product send port productSendOut
  command resp port cmdResponseOut
  product request port productRequestOut
  telemetry port tlmOut
  param get port prmGetOut
  time get port timeGetOut
  text event port textEventOut
  param set port prmSetOut
  product get port productGetOut
  product record rec5: M.N.T5
  event ev11() severity diagnostic format "e"
  event ev25(a0: M.N.T5) severity activity high format "e {}"
  product container cont3
  product container cont1
  event ev10(a0: M.E21, a1: M.E21) severity activity high format "e {} {}"
  output port po3: [2] M.P26
  event ev26() severity diagnostic format "e"
  param prm1: F64 default 1
  event ev4(a0: F32, a1: U32) severity warning low format "e {} {}"
  output port po2: [2] M.P26
  guarded command cmd0()
  event ev9(a0: I8, a1: M.E3) severity warning low format "e {} {}"
  event ev33(a0: E20, a1: M.N.T9) severity activity high format "e {} {}"
  guarded input port pi0: [2] M.P27
  sync command cmd3()
  event ev30() severity warning low format "e"
  product record rec4: M.AaE6 array
  event ev3(a0: M.AaE6) severity diagnostic format "e {}"
  guarded command cmd4(a0: M.T13, a1: F64)
  product record rec0: U32 array
  event ev14(a0: M.T13, a1: S18) severity diagnostic format "e {} {}"
  product record rec3: I16
  event ev12(a0: M.AaE6, a1: M.N.T5) severity diagnostic format "e {} {}"
  event ev23() severity activity high format "e"
  param prm2: F32 default 1
  sync input port pi4: [1] M.P27
  event ev1(a0: I8) severity diagnostic format "e {}"
  event ev15() severity warning low format "e"
  guarded command cmd2(a0: U16)
  event ev21() severity diagnostic format "e"
  event ev6(a0: U16, a1: M.N.S22) severity activity high format "e {} {}"
  event ev8() severity warning low format "e"
  sync command cmd6()
  event ev18() severity diagnostic format "e"
  event ev16(a0: M.A4, a1: M.N.S22) severity diagnostic format "e {} {}"
  event ev7(a0: bool, a1: I32) severity activity high format "e {} {}"
  sync command cmd1()
  param prm0: U8 default 1
  event ev20(a0: I32) severity diagnostic format "e {}"
  event ev5(a0: T16) severity activity high format "e {}"
  event ev22() severity diagnostic format "e"
  event ev29(a0: U8) severity diagnostic format "e {}"
  product record rec1: F32
  event ev31() severity activity high format "e"
  sync command cmd5()
  product record rec2: F64 array
  event ev2(a0: M.N.AaA8) severity warning low format "e {}"
  telemetry ch0: M.E3 update on change
  event ev0(a0: string, a1: I64) severity warning low format "e {} {}"
  guarded command cmd7(a0: M.S15)
  import M.If32
  event ev19(a0: M.N.T5) severity activity high format "e {}"
  event ev24(a0: M.E3) severity warning low format "e {}"
  event ev27(a0: M.E21) severity activity high format "e {}"
  product container cont6
  sync command cmd8()
  event ev32(a0: I32, a1: S18) severity diagnostic format "e {} {}"
  product container cont2
  product container cont0
  event ev13(a0: S18) severity activity high format "e {}"
  event ev28(a0: I8, a1: F32) severity activity high format "e {} {}"
  product container cont5
  event ev17(a0: M.N.T9) severity activity high format "e {}"
  product container cont4
  sync input port pi1: P25
}
}
module M {
module N {
array AaA7 = [7] M.AaE6
}
}
module K {
instance Aai72: M.C41 base id 0x1E0000
}
module M {
constant Aac1 = 1.5
}
module K {
instance i57: M.C42 base id 0xF0000
}
module M {
instance i58: M.C41 base id 0x100000
}
module M {
dictionary enum E21 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
constant c10 = { m13 = [1,2], m3 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m10 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m4 = 2.5, m12 = [1,2], m2 = 1, m5 = 2.5, m15 = 1, m0 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m9 = 1, m6 = true, m11 = true, m1 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m7 = 1, m16 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m14 = 1, m8 = "s" }
module M {
module N {
dictionary struct S22 { f5: U32, f0: U8, f1: I64, f2: M.T13, f8: F64, f3: I8, f4: [3] U32, f7: I8, f6: U8 }
}
}
module M {
module N {
dictionary type T9 = M.A4
}
}
module M {
module N {
instance i50: M.C42 base id 0x80000
}
}
module M {
instance i45: M.C42 base id 0x30000
}
module K {
instance i71: M.C41 base id 0x1D0000
}
instance i68: C40 base id 0x1A0000
port P25(a0: I32, a1: I8)
module M {
deployment topology Top77 {
  instance K.BBi73
  instance M.i66
  instance i64
  instance M.i52
  instance M.i59
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  connections G0 {
    i64.x0o7 -> M.i52.x0i3
    M.i59.x3o2 -> K.BBi73.x0i6
    i64.x0o5 -> M.i66.x0i3
    M.i52.x0o1 -> M.i59.x0i6
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      i64.ch5
    }
    packet Pk1 id 2 group 2 {
      M.i59.ch1
    }
    packet Pk2 group 3 {
      K.BBi73.ch7
    }
    packet Pk3 id 6 group 1 {
      i64.ch1
    }
    packet Pk4 group 2 {
      K.BBi73.ch5
    }
    packet Pk5 group 0 {
      K.BBi73.ch8
      K.BBi73.ch8
    }
    packet Pk6 id 12 group 2 {
      i64.ch2
    }
    packet Pk7 id 14 group 3 {
      K.BBi73.ch4
    }
    packet Pk8 group 3 {
      
    }
  } omit {
    K.BBi73.ch0
    M.i59.ch2
    K.BBi73.ch6
    M.i66.ch0
    i64.ch0
    M.i59.ch3
    M.i59.ch0
    M.i52.ch0
    K.BBi73.ch1
    K.BBi73.ch2
    K.BBi73.ch3
    i64.ch8
    i64.ch6
    i64.ch4
    i64.ch7
    i64.ch3
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      i64.ch5
      i64.ch4
      i64.ch4
    }
    packet Pk1 id 2 group 2 {
      M.i59.ch0
    }
    packet Pk2 group 2 {
      M.i59.ch2
    }
    packet Pk3 group 2 {
      K.BBi73.ch2
      K.BBi73.ch2
    }
    packet Pk4 group 3 {
      K.BBi73.ch6
    }
    packet Pk5 group 2 {
      K.BBi73.ch5
    }
    packet Pk6 id 12 group 3 {
      K.BBi73.ch7
    }
    packet Pk7 id 14 group 2 {
      M.i59.ch1
    }
    packet Pk8 group 2 {
      K.BBi73.ch3
    }
  } omit {
    K.BBi73.ch0
    i64.ch1
    K.BBi73.ch1
    M.i52.ch0
    i64.ch3
    i64.ch7
    M.i66.ch0
    i64.ch6
    M.i59.ch3
    K.BBi73.ch8
    i64.ch8
    i64.ch2
    K.BBi73.ch4
    i64.ch0
  }
  telemetry packets PS2 {
    packet Pk0 group 2 {
      i64.ch6
      M.i59.ch0
      i64.ch5
      i64.ch1
    }
    packet Pk1 id 2 group 1 {
      K.BBi73.ch1
      M.i59.ch3
      K.BBi73.ch5
    }
    packet Pk2 group 2 {
      M.i52.ch0
      M.i59.ch1
      K.BBi73.ch4
    }
    packet Pk3 group 1 {
      K.BBi73.ch8
      K.BBi73.ch6
      i64.ch2
    }
    packet Pk4 id 8 group 1 {
      i64.ch4
      K.BBi73.ch3
      i64.ch3
    }
    packet Pk5 group 2 {
      K.BBi73.ch0
      i64.ch8
      i64.ch0
    }
  } omit {
    i64.ch7
    K.BBi73.ch2
    M.i59.ch2
    M.i66.ch0
    K.BBi73.ch7
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 1 {
      K.BBi73.ch0
      M.i66.ch0
      K.BBi73.ch7
      i64.ch5
      i64.ch7
    }
    packet Pk1 group 2 {
      i64.ch6
      M.i52.ch0
      i64.ch4
      K.BBi73.ch5
      K.BBi73.ch3
    }
    packet Pk2 id 4 group 0 {
      i64.ch0
      i64.ch2
      i64.ch8
      i64.ch1
    }
    packet Pk3 group 2 {
      K.BBi73.ch6
      K.BBi73.ch1
      K.BBi73.ch4
      K.BBi73.ch8
    }
    packet Pk4 id 8 group 1 {
      M.i59.ch2
      M.i59.ch0
      M.i59.ch3
      M.i59.ch1
    }
  } omit {
    i64.ch3
    K.BBi73.ch2
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 0 {
      i64.ch1
      M.i59.ch3
      K.BBi73.ch6
      K.BBi73.ch2
      i64.ch5
      K.BBi73.ch0
      K.BBi73.ch5
      K.BBi73.ch4
      M.i59.ch1
      i64.ch0
      i64.ch4
      M.i59.ch0
      i64.ch2
      i64.ch7
      K.BBi73.ch8
      i64.ch3
      M.i52.ch0
      K.BBi73.ch7
      i64.ch6
    }
  } omit {
    K.BBi73.ch1
    M.i59.ch2
    M.i66.ch0
    K.BBi73.ch3
    i64.ch8
  }
}
}
module M {
module N {
instance i46: M.C39 base id 0x40000
}
}
module M {
interface If32 {
  output port x0o0: [3] M.P26
  output port x0o1: M.P27
  output port x0o2: M.P29
  guarded input port x0i3: K.P28
  sync input port x0i4: [2] M.P24
  output port x0o5: K.P28
  sync input port x0i6: [2] M.P27
  output port x0o7: [6] K.P28
  output port x0o8: K.P28
}
}
