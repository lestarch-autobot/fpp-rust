module template T(constant a: U32) { constant c = a }
module M { expand Nope(constant 1) }
module N { expand M(constant 1) }
