module K {
dictionary struct S3 { f4: I32, f0: M.N.A2, f5: M.N.S1, f3: I8, f6: M.N.A2, f2: U16, f1: U32 }
}
module K {
interface If23 {
  output port x4o0: [3] M.N.P14
  output port x4o1: M.N.P15
  output port x4o2: [2] M.N.P14
  guarded input port x4i3: [6] M.P16
  output port x4o4: [3] M.N.P15
  output port x4o5: [6] M.N.P14
  sync input port x4i6: [6] M.P13
}
}
module M {
interface If19 {
  guarded input port x0i0: M.P16
  sync input port x0i1: M.P13
  output port x0o2: M.P16
  output port x0o3: M.P16
  output port x0o4: [3] M.P16
  output port x0o5: [3] M.P16
  sync input port x0i6: [6] M.N.P14
  output port x0o7: [3] K.AaP17
  sync input port x0i8: [2] M.N.P15
}
}
module M {
port P13(a0: K.E4, a1: I8, ref a2: M.AaA9)
}
passive component C25 {
  product send port productSendOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  param get port prmGetOut
  command recv port cmdIn
  text event port textEventOut
  product get port productGetOut
  command reg port cmdRegOut
  param set port prmSetOut
  product request port productRequestOut
  event port eventOut
  command resp port cmdResponseOut
  time get port timeGetOut
  output port po0: [6] M.P13
  sync input port pi1: [3] M.P13
  guarded input port pi2: K.AaP17
  output port po3: K.AaP17
  guarded input port pi4: [2] M.P16
  output port po5: M.P16
  sync input port pi6: [2] M.P16
  guarded input port pi7: M.N.P14
  sync input port pi8: [6] M.N.P15
  guarded input port pi9: M.P13
  output port po10: [3] K.AaP17
  output port po11: [2] M.P16
  import M.If22
  telemetry ch0: M.N.A6 id 0x0 update on change
  telemetry ch1: M.E12 update on change
  telemetry ch2: bool id 0x6 update on change
  telemetry ch3: E5
  telemetry ch4: M.AaA9
  event ev0(a0: string size 9) severity warning low format "e {}"
  event ev1() severity activity high id 0x3 format "e"
  guarded command cmd0(a0: M.N.S1, a1: M.N.A2)
  sync command cmd1()
  guarded command cmd2(a0: I32)
  sync command cmd3(a0: M.N.A6)
  guarded command cmd4(a0: string size 27)
  param prm0: U16 default 1 id 0x0
  param prm1: I16 default 1
  param prm2: U16 default 1 id 0x6
  param prm3: I8 default 1 id 0x9
  param prm4: F64 default 1
  param prm5: I64 default 1
  param prm6: I32 default 1
  param prm7: U64 default 1
  param prm8: U32 default 1
  param prm9: U64 default 1 id 0x1B
  param prm10: U32 default 1 id 0x1E
  param prm11: F32 default 1
  param prm12: U64 default 1
  param prm13: U8 default 1
  param prm14: I16 default 1
  param prm15: I16 default 1
  param prm16: U16 default 1 id 0x30
  param prm17: U16 default 1
  param prm18: I64 default 1 id 0x36
  param prm19: U16 default 1 id 0x39
  param prm20: I8 default 1 id 0x3C
  param prm21: I8 default 1 id 0x3F
  param prm22: U64 default 1
  param prm23: U64 default 1
  param prm24: I64 default 1 id 0x48
  param prm25: U16 default 1
  param prm26: I64 default 1 id 0x4E
  param prm27: U32 default 1
  param prm28: F64 default 1 id 0x54
  param prm29: F64 default 1 id 0x57
  param prm30: F32 default 1 id 0x5A
  param prm31: U32 default 1
  param prm32: I16 default 1
  product record rec0: M.E12
  product record rec1: M.S11 array
  product record rec2: F32
  product record rec3: M.N.S1 array id 0x9
  product record rec4: M.S11
  product record rec5: string size 1
  product record rec6: I16
  product record rec7: M.N.S1 array id 0x15
  product record rec8: M.N.A2
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4
  product container cont5 id 0xF
  product container cont6
}
include "inc.fppi"

