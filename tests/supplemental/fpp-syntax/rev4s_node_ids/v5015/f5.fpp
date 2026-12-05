module M {
type T1 = U8
}
module K {
dictionary struct AaS12 { f4: U64, f5: bool, f0: [2] F32, f3: string, f1: I64, f2: U16 }
}
module K {
port P21(ref a0: M.T5)
}
module M {
interface If24 {
  output port x1o0: K.P21
  output port x1o1: M.N.P22
  output port x1o2: BBP19
  guarded input port x1i3: [6] M.N.P22
  output port x1o4: [6] BBP19
  sync input port x1i5: [6] M.N.P22
  guarded input port x1i6: M.N.P22
  sync input port x1i7: [3] BBP19
  output port x1o8: BBP19
  import If23
}
}
