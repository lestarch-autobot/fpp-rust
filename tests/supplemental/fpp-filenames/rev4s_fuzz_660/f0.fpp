module M {
constant c11 = 59
}
constant c15 = { m6 = "s", m5 = [1,2], m14 = "s", m1 = [1,2], m0 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m4 = true, m10 = 2.5, m16 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m7 = "s", m11 = "s", m15 = 2.5, m12 = 2.5, m2 = true, m9 = "s", m8 = true, m3 = 2.5, m13 = 1 }
module M {
constant Aac18 = 1.5
}
module M {
constant c19 = 7
}
enum E20: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
module M {
type T21 = M.T14
}
module M {
dictionary array A23 = [6] M.T2
}
module K {
interface If31 {
  guarded input port x2i0: M.P26
  sync input port x2i1: [6] M.P26
  sync input port x2i2: [1] M.P25
  output port x2o3: [6] M.P25
  output port x2o4: [6] M.P26
  import M.If30
}
}
module M {
passive component C34 {
  command recv port cmdIn
  product get port productGetOut
  product request port productRequestOut
  text event port textEventOut
  param set port prmSetOut
  time get port timeGetOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  event port eventOut
  sync product recv port productRecvIn
  product send port productSendOut
  param get port prmGetOut
  sync command cmd3(a0: I8, a1: M.E16)
  sync command cmd5()
  guarded command cmd2()
  product record rec0: K.S5
  guarded command cmd0(a0: U64, a1: I8)
  param prm1: I8 default 1
  telemetry ch1: K.S5
  telemetry ch2: I64 update on change
  param prm2: I16 default 1
  sync command cmd4()
  guarded input port pi0: [2] M.P25
  product record rec2: T3 array
  import M.If33
  param prm3: U8 default 1
  guarded input port pi3: M.P25
  param prm0: U32 default 1
  telemetry ch4: F64 update on change
  telemetry ch0: I16 update on change
  product container cont1
  output port po1: [2] M.P25
  telemetry ch3: F32
  product record rec1: E13
  product container cont0
  param prm4: U8 default 1
  product record rec3: I16
  sync command cmd1(a0: string, a1: M.S17)
  output port po2: [6] M.P26
}
}
module M {
module N {
active component C35 {
  event port eventOut
  param get port prmGetOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  time get port timeGetOut
  command reg port cmdRegOut
  command recv port cmdIn
  text event port textEventOut
  product send port productSendOut
  product request port productRequestOut
  command resp port cmdResponseOut
  param set port prmSetOut
  product get port productGetOut
  guarded input port pi0: [6] M.P26
  sync input port pi1: M.P25
  output port po2: [6] M.P26
  guarded input port pi3: [6] M.P25
  output port po4: [6] M.P25
  output port po5: [3] M.P25
  output port po6: M.P26
  output port po7: [6] M.P25
  output port po8: M.P25
  sync input port pi9: [3] M.P26
  sync input port pi10: [2] M.P26
  guarded input port pi11: [2] M.P25
  guarded input port pi12: [3] M.P25
  output port po13: [2] M.P26
  output port po14: M.P25
  sync input port pi15: M.P25
  output port po16: M.P26
  import M.If29
  async command NOP
  telemetry ch0: I8 id 0x0 update on change
  telemetry ch1: M.A10 update on change
  telemetry ch2: U64 id 0x6 update on change
  telemetry ch3: M.N.S7 update on change
  telemetry ch4: I16
  telemetry ch5: U16 id 0xF update on change
  telemetry ch6: U16 id 0x12 update on change
  telemetry ch7: I32 id 0x15
  telemetry ch8: M.S8 id 0x18 update on change
  telemetry ch9: U32 id 0x1B
  telemetry ch10: I64
  telemetry ch11: I8 update on change
  telemetry ch12: F32 id 0x24
  telemetry ch13: M.T2 id 0x27
  telemetry ch14: K.S22
  telemetry ch15: I16 id 0x2D update on change
  telemetry ch16: T3 update on change
  event ev0(a0: bool) severity warning low id 0x0 format "e {}"
  event ev1() severity warning low format "e"
  event ev2(a0: M.S8, a1: U32) severity activity high id 0x6 format "e {} {}"
  async command cmd0(a0: E13)
  param prm0: I32 default 1 id 0x0
  param prm1: U64 default 1 id 0x3
  param prm2: F32 default 1
  param prm3: U64 default 1 id 0x9
  param prm4: I32 default 1
  product record rec0: M.N.S1
  product record rec1: T3 id 0x3
  product record rec2: U8 id 0x6
  product record rec3: M.A10 array id 0x9
  product record rec4: M.T14
  product record rec5: I16 array
  product record rec6: M.S8
  product record rec7: I16
  product record rec8: E20 array
  product record rec9: M.S17
  product record rec10: I32 id 0x1E
  product record rec11: T3 array id 0x21
  product record rec12: E13 id 0x24
  product record rec13: I16
  product record rec14: M.S17
  product record rec15: E13
  product record rec16: I32
  product record rec17: M.T14 array id 0x33
  product record rec18: M.T14
  product record rec19: M.S8 array
  product record rec20: bool array
  product record rec21: bool id 0x3F
  product record rec22: U8
  product record rec23: U32 array id 0x45
  product record rec24: I64 array
  product record rec25: I32
  product record rec26: U16 id 0x4E
  product record rec27: M.N.S7
  product record rec28: I16
  product record rec29: M.N.S7 id 0x57
  product record rec30: string array id 0x5A
  product record rec31: string
  product record rec32: U64 array
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7
  product container cont8
  state machine instance smi0: M.N.SM27
  state machine instance smi1: M.N.SM28
  state machine instance smi2: M.N.SM27
  state machine instance smi3: M.N.SM27
  state machine instance smi4: M.N.SM27
  state machine instance smi5: M.N.SM27
  state machine instance smi6: M.N.SM27
  state machine instance smi7: M.N.SM28
  state machine instance smi8: M.N.SM27
}
}
}
