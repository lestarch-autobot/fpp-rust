module K {
dictionary array A2 = [8] K.E1
}
module M {
array A4 = [4] K.E1
}
module M {
dictionary constant c6 = K.c3 + 1
}
module M {
dictionary enum E9: I32 { K0, K1, K2, K3, K4, K5 }
}
module M {
port P18(a0: U16, a1: K.E1, a2: F64)
}
module M {
module N {
passive component C21 {
  command reg port cmdRegOut
  product send port productSendOut
  command resp port cmdResponseOut
  product get port productGetOut
  param get port prmGetOut
  text event port textEventOut
  event port eventOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  product request port productRequestOut
  param set port prmSetOut
  time get port timeGetOut
  command recv port cmdIn
  product container cont0
  sync command cmd23(a0: U32, a1: bool)
  telemetry ch5: U64
  guarded command cmd22()
  product record rec5: F32
  product record rec8: M.S12
  product record rec4: M.S12
  telemetry ch10: U16 update on change
  event ev5(a0: K.A2) severity diagnostic format "e {}"
  param prm10: U64 default 1
  telemetry ch15: I8 update on change
  sync command cmd12()
  guarded input port pi1: [3] M.P17
  sync command cmd18()
  param prm17: F64 default 1
  param prm13: U32 default 1
  param prm28: I8 default 1
  guarded command cmd9(a0: bool, a1: U32)
  param prm26: I64 default 1
  product container cont2
  sync input port pi0: [6] M.P18
  guarded command cmd3(a0: U64)
  telemetry ch1: F32 update on change
  param prm7: F32 default 1
  telemetry ch9: U16
  guarded command cmd26(a0: M.A13, a1: I32)
  param prm6: U64 default 1
  guarded command cmd33(a0: M.T11, a1: M.E9)
  sync command cmd24(a0: F32, a1: F32)
  telemetry ch8: F32 update on change
  param prm15: I16 default 1
  product record rec3: K.A2
  param prm30: I8 default 1
  guarded command cmd2()
  telemetry ch7: I16 update on change
  param prm12: U64 default 1
  sync command cmd17()
  guarded command cmd7(a0: I32)
  sync command cmd27(a0: U64)
  product container cont6
  param prm31: U32 default 1
  param prm11: I32 default 1
  param prm19: U32 default 1
  param prm3: U8 default 1
  telemetry ch4: I32
  guarded command cmd19(a0: string size 23, a1: I64)
  param prm21: F64 default 1
  telemetry ch14: U64
  param prm4: U32 default 1
  param prm8: I64 default 1
  param prm27: F32 default 1
  param prm16: F32 default 1
  telemetry ch3: M.N.E8
  output port po4: M.P16
  param prm32: F32 default 1
  telemetry ch11: K.E1 update on change
  guarded command cmd32()
  sync command cmd14(a0: M.S12, a1: F64)
  param prm29: U8 default 1
  sync command cmd8(a0: M.E9)
  product record rec7: bool
  event ev0(a0: I8) severity warning low format "e {}"
  telemetry ch13: M.S15 update on change
  param prm2: U16 default 1
  guarded command cmd15()
  product record rec2: M.N.E8 array
  param prm22: I16 default 1
  guarded command cmd21(a0: M.A13, a1: I64)
  product container cont3
  product record rec6: F32
  param prm20: U32 default 1
  guarded command cmd5(a0: I64, a1: U16)
  param prm23: U8 default 1
  param prm1: F32 default 1
  param prm18: U64 default 1
  param prm24: U16 default 1
  sync command cmd6()
  telemetry ch0: I64 update on change
  telemetry ch6: I32 update on change
  product container cont4
  event ev4() severity warning low format "e"
  event ev1() severity activity high format "e"
  guarded command cmd30()
  sync command cmd20(a0: K.A2, a1: K.E1)
  telemetry ch16: I64
  guarded command cmd16(a0: M.E9)
  guarded command cmd25(a0: F64)
  output port po2: M.P16
  param prm5: I8 default 1
  param prm0: F32 default 1
  telemetry ch2: M.E9
  product record rec0: K.A2
  sync command cmd11()
  product record rec1: M.N.E8 array
  sync command cmd10(a0: M.S12)
  param prm14: U8 default 1
  sync command cmd4()
  param prm25: U16 default 1
  event ev3(a0: F64) severity activity high format "e {}"
  sync command cmd31(a0: I32)
  guarded command cmd13()
  product container cont1
  event ev2() severity diagnostic format "e"
  telemetry ch12: M.S15 update on change
  product container cont5
  output port po3: [3] M.P18
  param prm9: F32 default 1
  sync command cmd1(a0: K.E1)
  guarded command cmd0()
  sync command cmd29(a0: I8)
  guarded command cmd28(a0: U8, a1: U16)
  guarded input port pi5: [6] M.P18
}
}
}
module K {
queued component C22 {
  param set port prmSetOut
  telemetry port tlmOut
  command reg port cmdRegOut
  command recv port cmdIn
  param get port prmGetOut
  product request port productRequestOut
  text event port textEventOut
  command resp port cmdResponseOut
  event port eventOut
  sync product recv port productRecvIn
  time get port timeGetOut
  product get port productGetOut
  product send port productSendOut
  product record rec0: U8
  product container cont18
  product record rec11: M.N.E8
  product container cont30
  product container cont3
  product container cont23
  product record rec25: I16
  product record rec5: K.A2
  product container cont20
  product container cont13
  product container cont16
  async command cmd0()
  product record rec30: E5
  product record rec14: I8
  async input port pi1: [1] M.P17
  product record rec2: M.S10
  internal port ip1(a0: I16, a1: U64)
  product record rec27: M.A4 array
  product record rec19: M.S10
  product container cont7
  telemetry ch1: E5 update on change
  internal port ip0(a0: I64, a1: M.A4)
  product container cont22
  product record rec12: I16 array
  async command cmd1(a0: I32, a1: U16)
  sync command cmd4(a0: I8)
  product record rec13: string size 39
  product container cont15
  product container cont33
  product record rec17: I64 array
  product container cont4
  param prm3: F64 default 1
  product container cont26
  product record rec29: M.E9
  product record rec16: M.T11
  product record rec22: M.E9 array
  product record rec1: M.A13 array
  product record rec3: U64 array
  sync input port pi3: [2] M.P17
  internal port ip3()
  internal port ip2(a0: M.N.E8, a1: I64)
  product record rec9: M.S12
  product record rec23: K.A2
  product container cont9
  product record rec21: I64
  sync command cmd3(a0: M.S10, a1: M.A13)
  param prm0: I32 default 1
  guarded input port pi2: M.P16
  product record rec6: M.S12 array
  product container cont17
  product record rec8: F32
  product record rec4: M.A13
  product record rec26: M.S12
  product container cont25
  product container cont2
  product record rec20: M.S15
  product container cont1
  product container cont11
  product container cont5
  param prm6: F64 default 1
  param prm8: U64 default 1
  product container cont28
  telemetry ch0: I32 update on change
  product container cont12
  telemetry ch3: I16
  product container cont10
  param prm7: I8 default 1
  product record rec7: I64
  product container cont14
  telemetry ch4: M.S15 update on change
  product container cont8
  product container cont32
  param prm1: I32 default 1
  product container cont21
  product record rec18: M.E9
  event ev2(a0: F64) severity activity high format "e {}"
  product record rec15: E5
  telemetry ch2: U16 update on change
  guarded input port pi0: M.P18
  async command cmd2()
  product container cont6
  event ev0() severity activity high format "e"
  product record rec32: U16
  param prm4: I64 default 1
  event ev1(a0: M.E9) severity activity high format "e {}"
  output port po4: [6] M.P18
  product container cont24
  internal port ip4(a0: K.A2, a1: M.A4)
  product container cont19
  product container cont31
  product container cont29
  param prm2: I64 default 1
  product container cont27
  product record rec24: K.E1
  product record rec31: I32 array
  event ev3() severity activity high format "e"
  product container cont0
  product record rec28: bool array
  product record rec10: I8
  telemetry ch5: M.T11
  param prm5: I32 default 1
}
}
instance BBi25: C24 base id 0x10000
instance i28: K.C23 base id 0x40000 queue size 10
module M {
topology Top30 {
  instance i28
  instance M.i27
  instance M.i26
  instance M.i29
  instance BBi25
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp { BBi25 }
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc
  connections G0 {
    M.i29.po4[0] -> M.i27.pi2
    BBi25.po2 -> BBi25.pi0
    M.i26.po4 -> M.i27.pi2[2]
    M.i29.po4[1] -> M.i26.pi0
    M.i26.po4[1] -> BBi25.pi5
    M.i27.po3 -> M.i29.pi1
  }
  connections G1 {
    M.i26.po4 -> BBi25.pi3
    M.i27.po0 -> M.i26.pi1
    M.i26.po4[3] -> M.i29.pi0[0]
    BBi25.po1[0] -> M.i26.pi2
    M.i29.po4[2] -> M.i26.pi0
    BBi25.po1 -> M.i26.pi2
    M.i29.po4[3] -> M.i29.pi0
    M.i26.po4 -> M.i26.pi0
    M.i29.po4[4] -> BBi25.pi5
    M.i27.po0 -> M.i26.pi3
    M.i27.po0[2] -> M.i29.pi1
  }
}
}
