module M {
array A11 = [M.c6] K.E7
}
module M {
port P13(a0: K.A4, a1: I16, a2: K.A4)
}
module M {
module N {
port P15()
}
}
module K {
state machine BBSM20 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  initial do { a0, a1 } enter S0
  state S0 { on s6 enter S1
    on s4 if g0 do { a1, a1 } enter S7
    on s5 do { a1 } enter S5
    on s0 enter S8 }
  state S1 { on s0 enter S2 }
  state S2 { on s5 do { a1, a1 } enter S3
    on s3 do { a0 }
    initial enter Sub2
    state Sub2 }
  state S3 { on s2 enter S4
    initial enter Sub3
    state Sub3 }
  state S4 { on s6 enter S5
    on s3 enter S5
    on s4 enter S3
    on s0 if g0 do { a0, a1 } enter S0 }
  state S5 { on s2 do { a0 } enter S6
    on s5 enter S5
    on s1 enter S1
    on s4 do { a0 }
    on s0 do { a1 }
    on s6 enter S5 }
  state S6 { on s0 enter S7 }
  state S7 { on s4 do { a1 } enter S8
    on s6 enter S4
    on s0 enter S2
    on s2 do { a1, a1 } enter S2 }
  state S8 { on s5 do { a1 }
    on s1 if g1 enter S6
    on s6 do { a0 }
    on s0 do { a0 }
    on s2 do { a0, a1 } enter S5
    on s4 do { a1, a1 } enter S3 }
}
}
module M {
module N {
state machine SM21 {
  action a0
  action a1
  action a2
  guard g0
  guard g1
  signal s0
  initial do { a1 } enter C0
  choice C0 { if g0 enter C1 else do { a1 } enter C4 }
  choice C1 { if g1 enter C2 else do { a2, a0 } enter S4 }
  choice C2 { if g0 do { a2 } enter C3 else enter S1 }
  choice C3 { if g1 do { a0, a2 } enter C4 else do { a1 } enter C5 }
  choice C4 { if g1 enter C5 else enter C5 }
  choice C5 { if g1 do { a0, a1 } enter S0 else enter S4 }
  state S0 { on s0 enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter S4
    initial enter Sub3
    state Sub3 }
  state S4 { on s0 enter S5 }
  state S5 { on s0 enter S6 }
  state S6 { on s0 enter S7 }
  state S7 { on s0 enter S8 }
  state S8 { on s0 enter C0 }
}
}
}
module M {
passive component C33 {
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  param set port prmSetOut
  product send port productSendOut
  event port eventOut
  telemetry port tlmOut
  product get port productGetOut
  text event port textEventOut
  product request port productRequestOut
  command reg port cmdRegOut
  time get port timeGetOut
  param get port prmGetOut
  command recv port cmdIn
  output port po0: [3] M.P16
  sync input port pi1: [3] M.P13
  output port po2: [3] M.N.P15
  output port po3: M.N.P15
  sync input port pi4: [1] M.P14
  output port po5: [1] M.P14
  sync input port pi6: [6] M.P17
  output port po7: [2] M.P13
  sync input port pi8: [3] M.P17
  telemetry ch0: M.T12 id 0x0 update on change
  telemetry ch1: F32
  telemetry ch2: BBS2 update on change
  telemetry ch3: U8 id 0x9
  telemetry ch4: F32 update on change
  event ev0() severity warning low id 0x0 format "e"
  event ev1(a0: M.A5, a1: BBS2) severity activity high id 0x3 format "e {} {}"
  event ev2(a0: I32) severity diagnostic id 0x6 format "e {}"
  event ev3() severity diagnostic format "e"
  event ev4(a0: I8, a1: K.E7) severity warning low id 0xC format "e {} {}"
  event ev5(a0: U8) severity diagnostic format "e {}"
  event ev6(a0: M.A11) severity diagnostic id 0x12 format "e {}"
  event ev7() severity diagnostic format "e"
  event ev8(a0: M.T12, a1: F32) severity activity high id 0x18 format "e {} {}"
  guarded command cmd0() opcode 0x1
  guarded command cmd1(a0: I16, a1: BBS2)
  sync command cmd2(a0: K.E7, a1: bool) opcode 0x7
  sync command cmd3(a0: M.N.A10, a1: M.S1) opcode 0xA
  sync command cmd4()
  guarded command cmd5(a0: M.S1, a1: M.S1)
  guarded command cmd6() opcode 0x13
  sync command cmd7(a0: M.S8, a1: M.T12) opcode 0x16
  guarded command cmd8(a0: M.A11) opcode 0x19
  guarded command cmd9() opcode 0x1C
  sync command cmd10(a0: M.A11, a1: U16) opcode 0x1F
  guarded command cmd11()
  guarded command cmd12(a0: U64, a1: U8)
  sync command cmd13(a0: F32, a1: M.S9)
  guarded command cmd14(a0: K.A4, a1: M.S9) opcode 0x2B
  sync command cmd15()
  sync command cmd16(a0: string, a1: M.S1) opcode 0x31
  product record rec0: U8 id 0x0
  product record rec1: M.A11 array id 0x3
  product record rec2: U16
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  product container cont6
  product container cont7
  product container cont8 id 0x18
}
}
module M {
instance i35: M.AaC32 base id 0x20000
}
instance i38: M.C30 base id 0x50000 queue size 10 stack size 1024 priority 5
module K {
instance i42: M.AaC32 base id 0x90000
}
module M {
topology Top43 {
  instance i38
  instance M.N.i40
  instance M.i34
  instance M.i36
  instance M.i41
  instance i37
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc { M.N.i40, M.i34, i38, M.i36, M.i41, i37 }
  connections G0 {
    M.i34.po0[0] -> M.i41.x3i8
    i38.po2[0] -> M.i41.x3i8
    M.i36.po2[0] -> M.i34.pi1
    M.i36.po0 -> i37.pi1[1]
    M.i34.po2 -> i37.pi1
    i37.po2[0] -> M.i41.x3i4[0]
    i37.po0 -> M.i34.pi1[2]
  }
}
}
module M {
module N {
topology Top47 {
  instance M.i41
  instance M.i36
  instance M.i35
  instance K.i42
  instance M.N.i40
  instance M.i34
  instance i37
  instance i38
  instance M.i39
  connections G0 {
    i37.po0[0] -> M.i39.x3i8[1]
    M.i39.x3o2 -> i38.pi1
    i38.po2 -> M.i35.x3i8
    M.i41.x2o8 -> M.i39.x3i0[0]
    M.i35.po7[0] -> M.i41.x3i8
    M.i41.x3o1 -> M.i36.pi5
    M.i34.po0[0] -> M.i35.x3i4
    M.i41.po0 -> i37.pi4[0]
    M.N.i40.po5[0] -> M.i39.x2i1[0]
  }
}
}
}
