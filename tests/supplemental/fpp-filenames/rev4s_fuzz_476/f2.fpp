module M {
passive component C40 {
  sync product recv port productRecvIn
  param get port prmGetOut
  command resp port cmdResponseOut
  event port eventOut
  param set port prmSetOut
  command recv port cmdIn
  telemetry port tlmOut
  time get port timeGetOut
  product get port productGetOut
  command reg port cmdRegOut
  text event port textEventOut
  product request port productRequestOut
  product send port productSendOut
  telemetry ch3: M.AaA23 update on change
  telemetry ch7: U8
  param prm29: U64 default 1
  param prm24: U8 default 1
  param prm5: I32 default 1
  product container cont6
  param prm8: U32 default 1
  event ev3(a0: M.AaA23) severity activity high format "e {}"
  param prm22: U16 default 1
  product container cont7
  event ev14(a0: I32) severity diagnostic format "e {}"
  param prm2: U16 default 1
  telemetry ch14: M.N.AaS17 update on change
  param prm1: F64 default 1
  telemetry ch5: M.T24
  event ev8(a0: S8, a1: string size 29) severity diagnostic format "e {} {}"
  param prm10: I16 default 1
  param prm31: U32 default 1
  telemetry ch10: I32
  param prm25: U8 default 1
  telemetry ch4: U16
  event ev11() severity warning low format "e"
  event ev13(a0: M.T18) severity warning low format "e {}"
  product record rec16: I16
  event ev5() severity warning low format "e"
  sync command cmd3()
  param prm30: F64 default 1
  product container cont2
  param prm19: U32 default 1
  event ev0(a0: M.N.AaS17, a1: S8) severity warning low format "e {} {}"
  product record rec3: S8
  product record rec6: S8
  param prm12: U32 default 1
  event ev6(a0: M.E9, a1: M.S1) severity diagnostic format "e {} {}"
  telemetry ch13: I8
  param prm32: U32 default 1
  product record rec1: M.N.A13 array
  product record rec7: M.T18
  import K.If39
  param prm26: I64 default 1
  product container cont8
  product container cont10
  event ev15(a0: M.T24, a1: M.S7) severity diagnostic format "e {} {}"
  param prm28: U16 default 1
  param prm9: F64 default 1
  telemetry ch8: U32
  telemetry ch0: I16
  product record rec4: I64
  telemetry ch9: M.A3 update on change
  param prm13: F64 default 1
  product record rec9: U16
  telemetry ch16: F32
  param prm23: U64 default 1
  product record rec10: S19
  telemetry ch15: K.T10 update on change
  product container cont11
  telemetry ch11: string size 15 update on change
  param prm0: I64 default 1
  product record rec0: U8
  product container cont0
  product record rec11: I64
  param prm20: I64 default 1
  event ev1(a0: I64) severity diagnostic format "e {}"
  event ev9(a0: I8, a1: I64) severity warning low format "e {} {}"
  product container cont4
  product record rec2: U64
  product record rec14: I16 array
  param prm27: I8 default 1
  param prm14: I32 default 1
  event ev2(a0: M.T24) severity activity high format "e {}"
  guarded command cmd0()
  telemetry ch1: U8
  event ev16() severity activity high format "e"
  product record rec5: bool
  telemetry ch12: S8
  param prm4: I32 default 1
  sync command cmd2(a0: U32)
  param prm11: U8 default 1
  sync command cmd1(a0: AaE6, a1: M.T18)
  param prm15: I32 default 1
  product container cont1
  product record rec13: M.T24 array
  param prm16: I64 default 1
  product container cont9
  product record rec12: M.N.E16
  telemetry ch6: I64
  event ev10(a0: S8, a1: M.S7) severity warning low format "e {} {}"
  param prm7: U64 default 1
  telemetry ch2: I16 update on change
  event ev12(a0: K.T10, a1: I8) severity warning low format "e {} {}"
  param prm21: U64 default 1
  event ev4(a0: U32) severity activity high format "e {}"
  param prm17: I8 default 1
  product container cont5
  product container cont3
  param prm18: U32 default 1
  product record rec8: K.T10 array
  param prm6: I64 default 1
  event ev7() severity activity high format "e"
  param prm3: U64 default 1
  product record rec15: AaE6 array
}
}
module M {
dictionary struct S1 { f15: U16, f20: string size 23, f21: I32, f3: I8, f30: F64, f24: U8, f18: I32, f8: [3] I32, f16: I8, f12: I16, f11: [1] U32, f19: U8, f10: I16, f27: I16, f5: [3] I8, f25: U16, f9: I64, f2: F64, f17: I16, f6: F64, f13: I32, f32: [2] U32, f4: U64, f0: U8, f28: [2] U8, f1: U16, f31: I16, f14: [1] U32, f23: U64, f22: U32, f7: bool, f26: I64, f29: [2] I32 }
}
module M {
instance i46: K.C41 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module M {
instance i51: M.C40 base id 0xA0000
}
dictionary enum AaE6 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
include "inc.fppi"
module M {
module N {
instance i52: K.C41 base id 0xB0000 queue size 10 stack size 1024 priority 5
}
}
module M {
dictionary enum E5 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
}
module M {
module N {
enum E11: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
}
}
module M {
port P28(a0: M.N.AaS17, ref a1: I32)
}
module M {
module N {
port P26(a0: U8)
}
}
module M {
interface If38 {
  guarded input port x4i0: K.P25
  sync input port x4i1: [1] M.N.P26
  sync input port x4i2: [3] K.P25
  output port x4o3: K.P25
  output port x4o4: K.P27
  output port x4o5: [3] M.P28
  output port x4o6: M.N.P26
  sync input port x4i7: [2] M.N.P26
  sync input port x4i8: [3] M.P28
  guarded input port x4i9: [2] M.N.P26
  output port x4o10: [6] K.P27
  output port x4o11: [6] K.P27
  sync input port x4i12: [2] M.P28
  guarded input port x4i13: [6] K.P25
  output port x4o14: [6] M.P28
  guarded input port x4i15: K.P27
  sync input port x4i16: [1] K.P27
}
}
instance i44: M.C40 base id 0x30000
module M {
dictionary constant c12 = true
}
module K {
struct S22 { f1: F32, f0: U64 }
}
module M {
enum E9: I32 { K0, K1 }
}
module M {
module N {
enum E16: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
}
}
module M {
dictionary type T4 = M.A3
}
module K {
active component C41 {
  param get port prmGetOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  product send port productSendOut
  text event port textEventOut
  command recv port cmdIn
  telemetry port tlmOut
  product get port productGetOut
  event port eventOut
  product request port productRequestOut
  time get port timeGetOut
  command reg port cmdRegOut
  param set port prmSetOut
  output port po0: M.P28
  output port po1: [2] K.P25
  output port po2: K.P27
  output port po3: [2] K.P27
  sync input port pi4: [2] K.P27
  async input port pi5: [6] M.P28
  sync input port pi6: M.P28
  output port po7: K.P25
  output port po8: K.P27
  sync input port pi9: [1] K.P25
  output port po10: K.P25
  output port po11: [1] K.P25
  output port po12: M.P28
  async input port pi13: [6] K.P25
  async input port pi14: [2] K.P25
  guarded input port pi15: [6] K.P25
  output port po16: [6] M.P28
  telemetry ch0: I16 id 0x0 update on change
  telemetry ch1: F32 update on change
  telemetry ch2: M.AaA23
  telemetry ch3: string size 6 id 0x9 update on change
  telemetry ch4: M.N.A13 id 0xC
  event ev0() severity activity high format "e"
  event ev1(a0: string, a1: string) severity activity high format "e {} {}"
  event ev2() severity warning low id 0x6 format "e"
  event ev3(a0: M.E9) severity warning low id 0x9 format "e {}"
  event ev4(a0: M.T18, a1: M.A3) severity diagnostic id 0xC format "e {} {}"
  event ev5() severity activity high format "e"
  event ev6(a0: K.S22) severity activity high id 0x12 format "e {}"
  guarded command cmd0()
  async command cmd1()
  sync command cmd2(a0: M.S1)
  sync command cmd3(a0: M.N.E16)
  sync command cmd4(a0: I16, a1: I32)
  async command cmd5()
  sync command cmd6(a0: M.T4, a1: M.AaA23)
  sync command cmd7(a0: I16)
  guarded command cmd8(a0: M.A3, a1: I16)
  async command cmd9()
  async command cmd10(a0: M.T18, a1: M.AaA23)
  sync command cmd11()
  async command cmd12()
  sync command cmd13()
  guarded command cmd14(a0: M.AaA23)
  sync command cmd15(a0: I16)
  async command cmd16()
  param prm0: U64 default 1
  param prm1: U32 default 1
  param prm2: U8 default 1
  product record rec0: AaE6 id 0x0
  product record rec1: M.N.E16 array id 0x3
  product record rec2: M.N.A13 array
  product record rec3: M.S1 array
  product record rec4: U16 id 0xC
  product record rec5: F32 array id 0xF
  product record rec6: F64
  product record rec7: U32 array id 0x15
  product record rec8: M.S1 id 0x18
  product record rec9: K.S22 id 0x1B
  product record rec10: M.N.E11
  product record rec11: M.E5
  product record rec12: M.T18 array id 0x24
  product record rec13: F64
  product record rec14: string size 6 array id 0x2A
  product record rec15: AaE6
  product record rec16: M.T4
  product container cont0
  product container cont1 id 0x3
  internal port ip0(a0: I64)
  internal port ip1()
  internal port ip2(a0: I16, a1: M.T4)
  internal port ip3(a0: S19, a1: S8)
  internal port ip4()
  internal port ip5(a0: M.A3)
  internal port ip6(a0: K.S22)
  internal port ip7(a0: I32, a1: M.E9)
  internal port ip8(a0: M.AaA23, a1: M.T24)
}
}
struct S19 { f4: I16, f13: [2] M.A3, f10: [3] U8, f15: I64, f9: string size 23, f8: [1] I32, f5: I32, f14: M.A3, f11: U8, f7: F64, f3: M.T4, f16: U32, f12: U16, f1: U32, f6: U8, f0: I16, f2: string }
module M {
interface BBIf35 {
  sync input port x1i0: [2] M.P28
  output port x1o1: [2] K.P25
  guarded input port x1i2: [2] M.P28
  sync input port x1i3: [3] K.P27
  output port x1o4: [2] M.N.P26
  sync input port x1i5: [2] M.P28
  sync input port x1i6: [3] M.P28
  guarded input port x1i7: [6] K.P25
  sync input port x1i8: [6] K.P25
  output port x1o9: [6] M.P28
  output port x1o10: [2] K.P27
  sync input port x1i11: [1] M.P28
  sync input port x1i12: [2] K.P27
  output port x1o13: [3] M.N.P26
  output port x1o14: [1] M.P28
  guarded input port x1i15: [3] K.P27
  output port x1o16: [6] M.N.P26
}
}
