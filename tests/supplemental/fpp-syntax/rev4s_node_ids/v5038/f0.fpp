constant c4 = [0, 1, 2, 3]
module M {
port P8(a0: K.S2, a1: F32, ref a2: I64)
}
module M {
instance BBi50: M.C18 base id 0x1B0000 queue size 10
}
module M {
interface If16 {
  output port x3o0: [1] M.N.P12
  output port x3o1: [1] K.AaP10
  output port x3o2: [6] P11
  output port x3o3: K.AaP10
  sync input port x3i4: [6] M.P7
  guarded input port x3i5: [3] M.N.P9
  guarded input port x3i6: [6] M.N.P12
  output port x3o7: [1] M.P7
  output port x3o8: [3] M.P8
  output port x3o9: [2] M.N.P12
  sync input port x3i10: [2] P11
  output port x3o11: M.P8
  sync input port x3i12: M.P7
  output port x3o13: M.N.P9
  guarded input port x3i14: [1] M.N.P12
  guarded input port x3i15: [1] M.N.P12
  output port x3o16: P11
}
}
module M {
port P7()
}
module K {
instance BBi24: M.C21 base id 0x10000 queue size 10
}
module M {
module N {
port P9(a0: I8, ref a1: M.A5, a2: U32)
}
}
module M {
instance i53: BBC19 base id 0x1E0000
}
