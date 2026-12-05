module M {
topology Top53 {
  instance i45
  instance M.N.i44
  instance M.i42
  instance M.i50
  instance M.Aai43
  instance i47
  instance M.BBi40
  instance M.N.i46
  instance M.N.i41
  instance M.i51
  instance i48
  instance M.N.i49
  connections G0 {
    M.N.i49.x2o32[0] -> M.N.i41.x3i6[4]
    M.BBi40.x3o26 -> M.BBi40.x4i0
    i45.po1 -> M.N.i49.x3i16[0]
    M.i51.po0 -> M.N.i49.x2i27
    M.N.i44.po8[0] -> M.i50.x2i18
    M.N.i46.po3[0] -> M.N.i41.x2i24
    M.N.i46.po6[0] -> M.BBi40.x4i1[0]
    i47.po2 -> M.N.i49.pi6
    M.i42.po2 -> M.i50.pi5
    M.BBi40.x2o30[0] -> M.i50.pi6
    M.N.i44.po3[0] -> M.BBi40.x3i3
    M.N.i41.x2o16[0] -> M.i50.x3i12[2]
    M.N.i44.po6[0] -> M.BBi40.x4i1
    M.N.i44.po2[0] -> i45.pi8[0]
    i45.po5 -> M.BBi40.x2i29
    M.N.i49.po8 -> M.i50.x2i29
    M.BBi40.x3o22 -> M.N.i49.x3i32
    M.N.i46.po8 -> i45.pi0[0]
    M.i51.po4[0] -> M.N.i49.x2i18
    M.N.i46.po8 -> M.BBi40.x2i18[1]
    M.i51.po3 -> M.i50.x3i0[0]
    i47.po2 -> M.BBi40.x3i0
    M.BBi40.x2o19 -> M.i50.x2i21
    M.i50.x3o28 -> M.BBi40.x3i33[1]
    i47.po3[0] -> i45.pi4[0]
    M.i50.x3o10[0] -> M.i42.pi4
    M.i42.po1 -> M.BBi40.x3i3
  }
}
}
instance i47: M.C39 base id 0x80000 queue size 10
module M {
module N {
constant c7 = 8
}
}
module K {
port P25(a0: string)
}
module M {
module N {
array A12 = [M.N.c7] S10
}
}
module M {
dictionary constant c5 = 1
}
module M {
enum AaE8: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module M {
module N {
instance i46: K.C34 base id 0x70000 queue size 10 stack size 1024 priority 5
}
}
module M {
module N {
constant c19 = M.AaE8.K20
}
}
queued component BBC38 {
  param set port prmSetOut
  telemetry port tlmOut
  text event port textEventOut
  time get port timeGetOut
  command reg port cmdRegOut
  product request port productRequestOut
  command recv port cmdIn
  product send port productSendOut
  product get port productGetOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  event port eventOut
  param get port prmGetOut
  state machine instance smi7: M.SM27
  async command cmd20(a0: K.S18, a1: M.AaE8)
  import M.If33
  product container cont15
  product container cont7
  product container cont11
  sync command cmd21(a0: M.N.S4)
  sync command cmd15(a0: K.A11, a1: F64)
  product container cont23
  async command cmd4(a0: U16)
  product record rec11: U64
  product container cont9
  async command cmd13(a0: bool)
  async command cmd18()
  guarded command cmd2()
  internal port ip0(a0: M.N.T14)
  param prm0: I32 default 1
  product container cont13
  product container cont10
  internal port ip8()
  product record rec33: K.S18
  async command cmd22(a0: M.AaE8, a1: S10)
  param prm2: F32 default 1
  telemetry ch0: K.A17 update on change
  async command cmd11(a0: I8)
  product record rec24: M.AaE8
  sync command cmd28(a0: U16, a1: M.AaE8)
  internal port ip6(a0: string, a1: K.A11)
  param prm1: I64 default 1
  async command cmd9(a0: M.S9, a1: U64)
  event ev7(a0: K.T6) severity warning low format "e {}"
  event ev6(a0: M.N.S4, a1: M.T13) severity diagnostic format "e {} {}"
  output port po7: [3] M.N.P22
  sync input port pi8: [3] P24
  product container cont5
  sync command cmd14()
  async command cmd0()
  event ev26(a0: F64) severity activity high format "e {}"
  import M.If31
  product container cont30
  sync command cmd5()
  event ev33(a0: M.N.E3) severity activity high format "e {}"
  state machine instance smi3: M.SM27
  product container cont25
  output port po0: [6] M.N.P22
  product record rec31: A15
  sync command cmd31()
  product record rec27: M.AaE8 array
  product container cont21
  telemetry ch4: M.N.S4
  product container cont0
  product record rec23: U8
  internal port ip4()
  product container cont12
  guarded command cmd23(a0: S10)
  product record rec3: M.S9
  product container cont33
  product container cont28
  sync command cmd25()
  product container cont2
  product record rec10: M.T13 array
  product record rec28: I64
  product container cont20
  event ev8() severity activity high format "e"
  internal port ip3()
  guarded command cmd24(a0: U8)
  state machine instance smi1: M.SM27
  event ev1(a0: K.S18, a1: M.E2) severity diagnostic format "e {} {}"
  state machine instance smi8: M.N.SM28
  event ev29(a0: M.N.A12, a1: I64) severity warning low format "e {} {}"
  product record rec18: M.AaE8 array
  product record rec30: A15
  async command cmd32()
  sync command cmd30(a0: I64, a1: U8)
  product container cont17
  sync command cmd6()
  internal port ip1()
  sync command cmd1(a0: I64)
  product container cont14
  internal port ip2(a0: F32)
  product record rec12: U64
  event ev27(a0: M.AaE8, a1: M.S16) severity diagnostic format "e {} {}"
  product container cont18
  async input port pi1: [6] M.AaP26
  event ev5(a0: I16) severity diagnostic format "e {}"
  product container cont4
  event ev11(a0: M.N.S4, a1: M.T13) severity diagnostic format "e {} {}"
  event ev16(a0: K.A11, a1: U32) severity activity high format "e {} {}"
  event ev0(a0: A15) severity diagnostic format "e {}"
  guarded command cmd26(a0: M.AaE8, a1: M.N.E3)
  telemetry ch1: S10
  product record rec8: I32
  product record rec16: I64
  event ev23(a0: M.N.A12, a1: U16) severity warning low format "e {} {}"
  event ev25(a0: I32, a1: K.T6) severity warning low format "e {} {}"
  guarded command cmd17()
  event ev13(a0: I8, a1: M.AaE8) severity diagnostic format "e {} {}"
  product container cont22
  param prm3: U8 default 1
  product record rec19: M.E2
  event ev24(a0: F64) severity activity high format "e {}"
  event ev30() severity activity high format "e"
  event ev3(a0: M.T13, a1: M.N.T14) severity activity high format "e {} {}"
  product container cont3
  output port po6: [3] K.P25
  event ev14() severity activity high format "e"
  product container cont16
  guarded command cmd7()
  product record rec25: M.S9
  product record rec1: bool
  telemetry ch2: U64
  product record rec6: U32
  event ev2() severity diagnostic format "e"
  telemetry ch5: A15 update on change
  product record rec15: U32 array
  event ev21() severity activity high format "e"
  event ev4(a0: M.E2) severity activity high format "e {}"
  internal port ip7(a0: M.S9, a1: F32)
  event ev9() severity warning low format "e"
  sync input port pi5: [6] P24
  event ev12(a0: M.S16) severity warning low format "e {}"
  sync command cmd10()
  state machine instance smi6: M.SM27
  product record rec22: M.N.S4
  param prm4: I16 default 1
  product record rec20: I8
  event ev15(a0: bool, a1: M.E2) severity diagnostic format "e {} {}"
  product record rec5: K.S18
  product record rec32: K.T6
  event ev17() severity diagnostic format "e"
  product record rec4: F32 array
  event ev31() severity diagnostic format "e"
  product container cont8
  event ev20(a0: K.A11) severity activity high format "e {}"
  state machine instance smi2: M.N.SM28
  product record rec9: U32
  product record rec2: M.E2
  product container cont6
  product container cont29
  guarded command cmd27(a0: string)
  event ev22() severity warning low format "e"
  telemetry ch3: I32 update on change
  guarded command cmd19()
  sync command cmd3(a0: I8)
  product container cont19
  state machine instance smi5: M.N.SM28
  sync command cmd16(a0: string, a1: M.T13)
  product record rec29: K.A17
  output port po2: [6] M.N.P22
  product record rec7: M.N.A12 array
  product record rec26: K.S18 array
  product record rec17: string
  state machine instance smi4: M.N.SM28
  async command cmd12(a0: U32)
  telemetry ch6: F32 update on change
  product record rec0: I64
  event ev32() severity diagnostic format "e"
  product container cont1
  product container cont31
  product record rec21: I64
  event ev18(a0: I8) severity warning low format "e {}"
  product container cont24
  event ev28() severity activity high format "e"
  product record rec13: K.A11
  product container cont32
  async command cmd33()
  event ev19(a0: M.AaE8) severity activity high format "e {}"
  product container cont26
  internal port ip5(a0: F64, a1: K.S18)
  product record rec14: I32
  state machine instance smi0: M.N.SM28
  async command cmd29(a0: M.N.T14, a1: M.N.T14)
  product container cont27
  output port po3: [6] M.AaP26
  output port po4: [3] K.P25
  async command cmd8(a0: F32)
  event ev10(a0: I32, a1: A15) severity diagnostic format "e {} {}"
}
module K {
active component C37 {
  command recv port cmdIn
  product send port productSendOut
  sync product recv port productRecvIn
  param get port prmGetOut
  text event port textEventOut
  time get port timeGetOut
  command resp port cmdResponseOut
  product get port productGetOut
  command reg port cmdRegOut
  param set port prmSetOut
  telemetry port tlmOut
  event port eventOut
  product request port productRequestOut
  output port po0: M.P21
  guarded input port pi1: [1] P23
  sync input port pi2: [3] M.AaP26
  guarded input port pi3: M.AaP26
  output port po4: [1] P23
  sync input port pi5: [6] M.P21
  sync input port pi6: [3] M.P21
  output port po7: [2] P24
  output port po8: [3] M.P21
  import M.If32
  import M.If31
  async command NOP
  telemetry ch0: I64 id 0x0
  telemetry ch1: I16
  telemetry ch2: M.S16 id 0x6 update on change
  telemetry ch3: bool update on change
  telemetry ch4: I64 id 0xC
  telemetry ch5: I16
  telemetry ch6: U16
  telemetry ch7: F32 id 0x15
  telemetry ch8: U32 id 0x18 update on change
  event ev0() severity diagnostic format "e"
  event ev1(a0: M.S16) severity warning low id 0x3 format "e {}"
  event ev2() severity diagnostic format "e"
  event ev3(a0: K.A11, a1: M.N.E3) severity warning low id 0x9 format "e {} {}"
  event ev4() severity diagnostic format "e"
  async command cmd0(a0: M.N.E3)
  sync command cmd1()
  async command cmd2(a0: A15, a1: K.T6)
  guarded command cmd3(a0: M.E2)
  param prm0: U16 default 1 id 0x0
  param prm1: I32 default 1 id 0x3
  param prm2: F64 default 1 id 0x6
  param prm3: U64 default 1 id 0x9
  param prm4: U16 default 1
  param prm5: U8 default 1
  param prm6: U16 default 1
  param prm7: I8 default 1
  param prm8: U32 default 1 id 0x18
  param prm9: U16 default 1 id 0x1B
  param prm10: I32 default 1 id 0x1E
  param prm11: F32 default 1 id 0x21
  param prm12: I8 default 1
  param prm13: U32 default 1 id 0x27
  param prm14: F32 default 1 id 0x2A
  param prm15: U32 default 1
  param prm16: I32 default 1
  param prm17: U64 default 1 id 0x33
  param prm18: I64 default 1
  param prm19: I16 default 1 id 0x39
  param prm20: U64 default 1 id 0x3C
  param prm21: I8 default 1
  param prm22: F64 default 1 id 0x42
  param prm23: I8 default 1 id 0x45
  param prm24: I64 default 1 id 0x48
  param prm25: U32 default 1 id 0x4B
  param prm26: I64 default 1 id 0x4E
  param prm27: F32 default 1 id 0x51
  param prm28: F64 default 1
  param prm29: F64 default 1
  param prm30: I32 default 1
  param prm31: U16 default 1
  param prm32: I8 default 1
  param prm33: U16 default 1
  product record rec0: K.T6
  product record rec1: M.T13 id 0x3
  product record rec2: K.T6 array
  product record rec3: K.S18 id 0x9
  product record rec4: I16 id 0xC
  product record rec5: M.S9 array id 0xF
  product record rec6: I8 array id 0x12
  product record rec7: I64 array
  product record rec8: U16 id 0x18
  product record rec9: F64
  product record rec10: I32 id 0x1E
  product record rec11: M.E2 array id 0x21
  product record rec12: M.E2 array
  product record rec13: M.E2 id 0x27
  product record rec14: string id 0x2A
  product record rec15: I64 array
  product record rec16: string size 30 array id 0x30
  product record rec17: M.S9 array id 0x33
  product record rec18: I64
  product record rec19: U16
  product record rec20: U8
  product record rec21: M.T13
  product record rec22: M.T13 id 0x42
  product record rec23: string size 10 id 0x45
  product record rec24: U64
  product record rec25: M.N.A12 array id 0x4B
  product record rec26: K.T6
  product record rec27: K.A11
  product record rec28: U16
  product record rec29: M.S9 array id 0x57
  product record rec30: S10
  product record rec31: M.N.E3 array id 0x5D
  product record rec32: M.N.A12
  product container cont0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10 id 0x1E
  product container cont11 id 0x21
  internal port ip0(a0: M.AaE8)
  internal port ip1(a0: U8)
  internal port ip2(a0: U8)
  internal port ip3(a0: I8, a1: bool)
  internal port ip4(a0: U64, a1: K.T6)
  state machine instance smi0: M.N.SM28
  state machine instance smi1: M.SM27
}
}
module M {
interface If29 {
  guarded input port x0i0: [1] M.N.P22
  output port x0o1: M.N.P22
  output port x0o2: [3] P24
  sync input port x0i3: M.N.P22
  guarded input port x0i4: [2] K.P25
  output port x0o5: [6] M.AaP26
  output port x0o6: M.AaP26
  output port x0o7: M.P21
  output port x0o8: [6] K.P25
  guarded input port x0i9: [2] M.AaP26
  output port x0o10: [6] P23
  guarded input port x0i11: [1] P23
  sync input port x0i12: P24
  output port x0o13: M.N.P22
  guarded input port x0i14: [3] K.P25
  sync input port x0i15: [2] P24
  guarded input port x0i16: [3] M.P21
  output port x0o17: [6] P24
  output port x0o18: [3] M.P21
  sync input port x0i19: M.AaP26
  output port x0o20: [6] M.P21
  guarded input port x0i21: [1] P23
  output port x0o22: P24
  output port x0o23: P24
  output port x0o24: [6] M.AaP26
  sync input port x0i25: [3] M.N.P22
  sync input port x0i26: [3] M.N.P22
  sync input port x0i27: K.P25
  guarded input port x0i28: [3] P24
  output port x0o29: [3] K.P25
  output port x0o30: [2] M.N.P22
  output port x0o31: M.AaP26
  sync input port x0i32: M.P21
  output port x0o33: [2] M.P21
}
}
struct S10 { f5: I16, f6: [1] M.N.E3, f4: U16, f0: [1] U16, f3: M.E2, f2: I64, f1: M.S9 }
