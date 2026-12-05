dictionary struct S4 { f0: [3] M.S2 }
module M {
struct S13 { f4: [3] I8, f6: AaT12, f7: U16, f3: I8, f5: [1] E9, f8: [1] U8, f2: I64, f1: [1] S8, f0: E9 }
}
struct S15 { f29: I16, f3: [3] U64, f9: I8, f28: F32, f1: I16, f25: F32, f19: F64, f32: [3] I64, f2: U64, f20: U8, f4: I16, f31: U64, f5: M.S2, f23: M.S2, f7: F32, f17: M.S13, f26: A14, f30: M.S2, f16: E9, f21: I8, f11: F64, f27: U32, f10: bool, f12: [1] U32, f24: I8, f14: I16, f0: U64, f15: K.S3, f6: F64, f13: U64, f22: [3] I32, f8: U64, f18: I64 }
module M {
state machine SM20 {
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  initial enter S0
  state S0 { on s2 enter S1
    on s3 enter S1
    on s1 enter S10 }
  state S1 { on s0 enter S2
    on s1 enter S4
    on s3 enter S1 }
  state S2 { on s3 enter S3
    on s1 if g0 enter S14 }
  state S3 { on s2 enter S4
    on s3 enter S8
    on s0 enter S2 }
  state S4 { on s0 enter S5
    on s1 if g0 enter S12
    initial enter Sub4
    state Sub4 }
  state S5 { on s3 enter S6
    on s2 enter S1
    on s1 enter S15
    on s0 enter S13 }
  state S6 { on s3 enter S7
    on s2 enter S1
    on s0 if g0 enter S4
    on s1 enter S10 }
  state S7 { on s2 enter S8
    on s0 enter S6 }
  state S8 { on s1 enter S9
    on s3 enter S12
    on s2 if g0 enter S11 }
  state S9 { on s0 enter S10
    on s2 enter S7
    on s1 enter S6
    initial enter Sub9
    state Sub9 }
  state S10 { on s3 enter S11
    on s1 enter S5
    on s0 if g0 enter S11 }
  state S11 { on s0 enter S12
    on s3 if g0 enter S10 }
  state S12 { on s2 enter S13
    on s0 enter S2
    on s1 if g0 enter S14
    on s3 enter S9 }
  state S13 { on s2 enter S14
    on s0 enter S11
    on s3 enter S15
    initial enter Sub13
    state Sub13 }
  state S14 { on s3 enter S15 }
  state S15 { on s2 enter S16 }
  state S16 { on s3 enter S1
    on s2 enter S0
    on s1 if g0 enter S16 }
}
}
module M {
state machine SM24 {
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
  initial enter S0
  choice C0 { if g1 do { a0 } enter S0 else enter S5 }
  state S0 { on s3 enter S1
    on s0 if g1 do { a1 } enter C0
    on s7 do { a0 }
    on s6 if g0 enter S2
    on s2 enter C0 }
  state S1 { on s1 enter S2
    on s7 enter C0
    on s2 if g1 do { a1, a1 } enter S11
    on s3 enter C0
    on s4 enter C0 }
  state S2 { on s2 enter S3
    on s1 enter S3 }
  state S3 { on s3 do { a1, a0 } enter S4
    on s2 do { a1, a0 } enter S0
    initial enter Sub3
    state Sub3 }
  state S4 { on s5 enter S5
    on s7 if g1 do { a0, a0 } enter C0
    on s3 do { a0, a1 } enter C0
    on s0 enter S3
    on s6 do { a0, a1 } enter C0 }
  state S5 { on s5 do { a1 } enter S6
    on s3 do { a1 }
    on s6 do { a1, a1 } enter S8
    on s0 enter S5
    on s2 enter S1 }
  state S6 { on s5 enter S7
    on s0 if g1 enter C0
    on s4 if g1 enter C0
    on s8 if g1 enter C0
    on s2 if g1 do { a0 } enter S8 }
  state S7 { on s3 enter S8 }
  state S8 { on s2 do { a0 } enter S9 }
  state S9 { on s6 enter S10
    on s0 do { a1 }
    on s3 if g0 do { a0 } enter C0
    on s1 if g1 enter S2
    on s7 do { a0 } enter C0
    on s8 do { a0, a0 } enter S7 }
  state S10 { on s4 do { a1, a1 } enter S11
    on s3 do { a1, a1 } enter S2 }
  state S11 { on s6 enter C0 }
}
}
module M {
instance i30: C25 base id 0x50000 queue size 10 stack size 1024 priority 5
}
instance i34: C25 base id 0x90000 queue size 10 stack size 1024 priority 5
module M {
instance i35: C25 base id 0xA0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i37: C25 base id 0xC0000 queue size 10 stack size 1024 priority 5
}
