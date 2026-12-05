module M { module N { type T } }
module template T(constant k: U32) {
  array A = [3] M.N.P.T
}
module Z {
  expand T(constant 1)
}
