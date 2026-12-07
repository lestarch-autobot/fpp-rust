module template T(constant X: U32) { array A = [2] X }
module M { expand T(constant 8) }
