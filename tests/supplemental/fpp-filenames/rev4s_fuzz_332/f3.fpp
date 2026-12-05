module K {
struct S1 { f1: F32, f0: U16 }
}
module M {
struct S3 { f2: [2] I8, f5: F64, f0: K.S1, f1: U64, f4: F64, f6: I64, f3: I32 }
}
module M {
constant c5 = 82
}
include "inc.fppi"
dictionary struct S9 { f3: U8, f2: F64, f5: U32, f4: I8, f1: U32, f0: U32 }
module K {
dictionary enum E11: I32 { K0, K1, K2, K3, K4, K5, K6 }
}
module K {
constant c14 = { m2 = true, m1 = [1,2], m0 = [1,2], m3 = true }
}
module K {
dictionary struct S18 { f0: A15, f4: M.E13, f5: F32, f1: I8, f6: I32, f2: [2] U64, f3: [3] S9 }
}
module M {
interface If28 {
  output port x0o0: [3] M.P22
  sync input port x0i1: [2] M.N.P23
  sync input port x0i2: [3] M.N.P23
  output port x0o3: P21
  output port x0o4: [3] K.BBP25
  output port x0o5: [6] M.P20
  output port x0o6: [3] K.BBP25
}
}
queued component C31 {
  command reg port cmdRegOut
  product send port productSendOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  event port eventOut
  param set port prmSetOut
  sync product recv port productRecvIn
  command recv port cmdIn
  param get port prmGetOut
  time get port timeGetOut
  product request port productRequestOut
  product get port productGetOut
  text event port textEventOut
  param prm1: U32 default 1
  telemetry ch6: M.E4
  product container cont30
  product container cont0
  telemetry ch5: I16
  product container cont5
  state machine instance smi2: M.SM26
  product container cont1
  product container cont31
  event ev0(a0: T8, a1: M.S16) severity warning low format "e {} {}"
  telemetry ch0: M.S16
  product container cont4
  async command NOP
  product container cont11
  internal port ip4(a0: AaS17, a1: S9)
  product container cont25
  product container cont6
  product container cont20
  product container cont33
  event ev5(a0: F64, a1: string size 5) severity warning low format "e {} {}"
  product container cont23
  param prm0: F64 default 1
  state machine instance smi7: M.SM26
  internal port ip2(a0: F32)
  import M.If28
  state machine instance smi6: M.SM27
  product record rec4: M.E4 array
  product container cont15
  event ev6(a0: I64) severity activity high format "e {}"
  event ev4() severity diagnostic format "e"
  guarded command cmd3(a0: M.E13, a1: F32)
  event ev3(a0: F32) severity activity high format "e {}"
  product record rec3: M.E13
  product container cont16
  output port po0: P21
  state machine instance smi4: M.SM26
  internal port ip0(a0: K.E11)
  telemetry ch3: M.S10
  event ev2() severity activity high format "e"
  product container cont21
  telemetry ch4: F64
  event ev1(a0: U32, a1: M.E4) severity activity high format "e {} {}"
  guarded command cmd0(a0: K.E11, a1: string)
  product container cont12
  product container cont17
  product container cont9
  product container cont18
  product container cont14
  output port po1: K.BBP25
  product record rec2: K.S2 array
  internal port ip3(a0: K.S1)
  product container cont3
  telemetry ch2: M.S3 update on change
  product container cont7
  product container cont2
  telemetry ch1: U16 update on change
  product record rec1: U16
  state machine instance smi3: M.SM27
  product container cont28
  product container cont29
  product record rec0: U32
  product container cont26
  product container cont8
  product container cont24
  state machine instance smi1: M.SM26
  product record rec5: I64 array
  product container cont32
  product container cont13
  sync command cmd2()
  product container cont19
  guarded command cmd1(a0: I32, a1: T8)
  state machine instance smi0: M.SM27
  sync command cmd4()
  state machine instance smi8: M.SM27
  product container cont10
  state machine instance smi5: M.SM27
  internal port ip1(a0: I32, a1: S9)
  product container cont27
  product container cont22
}
module M {
passive component C33 {
  param set port prmSetOut
  product get port productGetOut
  command resp port cmdResponseOut
  event port eventOut
  time get port timeGetOut
  product request port productRequestOut
  command recv port cmdIn
  telemetry port tlmOut
  command reg port cmdRegOut
  text event port textEventOut
  product send port productSendOut
  param get port prmGetOut
  sync product recv port productRecvIn
  param prm1: F32 default 1
  telemetry ch32: I8 update on change
  telemetry ch9: U64 update on change
  telemetry ch17: U64
  guarded command cmd4(a0: I8, a1: AaS17)
  product record rec3: I32
  telemetry ch18: F64
  event ev5(a0: I8, a1: I32) severity warning low format "e {} {}"
  sync input port pi3: [2] K.BBP25
  telemetry ch11: F64
  event ev3(a0: M.E4, a1: K.E11) severity diagnostic format "e {} {}"
  telemetry ch30: K.S18 update on change
  product record rec6: K.E11 array
  telemetry ch26: K.S18
  telemetry ch21: AaS17
  telemetry ch12: U32 update on change
  telemetry ch24: T8
  telemetry ch7: U8
  event ev4(a0: K.S2) severity diagnostic format "e {}"
  telemetry ch1: F32
  telemetry ch27: I16
  sync command cmd3(a0: I64, a1: K.S2)
  param prm3: U64 default 1
  sync input port pi4: [6] M.P22
  event ev2(a0: string size 37) severity warning low format "e {}"
  event ev6() severity activity high format "e"
  product container cont3
  param prm8: U32 default 1
  output port po2: [2] M.P20
  output port po0: [6] K.BBP25
  product record rec2: M.S3
  telemetry ch0: I8
  telemetry ch6: M.S10 update on change
  guarded command cmd0(a0: F32, a1: K.S2)
  param prm4: U8 default 1
  param prm2: F32 default 1
  product container cont5
  telemetry ch14: I16
  telemetry ch23: F64 update on change
  product container cont2
  sync command cmd1(a0: U32)
  telemetry ch3: I16 update on change
  product container cont0
  product record rec1: T8 array
  telemetry ch19: M.S3 update on change
  output port po1: [6] M.N.P24
  guarded command cmd2(a0: U64)
  telemetry ch15: F64
  telemetry ch13: F64
  param prm0: U16 default 1
  product record rec7: K.E11
  telemetry ch28: K.S1 update on change
  telemetry ch10: K.S2 update on change
  param prm5: U8 default 1
  telemetry ch8: U64
  telemetry ch5: F32
  param prm7: U64 default 1
  event ev1(a0: F64) severity activity high format "e {}"
  product record rec8: M.E4
  event ev0() severity activity high format "e"
  product container cont1
  telemetry ch20: U32
  telemetry ch2: M.S16 update on change
  product record rec5: M.S10
  param prm6: I8 default 1
  product record rec0: F64
  telemetry ch31: AaS17
  product container cont4
  telemetry ch25: U64 update on change
  telemetry ch22: A15
  telemetry ch16: M.S10 update on change
  telemetry ch4: I8
  product record rec4: string size 28 array
  telemetry ch29: F32
}
}
module K {
instance i39: M.C34 base id 0x50000 queue size 10
}
module M {
instance i49: C31 base id 0xF0000 queue size 10
}
module M {
instance i54: M.C33 base id 0x140000
}
module M {
instance i55: C31 base id 0x150000 queue size 10
}
