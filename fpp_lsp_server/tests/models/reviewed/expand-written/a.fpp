module template T(constant a: U32) { constant c = a }
module M { expand T(constant 1) { constant d = a } }
constant z = M.d + M.c
