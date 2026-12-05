module M {
dictionary type T1 = F32
}
module M {
constant c2 = 30
}
module M {
type T3 = M.T1
}
module K {
dictionary struct S7 { f22: [3] M.T3, f2: I32, f12: S5, f26: S5, f13: M.AaE6, f14: I64, f33: I16, f19: U32, f16: [3] U32, f20: I32, f27: [3] M.T3, f10: S5, f11: I64, f23: [1] U16, f24: M.AaE6, f30: [1] U64, f21: I32, f7: M.T3, f29: I64, f32: M.AaE6, f15: I32, f4: I32, f0: F32, f17: I16, f5: [2] M.T1, f18: M.T3, f3: I16, f1: U32, f9: bool, f25: [1] F64, f6: M.T3, f28: I8, f8: U64, f31: [3] I16 }
}
module M {
struct S9 { f3: U8, f2: I64, f0: M.T3, f1: I8 }
}
module M {
constant c10 = M.N.c4
}
module M {
type T11 = K.T8
}
module M {
module N {
dictionary struct S12 { f1: I8, f4: I8, f2: I16, f0: F32, f3: F32, f5: F64 }
}
}
module K {
struct S14 { f3: [3] U64, f4: U16, f1: [3] S5, f0: [1] F32, f2: I32 }
}
module K {
enum AaE6: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
type AaT21 = K.S7
}
module K {
dictionary array A22 = [5] M.M
}
module M {
port P24(a0: M.AaE6)
}
module M {
module N {
port P25()
}
}
module M {
module N {
port P26(a0: F32, a1: F32)
}
}
module M {
port P28(ref a0: K.BBE20)
}
module K {
port P29(ref a0: U16, a1: M.S9, a2: F32)
}
module M {
active component AaC31 {
  command resp port cmdResponseOut
  text event port textEventOut
  sync product recv port productRecvIn
  event port eventOut
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  product send port productSendOut
  product get port productGetOut
  command recv port cmdIn
  command reg port cmdRegOut
  product request port productRequestOut
  param set port prmSetOut
  telemetry ch14: I32 update on change
  product record rec16: F64
  guarded command cmd10()
  product record rec14: M.S9
  event ev5() severity diagnostic format "e"
  guarded command cmd13()
  telemetry ch1: M.T3
  event ev12() severity diagnostic format "e"
  event ev3() severity warning low format "e"
  param prm13: I64 default 1
  guarded command cmd16(a0: U32, a1: U32)
  event ev16() severity activity high format "e"
  product record rec6: K.BBE20
  param prm4: U16 default 1
  product record rec3: M.AaE6 array
  output port po2: [3] K.P29
  async command cmd11()
  product record rec15: M.E23
  param prm5: U8 default 1
  async command cmd7(a0: M.AaT21)
  product record rec9: M.T1
  product record rec0: U32
  async command cmd12()
  param prm10: U16 default 1
  param prm8: U64 default 1
  guarded command cmd4(a0: K.S7)
  async command cmd14(a0: bool)
  guarded command cmd0()
  event ev2(a0: M.A13, a1: M.T3) severity activity high format "e {} {}"
  telemetry ch16: F64
  product record rec2: F64
  event ev1(a0: U8) severity activity high format "e {}"
  async command NOP
  guarded input port pi1: [2] M.N.P25
  telemetry ch0: I64 update on change
  telemetry ch2: F64
  telemetry ch3: I32
  product record rec13: I8
  param prm7: U32 default 1
  param prm16: U64 default 1
  event ev4(a0: M.T3) severity diagnostic format "e {}"
  param prm14: U16 default 1
  param prm9: I64 default 1
  param prm12: I64 default 1
  event ev0() severity warning low format "e"
  param prm6: I32 default 1
  telemetry ch15: U32
  product record rec12: M.S16
  telemetry ch13: M.T11
  async command cmd2(a0: U8)
  product record rec1: I16
  product record rec10: M.S16
  product record rec11: I16 array
  event ev9(a0: string size 5, a1: K.S14) severity warning low format "e {} {}"
  event ev7(a0: F32, a1: U8) severity warning low format "e {} {}"
  product record rec8: K.BBE20
  product record rec4: M.T1
  async command cmd8(a0: K.A22, a1: I64)
  param prm3: U64 default 1
  telemetry ch11: F64
  product container cont0
  param prm0: I64 default 1
  async command cmd6()
  async command cmd15()
  output port po3: M.N.P26
  event ev15(a0: I16) severity diagnostic format "e {}"
  param prm2: U32 default 1
  param prm11: U64 default 1
  output port po0: [3] M.P27
  telemetry ch5: I64 update on change
  sync command cmd5(a0: S18)
  telemetry ch10: I32 update on change
  event ev10() severity activity high format "e"
  event ev11(a0: M.S16, a1: M.N.S12) severity warning low format "e {} {}"
  param prm15: U16 default 1
  telemetry ch7: I32 update on change
  telemetry ch9: F32 update on change
  param prm1: I32 default 1
  product record rec7: U16
  event ev13(a0: F64) severity warning low format "e {}"
  sync command cmd3()
  telemetry ch12: U8 update on change
  telemetry ch6: I8
  event ev8(a0: M.N.S12) severity activity high format "e {}"
  telemetry ch4: I64 update on change
  product record rec5: U16
  telemetry ch8: M.E23 update on change
  sync command cmd1(a0: M.S16, a1: M.N.S12)
  event ev6() severity activity high format "e"
  guarded command cmd9(a0: K.S7)
  event ev14(a0: I64) severity activity high format "e {}"
}
}
instance i32: M.AaC31 base id 0x10000 queue size 10 stack size 1024 priority 5
module M {
instance i33: M.AaC31 base id 0x20000 queue size 10 stack size 1024 priority 5
}
instance i37: M.AaC31 base id 0x60000 queue size 10 stack size 1024 priority 5
