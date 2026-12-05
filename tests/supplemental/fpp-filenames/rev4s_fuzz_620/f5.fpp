interface AaIf21 {
  guarded input port x1i0: [6] M.N.P17
  import M.N.If20
}
module M {
module N {
constant c11 = [0, 1, 2]
}
}
module M {
module N {
interface If20 {
  output port x0o0: M.N.P17
  sync input port x0i1: [6] M.N.P17
  sync input port x0i2: [3] M.N.P17
  guarded input port x0i3: [2] M.N.P17
  guarded input port x0i4: [6] M.N.P17
  guarded input port x0i5: M.N.P17
  output port x0o6: M.N.P17
}
}
}
module M {
dictionary struct S12 { f1: U32, f2: I32, f0: F64 }
}
module M {
constant c5 = 1
}
module M {
module N {
state machine SM19 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  initial do { a0 } enter S0
  state S0 { on s0 if g1 enter S0
    on s1 do { a0, a0 } enter S0
    initial enter Sub0
    state Sub0 }
}
}
}
module M {
instance Aai34: M.C25 base id 0x90000 queue size 10
}
module M {
module N {
dictionary struct S10 { f3: U32, f0: M.A4, f2: I64, f4: I64, f1: [2] M.E2 }
}
}
module K {
instance i39: M.C25 base id 0xE0000 queue size 10
}
module M {
module N {
instance i35: M.C25 base id 0xA0000 queue size 10
}
}
module M {
module N {
struct S1 { f2: [1] U8, f6: I8, f4: F32, f1: F64, f3: [3] F32, f5: [2] I64, f0: [2] I8 }
}
}
module K {
dictionary enum BBE15 { K0, K1, K2, K3, K4 }
}
