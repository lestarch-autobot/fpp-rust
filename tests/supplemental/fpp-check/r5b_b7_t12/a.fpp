module template T(type X) { constant c = X }
module M { expand T(type U8) }
