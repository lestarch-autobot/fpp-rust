module template T(constant a: U32) { constant c = a }
module M { expand T(constant 1) { constant c = 99 } }
constant z = M.c
