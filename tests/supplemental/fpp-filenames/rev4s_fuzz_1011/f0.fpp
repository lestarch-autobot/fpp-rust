module M {
struct S2 { f1: I8, f0: I64, f2: U16, f3: F32 }
}
dictionary struct BBS4 { f2: U16, f3: U16, f0: U32, f1: I16 }
module M {
array A5 = [3] U16
}
module M {
module N {
constant c7 = 2
}
}
module M {
dictionary enum E8: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module K {
dictionary struct S9 { f1: M.N.E3, f0: [3] U16, f4: M.A5, f3: U32, f2: F32 }
}
module M {
dictionary type AaT10 = M.E8
}
module M {
port P12(ref a0: U32, a1: BBS4)
}
module K {
passive component C19 {
  param set port prmSetOut
  event port eventOut
  command reg port cmdRegOut
  command recv port cmdIn
  telemetry port tlmOut
  text event port textEventOut
  product get port productGetOut
  product request port productRequestOut
  command resp port cmdResponseOut
  product send port productSendOut
  param get port prmGetOut
  time get port timeGetOut
  sync product recv port productRecvIn
  guarded input port pi0: M.P15
  output port po1: [2] M.N.P16
  output port po2: [2] M.N.P16
  sync input port pi3: [3] P13
  sync input port pi4: [3] M.N.P16
  output port po5: [2] P13
  guarded input port pi6: [3] M.N.P16
  sync input port pi7: [3] M.P12
  sync input port pi8: P14
  telemetry ch0: U64
  telemetry ch1: I16
  telemetry ch2: F32
  telemetry ch3: M.A5
  telemetry ch4: M.S2 update on change
  telemetry ch5: M.A5 id 0xF update on change
  telemetry ch6: I16 id 0x12
  telemetry ch7: U64
  telemetry ch8: F32
  event ev0(a0: M.A5) severity activity high id 0x0 format "e {}"
  event ev1() severity diagnostic id 0x3 format "e"
  event ev2(a0: U16, a1: U64) severity diagnostic format "e {} {}"
  event ev3(a0: M.AaT10, a1: M.AaT10) severity diagnostic format "e {} {}"
  event ev4(a0: M.AaT10, a1: M.AaT10) severity warning low id 0xC format "e {} {}"
  event ev5(a0: bool, a1: M.AaT10) severity warning low format "e {} {}"
  event ev6(a0: M.S2, a1: M.N.E3) severity diagnostic id 0x12 format "e {} {}"
  event ev7(a0: M.A5, a1: bool) severity warning low format "e {} {}"
  event ev8(a0: F32, a1: U8) severity diagnostic format "e {} {}"
  param prm0: F32 default 1
  param prm1: I64 default 1 id 0x3
  param prm2: F32 default 1 id 0x6
  param prm3: F32 default 1 id 0x9
  param prm4: I8 default 1
  param prm5: U16 default 1 id 0xF
  param prm6: F64 default 1
  param prm7: U16 default 1 id 0x15
  param prm8: I32 default 1
  product record rec0: M.S2
  product record rec1: U64
  product record rec2: M.A5 id 0x6
  product record rec3: M.N.A6 array id 0x9
  product record rec4: M.N.A6 array id 0xC
  product record rec5: M.A5
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
}
}
module M {
active component C20 {
  product request port productRequestOut
  command resp port cmdResponseOut
  product get port productGetOut
  product send port productSendOut
  event port eventOut
  text event port textEventOut
  telemetry port tlmOut
  command reg port cmdRegOut
  command recv port cmdIn
  param set port prmSetOut
  sync product recv port productRecvIn
  param get port prmGetOut
  time get port timeGetOut
  param prm32: U64 default 1
  event ev5(a0: I8, a1: M.N.E3) severity warning low format "e {} {}"
  param prm2: I32 default 1
  product container cont8
  async command NOP
  product record rec10: BBS4
  param prm31: I32 default 1
  product record rec11: I64
  param prm4: U8 default 1
  param prm20: U16 default 1
  product container cont1
  event ev2(a0: I8) severity diagnostic format "e {}"
  product container cont7
  product record rec14: K.S9 array
  product record rec7: K.S9
  product record rec5: M.S2
  product record rec4: K.S9 array
  param prm29: I16 default 1
  event ev1(a0: F64, a1: M.A11) severity activity high format "e {} {}"
  param prm13: U32 default 1
  telemetry ch1: BBS4
  product container cont4
  param prm26: U16 default 1
  param prm21: I16 default 1
  telemetry ch2: I32 update on change
  param prm27: U16 default 1
  param prm23: U8 default 1
  param prm6: F32 default 1
  product record rec8: I8
  product record rec3: U64
  param prm19: U8 default 1
  product container cont2
  product container cont3
  product record rec2: string
  sync input port pi1: [2] P13
  param prm28: I16 default 1
  param prm10: U16 default 1
  param prm17: I64 default 1
  product record rec15: F64
  param prm7: U32 default 1
  param prm9: F32 default 1
  param prm18: I32 default 1
  param prm16: I32 default 1
  param prm8: F32 default 1
  product record rec16: M.A5 array
  param prm30: F64 default 1
  param prm1: I16 default 1
  param prm14: I32 default 1
  param prm22: U32 default 1
  param prm12: F32 default 1
  param prm5: I16 default 1
  event ev0(a0: M.A11, a1: K.S9) severity activity high format "e {} {}"
  product record rec13: U16
  product record rec9: M.A11
  param prm3: U8 default 1
  event ev3() severity diagnostic format "e"
  sync input port pi0: [3] P13
  product container cont5
  product record rec12: M.E8 array
  product record rec1: M.E8 array
  param prm15: U16 default 1
  param prm24: U64 default 1
  param prm0: U32 default 1
  param prm11: U16 default 1
  product record rec6: M.N.E3
  telemetry ch0: M.S2
  product container cont6
  product container cont0
  event ev4(a0: M.A11, a1: U16) severity warning low format "e {} {}"
  guarded command cmd0(a0: M.A11, a1: bool)
  product record rec0: I16
  param prm25: I64 default 1
}
}
module M {
instance i25: K.C19 base id 0x50000
}
module M {
module N {
instance i27: C18 base id 0x70000 queue size 10
}
}
module M {
instance i28: K.C19 base id 0x80000
}
