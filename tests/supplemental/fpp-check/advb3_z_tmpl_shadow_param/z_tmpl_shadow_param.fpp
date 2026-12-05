constant c = 5
module template T(constant c: U32) { constant d = c }
module M { expand T(constant 7) }
array A = [M.d] U8 default [1,2,3,4,5,6,7]
