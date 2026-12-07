module template T(type X) { array A = [2] X default 1
 constant c = sizeof(X) }
module M { expand T(type string) }
module N { expand T(type U8) }
module O { expand T(type bool) }
