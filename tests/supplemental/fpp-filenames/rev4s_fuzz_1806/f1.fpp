module M {
constant c8 = { m6 = 1, m10 = 1, m12 = true, m5 = [1,2], m7 = 1, m18 = "s", m9 = 1, m27 = 1, m32 = 1, m21 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m14 = 2.5, m15 = "s", m26 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m28 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m29 = 2.5, m22 = "s", m30 = [1,2], m0 = 2.5, m4 = "s", m16 = 2.5, m25 = [1,2], m17 = 1, m23 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m1 = true, m19 = 2.5, m24 = 2.5, m3 = [1,2], m2 = true, m31 = [1,2], m20 = "s", m8 = 2.5, m11 = true, m13 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 } }
}
module M {
module N {
dictionary struct S15 { f0: string, f13: I16, f11: F32, f1: bool, f30: F32, f16: U64, f29: U8, f23: [3] I64, f17: U8, f4: AaS2, f15: [2] F64, f7: U16, f2: AaS9, f14: F64, f6: I8, f24: U8, f31: U8, f12: [2] K.E4, f32: U8, f19: M.BBT3, f3: [1] U64, f5: I16, f25: F32, f22: U16, f27: I8, f10: K.E4, f8: U64, f20: F32, f28: I16, f18: [3] U16, f9: F64, f21: U8, f26: [1] U64 }
}
}
dictionary constant Aac16 = 3
module M {
constant c18 = c11
}
module M {
passive component C29 {
  command resp port cmdResponseOut
  time get port timeGetOut
  sync product recv port productRecvIn
  command recv port cmdIn
  event port eventOut
  product send port productSendOut
  telemetry port tlmOut
  command reg port cmdRegOut
  param set port prmSetOut
  text event port textEventOut
  product get port productGetOut
  product request port productRequestOut
  param get port prmGetOut
  event ev0(a0: string size 34, a1: M.E5) severity warning low format "e {} {}"
  param prm29: I8 default 1
  product container cont1
  guarded input port pi3: [6] M.P21
  product record rec4: U64
  guarded command cmd3(a0: K.E4)
  param prm26: I8 default 1
  param prm15: I32 default 1
  param prm24: I16 default 1
  param prm12: I8 default 1
  product record rec1: M.N.S15
  param prm28: U64 default 1
  param prm4: U16 default 1
  sync input port pi2: M.P23
  product container cont0
  param prm3: F32 default 1
  output port po1: [6] P24
  param prm21: I16 default 1
  param prm14: U8 default 1
  param prm16: I32 default 1
  param prm7: I16 default 1
  param prm17: I16 default 1
  product record rec0: AaS2
  param prm13: F64 default 1
  guarded command cmd2()
  param prm6: U64 default 1
  event ev1(a0: bool, a1: U16) severity warning low format "e {} {}"
  param prm23: I16 default 1
  output port po0: M.P23
  param prm11: F32 default 1
  output port po4: [2] P24
  param prm2: I32 default 1
  param prm0: I16 default 1
  param prm32: I8 default 1
  param prm9: F64 default 1
  param prm18: U64 default 1
  param prm27: I64 default 1
  product record rec2: F64
  param prm20: I32 default 1
  product record rec3: F64
  param prm25: F64 default 1
  product container cont2
  param prm10: I32 default 1
  param prm33: F32 default 1
  param prm22: U16 default 1
  guarded command cmd0(a0: M.E5)
  param prm31: U16 default 1
  param prm1: I64 default 1
  param prm30: U32 default 1
  param prm19: I64 default 1
  guarded command cmd1(a0: AaS2, a1: M.BBT3)
  param prm8: U64 default 1
  guarded command cmd4(a0: M.E5)
  param prm5: F64 default 1
}
}
module M {
queued component C30 {
  param get port prmGetOut
  command recv port cmdIn
  telemetry port tlmOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  param set port prmSetOut
  product request port productRequestOut
  text event port textEventOut
  product send port productSendOut
  event port eventOut
  time get port timeGetOut
  sync product recv port productRecvIn
  product get port productGetOut
  sync input port pi0: [1] M.P20
  output port po1: M.P23
  guarded input port pi2: P24
  output port po3: M.P22
  sync input port pi4: [3] P24
  output port po5: [3] P24
  guarded input port pi6: [6] P24
  output port po7: [1] M.P25
  output port po8: [3] P24
  output port po9: [2] M.P20
  output port po10: M.P25
  sync input port pi11: P24
  sync input port pi12: [6] P24
  guarded input port pi13: P24
  guarded input port pi14: [2] M.P22
  output port po15: [6] M.P20
  sync input port pi16: [6] P24
  sync input port pi17: M.P20
  output port po18: M.P25
  output port po19: [2] M.P21
  sync input port pi20: [6] M.P23
  async input port pi21: M.P21
  output port po22: [1] M.P20
  sync input port pi23: [3] M.P22
  output port po24: [6] P24
  output port po25: [3] M.P22
  output port po26: [2] M.P25
  sync input port pi27: [3] M.P21
  output port po28: M.P22
  output port po29: [6] P24
  sync input port pi30: [3] P24
  output port po31: P24
  sync input port pi32: P24
  output port po33: [6] M.P23
  import M.If28
  telemetry ch0: F64 update on change
  telemetry ch1: M.BBT3 update on change
  telemetry ch2: U32 update on change
  telemetry ch3: I32 id 0x9
  telemetry ch4: M.N.S15 update on change
  event ev0(a0: M.BBT3, a1: U32) severity diagnostic id 0x0 format "e {} {}"
  event ev1(a0: I64) severity diagnostic id 0x3 format "e {}"
  event ev2(a0: U16) severity warning low id 0x6 format "e {}"
  event ev3(a0: AaS9) severity warning low id 0x9 format "e {}"
  event ev4() severity warning low format "e"
  async command cmd0()
  sync command cmd1(a0: M.S19, a1: F64)
  guarded command cmd2(a0: K.E4)
  guarded command cmd3(a0: F64, a1: I64)
  async command cmd4()
  param prm0: U16 default 1
  param prm1: I32 default 1
  param prm2: U64 default 1 id 0x6
  product record rec0: AaS9
  product record rec1: F32 array id 0x3
  product record rec2: M.E13
  product record rec3: M.BBT3 id 0x9
  product record rec4: K.E4 id 0xC
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7
  product container cont8
  product container cont9
  product container cont10
  product container cont11
  product container cont12
  product container cont13
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16 id 0x30
  state machine instance smi0: M.SM26
  state machine instance smi1: M.SM26
  state machine instance smi2: M.SM26
  state machine instance smi3: M.SM26
  state machine instance smi4: M.SM26
}
}
module K {
active component C33 {
  product get port productGetOut
  param get port prmGetOut
  text event port textEventOut
  time get port timeGetOut
  product request port productRequestOut
  telemetry port tlmOut
  event port eventOut
  command reg port cmdRegOut
  product send port productSendOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  command recv port cmdIn
  param set port prmSetOut
  output port po0: M.P20
  output port po1: [2] M.P23
  output port po2: M.P25
  output port po3: [6] M.P21
  sync input port pi4: [1] M.P20
  guarded input port pi5: M.P21
  output port po6: [6] M.P22
  output port po7: [2] M.P23
  sync input port pi8: M.P22
  async input port pi9: [6] M.P21
  async input port pi10: [6] M.P25
  sync input port pi11: M.P22
  import M.If27
  telemetry ch0: I8 id 0x0
  telemetry ch1: AaS2 update on change
  event ev0(a0: M.N.S15) severity warning low format "e {}"
  event ev1() severity activity high format "e"
  event ev2() severity diagnostic format "e"
  event ev3(a0: I16, a1: M.A10) severity activity high id 0x9 format "e {} {}"
  event ev4(a0: K.E4) severity diagnostic format "e {}"
  event ev5(a0: F32, a1: U8) severity activity high id 0xF format "e {} {}"
  event ev6(a0: I32, a1: M.E13) severity activity high format "e {} {}"
  event ev7(a0: M.BBT3) severity diagnostic format "e {}"
  event ev8(a0: U64, a1: F64) severity diagnostic id 0x18 format "e {} {}"
  sync command cmd0()
  async command cmd1(a0: M.E1, a1: M.E1)
  sync command cmd2(a0: U16, a1: bool)
  async command cmd3()
  sync command cmd4(a0: U8)
  sync command cmd5(a0: S7)
  async command cmd6()
  sync command cmd7()
  guarded command cmd8()
  param prm0: I32 default 1
  param prm1: F32 default 1 id 0x3
  param prm2: F32 default 1
  param prm3: I32 default 1
  param prm4: I16 default 1 id 0xC
  param prm5: I32 default 1
  param prm6: I8 default 1 id 0x12
  param prm7: I64 default 1 id 0x15
  param prm8: F64 default 1 id 0x18
  product record rec0: bool array
  product record rec1: M.A10
  product record rec2: I32 array
  product record rec3: I64
  product record rec4: F32 array
  product container cont0
  internal port ip0()
  internal port ip1(a0: U32, a1: AaS2)
  internal port ip2(a0: U8)
  internal port ip3(a0: I8)
  internal port ip4()
  state machine instance smi0: M.SM26
  state machine instance smi1: M.SM26
}
}
module M {
instance Aai36: M.C32 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module M {
topology Top44 {
  instance M.Aai37
  instance M.i35
  instance K.BBi40
  instance M.i42
  instance K.Aai43
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  event connections instance Fx.evLog
  telemetry connections instance Fx.tlmDb { M.i42, M.Aai37, K.Aai43, M.i35, K.BBi40 }
  command connections instance Fx.cmdDisp { M.i42, K.Aai43, K.BBi40, M.Aai37, M.i35 }
}
}
