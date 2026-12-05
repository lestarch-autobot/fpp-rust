module K {
dictionary enum E2: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
dictionary array AaA4 = [6] bool
}
passive component C27 {
  command resp port cmdResponseOut
  product get port productGetOut
  command reg port cmdRegOut
  text event port textEventOut
  sync product recv port productRecvIn
  param get port prmGetOut
  time get port timeGetOut
  command recv port cmdIn
  product request port productRequestOut
  telemetry port tlmOut
  param set port prmSetOut
  event port eventOut
  product send port productSendOut
  output port po0: [1] M.P13
  sync input port pi1: [3] M.P15
  guarded input port pi2: [2] M.P13
  sync input port pi3: [6] M.P13
  output port po4: M.P13
  import K.If21
  telemetry ch0: M.E9 id 0x0
  telemetry ch1: U32 update on change
  telemetry ch2: I32 id 0x6
  telemetry ch3: I8
  telemetry ch4: U32
  telemetry ch5: I64 id 0xF
  telemetry ch6: U64 update on change
  telemetry ch7: E11
  telemetry ch8: F32
  event ev0(a0: M.AaA4) severity diagnostic format "e {}"
  event ev1(a0: E11) severity warning low format "e {}"
  event ev2() severity activity high id 0x6 format "e"
  event ev3() severity activity high format "e"
  event ev4(a0: I8) severity activity high id 0xC format "e {}"
  event ev5(a0: M.E9) severity warning low format "e {}"
  event ev6(a0: U8, a1: bool) severity diagnostic id 0x12 format "e {} {}"
  event ev7(a0: M.E9, a1: F64) severity warning low id 0x15 format "e {} {}"
  event ev8(a0: E11, a1: E11) severity warning low id 0x18 format "e {} {}"
  guarded command cmd0(a0: bool)
  param prm0: U16 default 1
  param prm1: I64 default 1
  param prm2: F32 default 1 id 0x6
  param prm3: I32 default 1
  param prm4: F32 default 1
  param prm5: U8 default 1 id 0xF
  param prm6: I32 default 1
  param prm7: I32 default 1 id 0x15
  param prm8: I8 default 1
  param prm9: I16 default 1 id 0x1B
  param prm10: F32 default 1
  param prm11: I64 default 1
  param prm12: U64 default 1 id 0x24
  param prm13: U64 default 1 id 0x27
  param prm14: I64 default 1
  param prm15: U64 default 1
  param prm16: I8 default 1
  product record rec0: string id 0x0
  product record rec1: K.S1
  product record rec2: M.AaA4 array id 0x6
  product record rec3: K.E2 array id 0x9
  product record rec4: bool
  product record rec5: M.N.E3
  product record rec6: U64 id 0x12
  product record rec7: U8
  product record rec8: I8 id 0x18
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8
  product container cont9 id 0x1B
  product container cont10
  product container cont11
  product container cont12 id 0x24
  product container cont13
  product container cont14 id 0x2A
  product container cont15
  product container cont16
  product container cont17
  product container cont18 id 0x36
  product container cont19
  product container cont20
  product container cont21
  product container cont22 id 0x42
  product container cont23
  product container cont24 id 0x48
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27
  product container cont28 id 0x54
  product container cont29
  product container cont30 id 0x5A
  product container cont31 id 0x5D
  product container cont32 id 0x60
  product container cont33
}
module M {
module N {
instance Aai32: C27 base id 0x50000
}
}
