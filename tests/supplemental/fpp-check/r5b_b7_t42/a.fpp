module template T(type X) { type Y = X }
module M { expand T(type N.Y) }
module N { expand T(type M.Y) }
