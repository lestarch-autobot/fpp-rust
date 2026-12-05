module M {
dictionary struct S9 { f0: I8 }
}
module M {
interface If17 {
  guarded input port x0i0: [3] P14
  output port x0o1: [6] M.P11
  guarded input port x0i2: [2] K.P16
  output port x0o3: [3] M.P11
  output port x0o4: [1] K.P16
  guarded input port x0i5: [1] K.P12
  sync input port x0i6: M.P13
  sync input port x0i7: [1] M.BBP15
  output port x0o8: [1] K.P16
  sync input port x0i9: [3] M.BBP15
  guarded input port x0i10: [2] M.BBP15
  output port x0o11: P14
  sync input port x0i12: [2] K.P16
  output port x0o13: [3] K.P12
  sync input port x0i14: K.P16
  output port x0o15: [2] K.P12
  guarded input port x0i16: [3] K.P16
  guarded input port x0i17: K.P12
  guarded input port x0i18: [6] K.P16
  sync input port x0i19: [1] M.P11
  output port x0o20: K.P16
  output port x0o21: [2] K.P16
  sync input port x0i22: M.P11
  output port x0o23: [6] K.P16
  output port x0o24: M.BBP15
  output port x0o25: [3] P14
  output port x0o26: [2] M.P11
  guarded input port x0i27: [6] K.P12
  sync input port x0i28: [3] K.P12
  sync input port x0i29: [2] M.BBP15
  output port x0o30: [6] M.P13
  output port x0o31: M.BBP15
  sync input port x0i32: K.P16
  guarded input port x0i33: [6] M.P13
}
}
module M {
instance i28: M.C22 base id 0x50000 queue size 10 stack size 1024 priority 5
}
