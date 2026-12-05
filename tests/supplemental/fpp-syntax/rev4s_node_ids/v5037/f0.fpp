module M {
port P19(a0: M.S5, a1: I32)
}
module M {
interface If25 {
  output port x1o0: M.P20
  output port x1o1: [3] M.P21
  sync input port x1i2: M.P20
  sync input port x1i3: [2] M.P20
}
}
module M {
instance i28: M.N.BBC27 base id 0x10000 queue size 10
}
module K {
instance i31: K.C26 base id 0x40000
}
instance i39: K.C26 base id 0xC0000
