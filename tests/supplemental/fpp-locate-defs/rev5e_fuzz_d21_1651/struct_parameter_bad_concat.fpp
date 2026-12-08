"rray A = [1] U32
array <B = [2] U32

struct S { a: A, b:<B }

module template M(constant s: S) stack {é
  constant c = [ s.a, s.b ]
}

expand M(constant { a = [1], b  [2, 3] })
