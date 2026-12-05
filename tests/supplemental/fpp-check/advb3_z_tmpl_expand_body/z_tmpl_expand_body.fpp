module template T(constant c: U32) { constant d = c }
module M { expand T(constant 7) { constant e = d + 1 } }
array A = [M.e] U8
