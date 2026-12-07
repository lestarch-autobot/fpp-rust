module template T(constant a: U32) { constant c = a }
module M { expand T(constant) }
module N { expand T(type U32) }
module O { expand T(instance c) }
