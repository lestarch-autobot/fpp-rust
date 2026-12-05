constant a = 1
module M {
  constant a = 2
  module N {
    constant b = a
    constant c = M.a
    array A = [b] U8
  }
}
module M { constant d = N.b }
constant e = M.N.b + M.d
