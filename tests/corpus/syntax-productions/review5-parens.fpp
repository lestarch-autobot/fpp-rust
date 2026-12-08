constant a = x[(1 + 3)]
constant c = [(1 + 3), (2)][(0)]
constant d = { m = (1 + 3) }.m[((1) + 3)]
array A = [(1 + 2)] U32 default [(1 + 3), (2)]
enum E: U8 { X = (1 + 2), Y = (3) } default (X)
module template T(constant c: U32) {
  constant e = (c + 1)
}
expand T(constant (1 + 2))
expand T(constant x[(1 + 2)])
