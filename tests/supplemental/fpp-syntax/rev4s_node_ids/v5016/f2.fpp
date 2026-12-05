module M {
instance i38: M.N.C32 base id 0x20000 queue size 10
}
instance i41: M.C35 base id 0x50000 queue size 10
dictionary constant c21 = 22
module M {
constant c4 = 93
}
module M {
module N {
queued component C32 {
  command reg port cmdRegOut
  product send port productSendOut
  telemetry port tlmOut
  time get port timeGetOut
  product get port productGetOut
  event port eventOut
  command recv port cmdIn
  product request port productRequestOut
  param set port prmSetOut
  param get port prmGetOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  text event port textEventOut
  product record rec8: M.N.A9 array
  output port po29: [6] M.P26
  guarded command cmd0(a0: M.N.E15)
  sync input port pi24: K.P27
  product container cont0
  async command cmd16(a0: M.N.T10, a1: I64)
  product record rec0: M.N.E15
  output port po11: [2] M.N.P24
  sync command cmd7(a0: string size 9, a1: M.S2)
  product record rec32: K.E23
  output port po23: M.P25
  product record rec13: F32
  param prm13: U64 default 1
  async input port pi28: [2] M.N.P24
  product record rec30: F64 array
  sync command cmd4()
  param prm14: U16 default 1
  param prm19: I64 default 1
  param prm30: U32 default 1
  param prm23: I16 default 1
  product container cont3
  product record rec31: I16 array
  output port po8: [3] M.N.P24
  product record rec22: U8
  async input port pi12: [6] M.N.P24
  async command cmd10(a0: M.T6)
  product record rec2: S18
  match po9 with pi12
  async input port pi3: M.P25
  guarded input port pi25: [2] M.P25
  product record rec25: M.T6
  param prm28: I8 default 1
  product record rec7: M.E7 array
  sync command cmd3(a0: U8, a1: S18)
  guarded input port pi19: [3] K.P27
  guarded command cmd15()
  param prm15: U64 default 1
  output port po4: M.N.P24
  product record rec15: M.T6
  output port po26: [6] M.P26
  product record rec28: K.E11
  product record rec21: K.E11
  param prm0: F64 default 1
  product record rec17: M.S17 array
  product record rec12: M.S13 array
  guarded command cmd9(a0: U64, a1: M.AaS19)
  sync command cmd5()
  output port po5: [6] M.P26
  output port po1: M.P25
  guarded command cmd11(a0: M.S13)
  guarded input port pi17: [3] M.P25
  async input port pi6: M.P25
  guarded input port pi30: M.P25
  product record rec29: F64
  product record rec20: bool array
  async command cmd6(a0: U8, a1: S18)
  product record rec14: U8
  event ev3(a0: M.S2) severity activity high format "e {}"
  async command cmd12(a0: bool, a1: F64)
  sync input port pi15: [2] M.N.P24
  param prm21: F32 default 1
  param prm4: I16 default 1
  match po2 with pi25
  sync input port pi33: M.P25
  param prm8: F32 default 1
  param prm17: I16 default 1
  event ev0() severity diagnostic format "e"
  product record rec3: K.E11 array
  async command cmd2(a0: M.N.E15)
  output port po20: [1] K.P27
  match po8 with pi17
  output port po21: M.P25
  param prm16: I8 default 1
  param prm26: U16 default 1
  event ev1(a0: U32) severity diagnostic format "e {}"
  param prm27: U64 default 1
  param prm10: I8 default 1
  product record rec19: U16
  product record rec11: I64 array
  param prm11: U8 default 1
  param prm18: I64 default 1
  product container cont1
  param prm7: U8 default 1
  param prm20: U8 default 1
  match po11 with pi25
  product record rec18: M.AaA22 array
  output port po14: [3] M.P25
  product record rec27: string size 31 array
  param prm12: U8 default 1
  output port po27: [6] M.P25
  product record rec5: K.E11
  output port po9: [6] M.P25
  param prm29: I8 default 1
  async input port pi32: M.N.P24
  match po7 with pi13
  match po0 with pi18
  param prm1: F32 default 1
  product record rec6: M.N.S14
  param prm9: F64 default 1
  product record rec16: U32 array
  match po5 with pi12
  guarded command cmd13(a0: bool, a1: I8)
  product record rec9: bool
  async command cmd8()
  async input port pi10: M.P25
  output port po7: M.P26
  param prm32: U16 default 1
  product record rec23: U64
  sync input port pi13: M.P26
  output port po22: [1] M.P25
  product record rec1: M.S1
  param prm5: F64 default 1
  telemetry ch0: U16 update on change
  param prm24: U32 default 1
  param prm3: I64 default 1
  param prm33: I8 default 1
  param prm22: F32 default 1
  guarded input port pi16: [1] M.P25
  match po21 with pi24
  event ev2(a0: S18) severity warning low format "e {}"
  product record rec26: M.T6 array
  output port po2: [2] M.P26
  product container cont2
  product record rec10: M.N.T10 array
  param prm2: F32 default 1
  match po1 with pi16
  output port po0: [2] M.P26
  product record rec24: M.N.T10 array
  sync command cmd1()
  param prm25: U32 default 1
  product record rec4: I16 array
  async command cmd14(a0: M.S17, a1: M.S1)
  guarded input port pi18: [2] M.P26
  output port po31: [3] M.P25
  param prm6: U8 default 1
  param prm31: F64 default 1
}
}
}
module K {
port P27(a0: I8)
}
module M {
module N {
struct S5 { f5: I8, f0: [2] F32, f3: I64, f1: U16, f7: [1] U8, f6: U32, f2: [3] I32, f8: U64, f4: M.S2 }
}
}
