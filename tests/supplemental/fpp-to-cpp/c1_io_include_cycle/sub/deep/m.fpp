enum E { X, Y }
array A = [2] E
struct S { a: A, s: string }
port P(s: S) -> E
type Al = S
constant c = 1
