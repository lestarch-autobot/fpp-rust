module M { expand T(constant 1) }
module template T(constant a: U32) { constant c = a + outer }
constant outer = M.c
