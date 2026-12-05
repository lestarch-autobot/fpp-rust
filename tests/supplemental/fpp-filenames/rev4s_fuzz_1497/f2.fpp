module M {
dictionary enum E1: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
module M {
port P9(a0: I16, a1: U32)
}
module M {
port P10(a0: U64)
}
module M {
port P11()
}
module M {
interface If16 {
  output port x2o0: M.P8
  output port x2o1: [2] M.P11
  output port x2o2: M.P10
  output port x2o3: [3] M.P8
  import M.AaIf14
}
}
module M {
interface If17 {
  guarded input port x3i0: M.P11
  sync input port x3i1: M.P9
  output port x3o2: [6] M.P8
  output port x3o3: [6] M.P7
  output port x3o4: [3] M.P10
}
}
interface If18 {
  sync input port x4i0: [3] M.P8
  guarded input port x4i1: [2] M.P7
  sync input port x4i2: [2] M.P8
  guarded input port x4i3: M.P8
  import M.If15
}
module M {
interface BBIf19 {
  sync input port x5i0: [6] M.P9
  guarded input port x5i1: [3] M.P9
  guarded input port x5i2: [6] M.P8
  output port x5o3: [6] M.P7
}
}
queued component AaC20 {
  product request port productRequestOut
  param set port prmSetOut
  product send port productSendOut
  product get port productGetOut
  command resp port cmdResponseOut
  text event port textEventOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  param get port prmGetOut
  command recv port cmdIn
  telemetry port tlmOut
  event port eventOut
  time get port timeGetOut
  param prm4: U64 default 1
  output port po23: [6] M.P9
  output port po15: [3] M.P11
  product container cont0
  event ev7(a0: M.N.A6, a1: F64) severity diagnostic format "e {} {}"
  product record rec3: M.A5 array
  async input port pi18: [6] M.P10
  product container cont2
  product record rec2: T3
  guarded input port pi8: [2] M.P11
  product container cont3
  product record rec0: string size 18
  output port po30: M.P10
  param prm1: I8 default 1
  state machine instance smi0: M.SM12
  sync input port pi10: M.P9
  output port po12: [2] M.P10
  product container cont4
  output port po19: [1] M.P11
  event ev5(a0: T3) severity diagnostic format "e {}"
  event ev4(a0: M.N.A6) severity warning low format "e {}"
  event ev2(a0: F64) severity activity high format "e {}"
  event ev6(a0: F64) severity warning low format "e {}"
  output port po17: [1] M.P9
  product record rec4: K.T2 array
  guarded input port pi14: [3] M.P10
  async input port pi22: M.P9
  sync input port pi9: M.P7
  output port po5: [2] M.P9
  output port po6: [6] M.P8
  state machine instance smi1: M.SM12
  sync command cmd1(a0: K.T2, a1: I64)
  guarded input port pi2: M.P10
  output port po28: [6] M.P11
  output port po32: [2] M.P11
  async input port pi24: M.P8
  async input port pi4: [1] M.P10
  sync input port pi16: [6] M.P7
  param prm3: U32 default 1
  async input port pi7: [2] M.P7
  event ev8() severity diagnostic format "e"
  sync command cmd4(a0: K.T2, a1: M.N.A6)
  param prm2: I8 default 1
  event ev0() severity activity high format "e"
  param prm5: U16 default 1
  event ev1(a0: U8) severity warning low format "e {}"
  sync input port pi20: [2] M.P8
  param prm0: I32 default 1
  telemetry ch0: F32
  sync input port pi21: [2] M.P11
  sync input port pi27: [2] M.P11
  product record rec1: M.E1
  sync input port pi13: M.P10
  output port po29: [2] M.P8
  param prm8: F64 default 1
  async input port pi26: M.P10
  guarded input port pi31: [2] M.P9
  state machine instance smi3: M.SM13
  param prm7: F32 default 1
  output port po11: M.P7
  event ev3(a0: M.A5) severity diagnostic format "e {}"
  state machine instance smi2: M.SM13
  param prm6: U64 default 1
  output port po0: [3] M.P10
  sync input port pi1: [2] M.P10
  async command cmd0(a0: U16)
  sync command cmd2(a0: K.T2)
  state machine instance smi4: M.SM13
  product container cont5
  async command cmd3(a0: M.A5, a1: M.A5)
  output port po3: [1] M.P7
  product container cont1
  output port po25: [2] M.P8
}
module M {
instance BBi22: AaC20 base id 0x20000 queue size 10
}
module M {
instance i24: AaC20 base id 0x40000 queue size 10
}
module K {
instance i26: AaC20 base id 0x60000 queue size 10
}
module K {
instance i28: AaC20 base id 0x80000 queue size 10
}
module M {
instance BBi33: AaC20 base id 0xD0000 queue size 10
}
module M {
instance Aai41: AaC20 base id 0x150000 queue size 10
}
module K {
instance i42: AaC20 base id 0x160000 queue size 10
}
module M {
instance i43: AaC20 base id 0x170000 queue size 10
}
module M {
instance Aai49: AaC20 base id 0x1D0000 queue size 10
}
module K {
instance i50: AaC20 base id 0x1E0000 queue size 10
}
module K {
instance i52: AaC20 base id 0x200000 queue size 10
}
module K {
instance i53: AaC20 base id 0x210000 queue size 10
}
