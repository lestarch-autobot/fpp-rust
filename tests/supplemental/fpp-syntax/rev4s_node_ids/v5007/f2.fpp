struct S1 { f5: F64, f0: U32, f3: F64, f4: I32, f2: F64, f1: U64, f6: I8 }
module K {
dictionary type T4 = string
}
module M {
module N {
array A8 = [4] M.E5
}
}
module M {
dictionary array A14 = [4] S1
}
interface If21 {
  output port x2o0: M.P16
  sync input port x2i1: M.P15
  sync input port x2i2: [1] M.P15
  output port x2o3: [3] M.P15
  output port x2o4: [1] M.P16
  output port x2o5: [6] M.P16
  guarded input port x2i6: [2] M.P16
  sync input port x2i7: M.P15
  output port x2o8: [6] M.P15
  sync input port x2i9: M.P16
  output port x2o10: M.P15
  guarded input port x2i11: [2] M.P15
  sync input port x2i12: [6] M.P16
  output port x2o13: [2] M.P15
  sync input port x2i14: M.P16
  sync input port x2i15: [2] M.P16
  guarded input port x2i16: [3] M.P16
}
module M {
instance i31: C26 base id 0x40000 queue size 10 stack size 1024 priority 5
}
instance i32: C26 base id 0x50000 queue size 10 stack size 1024 priority 5
module M {
instance i41: C26 base id 0xE0000 queue size 10 stack size 1024 priority 5
}
module K {
instance i45: M.C25 base id 0x120000 queue size 10 stack size 1024 priority 5
}
module M {
instance i47: M.C25 base id 0x140000 queue size 10 stack size 1024 priority 5
}
module M {
instance i48: M.C27 base id 0x150000
}
instance i58: C26 base id 0x1F0000 queue size 10 stack size 1024 priority 5
module K {
instance i59: C26 base id 0x200000 queue size 10 stack size 1024 priority 5
}
