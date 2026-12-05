module template T(constant c: U32) { constant d = c }
module A { expand T(constant 1) }
module A { expand T(constant 2) }
