passive component C {
  constant k = 3
  array A = [k] U8
  enum E { X = k }
  struct S { a: A, e: E }
  state machine M
  type T = C.A
}
constant q = C.k
type T2 = C.S
array B = [C.E.X] C.T
