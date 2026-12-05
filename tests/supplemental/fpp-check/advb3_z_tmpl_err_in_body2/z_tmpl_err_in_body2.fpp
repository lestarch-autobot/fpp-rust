module template T(type Ty) { array A = [2] Ty default [1, 2] }
module M { expand T(type U8) }
module N { expand T(type string) }
