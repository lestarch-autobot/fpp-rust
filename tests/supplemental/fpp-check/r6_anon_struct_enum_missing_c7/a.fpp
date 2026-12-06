enum E { A, B }
struct S { a: E, b: U32 }
array A = [2] S default [ { a = E.A }, { b = 2 } ]
