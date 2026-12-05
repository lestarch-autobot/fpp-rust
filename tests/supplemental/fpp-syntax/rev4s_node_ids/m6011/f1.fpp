module M {
dictionary struct S6 { f8: I64, f2: [1] I64, f6: F64, f5: U16, f3: F64, f1: I64, f0: M.A2, f4: U32, f7: M.N.A1 }
}
module K {
port P12(ref a0: U32, a1: I8)
}
module M {
port P13(a0: M.S6, a1: I64)
}
interface If18 {
  sync input port x1i0: [2] M.BBP15
  guarded input port x1i1: M.P13
  output port x1o2: [3] M.P11
  output port x1o3: P14
  output port x1o4: K.P12
}
module M {
interface If19 {
  guarded input port x2i0: [6] M.P13
  guarded input port x2i1: K.P16
  guarded input port x2i2: [2] P14
  guarded input port x2i3: [1] K.P16
  sync input port x2i4: [6] K.P16
  output port x2o5: [6] M.P11
  output port x2o6: M.P13
  guarded input port x2i7: [3] K.P12
  output port x2o8: M.P11
}
}
module K {
interface AaIf21 {
  guarded input port x4i0: [6] P14
  output port x4o1: [6] M.P11
  guarded input port x4i2: [2] K.P16
  sync input port x4i3: [2] K.P12
  output port x4o4: [2] K.P16
  output port x4o5: M.BBP15
  output port x4o6: [2] P14
  output port x4o7: [6] K.P12
  output port x4o8: [2] K.P12
  output port x4o9: K.P12
  output port x4o10: M.P11
  guarded input port x4i11: [2] M.P11
  guarded input port x4i12: [6] P14
  output port x4o13: [2] K.P16
  guarded input port x4i14: [3] M.BBP15
  guarded input port x4i15: [3] K.P12
  guarded input port x4i16: [6] K.P12
}
}
module M {
active component C22 {
  command recv port cmdIn
  text event port textEventOut
  product get port productGetOut
  product send port productSendOut
  product request port productRequestOut
  command reg port cmdRegOut
  time get port timeGetOut
  sync product recv port productRecvIn
  param get port prmGetOut
  event port eventOut
  telemetry port tlmOut
  param set port prmSetOut
  command resp port cmdResponseOut
  param prm17: I32 default 1
  product container cont4
  param prm1: F64 default 1
  telemetry ch3: M.T10 update on change
  param prm20: I64 default 1
  param prm23: U8 default 1
  param prm30: U32 default 1
  guarded command cmd4(a0: M.S9, a1: M.S6)
  product record rec20: M.T10 array
  async command cmd6(a0: bool)
  param prm26: U16 default 1
  param prm33: U64 default 1
  param prm14: U64 default 1
  product record rec21: U8
  param prm19: U16 default 1
  param prm12: U32 default 1
  event ev1() severity activity high format "e"
  product record rec8: M.A2 array
  param prm10: U8 default 1
  product record rec30: F64
  product record rec24: M.S9
  param prm28: I32 default 1
  event ev8(a0: U16) severity activity high format "e {}"
  product container cont6
  product record rec22: I16 array
  param prm24: U16 default 1
  product record rec12: M.T3
  event ev10(a0: I32) severity warning low format "e {}"
  product container cont3
  sync input port pi2: [2] M.BBP15
  telemetry ch4: U64 update on change
  param prm22: F64 default 1
  event ev6(a0: M.T10) severity warning low format "e {}"
  telemetry ch6: M.N.A1 update on change
  product record rec11: M.A2 array
  output port po6: [6] K.P12
  event ev3(a0: U32) severity diagnostic format "e {}"
  product container cont1
  product record rec27: I32 array
  product container cont7
  product record rec1: E8
  product container cont8
  product record rec25: M.T3 array
  guarded input port pi4: [3] K.P12
  event ev0(a0: U8) severity activity high format "e {}"
  guarded input port pi8: K.P16
  telemetry ch8: I8 update on change
  telemetry ch0: M.A2
  product record rec31: F32 array
  sync command cmd0(a0: M.S6)
  product record rec3: M.T10
  param prm5: F64 default 1
  sync command cmd1(a0: string, a1: M.T3)
  sync input port pi7: [6] M.BBP15
  sync command cmd8(a0: M.S9)
  param prm0: F64 default 1
  product record rec4: E8 array
  sync input port pi0: [1] M.BBP15
  product record rec28: M.N.A1
  param prm13: U16 default 1
  event ev5(a0: M.T3, a1: I16) severity warning low format "e {} {}"
  param prm27: U8 default 1
  product record rec13: U32
  async command cmd5()
  product record rec10: bool
  param prm15: I8 default 1
  product record rec16: U8 array
  param prm8: U32 default 1
  product record rec6: U32
  param prm11: U64 default 1
  telemetry ch5: I16 update on change
  product record rec19: I32
  param prm29: U8 default 1
  param prm2: U16 default 1
  param prm31: I32 default 1
  param prm7: F64 default 1
  output port po3: [1] P14
  product record rec14: bool
  event ev11() severity activity high format "e"
  product record rec32: K.A7
  event ev2(a0: F64) severity diagnostic format "e {}"
  async command cmd3(a0: I16, a1: I8)
  param prm6: I8 default 1
  product record rec26: M.N.A1 array
  param prm9: I8 default 1
  param prm25: I32 default 1
  event ev9(a0: M.T3) severity diagnostic format "e {}"
  product record rec0: M.N.A1 array
  guarded command cmd7()
  async command cmd2()
  param prm32: I64 default 1
  product record rec18: F64
  param prm3: I32 default 1
  event ev4(a0: I64) severity diagnostic format "e {}"
  guarded input port pi1: [3] M.P11
  product record rec7: M.T10
  param prm16: I64 default 1
  product record rec5: M.S6
  product record rec23: K.A7
  param prm18: U16 default 1
  product container cont0
  telemetry ch1: I32 update on change
  param prm21: I32 default 1
  event ev7(a0: M.N.A1, a1: M.S6) severity diagnostic format "e {} {}"
  telemetry ch2: U16
  product record rec2: M.A2 array
  product record rec15: E8
  product record rec17: I64 array
  sync input port pi5: [2] M.P11
  product record rec29: I16
  product container cont5
  param prm4: U8 default 1
  product container cont2
  telemetry ch7: M.T3
  product record rec9: bool
  async command NOP
}
}
module M {
module N {
instance i24: M.C22 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
module K {
deployment topology Top29 {
  instance M.i26
  instance Aai27
  instance i25
  instance M.N.i24
  instance M.i28
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  event connections instance Fx.evLog { i25, M.N.i24, M.i28, M.i26, Aai27 }
  time connections instance Fx.timeSrc
  telemetry connections instance Fx.tlmDb
}
}
