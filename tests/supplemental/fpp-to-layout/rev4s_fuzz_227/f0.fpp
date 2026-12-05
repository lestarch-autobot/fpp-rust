module K {
dictionary struct S10 { f7: M.T2, f2: I32, f5: U32, f0: I16, f6: F32, f1: U16, f8: F32, f3: I32, f4: M.E1 }
}
module M {
dictionary constant c11 = 20
}
module M {
module N {
array A15 = [8] M.T2
}
}
module M {
constant c21 = { m1 = 2.5, m0 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 } }
}
module K {
dictionary struct S24 { f2: U16, f5: I32, f6: I64, f9: BBS17, f11: F64, f3: M.E1, f10: U64, f0: I16, f7: [3] I32, f8: [2] F32, f4: I32, f1: I16 }
}
module M {
port P25(a0: M.S4, a1: K.S10, a2: U32)
}
module K {
active component C31 {
  product send port productSendOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  command recv port cmdIn
  param get port prmGetOut
  text event port textEventOut
  time get port timeGetOut
  event port eventOut
  param set port prmSetOut
  product request port productRequestOut
  command reg port cmdRegOut
  product get port productGetOut
  sync product recv port productRecvIn
  guarded command cmd10(a0: U8, a1: I8)
  async command cmd9()
  guarded command cmd12(a0: string size 21, a1: U32)
  state machine instance smi1: M.SM29
  internal port ip6(a0: BBS17, a1: K.S24)
  event ev8(a0: K.S24) severity activity high format "e {}"
  output port po15: [2] M.P27
  event ev2(a0: BBS17, a1: M.T2) severity activity high format "e {} {}"
  output port po2: M.P26
  event ev3(a0: string) severity activity high format "e {}"
  event ev1() severity warning low format "e"
  sync input port pi0: M.P25
  async input port pi5: M.P25
  async command cmd11(a0: U32, a1: M.S12)
  telemetry ch5: K.S24 update on change
  param prm4: I8 default 1
  output port po11: [3] M.P28
  state machine instance smi6: M.SM29
  internal port ip7(a0: M.S9, a1: M.S9)
  output port po14: M.P25
  sync command cmd13(a0: K.S10)
  sync input port pi6: [2] M.P27
  telemetry ch3: M.N.E16 update on change
  guarded command cmd3(a0: I64, a1: M.S4)
  param prm2: I16 default 1
  sync command cmd15(a0: K.S24)
  output port po13: [2] M.P25
  event ev14(a0: A3) severity warning low format "e {}"
  state machine instance smi8: M.SM29
  param prm5: U16 default 1
  state machine instance smi3: M.SM29
  output port po3: [3] M.P26
  state machine instance smi2: M.SM29
  event ev10() severity diagnostic format "e"
  event ev7() severity activity high format "e"
  output port po4: [2] M.P27
  param prm7: I16 default 1
  guarded command cmd8(a0: M.S20)
  product container cont0
  internal port ip0(a0: F32)
  telemetry ch0: F32
  internal port ip1()
  state machine instance smi0: M.SM29
  event ev9() severity activity high format "e"
  event ev12(a0: F32) severity diagnostic format "e {}"
  product record rec4: A3
  guarded command cmd4(a0: M.T2)
  event ev11(a0: A3, a1: U16) severity activity high format "e {} {}"
  internal port ip3()
  internal port ip8(a0: I16, a1: M.N.A15)
  telemetry ch6: K.S10 update on change
  event ev5() severity diagnostic format "e"
  guarded command cmd14()
  event ev4() severity warning low format "e"
  sync command cmd1(a0: U8, a1: U64)
  param prm0: U64 default 1
  async input port pi12: [2] M.P26
  sync command cmd0(a0: BBS17)
  param prm6: I64 default 1
  event ev6() severity warning low format "e"
  product record rec3: I64 array
  telemetry ch4: I16 update on change
  telemetry ch1: BBS17 update on change
  state machine instance smi7: M.SM29
  event ev15(a0: M.E1) severity activity high format "e {}"
  output port po16: M.P27
  output port po9: [6] M.P28
  telemetry ch8: U8 update on change
  state machine instance smi5: M.SM29
  telemetry ch7: K.S19 update on change
  state machine instance smi4: M.N.SM30
  product record rec1: F32
  event ev13(a0: U16) severity diagnostic format "e {}"
  product record rec2: M.N.E16
  guarded command cmd7(a0: string size 26, a1: M.S4)
  async command cmd16(a0: U32)
  product record rec0: M.N.E14
  output port po7: [3] M.P26
  event ev16(a0: K.S10, a1: U8) severity warning low format "e {} {}"
  output port po10: [3] M.P25
  param prm1: F64 default 1
  internal port ip2(a0: F64, a1: I64)
  telemetry ch2: U16 update on change
  guarded command cmd2(a0: E6)
  param prm8: F64 default 1
  param prm3: I8 default 1
  output port po1: [6] M.P27
  internal port ip5(a0: M.S9)
  event ev0(a0: M.S20, a1: U64) severity warning low format "e {} {}"
  sync command cmd5()
  guarded input port pi8: [6] M.P25
  internal port ip4(a0: M.S12)
  guarded command cmd6()
}
}
module M {
module N {
active component AaC33 {
  product get port productGetOut
  event port eventOut
  sync product recv port productRecvIn
  command recv port cmdIn
  command resp port cmdResponseOut
  param set port prmSetOut
  time get port timeGetOut
  telemetry port tlmOut
  command reg port cmdRegOut
  text event port textEventOut
  param get port prmGetOut
  product request port productRequestOut
  product send port productSendOut
  async input port pi0: [6] M.P25
  async input port pi1: [2] M.P28
  output port po2: M.P25
  output port po3: [3] M.P27
  output port po4: M.P27
  sync input port pi5: [6] M.P25
  sync input port pi6: M.P28
  guarded input port pi7: M.P26
  sync input port pi8: [1] M.P25
  output port po9: [2] M.P28
  async input port pi10: M.P27
  output port po11: M.P25
  telemetry ch0: I32 update on change
  telemetry ch1: F64
  telemetry ch2: U16 update on change
  event ev0(a0: M.S12, a1: K.S19) severity warning low id 0x0 format "e {} {}"
  event ev1(a0: M.S12, a1: M.S9) severity warning low format "e {} {}"
  event ev2(a0: F64, a1: I64) severity warning low id 0x6 format "e {} {}"
  event ev3() severity warning low id 0x9 format "e"
  event ev4() severity diagnostic id 0xC format "e"
  event ev5(a0: E6) severity diagnostic format "e {}"
  sync command cmd0()
  sync command cmd1(a0: I16, a1: E6)
  async command cmd2(a0: F64)
  guarded command cmd3()
  guarded command cmd4(a0: U8, a1: U32)
  guarded command cmd5(a0: K.S19, a1: A3)
  async command cmd6(a0: F64, a1: M.S4)
  guarded command cmd7(a0: M.T2)
  async command cmd8(a0: U8)
  sync command cmd9()
  sync command cmd10(a0: A3, a1: string)
  sync command cmd11(a0: string)
  param prm0: F32 default 1 id 0x0
  param prm1: I8 default 1
  param prm2: I16 default 1 id 0x6
  param prm3: U16 default 1 id 0x9
  param prm4: F32 default 1 id 0xC
  param prm5: I32 default 1 id 0xF
  param prm6: I16 default 1
  param prm7: I64 default 1 id 0x15
  param prm8: F64 default 1
  param prm9: F64 default 1 id 0x1B
  param prm10: F32 default 1 id 0x1E
  param prm11: I64 default 1 id 0x21
  product record rec0: BBS17
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4
  product container cont5 id 0xF
  product container cont6
  product container cont7 id 0x15
  product container cont8
  product container cont9
  product container cont10 id 0x1E
  product container cont11
  internal port ip0()
  state machine instance smi0: M.SM29
  state machine instance smi1: M.SM29
}
}
}
module M {
module N {
passive component C34 {
  command recv port cmdIn
  param get port prmGetOut
  event port eventOut
  command resp port cmdResponseOut
  product request port productRequestOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  param set port prmSetOut
  time get port timeGetOut
  text event port textEventOut
  product send port productSendOut
  command reg port cmdRegOut
  product get port productGetOut
  output port po0: M.P27
  sync input port pi1: [2] M.P26
  sync input port pi2: [1] M.P28
  sync input port pi3: [2] M.P25
  guarded input port pi4: [2] M.P28
  guarded input port pi5: [3] M.P26
  sync input port pi6: [1] M.P25
  guarded input port pi7: [6] M.P27
  guarded input port pi8: [1] M.P28
  guarded input port pi9: [2] M.P27
  output port po10: [2] M.P25
  output port po11: [6] M.P28
  telemetry ch0: U64 id 0x0
  telemetry ch1: U32
  telemetry ch2: U32
  telemetry ch3: K.S24 id 0x9
  telemetry ch4: U8 id 0xC update on change
  telemetry ch5: string id 0xF
  telemetry ch6: U64
  telemetry ch7: I32 id 0x15 update on change
  telemetry ch8: U64 id 0x18 update on change
  telemetry ch9: U8 update on change
  telemetry ch10: I16 id 0x1E update on change
  telemetry ch11: BBS17 id 0x21 update on change
  telemetry ch12: K.S19
  telemetry ch13: I8 id 0x27
  telemetry ch14: I64 id 0x2A
  telemetry ch15: U32 update on change
  telemetry ch16: U64 update on change
  telemetry ch17: E6 id 0x33
  telemetry ch18: M.S4 id 0x36 update on change
  telemetry ch19: U8 id 0x39 update on change
  telemetry ch20: U64 update on change
  telemetry ch21: I16 id 0x3F
  telemetry ch22: U32 id 0x42 update on change
  telemetry ch23: BBS17 update on change
  telemetry ch24: I16
  telemetry ch25: U16 id 0x4B
  telemetry ch26: U64 update on change
  telemetry ch27: string id 0x51 update on change
  telemetry ch28: I64 id 0x54
  telemetry ch29: U32 id 0x57 update on change
  telemetry ch30: U32 update on change
  telemetry ch31: I32
  telemetry ch32: M.N.E14 update on change
  telemetry ch33: U64 id 0x63
  sync command cmd0(a0: U16, a1: M.S20) opcode 0x1
  guarded command cmd1() opcode 0x4
  guarded command cmd2(a0: M.N.A15) opcode 0x7
  sync command cmd3(a0: bool, a1: M.N.E16)
  sync command cmd4() opcode 0xD
  sync command cmd5()
  sync command cmd6(a0: M.S20, a1: I8) opcode 0x13
  sync command cmd7()
  guarded command cmd8()
  product record rec0: M.S20
  product record rec1: F64
  product record rec2: M.N.E14 id 0x6
  product record rec3: M.T2 id 0x9
  product record rec4: A3 array id 0xC
  product record rec5: M.E1
  product record rec6: bool id 0x12
  product record rec7: E6 id 0x15
  product record rec8: I16 id 0x18
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  product container cont9
  product container cont10 id 0x1E
  product container cont11
  product container cont12
  product container cont13
  product container cont14
  product container cont15
  product container cont16 id 0x30
  product container cont17
  product container cont18
  product container cont19 id 0x39
  product container cont20 id 0x3C
  product container cont21
  product container cont22 id 0x42
  product container cont23 id 0x45
  product container cont24
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28
  product container cont29 id 0x57
  product container cont30
  product container cont31
  product container cont32
  product container cont33 id 0x63
}
}
}
module M {
module N {
active component C36 {
  command recv port cmdIn
  sync product recv port productRecvIn
  command reg port cmdRegOut
  time get port timeGetOut
  event port eventOut
  telemetry port tlmOut
  param set port prmSetOut
  product get port productGetOut
  text event port textEventOut
  product send port productSendOut
  param get port prmGetOut
  command resp port cmdResponseOut
  product request port productRequestOut
  sync input port pi0: [6] M.P26
  async command NOP
  telemetry ch0: U64
  telemetry ch1: I32 id 0x3 update on change
  telemetry ch2: I16 update on change
  telemetry ch3: I32 update on change
  telemetry ch4: M.S20
  telemetry ch5: F32 update on change
  telemetry ch6: F64 update on change
  event ev0(a0: M.S9, a1: A3) severity diagnostic format "e {} {}"
  event ev1(a0: M.N.E16, a1: M.T2) severity warning low id 0x3 format "e {} {}"
  event ev2() severity diagnostic format "e"
  event ev3(a0: K.S24) severity activity high id 0x9 format "e {}"
  event ev4(a0: I8, a1: M.S4) severity warning low id 0xC format "e {} {}"
  async command cmd0()
  async command cmd1(a0: M.N.A15, a1: BBS17)
  sync command cmd2()
  async command cmd3(a0: I16)
  sync command cmd4(a0: M.S4)
  guarded command cmd5()
  async command cmd6(a0: M.S4, a1: U8)
  sync command cmd7(a0: U64, a1: M.S9)
  guarded command cmd8(a0: K.S24, a1: I8)
  sync command cmd9()
  async command cmd10()
  guarded command cmd11()
  sync command cmd12(a0: K.S10, a1: bool)
  async command cmd13(a0: F64)
  sync command cmd14(a0: string, a1: I32)
  async command cmd15(a0: U8)
  guarded command cmd16()
  sync command cmd17(a0: I8)
  sync command cmd18(a0: U16)
  async command cmd19()
  guarded command cmd20()
  guarded command cmd21()
  sync command cmd22(a0: M.E1, a1: bool)
  guarded command cmd23()
  sync command cmd24()
  guarded command cmd25()
  sync command cmd26(a0: I32, a1: M.S12)
  async command cmd27(a0: U16, a1: M.S9)
  sync command cmd28()
  async command cmd29()
  sync command cmd30()
  async command cmd31()
  guarded command cmd32(a0: F32, a1: bool)
  param prm0: F64 default 1
  param prm1: F32 default 1
  param prm2: F32 default 1
  param prm3: F32 default 1
  param prm4: U16 default 1 id 0xC
  param prm5: I8 default 1 id 0xF
  param prm6: U8 default 1 id 0x12
  param prm7: I16 default 1
  param prm8: I8 default 1 id 0x18
  param prm9: U16 default 1 id 0x1B
  param prm10: F64 default 1 id 0x1E
  param prm11: I32 default 1 id 0x21
  param prm12: I16 default 1
  param prm13: U16 default 1 id 0x27
  param prm14: U32 default 1 id 0x2A
  param prm15: I64 default 1 id 0x2D
  param prm16: I32 default 1
  product record rec0: M.E1 array
  product record rec1: K.S19 id 0x3
  product record rec2: U64 array
  product record rec3: M.S4 id 0x9
  product record rec4: M.N.A15
  product record rec5: U16 id 0xF
  product record rec6: K.S24
  product record rec7: U16
  product record rec8: M.T2 array
  product record rec9: K.S24
  product record rec10: U8
  product record rec11: U64 array id 0x21
  product container cont0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  product container cont6
  product container cont7
  product container cont8
  product container cont9
  product container cont10 id 0x1E
  product container cont11 id 0x21
  internal port ip0()
  internal port ip1(a0: M.N.E16, a1: bool)
  internal port ip2(a0: F64, a1: bool)
  internal port ip3()
  internal port ip4(a0: BBS17, a1: I8)
  internal port ip5(a0: bool)
  internal port ip6(a0: F32, a1: M.S20)
  internal port ip7(a0: K.S24)
  internal port ip8(a0: U64, a1: I64)
  state machine instance smi0: M.N.SM30
  state machine instance smi1: M.SM29
  state machine instance smi2: M.SM29
  state machine instance smi3: M.N.SM30
  state machine instance smi4: M.N.SM30
  state machine instance smi5: M.N.SM30
  state machine instance smi6: M.SM29
  state machine instance smi7: M.N.SM30
  state machine instance smi8: M.N.SM30
}
}
}
module M {
module N {
instance i37: M.N.C34 base id 0x10000
}
}
instance i38: AaC32 base id 0x20000 queue size 10 stack size 1024 priority 5
module M {
module N {
instance i43: M.N.C34 base id 0x70000
}
}
instance i44: K.C31 base id 0x80000 queue size 10 stack size 1024 priority 5
module M {
deployment topology Top47 {
  instance M.BBi45
  instance K.i39
  instance i44
  instance M.N.i37
  instance M.i41
  instance i38
  instance i42
  instance M.N.i40
  instance M.N.i43
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  event connections instance Fx.evLog
  command connections instance Fx.cmdDisp
  time connections instance Fx.timeSrc
  telemetry connections instance Fx.tlmDb
  telemetry packets PS0 {
    packet Pk0 group 0 {
      i38.ch13
      i38.ch14
      i38.ch12
      M.i41.ch21
      M.N.i37.ch11
      i38.ch22
      K.i39.ch19
      M.N.i37.ch7
      K.i39.ch7
      M.N.i37.ch19
      M.N.i43.ch24
      M.N.i37.ch6
      M.BBi45.ch6
      K.i39.ch3
      M.N.i43.ch16
      i42.ch10
      M.N.i37.ch3
      M.N.i43.ch28
      i42.ch6
    }
    packet Pk1 group 3 {
      M.i41.ch28
      M.i41.ch29
      i38.ch20
      M.BBi45.ch4
      M.N.i37.ch12
      K.i39.ch13
      i38.ch27
      M.N.i37.ch23
      i38.ch6
      i42.ch0
      M.N.i37.ch15
      K.i39.ch26
      M.N.i37.ch17
      M.N.i37.ch21
      M.i41.ch15
      K.i39.ch27
      K.i39.ch33
      M.N.i43.ch0
      i38.ch33
    }
    packet Pk2 group 2 {
      M.i41.ch1
      M.N.i37.ch29
      i38.ch5
      K.i39.ch21
      K.i39.ch30
      K.i39.ch24
      K.i39.ch6
      M.N.i37.ch10
      M.N.i37.ch20
      M.i41.ch4
      M.N.i37.ch24
      M.N.i37.ch5
      M.N.i43.ch12
      K.i39.ch9
      K.i39.ch32
      M.N.i37.ch26
      M.N.i37.ch28
      i38.ch25
    }
    packet Pk3 id 6 group 3 {
      M.N.i43.ch11
      i44.ch4
      M.N.i43.ch31
      M.i41.ch30
      i42.ch7
      M.i41.ch3
      i38.ch28
      M.i41.ch20
      M.N.i43.ch8
      M.N.i37.ch25
      M.N.i40.ch2
      K.i39.ch18
      M.N.i43.ch1
      K.i39.ch17
      K.i39.ch15
      M.i41.ch33
      i38.ch21
      M.N.i40.ch1
    }
    packet Pk4 id 8 group 3 {
      M.i41.ch14
      M.N.i43.ch7
      i38.ch11
      M.N.i40.ch5
      M.N.i37.ch9
      i38.ch9
      M.i41.ch10
      i38.ch24
      M.N.i43.ch32
      K.i39.ch20
      K.i39.ch5
      M.BBi45.ch1
      i38.ch17
      i44.ch8
      M.N.i43.ch21
      M.i41.ch6
      M.BBi45.ch2
      i42.ch2
    }
    packet Pk5 group 0 {
      M.N.i40.ch6
      i38.ch8
      K.i39.ch14
      M.N.i43.ch4
      i38.ch30
      K.i39.ch8
      i42.ch8
      M.N.i43.ch20
      i38.ch7
      M.i41.ch5
      i38.ch29
      M.i41.ch26
      K.i39.ch23
      i44.ch1
      i38.ch10
      M.N.i43.ch13
      M.i41.ch9
      M.N.i43.ch33
    }
    packet Pk6 id 12 group 0 {
      i38.ch1
      M.N.i43.ch5
      M.i41.ch19
      i42.ch14
      M.N.i43.ch25
      M.N.i43.ch17
      M.i41.ch24
      M.BBi45.ch5
      M.N.i43.ch22
      M.N.i43.ch23
      M.i41.ch22
      K.i39.ch12
      K.i39.ch22
      i38.ch2
      i38.ch18
      M.N.i37.ch8
      i42.ch15
      i44.ch7
    }
  } omit {
    i38.ch4
    M.i41.ch27
    M.N.i40.ch0
    K.i39.ch4
    M.N.i43.ch30
    M.i41.ch12
    M.N.i37.ch18
    M.N.i37.ch30
    M.N.i43.ch6
    M.N.i37.ch33
    M.N.i37.ch22
    M.N.i37.ch32
    M.N.i40.ch4
    M.i41.ch17
    M.BBi45.ch3
    M.N.i43.ch18
    i42.ch5
    M.i41.ch2
    i44.ch6
    M.N.i37.ch27
    M.i41.ch7
    M.i41.ch0
    K.i39.ch28
    M.N.i37.ch4
    K.i39.ch31
    M.N.i43.ch19
    i44.ch3
    M.N.i37.ch1
    M.N.i37.ch16
    M.i41.ch13
    M.i41.ch32
    M.i41.ch25
    i42.ch16
    i44.ch2
    M.N.i43.ch3
    i38.ch31
    M.N.i43.ch27
    i38.ch3
    M.N.i37.ch31
    M.N.i37.ch0
    M.i41.ch18
    i38.ch16
    M.N.i43.ch2
    i38.ch23
    M.N.i40.ch7
    i42.ch3
    i44.ch0
    K.i39.ch10
    K.i39.ch11
    K.i39.ch0
    K.i39.ch2
    M.N.i40.ch3
    M.N.i37.ch14
    M.i41.ch11
    M.N.i37.ch2
    K.i39.ch1
    M.i41.ch31
    i38.ch19
    i38.ch0
    M.N.i40.ch8
    i42.ch12
    i38.ch15
    M.i41.ch8
    M.N.i37.ch13
    M.BBi45.ch0
    K.i39.ch29
    i42.ch9
    i38.ch32
    i42.ch1
    M.N.i43.ch10
    i42.ch4
    K.i39.ch16
    M.i41.ch16
    i42.ch13
    M.i41.ch23
    K.i39.ch25
    i38.ch26
    i44.ch5
    M.N.i43.ch26
    i42.ch11
    M.N.i43.ch14
    M.N.i43.ch9
    M.N.i43.ch15
    M.N.i43.ch29
  }
}
}
module K {
topology Top52 {
  instance i44
  instance M.N.i40
  instance M.BBi45
  instance K.i39
  instance M.i41
  instance M.N.i43
  instance M.N.i37
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb { M.BBi45, M.N.i40, M.N.i37, M.i41, i44, M.N.i43, K.i39 }
  command connections instance Fx.cmdDisp { K.i39, M.N.i40, M.i41, M.BBi45, M.N.i37, M.N.i43, i44 }
  event connections instance Fx.evLog { i44, M.N.i43, M.N.i37, M.i41, M.N.i40 }
  connections G0 {
    K.i39.po7 -> M.N.i37.pi5
    K.i39.po5[0] -> i44.pi6
    K.i39.po5 -> M.N.i43.pi9[1]
    K.i39.po4 -> M.N.i40.pi12
    M.N.i40.po16[0] -> M.N.i43.pi7[5]
    M.N.i43.po10 -> M.N.i37.pi3
    M.N.i37.po10 -> M.N.i40.pi5
    M.N.i37.po10 -> M.i41.pi3
  }
  connections G1 {
    M.i41.po0 -> M.N.i40.pi6
    M.N.i43.po10 -> M.i41.pi3[0]
    M.i41.po10 -> M.N.i40.pi8
  }
  connections G2 {
    K.i39.po5 -> M.N.i43.pi9
    M.N.i40.po2[0] -> i44.pi12[1]
    K.i39.po1 -> M.i41.pi5
    M.N.i37.po0 -> M.i41.pi7[5]
    i44.po13[0] -> i44.pi5
    i44.po4 -> i44.pi6
    M.N.i43.po11 -> M.N.i43.pi8
  }
  connections G3 {
    M.N.i43.po0[0] -> M.N.i43.pi7
    M.N.i37.po11 -> K.i39.pi0[0]
    i44.po3[0] -> M.N.i43.pi5
    i44.po2 -> K.i39.pi3
    M.N.i40.po14 -> M.N.i40.pi5
    M.N.i40.po11 -> M.N.i37.pi8[0]
  }
  connections G4 {
    M.N.i40.po9 -> K.i39.pi2
    M.i41.po11 -> M.N.i37.pi2
    K.i39.po1[1] -> M.N.i40.pi12
    i44.po3 -> M.N.i43.pi5
    i44.po1[0] -> M.N.i43.pi7[4]
    K.i39.po1[2] -> M.i41.pi1
    i44.po9 -> M.N.i37.pi4[1]
    M.N.i40.po13 -> M.N.i40.pi0[0]
    i44.po3[2] -> K.i39.pi3[2]
    M.N.i43.po11[1] -> M.N.i37.pi4
    i44.po11 -> M.i41.pi8
    i44.po9[1] -> M.N.i37.pi4
    i44.po9 -> M.i41.pi4
    K.i39.po4[1] -> K.i39.pi3
    M.N.i40.po13 -> i44.pi8
  }
  connections G5 {
    i44.po15 -> M.N.i43.pi9
    K.i39.po6[0] -> M.N.i40.pi6
    M.N.i43.po11[2] -> K.i39.pi0
    M.N.i40.po4 -> i44.pi6[1]
    M.N.i40.po1 -> M.N.i37.pi7
    M.i41.po11 -> M.i41.pi2
  }
}
}
module M {
topology Top53 {
  import K.Top52
  instance M.BBi45
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc
}
}
topology Top54 {
  instance M.N.i37
  import K.Top52
  instance K.i39
  instance M.N.i43
  instance i42
  instance M.BBi45
  instance M.i41
  import M.Top53
  instance i38
  instance M.N.i40
  instance i44
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { i44, M.N.i37, M.BBi45, M.N.i40, K.i39, i42, i38, M.N.i43, M.i41 }
}
