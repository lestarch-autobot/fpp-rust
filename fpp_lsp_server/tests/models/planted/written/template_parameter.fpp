constant b = 1
module template T(constant a: U32) {
  constant a = 2
}
module M {
  expand T(constant 1)
}
