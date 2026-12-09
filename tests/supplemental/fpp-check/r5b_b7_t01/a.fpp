module template T(constant a: U32) { constant b = a + 1
 array A = [a] U32 }
module M { expand T(constant 3) }
module N { expand T(constant M.b) }
constant z = N.b
