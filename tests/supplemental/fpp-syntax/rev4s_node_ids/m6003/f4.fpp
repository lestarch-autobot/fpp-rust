module M {
port P13(a0: M.S8, ref a1: string size 27, a2: F64)
}
port P14(ref a0: bool)
module M {
port P15(ref a0: M.AaA4, a1: M.E9, a2: M.A7)
}
module M {
module N {
state machine SM16 {
  action a0
  action a1
  action a2
  guard g0
  guard g1
  signal s0
  signal s1
  initial enter S0
  state S0 { on s0 do { a1 } enter S1 }
  state S1 { on s0 enter S2
    on s1 if g0 enter S1 }
  state S2 { on s0 do { a1 } enter S3 }
  state S3
}
}
}
module K {
interface If21 {
  output port x0o0: M.P13
  guarded input port x0i1: M.P15
  sync input port x0i2: M.P13
}
}
module M {
interface If24 {
  output port x3o0: [3] M.P15
  output port x3o1: M.P15
}
}
include "inc.fppi"

