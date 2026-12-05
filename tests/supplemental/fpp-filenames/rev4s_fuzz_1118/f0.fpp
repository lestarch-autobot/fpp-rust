struct AaS1 { f0: F64 }
module M {
dictionary type T2 = AaS1
}
struct S7 { f32: M.N.E3, f10: [1] U64, f31: AaS1, f29: [1] F32, f26: U64, f17: F32, f5: F32, f16: I16, f14: U16, f30: [3] M.S4, f28: I64, f0: I64, f3: I64, f21: I32, f8: [2] I8, f23: I16, f2: AaS1, f13: F32, f1: F64, f7: M.S4, f11: M.A5, f18: I64, f15: [3] I64, f4: I64, f27: I16, f12: U32, f9: M.S4, f22: U8, f25: I64, f6: I64, f20: I8, f19: U64, f24: I8 }
include "inc.fppi"
module M {
module N {
dictionary array A17 = [1] I32
}
}
constant c18 = true
module M {
port P23(a0: U8)
}
module M {
module N {
port P24(a0: M.N.T10, a1: M.A5, a2: M.S4)
}
}
module M {
interface If29 {
  output port x0o0: [2] M.P26
  sync input port x0i1: [2] M.N.P25
  guarded input port x0i2: M.P23
  guarded input port x0i3: [1] M.N.P24
  guarded input port x0i4: M.N.P25
}
}
module M {
interface If33 {
  sync input port x4i0: [6] M.P23
  guarded input port x4i1: M.P23
  output port x4o2: [2] M.P23
  guarded input port x4i3: M.P26
  sync input port x4i4: [3] M.N.P24
  sync input port x4i5: M.N.P25
}
}
module M {
instance BBi39: M.N.C36 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module M {
instance Aai43: M.C35 base id 0x70000
}
instance i44: M.C35 base id 0x80000
module M {
module N {
array A13 = [8] K.BBS11
}
}
