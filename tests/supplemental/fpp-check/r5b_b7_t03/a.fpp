module template T(constant a: U32) { array A = [a] U32 }
module M { expand T(constant -1) }
