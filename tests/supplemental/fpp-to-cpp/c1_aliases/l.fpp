enum E { X }
array A = [2] U8
struct S { x: U8 }
type T
@ alias
type A0 = U8
type A1 = I64
type A2 = F32
type A3 = F64
type A4 = bool
type A5 = string
type A6 = string size 10
type A7 = E
type A8 = A
type A9 = S
type A10 = T
type A11 = A0
type A12 = A11
type A13 = A6
type A14 = A13
type A15 = A10
module M { type B = A12
  type C = M.B
  module N { type D = C } }
type A16 = M.N.D
array AA = [2] A16
struct SA { a: A16, b: A14, c: A15, d: [2] A14 }
port PA(a: A16, b: A14, c: A15) -> A14
enum EA: A16 { X }
constant c = 1
