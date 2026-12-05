module M { constant a = 1 }
module template T(constant k: U32) {
  constant x = M.N.O.b + k
}
expand T(constant 1)
