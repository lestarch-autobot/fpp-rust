module template T(constant k: U32) {
  module Q {
    constant x = .M.N.b + k
  }
}
module template U(constant k: U32) {
  expand T(constant k)
}
expand U(constant 1)
