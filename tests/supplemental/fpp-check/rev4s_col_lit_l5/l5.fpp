struct S { AaAa: U32, BBBB: U32, AaBB: U32, BBAa: U32, x: U32, y: U32 }
constant c = { BBBB = 2, AaAa = 1, x = 5, y = 6, BBAa = 4, AaBB = 3, zz = 7 }
array A = [2] S default [ c, c ]
