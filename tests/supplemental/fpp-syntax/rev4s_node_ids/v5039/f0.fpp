module M {
dictionary constant c1 = 4
}
module K {
port P6()
}
module K {
port P8(a0: S4, a1: S4, a2: M.N.S3)
}
module M {
queued component C11 {
  param get port prmGetOut
  product get port productGetOut
  text event port textEventOut
  telemetry port tlmOut
  product request port productRequestOut
  command recv port cmdIn
  time get port timeGetOut
  event port eventOut
  product send port productSendOut
  param set port prmSetOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  guarded input port pi0: K.P8
  output port po1: [6] P5
  output port po2: [6] P5
  output port po3: [6] M.P7
  guarded input port pi4: [6] K.P6
  output port po5: [2] P9
  output port po6: K.P6
  output port po7: [6] M.P7
  guarded input port pi8: P5
  import BBIf10
  async command NOP
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1(a0: S4, a1: M.T2) severity diagnostic format "e {} {}"
  event ev2(a0: U32) severity activity high id 0x6 format "e {}"
  event ev3() severity warning low id 0x9 format "e"
  event ev4(a0: I16) severity warning low format "e {}"
  sync command cmd0(a0: S4)
  async command cmd1(a0: U8, a1: S4)
  async command cmd2(a0: bool)
  param prm0: U16 default 1
  param prm1: I64 default 1
  param prm2: U32 default 1
  param prm3: U32 default 1
  param prm4: U64 default 1
  product record rec0: M.N.S3
  product record rec1: U64
  product record rec2: S4 id 0x6
  product record rec3: M.T2
  product record rec4: S4
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7
  product container cont8
}
}
module M {
module N {
instance Aai14: M.C11 base id 0x10000 queue size 10
}
}
module M {
module N {
instance i17: K.C13 base id 0x40000
}
}
module M {
instance Aai18: K.C12 base id 0x50000
}
module M {
instance i20: M.C11 base id 0x70000 queue size 10
}
module M {
instance i23: K.C13 base id 0xA0000
}
module K {
instance i25: K.C13 base id 0xC0000
}
module K {
instance i26: K.C13 base id 0xD0000
}
module M {
module N {
instance i27: M.C11 base id 0xE0000 queue size 10
}
}
module K {
instance i30: K.C13 base id 0x110000
}
module M {
module N {
instance i32: M.C11 base id 0x130000 queue size 10
}
}
instance i33: K.C13 base id 0x140000
module M {
module N {
instance i34: M.C11 base id 0x150000 queue size 10
}
}
module K {
instance i38: K.C13 base id 0x190000
}
module M {
instance i41: M.C11 base id 0x1C0000 queue size 10
}
instance i42: K.C13 base id 0x1D0000
