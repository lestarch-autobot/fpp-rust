module M {
dictionary struct AaS3 { f1: U8, f0: I16, f2: M.T1 }
}
module M {
module N {
struct S4 { f3: F32, f0: M.AaS3, f1: U64, f2: M.T1, f4: U32 }
}
}
module M {
dictionary type T6 = M.T1
}
module M {
port P9()
}
module M {
state machine SM13 {
  action a0
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  signal s7
  signal s8
  signal s9
  signal s10
  signal s11
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  initial enter S0
  state S0 { on s15 do { a0, a0 } enter S1
    on s1 enter S17 }
  state S1 { on s10 do { a0 } enter S2
    on s7 if g0 enter S20 }
  state S2 { on s5 enter S3
    on s1 do { a0 }
    on s8 enter S25
    on s14 if g0 do { a0 } enter S5
    on s10 enter S21 }
  state S3 { on s3 enter S4 }
  state S4 { on s16 enter S5 }
  state S5 { on s5 enter S6
    on s1 do { a0 } }
  state S6 { on s1 do { a0, a0 } enter S7
    on s14 do { a0 }
    on s10 enter S18
    on s2 enter S2 }
  state S7 { on s0 enter S8
    on s2 enter S8
    on s7 do { a0, a0 } enter S26
    on s8 enter S5
    on s11 enter S14
    on s13 do { a0 }
    initial enter Sub7
    state Sub7 }
  state S8 { on s10 do { a0, a0 } enter S9 }
  state S9 { on s0 enter S10
    on s10 do { a0 }
    on s16 enter S22
    on s12 enter S19
    on s2 if g0 enter S9 }
  state S10 { on s2 do { a0, a0 } enter S11 }
  state S11 { on s6 do { a0 } enter S12
    on s12 enter S31
    on s14 enter S32 }
  state S12 { on s3 enter S13
    on s0 do { a0 } enter S26 }
  state S13 { on s1 do { a0, a0 } enter S14
    on s9 enter S20
    on s0 do { a0, a0 } enter S17
    on s16 enter S22
    on s2 enter S26 }
  state S14 { on s11 enter S15
    initial enter Sub14
    state Sub14 }
  state S15 { on s10 do { a0, a0 } enter S16
    on s15 do { a0 }
    on s8 do { a0, a0 } enter S23
    on s2 do { a0 } enter S14 }
  state S16 { on s15 enter S17
    on s5 if g0 enter S1
    on s1 enter S6 }
  state S17 { on s16 do { a0 } enter S18
    on s8 if g0 do { a0 } enter S16
    on s5 enter S15
    on s0 enter S29 }
  state S18 { on s16 enter S19
    on s13 do { a0 }
    on s6 enter S14
    initial enter Sub18
    state Sub18 }
  state S19 { on s13 enter S20 }
  state S20 { on s12 enter S21
    on s0 if g0 enter S7 }
  state S21 { on s10 enter S22
    on s16 do { a0 }
    on s13 do { a0 }
    on s0 enter S7 }
  state S22 { on s4 do { a0 } enter S23
    on s12 enter S4
    on s15 if g0 enter S22 }
  state S23 { on s2 enter S24
    on s15 do { a0 }
    on s16 if g0 enter S17
    on s6 do { a0 } enter S22 }
  state S24 { on s6 do { a0 } enter S25
    on s7 enter S2 }
  state S25 { on s4 do { a0, a0 } enter S26
    on s0 do { a0 } enter S17
    on s11 enter S15 }
  state S26 { on s13 enter S27
    on s15 if g0 enter S12
    initial enter Sub26
    state Sub26 }
  state S27 { on s15 enter S28 }
  state S28 { on s13 enter S29 }
  state S29 { on s6 enter S30
    on s8 enter S8
    on s1 if g0 enter S4 }
  state S30 { on s14 enter S31
    on s3 enter S3
    on s8 enter S29 }
  state S31 { on s13 enter S32
    on s4 enter S32
    on s5 do { a0 }
    on s1 enter S20 }
  state S32 { on s0 enter S19
    initial enter Sub32
    state Sub32 }
}
}
module M {
module N {
state machine AaSM14 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 enter C1 else enter C3 }
  choice C1 { if g1 enter C2 else enter C5 }
  choice C2 { if g1 enter C3 else enter C4 }
  choice C3 { if g1 enter C4 else enter C4 }
  choice C4 { if g1 enter C5 else enter S1 }
  choice C5 { if g1 enter S0 else enter S2 }
  state S0 { on s3 enter S1
    initial enter Sub0
    state Sub0 }
  state S1 { on s4 enter S2
    on s1 if g1 enter S0 }
  state S2 { on s4 enter S3 }
  state S3 { on s2 enter S4 }
  state S4 { on s1 enter C0
    on s3 if g0 enter C4
    on s0 enter C1
    on s2 enter S4 }
}
}
}
module K {
interface If16 {
  sync input port x1i0: [3] M.P9
  output port x1o1: [6] M.P9
  guarded input port x1i2: [2] M.P8
  output port x1o3: M.P8
  output port x1o4: [3] M.P8
  sync input port x1i5: M.P9
  output port x1o6: [2] M.P8
  output port x1o7: [3] M.P8
  guarded input port x1i8: [6] M.P8
  guarded input port x1i9: [3] M.P8
  output port x1o10: [1] M.P8
  guarded input port x1i11: M.P9
  import M.If15
}
}
module M {
active component C17 {
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  product get port productGetOut
  telemetry port tlmOut
  text event port textEventOut
  command recv port cmdIn
  command reg port cmdRegOut
  param set port prmSetOut
  product request port productRequestOut
  event port eventOut
  time get port timeGetOut
  param get port prmGetOut
  product send port productSendOut
  output port po0: [2] M.P9
  output port po1: [3] M.P9
  guarded input port pi2: [2] M.P8
  sync input port pi3: [2] M.P8
  guarded input port pi4: M.P9
  async command NOP
  telemetry ch0: F64 id 0x0 update on change
  telemetry ch1: F64 id 0x3
  telemetry ch2: M.T6
  telemetry ch3: M.N.S4
  event ev0() severity warning low id 0x0 format "e"
  event ev1(a0: E7, a1: string size 37) severity diagnostic id 0x3 format "e {} {}"
  event ev2(a0: I64, a1: I16) severity warning low id 0x6 format "e {} {}"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4(a0: M.T6, a1: M.T6) severity warning low format "e {} {}"
  event ev5() severity activity high id 0xF format "e"
  event ev6() severity diagnostic format "e"
  event ev7(a0: M.AaS3) severity activity high id 0x15 format "e {}"
  event ev8() severity warning low format "e"
  event ev9(a0: string) severity activity high format "e {}"
  event ev10() severity activity high id 0x1E format "e"
  event ev11(a0: U8, a1: M.AaS3) severity warning low id 0x21 format "e {} {}"
  event ev12(a0: M.T6) severity activity high format "e {}"
  event ev13(a0: U8) severity diagnostic id 0x27 format "e {}"
  event ev14() severity activity high id 0x2A format "e"
  event ev15(a0: U32, a1: M.N.S4) severity warning low format "e {} {}"
  event ev16() severity activity high format "e"
  event ev17() severity activity high id 0x33 format "e"
  event ev18() severity diagnostic id 0x36 format "e"
  event ev19(a0: M.S5) severity diagnostic format "e {}"
  event ev20() severity warning low format "e"
  event ev21() severity warning low format "e"
  event ev22(a0: string, a1: F64) severity warning low format "e {} {}"
  event ev23(a0: F64) severity warning low format "e {}"
  event ev24(a0: M.T6) severity activity high format "e {}"
  event ev25() severity activity high id 0x4B format "e"
  event ev26(a0: M.T6, a1: I8) severity warning low id 0x4E format "e {} {}"
  event ev27() severity warning low id 0x51 format "e"
  event ev28(a0: U64, a1: M.T6) severity diagnostic format "e {} {}"
  event ev29(a0: bool) severity warning low id 0x57 format "e {}"
  event ev30(a0: M.AaS3, a1: U64) severity warning low id 0x5A format "e {} {}"
  event ev31(a0: M.N.S4, a1: M.T6) severity diagnostic id 0x5D format "e {} {}"
  event ev32() severity activity high format "e"
  sync command cmd0(a0: U8, a1: M.T6) opcode 0x1
  sync command cmd1(a0: M.S5, a1: M.N.S4)
  guarded command cmd2() opcode 0x7
  sync command cmd3(a0: U16, a1: M.AaS3)
  guarded command cmd4() opcode 0xD
  async command cmd5()
  guarded command cmd6()
  sync command cmd7()
  async command cmd8(a0: E7, a1: U32)
  param prm0: F64 default 1
  param prm1: F32 default 1
  param prm2: U8 default 1 id 0x6
  param prm3: F32 default 1
  param prm4: F64 default 1 id 0xC
  product record rec0: M.N.S4
  product record rec1: bool array id 0x3
  product record rec2: M.T1 array
  product record rec3: string array
  product record rec4: F32 array id 0xC
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  product container cont9 id 0x1B
  product container cont10
  product container cont11 id 0x21
  internal port ip0()
  internal port ip1(a0: M.S5, a1: U16)
  internal port ip2()
  internal port ip3(a0: M.AaS3, a1: I8)
  internal port ip4(a0: U64, a1: M.T1)
}
}
module M {
active component C18 {
  product send port productSendOut
  time get port timeGetOut
  sync product recv port productRecvIn
  text event port textEventOut
  command reg port cmdRegOut
  product request port productRequestOut
  command resp port cmdResponseOut
  param set port prmSetOut
  event port eventOut
  param get port prmGetOut
  product get port productGetOut
  command recv port cmdIn
  telemetry port tlmOut
  product record rec9: U16 array
  async command NOP
  product record rec0: M.N.S4
  event ev5(a0: M.S5) severity diagnostic format "e {}"
  product record rec7: I8
  product record rec1: M.S5
  product record rec13: M.AaS3
  product record rec8: I16
  event ev2(a0: E7, a1: I64) severity warning low format "e {} {}"
  product record rec11: E7 array
  product record rec4: I64 array
  param prm4: U64 default 1
  product container cont1
  product container cont4
  product record rec3: M.AaS3
  product record rec14: M.N.S4
  product record rec2: E7 array
  guarded input port pi2: M.P8
  output port po4: [1] M.P8
  param prm0: U8 default 1
  event ev1() severity warning low format "e"
  product record rec16: M.T1 array
  telemetry ch4: M.T6
  guarded command cmd2(a0: I64)
  event ev0(a0: I16) severity warning low format "e {}"
  product container cont2
  event ev3(a0: I64, a1: U64) severity diagnostic format "e {} {}"
  internal port ip0()
  param prm5: U32 default 1
  telemetry ch0: U8
  async command cmd1()
  product record rec15: bool
  sync command cmd0(a0: U64, a1: E7)
  param prm3: F32 default 1
  param prm2: F64 default 1
  telemetry ch3: I32 update on change
  sync input port pi3: [3] M.P8
  product container cont0
  telemetry ch1: I32
  product record rec6: M.S5
  telemetry ch2: U16 update on change
  sync input port pi0: [2] M.P9
  product record rec10: bool
  product record rec12: M.N.S4
  product record rec5: bool
  event ev4(a0: M.AaS3) severity diagnostic format "e {}"
  param prm1: U64 default 1
  output port po1: [6] M.P9
  product container cont3
}
}
module M {
module N {
active component C20 {
  product get port productGetOut
  command reg port cmdRegOut
  product send port productSendOut
  sync product recv port productRecvIn
  product request port productRequestOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  text event port textEventOut
  event port eventOut
  command recv port cmdIn
  param set port prmSetOut
  time get port timeGetOut
  param get port prmGetOut
  async command NOP
  telemetry ch0: I8 id 0x0 update on change
  telemetry ch1: I8 update on change
  telemetry ch2: M.AaS3 update on change
  event ev0(a0: M.T1, a1: E7) severity warning low id 0x0 format "e {} {}"
  event ev1(a0: E7, a1: U32) severity activity high id 0x3 format "e {} {}"
  event ev2(a0: M.T6, a1: M.T6) severity warning low format "e {} {}"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4(a0: E7, a1: U8) severity activity high format "e {} {}"
  async command cmd0()
  sync command cmd1(a0: M.T6, a1: M.S5)
  sync command cmd2(a0: M.T6)
  async command cmd3(a0: string size 15, a1: string)
  guarded command cmd4()
  guarded command cmd5()
  async command cmd6()
  guarded command cmd7()
  guarded command cmd8(a0: M.AaS3, a1: M.N.S4)
  param prm0: I16 default 1 id 0x0
  param prm1: U64 default 1
  param prm2: U16 default 1
  param prm3: I8 default 1 id 0x9
  param prm4: U16 default 1 id 0xC
  product record rec0: M.T6 id 0x0
  product record rec1: M.S5 id 0x3
  product record rec2: M.AaS3 array
  product record rec3: string size 31
  product record rec4: I16 array
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  internal port ip0(a0: U32, a1: M.T6)
  internal port ip1()
  internal port ip2(a0: M.S5, a1: bool)
  internal port ip3(a0: M.S5, a1: F32)
  internal port ip4(a0: F64, a1: U64)
  state machine instance smi0: M.N.SM12
  state machine instance smi1: M.N.SM12
  state machine instance smi2: M.N.AaSM14
  state machine instance smi3: M.N.SM11
  state machine instance smi4: M.N.SM12
  state machine instance smi5: M.SM10
}
}
}
module M {
passive component C21 {
  product request port productRequestOut
  text event port textEventOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  command reg port cmdRegOut
  event port eventOut
  time get port timeGetOut
  sync product recv port productRecvIn
  product get port productGetOut
  command recv port cmdIn
  product send port productSendOut
  command resp port cmdResponseOut
  output port po0: [3] M.P9
  output port po1: [3] M.P9
  sync input port pi2: M.P9
  guarded input port pi3: [3] M.P9
  sync input port pi4: [3] M.P9
  output port po5: [6] M.P8
  guarded input port pi6: [3] M.P9
  output port po7: [6] M.P8
  sync input port pi8: [3] M.P8
  sync input port pi9: [6] M.P9
  output port po10: [2] M.P9
  guarded input port pi11: [2] M.P8
  guarded input port pi12: M.P9
  output port po13: [3] M.P9
  sync input port pi14: [1] M.P8
  output port po15: [3] M.P8
  output port po16: M.P9
  telemetry ch0: F32 id 0x0
  telemetry ch1: I64 id 0x3
  telemetry ch2: M.S5
  telemetry ch3: M.S5 id 0x9 update on change
  telemetry ch4: E7 update on change
  event ev0() severity warning low id 0x0 format "e"
  event ev1(a0: E7) severity diagnostic format "e {}"
  event ev2() severity warning low id 0x6 format "e"
  event ev3(a0: I32) severity warning low format "e {}"
  event ev4(a0: E7) severity warning low id 0xC format "e {}"
  event ev5(a0: string size 32) severity diagnostic id 0xF format "e {}"
  event ev6(a0: U8) severity diagnostic id 0x12 format "e {}"
  event ev7() severity diagnostic id 0x15 format "e"
  event ev8() severity diagnostic format "e"
  event ev9(a0: I16) severity diagnostic id 0x1B format "e {}"
  event ev10(a0: E7) severity diagnostic id 0x1E format "e {}"
  event ev11() severity diagnostic format "e"
  event ev12(a0: F32) severity warning low id 0x24 format "e {}"
  event ev13(a0: E7, a1: M.AaS3) severity diagnostic id 0x27 format "e {} {}"
  event ev14(a0: E7, a1: E7) severity warning low format "e {} {}"
  event ev15(a0: M.T6) severity activity high id 0x2D format "e {}"
  event ev16(a0: M.AaS3) severity warning low format "e {}"
  event ev17(a0: E7) severity warning low format "e {}"
  event ev18() severity warning low id 0x36 format "e"
  event ev19(a0: bool, a1: M.AaS3) severity activity high id 0x39 format "e {} {}"
  event ev20(a0: bool, a1: M.T1) severity warning low format "e {} {}"
  event ev21(a0: U64, a1: M.T6) severity activity high format "e {} {}"
  event ev22(a0: E7) severity activity high id 0x42 format "e {}"
  event ev23(a0: U16, a1: M.N.S4) severity activity high id 0x45 format "e {} {}"
  event ev24(a0: U32, a1: I16) severity warning low id 0x48 format "e {} {}"
  event ev25(a0: M.AaS3, a1: bool) severity activity high format "e {} {}"
  event ev26() severity diagnostic format "e"
  event ev27(a0: I32, a1: M.T1) severity warning low format "e {} {}"
  event ev28(a0: I8) severity warning low id 0x54 format "e {}"
  event ev29(a0: M.T1, a1: M.AaS3) severity warning low format "e {} {}"
  event ev30(a0: M.N.S4, a1: F32) severity warning low format "e {} {}"
  event ev31() severity activity high id 0x5D format "e"
  event ev32() severity warning low format "e"
  event ev33(a0: M.T1, a1: M.T6) severity activity high id 0x63 format "e {} {}"
  sync command cmd0(a0: U32, a1: M.S5)
  sync command cmd1(a0: M.T6, a1: string size 38)
  guarded command cmd2(a0: I16, a1: U8)
  guarded command cmd3(a0: M.N.S4)
  guarded command cmd4(a0: M.T6)
  sync command cmd5(a0: U64)
  guarded command cmd6(a0: bool, a1: M.T1)
  sync command cmd7()
  guarded command cmd8()
  sync command cmd9()
  sync command cmd10()
  sync command cmd11()
  param prm0: I32 default 1 id 0x0
  param prm1: F64 default 1
  param prm2: U32 default 1 id 0x6
  param prm3: I16 default 1
  param prm4: I8 default 1 id 0xC
  product record rec0: I64
  product record rec1: E7 array id 0x3
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18 id 0x36
  product container cont19 id 0x39
  product container cont20 id 0x3C
  product container cont21 id 0x3F
  product container cont22 id 0x42
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28
  product container cont29 id 0x57
  product container cont30
  product container cont31
  product container cont32 id 0x60
  product container cont33
}
}
module M {
deployment topology Top35 {
  instance M.i30
  instance K.i24
  import M.Top34
  instance K.Aai25
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    K.i24.po0 -> K.i24.pi4[0]
    K.Aai25.x0o3[0] -> K.i24.pi4
  }
  connections G1 {
    K.Aai25.po2[0] -> K.i24.pi4[0]
  }
  connections G2 {
    K.i24.po1 -> K.i24.pi4
    K.i24.po1[1] -> K.i24.pi4[0]
    K.Aai25.po1[0] -> K.i24.pi4
    K.i24.po1 -> K.i24.pi4[0]
  }
  connections G3 {
    K.Aai25.x0o3 -> K.i24.pi4
    K.i24.po0 -> K.i24.pi4
    K.Aai25.po1[1] -> K.i24.pi4
    K.Aai25.x0o3[2] -> K.i24.pi4
  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.i26.ch9
      M.N.i22.ch1
      M.i26.ch5
      K.Aai25.ch14
      M.i26.ch4
      i29.ch0
      K.i24.ch3
      M.i26.ch0
      i29.ch4
      M.i26.ch4
    }
    packet Pk1 group 0 {
      M.i26.ch13
      K.Aai25.ch16
      K.Aai25.ch12
      M.i26.ch8
      M.i26.ch10
      M.i26.ch11
      M.i30.ch2
      i29.ch2
      M.i26.ch6
      M.i26.ch6
    }
    packet Pk2 group 0 {
      K.Aai25.ch7
      K.i28.ch4
      K.Aai25.ch6
      K.i24.ch1
      K.Aai25.ch3
      M.i26.ch12
      K.Aai25.ch9
      M.N.i22.ch3
      K.i28.ch0
    }
    packet Pk3 id 6 group 2 {
      K.Aai25.ch4
      K.i24.ch2
      i29.ch3
      M.N.i22.ch0
      M.i26.ch1
      M.N.i22.ch2
      K.Aai25.ch2
      K.Aai25.ch10
      K.i28.ch2
      K.Aai25.ch10
    }
    packet Pk4 id 8 group 2 {
      M.i26.ch3
      M.i30.ch0
      M.i26.ch2
      M.i26.ch7
      K.i28.ch1
      K.Aai25.ch13
      M.i26.ch16
      K.Aai25.ch0
      K.Aai25.ch15
    }
  } omit {
    K.Aai25.ch5
    M.i30.ch1
    K.Aai25.ch11
    M.i26.ch14
    M.i26.ch15
    K.Aai25.ch1
    K.i28.ch3
    K.Aai25.ch8
    i29.ch1
    K.i24.ch0
  }
}
}
module K {
deployment topology Top36 {
  instance K.i28
  instance K.Aai25
  instance M.N.i27
  instance K.i24
  instance M.i26
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      K.Aai25.ch11
      M.N.i27.ch1
    }
    packet Pk1 id 2 group 3 {
      K.i28.ch2
      K.i28.ch3
    }
    packet Pk2 id 4 group 1 {
      M.N.i27.ch0
      M.i26.ch5
    }
    packet Pk3 group 1 {
      M.i26.ch16
      K.Aai25.ch0
    }
    packet Pk4 group 3 {
      K.Aai25.ch1
    }
    packet Pk5 group 3 {
      K.Aai25.ch5
    }
    packet Pk6 id 12 group 0 {
      K.Aai25.ch3
      K.Aai25.ch3
    }
    packet Pk7 group 3 {
      K.Aai25.ch2
    }
    packet Pk8 group 3 {
      K.i28.ch4
    }
    packet Pk9 id 18 group 2 {
      M.i26.ch10
    }
    packet Pk10 id 20 group 2 {
      M.i26.ch9
    }
    packet Pk11 id 22 group 3 {
      K.Aai25.ch7
      K.Aai25.ch7
    }
  } omit {
    K.i24.ch0
    K.Aai25.ch12
    K.Aai25.ch16
    M.i26.ch12
    K.i24.ch3
    M.i26.ch1
    K.Aai25.ch6
    M.i26.ch8
    K.i24.ch1
    M.i26.ch15
    M.N.i27.ch2
    M.i26.ch0
    K.Aai25.ch9
    M.i26.ch7
    M.i26.ch3
    K.Aai25.ch15
    M.i26.ch11
    M.i26.ch14
    M.i26.ch4
    K.i24.ch2
    K.Aai25.ch10
    K.Aai25.ch14
    M.i26.ch13
    K.i28.ch0
    K.Aai25.ch8
    K.Aai25.ch4
    M.i26.ch2
    M.i26.ch6
    K.i28.ch1
    K.Aai25.ch13
  }
  telemetry packets PS1 {
    packet Pk0 group 2 {
      M.i26.ch4
      K.Aai25.ch16
      K.i28.ch1
      K.Aai25.ch3
      K.Aai25.ch2
    }
    packet Pk1 group 3 {
      M.N.i27.ch0
      M.i26.ch13
      K.Aai25.ch4
      K.Aai25.ch15
    }
    packet Pk2 group 1 {
      M.i26.ch2
      M.N.i27.ch2
      K.Aai25.ch9
      K.Aai25.ch12
    }
    packet Pk3 group 3 {
      K.Aai25.ch8
      K.i24.ch2
      K.Aai25.ch0
      M.i26.ch10
    }
    packet Pk4 group 2 {
      M.i26.ch8
      M.i26.ch9
      K.i24.ch3
      K.i24.ch0
    }
    packet Pk5 id 10 group 0 {
      K.i28.ch4
      M.i26.ch15
      K.i28.ch3
      M.i26.ch3
    }
    packet Pk6 id 12 group 1 {
      K.Aai25.ch10
      M.i26.ch5
      K.Aai25.ch5
      K.Aai25.ch7
    }
    packet Pk7 id 14 group 2 {
      M.i26.ch11
      M.i26.ch6
      M.i26.ch1
      K.i28.ch2
    }
    packet Pk8 group 2 {
      K.i28.ch0
      M.i26.ch14
      K.Aai25.ch6
      M.i26.ch0
    }
  } omit {
    K.Aai25.ch14
    K.Aai25.ch11
    M.i26.ch16
    M.i26.ch7
    K.i24.ch1
    K.Aai25.ch13
    M.N.i27.ch1
    M.i26.ch12
    K.Aai25.ch1
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 3 {
      K.Aai25.ch16
      K.Aai25.ch15
      K.i24.ch1
      K.Aai25.ch9
      K.Aai25.ch7
      K.Aai25.ch8
      M.i26.ch14
      M.i26.ch1
    }
    packet Pk1 id 2 group 0 {
      M.i26.ch0
      K.Aai25.ch6
      K.Aai25.ch4
      M.i26.ch4
      K.i28.ch1
      M.i26.ch9
      M.i26.ch10
      M.i26.ch8
    }
    packet Pk2 id 4 group 2 {
      M.i26.ch3
      M.i26.ch12
      M.N.i27.ch2
      K.Aai25.ch1
      K.i24.ch3
      K.i28.ch2
      K.Aai25.ch10
    }
    packet Pk3 id 6 group 3 {
      M.i26.ch11
      M.N.i27.ch0
      K.i24.ch0
      K.Aai25.ch12
      M.i26.ch13
      M.i26.ch5
      K.Aai25.ch13
    }
    packet Pk4 id 8 group 3 {
      K.Aai25.ch5
      K.i28.ch4
      K.i28.ch0
      M.i26.ch16
      K.Aai25.ch11
      M.N.i27.ch1
      K.Aai25.ch3
    }
  } omit {
    K.Aai25.ch0
    K.Aai25.ch14
    M.i26.ch15
    M.i26.ch7
    K.i24.ch2
    K.i28.ch3
    K.Aai25.ch2
    M.i26.ch2
    M.i26.ch6
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 2 {
      K.Aai25.ch10
      K.Aai25.ch1
      M.i26.ch8
    }
    packet Pk1 group 1 {
      M.i26.ch1
      K.Aai25.ch15
    }
    packet Pk2 group 3 {
      M.i26.ch11
      K.Aai25.ch3
    }
    packet Pk3 group 0 {
      M.i26.ch7
      K.Aai25.ch2
    }
    packet Pk4 group 0 {
      M.i26.ch15
      M.i26.ch5
    }
  } omit {
    K.i24.ch0
    M.i26.ch12
    K.i28.ch0
    K.Aai25.ch16
    M.i26.ch3
    M.N.i27.ch1
    K.Aai25.ch5
    K.Aai25.ch7
    K.Aai25.ch0
    K.Aai25.ch9
    K.Aai25.ch13
    M.i26.ch13
    M.i26.ch9
    K.i24.ch1
    M.N.i27.ch0
    M.i26.ch10
    K.Aai25.ch12
    K.i24.ch2
    K.Aai25.ch11
    K.i24.ch3
    K.Aai25.ch4
    M.N.i27.ch2
    M.i26.ch2
    M.i26.ch6
    K.Aai25.ch8
    K.Aai25.ch6
    K.i28.ch4
    K.Aai25.ch14
    M.i26.ch14
    M.i26.ch4
    M.i26.ch16
    K.i28.ch3
    K.i28.ch2
    K.i28.ch1
    M.i26.ch0
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 0 {
      M.i26.ch6
      M.i26.ch4
      M.i26.ch10
      K.i28.ch3
      M.i26.ch13
    }
    packet Pk1 group 3 {
      M.i26.ch5
      K.Aai25.ch2
      M.i26.ch7
      M.i26.ch9
    }
    packet Pk2 id 4 group 1 {
      M.N.i27.ch0
      K.i28.ch2
      K.Aai25.ch12
      M.i26.ch1
      M.i26.ch1
    }
    packet Pk3 id 6 group 3 {
      K.Aai25.ch15
      K.Aai25.ch7
      K.i28.ch4
      M.i26.ch15
    }
    packet Pk4 group 1 {
      M.i26.ch3
      K.Aai25.ch3
      K.Aai25.ch10
      M.i26.ch8
    }
  } omit {
    M.i26.ch0
    M.i26.ch14
    K.Aai25.ch16
    K.Aai25.ch4
    M.N.i27.ch2
    K.i28.ch0
    K.Aai25.ch11
    K.i24.ch2
    K.Aai25.ch5
    K.i28.ch1
    K.Aai25.ch1
    K.Aai25.ch13
    M.i26.ch12
    M.N.i27.ch1
    K.Aai25.ch14
    K.Aai25.ch8
    M.i26.ch11
    K.Aai25.ch6
    K.i24.ch3
    M.i26.ch2
    K.i24.ch1
    K.i24.ch0
    K.Aai25.ch0
    M.i26.ch16
    K.Aai25.ch9
  }
}
}
