module M {
enum E5: U8 { K0 }
}
module M {
dictionary constant c6 = 7
}
module M {
type T10 = I32
}
state machine BBSM17 {
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  initial enter S0
  choice C0 { if g0 enter C1 else enter C1 }
  choice C1 { if g0 enter S0 else enter S2 }
  state S0 { on s2 enter S1
    on s0 enter C0
    on s1 enter C0
    on s4 enter S3
    on s5 if g0 enter S1 }
  state S1 { on s2 enter S2
    on s3 enter S0
    on s5 if g0 enter S2
    on s4 enter C1 }
  state S2 { on s0 enter S3
    on s2 enter S1 }
  state S3 { on s3 enter S4
    on s2 if g0 enter C1
    on s4 if g0 enter S0
    on s5 enter S3
    on s1 if g0 enter S0
    on s0 if g0 enter S1 }
  state S4 { on s0 enter S5 }
  state S5 { on s1 enter C0
    on s5 if g0 enter S4 }
}
module K {
instance i38: C26 base id 0xB0000 queue size 10 stack size 1024 priority 5
}
instance BBi49: M.C25 base id 0x160000 queue size 10 stack size 1024 priority 5
