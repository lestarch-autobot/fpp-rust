module M {
module N {
dictionary array A4 = [7] M.S2
}
}
module M {
enum E9: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
module N {
dictionary struct S10 { f3: U8, f0: F32, f1: [1] U16, f2: [1] I8 }
}
}
instance i27: M.AaC24 base id 0x10000 queue size 10 stack size 1024 priority 5
module M {
instance i31: K.C26 base id 0x50000 queue size 10
}
