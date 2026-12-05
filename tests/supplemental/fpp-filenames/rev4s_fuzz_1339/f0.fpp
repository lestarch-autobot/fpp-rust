module M {
dictionary array A2 = [7] string
}
module K {
instance i24: M.C15 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module M {
constant c11 = [0, 1, 2]
}
module M {
struct S5 { f2: U8, f3: K.S4, f1: I32, f0: K.S4 }
}
module K {
instance i22: M.C17 base id 0x30000
}
module M {
constant c1 = 27
}
module M {
passive component C19 {
  event port eventOut
  command recv port cmdIn
  command resp port cmdResponseOut
  product get port productGetOut
  product send port productSendOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  param get port prmGetOut
  time get port timeGetOut
  command reg port cmdRegOut
  product request port productRequestOut
  param set port prmSetOut
  text event port textEventOut
  sync input port pi0: [2] K.P12
  output port po1: [3] K.P12
  sync input port pi2: K.P12
  output port po3: K.P12
  sync input port pi4: [6] K.P12
  output port po5: K.P12
  guarded input port pi6: K.P12
  output port po7: [3] K.P12
  guarded input port pi8: [2] K.P12
  sync input port pi9: [2] K.P12
  guarded input port pi10: [2] K.P12
  guarded input port pi11: [6] K.P12
  output port po12: [1] K.P12
  output port po13: K.P12
  output port po14: [3] K.P12
  output port po15: [2] K.P12
  output port po16: [2] K.P12
  output port po17: [2] K.P12
  sync input port pi18: [1] K.P12
  guarded input port pi19: [3] K.P12
  guarded input port pi20: [2] K.P12
  output port po21: [1] K.P12
  guarded input port pi22: K.P12
  output port po23: K.P12
  output port po24: [2] K.P12
  guarded input port pi25: [2] K.P12
  output port po26: [3] K.P12
  output port po27: [3] K.P12
  guarded input port pi28: [3] K.P12
  output port po29: [3] K.P12
  output port po30: [3] K.P12
  output port po31: K.P12
  output port po32: K.P12
  telemetry ch0: K.S8
  telemetry ch1: F64
  telemetry ch2: U64 update on change
  telemetry ch3: U64 update on change
  telemetry ch4: U8 id 0xC
  event ev0() severity activity high format "e"
  event ev1(a0: T9) severity activity high format "e {}"
  event ev2(a0: I64) severity warning low format "e {}"
  sync command cmd0(a0: U32, a1: M.S10)
  guarded command cmd1()
  sync command cmd2()
  guarded command cmd3(a0: M.A2, a1: I64)
  sync command cmd4(a0: I8)
  guarded command cmd5()
  guarded command cmd6()
  guarded command cmd7(a0: U32, a1: I32)
  guarded command cmd8()
  param prm0: F32 default 1
  param prm1: I8 default 1 id 0x3
  param prm2: I32 default 1 id 0x6
  param prm3: U8 default 1 id 0x9
  param prm4: U32 default 1
  param prm5: U64 default 1
  product record rec0: M.S10 array id 0x0
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  product container cont6
  product container cont7
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18
  product container cont19
  product container cont20
  product container cont21 id 0x3F
  product container cont22
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28
  product container cont29 id 0x57
  product container cont30
  product container cont31
  product container cont32
}
}
module M {
dictionary struct S10 { f2: F64, f0: M.N.A3, f1: I8, f5: K.S4, f6: F32, f4: [3] string size 30, f3: U16 }
}
module M {
module N {
dictionary struct S7 { f1: M.A2, f0: U16, f2: I32 }
}
}
deployment topology Top27 {
  instance K.i24
  instance K.i22
  instance M.i21
  import M.N.Top26
  instance M.N.i20
  instance M.N.i23
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    M.i21.po6 -> M.N.i20.pi6
    M.N.i23.po1[0] -> M.N.i20.pi20
    K.i22.po2[0] -> M.N.i20.pi18
    M.N.i23.po3[0] -> M.i21.pi0
    M.N.i23.po1[1] -> M.N.i20.pi4
    M.i21.po7 -> M.N.i20.pi8[1]
  }
  connections G1 {
    M.N.i23.po5 -> M.N.i20.pi20[1]
    M.N.i20.po13 -> M.N.i20.pi8
    K.i24.po1[0] -> K.i22.pi4[1]
    M.i21.po8 -> M.N.i20.pi22
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      K.i22.ch7
      M.N.i20.ch4
      K.i24.ch3
    }
    packet Pk1 group 3 {
      K.i22.ch1
      M.N.i20.ch2
      M.i21.ch1
    }
    packet Pk2 id 4 group 3 {
      K.i22.ch0
      K.i22.ch2
      K.i22.ch8
    }
    packet Pk3 id 6 group 2 {
      K.i22.ch5
      K.i22.ch6
      M.N.i20.ch1
    }
  } omit {
    M.i21.ch2
    M.N.i20.ch0
    M.i21.ch3
    K.i24.ch1
    K.i22.ch3
    K.i24.ch0
    K.i24.ch4
    M.i21.ch0
    M.i21.ch4
    M.N.i20.ch3
    K.i22.ch4
    K.i24.ch2
  }
}
module M {
module N {
topology Top26 {
  instance M.N.i20
  instance M.N.i23
  instance K.i22
  instance K.i24
  instance M.i21
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  text event connections instance Fx.txtLog { M.N.i20, K.i24, K.i22, M.N.i23, M.i21 }
  time connections instance Fx.timeSrc
  param connections instance Fx.prmDb { M.N.i20, M.i21, M.N.i23, K.i24, K.i22 }
  connections G0 {
    unmatched M.i21.po7[0] -> M.N.i20.pi25[0]
    unmatched K.i22.po0[0] -> M.N.i20.pi22
    unmatched M.N.i23.po3[0] -> K.i24.pi2
    unmatched M.i21.po3 -> K.i24.pi3[0]
    unmatched K.i22.po2 -> M.N.i20.pi8
    unmatched M.N.i23.po4 -> M.N.i20.pi8[0]
    unmatched M.i21.po5 -> M.N.i20.pi8[1]
    M.N.i23.po4 -> K.i24.pi5
    unmatched M.N.i23.po3[1] -> M.N.i23.pi0
  }
  connections G1 {
    M.N.i23.po6 -> M.N.i20.pi25[1]
    unmatched K.i22.po0 -> K.i22.pi3[1]
    unmatched K.i24.po1 -> K.i24.pi5
    unmatched M.i21.po6[0] -> M.N.i20.pi11
    unmatched K.i22.po1 -> M.N.i20.pi8[1]
    K.i22.po0[2] -> M.N.i20.pi2[0]
    unmatched M.i21.po2 -> K.i24.pi0
    M.N.i23.po4[2] -> K.i24.pi2[0]
    M.i21.po2[1] -> K.i22.pi4
    unmatched K.i22.po0[3] -> M.N.i20.pi28[0]
    M.N.i20.po26 -> M.N.i20.pi8[1]
    unmatched M.i21.po3[1] -> M.N.i20.pi0[0]
    unmatched M.N.i23.po5 -> M.N.i20.pi25[1]
    unmatched M.i21.po3 -> K.i22.pi4[1]
    K.i22.po0 -> K.i24.pi5
    K.i22.po0[5] -> M.N.i20.pi19
    unmatched K.i24.po4 -> M.N.i23.pi0
    K.i24.po4[1] -> K.i24.pi3
    M.N.i20.po32 -> M.N.i20.pi22[0]
    unmatched M.N.i23.po1 -> M.N.i20.pi25
    M.N.i23.po5[1] -> M.N.i20.pi18
    M.N.i23.po5 -> M.N.i20.pi28
    M.N.i20.po26[1] -> M.N.i20.pi10
    unmatched M.N.i20.po13[0] -> M.i21.pi4
    unmatched K.i24.po1 -> M.N.i20.pi6
  }
  connections G2 {
    unmatched M.N.i20.po29 -> M.N.i20.pi0
    unmatched M.N.i23.po2 -> K.i24.pi3[0]
    M.N.i20.po15 -> M.i21.pi1
    unmatched M.N.i23.po1 -> M.N.i20.pi10
  }
  connections G3 {
    K.i24.po1[2] -> M.N.i20.pi0
    unmatched M.N.i23.po1 -> M.N.i20.pi10[0]
  }
  connections G4 {
    unmatched M.N.i20.po7 -> K.i24.pi5[2]
    unmatched K.i24.po1 -> M.N.i20.pi28
    K.i24.po1 -> M.N.i20.pi25
    M.i21.po8[0] -> M.N.i20.pi10
  }
  connections G5 {
    M.i21.po8[1] -> M.N.i20.pi10
    M.N.i20.po16[0] -> M.N.i20.pi22
  }
}
}
}
module K {
dictionary struct S8 { f4: I32, f0: U16, f1: U16, f6: I16, f2: [3] F32, f3: U16, f5: U64 }
}
module M {
module N {
active component C18 {
  product send port productSendOut
  command resp port cmdResponseOut
  time get port timeGetOut
  param get port prmGetOut
  command recv port cmdIn
  command reg port cmdRegOut
  param set port prmSetOut
  sync product recv port productRecvIn
  text event port textEventOut
  telemetry port tlmOut
  event port eventOut
  product request port productRequestOut
  product get port productGetOut
  async command cmd3()
  event ev8(a0: U64) severity activity high format "e {}"
  product record rec3: M.S10
  product container cont2
  state machine instance smi0: M.N.SM13
  event ev21(a0: U8) severity diagnostic format "e {}"
  product container cont5
  event ev20(a0: I32, a1: bool) severity activity high format "e {} {}"
  product record rec2: U32
  event ev11() severity warning low format "e"
  event ev33() severity diagnostic format "e"
  event ev7() severity warning low format "e"
  param prm1: U16 default 1
  state machine instance smi7: M.N.SM13
  output port po7: [3] K.P12
  event ev13() severity diagnostic format "e"
  internal port ip0(a0: K.S4, a1: I8)
  event ev31(a0: I32, a1: I8) severity activity high format "e {} {}"
  event ev10() severity activity high format "e"
  guarded input port pi1: [2] K.P12
  product record rec1: I64 array
  event ev12(a0: K.S4) severity activity high format "e {}"
  state machine instance smi6: M.N.SM13
  event ev24(a0: I64) severity warning low format "e {}"
  product container cont6
  event ev27() severity activity high format "e"
  event ev18() severity warning low format "e"
  event ev17() severity diagnostic format "e"
  event ev26(a0: I8) severity diagnostic format "e {}"
  product record rec0: M.N.S7
  param prm5: U8 default 1
  output port po2: [2] K.P12
  guarded command cmd2(a0: U32, a1: F64)
  product container cont4
  async command cmd4(a0: M.N.S7)
  product container cont3
  guarded command cmd1(a0: M.A2)
  telemetry ch3: U32 update on change
  sync command cmd6(a0: I16, a1: M.S5)
  event ev25(a0: bool) severity warning low format "e {}"
  state machine instance smi2: M.N.SM13
  state machine instance smi4: M.N.SM13
  state machine instance smi8: M.N.SM13
  event ev28() severity warning low format "e"
  event ev29(a0: K.S8) severity diagnostic format "e {}"
  output port po6: K.P12
  param prm4: U32 default 1
  event ev3(a0: bool) severity warning low format "e {}"
  event ev4(a0: bool) severity warning low format "e {}"
  state machine instance smi5: M.N.SM13
  output port po3: [3] K.P12
  guarded input port pi0: K.P12
  param prm6: F64 default 1
  event ev5() severity warning low format "e"
  event ev32(a0: M.S10) severity diagnostic format "e {}"
  internal port ip1()
  state machine instance smi3: M.N.SM13
  telemetry ch0: U8
  param prm0: U64 default 1
  event ev2(a0: I8, a1: K.S4) severity diagnostic format "e {} {}"
  param prm2: U32 default 1
  output port po8: [3] K.P12
  guarded command cmd5(a0: U32, a1: U8)
  event ev6() severity warning low format "e"
  event ev0(a0: I16, a1: M.N.S7) severity warning low format "e {} {}"
  state machine instance smi1: M.N.SM13
  telemetry ch1: bool update on change
  telemetry ch2: I8 update on change
  sync input port pi4: [3] K.P12
  event ev22(a0: I32) severity warning low format "e {}"
  event ev9() severity diagnostic format "e"
  event ev30(a0: M.N.A3) severity activity high format "e {}"
  output port po5: K.P12
  event ev23(a0: F32) severity diagnostic format "e {}"
  event ev19(a0: T9) severity activity high format "e {}"
  sync command cmd0(a0: M.S5, a1: M.N.A3)
  internal port ip4(a0: M.N.A3, a1: K.S4)
  product container cont0
  event ev15() severity diagnostic format "e"
  async command NOP
  event ev14(a0: U8, a1: bool) severity activity high format "e {} {}"
  telemetry ch4: F64
  event ev1() severity activity high format "e"
  param prm3: U8 default 1
  event ev16(a0: I8, a1: I64) severity diagnostic format "e {} {}"
  internal port ip2(a0: U16, a1: K.S4)
  product container cont1
  internal port ip3()
}
}
}
module M {
instance i21: M.N.C18 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module K {
port P12(a0: M.S5)
}
module K {
queued component C16 {
  param set port prmSetOut
  product send port productSendOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  command recv port cmdIn
  product get port productGetOut
  event port eventOut
  command reg port cmdRegOut
  time get port timeGetOut
  text event port textEventOut
  param get port prmGetOut
  command resp port cmdResponseOut
  product request port productRequestOut
  output port po0: K.P12
  output port po1: [6] K.P12
  output port po2: [6] K.P12
  sync input port pi3: [6] K.P12
  guarded input port pi4: [2] K.P12
  output port po5: [6] K.P12
  output port po6: K.P12
  output port po7: [2] K.P12
  output port po8: [1] K.P12
  async command NOP
  telemetry ch0: U8
  telemetry ch1: I64 update on change
  telemetry ch2: string id 0x6
  telemetry ch3: I32 id 0x9
  telemetry ch4: I64 id 0xC
  telemetry ch5: M.A2 id 0xF update on change
  telemetry ch6: U32 id 0x12 update on change
  event ev0(a0: U32) severity activity high id 0x0 format "e {}"
  event ev1(a0: K.S8) severity warning low format "e {}"
  event ev2(a0: string, a1: M.A2) severity activity high format "e {} {}"
  event ev3(a0: T9, a1: I64) severity activity high format "e {} {}"
  event ev4(a0: F64) severity diagnostic id 0xC format "e {}"
  event ev5(a0: I32, a1: U64) severity diagnostic id 0xF format "e {} {}"
  event ev6() severity warning low format "e"
  sync command cmd0()
  guarded command cmd1()
  async command cmd2(a0: string size 37)
  async command cmd3(a0: M.S10, a1: T9)
  async command cmd4()
  sync command cmd5()
  sync command cmd6()
  guarded command cmd7(a0: I8, a1: U16)
  guarded command cmd8(a0: M.N.S7, a1: K.S8)
  async command cmd9()
  sync command cmd10(a0: K.S8, a1: K.S8)
  guarded command cmd11()
  sync command cmd12()
  sync command cmd13(a0: M.S10, a1: K.S4)
  guarded command cmd14(a0: F64, a1: K.S8)
  async command cmd15()
  sync command cmd16()
  param prm0: I8 default 1
  param prm1: I8 default 1
  param prm2: U32 default 1
  param prm3: I32 default 1 id 0x9
  param prm4: U32 default 1 id 0xC
  param prm5: F64 default 1 id 0xF
  param prm6: U64 default 1 id 0x12
  product record rec0: M.N.S7 id 0x0
  product record rec1: I32 array id 0x3
  product record rec2: K.S4 id 0x6
  product record rec3: M.S5 array id 0x9
  product record rec4: F64
  product record rec5: U64
  product record rec6: M.S5 array id 0x12
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6
  state machine instance smi0: M.N.SM13
  state machine instance smi1: M.N.SM13
  state machine instance smi2: M.N.SM13
  state machine instance smi3: M.N.SM13
  state machine instance smi4: M.N.SM13
}
}
module M {
module N {
instance i20: M.C19 base id 0x10000
}
}
module M {
module N {
array A3 = [7] M.A2
}
}
module M {
module N {
state machine SM13 {
  action a0
  guard g0
  guard g1
  signal s0
  signal s1
  initial enter C0
  choice C0 { if g1 do { a0 } enter C1 else do { a0 } enter S2 }
  choice C1 { if g0 enter S0 else enter S4 }
  state S0 { on s1 enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 enter S5 }
  state S5 { on s0 enter S6 }
  state S6 { on s0 enter C0 }
}
}
}
module M {
passive component C14 {
  time get port timeGetOut
  command reg port cmdRegOut
  product request port productRequestOut
  command recv port cmdIn
  event port eventOut
  product send port productSendOut
  text event port textEventOut
  sync product recv port productRecvIn
  product get port productGetOut
  param get port prmGetOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  param set port prmSetOut
  sync input port pi0: [2] K.P12
  output port po1: [3] K.P12
  output port po2: K.P12
  output port po3: [2] K.P12
  output port po4: [3] K.P12
  output port po5: [6] K.P12
  output port po6: [2] K.P12
  event ev0(a0: M.S10, a1: M.S10) severity diagnostic id 0x0 format "e {} {}"
  event ev1(a0: bool, a1: I8) severity activity high id 0x3 format "e {} {}"
  event ev2(a0: T9) severity activity high id 0x6 format "e {}"
  event ev3(a0: T9) severity warning low format "e {}"
  event ev4(a0: M.S5, a1: M.S10) severity warning low id 0xC format "e {} {}"
  event ev5(a0: U16, a1: M.A2) severity activity high id 0xF format "e {} {}"
  guarded command cmd0(a0: M.N.A3, a1: I32)
  sync command cmd1()
  sync command cmd2(a0: M.S10, a1: I64)
  param prm0: I32 default 1 id 0x0
  param prm1: U16 default 1
  param prm2: F32 default 1 id 0x6
  param prm3: U8 default 1
  param prm4: F32 default 1 id 0xC
  param prm5: I64 default 1
  param prm6: U32 default 1 id 0x12
  product record rec0: M.N.S7
  product record rec1: M.N.A3 id 0x3
  product record rec2: U32 array id 0x6
  product record rec3: K.S8 array id 0x9
  product record rec4: string size 7 id 0xC
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
  product container cont9
  product container cont10
  product container cont11 id 0x21
  product container cont12
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16
}
}
module M {
passive component C17 {
  command resp port cmdResponseOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  product request port productRequestOut
  param set port prmSetOut
  param get port prmGetOut
  text event port textEventOut
  command recv port cmdIn
  event port eventOut
  product send port productSendOut
  telemetry port tlmOut
  time get port timeGetOut
  product get port productGetOut
  output port po0: [6] K.P12
  output port po1: K.P12
  output port po2: K.P12
  sync input port pi3: [3] K.P12
  guarded input port pi4: [2] K.P12
  telemetry ch0: string size 14 update on change
  telemetry ch1: U64 id 0x3 update on change
  telemetry ch2: bool update on change
  telemetry ch3: M.S10 id 0x9 update on change
  telemetry ch4: I16
  telemetry ch5: I32 update on change
  telemetry ch6: I8 id 0x12 update on change
  telemetry ch7: U8 update on change
  telemetry ch8: U32 update on change
  event ev0(a0: M.N.S7, a1: K.S4) severity warning low format "e {} {}"
  event ev1(a0: T9) severity diagnostic format "e {}"
  event ev2(a0: M.A2) severity activity high id 0x6 format "e {}"
  event ev3(a0: string) severity activity high format "e {}"
  event ev4() severity warning low format "e"
  event ev5(a0: string, a1: M.N.A3) severity activity high id 0xF format "e {} {}"
  event ev6(a0: M.N.S7, a1: I32) severity diagnostic id 0x12 format "e {} {}"
  guarded command cmd0(a0: K.S8)
  sync command cmd1(a0: string size 33, a1: bool)
  sync command cmd2(a0: M.S10, a1: I64)
  guarded command cmd3(a0: M.A2)
  sync command cmd4(a0: I8)
  sync command cmd5(a0: U8)
  guarded command cmd6(a0: M.S10, a1: M.A2)
  param prm0: U64 default 1
  param prm1: F64 default 1
  product record rec0: T9 id 0x0
  product record rec1: I64 id 0x3
  product record rec2: K.S8
  product record rec3: F32
  product record rec4: I32 id 0xC
  product record rec5: U32 id 0xF
  product record rec6: M.S10
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6
}
}
module M {
constant c6 = 8
}
module K {
deployment topology Top25 {
  instance M.i21
  instance K.i24
  instance M.N.i20
  instance M.N.i23
  instance K.i22
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      K.i22.ch0
      M.N.i20.ch3
      M.N.i20.ch1
    }
    packet Pk1 id 2 group 3 {
      K.i22.ch6
      K.i22.ch2
      K.i22.ch4
    }
    packet Pk2 group 3 {
      K.i24.ch0
      K.i22.ch3
    }
    packet Pk3 id 6 group 2 {
      K.i22.ch5
      K.i24.ch2
    }
    packet Pk4 id 8 group 1 {
      M.i21.ch0
      M.N.i20.ch4
    }
  } omit {
    K.i24.ch1
    M.i21.ch3
    M.i21.ch4
    M.N.i20.ch2
    M.N.i20.ch0
    K.i24.ch3
    K.i22.ch1
    M.i21.ch1
    K.i24.ch4
    K.i22.ch8
    M.i21.ch2
    K.i22.ch7
    K.i22.ch0
  }
}
}
module K {
dictionary struct S4 { f5: U32, f4: M.A2, f2: I8, f0: F32, f3: I64, f6: U16, f1: I64 }
}
dictionary type T9 = I8
module M {
module N {
instance i23: M.C14 base id 0x40000
}
}
module M {
active component C15 {
  command recv port cmdIn
  sync product recv port productRecvIn
  time get port timeGetOut
  product get port productGetOut
  command reg port cmdRegOut
  product send port productSendOut
  command resp port cmdResponseOut
  param set port prmSetOut
  product request port productRequestOut
  param get port prmGetOut
  event port eventOut
  telemetry port tlmOut
  text event port textEventOut
  guarded command cmd4(a0: K.S8)
  event ev4(a0: K.S4) severity activity high format "e {}"
  output port po1: [6] K.P12
  async input port pi5: [3] K.P12
  event ev3() severity diagnostic format "e"
  product container cont2
  product record rec1: M.N.A3
  telemetry ch2: U16 update on change
  telemetry ch0: T9
  guarded command cmd1()
  product container cont0
  state machine instance smi3: M.N.SM13
  product container cont4
  state machine instance smi0: M.N.SM13
  product record rec5: M.N.S7 array
  guarded command cmd3(a0: U16)
  event ev2(a0: U8) severity activity high format "e {}"
  guarded command cmd2(a0: I16)
  product record rec0: F64 array
  param prm1: U8 default 1
  state machine instance smi2: M.N.SM13
  async input port pi2: K.P12
  telemetry ch3: F32
  event ev6() severity diagnostic format "e"
  guarded command cmd0(a0: K.S4)
  event ev1(a0: K.S4, a1: M.S10) severity diagnostic format "e {} {}"
  async input port pi0: [2] K.P12
  product container cont3
  product record rec3: M.N.A3
  product record rec4: T9
  state machine instance smi1: M.N.SM13
  param prm0: I64 default 1
  event ev0(a0: F64, a1: T9) severity diagnostic format "e {} {}"
  param prm3: F64 default 1
  param prm6: U16 default 1
  event ev7(a0: F64) severity activity high format "e {}"
  telemetry ch4: M.N.S7 update on change
  output port po4: [2] K.P12
  product record rec2: T9
  event ev8(a0: M.N.A3) severity diagnostic format "e {}"
  param prm5: I64 default 1
  state machine instance smi4: M.N.SM13
  product container cont1
  param prm2: I64 default 1
  guarded input port pi3: K.P12
  event ev5(a0: I64) severity activity high format "e {}"
  telemetry ch1: F64 update on change
  param prm4: I32 default 1
}
}
