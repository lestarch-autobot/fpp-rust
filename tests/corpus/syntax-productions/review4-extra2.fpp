module template T(constant c: U32, type t, instance i: M.I) {
  constant a = c << 2 >> 1 + sizeof(t) * sizeof(string size 3) - x[1][a.b].c[2 + 3]
  array A = [3] t default [1, 2, 3] format "{}"
}
expand T(constant 1 << 2, type U32, instance M.I) @< post
expand M.T2
expand T3(type string size 4) { constant z = 1; type Q }
deployment topology D implements A.B, C { instance a }
topology E implements I { }
system Sys: M.D
locate system Sys at "s.fpp"
locate template T at "t.fpp"
locate interface I at "i.fpp"
locate dictionary constant Y at "y.fpp"
constant b = x[0]
constant c = [1, 2][0] << sizeof(M.T)
constant d = { a = 1 }.a[3] >> -x[2]
constant e = -a.b[1] / (2)[0]
interface I2 {
  async input port p: P priority 10 drop
  import J
  output port q: [2] serial
}
