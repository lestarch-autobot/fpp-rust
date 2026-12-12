module template T(constant c: U32) { constant a = c }
module T2 {}
module U { expand T2(constant 1) }
