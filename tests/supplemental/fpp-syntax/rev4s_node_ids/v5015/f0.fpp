constant c7 = K.E4.K0
module M {
module N {
struct S9 { f3: F64, f4: F64, f0: U64, f5: U32, f1: U64, f2: [1] M.T1 }
}
}
module M {
module N {
constant c10 = 5
}
}
dictionary constant c14 = M.N.c10 + 1
array A15 = [c14 + 1] M.T1
module M {
module N {
port P22(a0: I16, ref a1: A15)
}
}
