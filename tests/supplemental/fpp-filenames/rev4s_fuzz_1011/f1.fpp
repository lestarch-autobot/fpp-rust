module M {
module N {
dictionary constant c1 = 51
}
}
module M {
module N {
dictionary array A6 = [8] M.N.E3
}
}
module M {
port P17(a0: K.S9, a1: M.S2)
}
module M {
instance i21: C18 base id 0x10000 queue size 10
}
module K {
instance i22: C18 base id 0x20000 queue size 10
}
module M {
instance i24: K.C19 base id 0x40000
}
module M {
instance i29: M.C20 base id 0x90000 queue size 10 stack size 1024 priority 5
}
