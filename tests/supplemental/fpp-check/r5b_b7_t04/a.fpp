module template T(constant a: U8) { constant b = a }
module M { expand T(constant 256) }
