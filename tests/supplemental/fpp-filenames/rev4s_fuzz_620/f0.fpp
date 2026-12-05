module M {
interface If24 {
  output port x4o0: [3] M.N.P17
  output port x4o1: [3] M.N.P17
  output port x4o2: [6] M.N.P17
  guarded input port x4i3: [2] M.N.P17
  import M.If23
}
}
module K {
instance i55: M.C25 base id 0x1E0000 queue size 10
}
module M {
instance i52: M.C25 base id 0x1B0000 queue size 10
}
module M {
instance i51: M.C25 base id 0x1A0000 queue size 10
}
instance i54: M.C25 base id 0x1D0000 queue size 10
module M {
instance i26: M.C25 base id 0x10000 queue size 10
}
module M {
instance i47: M.C25 base id 0x160000 queue size 10
}
module M {
instance i44: M.C25 base id 0x130000 queue size 10
}
instance i37: M.C25 base id 0xC0000 queue size 10
module M {
array A8 = [6] I64
}
