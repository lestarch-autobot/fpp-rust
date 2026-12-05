module M {
module N {
dictionary struct S2 { f2: I16, f0: I32, f4: U64, f3: U64, f1: string size 27, f6: I16, f5: F32 }
}
}
module M {
module N {
constant c3 = [0, 1, 2, 3]
}
}
module M {
module N {
dictionary struct AaS4 { f6: M.S1, f7: I16, f8: U8, f5: M.N.S2, f1: [3] U16, f11: U32, f9: [3] I8, f4: F32, f0: M.S1, f10: M.S1, f2: [1] U16, f3: [1] I32 }
}
}
dictionary struct S6 { f7: U8, f5: [2] U32, f3: [1] I64, f4: F64, f8: [1] U64, f2: M.N.S2, f6: U16, f1: [3] I64, f0: U32 }
module M {
dictionary type T7 = M.N.AaS4
}
module K {
dictionary struct S12 { f2: [1] F32, f3: string size 9, f1: [2] I32, f0: [2] I16 }
}
module M {
module N {
interface If17 {
  output port x1o0: [6] AaP15
  sync input port x1i1: [6] AaP15
  guarded input port x1i2: AaP15
  guarded input port x1i3: [2] AaP15
  output port x1o4: AaP15
  output port x1o5: [3] AaP15
  output port x1o6: [3] AaP15
}
}
}
queued component BBC18 {
  command recv port cmdIn
  command resp port cmdResponseOut
  event port eventOut
  sync product recv port productRecvIn
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  text event port textEventOut
  param set port prmSetOut
  product send port productSendOut
  command reg port cmdRegOut
  product request port productRequestOut
  product get port productGetOut
  output port po0: [2] AaP15
  output port po1: AaP15
  output port po2: [6] AaP15
  sync input port pi3: [2] AaP15
  guarded input port pi4: AaP15
  guarded input port pi5: AaP15
  async command NOP
  telemetry ch0: I8 id 0x0 update on change
  telemetry ch1: U16 id 0x3
  telemetry ch2: M.T13
  telemetry ch3: U8 update on change
  event ev0() severity warning low format "e"
  event ev1(a0: M.N.S9) severity activity high id 0x3 format "e {}"
  event ev2(a0: A10) severity warning low id 0x6 format "e {}"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4(a0: S6, a1: M.S1) severity warning low id 0xC format "e {} {}"
  event ev5() severity diagnostic id 0xF format "e"
  event ev6(a0: string, a1: I16) severity diagnostic format "e {} {}"
  event ev7() severity activity high format "e"
  event ev8() severity diagnostic format "e"
  event ev9(a0: M.T7, a1: M.T7) severity diagnostic format "e {} {}"
  event ev10(a0: U64, a1: M.T13) severity activity high format "e {} {}"
  event ev11(a0: S6, a1: F32) severity activity high id 0x21 format "e {} {}"
  param prm0: F64 default 1
  param prm1: I8 default 1
  param prm2: I64 default 1
  param prm3: I8 default 1
  param prm4: F32 default 1 id 0xC
  param prm5: F32 default 1
  param prm6: U8 default 1
  param prm7: I64 default 1
  param prm8: I8 default 1 id 0x18
  param prm9: I32 default 1 id 0x1B
  param prm10: I16 default 1
  param prm11: U32 default 1
  product record rec0: M.E14
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7
  product container cont8 id 0x18
  product container cont9
  product container cont10 id 0x1E
  product container cont11 id 0x21
}
module M {
passive component C20 {
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  param set port prmSetOut
  command recv port cmdIn
  product get port productGetOut
  product send port productSendOut
  time get port timeGetOut
  product request port productRequestOut
  param get port prmGetOut
  telemetry port tlmOut
  text event port textEventOut
  event port eventOut
  command reg port cmdRegOut
  sync input port pi0: [3] AaP15
  import M.N.If17
  import M.If16
  telemetry ch0: F64 update on change
  telemetry ch1: I8 id 0x3
  telemetry ch2: M.N.S9 update on change
  telemetry ch3: F32 id 0x9 update on change
  telemetry ch4: M.N.AaT11
  telemetry ch5: string size 23 id 0xF
  telemetry ch6: F32
  telemetry ch7: U32 id 0x15 update on change
  telemetry ch8: I16 id 0x18 update on change
  event ev0(a0: I8, a1: I32) severity warning low format "e {} {}"
  event ev1(a0: bool) severity diagnostic format "e {}"
  event ev2(a0: M.N.S9, a1: S6) severity activity high id 0x6 format "e {} {}"
  sync command cmd0(a0: M.T13)
  guarded command cmd1()
  sync command cmd2(a0: I64, a1: M.S1)
  sync command cmd3(a0: I64, a1: bool)
  guarded command cmd4(a0: M.N.S9, a1: M.T7)
  sync command cmd5(a0: U8)
  guarded command cmd6()
  sync command cmd7(a0: F64, a1: I64)
  sync command cmd8(a0: I8, a1: F64)
  guarded command cmd9(a0: M.N.AaS4, a1: I8)
  guarded command cmd10(a0: U16, a1: M.N.AaS4)
  guarded command cmd11(a0: M.N.S2)
  param prm0: U16 default 1 id 0x0
  param prm1: I32 default 1 id 0x3
  param prm2: F64 default 1 id 0x6
  param prm3: I32 default 1
  param prm4: U32 default 1 id 0xC
  param prm5: U32 default 1 id 0xF
  param prm6: U32 default 1
  param prm7: U8 default 1 id 0x15
  param prm8: U32 default 1
  param prm9: I64 default 1 id 0x1B
  param prm10: U64 default 1 id 0x1E
  param prm11: U8 default 1 id 0x21
  param prm12: I8 default 1 id 0x24
  param prm13: I8 default 1 id 0x27
  param prm14: F64 default 1 id 0x2A
  param prm15: I8 default 1
  param prm16: U8 default 1 id 0x30
  product record rec0: bool array
  product record rec1: F32 id 0x3
  product record rec2: U16
  product record rec3: I64 array
  product record rec4: M.N.S9
  product record rec5: I32 id 0xF
  product record rec6: bool array
  product record rec7: bool id 0x15
  product record rec8: M.E8
  product record rec9: I16 array
  product record rec10: U64 array id 0x1E
  product record rec11: I8
  product record rec12: A10
  product record rec13: U32
  product record rec14: M.N.AaS4 array id 0x2A
  product record rec15: M.N.S2 id 0x2D
  product record rec16: I64
  product record rec17: K.S12 array id 0x33
  product record rec18: M.S1
  product record rec19: F64 id 0x39
  product record rec20: bool array
  product record rec21: M.S1 id 0x3F
  product record rec22: M.N.AaT11 array id 0x42
  product record rec23: M.T13
  product record rec24: M.T13 array
  product record rec25: U8 array id 0x4B
  product record rec26: U16
  product record rec27: M.E14 array
  product record rec28: F64 array
  product record rec29: M.E8 id 0x57
  product record rec30: M.N.AaS4 array
  product record rec31: M.N.AaS4
  product record rec32: I32 id 0x60
  product record rec33: I64
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10 id 0x1E
  product container cont11
  product container cont12
  product container cont13 id 0x27
  product container cont14
  product container cont15
  product container cont16
}
}
module M {
passive component C21 {
  product send port productSendOut
  command recv port cmdIn
  product get port productGetOut
  sync product recv port productRecvIn
  text event port textEventOut
  param set port prmSetOut
  command resp port cmdResponseOut
  event port eventOut
  param get port prmGetOut
  telemetry port tlmOut
  product request port productRequestOut
  command reg port cmdRegOut
  time get port timeGetOut
  output port po0: [3] AaP15
  output port po1: AaP15
  output port po2: AaP15
  sync input port pi3: [6] AaP15
  output port po4: [6] AaP15
  output port po5: AaP15
  output port po6: [3] AaP15
  sync input port pi7: [1] AaP15
  output port po8: [2] AaP15
  telemetry ch0: M.E8 id 0x0 update on change
  telemetry ch1: F32
  telemetry ch2: I32
  telemetry ch3: I32 id 0x9
  telemetry ch4: A10 id 0xC update on change
  telemetry ch5: M.S1
  telemetry ch6: I8 id 0x12 update on change
  telemetry ch7: I8 update on change
  telemetry ch8: M.N.S9 update on change
  telemetry ch9: K.S12
  telemetry ch10: S6
  telemetry ch11: U64 id 0x21
  event ev0(a0: M.N.AaT11, a1: A10) severity activity high format "e {} {}"
  event ev1(a0: U8) severity activity high format "e {}"
  event ev2(a0: I16) severity diagnostic id 0x6 format "e {}"
  event ev3(a0: M.N.S9) severity warning low id 0x9 format "e {}"
  event ev4(a0: S6, a1: U8) severity activity high format "e {} {}"
  event ev5(a0: I16) severity warning low id 0xF format "e {}"
  event ev6(a0: A10) severity activity high id 0x12 format "e {}"
  event ev7(a0: I32) severity diagnostic id 0x15 format "e {}"
  event ev8() severity diagnostic id 0x18 format "e"
  event ev9(a0: F32) severity activity high format "e {}"
  event ev10() severity diagnostic id 0x1E format "e"
  event ev11(a0: U8, a1: I32) severity diagnostic id 0x21 format "e {} {}"
  event ev12(a0: F64, a1: K.S12) severity warning low format "e {} {}"
  event ev13(a0: K.S12) severity warning low id 0x27 format "e {}"
  event ev14(a0: A10) severity activity high format "e {}"
  event ev15(a0: U8, a1: M.N.AaS4) severity diagnostic format "e {} {}"
  event ev16(a0: U16, a1: I8) severity activity high format "e {} {}"
  event ev17() severity warning low format "e"
  event ev18(a0: K.S12, a1: F64) severity activity high id 0x36 format "e {} {}"
  event ev19() severity diagnostic id 0x39 format "e"
  event ev20(a0: M.N.AaT11) severity activity high id 0x3C format "e {}"
  event ev21(a0: M.T7) severity diagnostic id 0x3F format "e {}"
  event ev22(a0: A10) severity warning low id 0x42 format "e {}"
  event ev23(a0: M.N.S9, a1: I8) severity activity high id 0x45 format "e {} {}"
  event ev24(a0: I16) severity diagnostic format "e {}"
  event ev25(a0: F32) severity warning low format "e {}"
  event ev26(a0: U8) severity warning low id 0x4E format "e {}"
  event ev27(a0: I32, a1: I32) severity warning low format "e {} {}"
  event ev28(a0: M.N.S2, a1: M.N.S9) severity activity high format "e {} {}"
  event ev29() severity activity high id 0x57 format "e"
  event ev30(a0: I16, a1: M.N.S2) severity activity high id 0x5A format "e {} {}"
  event ev31(a0: M.E8) severity diagnostic id 0x5D format "e {}"
  event ev32(a0: M.N.AaT11) severity diagnostic format "e {}"
  event ev33(a0: M.N.S2) severity diagnostic format "e {}"
  sync command cmd0()
  sync command cmd1(a0: M.E8, a1: A10)
  sync command cmd2(a0: M.S1, a1: M.N.S2)
  guarded command cmd3()
  param prm0: I32 default 1 id 0x0
  param prm1: I64 default 1 id 0x3
  param prm2: I8 default 1 id 0x6
  param prm3: I16 default 1
  param prm4: I64 default 1 id 0xC
  param prm5: I32 default 1
  product record rec0: I32 array id 0x0
  product record rec1: I16
  product record rec2: M.E14
  product record rec3: M.N.S9 array id 0x9
  product record rec4: M.T13
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
}
}
active component C22 {
  command recv port cmdIn
  param get port prmGetOut
  event port eventOut
  param set port prmSetOut
  product request port productRequestOut
  sync product recv port productRecvIn
  text event port textEventOut
  product get port productGetOut
  telemetry port tlmOut
  product send port productSendOut
  time get port timeGetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  output port po0: AaP15
  output port po1: [1] AaP15
  guarded input port pi2: [6] AaP15
  output port po3: [3] AaP15
  guarded input port pi4: [6] AaP15
  async input port pi5: [6] AaP15
  output port po6: AaP15
  output port po7: AaP15
  output port po8: [1] AaP15
  output port po9: AaP15
  sync input port pi10: [3] AaP15
  sync input port pi11: [3] AaP15
  telemetry ch0: U16 id 0x0
  telemetry ch1: U8 id 0x3
  event ev0(a0: F32) severity diagnostic id 0x0 format "e {}"
  event ev1(a0: M.E8, a1: U64) severity diagnostic id 0x3 format "e {} {}"
  event ev2(a0: S6) severity activity high format "e {}"
  event ev3(a0: I32) severity diagnostic format "e {}"
  event ev4(a0: U8) severity diagnostic format "e {}"
  sync command cmd0()
  sync command cmd1(a0: string)
  async command cmd2(a0: M.N.S9)
  sync command cmd3(a0: M.N.AaS4)
  sync command cmd4(a0: string size 7, a1: M.S1)
  async command cmd5()
  guarded command cmd6(a0: M.E14)
  async command cmd7(a0: A10)
  async command cmd8(a0: string size 3)
  guarded command cmd9(a0: M.N.AaT11, a1: bool)
  sync command cmd10()
  async command cmd11(a0: M.N.S2, a1: S6)
  param prm0: I16 default 1
  param prm1: U8 default 1 id 0x3
  param prm2: U64 default 1 id 0x6
  param prm3: U64 default 1
  param prm4: F64 default 1
  param prm5: F32 default 1
  param prm6: F64 default 1
  param prm7: U32 default 1 id 0x15
  param prm8: F32 default 1
  param prm9: U16 default 1 id 0x1B
  param prm10: F32 default 1 id 0x1E
  param prm11: F32 default 1 id 0x21
  param prm12: U32 default 1 id 0x24
  param prm13: I32 default 1
  param prm14: U64 default 1
  param prm15: F32 default 1
  param prm16: I64 default 1 id 0x30
  param prm17: U8 default 1
  param prm18: U8 default 1
  param prm19: U32 default 1
  param prm20: I64 default 1
  param prm21: U64 default 1 id 0x3F
  param prm22: I16 default 1 id 0x42
  param prm23: U8 default 1 id 0x45
  param prm24: U64 default 1
  param prm25: I64 default 1
  param prm26: U16 default 1 id 0x4E
  param prm27: F32 default 1
  param prm28: F32 default 1 id 0x54
  param prm29: U64 default 1
  param prm30: I32 default 1
  param prm31: I8 default 1 id 0x5D
  param prm32: U8 default 1 id 0x60
  product record rec0: F64
  product record rec1: M.N.S9 array id 0x3
  product record rec2: I16
  product record rec3: bool
  product record rec4: U8 id 0xC
  product record rec5: U16 id 0xF
  product record rec6: bool array id 0x12
  product record rec7: I16
  product record rec8: I8
  product record rec9: M.N.S9 array id 0x1B
  product record rec10: M.N.AaS4 id 0x1E
  product record rec11: I8 id 0x21
  product record rec12: M.N.AaS4
  product record rec13: S6 array
  product record rec14: M.T7 array id 0x2A
  product record rec15: M.T13 array id 0x2D
  product record rec16: M.N.AaS4 id 0x30
  product record rec17: M.S1
  product record rec18: S6
  product record rec19: M.N.S9 id 0x39
  product record rec20: K.S12 array id 0x3C
  product record rec21: A10 id 0x3F
  product record rec22: M.N.S9
  product record rec23: F64 id 0x45
  product record rec24: bool
  product record rec25: string id 0x4B
  product record rec26: M.N.S2 id 0x4E
  product record rec27: M.N.S9
  product record rec28: M.N.AaT11
  product record rec29: M.T7 id 0x57
  product record rec30: bool array
  product record rec31: M.E8 array
  product record rec32: M.E8 id 0x60
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12
  product container cont13
  product container cont14
  product container cont15
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18 id 0x36
  product container cont19
  product container cont20 id 0x3C
  product container cont21
  product container cont22 id 0x42
  product container cont23 id 0x45
  product container cont24
  product container cont25 id 0x4B
  product container cont26
  product container cont27 id 0x51
  product container cont28
  product container cont29 id 0x57
  product container cont30 id 0x5A
  product container cont31 id 0x5D
  product container cont32
  internal port ip0(a0: I16, a1: M.E14)
}
module M {
instance i24: M.C20 base id 0x20000
}
module K {
instance i25: BBC18 base id 0x30000 queue size 10
}
module K {
instance i26: C22 base id 0x40000 queue size 10 stack size 1024 priority 5
}
module M {
instance BBi27: C22 base id 0x50000 queue size 10 stack size 1024 priority 5
}
instance i28: M.C21 base id 0x60000
module M {
instance i29: C22 base id 0x70000 queue size 10 stack size 1024 priority 5
}
module M {
instance Aai30: C22 base id 0x80000 queue size 10 stack size 1024 priority 5
}
module M {
instance Aai31: M.C19 base id 0x90000 queue size 10
}
module M {
deployment topology BBTop32 {
  instance K.i26
  instance i28
  instance M.BBi27
  instance K.i25
  instance M.i29
  instance M.i24
  instance M.Aai31
  instance M.Aai30
  instance K.i23
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog { M.Aai30, M.BBi27, M.Aai31, K.i26, K.i25, K.i23 }
  connections G0 {
    i28.po6 -> M.i24.x0i2
    K.i26.po7 -> M.Aai31.x0i11
    K.i25.po1[0] -> M.Aai31.x0i2
    M.BBi27.po8 -> M.i24.x0i20[0]
    K.i25.po2 -> M.Aai31.x0i5
    K.i25.po2[1] -> M.Aai30.pi4[5]
    M.BBi27.po1 -> M.Aai30.pi5
  }
  connections G1 {
    M.i29.po1 -> M.i24.x1i1[1]
    M.Aai31.po9 -> M.BBi27.pi5[1]
    M.Aai31.po8 -> M.i24.x0i8
    i28.po6 -> M.i24.x1i2
    M.i24.x0o4 -> M.Aai30.pi4
    M.BBi27.po7 -> M.i24.x0i7[0]
    K.i23.po0 -> i28.pi3
    K.i25.po0 -> M.i24.x0i20[0]
    M.i29.po0[0] -> M.Aai31.x0i17
    M.Aai30.po6 -> M.Aai31.pi4
    M.Aai30.po8 -> M.i24.x0i17
    K.i26.po8[0] -> K.i23.pi4[0]
  }
}
}
topology Top33 {
  instance K.i23
  instance M.Aai31
  instance K.i26
  instance M.BBi27
  instance M.i29
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog { M.Aai31, M.BBi27, K.i26, K.i23, M.i29 }
  time connections instance Fx.timeSrc
  connections G0 {
    K.i23.po1 -> K.i23.pi4[0]
    M.Aai31.x0o24[0] -> M.Aai31.x0i25
    K.i26.po9 -> M.Aai31.x0i23[0]
    M.BBi27.po9[0] -> M.Aai31.x0i20
  }
  connections G1 {

  }
  connections G2 {
    M.BBi27.po6[0] -> M.Aai31.x0i7[0]
    K.i26.po3[0] -> K.i23.pi3[1]
  }
  connections G3 {
    K.i23.po0[0] -> M.BBi27.pi4
    K.i26.po6 -> M.Aai31.x0i27
    M.Aai31.x0o1 -> M.Aai31.x0i30[0]
    M.i29.po1[0] -> M.i29.pi11
    M.Aai31.x0o0 -> K.i23.pi4
    K.i26.po1 -> M.i29.pi4[2]
    M.Aai31.po6 -> M.Aai31.x0i29[0]
    K.i26.po0[0] -> K.i26.pi2
    M.i29.po7[0] -> M.Aai31.x0i7
    K.i23.po2[0] -> M.Aai31.x0i23
    M.BBi27.po3 -> M.i29.pi4
    M.BBi27.po3[1] -> M.Aai31.x0i17
    K.i26.po8 -> K.i26.pi10[2]
    M.Aai31.x0o33[0] -> M.Aai31.x0i11
    K.i26.po3[1] -> M.Aai31.x0i19[0]
    M.BBi27.po8 -> K.i26.pi4[0]
    M.i29.po8 -> M.Aai31.x0i10
    K.i23.po0 -> M.BBi27.pi4
    K.i23.po2 -> M.Aai31.x0i25
    M.BBi27.po7 -> M.Aai31.pi4
    M.Aai31.x0o15 -> M.Aai31.x0i14
    M.i29.po3 -> M.Aai31.x0i5
    M.i29.po3 -> K.i26.pi4
  }
  connections G4 {
    K.i26.po3 -> M.Aai31.x0i14[0]
    M.i29.po6[0] -> M.Aai31.x0i32
  }
}
module M {
topology BBTop34 {
  instance M.i24
  instance K.i23
  instance M.BBi27
  instance M.i29
  instance i28
  instance M.Aai31
  instance M.Aai30
  instance K.i25
  instance K.i26
  connections G0 {
    M.BBi27.po0 -> K.i25.pi5[0]
    unmatched M.i29.po0[0] -> M.Aai31.x0i11
    M.i24.x0o24 -> M.Aai31.x0i17
    unmatched M.BBi27.po1[0] -> M.i29.pi2
    unmatched K.i25.po0 -> M.i29.pi2
    K.i25.po0 -> M.Aai31.x0i18
    unmatched M.i29.po6[0] -> M.i24.x0i10
    M.Aai31.po1 -> M.i29.pi2[1]
    unmatched M.i24.x1o4 -> M.i24.x0i5
  }
}
}
module M {
topology AaTop35 {
  instance M.Aai31
  import M.BBTop34
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog
}
}
module M {
deployment topology BBTop36 {
  instance K.i25
  instance M.BBi27
  instance K.i26
  instance K.i23
  instance i28
  instance M.i29
  instance M.Aai30
  instance M.i24
  instance M.Aai31
  connections G0 {
    K.i23.po1 -> M.i24.x0i3[0]
    K.i25.po1[0] -> M.Aai31.x0i28[4]
    M.Aai31.x0o13 -> M.Aai31.x0i32
    M.Aai31.po9 -> K.i23.pi5[0]
    K.i26.po6 -> M.Aai31.pi4[0]
    K.i23.po0 -> M.BBi27.pi4
    M.BBi27.po3 -> M.i24.x1i1[1]
    M.i24.x0o9[0] -> M.Aai31.x0i18[3]
    K.i26.po9 -> M.Aai31.x0i31[0]
    i28.po0[0] -> M.Aai31.x0i8
    M.i29.po9[0] -> M.i24.x0i5
    K.i26.po3 -> M.Aai31.x0i23
    K.i23.po2[0] -> M.i24.x0i8[0]
    M.Aai30.po1 -> K.i26.pi11
    M.i29.po7[0] -> M.Aai31.x0i8[0]
    K.i26.po0[0] -> M.i24.x1i1
    M.i24.x0o22 -> M.i24.x0i32
  }
  connections G1 {
    M.BBi27.po8[0] -> M.i24.x0i23[0]
    M.i24.x0o6[0] -> M.i24.x1i3[0]
    M.Aai31.x0o26[0] -> M.Aai31.x0i10
    K.i23.po2 -> M.Aai31.pi4
    M.Aai30.po0 -> M.i24.x0i23[0]
    i28.po0 -> M.BBi27.pi11
    K.i25.po2 -> M.i24.x0i31[0]
    M.Aai31.x0o1[0] -> M.i24.x0i17
    K.i25.po0 -> M.Aai30.pi4[1]
    M.BBi27.po9 -> K.i23.pi4
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      i28.ch7
      K.i23.ch2
      K.i23.ch3
      K.i23.ch0
    }
    packet Pk1 id 2 group 3 {
      i28.ch4
      K.i25.ch3
      M.i24.ch5
    }
    packet Pk2 group 1 {
      i28.ch10
      i28.ch8
      M.Aai31.ch1
    }
    packet Pk3 group 2 {
      i28.ch2
      i28.ch0
      K.i25.ch1
    }
    packet Pk4 id 8 group 3 {
      M.BBi27.ch0
      M.i24.ch6
      i28.ch6
    }
    packet Pk5 group 0 {
      K.i26.ch1
      M.Aai30.ch0
      M.Aai31.ch2
      K.i26.ch1
    }
    packet Pk6 group 1 {
      K.i26.ch0
      M.i24.ch2
      M.i24.ch8
    }
    packet Pk7 group 1 {
      M.Aai30.ch1
      M.i24.ch0
      M.BBi27.ch1
    }
    packet Pk8 id 16 group 1 {
      K.i25.ch0
      i28.ch5
      M.i29.ch1
    }
    packet Pk9 id 18 group 1 {
      K.i23.ch1
      i28.ch1
      M.i24.ch3
    }
    packet Pk10 id 20 group 2 {
      i28.ch11
      i28.ch3
      i28.ch9
    }
    packet Pk11 group 2 {
      M.i24.ch1
      M.i29.ch0
      M.i24.ch4
    }
  } omit {
    K.i25.ch2
    M.i24.ch7
    M.Aai31.ch0
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      M.Aai31.ch1
      M.i24.ch3
    }
    packet Pk1 id 2 group 3 {
      M.i24.ch8
      i28.ch5
      i28.ch5
    }
    packet Pk2 id 4 group 3 {
      i28.ch10
      M.i24.ch7
      M.i24.ch7
    }
    packet Pk3 id 6 group 1 {
      M.i24.ch6
      i28.ch0
    }
    packet Pk4 group 3 {
      K.i23.ch0
      i28.ch1
    }
    packet Pk5 group 0 {
      i28.ch8
      K.i25.ch3
    }
    packet Pk6 group 1 {
      K.i23.ch1
    }
    packet Pk7 group 0 {
      i28.ch4
      i28.ch4
    }
    packet Pk8 group 3 {
      M.i24.ch2
    }
    packet Pk9 id 18 group 0 {
      K.i25.ch2
      K.i25.ch2
    }
    packet Pk10 id 20 group 1 {
      K.i23.ch2
    }
    packet Pk11 id 22 group 0 {
      M.i24.ch4
    }
    packet Pk12 group 2 {
      M.Aai31.ch0
    }
    packet Pk13 id 26 group 1 {
      M.i24.ch1
    }
    packet Pk14 id 28 group 1 {
      K.i23.ch3
    }
    packet Pk15 group 3 {
      i28.ch6
    }
    packet Pk16 id 32 group 2 {
      M.i29.ch1
    }
    packet Pk17 group 0 {
      M.Aai30.ch1
    }
    packet Pk18 id 36 group 2 {
      K.i26.ch0
    }
    packet Pk19 id 38 group 1 {
      M.BBi27.ch0
    }
    packet Pk20 id 40 group 1 {
      M.Aai31.ch2
    }
    packet Pk21 group 3 {
      M.i24.ch5
    }
    packet Pk22 group 2 {
      i28.ch2
    }
    packet Pk23 id 46 group 3 {
      M.i24.ch0
    }
    packet Pk24 id 48 group 1 {
      K.i26.ch1
    }
    packet Pk25 id 50 group 1 {
      M.Aai30.ch0
    }
    packet Pk26 group 2 {
      M.i29.ch0
    }
    packet Pk27 group 2 {
      i28.ch9
    }
    packet Pk28 id 56 group 0 {
      M.BBi27.ch1
    }
    packet Pk29 id 58 group 0 {
      K.i25.ch1
    }
    packet Pk30 group 3 {
      K.i25.ch0
    }
    packet Pk31 group 3 {
      i28.ch3
    }
    packet Pk32 group 2 {
      i28.ch7
    }
  } omit {
    i28.ch11
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 1 {
      M.Aai30.ch0
      M.i24.ch2
      M.i24.ch6
      M.Aai31.ch2
      M.BBi27.ch1
      i28.ch2
      K.i25.ch1
      i28.ch7
      M.i24.ch1
      K.i26.ch0
      i28.ch1
      M.i29.ch0
      i28.ch8
      K.i26.ch1
      K.i25.ch2
      K.i23.ch0
      K.i25.ch0
    }
  } omit {
    K.i25.ch3
    i28.ch10
    M.i24.ch3
    K.i23.ch2
    M.i24.ch4
    i28.ch3
    i28.ch5
    M.i24.ch8
    i28.ch11
    i28.ch9
    i28.ch0
    M.Aai31.ch0
    M.i24.ch0
    M.Aai30.ch1
    K.i23.ch1
    K.i23.ch3
    M.Aai31.ch1
    M.i29.ch1
    i28.ch4
    M.i24.ch7
    i28.ch6
    M.i24.ch5
    M.BBi27.ch0
  }
  telemetry packets PS3 {
    packet Pk0 group 1 {
      K.i23.ch3
      M.Aai31.ch1
      i28.ch11
    }
    packet Pk1 group 3 {
      i28.ch0
      K.i25.ch1
      K.i23.ch2
    }
    packet Pk2 id 4 group 0 {
      K.i26.ch1
      M.Aai30.ch1
      M.Aai31.ch2
    }
    packet Pk3 id 6 group 1 {
      M.i29.ch1
      K.i26.ch0
      M.i24.ch0
    }
    packet Pk4 id 8 group 0 {
      M.i24.ch7
      i28.ch8
      M.i29.ch0
    }
    packet Pk5 group 1 {
      i28.ch2
      M.i24.ch4
      i28.ch4
    }
    packet Pk6 id 12 group 0 {
      M.i24.ch2
      K.i23.ch0
      M.i24.ch3
    }
    packet Pk7 group 0 {
      i28.ch1
      K.i23.ch1
      i28.ch5
    }
    packet Pk8 id 16 group 2 {
      K.i25.ch2
      i28.ch3
    }
    packet Pk9 id 18 group 3 {
      M.BBi27.ch0
      K.i25.ch3
    }
    packet Pk10 group 0 {
      M.Aai30.ch0
      M.Aai31.ch0
    }
    packet Pk11 id 22 group 3 {
      i28.ch6
      M.i24.ch5
    }
  } omit {
    i28.ch9
    M.BBi27.ch1
    i28.ch7
    M.i24.ch8
    i28.ch10
    K.i25.ch0
    M.i24.ch1
    M.i24.ch6
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 0 {
      M.i24.ch5
      K.i25.ch3
    }
    packet Pk1 id 2 group 3 {
      M.i24.ch0
    }
    packet Pk2 id 4 group 3 {
      i28.ch2
    }
    packet Pk3 group 3 {
      i28.ch5
    }
    packet Pk4 id 8 group 2 {
      K.i25.ch2
    }
    packet Pk5 group 0 {
      M.i29.ch0
    }
    packet Pk6 id 12 group 0 {
      M.Aai31.ch1
    }
    packet Pk7 group 1 {
      M.i24.ch8
    }
    packet Pk8 id 16 group 1 {
      M.i24.ch2
      M.i24.ch2
    }
    packet Pk9 group 1 {
      K.i26.ch1
    }
    packet Pk10 id 20 group 3 {
      K.i26.ch0
    }
    packet Pk11 group 1 {
      i28.ch3
    }
  } omit {
    M.i24.ch1
    M.Aai30.ch1
    K.i23.ch1
    i28.ch8
    M.i29.ch1
    K.i23.ch2
    M.i24.ch4
    i28.ch11
    K.i25.ch1
    M.BBi27.ch0
    i28.ch6
    i28.ch0
    M.i24.ch6
    M.i24.ch7
    K.i25.ch0
    i28.ch4
    i28.ch9
    M.Aai31.ch2
    i28.ch7
    M.BBi27.ch1
    K.i23.ch3
    M.i24.ch3
    i28.ch10
    M.Aai31.ch0
    M.Aai30.ch0
    i28.ch1
    K.i23.ch0
  }
}
}
