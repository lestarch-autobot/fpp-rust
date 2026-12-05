module K {
dictionary enum E4 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
constant c11 = 1
module M {
enum E13: I32 { K0, K1, K2, K3, K4 }
}
module M {
struct S19 { f1: M.E1, f2: U16, f4: [1] AaS9, f0: K.E4, f3: M.E13 }
}
module M {
instance i35: M.C32 base id 0x10000 queue size 10 stack size 1024 priority 5
}
module K {
instance Aai43: M.C31 base id 0x90000 queue size 10 stack size 1024 priority 5
}
