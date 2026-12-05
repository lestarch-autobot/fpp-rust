module M {
struct S1 { f0: I16 }
}
module M {
dictionary enum E3 { K0, K1, K2, K3, K4 }
}
constant c4 = 8
module M {
dictionary array A13 = [4] M.N.S7
}
module K {
dictionary constant c14 = c4 + 1
}
module M {
port P16(a0: M.S8)
}
module K {
port P18()
}
module M {
module N {
port P19(a0: M.A13)
}
}
