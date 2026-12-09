module template T(constant a: U32) { constant c = a }
module template U(constant a: U32) { constant d = a }
module M { expand T(constant M2.d) }
module M2 { expand U(constant M.c) }
