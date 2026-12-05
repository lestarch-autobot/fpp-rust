module K {
dictionary struct S10 { f3: F64, f1: I32, f0: string size 22, f2: M.E9, f4: U16 }
}
module M {
module N {
state machine SM18 {
  action a0
  action a1
  action a2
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
  initial enter S0
  state S0 { on s6 do { a0 }
    on s5 if g0 enter S0
    on s7 do { a2, a1 } enter S0 }
}
}
}
module K {
state machine SM20 {
  action a0
  action a1
  action a2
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
  signal s33
  initial enter S0
  choice C0 { if g0 enter S0 else do { a2 } enter S0 }
  state S0 { on s28 do { a1 } enter S1
    on s17 enter C0
    on s33 do { a1 }
    on s31 enter S4 }
  state S1 { on s13 enter S2
    on s29 enter C0
    on s0 if g0 do { a0, a2 } enter S2
    on s14 if g0 do { a2, a2 } enter C0
    on s19 enter S2 }
  state S2 { on s6 enter S3
    on s0 do { a0 } enter S3
    on s13 enter C0
    on s1 do { a0 } enter S3
    on s30 enter C0
    initial enter Sub2
    state Sub2 }
  state S3 { on s24 enter S4 }
  state S4 { on s1 do { a1 } enter C0 }
}
}
module K {
interface If23 {
  output port x2o0: M.P15
  output port x2o1: M.P13
  sync input port x2i2: [3] M.P13
  sync input port x2i3: [6] P14
  guarded input port x2i4: [6] P14
  sync input port x2i5: M.P13
  sync input port x2i6: P14
  guarded input port x2i7: [6] M.P15
  guarded input port x2i8: P14
}
}
interface If25 {
  guarded input port x4i0: [1] P14
  sync input port x4i1: [1] M.P15
  sync input port x4i2: [6] M.P13
  output port x4o3: M.P15
  sync input port x4i4: [3] M.P13
  guarded input port x4i5: [2] M.P15
  guarded input port x4i6: [6] P14
  output port x4o7: [3] M.P13
  output port x4o8: [2] M.P13
  sync input port x4i9: [2] M.P15
  output port x4o10: [2] M.P15
  sync input port x4i11: M.P15
  output port x4o12: M.P13
  guarded input port x4i13: [2] M.P15
  guarded input port x4i14: [1] M.P13
  guarded input port x4i15: [2] M.P13
  guarded input port x4i16: [2] P14
  import K.If21
}
module M {
module N {
instance i28: M.N.C26 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
module K {
instance i31: M.N.C26 base id 0x40000 queue size 10 stack size 1024 priority 5
}
