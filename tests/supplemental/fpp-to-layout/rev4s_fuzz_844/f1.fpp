module K {
struct S5 { f16: F64, f0: I16, f15: F64, f8: U64, f30: I16, f2: I64, f24: K.S2, f29: [3] I8, f18: I64, f17: U8, f4: I8, f14: I16, f13: I32, f27: M.BBS4, f20: I8, f26: I64, f28: F32, f9: U16, f32: F64, f23: I32, f31: [1] F64, f6: I64, f1: F64, f5: I8, f25: [3] F64, f7: I32, f11: M.N.S3, f3: F32, f10: U8, f12: I64, f21: F32, f22: I64, f19: M.BBS4 }
}
module M {
array AaA7 = [3] K.S5
}
module M {
dictionary constant c13 = "x"
}
module M {
type BBT14 = M.N.S3
}
module K {
array A15 = [7] M.BBS4
}
module M {
dictionary struct S18 { f8: U64, f6: I16, f4: M.N.S3, f1: [3] I32, f5: U64, f0: F32, f7: K.S5, f2: U8, f3: M.E16 }
}
module M {
port BBP23(a0: bool)
}
queued component AaC30 {
  param set port prmSetOut
  text event port textEventOut
  time get port timeGetOut
  product get port productGetOut
  product request port productRequestOut
  product send port productSendOut
  param get port prmGetOut
  event port eventOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  command reg port cmdRegOut
  command recv port cmdIn
  sync input port pi0: P21
  output port po1: P21
  output port po2: [3] M.BBP23
  output port po3: [3] M.P22
  output port po4: [6] P21
  import M.N.If29
  async command NOP
  telemetry ch0: F32 id 0x0
  telemetry ch1: I32 id 0x3
  telemetry ch2: U8 id 0x6
  telemetry ch3: M.A9
  telemetry ch4: I32 id 0xC update on change
  telemetry ch5: K.S2
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1(a0: string, a1: M.S12) severity activity high format "e {} {}"
  event ev2(a0: I8) severity warning low format "e {}"
  event ev3() severity warning low id 0x9 format "e"
  event ev4(a0: M.BBS4, a1: M.N.A6) severity activity high id 0xC format "e {} {}"
  event ev5() severity warning low id 0xF format "e"
  event ev6() severity warning low id 0x12 format "e"
  event ev7(a0: U64, a1: M.BBS4) severity activity high format "e {} {}"
  event ev8() severity activity high id 0x18 format "e"
  event ev9(a0: U16, a1: K.S2) severity activity high format "e {} {}"
  event ev10(a0: I64) severity diagnostic id 0x1E format "e {}"
  event ev11(a0: string, a1: string) severity warning low id 0x21 format "e {} {}"
  event ev12(a0: M.A9) severity warning low format "e {}"
  event ev13(a0: I64, a1: K.S5) severity warning low id 0x27 format "e {} {}"
  event ev14() severity diagnostic format "e"
  event ev15(a0: string) severity warning low format "e {}"
  event ev16(a0: M.BBS4) severity diagnostic format "e {}"
  event ev17(a0: M.N.S3) severity activity high id 0x33 format "e {}"
  event ev18() severity diagnostic format "e"
  event ev19(a0: F32, a1: K.S5) severity warning low format "e {} {}"
  event ev20(a0: string size 29) severity activity high id 0x3C format "e {}"
  event ev21() severity warning low format "e"
  event ev22(a0: M.S18) severity warning low id 0x42 format "e {}"
  event ev23() severity diagnostic id 0x45 format "e"
  event ev24(a0: I16) severity warning low format "e {}"
  event ev25() severity activity high id 0x4B format "e"
  event ev26(a0: M.E16, a1: F32) severity activity high format "e {} {}"
  event ev27() severity diagnostic format "e"
  event ev28() severity activity high format "e"
  event ev29(a0: string) severity activity high id 0x57 format "e {}"
  event ev30(a0: U32) severity activity high id 0x5A format "e {}"
  event ev31(a0: M.AaA7, a1: F32) severity activity high id 0x5D format "e {} {}"
  event ev32(a0: M.BBT14, a1: M.AaA7) severity activity high id 0x60 format "e {} {}"
  async command cmd0(a0: I8, a1: M.A9)
  guarded command cmd1(a0: M.N.A6)
  guarded command cmd2(a0: I64, a1: I8)
  sync command cmd3(a0: M.BBT14, a1: M.E16)
  sync command cmd4(a0: K.S2)
  guarded command cmd5(a0: U16)
  param prm0: F32 default 1
  param prm1: I32 default 1
  param prm2: F32 default 1 id 0x6
  param prm3: U16 default 1 id 0x9
  param prm4: F32 default 1 id 0xC
  product record rec0: M.BBT14 id 0x0
  product record rec1: M.N.S3 array id 0x3
  product record rec2: M.A9 array id 0x6
  product record rec3: bool id 0x9
  product record rec4: I8 id 0xC
  product record rec5: M.BBS4 id 0xF
  product record rec6: M.E16 id 0x12
  product record rec7: M.AaA7
  product record rec8: M.BBS4
  product record rec9: M.S18 array id 0x1B
  product record rec10: U64
  product record rec11: U8 array id 0x21
  product record rec12: bool array
  product record rec13: M.N.S3 id 0x27
  product record rec14: I64 array
  product record rec15: M.A9 id 0x2D
  product record rec16: K.S5
  product record rec17: M.AaA7 id 0x33
  product record rec18: K.S2
  product record rec19: M.A9
  product record rec20: string size 22
  product record rec21: U64
  product record rec22: M.S12 array
  product record rec23: M.N.S3 id 0x45
  product record rec24: K.S2
  product record rec25: U32 id 0x4B
  product record rec26: U16 id 0x4E
  product record rec27: M.S20 id 0x51
  product record rec28: K.A15 id 0x54
  product record rec29: F32
  product record rec30: bool id 0x5A
  product record rec31: K.S5 array id 0x5D
  product record rec32: M.BBT14 id 0x60
  product record rec33: string size 18 id 0x63
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  product container cont9 id 0x1B
  product container cont10
  product container cont11
  product container cont12
  product container cont13
  product container cont14 id 0x2A
  product container cont15
  product container cont16
  product container cont17
  product container cont18
  product container cont19
  product container cont20
  product container cont21
  product container cont22
  product container cont23
  product container cont24 id 0x48
  product container cont25
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29
  product container cont30 id 0x5A
  product container cont31 id 0x5D
  product container cont32 id 0x60
  internal port ip0()
  state machine instance smi0: M.SM28
  state machine instance smi1: M.SM25
  state machine instance smi2: M.SM26
  state machine instance smi3: M.SM25
  state machine instance smi4: M.SM28
  state machine instance smi5: M.N.SM24
}
module M {
queued component C32 {
  time get port timeGetOut
  sync product recv port productRecvIn
  param get port prmGetOut
  param set port prmSetOut
  event port eventOut
  text event port textEventOut
  command resp port cmdResponseOut
  product request port productRequestOut
  product get port productGetOut
  command reg port cmdRegOut
  telemetry port tlmOut
  product send port productSendOut
  command recv port cmdIn
  guarded input port pi0: M.BBP23
  sync input port pi1: [6] P21
  output port po2: [2] M.P22
  sync input port pi3: [2] M.P22
  output port po4: [2] M.P22
  async input port pi5: M.BBP23
  output port po6: [6] M.P22
  output port po7: [2] M.P22
  output port po8: [6] M.BBP23
  import M.N.If29
  telemetry ch0: K.S2
  telemetry ch1: M.S18 update on change
  telemetry ch2: F64 update on change
  telemetry ch3: M.S18
  event ev0(a0: F32, a1: M.BBT14) severity activity high id 0x0 format "e {} {}"
  event ev1() severity diagnostic id 0x3 format "e"
  event ev2(a0: string, a1: M.A9) severity activity high id 0x6 format "e {} {}"
  event ev3() severity diagnostic format "e"
  event ev4() severity warning low format "e"
  event ev5(a0: K.A15, a1: U32) severity warning low format "e {} {}"
  guarded command cmd0(a0: I16, a1: M.S12)
  param prm0: I8 default 1
  param prm1: U16 default 1
  param prm2: I8 default 1 id 0x6
  param prm3: F64 default 1 id 0x9
  param prm4: U8 default 1
  param prm5: I64 default 1 id 0xF
  param prm6: I32 default 1
  param prm7: I32 default 1 id 0x15
  param prm8: F64 default 1
  param prm9: I8 default 1
  param prm10: I32 default 1 id 0x1E
  param prm11: F64 default 1 id 0x21
  param prm12: F64 default 1
  param prm13: F32 default 1 id 0x27
  param prm14: I16 default 1
  param prm15: U32 default 1
  param prm16: I16 default 1
  param prm17: F64 default 1
  param prm18: F32 default 1 id 0x36
  param prm19: I32 default 1
  param prm20: U32 default 1
  param prm21: U64 default 1
  param prm22: U8 default 1 id 0x42
  param prm23: F64 default 1 id 0x45
  param prm24: I32 default 1
  param prm25: I64 default 1 id 0x4B
  param prm26: I64 default 1 id 0x4E
  param prm27: I8 default 1 id 0x51
  param prm28: I64 default 1 id 0x54
  param prm29: I64 default 1 id 0x57
  param prm30: I64 default 1
  param prm31: U16 default 1
  param prm32: I8 default 1
  product record rec0: F64 id 0x0
  product record rec1: U32
  product record rec2: M.N.S3 id 0x6
  product record rec3: I8 array id 0x9
  product record rec4: I64 id 0xC
  product record rec5: I64 array
  product record rec6: M.BBS4 array id 0x12
  product record rec7: K.A15 id 0x15
  product record rec8: M.N.S3
  product container cont0
  state machine instance smi0: M.SM28
  state machine instance smi1: M.SM28
  state machine instance smi2: M.SM25
  state machine instance smi3: AaSM27
  state machine instance smi4: M.SM25
  state machine instance smi5: M.SM26
}
}
instance i33: M.C32 base id 0x10000 queue size 10
module M {
instance i45: AaC30 base id 0xD0000 queue size 10
}
module M {
instance i47: AaC30 base id 0xF0000 queue size 10
}
module M {
instance i48: M.C31 base id 0x100000 queue size 10
}
module M {
instance i51: AaC30 base id 0x130000 queue size 10
}
module M {
instance i52: M.C32 base id 0x140000 queue size 10
}
module M {
instance i54: M.C31 base id 0x160000 queue size 10
}
module M {
module N {
instance i55: AaC30 base id 0x170000 queue size 10
}
}
module M {
instance BBi56: M.C31 base id 0x180000 queue size 10
}
module K {
instance i57: M.C32 base id 0x190000 queue size 10
}
module M {
instance i60: M.C31 base id 0x1C0000 queue size 10
}
module M {
instance i63: M.C31 base id 0x1F0000 queue size 10
}
module M {
instance i64: M.C32 base id 0x200000 queue size 10
}
module M {
deployment topology Top67 {
  instance K.i57
  instance M.i58
  instance M.i59
  instance M.BBi56
  instance K.i49
  instance M.i45
  instance M.i54
  instance M.i39
  instance M.N.i55
  instance M.i65
  instance M.N.i35
  instance i33
  instance M.i66
  instance M.i42
  instance M.i43
  instance i34
  instance M.i60
  instance M.i36
  instance M.N.i41
  instance M.i47
  instance i40
  instance K.i38
  instance M.N.i37
  instance M.i64
  instance M.i63
  instance M.i53
  instance M.i48
  instance M.N.i46
  instance M.i44
  instance M.i50
  instance M.i51
  instance M.i52
  instance M.i61
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i44.ch3
      M.i44.ch4
      M.i48.ch0
      M.N.i35.ch0
      M.i52.ch1
      M.i53.ch1
      M.i58.ch1
      i33.ch2
    }
    packet Pk1 group 2 {
      K.i49.ch2
      M.N.i37.ch0
      M.i44.ch1
      K.i38.ch1
      M.i59.ch1
      M.i36.ch3
      M.i39.ch0
      M.i64.ch1
    }
    packet Pk2 group 2 {
      M.N.i46.ch0
      M.i42.ch1
      M.i66.ch4
      M.i51.ch2
      M.i47.ch3
      M.i36.ch2
      M.i61.ch2
      M.N.i35.ch1
    }
    packet Pk3 id 6 group 3 {
      M.i53.ch4
      M.i61.ch1
      M.i51.ch5
      M.N.i37.ch1
      K.i57.ch0
      M.i39.ch1
      M.i47.ch2
    }
  } omit {
    M.N.i46.ch1
    M.i42.ch3
    M.i52.ch0
    M.i54.ch1
    M.i47.ch0
    K.i38.ch0
    K.i38.ch2
    M.N.i46.ch2
    M.i59.ch3
    M.i64.ch3
    M.i53.ch2
    M.i47.ch1
    i33.ch3
    M.i61.ch4
    M.i36.ch0
    M.i45.ch2
    M.i63.ch1
    M.i43.ch2
    M.N.i35.ch2
    i33.ch0
    M.N.i37.ch4
    M.i51.ch3
    M.i48.ch1
    M.i53.ch3
    M.i60.ch1
    M.N.i41.ch3
    M.N.i55.ch2
    M.i66.ch5
    M.N.i35.ch3
    M.i43.ch0
    i40.ch1
    M.BBi56.ch1
    M.i60.ch0
    M.i53.ch0
    M.i50.ch0
    M.i52.ch3
    M.i59.ch0
    M.i61.ch0
    M.N.i37.ch3
    M.i45.ch4
    M.N.i55.ch4
    M.i65.ch3
    K.i57.ch1
    M.i44.ch0
    M.i47.ch5
    M.N.i55.ch5
    M.N.i55.ch0
    M.i36.ch1
    M.N.i35.ch4
    M.i59.ch2
    M.N.i46.ch3
    M.i65.ch2
    M.i43.ch1
    M.i64.ch0
    i33.ch1
    M.i61.ch3
    M.i61.ch5
    M.i44.ch5
    M.i66.ch1
    M.N.i41.ch4
    M.i45.ch0
    K.i49.ch3
    M.N.i37.ch5
    M.i51.ch1
    K.i49.ch1
    i40.ch0
    M.N.i55.ch3
    M.i45.ch3
    M.i50.ch2
    i34.ch1
    M.i42.ch0
    M.i66.ch3
    i34.ch0
    M.N.i55.ch1
    M.i66.ch0
    K.i38.ch3
    M.N.i35.ch5
    M.i54.ch0
    M.i42.ch2
    M.N.i41.ch1
    M.i52.ch2
    M.i58.ch0
    K.i49.ch4
    M.i50.ch3
    M.N.i37.ch2
    M.i45.ch1
    M.i53.ch5
    M.i65.ch0
    M.i66.ch2
    M.i44.ch2
    K.i49.ch0
    K.i57.ch3
    M.i51.ch0
    M.N.i41.ch5
    M.BBi56.ch0
    M.N.i46.ch5
    M.i65.ch5
    M.i50.ch1
    M.N.i41.ch0
    M.N.i46.ch4
    M.i63.ch0
    M.i51.ch4
    K.i57.ch2
    M.i65.ch1
    M.i64.ch2
    M.i47.ch4
    M.i65.ch4
    M.i45.ch5
    K.i49.ch5
    M.N.i41.ch2
    M.i43.ch3
  }
}
}
