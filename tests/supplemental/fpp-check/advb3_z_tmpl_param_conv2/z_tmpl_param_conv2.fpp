module template T(constant a: U8) { constant b = a }
expand T(constant 1.5)
module M { expand T(constant 300) }
module N { expand T(constant -1) }
