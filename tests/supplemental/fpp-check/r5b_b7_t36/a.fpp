locate constant M.c at "elsewhere.fpp"
module template T(constant a: U32) { constant c = a }
module M { expand T(constant 1) }
constant z = M.c
