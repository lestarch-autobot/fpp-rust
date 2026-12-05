module M {
instance i42: M.C36 base id 0x60000 queue size 10
}
module M {
module N {
dictionary struct S16 { f0: M.T3, f4: M.A8, f5: F64, f1: F32, f2: I16, f3: F32 }
}
}
module M {
module N {
dictionary constant c21 = 74
}
}
module K {
instance i48: M.N.C32 base id 0xC0000 queue size 10 stack size 1024 priority 5
}
module K {
dictionary struct S6 { f14: M.E1, f3: U16, f8: [3] U64, f9: bool, f2: [3] I16, f5: U16, f10: I16, f11: F64, f1: S4, f4: M.A5, f12: I32, f13: U64, f6: [1] U64, f15: U32, f16: M.A5, f7: I8, f0: U32 }
}
module M {
dictionary struct S14 { f2: M.E13, f3: F64, f0: U8, f4: F32, f1: [1] U32 }
}
module K {
instance i37: M.C35 base id 0x10000 queue size 10
}
module M {
dictionary array A9 = [5] M.S7
}
