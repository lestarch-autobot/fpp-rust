module M {
dictionary array AaA1 = [1] U32
}
module M {
port P4()
}
module M {
state machine SM5 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  signal s1
  initial enter S0
  state S0 { on s1 do { a1 } enter S1
    initial enter Sub0
    state Sub0 }
  state S1 { on s0 enter S2 }
  state S2 { on s1 do { a1, a1 } enter S3
    on s0 enter S2 }
  state S3 { on s1 enter S4 }
  state S4 { on s1 if g0 enter S3
    on s0 do { a1 } }
}
}
module M {
state machine SM8 {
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
  initial enter S0
  choice C0 { if g1 enter S0 else enter S0 }
  state S0 { on s0 enter S1 }
  state S1 { on s2 enter S2
    on s0 do { a1 }
    on s4 if g1 enter S1
    on s5 do { a1 }
    on s6 enter S0
    on s1 do { a0 } }
  state S2 { on s5 do { a1 } enter S3 }
  state S3 { on s2 enter S4
    on s5 enter S3
    on s6 enter S1 }
  state S4 { on s1 do { a1, a1 } enter C0
    on s6 if g1 enter S2
    initial enter Sub4
    state Sub4 }
}
}
module M {
module N {
interface If10 {
  guarded input port x0i0: [6] M.P4
  output port x0o1: M.P4
}
}
}
module M {
module N {
active component C13 {
  param get port prmGetOut
  sync product recv port productRecvIn
  event port eventOut
  product get port productGetOut
  command recv port cmdIn
  time get port timeGetOut
  param set port prmSetOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  product send port productSendOut
  text event port textEventOut
  command reg port cmdRegOut
  product request port productRequestOut
  sync input port pi0: [1] M.P4
  output port po1: [3] M.P4
  output port po2: M.P4
  sync input port pi3: [2] M.P4
  output port po4: [6] M.P4
  import If11
  async command NOP
  telemetry ch0: M.AaA1 id 0x0 update on change
  telemetry ch1: U8
  telemetry ch2: U16 id 0x6 update on change
  telemetry ch3: M.AaA1 id 0x9 update on change
  telemetry ch4: U8 id 0xC update on change
  event ev0() severity activity high id 0x0 format "e"
  event ev1() severity diagnostic id 0x3 format "e"
  event ev2(a0: U16) severity activity high format "e {}"
  event ev3(a0: F64) severity activity high format "e {}"
  event ev4() severity warning low id 0xC format "e"
  event ev5(a0: M.A3) severity warning low id 0xF format "e {}"
  event ev6(a0: M.AaA1, a1: F32) severity diagnostic format "e {} {}"
  event ev7(a0: M.A3, a1: I32) severity diagnostic id 0x15 format "e {} {}"
  event ev8(a0: M.AaA1) severity activity high id 0x18 format "e {}"
  event ev9() severity diagnostic format "e"
  event ev10(a0: M.AaA2, a1: M.AaA2) severity activity high format "e {} {}"
  event ev11(a0: I8) severity activity high id 0x21 format "e {}"
  event ev12(a0: M.AaA1) severity diagnostic id 0x24 format "e {}"
  event ev13() severity activity high id 0x27 format "e"
  event ev14() severity warning low format "e"
  event ev15(a0: M.A3) severity warning low format "e {}"
  event ev16(a0: M.A3, a1: F32) severity warning low id 0x30 format "e {} {}"
  async command cmd0(a0: M.AaA1)
  async command cmd1()
  sync command cmd2(a0: I32, a1: U32)
  sync command cmd3(a0: M.AaA1)
  param prm0: U16 default 1 id 0x0
  param prm1: F64 default 1
  param prm2: F32 default 1 id 0x6
  param prm3: U8 default 1
  param prm4: U64 default 1
  param prm5: U32 default 1 id 0xF
  param prm6: I64 default 1
  param prm7: I16 default 1 id 0x15
  param prm8: U64 default 1 id 0x18
  param prm9: F32 default 1 id 0x1B
  param prm10: I16 default 1 id 0x1E
  param prm11: I64 default 1
  param prm12: I32 default 1
  param prm13: I8 default 1 id 0x27
  param prm14: U16 default 1
  param prm15: U16 default 1
  param prm16: I16 default 1 id 0x30
  param prm17: U8 default 1
  param prm18: F32 default 1
  param prm19: I32 default 1
  param prm20: I64 default 1 id 0x3C
  param prm21: U32 default 1 id 0x3F
  param prm22: F64 default 1
  param prm23: I8 default 1
  param prm24: I8 default 1
  param prm25: F32 default 1 id 0x4B
  param prm26: U64 default 1 id 0x4E
  param prm27: F64 default 1
  param prm28: I64 default 1
  param prm29: I16 default 1 id 0x57
  param prm30: U32 default 1 id 0x5A
  param prm31: F32 default 1 id 0x5D
  param prm32: I64 default 1
  param prm33: I16 default 1
  product record rec0: U8
  product record rec1: M.AaA1 id 0x3
  product record rec2: M.AaA1
  product record rec3: M.AaA2 id 0x9
  product record rec4: M.AaA2 array
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5 id 0xF
  internal port ip0(a0: M.A3)
  state machine instance smi0: SM6
}
}
}
module M {
instance i14: M.N.C13 base id 0x10000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance Aai16: K.C12 base id 0x30000 queue size 10
}
}
module M {
instance i17: M.N.i17 base id 0x40000 queue size 10 stack size 1024 priority 5
}
interface If11 {
  output port x1o0: [6] M.P4
  guarded input port x1i1: M.P4
  sync input port x1i2: M.P4
  output port x1o3: [1] M.P4
  output port x1o4: M.P4
  output port x1o5: [1] M.P4
  sync input port x1i6: [3] M.P4
  guarded input port x1i7: [3] M.P4
  output port x1o8: [3] M.P4
  import M.N.If10
}
module M {
instance i20: M.N.C13 base id 0x70000 queue size 10 stack size 1024 priority 5
}
module M {
instance i21: K.C12 base id 0x80000 queue size 10
}
module K {
instance i22: M.N.C13 base id 0x90000 queue size 10 stack size 1024 priority 5
}
module K {
instance i23: M.N.C13 base id 0xA0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i24: M.N.C13 base id 0xB0000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i25: K.C12 base id 0xC0000 queue size 10
}
}
topology Top26 {
  instance K.i22
  instance M.i17
  instance M.i24
  instance M.i14
  instance K.i18
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  event connections instance Fx.evLog { M.i24, M.i14, K.i22, M.i17, K.i18 }
  telemetry connections instance Fx.tlmDb { M.i24, K.i18, M.i17, M.i14, K.i22 }
  connections G0 {
    K.i18.x1o3[0] -> K.i22.x1i2
    K.i18.x0o1[0] -> K.i18.x1i7
    M.i14.po4 -> M.i17.x0i0[2]
    M.i17.po1 -> K.i18.x0i0
    M.i24.x1o4[0] -> M.i14.x1i7[1]
    K.i18.po1[0] -> M.i17.x0i0
    M.i24.x1o3 -> K.i22.x1i1[0]
  }
  connections G1 {
    M.i17.po2[0] -> K.i22.x1i1
    K.i22.x1o5[0] -> M.i17.x0i0[5]
    M.i17.po4 -> K.i22.pi3
    M.i14.x0o1 -> M.i14.x1i1[0]
    M.i24.x1o0 -> K.i22.pi0[0]
    K.i22.po1 -> M.i24.x1i2
    M.i14.po4[1] -> K.i22.x0i0
    M.i24.po1 -> M.i17.x1i1
    K.i18.x1o5[0] -> M.i24.x1i6[0]
  }
  connections G2 {
    M.i24.x1o5 -> K.i22.x1i2
    K.i22.x0o1[0] -> K.i22.x1i1
    M.i17.po1[1] -> M.i14.x0i0
    M.i14.po1 -> K.i18.x1i1
  }
  connections G3 {
    K.i22.po1 -> K.i22.x1i1
    K.i18.po1 -> M.i14.pi3
  }
  connections G4 {
    M.i14.po1 -> M.i17.x1i7[0]
    K.i22.x1o0[0] -> M.i17.pi0
    M.i24.x0o1 -> M.i14.x1i1
    M.i24.po4[0] -> M.i14.x0i0
    M.i17.po1[2] -> M.i14.pi0
  }
}
