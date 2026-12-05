constant c5 = [0, 1, 2, 3]
module M {
dictionary struct S6 { f3: M.T4, f10: [2] F32, f31: F32, f32: I32, f12: M.T4, f19: U64, f27: K.E2, f30: I32, f28: I64, f6: I8, f15: F32, f0: F32, f23: I8, f21: M.T4, f7: M.T4, f26: I16, f13: [2] U16, f8: U16, f24: F32, f22: U64, f11: I8, f18: M.T4, f17: F64, f9: M.T4, f20: M.T4, f29: U32, f33: U64, f25: U64, f4: K.E2, f5: U16, f1: M.T4, f14: I32, f2: [3] I8, f16: [1] M.T4 }
}
module K {
dictionary array A9 = [5] U8
}
module M {
dictionary struct BBS10 { f8: I64, f6: F32, f31: U32, f21: I16, f12: F64, f3: K.BBS8, f10: F64, f29: I32, f22: [1] I8, f7: [1] I16, f2: I64, f33: I8, f20: U32, f18: I32, f11: K.BBS8, f28: I8, f1: [2] F32, f19: [1] I8, f30: I64, f17: [3] U32, f16: F64, f13: U32, f14: U8, f27: M.S6, f26: [1] U64, f24: U64, f23: U16, f9: [2] M.S6, f25: U8, f32: M.T4, f15: I64, f5: M.T4, f0: U64, f4: I16 }
}
module M {
module N {
enum E12: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
}
array A15 = [3] K.A9
module M {
dictionary struct S17 { f0: E11, f1: I64 }
}
module M {
module N {
port P19(a0: string size 23)
}
}
instance i29: M.C25 base id 0x20000 queue size 10
module K {
instance i32: K.BBC23 base id 0x50000
}
