module M {
module N {
state machine SM14 {
  action a0
  guard g0
  signal s0
  signal s1
  initial do { a0 } enter S0
  choice C0 { if g0 enter S0 else do { a0 } enter S5 }
  state S0 { on s1 enter S1
    initial enter Sub0
    state Sub0 }
  guard g0
  state S1 { on s0 enter S2
    on s1 do { a0, a0 } enter C0 }
  state S2 { on s0 do { a0, a0 } enter S3 }
  state S3 { on s1 do { a0, a0 } enter S4
    initial enter Sub3
    state Sub3 }
  state S4 { on s0 enter S5
    on s1 enter S0 }
  state S5 { on s0 do { a0, a0 } enter C0 }
}
}
}
