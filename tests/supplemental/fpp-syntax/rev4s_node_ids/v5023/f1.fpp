module M {
interface If16 {
  sync input port x0i0: [3] K.P15
  guarded input port x0i1: [3] K.P15
  guarded input port x0i2: K.P15
  output port x0o3: [3] K.P15
  sync input port x0i4: K.P15
  output port x0o5: [2] K.P15
  guarded input port x0i6: [6] K.P15
  guarded input port x0i7: K.P15
  guarded input port x0i8: [2] K.P15
  guarded input port x0i9: [2] K.P15
  sync input port x0i10: [6] K.P15
  output port x0o11: [6] K.P15
  output port x0o12: [2] K.P15
  guarded input port x0i13: [3] K.P15
  output port x0o14: [6] K.P15
  output port x0o15: [2] K.P15
  output port x0o16: [3] K.P15
}
}
array A11 = [3] I8
module M {
dictionary struct S6 { f2: I32, f1: I32, f0: U8 }
}
active component C18 {
  param set port prmSetOut
  telemetry port tlmOut
  command recv port cmdIn
  command resp port cmdResponseOut
  product request port productRequestOut
  param get port prmGetOut
  product send port productSendOut
  time get port timeGetOut
  product get port productGetOut
  event port eventOut
  sync product recv port productRecvIn
  text event port textEventOut
  command reg port cmdRegOut
  sync input port pi0: [3] K.P15
  product record rec0: F32 array
  sync command cmd8()
  sync input port pi4: [6] K.P15
  guarded command cmd3(a0: M.S6)
  async command NOP
  product container cont9
  product container cont4
  guarded command cmd5(a0: M.N.S2)
  telemetry ch3: I64
  event ev0() severity warning low format "e"
  telemetry ch4: M.S6 update on change
  param prm2: U16 default 1
  product container cont8
  product container cont14
  product record rec2: U16
  output port po2: [6] K.P15
  sync command cmd0(a0: K.A9, a1: bool)
  guarded command cmd6(a0: K.BBS5)
  product container cont12
  product container cont13
  param prm0: F64 default 1
  output port po1: K.P15
  product container cont0
  sync command cmd7(a0: K.BBS5)
  product container cont7
  param prm1: U32 default 1
  product container cont2
  sync input port pi6: K.P15
  product container cont15
  product container cont6
  output port po5: [6] K.P15
  telemetry ch2: U64 update on change
  product container cont10
  product container cont5
  product container cont11
  product container cont3
  product record rec1: I16
  telemetry ch1: I64 update on change
  guarded command cmd2(a0: E3, a1: K.T1)
  product container cont16
  telemetry ch0: U8
  guarded input port pi3: [3] K.P15
  guarded command cmd1(a0: M.N.E4)
  product container cont1
  guarded command cmd4(a0: K.T1, a1: K.BBS5)
}
dictionary enum E3: U8 { K0, K1, K2 }
module M {
module N {
constant c12 = [0, 1]
}
}
module M {
module N {
enum E4 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
}
}
module M {
instance i24: C18 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module K {
struct BBS5 { f2: U64, f10: U32, f16: I64, f13: I32, f5: U32, f9: U8, f1: [1] M.N.E4, f14: K.T1, f12: F32, f15: F32, f4: M.N.S2, f8: I16, f0: U8, f11: M.N.S2, f3: I64, f6: I16, f7: I8 }
}
module M {
queued component AaC19 {
  text event port textEventOut
  product send port productSendOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  product get port productGetOut
  sync product recv port productRecvIn
  event port eventOut
  product request port productRequestOut
  time get port timeGetOut
  command recv port cmdIn
  telemetry port tlmOut
  param set port prmSetOut
  param get port prmGetOut
  async command NOP
  telemetry ch0: F64 id 0x0 update on change
  telemetry ch1: E3 update on change
  event ev0(a0: F32) severity warning low format "e {}"
  event ev1() severity activity high id 0x3 format "e"
  event ev2() severity warning low format "e"
  sync command cmd0()
  sync command cmd1()
  guarded command cmd2(a0: I8, a1: M.N.S2)
  sync command cmd3()
  sync command cmd4(a0: K.BBS5)
  sync command cmd5(a0: M.N.E4)
  async command cmd6(a0: K.BBS5)
  async command cmd7(a0: K.T1, a1: U8)
  guarded command cmd8(a0: I32, a1: string size 32)
  async command cmd9(a0: I16, a1: A11)
  sync command cmd10(a0: M.S6, a1: M.N.E4)
  async command cmd11(a0: bool, a1: K.A9)
  async command cmd12(a0: M.S6, a1: U8)
  guarded command cmd13(a0: K.T1)
  sync command cmd14(a0: M.N.E4, a1: M.N.E4)
  sync command cmd15(a0: F32, a1: K.BBS5)
  guarded command cmd16(a0: U16)
  param prm0: I8 default 1
  param prm1: U32 default 1
  param prm2: U64 default 1
  param prm3: F32 default 1
  param prm4: I64 default 1 id 0xC
  param prm5: U32 default 1 id 0xF
  param prm6: I64 default 1 id 0x12
  param prm7: U64 default 1
  param prm8: F32 default 1
  param prm9: I16 default 1 id 0x1B
  param prm10: U16 default 1
  param prm11: I16 default 1
  param prm12: U8 default 1
  param prm13: I64 default 1
  param prm14: U64 default 1 id 0x2A
  param prm15: I8 default 1 id 0x2D
  param prm16: F32 default 1 id 0x30
  product record rec0: A11 array id 0x0
  product record rec1: K.A9 array id 0x3
  product record rec2: K.A9
  product record rec3: I8 id 0x9
  product record rec4: K.E8 array
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18
  product container cont19 id 0x39
  product container cont20
  product container cont21
  product container cont22
  product container cont23
  product container cont24
  product container cont25
  product container cont26 id 0x4E
  product container cont27
  product container cont28 id 0x54
  product container cont29 id 0x57
  product container cont30 id 0x5A
  product container cont31 id 0x5D
  product container cont32
  internal port ip0(a0: K.A9, a1: string size 22)
  internal port ip1(a0: A11)
  internal port ip2(a0: K.T1)
  internal port ip3(a0: I16, a1: I16)
  internal port ip4(a0: M.N.S2)
  internal port ip5(a0: M.S6)
  internal port ip6(a0: U8, a1: K.BBS5)
  internal port ip7(a0: M.N.S2)
  internal port ip8()
}
}
module M {
module N {
instance i23: M.AaC19 base id 0x40000 queue size 10
}
}
