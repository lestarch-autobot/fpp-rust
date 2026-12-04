type T
enum E { A }
struct S { x: U8 }
array AR = [2] U8
type A1 = U8
type A2 = A1
type A3 = A2
type B1 = string
type B2 = string size 0x10
type B3 = B2
type C1 = T
type C2 = C1
type D1 = E
type D2 = S
type D3 = AR
type D4 = D3
type F1 = F32
type F2 = bool
type G1 = I64
@ annotated */
type H1 = U64 @< post
module M { type X = A3
  type Y = M.X
  module N { type Z = Y } }
type I1 = M.N.Z
array UseAll = [1] I1
struct SS { a: A3, b: B3, c: C2, d: D1, e: D2, f: D4, g: M.N.Z, h: [2] B3, i: [2] C2 }
