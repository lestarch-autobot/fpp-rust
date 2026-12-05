module M {
instance i56: AaC24 base id 0x200000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
constant c15 = [0, 1, 2, 3, 4]
}
}
module M {
instance i28: AaC24 base id 0x40000 queue size 10 stack size 1024 priority 5
}
module K {
dictionary type BBT5 = U16
}
module K {
instance i39: AaC24 base id 0xF0000 queue size 10 stack size 1024 priority 5
}
module K {
struct AaS8 { f0: I64 } default { f0 = 2 }
}
module M {
dictionary type T6 = U32
}
module M {
instance i43: AaC24 base id 0x130000 queue size 10 stack size 1024 priority 5
}
module M {
port AaP16(a0: U32, a1: M.S12, a2: U8)
}
module M {
struct S3 { f0: [2] F32, f3: U16, f2: U32, f1: M.BBA1 }
}
module M {
module N {
dictionary constant c10 = 3
}
}
instance i49: AaC24 base id 0x190000 queue size 10 stack size 1024 priority 5
instance i33: AaC24 base id 0x90000 queue size 10 stack size 1024 priority 5
module M {
port P19(a0: M.N.S7, a1: M.N.S7)
}
module K {
topology Top59 {
  instance i49
  instance M.i55
  instance K.i40
  instance M.i31
  instance i27
  instance M.i52
  instance M.i54
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  time connections instance Fx.timeSrc { i27, M.i55, i49, M.i52, K.i40, M.i54, M.i31 }
  event connections instance Fx.evLog { M.i52, M.i31, M.i54, K.i40, i27, M.i55, i49 }
  telemetry connections instance Fx.tlmDb
  param connections instance Fx.prmDb { M.i55, M.i52, i27, K.i40, M.i31, M.i54, i49 }
  connections G0 {
    M.i55.po4 -> M.i31.pi0
    i27.po4 -> i27.pi0[0]
    K.i40.po4 -> K.i40.pi0
    M.i52.po4[0] -> M.i55.pi2[0]
    i49.po4 -> i49.pi2
    M.i31.po4 -> M.i52.pi2[0]
  }
}
}
module K {
instance i48: AaC24 base id 0x180000 queue size 10 stack size 1024 priority 5
}
module M {
instance i41: AaC24 base id 0x110000 queue size 10 stack size 1024 priority 5
}
module M {
constant Aac4 = 49
}
module M {
instance i44: AaC24 base id 0x140000 queue size 10 stack size 1024 priority 5
}
module M {
instance i45: AaC24 base id 0x150000 queue size 10 stack size 1024 priority 5
}
enum E9: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
module M {
interface If22 {
  guarded input port x0i0: [3] M.P19
  guarded input port x0i1: [6] P17
  output port x0o2: [6] P17
  sync input port x0i3: M.P19
  sync input port x0i4: [2] M.AaP16
  output port x0o5: M.AaP16
  output port x0o6: [2] M.P18
  output port x0o7: P17
  guarded input port x0i8: P20
  guarded input port x0i9: [2] M.P18
  output port x0o10: M.P19
  sync input port x0i11: M.P19
  output port x0o12: [2] P17
  sync input port x0i13: [3] P20
  sync input port x0i14: [3] M.P18
  output port x0o15: [3] P20
  output port x0o16: [3] M.P18
}
}
module K {
interface If23 {
  sync input port x1i0: [6] P17
  guarded input port x1i1: [3] M.P19
  guarded input port x1i2: M.AaP16
  output port x1o3: [2] M.AaP16
  sync input port x1i4: [3] M.AaP16
  output port x1o5: M.P19
  output port x1o6: [6] P17
  output port x1o7: [3] P17
  guarded input port x1i8: M.P19
  output port x1o9: [6] M.P18
  output port x1o10: M.P18
  output port x1o11: [6] M.P18
  output port x1o12: P20
  output port x1o13: M.AaP16
  sync input port x1i14: [3] P20
  guarded input port x1i15: [2] M.P19
  output port x1o16: [2] M.AaP16
}
}
port P20(a0: M.T6, a1: M.T14)
module M {
instance BBi26: AaC24 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module M {
instance i31: AaC24 base id 0x70000 queue size 10 stack size 1024 priority 5
}
module K {
instance i32: AaC24 base id 0x80000 queue size 10 stack size 1024 priority 5
}
active component AaC24 {
  param set port prmSetOut
  telemetry port tlmOut
  product get port productGetOut
  command resp port cmdResponseOut
  event port eventOut
  product request port productRequestOut
  sync product recv port productRecvIn
  command recv port cmdIn
  text event port textEventOut
  product send port productSendOut
  time get port timeGetOut
  command reg port cmdRegOut
  param get port prmGetOut
  product record rec23: bool
  product record rec31: U32
  product container cont3
  product record rec9: I32
  param prm2: U32 default 1
  product container cont8
  telemetry ch2: M.T14
  async command cmd3()
  param prm6: F64 default 1
  state machine instance smi4: SM21
  async command cmd2(a0: M.S12)
  product container cont4
  async input port pi1: M.P19
  state machine instance smi1: SM21
  sync command cmd5(a0: F64, a1: M.BBA1)
  product record rec7: M.T14 array
  sync input port pi3: [1] M.P19
  product record rec24: M.T14
  sync command cmd6(a0: I16, a1: F64)
  product record rec30: string
  state machine instance smi0: SM21
  product container cont11
  sync command cmd0(a0: string size 33)
  guarded input port pi0: [2] P17
  param prm8: F64 default 1
  product record rec13: K.BBT5
  product record rec4: F64
  product record rec6: I64
  product record rec21: U16
  product record rec29: E9
  param prm5: U32 default 1
  product container cont13
  product container cont0
  state machine instance smi3: SM21
  telemetry ch0: U64
  product record rec2: I16
  product record rec22: U32
  product container cont1
  event ev0(a0: I64) severity warning low format "e {}"
  event ev2() severity activity high format "e"
  product record rec19: U16 array
  product record rec25: U8 array
  internal port ip0(a0: M.T6, a1: E9)
  product record rec1: M.T6
  product container cont6
  product record rec10: M.T6 array
  product record rec26: F64 array
  product record rec32: I32
  product container cont7
  param prm7: U16 default 1
  async command cmd1(a0: M.S12)
  product record rec3: M.T6
  product record rec11: I64
  event ev1(a0: string) severity diagnostic format "e {}"
  product record rec33: M.BBA1
  product record rec8: M.N.S7
  param prm1: I16 default 1
  telemetry ch4: U16
  product container cont5
  product container cont10
  product record rec15: U16
  sync command cmd4(a0: M.S12)
  telemetry ch1: K.BBT5
  product container cont9
  product record rec17: F64 array
  product record rec14: K.BBT5
  sync input port pi2: P17
  product record rec0: M.T6
  state machine instance smi2: SM21
  state machine instance smi5: SM21
  product record rec27: M.BBA1
  product record rec18: I8
  product container cont16
  product container cont12
  param prm3: I16 default 1
  event ev3() severity activity high format "e"
  product record rec5: I64 array
  product record rec20: M.BBA1
  product record rec16: M.T6
  param prm0: F64 default 1
  product container cont15
  param prm4: I16 default 1
  product container cont2
  event ev4() severity activity high format "e"
  output port po4: P17
  telemetry ch3: U32
  product container cont14
  product record rec28: F64 array
  product record rec12: K.AaS8
}
module M {
instance i54: AaC24 base id 0x1E0000 queue size 10 stack size 1024 priority 5
}
module M {
dictionary struct S12 { f0: U16 } default { f0 = 2 }
}
module M {
module N {
struct S7 { f0: U64 } default { f0 = 1 }
}
}
instance BBi57: AaC24 base id 0x210000 queue size 10 stack size 1024 priority 5
module M {
module N {
instance i58: AaC24 base id 0x220000 queue size 10 stack size 1024 priority 5
}
}
