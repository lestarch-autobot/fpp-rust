module M {
constant c6 = [0, 1, 2, 3, 4]
}
module M {
struct S10 { f0: U8, f1: U64, f2: U8 } default { f1 = 2, f0 = 4 }
}
module M {
constant c12 = 1.5
}
array A15 = [1] I32
module M {
struct S16 { f0: F64, f1: [2] I64 }
}
dictionary struct AaS17 { f4: F64, f0: M.S16, f3: S9, f1: K.S1, f2: I32 }
module M {
port P22(a0: F32, ref a1: S9, a2: I16)
}
module M {
passive component C32 {
  event port eventOut
  command reg port cmdRegOut
  product get port productGetOut
  product send port productSendOut
  command recv port cmdIn
  product request port productRequestOut
  time get port timeGetOut
  sync product recv port productRecvIn
  param get port prmGetOut
  param set port prmSetOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  text event port textEventOut
  output port po0: [1] K.BBP25
  guarded input port pi1: [3] P21
  output port po2: [2] P21
  output port po3: M.N.P23
  import M.If28
  telemetry ch0: AaS17 update on change
  telemetry ch1: I64 update on change
  telemetry ch2: I16 update on change
  event ev0() severity warning low id 0x0 format "e"
  event ev1() severity diagnostic id 0x3 format "e"
  event ev2(a0: M.S10, a1: M.S16) severity warning low id 0x6 format "e {} {}"
  sync command cmd0(a0: M.E13, a1: AaS17)
  param prm0: U8 default 1
  param prm1: I8 default 1 id 0x3
  param prm2: F64 default 1 id 0x6
  param prm3: U64 default 1
  param prm4: I16 default 1 id 0xC
  param prm5: U64 default 1 id 0xF
  param prm6: I16 default 1 id 0x12
  param prm7: I64 default 1
  param prm8: I32 default 1
  product record rec0: K.S2
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6
  product container cont7
  product container cont8
}
}
module M {
queued component C34 {
  text event port textEventOut
  time get port timeGetOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  command recv port cmdIn
  product get port productGetOut
  product send port productSendOut
  command reg port cmdRegOut
  telemetry port tlmOut
  param set port prmSetOut
  product request port productRequestOut
  param get port prmGetOut
  event port eventOut
  state machine instance smi3: M.SM26
  param prm25: I8 default 1
  state machine instance smi5: M.SM27
  output port po8: [2] M.P20
  param prm16: F32 default 1
  param prm22: U64 default 1
  product container cont6
  param prm31: I16 default 1
  param prm0: I64 default 1
  param prm19: F64 default 1
  telemetry ch1: U32
  state machine instance smi6: M.SM26
  param prm7: I16 default 1
  product container cont5
  sync command cmd3(a0: K.S18)
  product record rec0: I32
  param prm24: I16 default 1
  sync input port pi4: [6] M.N.P23
  param prm4: I16 default 1
  state machine instance smi4: M.SM26
  telemetry ch4: I32 update on change
  guarded command cmd1(a0: AaS17)
  sync command cmd0(a0: U32)
  param prm27: I64 default 1
  product record rec1: F64
  guarded command cmd5()
  param prm23: I16 default 1
  param prm1: U32 default 1
  product record rec5: S9
  sync input port pi3: [2] M.P22
  param prm12: U32 default 1
  product record rec8: F64
  param prm8: F64 default 1
  product record rec6: U32 array
  state machine instance smi0: M.SM27
  product record rec4: S9
  state machine instance smi1: M.SM26
  param prm15: U32 default 1
  param prm26: F64 default 1
  telemetry ch2: bool update on change
  param prm10: F64 default 1
  sync input port pi2: [6] M.P20
  sync input port pi7: [2] M.N.P23
  param prm20: F32 default 1
  product record rec3: K.S2 array
  param prm13: U64 default 1
  telemetry ch3: I32
  state machine instance smi8: M.SM27
  output port po1: [1] K.BBP25
  sync command cmd2(a0: M.S7, a1: K.S2)
  param prm17: I16 default 1
  param prm28: F32 default 1
  param prm5: I64 default 1
  param prm21: I32 default 1
  event ev1(a0: T8, a1: K.S18) severity warning low format "e {} {}"
  product container cont4
  product container cont0
  param prm11: F64 default 1
  output port po6: [3] M.N.P24
  sync command cmd6()
  param prm18: F32 default 1
  param prm9: U8 default 1
  product container cont2
  async command cmd4()
  product container cont1
  telemetry ch0: F32 update on change
  param prm6: U8 default 1
  product container cont3
  param prm2: I64 default 1
  param prm3: I32 default 1
  async input port pi0: [2] P21
  event ev3(a0: M.S16) severity activity high format "e {}"
  product record rec2: I64
  product record rec7: U16
  output port po5: M.N.P23
  param prm29: F32 default 1
  event ev2(a0: K.S1) severity activity high format "e {}"
  event ev4() severity warning low format "e"
  param prm30: I32 default 1
  param prm14: U8 default 1
  event ev0(a0: K.S2, a1: U16) severity activity high format "e {} {}"
  state machine instance smi2: M.SM27
  param prm32: I16 default 1
  state machine instance smi7: M.SM26
}
}
module M {
instance i35: M.C32 base id 0x10000
}
module K {
instance i40: C31 base id 0x60000 queue size 10
}
instance i41: M.C34 base id 0x70000 queue size 10
module M {
module N {
instance i43: C30 base id 0x90000
}
}
module M {
instance i45: M.C32 base id 0xB0000
}
module M {
module N {
instance i46: M.C34 base id 0xC0000 queue size 10
}
}
module M {
instance i52: BBC29 base id 0x120000 queue size 10
}
module M {
instance i57: C31 base id 0x170000 queue size 10
}
module M {
instance i58: C30 base id 0x180000
}
module K {
instance i64: M.C34 base id 0x1E0000 queue size 10
}
