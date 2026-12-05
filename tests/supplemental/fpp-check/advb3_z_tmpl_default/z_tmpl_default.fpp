module template T(constant c: U32 = 3, constant e: U32 = 4) { constant d = c + e }
module M { expand T }
module N { expand T(constant 1) }
module O { expand T(constant 1, constant 2) }
