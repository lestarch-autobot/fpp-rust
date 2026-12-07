module template T(type X) { type Y = X
 array A = [2] Y }
module M { expand T(type M.Y) }
