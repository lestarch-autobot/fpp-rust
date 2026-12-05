module template T(constant a: U32) { array A = [a] U8 }
module M { expand T(constant 1) }
module N { expand T(constant 0) }
