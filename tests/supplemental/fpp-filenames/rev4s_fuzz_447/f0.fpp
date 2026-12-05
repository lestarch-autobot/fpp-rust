module M {
struct S1 { f7: I16, f4: F32, f1: U32, f5: [3] bool, f8: F32, f0: I16, f3: U16, f6: U16, f2: I64 }
}
module M {
dictionary struct S2 { f0: M.S1, f1: M.S1 }
}
module M {
type T3 = U32
}
module K {
dictionary struct S4 { f1: U16, f0: I64 } default { f1 = 4, f0 = 2 }
}
module M {
dictionary struct BBS5 { f0: U64 } default { f0 = 3 }
}
module M {
constant c6 = 12
}
module K {
array A7 = [2] U64
}
module K {
dictionary type T8 = M.T3
}
module M {
module N {
dictionary struct S9 { f4: K.S4, f2: bool, f0: I8, f1: M.T3, f3: F64 }
}
}
module K {
dictionary array A10 = [8] M.BBS5
}
dictionary struct S11 { f0: [2] U32 }
module M {
dictionary array A12 = [7] M.T3
}
module M {
dictionary type T13 = K.A7
}
dictionary array A14 = [6] S11
module M {
array A15 = [5] K.A10
}
module M {
constant c16 = 74
}
module M {
module N {
dictionary constant c17 = 1.5
}
}
module M {
module N {
dictionary type T18 = M.T13
}
}
module M {
struct BBS19 { f5: I16, f4: U32, f2: U32, f8: [1] U8, f6: U16, f1: U8, f0: I64, f7: [3] M.S2, f3: M.N.S9 }
}
module K {
enum E20: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module M {
struct S21 { f0: S11 }
}
module M {
array A22 = [1] U32
}
module K {
enum E23 { K0, K1, K2, K3, K4 }
}
module K {
dictionary struct S24 { f2: I8, f0: U8, f4: S11, f1: I8, f3: [1] I64 }
}
module M {
module N {
port P25(ref a0: F32)
}
}
module M {
port P26()
}
module M {
port P27(a0: F32, a1: K.A7, a2: U8)
}
module K {
state machine SM28 {
  action a0
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 enter C1 else enter S0 }
  choice C1 { if g0 enter C2 else enter S1 }
  choice C2 { if g0 enter C3 else do { a0 } enter S1 }
  choice C3 { if g0 enter C4 else enter S2 }
  choice C4 { if g0 do { a0 } enter S0 else enter S1 }
  state S0 { on s2 do { a0 } enter S1
    on s4 do { a0 } enter S2
    on s3 do { a0 } enter C4 }
  state S1 { on s2 enter S2
    on s0 enter S0
    on s3 enter C1 }
  state S2 { on s2 do { a0 } enter C0
    on s1 enter S0 }
}
}
module M {
state machine SM29 {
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
  initial enter C0
  choice C0 { if g0 enter C1 else enter S0 }
  choice C1 { if g0 enter S0 else enter S0 }
  state S0 { on s7 enter S1
    on s0 enter S2
    on s9 enter C0
    on s13 enter S0 }
  state S1 { on s13 enter S2
    on s10 enter S0 }
  state S2 { on s8 enter C0
    on s15 enter S0 }
}
}
module K {
interface If30 {
  output port x0o0: M.N.P25
  guarded input port x0i1: [3] M.P27
  guarded input port x0i2: [2] M.N.P25
  guarded input port x0i3: [6] M.N.P25
  sync input port x0i4: [3] M.P26
  output port x0o5: [2] M.P27
  guarded input port x0i6: M.P27
  output port x0o7: [6] M.P27
  output port x0o8: [6] M.P26
  sync input port x0i9: [6] M.N.P25
  output port x0o10: M.N.P25
  guarded input port x0i11: M.N.P25
  output port x0o12: [6] M.P26
  sync input port x0i13: M.P26
  output port x0o14: [3] M.P26
  output port x0o15: [2] M.P26
  output port x0o16: M.N.P25
}
}
module K {
interface If31 {
  output port x1o0: [3] M.N.P25
  output port x1o1: [2] M.P27
  sync input port x1i2: M.N.P25
  sync input port x1i3: [3] M.P26
  output port x1o4: M.P26
  output port x1o5: [2] M.N.P25
  guarded input port x1i6: [6] M.N.P25
  output port x1o7: [1] M.P27
  output port x1o8: M.P27
  output port x1o9: [3] M.P27
  output port x1o10: [1] M.N.P25
  output port x1o11: [2] M.P26
  output port x1o12: M.N.P25
  output port x1o13: [6] M.N.P25
  guarded input port x1i14: [1] M.P26
  guarded input port x1i15: [1] M.P26
  sync input port x1i16: [2] M.N.P25
}
}
module K {
queued component C32 {
  param set port prmSetOut
  product request port productRequestOut
  text event port textEventOut
  command reg port cmdRegOut
  event port eventOut
  command resp port cmdResponseOut
  param get port prmGetOut
  telemetry port tlmOut
  product send port productSendOut
  command recv port cmdIn
  time get port timeGetOut
  sync product recv port productRecvIn
  product get port productGetOut
  param prm3: F64 default 1
  event ev11(a0: string size 13) severity activity high format "e {}"
  param prm11: I16 default 1
  product record rec2: I64
  product container cont7
  async command cmd16(a0: M.N.S9)
  async input port pi4: [6] M.P26
  async command cmd11(a0: M.N.S9)
  event ev9() severity warning low format "e"
  sync command cmd27(a0: U64, a1: M.N.S9)
  sync command cmd25(a0: U32, a1: M.T13)
  state machine instance smi0: M.SM29
  event ev3(a0: M.N.S9, a1: K.S24) severity warning low format "e {} {}"
  product record rec4: I64
  product record rec10: M.N.T18
  product record rec9: M.T3
  state machine instance smi2: M.SM29
  product container cont4
  product container cont9
  guarded command cmd4(a0: U16)
  import K.If30
  event ev1() severity diagnostic format "e"
  param prm7: F32 default 1
  guarded command cmd32(a0: M.S1, a1: A14)
  async command cmd21(a0: K.E20, a1: bool)
  guarded command cmd28(a0: U16)
  sync command cmd7(a0: M.N.S9, a1: K.E20)
  param prm6: I8 default 1
  param prm9: F32 default 1
  async command cmd13()
  async command cmd2(a0: U32)
  async input port pi2: [6] M.P26
  param prm5: U32 default 1
  event ev0() severity activity high format "e"
  async command cmd31(a0: U32, a1: M.S21)
  product container cont5
  async command cmd9(a0: U16)
  param prm8: I8 default 1
  async command cmd8(a0: K.A10)
  param prm2: F64 default 1
  guarded command cmd19()
  telemetry ch2: M.S2 update on change
  guarded command cmd0()
  product record rec3: K.A10 array
  event ev8() severity warning low format "e"
  product container cont2
  guarded command cmd24(a0: U8)
  sync command cmd3()
  param prm10: U32 default 1
  product container cont6
  telemetry ch1: I64
  state machine instance smi4: M.SM29
  product record rec0: K.S4
  telemetry ch3: I8
  param prm0: F64 default 1
  product record rec7: M.BBS5
  guarded command cmd5(a0: U32)
  product container cont10
  guarded command cmd29(a0: M.BBS19)
  async command cmd18(a0: K.E23, a1: I32)
  state machine instance smi5: K.SM28
  guarded command cmd14()
  state machine instance smi1: K.SM28
  async command cmd23(a0: S11, a1: M.N.T18)
  telemetry ch0: U64 update on change
  param prm4: U8 default 1
  event ev4(a0: U32, a1: K.E23) severity diagnostic format "e {} {}"
  guarded command cmd26()
  param prm1: F32 default 1
  sync command cmd33()
  guarded input port pi0: [2] M.P27
  async command cmd1(a0: K.S4)
  product container cont11
  guarded command cmd6(a0: F64, a1: M.N.S9)
  product record rec5: M.N.T18
  guarded command cmd12(a0: M.T3, a1: I8)
  product container cont0
  product container cont1
  guarded input port pi1: [2] M.P27
  guarded command cmd22(a0: A14, a1: string)
  product container cont3
  product record rec6: M.A15
  guarded input port pi5: [1] M.P27
  event ev5(a0: U8) severity diagnostic format "e {}"
  guarded command cmd20()
  product container cont8
  async command cmd30(a0: M.T13)
  state machine instance smi3: M.SM29
  product record rec1: K.S4 array
  product record rec11: I16
  guarded command cmd15(a0: M.A22)
  event ev6(a0: string) severity warning low format "e {}"
  product record rec8: M.S2 array
  event ev10(a0: bool) severity warning low format "e {}"
  event ev2() severity activity high format "e"
  sync input port pi3: M.P26
  guarded command cmd17(a0: M.S1, a1: U32)
  async command cmd10(a0: M.BBS5, a1: M.S2)
  event ev7() severity diagnostic format "e"
}
}
module K {
passive component C33 {
  product request port productRequestOut
  param set port prmSetOut
  sync product recv port productRecvIn
  text event port textEventOut
  command recv port cmdIn
  telemetry port tlmOut
  command resp port cmdResponseOut
  event port eventOut
  param get port prmGetOut
  product get port productGetOut
  product send port productSendOut
  command reg port cmdRegOut
  time get port timeGetOut
  sync input port pi0: [1] M.P26
  guarded input port pi1: [6] M.P26
  output port po2: [6] M.P27
  guarded input port pi3: M.P27
  telemetry ch0: M.N.T18 id 0x0 update on change
  telemetry ch1: M.S21 update on change
  telemetry ch2: U16 id 0x6 update on change
  telemetry ch3: U8 id 0x9 update on change
  telemetry ch4: K.E23
  telemetry ch5: U16 update on change
  telemetry ch6: string
  telemetry ch7: F32 update on change
  telemetry ch8: M.S1 id 0x18
  telemetry ch9: U8 id 0x1B
  telemetry ch10: string
  telemetry ch11: M.BBS5 id 0x21 update on change
  event ev0() severity activity high id 0x0 format "e"
  event ev1() severity warning low format "e"
  event ev2(a0: string) severity warning low id 0x6 format "e {}"
  event ev3(a0: I16, a1: M.S2) severity warning low format "e {} {}"
  event ev4(a0: U8, a1: M.N.T18) severity diagnostic id 0xC format "e {} {}"
  event ev5() severity warning low format "e"
  event ev6() severity diagnostic format "e"
  event ev7() severity warning low format "e"
  event ev8(a0: K.T8) severity diagnostic format "e {}"
  event ev9() severity activity high id 0x1B format "e"
  event ev10(a0: I32) severity warning low format "e {}"
  event ev11(a0: S11) severity diagnostic id 0x21 format "e {}"
  event ev12() severity warning low format "e"
  event ev13(a0: M.S21, a1: K.T8) severity activity high id 0x27 format "e {} {}"
  event ev14(a0: K.E20) severity activity high format "e {}"
  event ev15(a0: M.N.S9) severity activity high format "e {}"
  event ev16(a0: S11) severity activity high id 0x30 format "e {}"
  sync command cmd0(a0: K.S24)
  sync command cmd1()
  guarded command cmd2(a0: K.A10, a1: M.N.T18)
  guarded command cmd3(a0: U8, a1: I16)
  sync command cmd4(a0: M.A15)
  guarded command cmd5(a0: I32)
  sync command cmd6(a0: K.S24, a1: bool)
  guarded command cmd7()
  sync command cmd8()
  sync command cmd9(a0: A14, a1: K.E20)
  guarded command cmd10()
  guarded command cmd11()
  sync command cmd12(a0: A14)
  sync command cmd13(a0: U16, a1: I32)
  sync command cmd14(a0: M.A22, a1: M.N.S9)
  sync command cmd15(a0: M.A12)
  sync command cmd16()
  param prm0: I64 default 1 id 0x0
  param prm1: U16 default 1
  param prm2: I32 default 1
  param prm3: I64 default 1 id 0x9
  param prm4: U8 default 1
  param prm5: U32 default 1 id 0xF
  param prm6: U64 default 1
  param prm7: I8 default 1 id 0x15
  param prm8: U8 default 1
  param prm9: U16 default 1 id 0x1B
  param prm10: U16 default 1 id 0x1E
  param prm11: U16 default 1 id 0x21
  product record rec0: I8 array id 0x0
  product record rec1: U16 id 0x3
  product record rec2: string array id 0x6
  product record rec3: M.N.S9 id 0x9
  product record rec4: M.A15
  product record rec5: U8
  product record rec6: F32 id 0x12
  product record rec7: K.T8
  product record rec8: K.E23
  product record rec9: I8 id 0x1B
  product record rec10: string size 21 id 0x1E
  product record rec11: U16
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
}
}
module M {
passive component AaC34 {
  event port eventOut
  command recv port cmdIn
  param set port prmSetOut
  product send port productSendOut
  time get port timeGetOut
  param get port prmGetOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  product get port productGetOut
  text event port textEventOut
  product request port productRequestOut
  telemetry port tlmOut
  output port po0: M.P27
  sync input port pi1: M.P27
  guarded input port pi2: [2] M.N.P25
  output port po3: [3] M.P27
  output port po4: M.N.P25
  output port po5: M.P26
  sync input port pi6: M.N.P25
  guarded input port pi7: M.P27
  output port po8: M.N.P25
  output port po9: M.N.P25
  sync input port pi10: [1] M.P27
  output port po11: [6] M.P26
  sync input port pi12: [3] M.N.P25
  guarded input port pi13: [6] M.N.P25
  sync input port pi14: [6] M.N.P25
  sync input port pi15: [3] M.N.P25
  output port po16: M.P27
  import K.If31
  import K.If30
  telemetry ch0: F64 update on change
  event ev0() severity activity high id 0x0 format "e"
  event ev1(a0: F32) severity diagnostic format "e {}"
  event ev2() severity diagnostic id 0x6 format "e"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4(a0: string, a1: M.A22) severity warning low format "e {} {}"
  event ev5(a0: U32, a1: I8) severity activity high format "e {} {}"
  event ev6(a0: U64) severity diagnostic id 0x12 format "e {}"
  guarded command cmd0()
  guarded command cmd1()
  guarded command cmd2(a0: bool)
  sync command cmd3()
  sync command cmd4()
  sync command cmd5(a0: M.N.T18, a1: K.T8)
  sync command cmd6(a0: M.T13)
  sync command cmd7()
  sync command cmd8(a0: K.S24)
  sync command cmd9(a0: string size 19)
  sync command cmd10()
  sync command cmd11()
  sync command cmd12(a0: F64, a1: I8)
  sync command cmd13(a0: I16)
  guarded command cmd14(a0: K.A7, a1: I64)
  guarded command cmd15()
  guarded command cmd16(a0: bool, a1: K.S4)
  param prm0: I16 default 1
  param prm1: F64 default 1
  param prm2: U64 default 1
  param prm3: I64 default 1
  param prm4: U64 default 1 id 0xC
  param prm5: F32 default 1 id 0xF
  product record rec0: U64 array id 0x0
  product record rec1: K.S24
  product record rec2: M.S21 array
  product record rec3: K.A10
  product record rec4: I8 id 0xC
  product record rec5: U8 array id 0xF
  product record rec6: F32 array id 0x12
  product record rec7: K.A10 array
  product record rec8: M.BBS5 id 0x18
  product record rec9: I8 id 0x1B
  product record rec10: M.N.S9
  product record rec11: M.S2
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7
  product container cont8
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11
}
}
module K {
instance i35: M.AaC34 base id 0x10000
}
module M {
instance i36: K.C33 base id 0x20000
}
module M {
module N {
instance i37: M.AaC34 base id 0x30000
}
}
module M {
instance i38: M.AaC34 base id 0x40000
}
module K {
instance i39: K.C33 base id 0x50000
}
module K {
deployment topology Top40 {
  instance M.i36
  instance M.i38
  instance K.i39
  instance K.i35
  instance M.N.i37
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog { K.i39, M.N.i37, M.i36, M.i38, K.i35 }
  param connections instance Fx.prmDb
  connections G0 {
    K.i35.x0o5[0] -> M.i38.pi7
    unmatched K.i35.po11[0] -> K.i35.x1i3[1]
    M.i36.po2 -> M.N.i37.pi1
    unmatched M.i36.po2 -> M.i36.pi3
    M.i38.po8 -> K.i35.x1i16
    K.i35.x1o8[0] -> M.N.i37.x0i1[1]
    unmatched M.i38.po3 -> M.i38.pi7
    M.i36.po2 -> M.i38.x0i1
    unmatched K.i39.po2[0] -> M.N.i37.x0i1
    M.i36.po2 -> K.i35.x0i6
    M.i38.x0o12 -> M.i36.pi1
    unmatched K.i39.po2 -> M.i36.pi3
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.i38.ch0
      K.i39.ch5
    }
    packet Pk1 id 2 group 3 {
      K.i39.ch8
      K.i39.ch11
    }
    packet Pk2 group 0 {
      K.i35.ch0
      M.i36.ch8
    }
    packet Pk3 id 6 group 2 {
      K.i39.ch3
      K.i39.ch7
    }
    packet Pk4 id 8 group 2 {
      K.i39.ch2
      M.i36.ch3
    }
    packet Pk5 group 2 {
      K.i39.ch10
      M.i36.ch6
    }
    packet Pk6 id 12 group 1 {
      M.i36.ch1
      M.i36.ch10
    }
    packet Pk7 id 14 group 3 {
      M.i36.ch9
      K.i39.ch9
    }
    packet Pk8 id 16 group 3 {
      M.i36.ch4
      K.i39.ch4
    }
    packet Pk9 group 3 {
      K.i39.ch1
    }
    packet Pk10 group 0 {
      K.i39.ch6
    }
    packet Pk11 group 2 {
      M.i36.ch5
    }
  } omit {
    M.i36.ch11
    M.N.i37.ch0
    M.i36.ch7
    K.i39.ch0
    M.i36.ch2
    M.i36.ch0
  }
}
}
module M {
deployment topology Top41 {
  instance K.i35
  instance M.i36
  instance K.i39
  instance M.N.i37
  instance M.i38
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc { M.i36, M.i38 }
  connections G0 {
    M.i38.x1o1[0] -> K.i35.pi10
    K.i39.po2 -> K.i35.pi10
    M.N.i37.x0o16 -> M.N.i37.x0i11[0]
    K.i39.po2[1] -> M.N.i37.pi10
    M.N.i37.x0o5 -> K.i39.pi3
    K.i35.x1o7[0] -> K.i39.pi3[0]
  }
  connections G1 {
    K.i35.po8 -> M.i38.pi12
  }
  connections G2 {
    M.i38.x1o0[0] -> M.N.i37.pi13
    M.N.i37.po0[0] -> M.N.i37.pi1
    K.i39.po2 -> M.i38.x0i6[0]
    M.N.i37.x0o0[0] -> M.i38.x0i9
    M.N.i37.x1o5 -> M.N.i37.pi12
    M.i38.x1o4 -> K.i35.x1i15
    M.i38.x1o9 -> K.i39.pi3[0]
    M.i36.po2[0] -> M.i38.x0i6
    M.i36.po2 -> M.i38.pi7
    K.i35.po0 -> K.i35.pi1
    M.N.i37.x0o8[0] -> M.N.i37.x1i14
  }
  connections G3 {
    K.i35.x0o8[0] -> M.i38.x1i14
    M.i36.po2 -> M.N.i37.x0i1
    M.i36.po2[3] -> M.N.i37.pi1
    M.N.i37.x0o12[0] -> M.N.i37.x0i13[0]
    M.i36.po2 -> M.i36.pi3[0]
    K.i35.po16[0] -> K.i39.pi3[0]
    M.i38.x1o10[0] -> M.i38.x0i11
    K.i39.po2 -> K.i39.pi3
    K.i39.po2 -> M.i38.x0i6[0]
    M.N.i37.x1o9 -> M.i38.pi1
    M.i36.po2[5] -> M.N.i37.x0i6
    K.i39.po2 -> M.i38.pi1
  }
  connections G4 {
    M.i38.po0 -> M.i38.x0i6[0]
    M.i38.x0o5[0] -> K.i35.x0i1[2]
    M.i38.x0o7 -> M.N.i37.x0i6
    M.N.i37.x1o9 -> K.i35.pi7[0]
    K.i35.po4 -> M.N.i37.x0i9
    M.i38.po8 -> K.i35.x0i9
    K.i35.x1o11 -> K.i35.x0i4[0]
    M.i38.x1o0 -> K.i35.x1i2
    M.N.i37.po16 -> K.i35.pi7
    M.i38.x0o7 -> M.i36.pi3
    M.i38.x1o5[0] -> K.i35.x0i3
    M.N.i37.po5[0] -> K.i35.x0i13
    M.N.i37.x0o15[0] -> K.i35.x1i3
    M.i38.x0o12 -> K.i35.x0i13
    K.i35.x0o8 -> M.i36.pi0
    M.i38.x1o13[0] -> K.i35.x0i2
    M.N.i37.x1o9[2] -> M.i38.pi10
    K.i35.po5 -> M.i38.x1i15
    M.i38.x0o12 -> M.i38.x1i3
    M.N.i37.x0o10[0] -> K.i35.pi14
    K.i35.x1o10 -> M.i38.x0i3[3]
    K.i35.x0o12[0] -> M.N.i37.x1i3
    K.i35.po3[0] -> K.i35.pi7
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      K.i39.ch9
      K.i39.ch3
      K.i39.ch6
    }
    packet Pk1 group 3 {
      M.i36.ch9
      K.i39.ch10
      K.i39.ch0
    }
    packet Pk2 id 4 group 1 {
      M.i36.ch2
      M.N.i37.ch0
      K.i39.ch7
    }
    packet Pk3 group 1 {
      M.i36.ch6
      K.i39.ch8
    }
    packet Pk4 id 8 group 1 {
      M.i36.ch7
      M.i36.ch3
    }
  } omit {
    K.i39.ch2
    M.i38.ch0
    K.i35.ch0
    K.i39.ch1
    M.i36.ch5
    M.i36.ch11
    M.i36.ch0
    K.i39.ch4
    M.i36.ch10
    M.i36.ch8
    K.i39.ch11
    K.i39.ch5
    M.i36.ch1
    M.i36.ch4
    K.i39.ch9
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      K.i39.ch5
      K.i39.ch0
      K.i39.ch10
      K.i39.ch3
    }
    packet Pk1 id 2 group 1 {
      M.i36.ch7
      K.i39.ch9
      M.i36.ch2
    }
    packet Pk2 group 0 {
      K.i39.ch6
      K.i39.ch2
      K.i39.ch4
    }
    packet Pk3 id 6 group 0 {
      M.i36.ch3
      M.i36.ch0
      M.i36.ch6
    }
    packet Pk4 id 8 group 3 {
      M.i36.ch4
      K.i39.ch1
      K.i39.ch8
    }
  } omit {
    M.i38.ch0
    K.i39.ch11
    M.i36.ch9
    M.i36.ch8
    M.i36.ch10
    K.i35.ch0
    K.i39.ch7
    M.N.i37.ch0
    M.i36.ch1
    M.i36.ch5
    K.i39.ch5
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 3 {
      K.i39.ch3
      M.i36.ch6
      K.i39.ch9
      M.i36.ch8
    }
    packet Pk1 group 1 {
      K.i39.ch10
      M.i36.ch11
      K.i35.ch0
      M.i36.ch1
    }
    packet Pk2 id 4 group 2 {
      K.i39.ch8
      K.i39.ch5
      M.i36.ch0
      K.i39.ch6
    }
    packet Pk3 id 6 group 2 {
      M.i36.ch4
      M.i36.ch2
      M.i36.ch5
      M.i36.ch2
    }
    packet Pk4 id 8 group 2 {
      K.i39.ch7
      M.i38.ch0
      M.N.i37.ch0
      M.i38.ch0
    }
  } omit {
    M.i36.ch9
    M.i36.ch10
    K.i39.ch0
    K.i39.ch11
    M.i36.ch3
    K.i39.ch4
    K.i39.ch2
    K.i39.ch1
    M.i36.ch7
  }
  telemetry packets PS3 {
    packet Pk0 group 1 {
      K.i39.ch9
    }
    packet Pk1 id 2 group 3 {
      M.N.i37.ch0
    }
    packet Pk2 group 3 {
      M.i36.ch10
    }
    packet Pk3 id 6 group 1 {
      M.i36.ch6
    }
    packet Pk4 id 8 group 0 {
      M.i38.ch0
    }
    packet Pk5 id 10 group 0 {
      K.i39.ch1
    }
    packet Pk6 id 12 group 3 {
      M.i36.ch0
    }
    packet Pk7 group 0 {
      K.i39.ch7
    }
    packet Pk8 group 3 {
      K.i39.ch6
    }
    packet Pk9 group 1 {
      K.i39.ch0
    }
    packet Pk10 id 20 group 1 {
      
    }
    packet Pk11 id 22 group 3 {
      
    }
  } omit {
    M.i36.ch2
    K.i39.ch3
    M.i36.ch7
    K.i39.ch10
    M.i36.ch3
    K.i39.ch4
    K.i39.ch5
    K.i39.ch11
    M.i36.ch1
    M.i36.ch9
    K.i35.ch0
    M.i36.ch4
    M.i36.ch5
    K.i39.ch2
    K.i39.ch8
    M.i36.ch11
  }
  telemetry packets PS4 {
    packet Pk0 group 0 {
      M.i36.ch1
      M.i36.ch10
    }
    packet Pk1 group 2 {
      K.i39.ch6
      M.N.i37.ch0
    }
    packet Pk2 id 4 group 2 {
      K.i39.ch9
      K.i39.ch1
    }
    packet Pk3 group 1 {
      M.i36.ch0
    }
  } omit {
    M.i36.ch5
    M.i38.ch0
    K.i39.ch4
    K.i39.ch7
    K.i39.ch11
    K.i39.ch0
    M.i36.ch3
    K.i39.ch5
    K.i35.ch0
    M.i36.ch11
    M.i36.ch6
    K.i39.ch8
    K.i39.ch10
    M.i36.ch2
    M.i36.ch4
    M.i36.ch8
    K.i39.ch2
    M.i36.ch9
    M.i36.ch7
  }
}
}
module M {
module N {
topology Top42 {
  instance K.i39
  instance M.i38
  connections G0 {
    M.i38.po11[0] -> M.i38.x0i4[1]
  }
  connections G1 {
    M.i38.x1o0 -> M.i38.pi2[0]
    K.i39.po2 -> M.i38.x0i1[0]
    K.i39.po2 -> M.i38.pi7
    K.i39.po2 -> M.i38.pi1
    K.i39.po2 -> M.i38.pi10
    M.i38.x1o9 -> M.i38.pi1
    K.i39.po2[4] -> M.i38.pi1
    K.i39.po2 -> M.i38.pi1
    M.i38.x1o0 -> M.i38.x0i3
    M.i38.x1o10 -> M.i38.x0i3
  }
}
}
}
module M {
deployment topology Top43 {
  instance K.i35
  instance M.i38
  instance M.i36
  instance M.N.i37
  instance K.i39
  connections G0 {

  }
  connections G1 {
    M.N.i37.x1o7 -> M.i38.pi10[0]
    K.i35.x1o12[0] -> M.N.i37.pi2[1]
    K.i35.x1o10 -> M.i38.pi12[2]
    M.i36.po2 -> K.i39.pi3
    M.i36.po2 -> M.i38.x0i6
    M.N.i37.x0o12 -> K.i35.x1i3
    K.i39.po2[0] -> M.i38.pi7
    M.i38.x1o4 -> K.i35.x1i15
    M.i36.po2 -> K.i35.x0i1
    M.i38.x1o12[0] -> M.i38.x0i9
    M.i36.po2[3] -> M.i38.pi1
    M.i36.po2 -> M.i38.pi1
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      K.i39.ch9
    }
    packet Pk1 id 2 group 0 {
      M.i36.ch11
    }
    packet Pk2 group 2 {
      M.i36.ch2
    }
    packet Pk3 id 6 group 3 {
      M.i36.ch6
    }
    packet Pk4 id 8 group 2 {
      M.i36.ch10
    }
    packet Pk5 group 2 {
      K.i39.ch11
    }
    packet Pk6 group 2 {
      K.i39.ch0
    }
    packet Pk7 id 14 group 3 {
      M.i36.ch4
      M.i36.ch4
    }
    packet Pk8 group 3 {
      M.i38.ch0
    }
    packet Pk9 id 18 group 2 {
      K.i39.ch2
      K.i39.ch2
    }
    packet Pk10 id 20 group 3 {
      M.i36.ch9
    }
    packet Pk11 id 22 group 1 {
      M.i36.ch3
    }
  } omit {
    K.i35.ch0
    K.i39.ch1
    K.i39.ch8
    M.i36.ch8
    M.i36.ch1
    M.i36.ch5
    M.N.i37.ch0
    K.i39.ch10
    K.i39.ch5
    K.i39.ch6
    M.i36.ch0
    K.i39.ch3
    K.i39.ch4
    K.i39.ch7
    M.i36.ch7
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      M.i38.ch0
      M.i36.ch8
    }
    packet Pk1 group 3 {
      M.i36.ch0
      M.i36.ch4
    }
    packet Pk2 group 2 {
      K.i39.ch10
      K.i39.ch11
    }
    packet Pk3 group 1 {
      M.i36.ch1
    }
    packet Pk4 id 8 group 2 {
      K.i39.ch7
    }
    packet Pk5 group 3 {
      K.i39.ch1
    }
    packet Pk6 id 12 group 2 {
      K.i39.ch9
    }
    packet Pk7 id 14 group 1 {
      M.N.i37.ch0
    }
    packet Pk8 group 1 {
      M.i36.ch11
    }
    packet Pk9 group 3 {
      K.i39.ch5
    }
    packet Pk10 group 0 {
      M.i36.ch3
    }
    packet Pk11 id 22 group 0 {
      K.i39.ch2
    }
  } omit {
    K.i35.ch0
    K.i39.ch0
    M.i36.ch10
    M.i36.ch7
    M.i36.ch6
    K.i39.ch3
    M.i36.ch9
    M.i36.ch5
    K.i39.ch8
    K.i39.ch4
    M.i36.ch2
    K.i39.ch6
  }
  telemetry packets PS2 {
    packet Pk0 group 2 {
      M.i36.ch0
    }
    packet Pk1 group 1 {
      K.i39.ch10
    }
    packet Pk2 id 4 group 0 {
      
    }
    packet Pk3 group 3 {
      
    }
    packet Pk4 group 2 {
      
    }
    packet Pk5 id 10 group 0 {
      
    }
    packet Pk6 group 1 {
      
    }
    packet Pk7 id 14 group 0 {
      
    }
    packet Pk8 group 1 {
      
    }
    packet Pk9 group 0 {
      
    }
    packet Pk10 id 20 group 2 {
      
    }
    packet Pk11 group 2 {
      M.i36.ch0
    }
  } omit {
    M.i36.ch4
    M.i36.ch3
    K.i39.ch3
    K.i39.ch0
    M.i38.ch0
    M.i36.ch7
    M.i36.ch1
    K.i39.ch2
    K.i39.ch7
    K.i39.ch5
    M.i36.ch5
    M.i36.ch2
    K.i35.ch0
    K.i39.ch9
    M.i36.ch8
    K.i39.ch6
    K.i39.ch8
    M.N.i37.ch0
    K.i39.ch11
    M.i36.ch6
    K.i39.ch4
    M.i36.ch9
    K.i39.ch1
    M.i36.ch10
    M.i36.ch11
  }
  telemetry packets PS3 {
    packet Pk0 group 0 {
      K.i39.ch7
      M.i36.ch10
      M.N.i37.ch0
      K.i39.ch3
      M.i36.ch0
      K.i39.ch2
    }
    packet Pk1 group 2 {
      M.i36.ch6
      K.i39.ch1
      K.i39.ch4
      K.i39.ch10
      M.i38.ch0
      K.i39.ch0
    }
  } omit {
    K.i39.ch11
    K.i39.ch9
    K.i35.ch0
    M.i36.ch11
    K.i39.ch6
    M.i36.ch2
    K.i39.ch8
    M.i36.ch7
    M.i36.ch1
    M.i36.ch3
    K.i39.ch5
    M.i36.ch5
    M.i36.ch8
    M.i36.ch4
    M.i36.ch9
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 1 {
      K.i39.ch2
    }
    packet Pk1 id 2 group 0 {
      M.i36.ch6
    }
    packet Pk2 id 4 group 3 {
      K.i39.ch10
    }
    packet Pk3 id 6 group 3 {
      M.i36.ch11
    }
    packet Pk4 id 8 group 3 {
      K.i35.ch0
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 id 12 group 1 {
      
    }
    packet Pk7 id 14 group 3 {
      
    }
    packet Pk8 id 16 group 0 {
      
    }
  } omit {
    M.i36.ch2
    M.i36.ch0
    K.i39.ch7
    K.i39.ch6
    M.N.i37.ch0
    M.i36.ch4
    M.i36.ch8
    K.i39.ch11
    M.i36.ch7
    K.i39.ch0
    M.i36.ch9
    M.i36.ch5
    K.i39.ch9
    M.i36.ch10
    K.i39.ch8
    M.i36.ch1
    M.i36.ch3
    K.i39.ch5
    K.i39.ch1
    M.i38.ch0
    K.i39.ch3
    K.i39.ch4
  }
}
}
topology Top44 {
  instance K.i35
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  command connections instance Fx.cmdDisp { K.i35 }
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog { K.i35 }
  connections G0 {
    K.i35.x1o0 -> K.i35.pi2[0]
    K.i35.x1o10[0] -> K.i35.pi13
    K.i35.x0o5[0] -> K.i35.x0i1
    K.i35.x0o12 -> K.i35.x1i15
  }
  connections G1 {
    K.i35.x1o5 -> K.i35.pi6
    K.i35.x1o7[0] -> K.i35.pi7
    K.i35.x0o14[0] -> K.i35.x1i3[0]
    K.i35.x1o11 -> K.i35.x0i13
    K.i35.po0 -> K.i35.x0i1
    K.i35.x0o16 -> K.i35.pi13[2]
    K.i35.x0o12[1] -> K.i35.x0i4[0]
    K.i35.x0o7 -> K.i35.x0i6
    K.i35.po4 -> K.i35.pi13
    K.i35.x0o7[1] -> K.i35.x0i6
    K.i35.x1o5[1] -> K.i35.x1i6
  }
  connections G2 {
    K.i35.po3 -> K.i35.pi1
    K.i35.po11 -> K.i35.x1i3
    K.i35.x1o13 -> K.i35.pi14[5]
    K.i35.x0o0 -> K.i35.pi12[2]
    K.i35.po9 -> K.i35.pi6[0]
    K.i35.x1o9 -> K.i35.pi7[0]
    K.i35.x0o15[0] -> K.i35.x1i15[0]
    K.i35.x0o14[1] -> K.i35.x0i4
  }
  connections G3 {
    K.i35.x0o8 -> K.i35.x1i15[0]
    K.i35.po3 -> K.i35.x0i6
  }
  connections G4 {
    K.i35.x1o11 -> K.i35.x1i15
    K.i35.x0o5[1] -> K.i35.x0i1
    K.i35.po8[0] -> K.i35.x0i3
    K.i35.x0o8 -> K.i35.x1i15
  }
}
module M {
deployment topology Top45 {
  import Top44
  instance M.i38
  instance M.N.i37
  instance M.i36
  instance K.i39
  instance K.i35
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      K.i39.ch3
    }
    packet Pk1 id 2 group 1 {
      K.i39.ch0
    }
    packet Pk2 group 0 {
      K.i39.ch11
      K.i39.ch11
    }
    packet Pk3 group 1 {
      M.i36.ch4
    }
    packet Pk4 group 2 {
      K.i39.ch6
    }
    packet Pk5 group 0 {
      M.i36.ch8
    }
    packet Pk6 group 1 {
      K.i35.ch0
    }
    packet Pk7 group 3 {
      K.i39.ch5
    }
    packet Pk8 group 0 {
      
    }
  } omit {
    M.i36.ch1
    M.i36.ch3
    M.N.i37.ch0
    K.i39.ch8
    K.i39.ch1
    K.i39.ch4
    K.i39.ch2
    M.i36.ch9
    K.i39.ch10
    M.i36.ch0
    M.i36.ch11
    M.i38.ch0
    M.i36.ch5
    M.i36.ch2
    K.i39.ch9
    K.i39.ch7
    M.i36.ch6
    M.i36.ch10
    M.i36.ch7
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 3 {
      K.i35.ch0
      K.i39.ch4
    }
    packet Pk1 group 1 {
      K.i39.ch10
      M.i36.ch5
    }
    packet Pk2 id 4 group 0 {
      K.i39.ch1
      K.i39.ch0
    }
    packet Pk3 group 1 {
      K.i39.ch7
      K.i39.ch9
    }
    packet Pk4 id 8 group 2 {
      M.i36.ch11
    }
  } omit {
    M.i36.ch9
    M.i38.ch0
    M.i36.ch8
    K.i39.ch8
    K.i39.ch2
    K.i39.ch6
    M.i36.ch4
    M.N.i37.ch0
    M.i36.ch2
    M.i36.ch6
    M.i36.ch1
    K.i39.ch5
    M.i36.ch0
    K.i39.ch3
    K.i39.ch11
    M.i36.ch3
    M.i36.ch7
    M.i36.ch10
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 1 {
      K.i39.ch9
      M.i36.ch9
    }
    packet Pk1 id 2 group 1 {
      M.i36.ch3
      K.i39.ch2
    }
    packet Pk2 group 2 {
      K.i39.ch3
      M.i36.ch11
    }
    packet Pk3 id 6 group 2 {
      K.i39.ch6
      M.i36.ch10
    }
    packet Pk4 group 2 {
      M.i36.ch0
      M.i36.ch0
    }
    packet Pk5 id 10 group 1 {
      K.i39.ch4
      K.i39.ch4
    }
    packet Pk6 id 12 group 2 {
      M.i36.ch7
    }
    packet Pk7 id 14 group 0 {
      K.i39.ch0
      K.i39.ch0
    }
    packet Pk8 group 1 {
      K.i39.ch11
    }
    packet Pk9 group 2 {
      M.i36.ch1
    }
    packet Pk10 group 1 {
      M.i36.ch8
    }
    packet Pk11 group 2 {
      K.i39.ch1
    }
    packet Pk12 group 1 {
      M.i36.ch5
    }
    packet Pk13 group 2 {
      M.i36.ch4
    }
    packet Pk14 group 3 {
      M.i38.ch0
    }
    packet Pk15 group 0 {
      K.i39.ch10
    }
    packet Pk16 group 0 {
      M.i36.ch6
    }
  } omit {
    K.i35.ch0
    K.i39.ch8
    M.N.i37.ch0
    K.i39.ch7
    M.i36.ch2
    K.i39.ch5
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 3 {
      K.i35.ch0
      K.i39.ch5
      M.i36.ch8
      K.i39.ch10
      K.i39.ch11
      K.i39.ch1
      M.i36.ch3
      K.i39.ch8
      M.i36.ch0
      M.i38.ch0
      M.i36.ch6
      K.i39.ch6
      M.i36.ch11
      K.i39.ch3
      M.i36.ch9
    }
  } omit {
    K.i39.ch7
    M.i36.ch1
    M.i36.ch7
    M.i36.ch10
    K.i39.ch2
    K.i39.ch4
    M.i36.ch5
    K.i39.ch0
    M.i36.ch2
    M.N.i37.ch0
    K.i39.ch9
    M.i36.ch4
  }
  telemetry packets PS4 {
    packet Pk0 group 2 {
      M.i36.ch3
    }
    packet Pk1 id 2 group 1 {
      M.N.i37.ch0
    }
    packet Pk2 group 0 {
      K.i39.ch8
    }
    packet Pk3 group 1 {
      K.i39.ch11
    }
    packet Pk4 id 8 group 1 {
      M.i36.ch5
    }
    packet Pk5 id 10 group 0 {
      K.i39.ch0
    }
    packet Pk6 id 12 group 2 {
      M.i36.ch9
    }
    packet Pk7 id 14 group 2 {
      K.i39.ch5
    }
    packet Pk8 group 0 {
      M.i36.ch0
    }
    packet Pk9 id 18 group 0 {
      M.i36.ch11
    }
    packet Pk10 group 1 {
      K.i39.ch1
    }
    packet Pk11 id 22 group 0 {
      M.i36.ch10
    }
  } omit {
    K.i39.ch2
    K.i39.ch4
    M.i36.ch1
    M.i38.ch0
    K.i35.ch0
    M.i36.ch4
    M.i36.ch8
    M.i36.ch2
    K.i39.ch3
    M.i36.ch7
    K.i39.ch7
    K.i39.ch10
    M.i36.ch6
    K.i39.ch6
    K.i39.ch9
  }
}
}
deployment topology Top46 {
  instance M.i38
  instance M.i36
  instance M.N.i37
  import M.N.Top42
  instance K.i39
  instance K.i35
  connections G0 {

  }
  connections G1 {
    M.N.i37.x1o12 -> M.i38.pi2
    M.i36.po2 -> M.N.i37.pi7[0]
    M.N.i37.po8 -> M.N.i37.x1i2[0]
    M.i36.po2 -> K.i35.pi10
    K.i39.po2 -> M.i36.pi3
    K.i39.po2 -> M.N.i37.x0i6[0]
    K.i35.po0 -> K.i35.pi10[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      K.i39.ch2
    }
    packet Pk1 id 2 group 1 {
      M.i36.ch8
    }
    packet Pk2 group 1 {
      M.i36.ch10
    }
    packet Pk3 group 2 {
      M.i36.ch4
    }
    packet Pk4 id 8 group 1 {
      K.i35.ch0
    }
    packet Pk5 group 0 {
      M.i36.ch1
    }
    packet Pk6 group 1 {
      M.i36.ch9
      M.i36.ch9
    }
    packet Pk7 id 14 group 1 {
      
    }
    packet Pk8 group 3 {
      
    }
  } omit {
    M.i36.ch0
    K.i39.ch0
    K.i39.ch7
    M.N.i37.ch0
    M.i38.ch0
    M.i36.ch3
    M.i36.ch7
    K.i39.ch1
    K.i39.ch9
    M.i36.ch11
    K.i39.ch5
    M.i36.ch6
    K.i39.ch4
    K.i39.ch3
    K.i39.ch6
    K.i39.ch11
    K.i39.ch8
    M.i36.ch5
    K.i39.ch10
    M.i36.ch2
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      M.i36.ch11
    }
    packet Pk1 id 2 group 0 {
      M.i36.ch1
    }
    packet Pk2 id 4 group 1 {
      K.i39.ch10
    }
    packet Pk3 group 2 {
      M.i36.ch3
    }
    packet Pk4 id 8 group 2 {
      K.i39.ch4
    }
    packet Pk5 id 10 group 2 {
      K.i39.ch7
    }
    packet Pk6 group 2 {
      
    }
    packet Pk7 group 3 {
      
    }
    packet Pk8 group 0 {
      
    }
    packet Pk9 group 1 {
      
    }
    packet Pk10 group 2 {
      
    }
    packet Pk11 group 1 {
      
    }
  } omit {
    M.i36.ch0
    K.i39.ch11
    K.i39.ch8
    M.i36.ch10
    K.i39.ch9
    K.i39.ch1
    K.i39.ch3
    M.i36.ch9
    M.i38.ch0
    M.i36.ch5
    K.i35.ch0
    K.i39.ch0
    M.i36.ch2
    M.N.i37.ch0
    M.i36.ch7
    M.i36.ch4
    M.i36.ch6
    K.i39.ch2
    K.i39.ch5
    M.i36.ch8
    K.i39.ch6
  }
  telemetry packets PS2 {
    packet Pk0 group 2 {
      K.i39.ch3
      K.i39.ch7
      M.i36.ch6
      M.i36.ch9
      K.i39.ch0
      M.N.i37.ch0
      K.i39.ch6
      K.i39.ch2
      M.i38.ch0
      M.i36.ch8
      M.i36.ch7
      M.i36.ch5
      K.i39.ch1
      K.i39.ch8
      M.i36.ch10
      K.i39.ch10
      M.i36.ch0
      M.i36.ch11
      K.i39.ch4
      K.i39.ch11
      K.i35.ch0
      M.i36.ch1
    }
  } omit {
    M.i36.ch4
    K.i39.ch5
    M.i36.ch2
    M.i36.ch3
    K.i39.ch9
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 2 {
      K.i39.ch5
      K.i39.ch0
      K.i39.ch9
    }
    packet Pk1 group 3 {
      M.i36.ch5
      M.i36.ch8
      M.i36.ch7
      M.i36.ch8
    }
    packet Pk2 group 2 {
      K.i39.ch11
      M.i36.ch3
      K.i39.ch7
    }
    packet Pk3 group 3 {
      M.i36.ch11
      K.i39.ch3
      K.i39.ch1
    }
    packet Pk4 id 8 group 2 {
      M.i36.ch6
      M.i36.ch10
      M.i36.ch1
    }
    packet Pk5 id 10 group 3 {
      K.i39.ch8
      M.i36.ch4
      M.i36.ch0
    }
  } omit {
    M.i36.ch2
    K.i39.ch2
    K.i39.ch6
    K.i39.ch4
    K.i39.ch10
    M.i36.ch9
    M.i38.ch0
    M.N.i37.ch0
    K.i35.ch0
  }
  telemetry packets PS4 {
    packet Pk0 group 0 {
      M.i36.ch8
    }
    packet Pk1 group 2 {
      M.i36.ch11
    }
    packet Pk2 id 4 group 1 {
      K.i39.ch9
    }
    packet Pk3 id 6 group 2 {
      M.i36.ch2
    }
    packet Pk4 group 3 {
      
    }
    packet Pk5 id 10 group 3 {
      
    }
    packet Pk6 group 0 {
      
    }
    packet Pk7 group 3 {
      
    }
    packet Pk8 id 16 group 0 {
      
    }
  } omit {
    M.i36.ch10
    M.i38.ch0
    M.i36.ch6
    M.N.i37.ch0
    K.i39.ch8
    K.i39.ch1
    K.i39.ch7
    M.i36.ch4
    K.i39.ch0
    K.i39.ch11
    M.i36.ch3
    K.i39.ch3
    K.i35.ch0
    K.i39.ch5
    M.i36.ch7
    M.i36.ch9
    K.i39.ch6
    M.i36.ch1
    M.i36.ch0
    K.i39.ch2
    K.i39.ch10
    K.i39.ch4
    M.i36.ch5
  }
}
module M {
topology Top47 {
  instance M.N.i37
  instance M.i36
  import M.N.Top42
  instance K.i39
  instance K.i35
  import Top44
  instance M.i38
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  param connections instance Fx.prmDb
}
}
module M {
module N {
deployment topology Top48 {
  instance M.i38
  instance K.i39
  instance K.i35
  instance M.i36
  instance M.N.i37
  connections G0 {
    K.i35.x0o0[0] -> M.N.i37.x0i9[0]
    K.i35.po4 -> K.i35.x1i2
    K.i39.po2 -> K.i35.pi10[0]
    M.i38.x0o5 -> M.i38.x0i1[1]
    K.i35.x1o8[0] -> K.i39.pi3[0]
    M.i38.x1o10[0] -> K.i35.pi13
    K.i39.po2[1] -> K.i35.pi1
    M.i38.po16 -> M.i38.pi10
    M.i38.po8 -> M.i38.pi12
    M.N.i37.x0o14 -> K.i35.x1i3[2]
    M.i38.x0o12 -> M.i36.pi0[0]
    K.i39.po2 -> M.N.i37.pi1
  }
  connections G1 {
    M.N.i37.x0o15[0] -> M.N.i37.x1i15
    K.i35.po16[0] -> M.i38.x0i6
    M.i36.po2[0] -> M.i36.pi3[0]
    M.N.i37.x0o10[0] -> M.i38.x0i9[4]
    M.i38.x1o4[0] -> K.i39.pi0
    M.i38.po5[0] -> M.N.i37.x1i15
    M.i36.po2[1] -> M.i38.pi7
    M.N.i37.po4 -> M.N.i37.x1i6[0]
    K.i39.po2[3] -> K.i39.pi3[0]
    M.N.i37.po11[0] -> K.i35.x1i3[0]
    M.i38.po9 -> M.N.i37.pi2
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      K.i39.ch0
    }
    packet Pk1 id 2 group 2 {
      
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 group 0 {
      
    }
    packet Pk5 group 3 {
      
    }
    packet Pk6 group 2 {
      
    }
  } omit {
    K.i39.ch7
    M.i36.ch9
    M.i36.ch11
    K.i39.ch3
    K.i39.ch11
    M.N.i37.ch0
    K.i39.ch9
    M.i36.ch8
    K.i39.ch8
    K.i35.ch0
    M.i36.ch6
    K.i39.ch2
    M.i36.ch7
    K.i39.ch10
    K.i39.ch5
    M.i36.ch4
    M.i36.ch3
    M.i36.ch0
    M.i36.ch2
    K.i39.ch1
    M.i36.ch1
    K.i39.ch6
    K.i39.ch4
    M.i38.ch0
    M.i36.ch5
    M.i36.ch10
  }
  telemetry packets PS1 {
    packet Pk0 group 0 {
      M.N.i37.ch0
    }
    packet Pk1 id 2 group 1 {
      K.i39.ch6
    }
    packet Pk2 id 4 group 0 {
      M.i36.ch3
    }
    packet Pk3 id 6 group 0 {
      M.i36.ch10
    }
    packet Pk4 id 8 group 2 {
      M.i36.ch8
    }
    packet Pk5 group 3 {
      K.i39.ch8
    }
    packet Pk6 group 1 {
      M.i38.ch0
    }
    packet Pk7 id 14 group 2 {
      M.i36.ch4
      M.i36.ch4
    }
    packet Pk8 group 3 {
      M.i36.ch0
    }
    packet Pk9 group 1 {
      M.i36.ch1
    }
    packet Pk10 id 20 group 2 {
      K.i35.ch0
    }
    packet Pk11 id 22 group 0 {
      K.i39.ch10
    }
    packet Pk12 group 0 {
      K.i39.ch1
    }
    packet Pk13 group 1 {
      M.i36.ch9
      M.i36.ch9
    }
    packet Pk14 id 28 group 3 {
      K.i39.ch10
    }
    packet Pk15 id 30 group 2 {
      
    }
    packet Pk16 id 32 group 1 {
      
    }
  } omit {
    M.i36.ch11
    K.i39.ch2
    K.i39.ch11
    M.i36.ch7
    K.i39.ch3
    M.i36.ch5
    K.i39.ch0
    M.i36.ch6
    K.i39.ch4
    M.i36.ch2
    K.i39.ch7
    K.i39.ch9
    K.i39.ch5
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 3 {
      K.i39.ch8
      M.i38.ch0
      M.i36.ch2
    }
    packet Pk1 id 2 group 3 {
      M.i36.ch6
      K.i39.ch1
    }
    packet Pk2 group 2 {
      M.i36.ch3
      K.i35.ch0
    }
    packet Pk3 group 2 {
      K.i39.ch5
      M.i36.ch9
    }
    packet Pk4 id 8 group 2 {
      M.i36.ch11
      M.N.i37.ch0
    }
    packet Pk5 id 10 group 2 {
      M.i36.ch10
      K.i39.ch0
    }
    packet Pk6 id 12 group 1 {
      K.i39.ch7
      K.i39.ch4
    }
    packet Pk7 id 14 group 2 {
      M.i36.ch4
      M.i36.ch8
    }
    packet Pk8 group 0 {
      K.i39.ch2
      K.i39.ch9
    }
  } omit {
    M.i36.ch5
    M.i36.ch0
    K.i39.ch6
    M.i36.ch7
    K.i39.ch11
    M.i36.ch1
    K.i39.ch10
    K.i39.ch3
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 3 {
      K.i39.ch6
      K.i39.ch3
      M.i38.ch0
      K.i39.ch4
      M.i36.ch8
      K.i39.ch1
      K.i39.ch10
      M.i36.ch1
      M.i36.ch7
      M.N.i37.ch0
      K.i39.ch2
      K.i39.ch0
    }
  } omit {
    K.i39.ch5
    M.i36.ch4
    M.i36.ch10
    M.i36.ch11
    K.i39.ch8
    K.i35.ch0
    K.i39.ch11
    M.i36.ch3
    M.i36.ch5
    M.i36.ch0
    K.i39.ch7
    K.i39.ch9
    M.i36.ch2
    M.i36.ch9
    M.i36.ch6
  }
  telemetry packets PS4 {
    packet Pk0 group 3 {
      M.i36.ch9
      M.i38.ch0
    }
    packet Pk1 group 2 {
      M.i36.ch8
      K.i39.ch0
    }
    packet Pk2 group 0 {
      M.i36.ch4
      M.N.i37.ch0
    }
    packet Pk3 id 6 group 3 {
      K.i39.ch1
      K.i35.ch0
    }
    packet Pk4 group 2 {
      K.i39.ch9
      M.i36.ch6
    }
    packet Pk5 id 10 group 1 {
      K.i39.ch10
      M.i36.ch10
      K.i39.ch10
    }
    packet Pk6 group 3 {
      M.i36.ch5
      M.i36.ch5
    }
    packet Pk7 id 14 group 3 {
      M.i36.ch0
    }
    packet Pk8 group 0 {
      K.i39.ch3
    }
    packet Pk9 group 1 {
      M.i36.ch1
      M.i36.ch1
    }
    packet Pk10 id 20 group 2 {
      K.i39.ch5
    }
    packet Pk11 group 0 {
      M.i36.ch3
    }
  } omit {
    K.i39.ch8
    K.i39.ch7
    K.i39.ch6
    K.i39.ch2
    M.i36.ch11
    M.i36.ch2
    M.i36.ch7
    K.i39.ch11
    K.i39.ch4
  }
}
}
}
