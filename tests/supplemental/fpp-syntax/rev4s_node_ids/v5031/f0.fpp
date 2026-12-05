module M {
module N {
enum E1: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
}
dictionary struct S2 { f9: U16, f25: U64, f22: U32, f2: F64, f1: I32, f14: I16, f13: I32, f5: F64, f4: M.N.E1, f0: M.N.E1, f31: M.N.E1, f23: I32, f28: string size 39, f32: I16, f8: I32, f7: I16, f10: M.N.E1, f21: F32, f16: [2] I16, f11: U8, f18: I16, f30: F32, f26: M.N.E1, f24: U32, f27: F32, f12: M.N.E1, f20: U32, f29: I8, f19: I8, f6: I8, f15: M.N.E1, f17: I16, f3: F32 }
module M {
dictionary array A3 = [7] S2
}
module M {
dictionary struct S4 { f1: U16, f4: F32, f8: [2] M.N.E1, f16: string, f6: I32, f2: [2] U16, f9: U16, f3: F64, f11: [1] F64, f7: [1] M.A3, f13: S2, f15: I16, f5: string, f10: F64, f12: [1] I8, f14: I64, f0: I16 }
}
module M {
port P5(a0: M.S4)
}
module M {
port P6(ref a0: M.N.E1, a1: I16)
}
module M {
port AaP7(a0: I16, a1: S2, a2: S2)
}
port P8(a0: M.A3, a1: I32)
module K {
port P9(a0: M.N.E1)
}
module M {
state machine SM10 {
  action a0
  action a1
  action a2
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  signal s7
  signal s8
  signal s9
  signal s10
  signal s11
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  signal s17
  signal s18
  signal s19
  signal s20
  signal s21
  signal s22
  signal s23
  signal s24
  signal s25
  signal s26
  signal s27
  signal s28
  signal s29
  signal s30
  signal s31
  signal s32
  signal s33
  initial enter S0
  choice C0 { if g0 do { a2 } enter C1 else enter S4 }
  choice C1 { if g0 do { a2 } enter C2 else enter C4 }
  choice C2 { if g1 do { a1, a2 } enter C3 else enter S4 }
  choice C3 { if g1 do { a1, a2 } enter C4 else enter S2 }
  choice C4 { if g1 enter S0 else enter S0 }
  state S0 { on s10 enter S1
    on s21 enter S1
    on s24 enter S4 }
  state S1 { on s14 enter S2
    on s4 if g0 enter S3 }
  state S2 { on s13 enter S3
    on s23 enter S4 }
  state S3 { on s24 enter S4
    on s16 enter C2
    on s19 do { a1 } }
  state S4 { on s0 enter C0 }
}
}
module M {
interface If11 {
  output port x0o0: M.AaP7
  guarded input port x0i1: P8
  guarded input port x0i2: [3] M.P5
  output port x0o3: M.AaP7
  output port x0o4: [6] M.P6
  guarded input port x0i5: [1] M.P5
  output port x0o6: [6] P8
  sync input port x0i7: M.P5
  guarded input port x0i8: K.P9
  sync input port x0i9: [3] P8
  guarded input port x0i10: M.P6
  guarded input port x0i11: [3] K.P9
  output port x0o12: M.P5
  sync input port x0i13: [2] K.P9
  output port x0o14: [6] P8
  guarded input port x0i15: M.AaP7
  output port x0o16: [6] M.AaP7
  sync input port x0i17: [6] M.AaP7
  guarded input port x0i18: [3] K.P9
  sync input port x0i19: [3] M.P6
  sync input port x0i20: [2] M.P5
  guarded input port x0i21: [6] M.AaP7
  output port x0o22: [1] M.AaP7
  guarded input port x0i23: [3] M.AaP7
  sync input port x0i24: [6] K.P9
  output port x0o25: [6] P8
  sync input port x0i26: [3] M.AaP7
  output port x0o27: [3] M.AaP7
  sync input port x0i28: [2] M.P6
  guarded input port x0i29: M.AaP7
  output port x0o30: [6] P8
  sync input port x0i31: P8
  sync input port x0i32: K.P9
  sync input port x0i33: [2] P8
}
}
module M {
interface If12 {

}
}
interface If13 {
  output port x2o0: [3] M.P6
  output port x2o1: M.P6
}
module M {
module N {
interface If14 {
  output port x3o0: K.P9
  guarded input port x3i1: [3] M.AaP7
  guarded input port x3i2: [3] M.P5
  sync input port x3i3: [3] M.P5
  sync input port x3i4: [6] K.P9
  output port x3o5: [6] P8
  sync input port x3i6: [1] M.P5
  sync input port x3i7: [3] M.P6
  sync input port x3i8: M.P5
  output port x3o9: [3] P8
  output port x3o10: M.AaP7
  output port x3o11: [6] M.P6
  sync input port x3i12: M.P6
  guarded input port x3i13: M.AaP7
  output port x3o14: [6] K.P9
  sync input port x3i15: [2] M.P6
  output port x3o16: M.AaP7
  sync input port x3i17: [1] K.P9
  guarded input port x3i18: [6] M.P5
  sync input port x3i19: K.P9
  guarded input port x3i20: [6] P8
  guarded input port x3i21: [1] M.P5
  guarded input port x3i22: [3] M.P5
  output port x3o23: [1] M.AaP7
  guarded input port x3i24: M.P6
  output port x3o25: M.AaP7
  output port x3o26: [6] M.P6
  guarded input port x3i27: M.AaP7
  output port x3o28: [6] M.AaP7
  output port x3o29: M.AaP7
  guarded input port x3i30: M.P6
  output port x3o31: M.AaP7
  guarded input port x3i32: K.P9
  guarded input port x3i33: [6] M.AaP7
}
}
}
module M {
module N {
interface If15 {
  output port x4o0: P8
  import M.If12
}
}
}
module K {
queued component C16 {
  sync product recv port productRecvIn
  product send port productSendOut
  product request port productRequestOut
  text event port textEventOut
  param set port prmSetOut
  event port eventOut
  product get port productGetOut
  command reg port cmdRegOut
  command recv port cmdIn
  time get port timeGetOut
  param get port prmGetOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  output port po0: [2] M.AaP7
  guarded input port pi1: [3] P8
  async input port pi2: M.P5
  output port po3: K.P9
  output port po4: [6] M.P6
  output port po5: P8
  output port po6: [3] M.P6
  output port po7: [2] M.P5
  output port po8: [2] M.P6
  telemetry ch0: M.S4
  telemetry ch1: F32
  telemetry ch2: U64
  telemetry ch3: M.S4 id 0x9
  telemetry ch4: U8 update on change
  telemetry ch5: I64
  telemetry ch6: S2
  telemetry ch7: F64
  telemetry ch8: I8 id 0x18 update on change
  telemetry ch9: I8
  telemetry ch10: F64
  telemetry ch11: U64 id 0x21
  telemetry ch12: F64 update on change
  telemetry ch13: S2
  telemetry ch14: F32
  telemetry ch15: U8
  telemetry ch16: F32 update on change
  telemetry ch17: I8 update on change
  telemetry ch18: U64
  telemetry ch19: I8 id 0x39 update on change
  telemetry ch20: I16 update on change
  telemetry ch21: M.N.E1 update on change
  telemetry ch22: U32 update on change
  telemetry ch23: F64
  telemetry ch24: M.S4
  telemetry ch25: I8 id 0x4B
  telemetry ch26: F32 id 0x4E update on change
  telemetry ch27: U64 id 0x51
  telemetry ch28: U8
  telemetry ch29: F32
  telemetry ch30: I8 id 0x5A
  telemetry ch31: M.N.E1 id 0x5D
  telemetry ch32: F64
  telemetry ch33: I64 update on change
  event ev0(a0: U64, a1: S2) severity diagnostic id 0x0 format "e {} {}"
  guarded command cmd0()
  param prm0: U8 default 1
  param prm1: I8 default 1
  param prm2: U16 default 1 id 0x6
  param prm3: I16 default 1
  param prm4: F32 default 1 id 0xC
  product record rec0: M.S4
  product record rec1: I32
  product record rec2: I16 id 0x6
  product record rec3: M.A3 id 0x9
  product record rec4: U8 id 0xC
  product record rec5: bool array id 0xF
  product record rec6: I16
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
  state machine instance smi0: M.SM10
  state machine instance smi1: M.SM10
}
}
module M {
queued component C17 {
  command reg port cmdRegOut
  product send port productSendOut
  event port eventOut
  text event port textEventOut
  command resp port cmdResponseOut
  product request port productRequestOut
  telemetry port tlmOut
  time get port timeGetOut
  sync product recv port productRecvIn
  param set port prmSetOut
  param get port prmGetOut
  product get port productGetOut
  command recv port cmdIn
  output port po0: [3] M.P6
  output port po1: K.P9
  async input port pi2: [1] M.AaP7
  async input port pi3: P8
  async input port pi4: [6] P8
  async input port pi5: [3] K.P9
  output port po6: [3] M.AaP7
  output port po7: [6] M.P5
  output port po8: [6] K.P9
  output port po9: [3] M.P6
  sync input port pi10: M.P5
  output port po11: [6] M.AaP7
  output port po12: [6] M.P6
  sync input port pi13: [3] K.P9
  output port po14: [3] K.P9
  output port po15: [1] P8
  output port po16: [3] M.P5
  guarded input port pi17: [2] P8
  output port po18: [3] M.P5
  output port po19: [1] M.P5
  guarded input port pi20: [3] M.P5
  sync input port pi21: [2] M.AaP7
  output port po22: K.P9
  guarded input port pi23: [6] M.P6
  output port po24: P8
  async input port pi25: [2] M.AaP7
  output port po26: K.P9
  output port po27: M.AaP7
  async input port pi28: M.P6
  sync input port pi29: [6] P8
  output port po30: [6] M.AaP7
  output port po31: [2] P8
  guarded input port pi32: [6] M.P6
  output port po33: [3] K.P9
  import M.If11
  import M.N.If15
  telemetry ch0: bool id 0x0 update on change
  telemetry ch1: I64 id 0x3 update on change
  telemetry ch2: M.N.E1 id 0x6
  telemetry ch3: U16 id 0x9
  telemetry ch4: M.S4 id 0xC
  telemetry ch5: I32 id 0xF update on change
  telemetry ch6: U64 update on change
  telemetry ch7: M.S4 update on change
  telemetry ch8: F32
  telemetry ch9: S2
  telemetry ch10: M.S4 update on change
  telemetry ch11: M.N.E1
  event ev0(a0: M.N.E1) severity activity high id 0x0 format "e {}"
  event ev1() severity diagnostic id 0x3 format "e"
  event ev2(a0: M.A3, a1: I64) severity activity high id 0x6 format "e {} {}"
  event ev3(a0: U8) severity activity high id 0x9 format "e {}"
  event ev4() severity activity high id 0xC format "e"
  event ev5(a0: U32) severity diagnostic id 0xF format "e {}"
  event ev6(a0: S2, a1: M.N.E1) severity warning low format "e {} {}"
  event ev7() severity activity high id 0x15 format "e"
  event ev8(a0: string size 9) severity warning low id 0x18 format "e {}"
  event ev9() severity diagnostic format "e"
  event ev10(a0: M.S4) severity diagnostic format "e {}"
  event ev11(a0: M.N.E1, a1: I16) severity diagnostic format "e {} {}"
  guarded command cmd0(a0: S2, a1: M.S4)
  sync command cmd1()
  async command cmd2(a0: M.N.E1)
  async command cmd3(a0: I16)
  async command cmd4()
  async command cmd5(a0: U64, a1: M.N.E1)
  sync command cmd6()
  param prm0: I16 default 1 id 0x0
  param prm1: I32 default 1
  param prm2: U64 default 1
  param prm3: F64 default 1
  param prm4: U32 default 1
  param prm5: I16 default 1
  param prm6: U16 default 1 id 0x12
  param prm7: I16 default 1
  param prm8: F32 default 1 id 0x18
  param prm9: F32 default 1 id 0x1B
  param prm10: U64 default 1
  param prm11: U32 default 1 id 0x21
  param prm12: I16 default 1 id 0x24
  param prm13: I64 default 1 id 0x27
  param prm14: I8 default 1 id 0x2A
  param prm15: I32 default 1
  param prm16: U64 default 1
  product record rec0: U32
  product record rec1: I32 array
  product record rec2: M.A3
  product record rec3: M.A3 array id 0x9
  product record rec4: M.A3
  product record rec5: M.A3 id 0xF
  product record rec6: M.S4 id 0x12
  product record rec7: I16 array id 0x15
  product record rec8: I32 id 0x18
  product record rec9: bool array
  product record rec10: U64
  product record rec11: M.A3
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  internal port ip0(a0: I32, a1: M.N.E1)
  state machine instance smi0: M.SM10
  state machine instance smi1: M.SM10
}
}
module K {
active component C18 {
  telemetry port tlmOut
  product request port productRequestOut
  event port eventOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  time get port timeGetOut
  param set port prmSetOut
  param get port prmGetOut
  product send port productSendOut
  product get port productGetOut
  text event port textEventOut
  sync product recv port productRecvIn
  command recv port cmdIn
  output port po0: [1] M.AaP7
  output port po1: [3] K.P9
  sync input port pi2: [1] K.P9
  output port po3: [2] P8
  async command NOP
  event ev0(a0: M.A3, a1: string size 37) severity diagnostic format "e {} {}"
  event ev1(a0: S2) severity warning low format "e {}"
  async command cmd0(a0: S2, a1: string) opcode 0x1
  async command cmd1(a0: M.S4)
  async command cmd2() opcode 0x7
  async command cmd3() opcode 0xA
  guarded command cmd4(a0: S2, a1: M.N.E1) opcode 0xD
  param prm0: U16 default 1
  param prm1: U32 default 1 id 0x3
  param prm2: I8 default 1 id 0x6
  param prm3: I64 default 1 id 0x9
  param prm4: I32 default 1
  param prm5: I8 default 1
  param prm6: I32 default 1
  param prm7: F64 default 1 id 0x15
  param prm8: I32 default 1 id 0x18
  param prm9: F64 default 1
  param prm10: I32 default 1 id 0x1E
  param prm11: I16 default 1
  param prm12: U32 default 1 id 0x24
  param prm13: I32 default 1 id 0x27
  param prm14: I16 default 1
  param prm15: U64 default 1
  param prm16: U8 default 1
  param prm17: I32 default 1
  param prm18: F64 default 1
  param prm19: I8 default 1 id 0x39
  param prm20: U16 default 1
  param prm21: F64 default 1 id 0x3F
  param prm22: F32 default 1 id 0x42
  param prm23: U8 default 1
  param prm24: F64 default 1 id 0x48
  param prm25: I64 default 1 id 0x4B
  param prm26: U32 default 1
  param prm27: U32 default 1
  param prm28: I8 default 1
  param prm29: U64 default 1 id 0x57
  param prm30: U16 default 1
  param prm31: I16 default 1
  param prm32: I16 default 1 id 0x60
  product record rec0: M.S4 id 0x0
  product record rec1: M.N.E1
  product record rec2: M.A3
  product record rec3: F32 array id 0x9
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  state machine instance smi0: M.SM10
  state machine instance smi1: M.SM10
  state machine instance smi2: M.SM10
  state machine instance smi3: M.SM10
  state machine instance smi4: M.SM10
  state machine instance smi5: M.SM10
  state machine instance smi6: M.SM10
  state machine instance smi7: M.SM10
  state machine instance smi8: M.SM10
}
}
module K {
active component C19 {
  param set port prmSetOut
  product send port productSendOut
  product get port productGetOut
  product request port productRequestOut
  param get port prmGetOut
  sync product recv port productRecvIn
  text event port textEventOut
  command recv port cmdIn
  event port eventOut
  time get port timeGetOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  telemetry ch0: U64
  product record rec3: F32
  product container cont5
  sync input port pi11: [2] P8
  product container cont10
  product container cont7
  event ev4() severity warning low format "e"
  product container cont12
  product container cont8
  output port po3: [6] K.P9
  product container cont14
  product container cont9
  async input port pi4: [1] M.P5
  output port po0: P8
  event ev3(a0: M.A3, a1: M.A3) severity warning low format "e {} {}"
  guarded command cmd0(a0: M.S4)
  product container cont15
  event ev1(a0: I16) severity activity high format "e {}"
  product record rec1: F32
  event ev2(a0: M.S4, a1: bool) severity activity high format "e {} {}"
  product container cont0
  product container cont3
  product container cont16
  output port po7: [2] M.P6
  product record rec6: I64
  event ev0(a0: U16) severity activity high format "e {}"
  product container cont11
  async command cmd2(a0: I16)
  product record rec9: string size 17
  output port po10: K.P9
  product record rec10: M.S4
  state machine instance smi5: M.SM10
  product container cont13
  product record rec5: M.S4
  guarded command cmd1(a0: M.A3)
  product record rec7: M.A3
  output port po5: [3] P8
  product record rec11: M.S4 array
  product record rec0: I32 array
  product container cont1
  param prm0: F64 default 1
  product container cont6
  product record rec4: U32
  guarded input port pi2: [2] M.P5
  product record rec2: F32
  state machine instance smi0: M.SM10
  state machine instance smi4: M.SM10
  product record rec8: S2
  product container cont2
  telemetry ch1: S2 update on change
  state machine instance smi1: M.SM10
  state machine instance smi2: M.SM10
  output port po8: [6] P8
  output port po9: [1] M.AaP7
  state machine instance smi3: M.SM10
  product container cont4
  async input port pi1: [2] M.P5
  async input port pi6: [2] M.AaP7
}
}
module M {
active component C20 {
  event port eventOut
  command reg port cmdRegOut
  command recv port cmdIn
  time get port timeGetOut
  product send port productSendOut
  param set port prmSetOut
  command resp port cmdResponseOut
  product get port productGetOut
  product request port productRequestOut
  text event port textEventOut
  sync product recv port productRecvIn
  param get port prmGetOut
  telemetry port tlmOut
  import M.N.If14
  import M.If12
  async command NOP
  telemetry ch0: I16 update on change
  telemetry ch1: I8 update on change
  event ev0(a0: U32, a1: M.N.E1) severity warning low id 0x0 format "e {} {}"
  event ev1() severity diagnostic id 0x3 format "e"
  event ev2() severity activity high id 0x6 format "e"
  param prm0: U32 default 1 id 0x0
  param prm1: U8 default 1 id 0x3
  param prm2: I32 default 1 id 0x6
  param prm3: U32 default 1
  param prm4: U16 default 1 id 0xC
  param prm5: U32 default 1
  param prm6: I64 default 1
  param prm7: F64 default 1 id 0x15
  param prm8: U64 default 1
  param prm9: I64 default 1
  param prm10: F32 default 1
  param prm11: U8 default 1
  param prm12: U64 default 1
  param prm13: I64 default 1
  param prm14: U64 default 1 id 0x2A
  param prm15: U8 default 1
  param prm16: I64 default 1
  param prm17: I64 default 1 id 0x33
  param prm18: U32 default 1
  param prm19: U8 default 1 id 0x39
  param prm20: U64 default 1 id 0x3C
  param prm21: U8 default 1 id 0x3F
  param prm22: F32 default 1
  param prm23: I64 default 1 id 0x45
  param prm24: I16 default 1
  param prm25: I8 default 1 id 0x4B
  param prm26: U64 default 1
  param prm27: U32 default 1 id 0x51
  param prm28: U8 default 1 id 0x54
  param prm29: U16 default 1 id 0x57
  param prm30: I16 default 1
  param prm31: U8 default 1
  param prm32: U32 default 1
  param prm33: I16 default 1 id 0x63
  product record rec0: S2
  product record rec1: U64
  product record rec2: I32 array id 0x6
  product record rec3: M.S4
  product record rec4: I32
  product record rec5: S2 id 0xF
  product record rec6: F64
  product record rec7: F64
  product record rec8: M.N.E1 array id 0x18
  product record rec9: M.N.E1 array id 0x1B
  product record rec10: M.A3
  product record rec11: M.S4
  product record rec12: S2 id 0x24
  product record rec13: M.N.E1 array
  product record rec14: I32
  product record rec15: M.A3
  product record rec16: U8 id 0x30
  product record rec17: U64 array id 0x33
  product record rec18: M.A3 id 0x36
  product record rec19: M.N.E1 id 0x39
  product record rec20: S2
  product record rec21: U32 id 0x3F
  product record rec22: M.S4 id 0x42
  product record rec23: U16 id 0x45
  product record rec24: I32
  product record rec25: I32 array id 0x4B
  product record rec26: M.S4
  product record rec27: S2 id 0x51
  product record rec28: M.A3 id 0x54
  product record rec29: F64
  product record rec30: S2 array id 0x5A
  product record rec31: M.S4 array id 0x5D
  product record rec32: U32 id 0x60
  product record rec33: S2
  product container cont0 id 0x0
  product container cont1 id 0x3
  internal port ip0()
  internal port ip1(a0: F32)
  internal port ip2(a0: U16, a1: bool)
  internal port ip3()
  internal port ip4(a0: M.A3, a1: U64)
  internal port ip5()
  internal port ip6(a0: bool)
  internal port ip7()
  internal port ip8()
  state machine instance smi0: M.SM10
  state machine instance smi1: M.SM10
  state machine instance smi2: M.SM10
  state machine instance smi3: M.SM10
  state machine instance smi4: M.SM10
}
}
module K {
queued component C21 {
  sync product recv port productRecvIn
  product get port productGetOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  param set port prmSetOut
  text event port textEventOut
  product request port productRequestOut
  product send port productSendOut
  time get port timeGetOut
  param get port prmGetOut
  event port eventOut
  command recv port cmdIn
  command reg port cmdRegOut
  output port po0: M.P6
  output port po1: [6] M.AaP7
  output port po2: [1] P8
  output port po3: [3] M.P6
  output port po4: [6] P8
  sync input port pi5: [3] M.P6
  sync input port pi6: [6] P8
  output port po7: [2] M.P6
  sync input port pi8: [3] M.P5
  async command NOP
  telemetry ch0: I32 id 0x0
  telemetry ch1: F32 update on change
  telemetry ch2: U64 id 0x6 update on change
  telemetry ch3: U16 update on change
  telemetry ch4: M.S4 id 0xC update on change
  telemetry ch5: I64 id 0xF
  telemetry ch6: F32 update on change
  telemetry ch7: I16 id 0x15
  telemetry ch8: S2 id 0x18 update on change
  telemetry ch9: M.N.E1
  telemetry ch10: M.N.E1 id 0x1E
  telemetry ch11: M.A3
  event ev0(a0: I8, a1: M.N.E1) severity warning low id 0x0 format "e {} {}"
  event ev1() severity warning low format "e"
  event ev2(a0: S2, a1: M.N.E1) severity diagnostic id 0x6 format "e {} {}"
  event ev3(a0: U8, a1: F32) severity warning low id 0x9 format "e {} {}"
  event ev4(a0: M.N.E1) severity warning low format "e {}"
  event ev5(a0: M.N.E1) severity warning low format "e {}"
  event ev6() severity diagnostic format "e"
  event ev7(a0: M.A3) severity diagnostic id 0x15 format "e {}"
  event ev8(a0: U64, a1: M.A3) severity diagnostic id 0x18 format "e {} {}"
  event ev9() severity warning low id 0x1B format "e"
  event ev10(a0: F32) severity activity high id 0x1E format "e {}"
  event ev11(a0: U16, a1: I16) severity warning low id 0x21 format "e {} {}"
  guarded command cmd0()
  sync command cmd1(a0: I32, a1: I8)
  guarded command cmd2(a0: M.A3, a1: I8)
  async command cmd3(a0: I8, a1: S2)
  sync command cmd4(a0: U8, a1: I32)
  sync command cmd5(a0: I8)
  sync command cmd6(a0: M.A3)
  sync command cmd7(a0: U32)
  async command cmd8(a0: S2, a1: M.N.E1)
  async command cmd9(a0: U32)
  sync command cmd10(a0: U8)
  sync command cmd11(a0: I16)
  param prm0: F64 default 1 id 0x0
  param prm1: U16 default 1 id 0x3
  param prm2: I32 default 1
  param prm3: F64 default 1
  param prm4: U64 default 1 id 0xC
  param prm5: F64 default 1
  param prm6: I32 default 1
  param prm7: F64 default 1
  param prm8: I8 default 1
  param prm9: U8 default 1
  param prm10: I16 default 1 id 0x1E
  param prm11: I32 default 1 id 0x21
  product record rec0: F32 id 0x0
  product record rec1: I16
  product record rec2: M.S4 id 0x6
  product record rec3: F32 array id 0x9
  product record rec4: M.S4
  product record rec5: S2
  product record rec6: M.S4
  product record rec7: M.A3 id 0x15
  product record rec8: M.A3 id 0x18
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  product container cont9
  product container cont10
  product container cont11
  internal port ip0()
  internal port ip1(a0: S2, a1: M.N.E1)
  internal port ip2()
  internal port ip3(a0: M.A3)
  internal port ip4(a0: S2, a1: I8)
  state machine instance smi0: M.SM10
  state machine instance smi1: M.SM10
}
}
module M {
module N {
instance i22: K.C18 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i23: K.C16 base id 0x20000 queue size 10
}
instance i24: K.C19 base id 0x30000 queue size 10 stack size 1024 priority 5
module M {
instance i25: M.C17 base id 0x40000 queue size 10
}
module M {
instance i26: K.C21 base id 0x50000 queue size 10
}
instance i27: K.C18 base id 0x60000 queue size 10 stack size 1024 priority 5
module K {
instance BBi28: K.C18 base id 0x70000 queue size 10 stack size 1024 priority 5
}
instance i29: K.C16 base id 0x80000 queue size 10
module M {
module N {
instance i30: K.C18 base id 0x90000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i31: K.C19 base id 0xA0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i32: K.C16 base id 0xB0000 queue size 10
}
module M {
instance i33: K.C18 base id 0xC0000 queue size 10 stack size 1024 priority 5
}
module M {
deployment topology Top34 {
  instance M.i31
  instance M.N.i22
  instance M.N.i30
  instance M.i33
  instance M.i25
  instance i24
  instance i29
  instance M.i23
  instance M.i32
  instance K.BBi28
  instance i27
  instance M.i26
  telemetry packets PS0 {
    packet Pk0 group 1 {
      M.i31.ch1
      M.i32.ch0
      M.i32.ch20
      M.i26.ch5
      M.i23.ch7
      i29.ch8
      M.i23.ch14
      M.i32.ch33
      M.i25.ch2
      M.i32.ch32
      M.i23.ch5
    }
    packet Pk1 group 2 {
      M.i23.ch8
      M.i26.ch3
      M.i23.ch11
      i29.ch6
      M.i32.ch5
      M.i23.ch29
      i29.ch33
      M.i23.ch32
      M.i32.ch7
      i24.ch0
      M.i23.ch4
      M.i23.ch29
    }
    packet Pk2 group 0 {
      M.i32.ch14
      M.i23.ch2
      M.i23.ch23
      i29.ch22
      M.i23.ch24
      M.i32.ch29
      M.i32.ch17
      M.i23.ch27
      M.i32.ch30
      i29.ch5
    }
    packet Pk3 group 0 {
      i29.ch28
      M.i25.ch3
      M.i23.ch22
      M.i25.ch9
      M.i25.ch5
      i29.ch24
      i29.ch30
      M.i32.ch26
      i29.ch29
      M.i32.ch19
      i29.ch24
    }
    packet Pk4 id 8 group 2 {
      M.i23.ch33
      M.i32.ch22
      M.i23.ch3
      M.i26.ch9
      M.i23.ch1
      M.i23.ch15
      M.i32.ch27
      i29.ch12
      i29.ch21
      M.i25.ch4
    }
    packet Pk5 group 0 {
      M.i32.ch4
      M.i32.ch13
      M.i32.ch8
      M.i25.ch11
      i29.ch26
      M.i32.ch16
      i29.ch18
      i29.ch1
      M.i25.ch8
      M.i26.ch10
    }
  } omit {
    M.i25.ch10
    M.i32.ch9
    M.i31.ch0
    M.i32.ch12
    i29.ch20
    M.i25.ch6
    i29.ch16
    M.i32.ch25
    i29.ch3
    M.i32.ch11
    M.i32.ch3
    M.i26.ch6
    M.i23.ch31
    M.i32.ch18
    M.i25.ch7
    M.i32.ch6
    M.i23.ch9
    M.i23.ch19
    M.i23.ch10
    i29.ch14
    M.i32.ch23
    i29.ch7
    M.i25.ch1
    i29.ch15
    M.i23.ch16
    M.i23.ch25
    M.i23.ch21
    M.i32.ch21
    M.i32.ch31
    M.i26.ch7
    i29.ch32
    M.i23.ch0
    M.i32.ch24
    M.i23.ch28
    M.i25.ch0
    i29.ch0
    i29.ch23
    M.i32.ch2
    M.i26.ch8
    M.i23.ch26
    i29.ch25
    i29.ch10
    M.i23.ch6
    M.i26.ch1
    M.i32.ch15
    M.i32.ch1
    M.i23.ch12
    M.i23.ch17
    i29.ch27
    M.i32.ch28
    i29.ch2
    i29.ch19
    M.i26.ch0
    M.i26.ch4
    i29.ch9
    i29.ch13
    i29.ch17
    i29.ch11
    M.i23.ch13
    M.i23.ch30
    i29.ch31
    i24.ch1
    i29.ch4
    M.i32.ch10
    M.i23.ch20
    M.i23.ch18
    M.i26.ch2
    M.i26.ch11
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      M.i32.ch6
      M.i26.ch0
      i29.ch21
      M.i32.ch7
      M.i32.ch9
      M.i32.ch2
    }
    packet Pk1 id 2 group 0 {
      M.i23.ch25
      i29.ch32
      i29.ch12
      i29.ch15
      M.i25.ch4
      M.i26.ch8
      i29.ch15
    }
    packet Pk2 id 4 group 1 {
      M.i32.ch18
      M.i32.ch16
      i29.ch33
      M.i26.ch2
      M.i26.ch6
      M.i23.ch11
    }
    packet Pk3 group 2 {
      M.i32.ch17
      i29.ch24
      M.i32.ch12
      M.i25.ch6
      i29.ch3
      i29.ch29
    }
    packet Pk4 id 8 group 0 {
      M.i32.ch27
      M.i26.ch1
      M.i23.ch10
      i29.ch5
      M.i23.ch30
      M.i26.ch7
    }
    packet Pk5 group 0 {
      M.i25.ch11
      M.i32.ch3
      M.i23.ch16
      M.i23.ch3
      M.i23.ch20
      M.i23.ch8
      M.i23.ch3
    }
    packet Pk6 group 2 {
      M.i25.ch3
      M.i32.ch32
      M.i23.ch15
      i24.ch1
      M.i23.ch26
      i24.ch0
    }
    packet Pk7 id 14 group 0 {
      M.i23.ch6
      M.i32.ch13
      i29.ch22
      M.i32.ch28
      M.i32.ch30
      i29.ch2
    }
    packet Pk8 id 16 group 1 {
      M.i23.ch24
      M.i23.ch4
      M.i23.ch1
      M.i32.ch22
      M.i32.ch24
    }
    packet Pk9 group 2 {
      i29.ch26
      M.i32.ch31
      i29.ch7
      M.i26.ch10
      M.i25.ch7
    }
    packet Pk10 group 3 {
      M.i23.ch9
      M.i31.ch1
      M.i23.ch17
      M.i25.ch9
      M.i23.ch2
    }
    packet Pk11 group 1 {
      i29.ch18
      i29.ch20
      M.i23.ch21
      M.i23.ch18
      i29.ch19
    }
  } omit {
    M.i25.ch8
    i29.ch30
    M.i32.ch19
    i29.ch31
    M.i23.ch23
    M.i26.ch11
    M.i25.ch0
    M.i31.ch0
    i29.ch4
    M.i32.ch21
    M.i32.ch33
    i29.ch23
    M.i32.ch4
    i29.ch25
    M.i23.ch27
    M.i23.ch7
    M.i32.ch15
    i29.ch11
    M.i23.ch12
    M.i32.ch26
    M.i26.ch3
    M.i32.ch5
    i29.ch8
    M.i23.ch29
    M.i23.ch19
    M.i23.ch33
    M.i25.ch10
    M.i25.ch5
    M.i26.ch5
    M.i23.ch31
    M.i26.ch4
    i29.ch10
    M.i23.ch28
    M.i32.ch20
    i29.ch13
    M.i32.ch1
    M.i23.ch22
    M.i32.ch10
    M.i25.ch2
    i29.ch16
    M.i32.ch8
    M.i32.ch14
    M.i23.ch13
    M.i25.ch1
    M.i23.ch32
    i29.ch9
    M.i32.ch11
    M.i23.ch0
    M.i23.ch5
    i29.ch0
    M.i32.ch25
    i29.ch27
    M.i26.ch9
    i29.ch17
    i29.ch6
    M.i32.ch29
    M.i32.ch23
    i29.ch28
    M.i23.ch14
    M.i32.ch0
    i29.ch1
    i29.ch14
  }
  telemetry packets PS2 {
    packet Pk0 group 2 {
      M.i26.ch7
      M.i31.ch1
      M.i23.ch28
      M.i26.ch3
      M.i32.ch33
      i29.ch1
      i29.ch16
      M.i23.ch27
    }
    packet Pk1 id 2 group 0 {
      M.i32.ch13
      M.i32.ch5
      i29.ch21
      M.i32.ch0
      M.i32.ch4
      i29.ch9
      M.i32.ch14
      M.i32.ch17
    }
    packet Pk2 id 4 group 1 {
      M.i32.ch8
      M.i32.ch7
      M.i25.ch10
      M.i23.ch6
      M.i26.ch0
      i24.ch0
      M.i25.ch6
      i29.ch28
    }
    packet Pk3 id 6 group 2 {
      i29.ch20
      M.i32.ch11
      M.i23.ch2
      M.i32.ch6
      M.i26.ch6
      i29.ch22
      M.i23.ch0
      M.i25.ch9
    }
    packet Pk4 id 8 group 3 {
      i29.ch29
      M.i32.ch12
      M.i25.ch2
      M.i25.ch5
      i29.ch31
      M.i23.ch32
      M.i23.ch11
      M.i23.ch20
    }
    packet Pk5 id 10 group 1 {
      M.i26.ch5
      M.i32.ch9
      M.i23.ch21
      i29.ch18
      M.i26.ch11
      M.i32.ch1
      M.i32.ch24
      i29.ch0
    }
    packet Pk6 id 12 group 1 {
      i29.ch26
      i29.ch15
      i29.ch6
      M.i23.ch31
      M.i32.ch20
      M.i23.ch33
      i29.ch8
      i29.ch30
    }
    packet Pk7 group 1 {
      i29.ch12
      M.i25.ch7
      M.i32.ch31
      M.i23.ch22
      M.i32.ch3
      M.i25.ch8
      M.i25.ch11
      M.i23.ch13
    }
    packet Pk8 group 0 {
      M.i32.ch21
      M.i32.ch10
      M.i32.ch32
      M.i23.ch26
      i29.ch13
      M.i26.ch10
      i29.ch19
      M.i26.ch9
    }
    packet Pk9 id 18 group 1 {
      i29.ch33
      i24.ch1
      M.i31.ch0
      i29.ch24
      i29.ch4
      i29.ch5
      M.i32.ch30
      i29.ch27
    }
    packet Pk10 group 1 {
      i29.ch23
      M.i32.ch16
      M.i32.ch19
      M.i23.ch15
      i29.ch25
      i29.ch11
      i29.ch3
      M.i32.ch15
      i29.ch11
    }
    packet Pk11 id 22 group 2 {
      M.i26.ch2
      M.i32.ch22
      M.i25.ch1
      i29.ch7
      M.i23.ch8
      M.i23.ch12
      M.i23.ch7
      M.i23.ch30
    }
  } omit {
    M.i25.ch3
    M.i23.ch29
    M.i23.ch4
    M.i23.ch5
    M.i23.ch18
    i29.ch32
    i29.ch2
    M.i23.ch19
    M.i26.ch4
    M.i32.ch23
    M.i32.ch26
    M.i32.ch18
    M.i23.ch3
    i29.ch14
    M.i23.ch14
    M.i23.ch25
    M.i32.ch27
    M.i25.ch0
    i29.ch10
    M.i23.ch23
    M.i32.ch29
    M.i23.ch17
    M.i32.ch2
    M.i23.ch1
    M.i32.ch25
    M.i23.ch24
    M.i23.ch10
    M.i25.ch4
    M.i23.ch16
    M.i26.ch8
    i29.ch17
    M.i32.ch28
    M.i23.ch9
    M.i26.ch1
  }
  telemetry packets PS3 {
    packet Pk0 group 3 {
      M.i23.ch0
      M.i32.ch11
    }
    packet Pk1 id 2 group 0 {
      M.i32.ch3
      M.i32.ch32
    }
    packet Pk2 id 4 group 3 {
      M.i26.ch8
      i29.ch7
    }
    packet Pk3 id 6 group 3 {
      M.i32.ch24
    }
    packet Pk4 id 8 group 2 {
      M.i32.ch0
    }
    packet Pk5 group 0 {
      M.i23.ch1
      M.i23.ch1
    }
    packet Pk6 id 12 group 1 {
      i29.ch26
      i29.ch26
    }
    packet Pk7 id 14 group 3 {
      i29.ch13
    }
    packet Pk8 group 0 {
      i29.ch19
    }
    packet Pk9 group 3 {
      M.i23.ch13
    }
    packet Pk10 group 3 {
      M.i23.ch20
    }
    packet Pk11 id 22 group 2 {
      i24.ch0
    }
  } omit {
    i29.ch8
    M.i23.ch10
    i29.ch5
    i29.ch4
    M.i25.ch11
    M.i23.ch2
    i29.ch1
    M.i23.ch17
    M.i23.ch23
    M.i26.ch2
    M.i25.ch3
    i29.ch29
    M.i23.ch19
    M.i25.ch10
    M.i32.ch10
    M.i32.ch20
    M.i26.ch6
    M.i26.ch1
    i29.ch2
    M.i25.ch8
    i29.ch32
    i29.ch11
    M.i23.ch33
    M.i32.ch23
    M.i23.ch12
    i29.ch30
    M.i25.ch0
    M.i32.ch15
    M.i26.ch0
    M.i32.ch16
    M.i32.ch18
    M.i32.ch1
    i29.ch12
    M.i23.ch3
    M.i32.ch9
    i29.ch10
    M.i26.ch9
    i29.ch0
    i29.ch17
    M.i23.ch4
    i29.ch31
    i29.ch18
    M.i32.ch17
    M.i23.ch30
    M.i23.ch27
    M.i31.ch0
    M.i32.ch22
    M.i23.ch14
    M.i32.ch29
    M.i23.ch32
    i29.ch9
    i29.ch24
    M.i32.ch27
    i29.ch16
    M.i23.ch24
    M.i25.ch2
    M.i23.ch7
    M.i25.ch6
    M.i32.ch8
    M.i26.ch4
    M.i32.ch14
    i29.ch28
    i29.ch22
    M.i23.ch8
    M.i32.ch28
    M.i23.ch25
    M.i32.ch21
    M.i32.ch6
    M.i25.ch4
    i29.ch33
    i29.ch3
    M.i31.ch1
    M.i26.ch7
    M.i25.ch1
    M.i26.ch10
    i29.ch23
    i29.ch15
    M.i23.ch26
    i29.ch27
    M.i23.ch11
    M.i23.ch15
    M.i32.ch30
    M.i26.ch11
    M.i23.ch28
    M.i32.ch7
    M.i23.ch31
    M.i23.ch9
    M.i26.ch3
    M.i32.ch31
    M.i23.ch21
    M.i32.ch26
    M.i23.ch16
    M.i32.ch4
    M.i32.ch2
    M.i32.ch13
    M.i25.ch5
    M.i32.ch12
    i24.ch1
    M.i23.ch18
    i29.ch20
    M.i23.ch22
    M.i26.ch5
    M.i32.ch33
    M.i25.ch9
    i29.ch25
    i29.ch21
    M.i23.ch29
    M.i25.ch7
    M.i32.ch19
    M.i32.ch25
    M.i23.ch5
    i29.ch14
    M.i23.ch6
    M.i32.ch5
    i29.ch6
  }
  telemetry packets PS4 {
    packet Pk0 group 3 {
      M.i23.ch0
      M.i25.ch10
      i29.ch24
      M.i26.ch6
      M.i32.ch9
      M.i25.ch3
      M.i23.ch31
      i29.ch32
      M.i23.ch10
      M.i23.ch6
      M.i25.ch4
      M.i23.ch24
      M.i32.ch24
      i29.ch29
      M.i25.ch6
      i29.ch10
      M.i23.ch20
      i29.ch4
      i29.ch15
      M.i32.ch26
      i29.ch16
      M.i32.ch8
      M.i26.ch2
      M.i23.ch18
      i29.ch0
      M.i25.ch2
      M.i26.ch3
      M.i23.ch27
      M.i32.ch4
      M.i23.ch32
      i29.ch27
      M.i32.ch13
      M.i32.ch11
      M.i32.ch31
      i29.ch9
      M.i32.ch22
      M.i23.ch28
      M.i23.ch26
      M.i31.ch0
      M.i23.ch23
      M.i32.ch7
    }
    packet Pk1 group 3 {
      M.i32.ch29
      M.i23.ch15
      M.i23.ch22
      M.i25.ch7
      M.i23.ch5
      M.i26.ch9
      M.i26.ch11
      i29.ch11
      M.i32.ch15
      M.i32.ch32
      M.i23.ch29
      M.i25.ch5
      i29.ch6
      M.i32.ch25
      M.i32.ch1
      M.i32.ch16
      M.i32.ch23
      M.i25.ch8
      M.i32.ch14
      M.i23.ch4
      M.i23.ch21
      M.i26.ch1
      M.i23.ch19
      i29.ch33
      i29.ch30
      M.i32.ch10
      M.i26.ch7
      i29.ch20
      M.i23.ch3
      M.i23.ch17
      i29.ch25
      M.i23.ch2
      i24.ch1
      M.i23.ch33
      M.i31.ch1
      M.i32.ch0
      i29.ch22
      M.i32.ch2
      i29.ch19
      M.i23.ch7
      i29.ch13
    }
    packet Pk2 id 4 group 3 {
      i29.ch3
      M.i32.ch30
      i29.ch31
      M.i23.ch25
      M.i23.ch14
      i29.ch28
      M.i25.ch1
      i29.ch18
      M.i32.ch21
      M.i32.ch17
      M.i32.ch20
      i29.ch17
      M.i25.ch11
      M.i25.ch9
      M.i32.ch33
      M.i23.ch1
      M.i26.ch0
      M.i26.ch5
      M.i26.ch10
      M.i32.ch5
      i29.ch26
      M.i23.ch13
      M.i32.ch28
      M.i26.ch4
      M.i23.ch11
      i29.ch5
      i29.ch1
      M.i32.ch3
      M.i23.ch9
      M.i23.ch12
      i29.ch12
      M.i32.ch6
      i29.ch2
      M.i23.ch16
      i24.ch0
      i29.ch21
      M.i23.ch30
      i29.ch23
      M.i32.ch19
      M.i32.ch27
    }
  } omit {
    M.i26.ch8
    M.i23.ch8
    M.i25.ch0
    M.i32.ch18
    i29.ch14
    i29.ch8
    i29.ch7
    M.i32.ch12
  }
}
}
module M {
module N {
topology Top35 {
  instance M.N.i30
  instance i24
  instance M.i33
  instance i29
  instance K.BBi28
  connections G0 {
    i24.po8[0] -> i24.pi11[1]
    M.N.i30.po3 -> i29.pi1[1]
    M.N.i30.po1 -> M.i33.pi2
    M.N.i30.po0[0] -> i24.pi6[1]
    M.N.i30.po1[1] -> M.i33.pi2
    M.i33.po1[0] -> M.i33.pi2[0]
    M.i33.po3[0] -> i29.pi1[1]
    i24.po8[1] -> i29.pi1
    i24.po9 -> i24.pi6
    K.BBi28.po3 -> i24.pi11
  }
}
}
}
