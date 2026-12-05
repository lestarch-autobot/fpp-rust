module M {
port P8(a0: M.E7)
}
port P10(a0: M.E7)
module M {
port P11(a0: U64)
}
module M {
state machine SM15 {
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
  initial enter S0
  choice C0 { if g0 do { a2, a2 } enter C1 else enter S1 }
  choice C1 { if g0 enter C2 else do { a2 } enter C2 }
  choice C2 { if g0 do { a1 } enter C3 else enter S0 }
  choice C3 { if g0 enter C4 else do { a2 } enter C4 }
  choice C4 { if g0 enter S0 else do { a2, a1 } enter S1 }
  state S0 { on s4 enter S1
    on s2 enter S1
    on s3 enter C1
    on s1 do { a2 } enter C2
    on s8 if g0 enter C0 }
  state S1 { on s8 do { a2, a2 } enter S2 }
  state S2 { on s7 enter S3 }
  state S3 { on s4 do { a0 } enter C0
    on s8 do { a2, a2 } enter S3
    on s0 enter S3
    on s1 if g0 enter S0 }
}
}
module M {
module N {
instance i30: M.BBC24 base id 0x60000 queue size 10
}
}
