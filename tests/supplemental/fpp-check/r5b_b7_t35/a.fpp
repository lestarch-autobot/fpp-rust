module template T(constant a: U32) { locate constant q at "q.fpp"
 constant c = q + a
 include "nope.fppi" }
module M { expand T(constant 1) }
