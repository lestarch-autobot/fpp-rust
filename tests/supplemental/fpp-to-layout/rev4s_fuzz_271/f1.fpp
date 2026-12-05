module K {
instance i63: M.C33 base id 0x1B0000
}
module M {
instance i38: M.N.C32 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module M {
instance i40: M.C35 base id 0x40000 queue size 10
}
module M {
module N {
port P24()
}
}
module K {
dictionary array A20 = [2] K.T10
}
module K {
dictionary array A18 = [7] U16
}
module K {
instance i61: M.C34 base id 0x190000
}
module M {
dictionary enum E1 { K0, K1, K2, K3, K4, K5, K6 }
}
instance i65: M.C36 base id 0x1D0000 queue size 10
module M {
state machine SM27 {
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
  initial enter S0
  choice C0 { if g0 enter C1 else enter C4 }
  choice C1 { if g0 enter C2 else do { a1, a0 } enter C2 }
  choice C2 { if g0 enter C3 else enter S0 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 enter C5 else enter C8 }
  choice C5 { if g0 do { a2 } enter C6 else enter C8 }
  choice C6 { if g0 do { a1, a1 } enter C7 else enter S1 }
  choice C7 { if g0 do { a1 } enter C8 else enter C8 }
  choice C8 { if g0 enter S0 else do { a0 } enter S0 }
  state S0 { on s0 enter S1
    on s14 if g0 enter C2
    on s1 enter C5
    on s13 enter S0
    on s12 if g0 enter S2
    on s7 enter C0 }
  state S1 { on s15 do { a2 } enter S2
    on s1 enter S1 }
  state S2 { on s0 enter C0 }
}
}
module M {
module N {
instance i69: M.C35 base id 0x210000 queue size 10
}
}
module M {
module N {
instance i66: M.C33 base id 0x1E0000
}
}
module M {
dictionary constant c12 = 7
}
module M {
instance i41: M.C33 base id 0x50000
}
