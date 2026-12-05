module M {
module N {
dictionary enum E2 { K0, K1, K2 }
}
}
module M {
dictionary struct S6 { f0: U16, f3: I8, f4: M.E5, f1: [3] M.N.T1, f2: U32 }
}
module M {
constant c11 = { m3 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m2 = true, m4 = [1,2], m7 = true, m8 = 1, m5 = [1,2], m1 = true, m6 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m0 = [1,2] }
}
module M {
constant c12 = 1
}
array A17 = [M.c12 + 1] U64
module M {
module N {
interface AaIf23 {
  sync input port x0i0: [2] M.P21
  sync input port x0i1: M.P21
  output port x0o2: [6] M.P20
  sync input port x0i3: [6] M.P21
  guarded input port x0i4: [3] M.P20
  output port x0o5: [1] M.P21
  sync input port x0i6: [6] M.P21
  output port x0o7: [2] M.P21
  output port x0o8: [1] M.P20
}
}
}
module M {
interface If25 {
  output port x2o0: M.P20
  sync input port x2i1: M.P21
  sync input port x2i2: M.P21
  output port x2o3: [3] M.P20
  output port x2o4: [3] M.P20
  guarded input port x2i5: [2] M.P21
  output port x2o6: [6] M.P21
  output port x2o7: M.P21
  guarded input port x2i8: [6] M.P21
  guarded input port x2i9: M.P21
  guarded input port x2i10: [3] M.P21
  sync input port x2i11: [6] M.P20
  sync input port x2i12: [6] M.P20
  sync input port x2i13: M.P20
  output port x2o14: M.P21
  output port x2o15: [2] M.P21
  output port x2o16: [6] M.P20
  guarded input port x2i17: [3] M.P21
  output port x2o18: M.P21
  sync input port x2i19: M.P20
  output port x2o20: [6] M.P20
  guarded input port x2i21: [6] M.P21
  guarded input port x2i22: M.P20
  sync input port x2i23: M.P21
  output port x2o24: [6] M.P20
  output port x2o25: [6] M.P20
  guarded input port x2i26: [2] M.P21
  sync input port x2i27: M.P21
  output port x2o28: [2] M.P21
  sync input port x2i29: [2] M.P21
  guarded input port x2i30: [2] M.P21
  output port x2o31: [2] M.P20
  sync input port x2i32: [3] M.P21
  guarded input port x2i33: M.P21
  import M.If24
}
}
module M {
module N {
active component C30 {
  product get port productGetOut
  command reg port cmdRegOut
  telemetry port tlmOut
  event port eventOut
  command resp port cmdResponseOut
  product send port productSendOut
  param set port prmSetOut
  command recv port cmdIn
  param get port prmGetOut
  sync product recv port productRecvIn
  time get port timeGetOut
  product request port productRequestOut
  text event port textEventOut
  guarded input port pi0: [6] M.P21
  sync input port pi1: [1] M.P20
  output port po2: M.P21
  sync input port pi3: [6] M.P20
  sync input port pi4: [6] M.P21
  async command NOP
  telemetry ch0: F32 id 0x0 update on change
  telemetry ch1: A17 id 0x3 update on change
  telemetry ch2: M.S6 id 0x6
  telemetry ch3: F64
  telemetry ch4: U16 id 0xC
  telemetry ch5: M.N.E2 update on change
  telemetry ch6: I8 id 0x12
  telemetry ch7: U32
  telemetry ch8: U8 update on change
  telemetry ch9: I16
  telemetry ch10: string size 37 update on change
  telemetry ch11: S3 update on change
  telemetry ch12: E16
  telemetry ch13: M.N.T9 id 0x27 update on change
  telemetry ch14: S3 id 0x2A update on change
  telemetry ch15: F32 update on change
  telemetry ch16: M.N.E2 id 0x30
  event ev0(a0: M.N.T1, a1: string size 9) severity diagnostic format "e {} {}"
  event ev1(a0: F64, a1: I64) severity activity high id 0x3 format "e {} {}"
  event ev2(a0: A17) severity diagnostic id 0x6 format "e {}"
  event ev3() severity warning low id 0x9 format "e"
  event ev4(a0: M.E5) severity diagnostic format "e {}"
  event ev5() severity warning low id 0xF format "e"
  event ev6() severity diagnostic id 0x12 format "e"
  event ev7() severity warning low id 0x15 format "e"
  event ev8() severity activity high id 0x18 format "e"
  guarded command cmd0()
  async command cmd1(a0: I64)
  async command cmd2(a0: F32, a1: E16)
  async command cmd3(a0: U8, a1: M.A4)
  guarded command cmd4()
  guarded command cmd5(a0: M.S13)
  sync command cmd6()
  sync command cmd7(a0: U32)
  guarded command cmd8(a0: U16)
  async command cmd9()
  guarded command cmd10()
  sync command cmd11(a0: M.N.E2, a1: M.N.T9)
  param prm0: I64 default 1
  param prm1: U16 default 1
  param prm2: I64 default 1 id 0x6
  param prm3: I64 default 1
  param prm4: I8 default 1 id 0xC
  product record rec0: K.A15 id 0x0
  product record rec1: M.E5
  product record rec2: string size 2 array id 0x6
  product record rec3: E16 array
  product record rec4: string size 30
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7 id 0x15
  product container cont8
  state machine instance smi0: M.SM22
  state machine instance smi1: M.SM22
  state machine instance smi2: M.SM22
  state machine instance smi3: M.SM22
  state machine instance smi4: M.SM22
  state machine instance smi5: M.SM22
  state machine instance smi6: M.SM22
  state machine instance smi7: M.SM22
  state machine instance smi8: M.SM22
}
}
}
module K {
passive component C31 {
  command resp port cmdResponseOut
  telemetry port tlmOut
  param set port prmSetOut
  time get port timeGetOut
  param get port prmGetOut
  sync product recv port productRecvIn
  event port eventOut
  command reg port cmdRegOut
  product request port productRequestOut
  text event port textEventOut
  product get port productGetOut
  command recv port cmdIn
  product send port productSendOut
  guarded input port pi0: M.P20
  guarded input port pi1: M.P21
  output port po2: [6] M.P21
  guarded input port pi3: [1] M.P21
  output port po4: [3] M.P20
  sync input port pi5: [2] M.P21
  output port po6: M.P21
  sync input port pi7: M.P21
  output port po8: M.P20
  guarded input port pi9: [6] M.P20
  output port po10: [6] M.P21
  sync input port pi11: [6] M.P20
  import M.N.AaIf23
  telemetry ch0: S3 id 0x0 update on change
  telemetry ch1: M.S10 id 0x3
  telemetry ch2: I32 id 0x6 update on change
  telemetry ch3: M.N.T1 id 0x9 update on change
  telemetry ch4: U16 id 0xC
  telemetry ch5: string size 6 id 0xF update on change
  guarded command cmd0(a0: M.N.T8, a1: U32)
  sync command cmd1(a0: F64)
  guarded command cmd2(a0: U64)
  sync command cmd3(a0: M.N.T1, a1: K.A15)
  guarded command cmd4(a0: M.N.E2)
  guarded command cmd5(a0: M.N.T1)
  param prm0: F32 default 1 id 0x0
  param prm1: F32 default 1 id 0x3
  param prm2: I64 default 1
  product record rec0: U32 id 0x0
  product record rec1: M.S10 array id 0x3
  product record rec2: K.A15
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8
}
}
module M {
queued component C32 {
  command reg port cmdRegOut
  command resp port cmdResponseOut
  param get port prmGetOut
  product get port productGetOut
  command recv port cmdIn
  product request port productRequestOut
  event port eventOut
  time get port timeGetOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  text event port textEventOut
  param set port prmSetOut
  product send port productSendOut
  param prm4: U32 default 1
  param prm30: I16 default 1
  event ev4(a0: M.S10, a1: I16) severity warning low format "e {} {}"
  product container cont3
  param prm19: U16 default 1
  telemetry ch29: M.N.S19 update on change
  telemetry ch26: F32
  event ev3(a0: A17, a1: M.N.T9) severity warning low format "e {} {}"
  sync command cmd6()
  telemetry ch28: M.S10 update on change
  param prm16: I32 default 1
  telemetry ch31: F64
  param prm8: U64 default 1
  telemetry ch1: U64
  telemetry ch15: F32 update on change
  param prm21: I64 default 1
  internal port ip0(a0: M.N.E2, a1: M.E5)
  param prm3: F64 default 1
  telemetry ch4: M.E5
  telemetry ch24: F32 update on change
  product container cont0
  async command cmd0(a0: M.N.T9)
  product container cont2
  param prm31: I32 default 1
  param prm28: U8 default 1
  param prm24: U8 default 1
  telemetry ch16: U32
  param prm14: U8 default 1
  telemetry ch27: F32
  telemetry ch32: M.S6
  telemetry ch8: I8 update on change
  async command cmd2(a0: M.N.T9, a1: U8)
  telemetry ch18: A17 update on change
  guarded input port pi0: [2] M.P20
  telemetry ch25: E16
  param prm9: I16 default 1
  product record rec0: I64
  param prm25: I64 default 1
  param prm1: U8 default 1
  param prm6: F64 default 1
  param prm29: F32 default 1
  event ev5() severity warning low format "e"
  telemetry ch22: F32
  sync command cmd4(a0: bool, a1: bool)
  param prm15: U64 default 1
  telemetry ch2: I8 update on change
  telemetry ch30: I8 update on change
  telemetry ch10: U32
  param prm22: U8 default 1
  telemetry ch9: U16 update on change
  telemetry ch19: I8
  guarded command cmd5(a0: M.E5)
  async command cmd1()
  telemetry ch20: bool update on change
  event ev1() severity diagnostic format "e"
  async command NOP
  telemetry ch3: I64
  param prm23: U64 default 1
  telemetry ch5: F32 update on change
  param prm18: F64 default 1
  param prm32: U8 default 1
  telemetry ch17: I8
  telemetry ch7: M.N.E2
  param prm13: I32 default 1
  param prm10: U32 default 1
  param prm7: U8 default 1
  param prm0: F64 default 1
  param prm2: U32 default 1
  param prm5: U16 default 1
  sync command cmd8(a0: S3)
  telemetry ch23: F64
  event ev7(a0: M.S13) severity activity high format "e {}"
  param prm17: U64 default 1
  telemetry ch11: U32
  event ev0(a0: S3, a1: string) severity activity high format "e {} {}"
  telemetry ch12: I16 update on change
  telemetry ch13: U8 update on change
  telemetry ch21: M.N.T1 update on change
  telemetry ch0: I32
  param prm12: U32 default 1
  param prm26: I64 default 1
  param prm11: I8 default 1
  state machine instance smi0: M.SM22
  event ev8(a0: U64) severity diagnostic format "e {}"
  event ev2(a0: I8, a1: U8) severity diagnostic format "e {} {}"
  param prm20: I16 default 1
  event ev6(a0: M.S13, a1: M.S13) severity warning low format "e {} {}"
  guarded command cmd7()
  telemetry ch14: M.N.S19 update on change
  param prm27: U16 default 1
  telemetry ch6: I32
  sync command cmd3(a0: M.N.S19, a1: M.E5)
  product container cont1
}
}
module M {
instance i33: C29 base id 0x10000 queue size 10 stack size 1024 priority 5
}
module K {
instance i36: C29 base id 0x40000 queue size 10 stack size 1024 priority 5
}
module M {
instance i40: C29 base id 0x80000 queue size 10 stack size 1024 priority 5
}
