module template T(constant c: U32 = 3, constant e: U32) { constant d = c + e }
module M { expand T(constant 1) }
