module M {
module N {
dictionary array A6 = [1] M.N.S4
}
}
module M {
dictionary array A7 = [1] M.N.S4
}
module M {
type T12 = U16
}
module M {
port P20(a0: F64, a1: string, a2: I32)
}
module M {
state machine SM22 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  initial enter S0
  choice C0 { if g0 enter C1 else enter S0 }
  choice C1 { if g0 enter C2 else enter C6 }
  choice C2 { if g0 enter C3 else enter S3 }
  choice C3 { if g1 enter C4 else enter C4 }
  choice C4 { if g0 enter C5 else enter S2 }
  choice C5 { if g1 enter C6 else enter C7 }
  choice C6 { if g0 enter C7 else enter S2 }
  choice C7 { if g0 enter C8 else enter S0 }
  choice C8 { if g1 enter S0 else enter S1 }
  state S0 { on s2 enter S1
    on s5 if g0 enter S0
    on s0 if g0 enter S3
    on s3 if g0 enter C7 }
  state S1 { on s2 enter S2
    on s0 if g1 enter S1
    on s3 enter C8 }
  state S2 { on s1 enter S3
    on s4 enter S3
    on s3 if g1 enter S3
    on s2 enter C7
    on s5 enter S2 }
  state S3 { on s1 enter C0
    on s2 if g0 enter S3
    on s3 enter C2 }
}
}
module M {
instance i35: M.N.BBC27 base id 0x80000 queue size 10
}
