module M {
module N {
array A1 = [1] I32
}
}
module M {
array A2 = [5] M.N.A1
}
module M {
module N {
constant c5 = 14
}
}
module M {
interface If20 {
  output port x3o0: [2] M.BBP15
  output port x3o1: M.BBP15
  sync input port x3i2: [6] M.P13
  output port x3o3: [1] K.P16
  output port x3o4: M.P11
  sync input port x3i5: [1] M.P13
  output port x3o6: [6] M.BBP15
  guarded input port x3i7: [6] K.P16
  output port x3o8: [6] M.P13
  sync input port x3i9: K.P12
  guarded input port x3i10: [3] K.P16
  output port x3o11: M.P13
  guarded input port x3i12: [6] M.BBP15
  guarded input port x3i13: M.P13
  guarded input port x3i14: [6] M.P13
  output port x3o15: [3] P14
  output port x3o16: K.P12
  guarded input port x3i17: [2] M.P13
  guarded input port x3i18: [6] M.BBP15
  output port x3o19: [6] K.P16
  guarded input port x3i20: [6] M.P11
  sync input port x3i21: [3] M.BBP15
  output port x3o22: [6] M.BBP15
  sync input port x3i23: [2] M.BBP15
  output port x3o24: M.P13
  output port x3o25: [2] K.P12
  output port x3o26: [3] P14
  output port x3o27: [3] P14
  sync input port x3i28: [2] M.P11
  guarded input port x3i29: [2] P14
  guarded input port x3i30: M.BBP15
  sync input port x3i31: M.BBP15
  output port x3o32: P14
  import M.If17
}
}
instance i25: C23 base id 0x20000
module M {
instance i26: M.C22 base id 0x30000 queue size 10 stack size 1024 priority 5
}
instance Aai27: M.C22 base id 0x40000 queue size 10 stack size 1024 priority 5
