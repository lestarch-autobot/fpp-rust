module template T(constant a: U32) { module template U(constant b: U32) { constant c = a + b } }
module M { expand T(constant 1) }
module N { expand M.U(constant 2) }
