module template T(constant c: U32) {
  module Inner { array A = [c] U8 }
}
module M {
  module N {
    expand T(constant 0)
  }
}
