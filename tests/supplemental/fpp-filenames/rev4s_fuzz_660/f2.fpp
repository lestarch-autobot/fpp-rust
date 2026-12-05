module M {
dictionary type T2 = M.N.S1
}
dictionary type T3 = M.N.S1
module M {
module N {
constant c6 = true
}
}
module M {
dictionary struct S8 { f4: I32, f3: U64, f1: U8, f0: [1] M.N.S7, f2: M.T2 }
}
module M {
constant c9 = [0, 1, 2]
}
module M {
array A10 = [8] M.N.S7
}
enum E13 { K0, K1, K2, K3, K4 }
module M {
dictionary type T14 = M.T2
}
module M {
struct S17 { f0: I16 } default { f0 = 4 }
}
module K {
struct S22 { f2: I8, f1: I32, f4: I16, f0: M.T2, f3: I64 }
}
module M {
constant c24 = { m0 = 2.5, m1 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 } }
}
module M {
module N {
state machine SM27 {
  action a0
  guard g0
  signal s0
  initial enter S0
  choice C0 { if g0 enter C1 else enter C5 }
  choice C1 { if g0 enter C2 else do { a0 } enter C3 }
  choice C2 { if g0 enter C3 else enter S3 }
  choice C3 { if g0 enter C4 else do { a0 } enter C4 }
  choice C4 { if g0 enter C5 else enter S4 }
  choice C5 { if g0 do { a0, a0 } enter S0 else enter S1 }
  state S0 { on s0 do { a0, a0 } enter S1 }
  state S1 { on s0 do { a0, a0 } enter S2 }
  state S2 { on s0 enter S3
    initial enter Sub2
    state Sub2 }
  state S3 { on s0 enter S4
    initial enter Sub3
    state Sub3 }
  state S4 { on s0 enter S5 }
  state S5 { on s0 enter C0 }
}
}
}
module M {
interface If29 {
  guarded input port x0i0: [6] M.P25
}
}
interface If32 {
  output port x3o0: [1] M.P26
  output port x3o1: [2] M.P25
  output port x3o2: [2] M.P26
  guarded input port x3i3: [3] M.P25
  output port x3o4: M.P26
  import M.If30
}
module M {
instance i36: M.N.C35 base id 0x10000 queue size 10 stack size 1024 priority 5
}
