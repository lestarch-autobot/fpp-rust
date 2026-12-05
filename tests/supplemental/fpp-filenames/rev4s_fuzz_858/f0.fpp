module M {
dictionary constant c1 = 8
}
module M {
module N {
type T7 = I32
}
}
module M {
module N {
constant c10 = { m1 = 1, m0 = [1,2], m2 = "s" }
}
}
dictionary constant c12 = 4
module M {
module N {
array A16 = [c12] S15
}
}
module M {
array A18 = [8] K.T17
}
module M {
module N {
interface If25 {
  output port x4o0: [2] M.N.P20
  output port x4o1: [2] M.N.P20
  sync input port x4i2: [1] M.N.P20
}
}
}
