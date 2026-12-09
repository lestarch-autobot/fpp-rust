constant a = 5
module template T(constant a: U32, constant a: U32) { constant c = a }
module M { expand T(constant 1, constant 2) }
