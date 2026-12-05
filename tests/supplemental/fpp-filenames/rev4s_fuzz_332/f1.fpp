module M {
dictionary struct S7 { f29: F64, f31: U8, f30: U16, f16: U8, f3: K.S2, f17: I32, f24: U8, f15: K.S1, f12: I32, f7: M.E4, f22: K.S1, f25: [2] U32, f27: F32, f28: F64, f21: [1] K.S2, f4: I8, f13: I8, f8: I32, f32: I32, f20: I16, f14: [1] K.S2, f2: I64, f26: F64, f1: F64, f23: I16, f10: I8, f5: K.S2, f6: K.S1, f9: M.S3, f18: I8, f0: [1] U32, f19: I64, f11: K.S2 }
}
module M {
port P20(a0: T8, a1: bool)
}
module M {
module N {
port P24()
}
}
module M {
state machine SM26 {
  action a0
  action a1
  guard g0
  signal s0
  signal s1
  initial do { a0 } enter S0
  state S0 { on s0 enter S1 }
  state S1 { on s0 enter S2
    initial enter Sub1
    state Sub1 }
  state S2 { on s0 enter S3 }
  state S3 { on s1 enter S4 }
  state S4 { on s0 enter S3
    on s1 enter S2 }
}
}
module M {
state machine SM27 {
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
  signal s17
  signal s18
  signal s19
  signal s20
  signal s21
  signal s22
  signal s23
  signal s24
  signal s25
  signal s26
  signal s27
  signal s28
  signal s29
  signal s30
  signal s31
  signal s32
  initial do { a1 } enter S0
  choice C0 { if g1 do { a1, a1 } enter C1 else enter S2 }
  choice C1 { if g1 enter C2 else enter S2 }
  choice C2 { if g1 enter C3 else enter C3 }
  choice C3 { if g1 enter C4 else do { a1, a0 } enter S8 }
  choice C4 { if g1 enter S0 else enter S6 }
  state S0 { on s26 do { a0, a1 } enter S1
    on s17 enter C0
    on s12 do { a0 } enter S1
    on s29 enter S8
    on s9 enter S2
    on s0 if g1 enter S1 }
  state S1 { on s8 enter S2 }
  state S2 { on s7 enter S3 }
  state S3 { on s9 do { a0, a1 } enter S4
    on s20 if g0 enter S5 }
  state S4 { on s20 enter S5 }
  state S5 { on s32 enter S6 }
  state S6 { on s11 enter S7
    on s24 do { a1 }
    on s0 do { a1 }
    on s27 do { a1 } enter S1
    on s32 do { a1, a1 } enter S2
    on s10 enter S2 }
  state S7 { on s26 enter S8
    on s29 if g0 do { a1, a1 } enter C4 }
  state S8 { on s15 enter C0 }
}
}
queued component BBC29 {
  param get port prmGetOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  product request port productRequestOut
  param set port prmSetOut
  time get port timeGetOut
  event port eventOut
  product send port productSendOut
  command recv port cmdIn
  telemetry port tlmOut
  product get port productGetOut
  text event port textEventOut
  output port po0: P21
  sync input port pi1: [3] M.N.P24
  sync input port pi2: M.P20
  sync input port pi3: K.BBP25
  output port po4: M.N.P23
  sync input port pi5: M.P22
  guarded input port pi6: [1] K.BBP25
  output port po7: K.BBP25
  output port po8: [3] K.BBP25
  output port po9: M.P20
  sync input port pi10: [6] M.N.P23
  guarded input port pi11: [1] K.BBP25
  async input port pi12: K.BBP25
  async input port pi13: [3] M.N.P23
  output port po14: [1] P21
  output port po15: [1] P21
  output port po16: [3] M.P22
  telemetry ch0: I64 update on change
  sync command cmd0(a0: M.S16, a1: U16)
  sync command cmd1()
  guarded command cmd2(a0: K.S2)
  sync command cmd3(a0: I32)
  sync command cmd4()
  sync command cmd5(a0: F32, a1: M.S3)
  sync command cmd6()
  sync command cmd7(a0: S9)
  guarded command cmd8(a0: U16, a1: U64)
  sync command cmd9()
  guarded command cmd10()
  sync command cmd11()
  sync command cmd12(a0: M.S16)
  guarded command cmd13()
  sync command cmd14()
  async command cmd15(a0: S9)
  guarded command cmd16(a0: I8)
  guarded command cmd17()
  guarded command cmd18(a0: M.S10)
  async command cmd19(a0: M.E4)
  guarded command cmd20()
  async command cmd21(a0: I32, a1: U16)
  sync command cmd22(a0: F32)
  guarded command cmd23()
  guarded command cmd24(a0: M.S16)
  async command cmd25()
  guarded command cmd26(a0: M.E4, a1: I8)
  async command cmd27()
  guarded command cmd28()
  async command cmd29(a0: S9)
  guarded command cmd30(a0: A15, a1: K.S2)
  guarded command cmd31(a0: F64)
  async command cmd32(a0: M.S7, a1: I16)
  param prm0: U64 default 1 id 0x0
  param prm1: I8 default 1
  param prm2: F32 default 1
  param prm3: U16 default 1 id 0x9
  param prm4: U32 default 1
  param prm5: I16 default 1
  param prm6: F64 default 1
  product record rec0: U16 id 0x0
  product container cont0 id 0x0
  internal port ip0()
  internal port ip1(a0: string, a1: AaS17)
  internal port ip2(a0: S9, a1: M.S10)
  internal port ip3()
  internal port ip4(a0: M.S3, a1: I8)
  internal port ip5(a0: K.E11)
  internal port ip6()
  internal port ip7(a0: M.S16, a1: AaS17)
  internal port ip8(a0: K.S18, a1: M.E4)
  state machine instance smi0: M.SM27
  state machine instance smi1: M.SM27
}
instance i36: M.C33 base id 0x20000
instance i37: BBC29 base id 0x30000 queue size 10
module M {
instance i38: M.C32 base id 0x40000
}
module M {
module N {
instance i42: C31 base id 0x80000 queue size 10
}
}
module M {
module N {
instance Aai48: C30 base id 0xE0000
}
}
module M {
module N {
instance BBi51: BBC29 base id 0x110000 queue size 10
}
}
instance i59: M.C34 base id 0x190000 queue size 10
module M {
module N {
instance i61: C30 base id 0x1B0000
}
}
module M {
instance i62: C30 base id 0x1C0000
}
module M {
module N {
instance i63: BBC29 base id 0x1D0000 queue size 10
}
}
module M {
instance i66: C30 base id 0x200000
}
module M {
instance i67: C31 base id 0x210000 queue size 10
}
