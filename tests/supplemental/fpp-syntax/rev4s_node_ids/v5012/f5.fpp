dictionary type T5 = M.BBS3
module M {
instance i42: K.C34 base id 0x40000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
type T13 = string
}
}
module M {
module N {
state machine SM30 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter C0
  choice C0 { if g0 enter S0 else enter S2 }
  state S0 { on s1 enter S1 }
  state S1 { on s4 enter S2
    on s0 enter C0
    on s2 if g0 enter C0
    on s3 enter S3 }
  state S2 { on s1 enter S3
    on s3 enter S0
    on s0 enter S4
    on s4 if g1 enter S3
    on s2 enter S1 }
  state S3 { on s3 enter S4 }
  state S4 { on s4 enter C0
    on s3 enter S3
    on s0 if g1 enter S3
    on s1 enter S1 }
}
}
}
port P27(a0: F64, a1: M.T1)
