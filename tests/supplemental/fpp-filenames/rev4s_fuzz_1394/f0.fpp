module K {
instance i19: K.C15 base id 0x30000 queue size 10
}
module M {
module N {
deployment topology Top27 {
  import Top23
  instance M.i17
  instance M.i18
  instance K.i19
  import Top26
  connections G0 {
    M.i17.po0 -> K.i19.pi2
  }
  connections G1 {
    M.i17.po2 -> M.i18.pi8[0]
    M.i17.po2 -> M.i18.pi5
    K.i19.po1[0] -> M.i17.pi1
    M.i18.po6 -> M.i17.pi1
    K.i19.po1[1] -> M.i18.pi9[2]
    M.i18.po6[1] -> M.i17.pi1
    M.i18.po10 -> M.i18.pi8
    M.i18.po10[1] -> K.i19.pi0
  }
  connections G2 {

  }
  connections G3 {
    M.i17.po3 -> K.i19.pi0
    M.i18.po3 -> M.i18.pi5
    M.i18.po3 -> K.i19.pi0[5]
  }
  connections G4 {
    M.i18.po4 -> K.i19.pi0
    M.i18.po6[2] -> M.i18.pi11
    M.i17.po3 -> M.i18.pi5
    M.i17.po3[2] -> M.i18.pi8[0]
    M.i18.po1 -> M.i18.pi5[0]
    M.i17.po4[0] -> M.i18.pi0
    M.i18.po10[2] -> K.i19.pi2
    M.i17.po4 -> M.i18.pi11[0]
    M.i18.po7[0] -> M.i18.pi11
    M.i18.po4 -> K.i19.pi0[4]
    M.i17.po2 -> M.i18.pi2[0]
    M.i17.po2[3] -> K.i19.pi0[3]
    M.i18.po7[1] -> K.i19.pi2[5]
  }
}
}
}
module M {
deployment topology Top24 {
  instance M.i17
  import Top23
  instance M.i18
  instance K.i19
  connections G0 {
    M.i17.po3[0] -> M.i17.pi1[0]
    M.i17.po0 -> M.i18.pi0
    M.i18.po6[0] -> M.i18.pi2[0]
  }
  connections G1 {

  }
  connections G2 {
    M.i18.po10 -> M.i17.pi1[0]
    M.i17.po3[1] -> M.i18.pi5[0]
    M.i17.po3 -> M.i18.pi5
    K.i19.po1[0] -> M.i18.pi0
    M.i18.po10 -> M.i18.pi2[0]
    M.i18.po4[0] -> M.i18.pi5
    K.i19.po1[1] -> M.i17.pi1[1]
    M.i18.po10[2] -> M.i18.pi2
    M.i18.po1[0] -> K.i19.pi0[0]
  }
  connections G3 {
    M.i18.po3[0] -> K.i19.pi2[4]
    M.i17.po3[3] -> M.i17.pi1[0]
    M.i18.po6[1] -> K.i19.pi0
    M.i18.po7[0] -> M.i18.pi5
    M.i17.po4 -> M.i18.pi8
  }
  connections G4 {
    M.i18.po6 -> K.i19.pi0
    M.i17.po4[1] -> M.i18.pi0[0]
    M.i17.po2[0] -> M.i18.pi11
    M.i18.po3[1] -> K.i19.pi0[1]
  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      M.i17.ch2
      M.i18.ch4
    }
    packet Pk1 group 2 {
      M.i18.ch11
    }
    packet Pk2 group 2 {
      M.i18.ch9
      M.i18.ch9
    }
    packet Pk3 id 6 group 3 {
      M.i17.ch1
    }
    packet Pk4 id 8 group 3 {
      M.i18.ch1
    }
    packet Pk5 group 3 {
      M.i18.ch0
    }
    packet Pk6 id 12 group 0 {
      K.i19.ch3
    }
    packet Pk7 group 2 {
      K.i19.ch0
      K.i19.ch0
    }
    packet Pk8 id 16 group 2 {
      M.i18.ch6
      M.i18.ch6
    }
    packet Pk9 group 0 {
      K.i19.ch2
    }
    packet Pk10 id 20 group 0 {
      M.i18.ch8
    }
    packet Pk11 group 0 {
      M.i17.ch4
    }
  } omit {
    M.i18.ch3
    K.i19.ch1
    M.i18.ch2
    M.i17.ch0
    M.i17.ch3
    M.i18.ch10
    M.i18.ch7
    M.i18.ch5
  }
}
}
module M {
struct S3 { f2: M.A1, f8: U64, f0: I8, f5: U64, f10: M.A1, f7: U8, f9: [2] U64, f1: F32, f3: [1] U8, f4: M.E2, f11: F64, f6: M.A1 }
}
module M {
active component C13 {
  text event port textEventOut
  product get port productGetOut
  telemetry port tlmOut
  param get port prmGetOut
  command recv port cmdIn
  command reg port cmdRegOut
  param set port prmSetOut
  sync product recv port productRecvIn
  event port eventOut
  time get port timeGetOut
  product send port productSendOut
  command resp port cmdResponseOut
  product request port productRequestOut
  guarded input port pi0: [1] M.N.P9
  output port po1: M.N.P9
  async input port pi2: M.N.P9
  output port po3: [3] M.N.P9
  output port po4: [3] M.N.P9
  async input port pi5: M.N.P9
  output port po6: [3] M.N.P9
  output port po7: [2] M.N.P9
  guarded input port pi8: M.N.P9
  guarded input port pi9: [3] M.N.P9
  output port po10: [3] M.N.P9
  async input port pi11: M.N.P9
  telemetry ch0: I8 id 0x0
  telemetry ch1: U16 id 0x3 update on change
  telemetry ch2: U32 update on change
  telemetry ch3: M.E2 update on change
  telemetry ch4: M.A1 id 0xC
  telemetry ch5: M.S3 id 0xF update on change
  telemetry ch6: U16 id 0x12
  telemetry ch7: I32 id 0x15 update on change
  telemetry ch8: F64 id 0x18
  telemetry ch9: M.N.S5 update on change
  telemetry ch10: M.N.S5 update on change
  telemetry ch11: I16 id 0x21 update on change
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1(a0: M.A7) severity diagnostic format "e {}"
  event ev2(a0: U64, a1: F32) severity warning low format "e {} {}"
  event ev3(a0: M.A1, a1: M.A1) severity warning low format "e {} {}"
  event ev4(a0: M.A1) severity diagnostic format "e {}"
  event ev5() severity diagnostic id 0xF format "e"
  event ev6(a0: M.A1) severity warning low format "e {}"
  event ev7(a0: M.S3) severity warning low id 0x15 format "e {}"
  event ev8(a0: I8, a1: U64) severity warning low format "e {} {}"
  event ev9(a0: M.A7) severity activity high format "e {}"
  event ev10() severity diagnostic id 0x1E format "e"
  event ev11(a0: M.E6) severity diagnostic format "e {}"
  async command cmd0(a0: M.A1)
  async command cmd1() opcode 0x4
  guarded command cmd2(a0: M.E2, a1: I32) opcode 0x7
  async command cmd3()
  guarded command cmd4(a0: I16, a1: M.E6)
  guarded command cmd5(a0: string) opcode 0x10
  param prm0: I16 default 1 id 0x0
  param prm1: U32 default 1
  param prm2: F32 default 1 id 0x6
  param prm3: U8 default 1
  param prm4: U8 default 1 id 0xC
  param prm5: U16 default 1
  param prm6: I8 default 1 id 0x12
  param prm7: I32 default 1 id 0x15
  param prm8: F64 default 1
  param prm9: I16 default 1 id 0x1B
  param prm10: I64 default 1 id 0x1E
  param prm11: F32 default 1 id 0x21
  param prm12: I32 default 1
  param prm13: F64 default 1 id 0x27
  param prm14: U8 default 1
  param prm15: U64 default 1
  param prm16: I32 default 1 id 0x30
  product record rec0: M.S4
  product record rec1: bool id 0x3
  product record rec2: F64 id 0x6
  product record rec3: M.E2
  product record rec4: U8 array id 0xC
  product record rec5: I32
  product record rec6: M.E2 id 0x12
  product record rec7: M.A7 array id 0x15
  product record rec8: M.A1 id 0x18
  product record rec9: U32 array
  product record rec10: M.E6
  product record rec11: M.S4
  product container cont0
}
}
state machine SM10 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  initial do { a0, a1 } enter S0
  choice C0 { if g1 do { a1, a1 } enter C1 else enter S1 }
  choice C1 { if g1 enter S0 else do { a0, a0 } enter S1 }
  state S0 { on s0 enter S1 }
  state S1 { on s0 do { a0, a1 } enter C0 }
}
module M {
active component C12 {
  product send port productSendOut
  sync product recv port productRecvIn
  param set port prmSetOut
  command recv port cmdIn
  time get port timeGetOut
  product get port productGetOut
  param get port prmGetOut
  telemetry port tlmOut
  command reg port cmdRegOut
  product request port productRequestOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  param prm6: F32 default 1
  product record rec2: M.E6
  event ev4() severity warning low format "e"
  param prm5: U32 default 1
  telemetry ch0: M.E2
  state machine instance smi4: SM10
  state machine instance smi7: SM10
  telemetry ch32: M.S4
  event ev6(a0: U32) severity warning low format "e {}"
  product record rec11: string size 32
  telemetry ch4: M.A7
  telemetry ch28: M.E2 update on change
  param prm0: I32 default 1
  telemetry ch17: M.A1 update on change
  product record rec8: I32 array
  product record rec9: I16
  state machine instance smi3: SM10
  product record rec0: M.E2 array
  param prm4: I32 default 1
  event ev8(a0: I16, a1: F32) severity activity high format "e {} {}"
  event ev1(a0: M.A1) severity activity high format "e {}"
  telemetry ch27: I32
  telemetry ch8: M.A7 update on change
  event ev7() severity diagnostic format "e"
  state machine instance smi2: SM10
  telemetry ch30: I8
  telemetry ch20: I8 update on change
  telemetry ch10: U32
  telemetry ch21: U8
  event ev11() severity diagnostic format "e"
  telemetry ch11: I16 update on change
  telemetry ch31: U32
  product record rec7: I8
  telemetry ch16: M.E2
  event ev9(a0: M.S4) severity diagnostic format "e {}"
  telemetry ch18: bool update on change
  telemetry ch13: U64 update on change
  product record rec4: M.N.S5
  event ev5(a0: U16) severity diagnostic format "e {}"
  telemetry ch12: I16
  telemetry ch15: F64
  product container cont0
  telemetry ch26: U64 update on change
  async command NOP
  async command cmd2()
  telemetry ch9: F64
  param prm2: U64 default 1
  product record rec6: M.E2
  param prm3: I8 default 1
  guarded command cmd0(a0: M.E2)
  product record rec3: M.E6
  telemetry ch19: U8
  event ev2(a0: M.E6, a1: string) severity warning low format "e {} {}"
  state machine instance smi0: SM10
  telemetry ch1: U8 update on change
  state machine instance smi1: SM10
  product record rec5: M.A7
  telemetry ch29: U32 update on change
  telemetry ch33: I64 update on change
  telemetry ch5: U16 update on change
  state machine instance smi8: SM10
  telemetry ch6: M.E2 update on change
  event ev0(a0: M.S4, a1: string size 6) severity warning low format "e {} {}"
  telemetry ch25: F32
  product record rec10: M.E2 array
  sync command cmd1(a0: I16)
  telemetry ch24: I8
  telemetry ch3: M.E2 update on change
  state machine instance smi6: SM10
  event ev3(a0: M.S4) severity activity high format "e {}"
  product record rec1: M.S3
  event ev10(a0: M.S3, a1: I16) severity diagnostic format "e {} {}"
  state machine instance smi5: SM10
  param prm1: U64 default 1
  telemetry ch22: U16 update on change
  telemetry ch14: I16
  telemetry ch2: M.S3
  telemetry ch7: I64 update on change
  telemetry ch23: bool update on change
}
}
module M {
queued component C14 {
  telemetry port tlmOut
  param get port prmGetOut
  product get port productGetOut
  product send port productSendOut
  command resp port cmdResponseOut
  command recv port cmdIn
  command reg port cmdRegOut
  time get port timeGetOut
  text event port textEventOut
  param set port prmSetOut
  product request port productRequestOut
  event port eventOut
  sync product recv port productRecvIn
  sync command cmd5()
  event ev5(a0: M.S4, a1: M.S3) severity activity high format "e {} {}"
  event ev0() severity activity high format "e"
  event ev14(a0: M.S4, a1: bool) severity diagnostic format "e {} {}"
  product record rec7: M.E2 array
  event ev16(a0: M.A1, a1: U16) severity warning low format "e {} {}"
  async command cmd10(a0: M.E2, a1: M.N.S5)
  product container cont5
  param prm2: I32 default 1
  guarded command cmd4(a0: M.S3)
  product container cont6
  output port po0: [1] M.N.P9
  state machine instance smi0: SM10
  event ev1(a0: M.S4, a1: M.A7) severity activity high format "e {} {}"
  event ev13(a0: I16, a1: M.S4) severity activity high format "e {} {}"
  event ev11(a0: M.E2) severity diagnostic format "e {}"
  param prm4: U32 default 1
  state machine instance smi4: SM10
  product record rec2: M.A7
  param prm7: U32 default 1
  product record rec5: U16
  event ev7(a0: M.A1) severity warning low format "e {}"
  event ev15() severity warning low format "e"
  param prm8: F32 default 1
  event ev10() severity activity high format "e"
  event ev9() severity activity high format "e"
  event ev3(a0: M.A7, a1: M.S4) severity warning low format "e {} {}"
  param prm10: U8 default 1
  state machine instance smi1: SM10
  product record rec8: M.E2 array
  output port po2: [6] M.N.P9
  event ev2(a0: M.A1, a1: I32) severity activity high format "e {} {}"
  telemetry ch2: F64
  sync command cmd11()
  sync command cmd2()
  param prm11: U16 default 1
  param prm3: F32 default 1
  state machine instance smi3: SM10
  product container cont2
  async command NOP
  state machine instance smi5: SM10
  product container cont4
  product container cont1
  param prm9: F32 default 1
  telemetry ch1: M.S4
  event ev12() severity warning low format "e"
  product record rec1: M.A7 array
  sync command cmd7()
  product container cont0
  product record rec3: M.S3
  state machine instance smi6: SM10
  sync command cmd1()
  param prm6: I64 default 1
  event ev6(a0: I64) severity warning low format "e {}"
  output port po4: [2] M.N.P9
  guarded input port pi1: [2] M.N.P9
  telemetry ch4: I64 update on change
  telemetry ch3: M.E2
  product record rec0: M.S4
  event ev4() severity warning low format "e"
  guarded command cmd3()
  product record rec6: U64 array
  sync command cmd9(a0: M.A1, a1: M.S4)
  param prm5: I8 default 1
  product container cont3
  state machine instance smi2: SM10
  guarded command cmd8(a0: U64, a1: I64)
  product record rec4: I64
  param prm1: I32 default 1
  telemetry ch0: U16
  guarded command cmd6()
  state machine instance smi7: SM10
  sync command cmd0(a0: I8)
  state machine instance smi8: SM10
  param prm0: I64 default 1
  output port po3: [6] M.N.P9
  event ev8() severity diagnostic format "e"
}
}
module M {
array A7 = [4] M.E6
}
topology Top26 {
  instance M.i17
  instance M.i18
  instance K.i19
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
}
module M {
instance i18: M.C13 base id 0x20000 queue size 10 stack size 1024 priority 5
}
dictionary constant BBc8 = 81
