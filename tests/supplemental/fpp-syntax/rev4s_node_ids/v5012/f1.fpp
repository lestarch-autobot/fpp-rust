module M {
state machine SM29 {
  guard g0
  signal s0
  signal s1
  signal s2
  initial enter S0
  choice C0 { if g0 enter S0 else enter S3 }
  state S0 { on s0 enter S1 }
  state S1 { on s2 enter S2
    on s0 enter S3 }
  state S2 { on s1 enter S3
    on s2 enter S1 }
  state S3 { on s2 enter C0
    on s1 if g0 enter C0
    on s0 enter C0 }
}
}
module M {
instance i46: C36 base id 0x80000 queue size 10
}
module M {
instance i41: K.C35 base id 0x30000 queue size 10
}
instance i45: M.C38 base id 0x70000 queue size 10 stack size 1024 priority 5
module M {
interface If31 {
  guarded input port x0i0: [1] P27
  sync input port x0i1: [1] M.P26
  guarded input port x0i2: [2] M.P26
  sync input port x0i3: P24
  output port x0o4: [3] P25
  sync input port x0i5: [3] P25
  output port x0o6: [3] P24
  output port x0o7: [2] P27
  guarded input port x0i8: [6] M.P28
  sync input port x0i9: M.P28
  output port x0o10: [3] P24
  sync input port x0i11: M.P28
}
}
module M {
dictionary array A8 = [4] M.T1
}
module M {
module N {
instance i48: M.C38 base id 0xA0000 queue size 10 stack size 1024 priority 5
}
}
module M {
array A9 = [4] U16
}
module M {
instance i40: C36 base id 0x20000 queue size 10
}
