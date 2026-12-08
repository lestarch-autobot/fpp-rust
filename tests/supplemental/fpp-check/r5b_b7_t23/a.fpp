module template T(constant a: U32) { expand T(constant a) }
module M { expand T(constant 1) }
