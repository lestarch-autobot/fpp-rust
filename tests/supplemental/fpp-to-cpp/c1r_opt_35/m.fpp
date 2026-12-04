module M {
  constant c = 1
  enum E { A, B }
  array A = [3] E
  struct S { a: A, s: string }
  type T = S
  port P(a: T) -> E
}
