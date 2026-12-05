module M {
constant Aac2 = [0]
}
module M {
type T3 = I64
}
struct S4 { f0: [1] U8 } default { f0 = 4 }
module M {
dictionary struct AaS5 { f0: M.T3 }
}
module M {
type T6 = K.E1
}
dictionary struct S8 { f1: F64, f2: U8, f3: [2] F32, f0: I32, f4: F32 }
struct S9 { f11: U8, f0: U64, f7: U16, f4: I32, f9: [1] I8, f3: [3] U32, f1: U16, f6: I16, f10: I64, f5: U64, f8: I8, f2: I16 }
constant c10 = K.E1.K6
module M {
module N {
dictionary struct S11 { f0: S4, f2: F32, f1: F32, f3: F64, f4: I64 }
}
}
struct AaS13 { f4: U8, f1: U64, f3: [2] U32, f2: I8, f0: F64 }
module M {
module N {
struct S15 { f5: I32, f6: K.BBS7, f3: U8, f1: I32, f0: [1] K.BBS7, f2: F64, f4: U8 }
}
}
module M {
port P22(ref a0: I8, a1: M.S19, a2: M.S19)
}
module M {
interface If23 {
  sync input port x0i0: [2] M.P22
  guarded input port x0i1: [3] M.P21
  sync input port x0i2: M.P22
  sync input port x0i3: [3] M.P22
  sync input port x0i4: [2] M.P21
}
}
queued component C25 {
  event port eventOut
  product get port productGetOut
  product request port productRequestOut
  command resp port cmdResponseOut
  text event port textEventOut
  param set port prmSetOut
  command reg port cmdRegOut
  command recv port cmdIn
  time get port timeGetOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  product send port productSendOut
  param get port prmGetOut
  param prm15: U16 default 1
  product record rec1: I8
  telemetry ch2: K.S14 update on change
  sync input port pi7: [2] M.P21
  param prm1: U32 default 1
  param prm33: I16 default 1
  param prm16: I32 default 1
  param prm5: I8 default 1
  event ev0() severity activity high format "e"
  param prm29: I16 default 1
  event ev6() severity activity high format "e"
  param prm8: I8 default 1
  async command cmd3(a0: bool, a1: M.AaS5)
  param prm27: F64 default 1
  param prm13: U64 default 1
  param prm7: F32 default 1
  async input port pi1: [6] M.P21
  output port po9: [2] M.P21
  event ev1() severity warning low format "e"
  product container cont0
  product record rec2: M.N.S11 array
  param prm12: U16 default 1
  async command cmd6(a0: U16, a1: U16)
  async command cmd1()
  internal port ip0(a0: F64, a1: string)
  param prm2: I32 default 1
  param prm31: U8 default 1
  sync input port pi8: [2] M.P21
  telemetry ch3: U32 update on change
  param prm30: F32 default 1
  telemetry ch5: M.AaS5 update on change
  param prm4: U16 default 1
  sync command cmd2()
  product record rec4: AaS13
  product record rec3: K.S14 array
  param prm32: I8 default 1
  output port po3: [6] M.P22
  product container cont3
  param prm25: I64 default 1
  event ev2(a0: I32, a1: M.N.S15) severity warning low format "e {} {}"
  param prm3: U64 default 1
  param prm19: U16 default 1
  param prm21: F32 default 1
  product container cont4
  output port po2: [2] M.P22
  async command cmd4()
  telemetry ch4: F64
  product container cont1
  param prm6: U16 default 1
  param prm20: U64 default 1
  product container cont2
  telemetry ch0: U64 update on change
  async command cmd5(a0: U64, a1: U8)
  sync input port pi11: [2] M.P21
  event ev4() severity activity high format "e"
  event ev3() severity warning low format "e"
  param prm14: I8 default 1
  param prm11: U8 default 1
  param prm9: I64 default 1
  output port po5: [2] M.P22
  param prm24: I16 default 1
  param prm23: I8 default 1
  param prm10: I32 default 1
  telemetry ch8: I32 update on change
  param prm0: I8 default 1
  output port po6: [6] M.P22
  param prm22: I16 default 1
  telemetry ch6: M.T3 update on change
  param prm26: U64 default 1
  param prm17: F64 default 1
  output port po4: [2] M.P22
  product record rec0: M.T6 array
  output port po10: M.P21
  event ev5(a0: F64, a1: I8) severity warning low format "e {} {}"
  telemetry ch7: S9 update on change
  async command cmd0()
  telemetry ch1: S9 update on change
  output port po0: [1] M.P22
  param prm18: U8 default 1
  param prm28: I8 default 1
}
interface If24 {
  output port x1o0: M.P22
  sync input port x1i1: M.P21
  output port x1o2: [6] M.P21
  sync input port x1i3: [3] M.P22
  guarded input port x1i4: M.P21
  guarded input port x1i5: M.P22
}
module M {
queued component C27 {
  product send port productSendOut
  param set port prmSetOut
  product get port productGetOut
  command recv port cmdIn
  time get port timeGetOut
  command reg port cmdRegOut
  telemetry port tlmOut
  product request port productRequestOut
  command resp port cmdResponseOut
  param get port prmGetOut
  sync product recv port productRecvIn
  text event port textEventOut
  event port eventOut
  output port po0: [3] M.P21
  output port po1: [2] M.P22
  output port po2: [6] M.P22
  output port po3: [6] M.P22
  output port po4: M.P22
  guarded input port pi5: [2] M.P22
  guarded input port pi6: M.P22
  output port po7: [6] M.P21
  guarded input port pi8: [6] M.P21
  output port po9: [2] M.P22
  async input port pi10: [6] M.P21
  sync input port pi11: M.P22
  import M.If24
  telemetry ch0: I8
  telemetry ch1: M.N.S11 id 0x3 update on change
  telemetry ch2: F64
  telemetry ch3: I8
  telemetry ch4: K.S14 id 0xC update on change
  telemetry ch5: M.T3 update on change
  telemetry ch6: bool id 0x12 update on change
  telemetry ch7: U32 update on change
  telemetry ch8: U32
  event ev0(a0: S8) severity diagnostic format "e {}"
  event ev1(a0: S9) severity activity high format "e {}"
  event ev2(a0: I64, a1: F64) severity diagnostic id 0x6 format "e {} {}"
  event ev3(a0: K.BBS7, a1: M.AaS5) severity activity high format "e {} {}"
  guarded command cmd0()
  sync command cmd1()
  sync command cmd2(a0: string)
  async command cmd3(a0: M.N.S15, a1: M.N.S15)
  guarded command cmd4()
  param prm0: I16 default 1 id 0x0
  param prm1: U8 default 1 id 0x3
  param prm2: U64 default 1 id 0x6
  param prm3: I64 default 1 id 0x9
  param prm4: U8 default 1 id 0xC
  product record rec0: K.E1 id 0x0
  product record rec1: M.N.A17
  product record rec2: S4 array id 0x6
  product record rec3: M.AaS5 array id 0x9
  product record rec4: U64
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7
  product container cont8
  internal port ip0(a0: S4)
  internal port ip1(a0: S8, a1: I8)
  internal port ip2(a0: S9, a1: I32)
  internal port ip3()
  internal port ip4()
  internal port ip5(a0: AaS13, a1: M.N.S11)
  internal port ip6(a0: F64, a1: M.N.S18)
  internal port ip7()
  internal port ip8(a0: I16)
}
}
module K {
instance i28: M.C27 base id 0x10000 queue size 10
}
