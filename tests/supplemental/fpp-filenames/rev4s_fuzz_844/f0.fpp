module M {
constant c1 = [0, 1, 2, 3, 4]
}
module M {
dictionary struct BBS4 { f0: [3] I32 }
}
module M {
module N {
dictionary array A6 = [5] K.S5
}
}
module M {
dictionary constant c8 = 8
}
module M {
array A9 = [8] M.AaA7
}
module K {
constant c11 = 71
}
module M {
struct S12 { f10: M.N.A6, f5: I64, f25: I8, f13: I64, f6: U64, f29: M.N.S3, f32: M.AaA7, f20: [1] U16, f14: [2] F32, f30: I16, f27: U8, f3: I32, f4: I16, f0: I8, f31: U64, f8: K.S2, f17: [2] I16, f24: I64, f23: F32, f9: F64, f1: U16, f22: I8, f11: I16, f12: F64, f19: U64, f16: M.N.A6, f18: [2] F64, f28: M.BBS4, f2: I32, f26: I32, f7: I8, f21: K.S2, f15: [3] M.N.A6 }
}
module M {
dictionary enum E16 { K0, K1, K2, K3, K4 }
}
module M {
module N {
dictionary constant c17 = 86
}
}
module M {
module N {
dictionary constant c19 = 17
}
}
module M {
dictionary struct S20 { f0: U64, f1: I16 } default { f1 = 1 }
}
port P21(a0: I32)
module M {
state machine SM26 {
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
  initial do { a0, a0 } enter C0
  choice C0 { if g0 enter C1 else enter S2 }
  choice C1 { if g0 do { a0, a0 } enter S0 else do { a0, a0 } enter S7 }
  state S0 { on s6 enter S1
    on s3 if g0 enter S2
    on s2 do { a0 } enter C0
    on s8 if g0 enter S3
    on s5 do { a0 } enter S7 }
  state S1 { on s3 do { a0, a0 } enter S2
    on s4 do { a0, a0 } enter C0
    on s2 enter S2
    on s1 do { a0 }
    on s0 do { a0 } }
  state S2 { on s1 do { a0, a0 } enter S3
    on s4 if g0 enter S1
    on s5 if g0 enter C1
    on s8 do { a0 } enter S6
    on s7 enter S5 }
  state S3 { on s6 enter S4
    on s5 if g0 enter C0
    on s3 enter S3
    on s1 if g0 enter C1 }
  state S4 { on s3 enter S5 }
  state S5 { on s2 enter S6 }
  state S6 { on s8 enter S7 }
  state S7 { on s7 enter S8 }
  state S8 { on s8 enter C0
    on s1 enter S1
    on s2 if g0 do { a0 } enter S5
    initial enter Sub8
    state Sub8 }
}
}
module M {
queued component C31 {
  time get port timeGetOut
  sync product recv port productRecvIn
  command recv port cmdIn
  telemetry port tlmOut
  product get port productGetOut
  command reg port cmdRegOut
  product request port productRequestOut
  text event port textEventOut
  param get port prmGetOut
  product send port productSendOut
  event port eventOut
  command resp port cmdResponseOut
  param set port prmSetOut
  sync input port pi0: [6] P21
  output port po1: [6] P21
  sync input port pi2: [6] P21
  async input port pi3: [1] P21
  output port po4: [3] M.BBP23
  output port po5: M.BBP23
  output port po6: [6] M.BBP23
  output port po7: [6] M.BBP23
  sync input port pi8: [1] M.BBP23
  output port po9: M.P22
  output port po10: [6] M.P22
  async input port pi11: [1] M.P22
  async input port pi12: [3] M.P22
  output port po13: M.BBP23
  sync input port pi14: [2] M.P22
  output port po15: [1] M.BBP23
  sync input port pi16: M.BBP23
  import M.N.If29
  telemetry ch0: U32 id 0x0 update on change
  telemetry ch1: I8
  event ev0(a0: U8) severity diagnostic format "e {}"
  event ev1() severity activity high format "e"
  event ev2() severity activity high format "e"
  event ev3(a0: M.BBT14, a1: M.S20) severity warning low id 0x9 format "e {} {}"
  event ev4(a0: M.E16) severity activity high id 0xC format "e {}"
  event ev5(a0: M.S20) severity diagnostic format "e {}"
  event ev6(a0: M.BBS4, a1: M.BBS4) severity diagnostic id 0x12 format "e {} {}"
  event ev7() severity diagnostic format "e"
  event ev8(a0: I16, a1: K.A15) severity diagnostic format "e {} {}"
  sync command cmd0(a0: K.A15)
  guarded command cmd1(a0: M.BBS4)
  sync command cmd2(a0: F64, a1: M.AaA7)
  guarded command cmd3(a0: U32)
  sync command cmd4()
  sync command cmd5(a0: U32, a1: K.A15)
  param prm0: I16 default 1
  param prm1: I64 default 1 id 0x3
  param prm2: I32 default 1 id 0x6
  param prm3: U64 default 1 id 0x9
  param prm4: I32 default 1
  param prm5: U64 default 1 id 0xF
  param prm6: U64 default 1
  param prm7: U32 default 1 id 0x15
  param prm8: F32 default 1
  product record rec0: K.S5 id 0x0
  product record rec1: K.S5
  product record rec2: I64 array
  product record rec3: M.BBT14 id 0x9
  product record rec4: K.A15 id 0xC
  product record rec5: M.N.S3 array id 0xF
  product record rec6: K.A15
  product record rec7: M.S12
  product record rec8: M.N.A6
  product record rec9: K.S2
  product record rec10: M.S12 id 0x1E
  product record rec11: K.S2 id 0x21
  product record rec12: F64
  product record rec13: I32 id 0x27
  product record rec14: K.S2 array
  product record rec15: I64 id 0x2D
  product record rec16: M.N.A6 id 0x30
  product record rec17: bool
  product record rec18: F64 array id 0x36
  product record rec19: U8
  product record rec20: bool id 0x3C
  product record rec21: M.BBT14 array
  product record rec22: F32 id 0x42
  product record rec23: M.A9 id 0x45
  product record rec24: I8 array
  product record rec25: K.S2 id 0x4B
  product record rec26: I16 id 0x4E
  product record rec27: string id 0x51
  product record rec28: F64
  product record rec29: U32
  product record rec30: M.N.A6 array id 0x5A
  product record rec31: U32
  product record rec32: U32
  product container cont0
  product container cont1
  product container cont2
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10
  product container cont11
  internal port ip0(a0: K.A15)
  state machine instance smi0: M.N.SM24
}
}
instance i34: M.C31 base id 0x20000 queue size 10
module K {
instance i38: M.C32 base id 0x60000 queue size 10
}
instance i40: M.C31 base id 0x80000 queue size 10
module M {
instance i42: M.C32 base id 0xA0000 queue size 10
}
module M {
instance i43: M.C32 base id 0xB0000 queue size 10
}
module K {
instance i49: AaC30 base id 0x110000 queue size 10
}
module M {
instance i58: M.C31 base id 0x1A0000 queue size 10
}
instance i62: AaC30 base id 0x1E0000 queue size 10
module M {
instance i66: AaC30 base id 0x220000 queue size 10
}
