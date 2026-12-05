module K {
dictionary enum E8: U8 { K0, K1, K2, K3, K4, K5 }
}
module M {
module N {
port P13(a0: M.S2, ref a1: I8, a2: I16)
}
}
module M {
state machine SM16 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  initial enter S0
  choice C0 { if g1 enter C1 else enter C1 }
  choice C1 { if g1 enter C2 else enter C4 }
  choice C2 { if g1 enter C3 else enter S14 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 enter S0 else enter S11 }
  state S0 { on s3 enter S1 }
  state S1 { on s0 enter S2
    on s2 enter C0 }
  state S2 { on s3 enter S3
    on s2 if g0 enter C3
    initial enter Sub2
    state Sub2 }
  state S3 { on s1 enter S4 }
  state S4 { on s3 enter S5 }
  state S5 { on s0 enter S6 }
  state S6 { on s1 enter S7
    on s0 if g1 enter S12 }
  state S7 { on s1 enter S8
    on s2 enter S11
    on s3 enter S3
    on s0 enter S9 }
  state S8 { on s0 enter S9
    on s1 enter C4 }
  state S9 { on s1 enter S10
    on s2 if g0 enter S3
    on s0 enter S5 }
  state S10 { on s2 enter S11
    on s3 enter C1 }
  state S11 { on s2 enter S12
    on s3 if g1 enter S4
    on s0 enter C3
    on s1 if g0 enter S8 }
  state S12 { on s3 enter S13
    on s0 enter S2 }
  state S13 { on s3 enter S14
    on s0 if g0 enter S1 }
  state S14 { on s3 enter S15 }
  state S15 { on s3 enter S16 }
  state S16 { on s0 enter C0
    on s2 if g1 enter S5
    on s1 enter S3 }
}
}
module K {
state machine SM17 {
  action a0
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial do { a0 } enter S0
  choice C0 { if g1 enter S0 else enter S2 }
  state S0 { on s3 enter S1
    on s4 if g0 enter S2
    on s1 enter S3
    on s2 enter S0
    on s0 enter S1 }
  state S1 { on s4 enter S2
    on s0 if g0 enter S3
    on s3 do { a0 } enter C0 }
  state S2 { on s2 enter S3 }
  state S3 { on s2 do { a0, a0 } enter S4
    on s0 do { a0 } }
  state S4 { on s3 enter S5
    on s1 do { a0 }
    on s0 do { a0, a0 } enter C0
    on s4 enter S2
    on s2 do { a0, a0 } enter C0 }
  state S5 { on s2 do { a0, a0 } enter C0 }
}
}
module M {
instance i26: C24 base id 0x20000 queue size 10
}
instance i31: K.C23 base id 0x70000 queue size 10 stack size 1024 priority 5
module M {
instance i32: C22 base id 0x80000
}
module M {
instance i33: C24 base id 0x90000 queue size 10
}
