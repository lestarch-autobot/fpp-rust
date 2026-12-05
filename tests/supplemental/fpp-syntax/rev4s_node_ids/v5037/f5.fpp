module K {
dictionary constant c1 = 75
}
module M {
module N {
array A2 = [2] F64
}
}
module M {
struct S3 { f0: M.N.A2 }
}
module M {
module N {
dictionary struct S4 { f5: I8, f0: I32, f4: U32, f2: [3] U16, f3: U16, f1: I32 }
}
}
module M {
module N {
dictionary struct S11 { f4: U8, f0: F64, f3: M.N.A2, f2: I64, f5: U8, f1: U16 }
}
}
module M {
constant c16 = M.N.E15.K3
}
module M {
port P17(a0: U16)
}
module M {
module N {
interface If24 {
  guarded input port x0i0: [2] M.N.P18
  sync input port x0i1: M.N.P18
  output port x0o2: M.N.P18
  output port x0o3: [2] M.P20
  guarded input port x0i4: [6] M.P17
  sync input port x0i5: M.N.P18
  guarded input port x0i6: [6] M.P17
  output port x0o7: [6] M.P20
  output port x0o8: [3] M.P21
  sync input port x0i9: M.P19
  sync input port x0i10: M.P21
  output port x0o11: [3] M.P19
  sync input port x0i12: M.N.P18
  sync input port x0i13: [3] M.P21
  guarded input port x0i14: [6] M.P19
  guarded input port x0i15: [6] M.P17
  sync input port x0i16: [6] M.N.P18
}
}
}
module K {
instance i30: M.N.BBC27 base id 0x30000 queue size 10
}
module K {
instance i34: K.C26 base id 0x70000
}
