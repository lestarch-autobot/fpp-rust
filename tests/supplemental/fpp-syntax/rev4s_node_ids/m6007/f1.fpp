module K {
dictionary array A4 = [3] F64
}
module M {
dictionary struct S8 { f3: M.A5, f0: U64, f7: I64, f1: U8, f8: I32, f5: M.S1, f6: F32, f4: I64, f2: I64 }
}
module M {
dictionary struct S9 { f1: M.S1, f3: M.S8, f5: K.E7, f0: [3] I8, f4: I32, f6: M.A5, f7: F32, f8: I64, f2: U8 }
}
module M {
port P16(a0: BBS2, a1: string size 17, ref a2: M.A5)
}
module K {
port BBP18(a0: F64)
}
module K {
state machine SM22 {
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
  choice C0 { if g0 enter C1 else enter C3 }
  choice C1 { if g0 enter C2 else enter S0 }
  choice C2 { if g0 enter C3 else enter C4 }
  choice C3 { if g0 enter C4 else enter C5 }
  choice C4 { if g0 enter C5 else enter C5 }
  choice C5 { if g0 enter S0 else enter S3 }
  state S0 { on s11 enter S1
    on s7 if g0 enter S5
    on s13 enter S4 }
  state S1 { on s12 enter S2
    on s4 if g0 enter S4
    on s1 enter C5
    on s14 enter C2
    on s9 enter C2
    initial enter Sub1
    state Sub1 }
  state S2 { on s12 enter S3
    on s15 if g0 enter S1
    on s4 enter S1
    on s3 if g0 enter S5 }
  state S3 { on s7 enter S4
    on s1 enter S3
    on s2 enter C4 }
  state S4 { on s7 enter S5
    on s11 enter S0
    on s0 if g0 enter S0
    on s8 enter C2 }
  state S5 { on s9 enter C0
    initial enter Sub5
    state Sub5 }
}
}
module K {
interface If24 {
  sync input port x0i0: M.P17
  guarded input port x0i1: [6] M.P14
  output port x0o2: [3] K.BBP18
  guarded input port x0i3: [1] M.P14
  sync input port x0i4: [3] M.N.P15
  output port x0o5: [3] M.P13
  output port x0o6: [1] M.P17
}
}
module M {
active component C30 {
  param get port prmGetOut
  param set port prmSetOut
  command recv port cmdIn
  product request port productRequestOut
  command reg port cmdRegOut
  time get port timeGetOut
  command resp port cmdResponseOut
  product send port productSendOut
  product get port productGetOut
  telemetry port tlmOut
  text event port textEventOut
  sync product recv port productRecvIn
  event port eventOut
  telemetry ch3: U64 update on change
  event ev7(a0: I8, a1: F64) severity warning low format "e {} {}"
  event ev3(a0: F32) severity activity high format "e {}"
  product container cont6
  event ev8() severity warning low format "e"
  product container cont3
  product record rec0: M.A11
  telemetry ch7: F32 update on change
  param prm4: I8 default 1
  sync input port pi4: [3] M.P17
  product container cont5
  event ev5() severity warning low format "e"
  event ev0(a0: BBS2) severity activity high format "e {}"
  telemetry ch26: U64
  output port po0: K.BBP18
  telemetry ch14: string
  event ev2(a0: U64, a1: M.A11) severity diagnostic format "e {} {}"
  telemetry ch33: K.E7
  telemetry ch25: U8 update on change
  telemetry ch29: I8 update on change
  telemetry ch31: M.S9 update on change
  param prm5: I64 default 1
  telemetry ch30: I8
  product container cont7
  telemetry ch9: U8 update on change
  telemetry ch12: I32
  telemetry ch6: I8
  import M.AaIf28
  telemetry ch8: I16 update on change
  param prm3: I16 default 1
  output port po2: [1] K.BBP18
  event ev4() severity warning low format "e"
  param prm2: F64 default 1
  telemetry ch20: M.S9 update on change
  product container cont4
  telemetry ch1: I32 update on change
  telemetry ch4: M.S9
  product container cont2
  telemetry ch5: U64
  event ev6(a0: M.A5, a1: U16) severity warning low format "e {} {}"
  telemetry ch16: M.A5 update on change
  telemetry ch0: M.A11 update on change
  telemetry ch32: F64
  telemetry ch23: bool update on change
  guarded input port pi3: M.P13
  telemetry ch11: F64
  telemetry ch19: U64 update on change
  telemetry ch28: K.A4 update on change
  state machine instance smi0: M.N.SM21
  product container cont0
  telemetry ch15: M.S1 update on change
  telemetry ch2: K.A4
  async command cmd0(a0: M.S1, a1: U64)
  telemetry ch13: M.A11
  param prm0: U32 default 1
  event ev1() severity diagnostic format "e"
  telemetry ch21: I8
  param prm1: U64 default 1
  product container cont1
  telemetry ch10: U64
  telemetry ch27: K.E7 update on change
  async input port pi5: M.P17
  telemetry ch24: U64
  async input port pi1: [3] K.BBP18
  telemetry ch22: U64 update on change
  telemetry ch17: M.T12 update on change
  telemetry ch18: F64 update on change
  product container cont8
}
}
passive component C31 {
  text event port textEventOut
  param get port prmGetOut
  command recv port cmdIn
  event port eventOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  product request port productRequestOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  product get port productGetOut
  time get port timeGetOut
  product send port productSendOut
  param set port prmSetOut
  product record rec8: I64 array
  output port po7: K.BBP18
  sync command cmd11()
  event ev2(a0: M.N.A10) severity diagnostic format "e {}"
  guarded command cmd24()
  event ev10(a0: M.A11) severity activity high format "e {}"
  sync input port pi8: [1] M.P13
  telemetry ch0: M.A11
  guarded command cmd0()
  event ev15(a0: BBS2) severity diagnostic format "e {}"
  sync command cmd8()
  sync command cmd27(a0: K.A4, a1: U32)
  event ev9() severity diagnostic format "e"
  event ev23(a0: F64, a1: F32) severity warning low format "e {} {}"
  telemetry ch6: I16 update on change
  sync command cmd19(a0: M.A5)
  product record rec3: U8
  guarded command cmd25(a0: K.E7)
  import M.N.If25
  product record rec5: K.A4
  sync command cmd14(a0: U64)
  guarded command cmd10(a0: M.S8)
  sync command cmd33(a0: I32)
  event ev7() severity activity high format "e"
  guarded command cmd1()
  product record rec0: K.A4 array
  guarded command cmd16(a0: string size 32)
  event ev1(a0: K.E7, a1: I64) severity diagnostic format "e {} {}"
  sync command cmd22(a0: BBS2, a1: F64)
  product container cont0
  event ev28(a0: U32) severity warning low format "e {}"
  event ev16(a0: I8) severity warning low format "e {}"
  guarded command cmd15(a0: M.A11)
  telemetry ch4: I16 update on change
  telemetry ch5: I8
  event ev20() severity activity high format "e"
  sync command cmd31(a0: K.E7)
  event ev24() severity warning low format "e"
  telemetry ch2: I64
  param prm0: I16 default 1
  event ev22(a0: M.S1) severity diagnostic format "e {}"
  telemetry ch1: bool
  sync command cmd29(a0: F64)
  output port po0: [2] M.P13
  guarded command cmd23(a0: I64)
  telemetry ch9: F32 update on change
  event ev6(a0: M.T12, a1: M.S1) severity activity high format "e {} {}"
  telemetry ch15: M.S9
  guarded command cmd28(a0: BBS2)
  event ev25(a0: string) severity activity high format "e {}"
  telemetry ch11: M.N.A10
  guarded command cmd30(a0: M.T12, a1: I16)
  telemetry ch13: U32
  output port po3: M.P16
  output port po1: [6] M.P16
  event ev4() severity activity high format "e"
  event ev19(a0: U16, a1: K.E7) severity activity high format "e {} {}"
  event ev26(a0: U64) severity diagnostic format "e {}"
  event ev13() severity warning low format "e"
  telemetry ch8: I32
  guarded command cmd12(a0: bool, a1: K.A4)
  guarded command cmd3()
  event ev3(a0: I64) severity diagnostic format "e {}"
  product record rec1: I32
  event ev8() severity diagnostic format "e"
  sync input port pi6: [2] M.P13
  sync command cmd13(a0: M.T12)
  guarded command cmd20(a0: F64, a1: K.A4)
  event ev5(a0: bool, a1: U64) severity diagnostic format "e {} {}"
  product record rec6: string size 31 array
  event ev30(a0: string size 30, a1: M.S8) severity warning low format "e {} {}"
  event ev31(a0: K.A4, a1: M.S1) severity activity high format "e {} {}"
  product record rec7: M.T12
  sync command cmd32(a0: M.N.A10, a1: M.A11)
  guarded input port pi2: M.P17
  guarded command cmd7(a0: M.N.A10)
  telemetry ch12: M.N.A10
  event ev0(a0: bool) severity warning low format "e {}"
  event ev32() severity activity high format "e"
  sync command cmd6(a0: U32, a1: M.S1)
  guarded command cmd2()
  event ev21(a0: M.T12, a1: F64) severity warning low format "e {} {}"
  telemetry ch10: U8
  guarded command cmd21(a0: M.S9, a1: U16)
  product record rec4: U32
  event ev12(a0: I8, a1: M.S9) severity activity high format "e {} {}"
  telemetry ch7: BBS2 update on change
  telemetry ch3: I32 update on change
  event ev11(a0: U32) severity diagnostic format "e {}"
  telemetry ch16: M.S8 update on change
  event ev29() severity diagnostic format "e"
  param prm1: I8 default 1
  sync command cmd18(a0: M.A5, a1: string size 29)
  sync command cmd17()
  event ev18(a0: M.N.A10) severity warning low format "e {}"
  sync command cmd26()
  sync input port pi4: [3] M.N.P15
  event ev17(a0: K.A4, a1: U8) severity diagnostic format "e {} {}"
  sync command cmd4(a0: M.T12, a1: M.S8)
  event ev27(a0: M.S1, a1: M.S8) severity diagnostic format "e {} {}"
  guarded command cmd9(a0: K.A4, a1: bool)
  product record rec2: string
  guarded command cmd5(a0: U16)
  output port po5: [2] M.P17
  telemetry ch14: M.T12
  event ev14() severity diagnostic format "e"
}
module M {
instance i36: M.C30 base id 0x30000 queue size 10 stack size 1024 priority 5
}
instance i37: M.C30 base id 0x40000 queue size 10 stack size 1024 priority 5
module M {
topology Top44 {
  import M.Top43
  instance M.i36
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
}
}
topology Top46 {
  instance i37
  instance M.N.i40
  instance M.i35
  instance M.i39
  instance K.i42
  instance M.i34
  instance M.i36
  instance i38
  instance M.i41
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    K.i42.po0[0] -> K.i42.pi4
    i37.po2 -> i37.pi1
    M.i39.x3o1 -> M.i41.pi1[0]
    M.N.i40.po7 -> i38.pi3[0]
  }
  connections G1 {
    i37.po0 -> M.i36.pi1[1]
    M.i39.po2 -> M.i41.x3i4
    M.N.i40.po0 -> M.i35.x3i6
    M.i36.po0 -> M.i41.x3i4[0]
    M.i39.x3o2[0] -> M.i36.pi1
    M.N.i40.po5 -> M.i41.x2i1
    i38.po0[0] -> M.i41.x3i8[1]
    M.i39.po0 -> M.i41.pi1[1]
  }
  connections G2 {
    M.i34.po0 -> M.i41.x3i4[0]
    M.i36.po2 -> K.i42.x3i8
    M.i39.x2o0 -> M.i41.x3i6
  }
  connections G3 {
    M.i35.po8[0] -> M.i39.x2i2
    M.i34.po2 -> M.i35.x3i4
    M.i39.po0 -> M.i41.pi1[1]
    M.i41.po2[0] -> M.i41.x3i4
    i38.po2 -> M.i35.x3i4[0]
    M.i41.x3o2 -> i38.pi1
  }
  connections G4 {
    M.i35.po6 -> M.N.i40.pi4
    M.i39.x2o3[0] -> M.i41.x2i1
    M.i41.x2o0 -> M.i39.x3i6[0]
    M.i39.x2o5 -> M.i35.pi4[0]
    M.i35.po1 -> M.i41.x3i4
    M.N.i40.po7 -> M.i39.x2i2
  }
}
