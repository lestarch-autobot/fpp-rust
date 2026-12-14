module W0 {
array A = [1] U32
array B = [2] U32

struct S { a: A, b: B }

module template M(constant s: S) {
  constant c = [ s.a, s.b[0] ]
}

expand M(constant { a = [1], b = [2, 3, 5] })

}
module W1 {
struct S {
  x: F32
  x: U16
  y: U32
}

}
