dictionary struct S2 { f1: M.T1, f3: I16, f2: [1] I16, f0: I32, f4: I32 }
module M {
constant c3 = 24
}
module M {
type T8 = I64
}
module M {
array A11 = [1] M.T1
}
port BBP19(a0: I16)
interface If23 {
  output port x0o0: [3] BBP19
  guarded input port x0i1: M.N.P20
  sync input port x0i2: [6] BBP19
  output port x0o3: [6] K.P21
  output port x0o4: [6] BBP19
  output port x0o5: [2] BBP19
  sync input port x0i6: M.N.P22
  output port x0o7: [3] M.N.P22
  guarded input port x0i8: [3] M.N.P22
}
