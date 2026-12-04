struct S { a: U8, b: [3] U32, c: string size 10, d: E, e: F64, f: bool }
enum E : I16 { A }
array A = [4] S
type T = A
constant s1 = sizeof(S)
constant s2 = sizeof(A)
constant s3 = sizeof(T) + sizeof(U8) + sizeof(F32) + sizeof(bool) + sizeof(E)
constant s4 = sizeof(string size 4)
constant s5 = sizeof(string)
array B = [sizeof(E)] U8
