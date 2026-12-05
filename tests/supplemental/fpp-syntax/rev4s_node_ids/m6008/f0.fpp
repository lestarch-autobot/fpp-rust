module M {
enum E1: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32 }
}
module M {
dictionary type T2 = M.E1
}
module M {
struct S3 { f17: U8, f1: U32, f13: I32, f0: I32, f22: F64, f30: U32, f25: U64, f33: I8, f2: U16, f16: F32, f3: M.T2, f12: U32, f20: U8, f8: U16, f28: U64, f10: U16, f23: U8, f18: U64, f31: [3] U8, f5: M.E1, f21: U8, f15: I16, f14: I64, f6: U64, f9: U16, f27: I16, f7: F64, f19: M.E1, f26: [2] I8, f4: M.T2, f32: M.T2, f24: I32, f29: U8, f11: I64 }
}
module M {
module N {
dictionary struct S4 { f6: U64, f4: U64, f1: U16, f0: [3] M.E1, f5: [2] I64, f3: U64, f2: I32 }
}
}
struct S5 { f1: U16, f3: U16, f0: F64, f2: U32, f6: I64, f4: U32, f5: U64 }
module M {
type T6 = S5
}
module M {
dictionary enum E7 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
module M {
module N {
type T8 = M.T6
}
}
module K {
struct S9 { f7: F64, f5: F64, f10: [3] U32, f12: U16, f1: [3] F32, f14: U8, f11: U16, f3: I64, f9: I32, f15: I16, f0: U16, f16: M.E7, f6: U32, f2: M.T2, f13: U64, f8: U8, f4: M.N.S4 }
}
module M {
module N {
dictionary type T10 = M.S3
}
}
module M {
module N {
dictionary constant c11 = 4
}
}
module K {
dictionary enum E12 { K0, K1, K2, K3, K4, K5, K6 }
}
module K {
array A13 = [2] M.N.S4
}
module M {
enum E14: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module K {
dictionary enum E15: I32 { K0, K1, K2, K3, K4, K5, K6 }
}
module K {
dictionary struct S16 { f1: U32, f2: M.E7, f0: I32 }
}
module K {
struct S17 { f3: U32, f0: U32, f2: U32, f5: [1] K.A13, f1: [3] I8, f4: I16 }
}
module M {
module N {
type T18 = M.T6
}
}
module M {
port P19(a0: K.S17, a1: M.E14, a2: U32)
}
module M {
port P20(a0: M.E1)
}
module K {
port P21(a0: U16)
}
module M {
module N {
state machine SM22 {
  action a0
  action a1
  action a2
  guard g0
  guard g1
  signal s0
  initial enter C0
  choice C0 { if g0 enter C1 else enter C3 }
  choice C1 { if g1 enter C2 else do { a1 } enter S0 }
  choice C2 { if g1 enter C3 else enter S2 }
  choice C3 { if g0 do { a1 } enter C4 else enter S6 }
  choice C4 { if g0 enter C5 else enter C5 }
  choice C5 { if g0 enter S0 else enter S4 }
  state S0 { on s0 do { a2 } enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 do { a2 } enter S5 }
  state S5 { on s0 enter S6 }
  state S6 { on s0 enter C0 }
}
}
}
interface AaIf23 {
  output port x0o0: [6] M.P20
  output port x0o1: [1] K.P21
  output port x0o2: M.P20
  output port x0o3: [2] K.P21
  output port x0o4: M.P20
  output port x0o5: [2] K.P21
  output port x0o6: [2] K.P21
}
module M {
module N {
interface If24 {
  output port x1o0: M.P19
  output port x1o1: [6] M.P20
  output port x1o2: [2] M.P19
  output port x1o3: [1] M.P19
  output port x1o4: [2] M.P19
  guarded input port x1i5: M.P19
  output port x1o6: [6] K.P21
}
}
}
module M {
interface If25 {
  output port x2o0: [1] K.P21
  sync input port x2i1: [6] M.P19
  guarded input port x2i2: K.P21
  output port x2o3: K.P21
  output port x2o4: [6] M.P19
  guarded input port x2i5: K.P21
  output port x2o6: [6] K.P21
  guarded input port x2i7: [3] M.P20
  output port x2o8: [6] K.P21
}
}
module K {
interface If26 {
  output port x3o0: [3] K.P21
  output port x3o1: [2] M.P20
  sync input port x3i2: [6] M.P20
  guarded input port x3i3: [3] M.P20
  guarded input port x3i4: [1] K.P21
  sync input port x3i5: [2] K.P21
  guarded input port x3i6: [6] K.P21
  import AaIf23
}
}
module M {
interface If27 {
  output port x4o0: M.P20
  output port x4o1: [3] K.P21
  output port x4o2: [2] M.P19
  output port x4o3: M.P19
  sync input port x4i4: M.P19
  guarded input port x4i5: M.P19
  output port x4o6: K.P21
}
}
module M {
interface If28 {
  output port x5o0: [3] M.P19
  sync input port x5i1: [2] K.P21
}
}
active component C29 {
  command recv port cmdIn
  param get port prmGetOut
  event port eventOut
  command reg port cmdRegOut
  telemetry port tlmOut
  product request port productRequestOut
  param set port prmSetOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  product send port productSendOut
  product get port productGetOut
  time get port timeGetOut
  text event port textEventOut
  product container cont6
  product container cont2
  product container cont0
  guarded input port pi0: [3] M.P20
  product container cont19
  product container cont31
  product container cont10
  guarded command cmd0(a0: M.N.T8, a1: M.E14)
  product container cont4
  output port po4: [3] M.P20
  product container cont32
  param prm3: I64 default 1
  product record rec5: M.N.T18
  product container cont7
  product record rec3: I64
  product container cont3
  internal port ip6(a0: F64, a1: M.N.T18)
  import M.If27
  internal port ip5(a0: U16, a1: F64)
  product record rec6: K.S9 array
  telemetry ch2: M.N.S4
  state machine instance smi3: M.N.SM22
  internal port ip1(a0: M.N.T10, a1: S5)
  event ev5(a0: F32) severity warning low format "e {}"
  product container cont25
  event ev4() severity diagnostic format "e"
  telemetry ch0: F64
  async command cmd2(a0: M.S3)
  product container cont9
  product container cont1
  product record rec7: I16
  param prm1: I32 default 1
  product container cont23
  product record rec4: string array
  guarded input port pi1: [6] K.P21
  product container cont30
  state machine instance smi4: M.N.SM22
  product container cont12
  product container cont22
  async command NOP
  async command cmd1()
  event ev2(a0: I8, a1: K.E15) severity diagnostic format "e {} {}"
  guarded command cmd4(a0: M.N.T18)
  product container cont20
  product container cont26
  product container cont13
  product container cont16
  output port po3: M.P20
  product container cont28
  product record rec1: K.S16
  sync command cmd6()
  product record rec0: F64 array
  product record rec8: K.S9
  param prm0: F64 default 1
  internal port ip0(a0: K.S16)
  internal port ip7(a0: M.E1, a1: M.N.T10)
  guarded command cmd5()
  state machine instance smi2: M.N.SM22
  event ev6(a0: bool) severity diagnostic format "e {}"
  product container cont21
  event ev3(a0: K.E15) severity diagnostic format "e {}"
  event ev0() severity warning low format "e"
  product container cont14
  param prm4: I8 default 1
  internal port ip2(a0: M.E1, a1: M.T2)
  product container cont24
  product container cont27
  product container cont15
  state machine instance smi0: M.N.SM22
  internal port ip8()
  product container cont18
  product container cont11
  product container cont8
  telemetry ch1: F64
  state machine instance smi1: M.N.SM22
  internal port ip4()
  internal port ip3(a0: I8, a1: K.S9)
  param prm2: U8 default 1
  product container cont29
  telemetry ch3: U64
  product container cont17
  product container cont5
  output port po2: K.P21
  event ev1() severity diagnostic format "e"
  sync command cmd3()
  product record rec2: K.E15
}
module M {
module N {
active component C30 {
  telemetry port tlmOut
  sync product recv port productRecvIn
  command recv port cmdIn
  param set port prmSetOut
  command resp port cmdResponseOut
  param get port prmGetOut
  text event port textEventOut
  product send port productSendOut
  event port eventOut
  time get port timeGetOut
  product request port productRequestOut
  command reg port cmdRegOut
  product get port productGetOut
  output port po0: [3] M.P20
  output port po1: [6] K.P21
  sync input port pi2: [1] K.P21
  sync input port pi3: [6] K.P21
  output port po4: [2] K.P21
  output port po5: M.P20
  output port po6: [2] K.P21
  output port po7: K.P21
  guarded input port pi8: [6] M.P19
  guarded input port pi9: [3] K.P21
  output port po10: [2] M.P20
  sync input port pi11: [2] M.P20
  import M.If28
  import M.N.If24
  async command NOP
  telemetry ch0: string id 0x0
  telemetry ch1: F32 update on change
  telemetry ch2: F32 id 0x6 update on change
  telemetry ch3: K.A13
  telemetry ch4: U8
  telemetry ch5: bool id 0xF
  telemetry ch6: I64 id 0x12 update on change
  event ev0(a0: K.E15) severity diagnostic id 0x0 format "e {}"
  event ev1(a0: M.E7, a1: I16) severity warning low id 0x3 format "e {} {}"
  event ev2(a0: I8) severity diagnostic format "e {}"
  event ev3(a0: S5, a1: I64) severity diagnostic format "e {} {}"
  event ev4() severity activity high format "e"
  event ev5(a0: M.N.T10, a1: I64) severity diagnostic id 0xF format "e {} {}"
  event ev6(a0: F32) severity activity high format "e {}"
  event ev7() severity diagnostic format "e"
  event ev8() severity activity high id 0x18 format "e"
  sync command cmd0(a0: M.N.S4)
  sync command cmd1(a0: U16)
  guarded command cmd2(a0: K.S17)
  guarded command cmd3()
  sync command cmd4(a0: U64)
  param prm0: I8 default 1
  param prm1: U8 default 1 id 0x3
  param prm2: I16 default 1
  param prm3: I64 default 1 id 0x9
  param prm4: F32 default 1
  param prm5: U32 default 1 id 0xF
  param prm6: U16 default 1
  product record rec0: I8
  product record rec1: K.S17 array id 0x3
  product record rec2: U64
  product record rec3: K.E15 array
  product record rec4: M.E7 id 0xC
  product record rec5: M.N.T18
  product record rec6: M.T6
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7 id 0x15
  product container cont8
  product container cont9
  product container cont10
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14
  product container cont15
  product container cont16 id 0x30
  product container cont17
  product container cont18
  product container cont19 id 0x39
  product container cont20 id 0x3C
  product container cont21 id 0x3F
  product container cont22 id 0x42
  product container cont23
  product container cont24
  product container cont25
  product container cont26 id 0x4E
  product container cont27
  product container cont28
  product container cont29
  product container cont30
  product container cont31
  product container cont32
}
}
}
module M {
queued component C31 {
  time get port timeGetOut
  event port eventOut
  product request port productRequestOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  command recv port cmdIn
  telemetry port tlmOut
  product send port productSendOut
  param get port prmGetOut
  product get port productGetOut
  sync product recv port productRecvIn
  text event port textEventOut
  param set port prmSetOut
  async command cmd0(a0: U64)
  output port po3: [6] K.P21
  state machine instance smi1: M.N.SM22
  product record rec6: I8
  event ev1(a0: M.N.T10, a1: K.S16) severity diagnostic format "e {} {}"
  event ev4(a0: I64, a1: M.E1) severity activity high format "e {} {}"
  product record rec1: U32
  internal port ip3(a0: bool, a1: F32)
  internal port ip4()
  product record rec2: M.N.T8
  output port po23: [1] K.P21
  output port po21: [2] M.P20
  param prm1: U64 default 1
  guarded command cmd1(a0: I16)
  product record rec8: U64
  sync input port pi17: M.P19
  guarded command cmd4()
  state machine instance smi0: M.N.SM22
  async input port pi0: [1] K.P21
  event ev0(a0: K.S16, a1: I32) severity activity high format "e {} {}"
  product record rec3: string size 34 array
  sync input port pi5: [6] M.P19
  product record rec0: M.N.S4 array
  telemetry ch0: U32 update on change
  output port po32: [6] M.P19
  output port po1: [2] M.P19
  product record rec4: U32
  guarded command cmd2(a0: U16, a1: M.S3)
  product record rec7: S5 array
  guarded input port pi10: [3] M.P19
  output port po20: K.P21
  telemetry ch2: U64 update on change
  async input port pi28: [3] M.P19
  async input port pi4: [3] K.P21
  async input port pi13: [6] M.P20
  guarded input port pi33: K.P21
  internal port ip1()
  output port po11: M.P19
  output port po29: [3] M.P19
  output port po8: [1] M.P20
  telemetry ch1: M.N.T10
  output port po2: M.P20
  output port po31: [6] M.P20
  guarded input port pi6: [3] K.P21
  product container cont0
  sync input port pi25: [2] M.P19
  event ev3(a0: M.N.T8, a1: U64) severity diagnostic format "e {} {}"
  output port po9: [3] M.P19
  output port po7: [6] M.P20
  output port po18: [6] M.P19
  output port po12: [6] M.P20
  param prm2: U16 default 1
  sync input port pi26: K.P21
  guarded input port pi27: [3] M.P19
  telemetry ch3: K.S9 update on change
  guarded input port pi16: [3] K.P21
  output port po22: [6] K.P21
  product record rec5: M.S3
  event ev2(a0: M.E14, a1: M.N.T18) severity activity high format "e {} {}"
  async input port pi14: [1] M.P19
  guarded input port pi19: [3] M.P19
  output port po24: [3] M.P19
  param prm0: U16 default 1
  internal port ip0()
  output port po15: M.P19
  internal port ip2()
  sync command cmd5()
  async command cmd6(a0: U8)
  async command cmd3(a0: K.S9)
  output port po30: K.P21
}
}
module M {
module N {
active component C32 {
  time get port timeGetOut
  event port eventOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  param set port prmSetOut
  product request port productRequestOut
  command resp port cmdResponseOut
  command recv port cmdIn
  product send port productSendOut
  product get port productGetOut
  text event port textEventOut
  command reg port cmdRegOut
  param get port prmGetOut
  guarded input port pi0: [3] M.P19
  sync input port pi1: [6] K.P21
  output port po2: [2] M.P20
  output port po3: K.P21
  guarded input port pi4: [6] M.P20
  sync input port pi5: [6] K.P21
  guarded input port pi6: [3] M.P19
  async command NOP
  telemetry ch0: I8 id 0x0 update on change
  telemetry ch1: string
  telemetry ch2: I16 update on change
  telemetry ch3: K.S16 update on change
  telemetry ch4: M.T2
  telemetry ch5: I8 update on change
  telemetry ch6: U64 update on change
  telemetry ch7: F32 update on change
  telemetry ch8: U64 id 0x18
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1() severity activity high format "e"
  event ev2() severity diagnostic format "e"
  event ev3() severity activity high id 0x9 format "e"
  event ev4() severity diagnostic id 0xC format "e"
  event ev5(a0: M.E14) severity activity high format "e {}"
  event ev6() severity activity high format "e"
  async command cmd0(a0: F32)
  async command cmd1()
  param prm0: F64 default 1
  param prm1: F32 default 1
  param prm2: I16 default 1 id 0x6
  param prm3: I32 default 1 id 0x9
  param prm4: I64 default 1
  param prm5: I16 default 1
  param prm6: I32 default 1
  param prm7: U16 default 1 id 0x15
  param prm8: U8 default 1
  param prm9: I64 default 1 id 0x1B
  param prm10: F64 default 1 id 0x1E
  param prm11: I16 default 1 id 0x21
  product record rec0: I8 array id 0x0
  product record rec1: M.N.T8
  product record rec2: U8 array id 0x6
  product record rec3: M.N.T18
  product record rec4: string size 31 array id 0xC
  product record rec5: M.N.T18
  product record rec6: I16 array
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  state machine instance smi0: M.N.SM22
  state machine instance smi1: M.N.SM22
}
}
}
module M {
active component C33 {
  product get port productGetOut
  param get port prmGetOut
  time get port timeGetOut
  telemetry port tlmOut
  param set port prmSetOut
  command recv port cmdIn
  sync product recv port productRecvIn
  event port eventOut
  product send port productSendOut
  text event port textEventOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  product request port productRequestOut
  event ev11(a0: U8, a1: K.S17) severity diagnostic format "e {} {}"
  guarded command cmd1()
  product record rec4: F64
  guarded command cmd3(a0: K.E12)
  event ev13(a0: I64) severity diagnostic format "e {}"
  telemetry ch4: U16 update on change
  async input port pi0: K.P21
  event ev2(a0: F32) severity warning low format "e {}"
  event ev7(a0: F32, a1: K.S16) severity warning low format "e {} {}"
  telemetry ch0: I8
  product record rec0: M.E14
  event ev12(a0: string) severity diagnostic format "e {}"
  state machine instance smi1: M.N.SM22
  product container cont1
  event ev4(a0: K.S17) severity warning low format "e {}"
  output port po1: [3] M.P19
  event ev5(a0: M.E7) severity diagnostic format "e {}"
  event ev14(a0: M.N.T10, a1: M.N.T10) severity warning low format "e {} {}"
  product record rec3: M.S3 array
  event ev8(a0: bool, a1: U64) severity activity high format "e {} {}"
  event ev0(a0: M.N.T8) severity activity high format "e {}"
  state machine instance smi0: M.N.SM22
  product container cont0
  param prm1: I8 default 1
  event ev6() severity warning low format "e"
  event ev3() severity diagnostic format "e"
  event ev10(a0: U8, a1: M.T2) severity warning low format "e {} {}"
  guarded command cmd2()
  telemetry ch5: U8 update on change
  output port po3: M.P19
  event ev9(a0: M.S3, a1: U64) severity activity high format "e {} {}"
  product record rec6: K.S16
  product record rec2: F64
  state machine instance smi3: M.N.SM22
  product record rec5: M.N.T8 array
  telemetry ch2: U32 update on change
  product record rec1: K.E15
  state machine instance smi4: M.N.SM22
  event ev1() severity warning low format "e"
  event ev15(a0: M.N.T8, a1: I32) severity warning low format "e {} {}"
  state machine instance smi2: M.N.SM22
  guarded command cmd4(a0: I64)
  telemetry ch3: M.N.T18 update on change
  async command cmd0(a0: M.E14, a1: F64)
  sync input port pi2: [6] K.P21
  internal port ip0()
  telemetry ch1: string
  telemetry ch6: U16
  param prm0: U32 default 1
  event ev16(a0: M.T6) severity warning low format "e {}"
}
}
module M {
module N {
instance i34: M.C33 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i35: M.N.C30 base id 0x20000 queue size 10 stack size 1024 priority 5
}
instance i36: M.C31 base id 0x30000 queue size 10
module M {
module N {
instance i37: M.N.C32 base id 0x40000 queue size 10 stack size 1024 priority 5
}
}
instance i38: C29 base id 0x50000 queue size 10 stack size 1024 priority 5
module M {
instance i39: C29 base id 0x60000 queue size 10 stack size 1024 priority 5
}
module K {
instance i40: M.C33 base id 0x70000 queue size 10 stack size 1024 priority 5
}
instance i41: M.N.C30 base id 0x80000 queue size 10 stack size 1024 priority 5
module M {
instance i42: C29 base id 0x90000 queue size 10 stack size 1024 priority 5
}
module M {
instance i43: M.C33 base id 0xA0000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i44: M.N.C32 base id 0xB0000 queue size 10 stack size 1024 priority 5
}
}
instance i45: C29 base id 0xC0000 queue size 10 stack size 1024 priority 5
module K {
deployment topology AaTop46 {
  instance M.i42
  instance M.N.i44
  instance i45
  instance M.N.i37
  instance M.i35
  instance i36
  instance M.i43
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog { M.i42 }
  connections G0 {
    M.i35.po5 -> M.N.i44.pi4[4]
    i45.x4o2 -> i36.pi17
    i45.po2[0] -> M.i35.x5i1
    M.i42.po3[0] -> M.N.i37.pi4
    M.N.i37.po2[0] -> i45.pi0[2]
    M.N.i44.po3 -> M.i35.pi3
    M.i35.x1o4[0] -> i36.pi17
    M.i43.po3 -> M.N.i44.pi6[0]
    M.i43.po1 -> M.i35.x1i5
    M.N.i37.po3 -> M.i35.pi9
    i36.po12 -> M.N.i44.pi4
    i45.po4[0] -> M.i35.pi11
    i36.po2 -> M.N.i37.pi4[0]
    i45.x4o3 -> M.i35.pi8
    i36.po9 -> M.i35.x1i5
    M.i42.x4o6 -> M.N.i37.pi5[2]
    M.N.i44.po2 -> i45.pi0[2]
    i36.po15 -> i36.pi14
    M.i42.x4o3 -> i36.pi10
    i36.po12[1] -> M.i35.pi11
    M.i43.po1 -> i36.pi28[1]
    M.N.i37.po2[1] -> i36.pi13[5]
    M.i42.x4o2 -> i36.pi25
  }
  connections G1 {
    M.i35.po10 -> i36.pi13
    i36.po22 -> M.i35.pi9
    M.i43.po1 -> M.N.i37.pi6
    M.i42.x4o1[0] -> M.i35.pi9[1]
    i36.po7[0] -> i36.pi13
    M.i35.po7 -> i36.pi0[0]
    M.i35.x5o0[0] -> M.i35.pi8
    M.i35.x1o2 -> i36.pi28
    i45.po4[1] -> M.i35.pi11[1]
    i36.po24 -> M.N.i37.pi6
    M.i42.x4o2[1] -> i36.pi17[0]
    M.i42.po2 -> i36.pi4[2]
    M.N.i44.po2 -> M.N.i37.pi4
    M.i35.x1o1 -> M.i42.pi0
    M.i35.po0[0] -> M.N.i37.pi4
    M.i42.x4o1 -> M.i35.pi3[1]
    M.i35.x1o2[1] -> M.i42.x4i4
  }
  connections G2 {
    i36.po7 -> M.i42.pi0
    M.i35.x1o1 -> M.N.i37.pi4
    i45.x4o1[0] -> i36.pi16[2]
  }
  connections G3 {
    i45.po3[0] -> M.N.i37.pi4
    M.i35.x5o0 -> i36.pi17
    i36.po9[1] -> i36.pi10
  }
  connections G4 {
    i36.po21 -> M.N.i44.pi4
  }
  connections G5 {
    M.i35.x1o6 -> M.N.i37.pi1
    i36.po21[1] -> M.N.i44.pi4[5]
    i36.po29 -> i45.x4i5
    i36.po18 -> i36.pi14[0]
    i36.po18 -> i36.pi5
    i36.po23 -> M.i43.pi0
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      
    }
    packet Pk1 group 3 {
      
    }
  } omit {
    i36.ch1
    M.i42.ch2
    M.i43.ch2
    M.N.i44.ch6
    M.i35.ch6
    M.i35.ch0
    M.i35.ch4
    M.N.i44.ch5
    M.N.i44.ch2
    M.N.i37.ch4
    M.N.i44.ch1
    M.N.i37.ch8
    M.N.i44.ch7
    M.N.i37.ch5
    M.i43.ch6
    M.i42.ch0
    M.i35.ch5
    M.N.i44.ch0
    M.i43.ch5
    M.i35.ch3
    i36.ch2
    M.i43.ch3
    M.i43.ch4
    M.i35.ch1
    M.i35.ch2
    M.i42.ch1
    i45.ch1
    M.N.i44.ch3
    M.i42.ch3
    M.N.i37.ch2
    M.i43.ch0
    M.N.i37.ch3
    i36.ch0
    M.N.i37.ch0
    i45.ch0
    M.i43.ch1
    i45.ch2
    M.N.i37.ch6
    i36.ch3
    M.N.i44.ch4
    M.N.i37.ch7
    M.N.i44.ch8
    i45.ch3
    M.N.i37.ch1
  }
  telemetry packets PS1 {
    packet Pk0 group 0 {
      
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 id 4 group 2 {
      
    }
    packet Pk3 id 6 group 1 {
      
    }
    packet Pk4 group 1 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 group 1 {
      
    }
  } omit {
    M.i35.ch0
    M.i35.ch5
    M.N.i37.ch4
    M.N.i37.ch2
    M.i43.ch1
    M.i35.ch1
    i36.ch3
    i36.ch0
    M.i43.ch5
    M.i35.ch4
    M.i35.ch2
    M.N.i37.ch3
    M.N.i44.ch0
    i45.ch1
    M.i43.ch2
    M.i42.ch1
    M.N.i44.ch2
    M.N.i37.ch8
    i45.ch3
    M.i43.ch0
    M.N.i37.ch1
    M.N.i44.ch4
    M.N.i44.ch3
    i36.ch1
    M.i35.ch3
    M.i42.ch3
    M.N.i37.ch7
    M.N.i44.ch6
    i36.ch2
    M.i42.ch0
    M.i43.ch3
    M.N.i44.ch5
    M.N.i44.ch7
    M.i43.ch6
    M.N.i44.ch1
    M.i35.ch6
    M.N.i37.ch5
    M.i43.ch4
    i45.ch0
    M.i42.ch2
    M.N.i37.ch0
    i45.ch2
    M.N.i44.ch8
    M.N.i37.ch6
  }
  telemetry packets PS2 {
    packet Pk0 group 0 {
      M.i42.ch1
      M.i35.ch3
      i36.ch3
      M.N.i37.ch8
      M.i43.ch5
    }
    packet Pk1 id 2 group 0 {
      i36.ch2
      M.N.i37.ch5
      M.i35.ch0
      M.N.i37.ch7
      M.N.i44.ch5
    }
    packet Pk2 group 0 {
      M.N.i44.ch0
      M.i35.ch1
      M.i42.ch2
      M.i43.ch4
      M.i43.ch1
    }
    packet Pk3 group 1 {
      M.i43.ch2
      i45.ch0
      M.i35.ch4
      M.i42.ch0
      M.i35.ch6
    }
    packet Pk4 id 8 group 3 {
      i45.ch3
      M.N.i44.ch7
      M.i43.ch0
      M.N.i44.ch8
      M.N.i37.ch4
    }
    packet Pk5 group 0 {
      M.N.i44.ch6
      M.N.i37.ch2
      i45.ch2
      i45.ch1
      M.N.i37.ch1
    }
    packet Pk6 id 12 group 1 {
      i36.ch0
      M.i42.ch3
      M.N.i37.ch6
      M.i35.ch5
    }
  } omit {
    M.N.i44.ch2
    M.i43.ch6
    M.N.i44.ch1
    i36.ch1
    M.N.i37.ch0
    M.i43.ch3
    M.N.i44.ch3
    M.i35.ch2
    M.N.i37.ch3
    M.N.i44.ch4
  }
  telemetry packets PS3 {
    packet Pk0 group 1 {
      i45.ch2
      M.N.i37.ch8
      M.i43.ch5
      M.i35.ch0
      M.N.i37.ch0
      M.N.i37.ch4
      M.i42.ch3
      i36.ch0
      M.i43.ch0
    }
    packet Pk1 id 2 group 1 {
      M.i35.ch4
      M.i43.ch4
      M.N.i44.ch3
      i45.ch3
      M.N.i44.ch1
      M.i42.ch2
      M.i43.ch2
      M.i43.ch3
      M.N.i44.ch0
    }
    packet Pk2 id 4 group 1 {
      M.i43.ch1
      i36.ch2
      M.N.i37.ch2
      M.N.i44.ch7
      M.N.i44.ch2
      M.i42.ch0
      M.N.i37.ch7
      M.i35.ch6
      i36.ch3
    }
    packet Pk3 id 6 group 3 {
      i45.ch0
      M.N.i44.ch5
      M.N.i37.ch1
      i36.ch1
      M.i43.ch6
      M.N.i44.ch8
      M.N.i44.ch4
      M.N.i37.ch3
    }
  } omit {
    M.N.i37.ch6
    M.i35.ch2
    M.i35.ch1
    i45.ch1
    M.i42.ch1
    M.N.i37.ch5
    M.i35.ch3
    M.N.i44.ch6
    M.i35.ch5
  }
  telemetry packets PS4 {
    packet Pk0 group 3 {
      M.i43.ch4
      i45.ch1
      M.N.i37.ch7
      M.N.i44.ch8
    }
    packet Pk1 group 0 {
      M.i35.ch4
      M.i35.ch5
      M.N.i37.ch4
      M.i35.ch0
    }
    packet Pk2 id 4 group 3 {
      M.i42.ch0
      M.i35.ch6
      M.N.i44.ch5
      M.i43.ch6
      M.i35.ch6
    }
    packet Pk3 id 6 group 2 {
      M.N.i44.ch2
      M.N.i37.ch5
      M.N.i44.ch3
      M.N.i44.ch1
    }
    packet Pk4 id 8 group 2 {
      M.N.i37.ch8
      M.i35.ch1
      M.N.i44.ch0
      M.i43.ch2
      M.N.i37.ch8
    }
    packet Pk5 group 2 {
      M.i43.ch3
      M.N.i44.ch4
      M.N.i44.ch7
    }
    packet Pk6 group 2 {
      M.N.i37.ch0
      i36.ch0
      i36.ch3
    }
  } omit {
    M.N.i37.ch3
    M.N.i37.ch2
    i45.ch2
    M.i43.ch5
    i36.ch2
    M.i42.ch1
    M.N.i44.ch6
    M.i35.ch2
    M.i42.ch3
    i45.ch0
    M.N.i37.ch6
    M.i35.ch3
    M.i42.ch2
    i36.ch1
    M.i43.ch1
    M.i43.ch0
    i45.ch3
    M.N.i37.ch1
  }
}
}
include "inc.fppi"
deployment topology Top48 {
  import M.Top47
  instance i45
  instance i41
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  text event connections instance Fx.txtLog
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.i42.ch3
      M.i35.ch6
      M.i43.ch2
      M.N.i37.ch8
      M.i43.ch3
      M.i43.ch4
      i36.ch1
      i41.ch4
      M.i43.ch6
      M.i35.ch1
      M.N.i37.ch7
      i38.ch3
      M.N.i34.ch1
      i36.ch2
      M.N.i44.ch1
      M.i43.ch0
      M.i43.ch1
      M.N.i44.ch3
    }
  } omit {
    M.N.i37.ch0
    K.i40.ch5
    M.i35.ch5
    M.i39.ch2
    K.i40.ch4
    M.i35.ch2
    K.i40.ch1
    M.i39.ch1
    i45.ch1
    M.N.i34.ch6
    i38.ch1
    M.N.i37.ch6
    i36.ch0
    K.i40.ch3
    M.N.i44.ch2
    M.N.i44.ch8
    M.N.i34.ch0
    M.i39.ch3
    M.N.i37.ch4
    M.i42.ch2
    M.N.i34.ch3
    M.i35.ch0
    K.i40.ch0
    i38.ch2
    i36.ch3
    i45.ch3
    i41.ch0
    M.i43.ch5
    M.N.i44.ch0
    i45.ch0
    M.N.i37.ch5
    M.N.i37.ch2
    M.i42.ch1
    M.N.i44.ch6
    i41.ch6
    M.N.i37.ch3
    i41.ch1
    M.i39.ch0
    M.N.i34.ch4
    i41.ch2
    M.i35.ch3
    i41.ch3
    i41.ch5
    M.i35.ch4
    i38.ch0
    M.N.i37.ch1
    M.N.i44.ch5
    M.N.i44.ch7
    M.N.i34.ch2
    i45.ch2
    M.i42.ch0
    M.N.i44.ch4
    K.i40.ch6
    K.i40.ch2
    M.N.i34.ch5
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      K.i40.ch4
    }
    packet Pk1 id 2 group 3 {
      
    }
    packet Pk2 id 4 group 3 {
      
    }
    packet Pk3 id 6 group 1 {
      
    }
    packet Pk4 group 3 {
      
    }
    packet Pk5 group 0 {
      
    }
    packet Pk6 group 3 {
      
    }
  } omit {
    M.i35.ch1
    i45.ch3
    i41.ch3
    K.i40.ch3
    i41.ch4
    M.N.i34.ch5
    i36.ch1
    M.N.i34.ch2
    i45.ch0
    K.i40.ch5
    M.N.i37.ch1
    M.N.i37.ch8
    M.N.i44.ch7
    M.N.i34.ch3
    M.i43.ch0
    M.N.i34.ch1
    M.N.i37.ch0
    M.i35.ch2
    M.i42.ch2
    M.i43.ch6
    M.N.i44.ch4
    M.i43.ch2
    M.N.i34.ch0
    i41.ch5
    M.i39.ch1
    i38.ch0
    M.i43.ch1
    K.i40.ch6
    i45.ch2
    M.N.i44.ch5
    M.i42.ch1
    M.N.i44.ch8
    M.i35.ch3
    K.i40.ch0
    i36.ch0
    M.i39.ch0
    K.i40.ch1
    M.i39.ch2
    M.N.i34.ch6
    K.i40.ch2
    i38.ch3
    i38.ch2
    M.i42.ch0
    M.N.i37.ch7
    M.N.i37.ch6
    i45.ch1
    M.N.i44.ch0
    M.i43.ch4
    i38.ch1
    M.i42.ch3
    M.i43.ch3
    i41.ch6
    M.N.i37.ch2
    i41.ch0
    i36.ch3
    M.i39.ch3
    M.i35.ch5
    M.i43.ch5
    M.N.i44.ch3
    M.i35.ch4
    i41.ch2
    M.i35.ch6
    M.i35.ch0
    M.N.i37.ch4
    M.N.i44.ch2
    M.N.i37.ch5
    M.N.i34.ch4
    i36.ch2
    M.N.i37.ch3
    i41.ch1
    M.N.i44.ch6
    M.N.i44.ch1
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 3 {
      M.N.i37.ch7
      M.N.i34.ch6
      M.i35.ch1
      i38.ch3
      M.i35.ch6
      M.N.i37.ch4
      i36.ch0
    }
    packet Pk1 group 0 {
      M.N.i34.ch2
      i41.ch1
      M.i39.ch1
      M.N.i44.ch6
      M.N.i44.ch0
      M.i35.ch5
      M.i35.ch0
    }
    packet Pk2 id 4 group 2 {
      i45.ch0
      M.i43.ch6
      M.i39.ch3
      M.N.i34.ch1
      i45.ch1
      M.N.i34.ch5
      M.i39.ch2
    }
    packet Pk3 id 6 group 3 {
      i38.ch0
      M.N.i37.ch5
      i36.ch3
      i45.ch3
      M.i42.ch2
      M.i42.ch0
      i41.ch2
      i38.ch0
    }
    packet Pk4 group 1 {
      i41.ch0
      M.N.i37.ch1
      i36.ch1
      i41.ch6
      M.i43.ch4
      M.N.i34.ch0
    }
  } omit {
    K.i40.ch0
    M.N.i37.ch3
    i41.ch4
    K.i40.ch1
    M.i43.ch0
    M.i35.ch4
    M.N.i34.ch4
    M.N.i37.ch6
    i41.ch5
    K.i40.ch5
    M.N.i44.ch5
    M.i43.ch3
    M.i43.ch2
    K.i40.ch6
    K.i40.ch3
    M.i35.ch3
    M.i43.ch5
    i41.ch3
    M.i43.ch1
    M.i39.ch0
    M.N.i44.ch3
    M.i42.ch3
    i38.ch2
    M.N.i37.ch0
    M.N.i37.ch2
    K.i40.ch2
    M.N.i44.ch2
    M.N.i44.ch7
    M.i42.ch1
    K.i40.ch4
    M.i35.ch2
    M.N.i44.ch4
    i36.ch2
    M.N.i44.ch1
    i38.ch1
    i45.ch2
    M.N.i37.ch8
    M.N.i34.ch3
    M.N.i44.ch8
  }
  telemetry packets PS3 {
    packet Pk0 group 3 {
      i38.ch3
      M.N.i37.ch0
      M.N.i44.ch3
      i41.ch2
      i45.ch0
      M.i35.ch0
      M.N.i44.ch5
      M.N.i34.ch2
    }
    packet Pk1 group 2 {
      i41.ch0
      M.i35.ch4
      M.i42.ch1
      M.N.i37.ch1
      M.N.i34.ch0
      M.i35.ch5
      M.i35.ch6
      M.N.i44.ch7
    }
    packet Pk2 group 3 {
      M.i43.ch2
      M.i43.ch4
      i41.ch5
      K.i40.ch1
      M.i35.ch1
      i38.ch2
      M.i42.ch2
      M.i43.ch1
    }
    packet Pk3 id 6 group 3 {
      M.N.i34.ch1
      M.i43.ch6
      M.N.i37.ch6
      i41.ch6
      i36.ch3
      M.N.i44.ch8
      M.N.i34.ch5
    }
    packet Pk4 id 8 group 2 {
      i36.ch2
      M.N.i37.ch7
      M.N.i37.ch4
      M.i43.ch3
      M.N.i37.ch3
      M.i42.ch0
      M.N.i34.ch4
    }
    packet Pk5 id 10 group 2 {
      M.i43.ch0
      i41.ch4
      M.N.i37.ch5
      i38.ch1
      i38.ch0
      K.i40.ch3
      M.i39.ch3
    }
    packet Pk6 id 12 group 1 {
      K.i40.ch6
      K.i40.ch5
      i45.ch1
      M.i43.ch5
      M.i35.ch2
      M.N.i34.ch3
      M.N.i37.ch2
    }
  } omit {
    M.i35.ch3
    M.N.i44.ch1
    i36.ch0
    M.i39.ch1
    M.N.i44.ch2
    M.N.i44.ch4
    K.i40.ch4
    M.N.i44.ch6
    K.i40.ch2
    M.N.i44.ch0
    i45.ch2
    K.i40.ch0
    i36.ch1
    i41.ch3
    i45.ch3
    M.N.i37.ch8
    i41.ch1
    M.i42.ch3
    M.N.i34.ch6
    M.i39.ch0
    M.i39.ch2
  }
  telemetry packets PS4 {
    packet Pk0 group 3 {
      M.N.i37.ch7
      M.N.i34.ch3
      M.i39.ch1
      K.i40.ch5
      M.N.i37.ch2
      i38.ch3
      M.i43.ch0
      M.N.i44.ch4
      M.i43.ch3
      M.i43.ch5
      i38.ch0
      i38.ch2
      i45.ch1
      M.i43.ch2
      M.N.i44.ch6
      M.N.i37.ch0
      M.i35.ch3
    }
    packet Pk1 id 2 group 0 {
      i45.ch3
      M.N.i37.ch3
      M.N.i44.ch8
      M.i39.ch0
      K.i40.ch1
      M.N.i34.ch4
      i36.ch3
      M.i35.ch1
      i36.ch1
      M.N.i34.ch6
      M.N.i37.ch4
      i38.ch1
      M.N.i37.ch6
      M.N.i44.ch1
      i41.ch3
      M.i35.ch6
    }
    packet Pk2 id 4 group 1 {
      M.N.i34.ch1
      M.i43.ch4
      M.i39.ch3
      M.N.i37.ch5
      M.i42.ch3
      M.N.i44.ch0
      i41.ch2
      M.N.i44.ch7
      M.i43.ch6
      M.N.i44.ch5
      i41.ch1
      K.i40.ch0
      M.i42.ch1
      K.i40.ch6
      M.N.i34.ch0
      M.i43.ch1
    }
  } omit {
    M.i42.ch0
    i45.ch0
    i41.ch0
    M.i35.ch2
    i41.ch6
    M.N.i37.ch8
    M.i42.ch2
    K.i40.ch4
    M.i35.ch5
    M.i39.ch2
    M.N.i44.ch3
    M.N.i34.ch5
    i41.ch4
    M.i35.ch0
    K.i40.ch3
    M.N.i44.ch2
    i36.ch0
    M.i35.ch4
    M.N.i37.ch1
    K.i40.ch2
    i45.ch2
    i41.ch5
    M.N.i34.ch2
    i36.ch2
  }
}
module M {
topology Top49 {
  instance M.i39
  import M.Top47
  instance M.i43
  instance M.i35
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc { M.i39, M.i43, M.i35 }
  event connections instance Fx.evLog
  text event connections instance Fx.txtLog
  command connections instance Fx.cmdDisp
  connections G0 {
    M.i35.x1o1[0] -> M.i39.pi0[1]
    M.i39.x4o1 -> M.i39.pi1
    M.i43.po3 -> M.i35.pi8
    M.i39.x4o2[0] -> M.i35.pi8[0]
    M.i39.x4o2 -> M.i35.x1i5
    M.i35.x5o0[0] -> M.i35.pi8
    M.i39.po3 -> M.i35.pi11
    M.i39.po2 -> M.i39.pi1
    M.i39.x4o6 -> M.i43.pi2
    M.i35.x1o3 -> M.i39.x4i5
    M.i35.po6[0] -> M.i43.pi0[0]
    M.i43.po1[0] -> M.i39.x4i5
    M.i35.po4 -> M.i35.pi9
    M.i39.x4o0[0] -> M.i35.pi11
    M.i35.po5[0] -> M.i35.pi11
    M.i35.po1[0] -> M.i43.pi2
    M.i39.x4o3 -> M.i39.x4i4[0]
    M.i35.po4 -> M.i35.pi9[1]
    M.i43.po1 -> M.i35.pi8[5]
    M.i35.po0 -> M.i39.pi0[0]
    M.i39.x4o1 -> M.i35.pi2
    M.i35.po7 -> M.i35.pi2
    M.i43.po1 -> M.i35.x1i5
    M.i35.x1o6 -> M.i35.pi2
  }
}
}
module M {
topology Top50 {
  instance M.i39
  instance M.N.i37
  import M.Top49
  instance i45
  instance M.i43
  instance K.i40
  import M.Top47
  instance i36
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { i36, M.N.i37, K.i40, M.i39, i45, M.i43 }
  time connections instance Fx.timeSrc { i45, K.i40, i36, M.i39, M.N.i37, M.i43 }
  text event connections instance Fx.txtLog
  connections G0 {
    K.i40.po3 -> i36.pi17[0]
    M.N.i37.po2[0] -> i36.pi13
    i45.po2 -> M.i43.pi2
    i36.po7[0] -> M.N.i37.pi4[4]
    i45.x4o0 -> i36.pi13
    M.N.i37.po2[1] -> i36.pi13[2]
    K.i40.po1 -> i36.pi14[0]
    i36.po32[0] -> i45.x4i4[0]
    i36.po31[0] -> i45.pi0
    M.i43.po3 -> M.i39.x4i5[0]
    K.i40.po1 -> i36.pi25[0]
    i36.po22 -> i36.pi6
    M.i39.x4o2[0] -> i36.pi19
    i45.x4o2[0] -> M.N.i37.pi0[2]
    i36.po30 -> M.i43.pi2[5]
    i45.po3 -> M.N.i37.pi4
    M.N.i37.po3[0] -> i36.pi26[0]
    i36.po24[0] -> i36.pi17
    K.i40.po1 -> i36.pi19
    M.i43.po1[0] -> i45.x4i4
    M.i39.x4o6 -> M.N.i37.pi5
    i36.po21[0] -> M.i39.pi0
    M.i39.x4o1 -> i36.pi16
    i36.po15[0] -> i36.pi25[0]
  }
}
}
topology BBTop51 {
  instance K.i40
  instance M.N.i44
  instance M.i35
  instance i36
  instance M.i42
  instance i38
  instance M.i43
  connections G0 {

  }
  connections G1 {
    M.i43.po3 -> M.i35.x1i5[0]
    K.i40.po3 -> M.i42.x4i5[0]
    M.i42.x4o0 -> i36.pi13[5]
    M.i35.po1 -> M.i35.x5i1
    M.N.i44.po2 -> i36.pi13
    i38.x4o6 -> i36.pi16
    M.i35.po0[0] -> i36.pi13[5]
  }
}
module K {
deployment topology Top52 {
  instance i45
  instance M.N.i37
  instance M.N.i34
  instance i41
  instance M.i43
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  event connections instance Fx.evLog
  time connections instance Fx.timeSrc
  param connections instance Fx.prmDb
  command connections instance Fx.cmdDisp { i41, M.N.i37, M.N.i34, i45, M.i43 }
}
}
module M {
topology Top53 {
  instance M.i39
  instance M.i43
  instance K.i40
  instance i38
  import M.Top49
  instance M.N.i37
  instance M.N.i44
  instance i36
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog
  time connections instance Fx.timeSrc { M.i39 }
  command connections instance Fx.cmdDisp
  param connections instance Fx.prmDb
  text event connections instance Fx.txtLog
}
}
module M {
topology Top54 {
  instance M.i43
  instance M.i42
  instance i41
  instance i45
  instance M.N.i37
  instance K.i40
  instance M.i35
}
}
