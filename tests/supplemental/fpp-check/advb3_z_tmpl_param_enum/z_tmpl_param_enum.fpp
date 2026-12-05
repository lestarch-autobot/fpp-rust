enum E { A, B }
module template T(constant a: E) { constant b = a }
expand T(constant E.B)
module M { expand T(constant 1) }
