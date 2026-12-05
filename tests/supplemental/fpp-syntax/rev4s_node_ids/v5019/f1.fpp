module M {
constant Aac2 = 68
}
module M {
module N {
dictionary struct S3 { f2: U8, f1: U16, f0: F64, f5: F32, f4: U8, f3: I32, f6: [2] F64 }
}
}
module M {
module N {
dictionary enum E10: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32 }
}
}
dictionary array A11 = [M.N.c7 + 1] M.N.E10
module M {
struct S12 { f2: M.S8, f5: I16, f1: F32, f6: U16, f3: I32, f4: U32, f0: [2] I16 }
}
dictionary struct S13 { f5: M.N.E10, f2: I8, f4: M.S12, f6: [1] I16, f1: [3] I32, f3: F32, f0: I16 }
port AaP21()
