module M {
module N {
constant c1 = { m0 = true, m4 = "s", m1 = 1, m2 = "s", m3 = true, m5 = 2.5 }
}
}
module K {
dictionary type T6 = I32
}
type T7 = F64
dictionary struct S8 { f2: I32, f4: I64, f0: U64, f1: I64, f3: T7 }
module M {
constant c9 = 15
}
port P13(ref a0: F64, a1: S8)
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
  initial enter S0
  choice C0 { if g0 enter C1 else enter S2 }
  choice C1 { if g0 enter C2 else do { a2 } enter S1 }
  choice C2 { if g0 do { a2 } enter C3 else enter S0 }
  choice C3 { if g0 enter C4 else do { a0, a0 } enter S4 }
  choice C4 { if g0 do { a0, a2 } enter C5 else enter S0 }
  choice C5 { if g0 enter C6 else enter C7 }
  choice C6 { if g0 enter C7 else enter S0 }
  choice C7 { if g0 enter C8 else do { a1 } enter S1 }
  choice C8 { if g0 enter S0 else enter S1 }
  state S0 { on s3 do { a0, a2 } enter S1
    on s0 do { a0 }
    on s2 do { a2 }
    initial enter Sub0
    state Sub0 }
  state S1 { on s4 enter S2 }
  state S2 { on s0 enter S3
    on s2 do { a2 } }
  state S3 { on s2 enter S4 }
  state S4 { on s1 enter C0
    on s2 enter C4 }
}
}
instance i20: M.N.C18 base id 0x10000
module M {
instance Aai23: M.N.C18 base id 0x40000
}
