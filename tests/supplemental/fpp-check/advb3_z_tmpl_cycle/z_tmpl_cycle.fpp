module template T(constant c: U32) { constant d = c }
module M { expand T(constant M.d) }
