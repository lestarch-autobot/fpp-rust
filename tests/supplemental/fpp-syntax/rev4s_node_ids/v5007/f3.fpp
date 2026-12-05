module K {
dictionary constant c7 = [0, 1, 2, 3]
}
module M {
port P16(a0: M.T10)
}
module M {
interface If20 {
  guarded input port x1i0: [3] M.P15
  output port x1o1: M.P16
}
}
active component C26 {
  product get port productGetOut
  param get port prmGetOut
  product send port productSendOut
  param set port prmSetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  text event port textEventOut
  command recv port cmdIn
  event port eventOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  time get port timeGetOut
  product request port productRequestOut
  param prm6: I16 default 1
  param prm16: F64 default 1
  param prm13: F64 default 1
  param prm28: U8 default 1
  param prm30: F64 default 1
  internal port ip8(a0: M.E5)
  product container cont3
  product container cont7
  product record rec0: S1
  guarded input port pi7: [2] M.P16
  event ev5(a0: U32, a1: M.S3) severity diagnostic format "e {} {}"
  product container cont5
  param prm9: U8 default 1
  param prm3: I16 default 1
  param prm15: U32 default 1
  internal port ip2(a0: I64)
  telemetry ch5: M.S3
  product container cont13
  product container cont4
  product container cont0
  state machine instance smi6: M.AaSM18
  param prm27: I16 default 1
  param prm7: U32 default 1
  param prm19: F64 default 1
  product container cont9
  async input port pi6: [3] M.P15
  product container cont16
  event ev2(a0: S12) severity warning low format "e {}"
  param prm2: I16 default 1
  state machine instance smi7: M.AaSM18
  product container cont11
  event ev0(a0: M.E2, a1: M.A14) severity activity high format "e {} {}"
  async command cmd3()
  product container cont1
  state machine instance smi2: BBSM17
  sync command cmd0()
  product container cont14
  param prm17: I8 default 1
  event ev1(a0: M.T10) severity activity high format "e {}"
  async input port pi3: M.P16
  param prm25: I16 default 1
  output port po4: [2] M.P15
  param prm26: I8 default 1
  telemetry ch1: M.S3
  internal port ip6(a0: S12, a1: M.S3)
  event ev4(a0: U8, a1: string size 36) severity diagnostic format "e {} {}"
  product container cont15
  state machine instance smi1: M.AaSM18
  param prm5: U32 default 1
  guarded command cmd4(a0: M.N.A8, a1: I64)
  product container cont12
  param prm18: F32 default 1
  param prm23: U32 default 1
  output port po0: [1] M.P16
  telemetry ch3: U8 update on change
  param prm24: I32 default 1
  param prm11: I64 default 1
  param prm8: I8 default 1
  param prm4: U64 default 1
  param prm0: U16 default 1
  guarded command cmd2(a0: I8)
  param prm29: F32 default 1
  product container cont8
  param prm12: U16 default 1
  telemetry ch0: U64 update on change
  param prm14: I8 default 1
  telemetry ch2: F32
  internal port ip0(a0: string size 35, a1: S12)
  async command cmd1(a0: I64, a1: U64)
  internal port ip1()
  internal port ip3(a0: M.T10, a1: I32)
  output port po5: [2] M.P16
  param prm31: U64 default 1
  internal port ip5(a0: string, a1: U16)
  guarded input port pi2: M.P16
  internal port ip7()
  telemetry ch4: M.S9 update on change
  state machine instance smi4: BBSM17
  state machine instance smi8: BBSM17
  state machine instance smi0: BBSM17
  param prm32: I8 default 1
  state machine instance smi3: M.AaSM18
  param prm20: F64 default 1
  param prm21: U32 default 1
  internal port ip4(a0: U64)
  output port po1: [2] M.P16
  product container cont10
  param prm1: F64 default 1
  event ev3(a0: I16, a1: M.N.A8) severity warning low format "e {} {}"
  guarded input port pi8: M.P15
  param prm22: U16 default 1
  param prm10: I16 default 1
  state machine instance smi5: BBSM17
  product container cont6
  product container cont2
}
module K {
instance i34: M.C25 base id 0x70000 queue size 10 stack size 1024 priority 5
}
module M {
instance i39: M.C27 base id 0xC0000
}
module M {
instance i44: C26 base id 0x110000 queue size 10 stack size 1024 priority 5
}
module M {
instance i52: M.C25 base id 0x190000 queue size 10 stack size 1024 priority 5
}
module K {
instance i55: C26 base id 0x1C0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i57: C26 base id 0x1E0000 queue size 10 stack size 1024 priority 5
}
module K {
instance i60: M.C25 base id 0x210000 queue size 10 stack size 1024 priority 5
}
