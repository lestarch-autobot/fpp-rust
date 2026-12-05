instance i37: M.C21 base id 0xE0000 queue size 10
module M {
module N {
instance i48: M.N.C20 base id 0x190000 queue size 10 stack size 1024 priority 5
}
}
instance i30: M.C21 base id 0x70000 queue size 10
module M {
instance Aai49: M.N.C20 base id 0x1A0000 queue size 10 stack size 1024 priority 5
}
port P11(a0: M.N.A1, ref a1: K.S2)
module M {
instance Aai38: M.C21 base id 0xF0000 queue size 10
}
module M {
dictionary enum E6: I32 { K0, K1, K2, K3, K4, K5 }
}
module M {
module N {
interface If13 {
  output port x0o0: [3] M.N.P12
  output port x0o1: M.P8
  output port x0o2: [1] M.N.P12
  output port x0o3: [6] P11
  output port x0o4: [6] M.N.P9
  guarded input port x0i5: P11
  sync input port x0i6: [2] M.P7
  output port x0o7: [1] M.P7
  output port x0o8: [6] K.AaP10
  guarded input port x0i9: P11
  guarded input port x0i10: P11
  sync input port x0i11: [2] M.P8
  output port x0o12: [3] M.N.P12
  output port x0o13: [3] M.N.P9
  sync input port x0i14: [3] M.P7
  output port x0o15: [2] M.N.P9
  output port x0o16: M.N.P9
}
}
}
passive component C23 {
  event port eventOut
  product get port productGetOut
  telemetry port tlmOut
  text event port textEventOut
  product request port productRequestOut
  param get port prmGetOut
  command recv port cmdIn
  command reg port cmdRegOut
  sync product recv port productRecvIn
  param set port prmSetOut
  product send port productSendOut
  command resp port cmdResponseOut
  time get port timeGetOut
  sync input port pi0: P11
  output port po1: [2] M.N.P9
  guarded input port pi2: P11
  output port po3: [3] K.AaP10
  sync input port pi4: [6] M.P7
  output port po5: K.AaP10
  guarded input port pi6: [2] M.N.P12
  sync input port pi7: [2] M.P7
  output port po8: [2] M.P7
  output port po9: [2] M.N.P12
  output port po10: [1] P11
  output port po11: [3] M.N.P9
  guarded input port pi12: M.N.P9
  guarded input port pi13: P11
  output port po14: [2] M.P7
  guarded input port pi15: [6] M.P7
  output port po16: P11
  guarded input port pi17: [2] P11
  output port po18: [6] M.N.P9
  output port po19: P11
  sync input port pi20: M.P7
  output port po21: [3] M.P7
  guarded input port pi22: M.N.P12
  sync input port pi23: M.P7
  guarded input port pi24: K.AaP10
  sync input port pi25: [3] M.N.P12
  sync input port pi26: [6] M.P8
  sync input port pi27: [6] M.N.P9
  guarded input port pi28: [2] M.N.P9
  sync input port pi29: [3] M.P8
  sync input port pi30: M.N.P9
  sync input port pi31: [6] M.P7
  output port po32: M.N.P12
  guarded input port pi33: [2] M.P8
  telemetry ch0: M.E6 id 0x0 update on change
  telemetry ch1: I8 id 0x3 update on change
  telemetry ch2: U64 id 0x6 update on change
  telemetry ch3: U32 id 0x9
  telemetry ch4: F64 id 0xC update on change
  telemetry ch5: U8
  telemetry ch6: I32 update on change
  telemetry ch7: string id 0x15
  telemetry ch8: K.S2 id 0x18
  telemetry ch9: string size 13 id 0x1B update on change
  telemetry ch10: U32 id 0x1E
  telemetry ch11: M.A5 id 0x21 update on change
  telemetry ch12: string size 5 update on change
  telemetry ch13: U8 update on change
  telemetry ch14: bool id 0x2A update on change
  telemetry ch15: M.N.A1 id 0x2D
  telemetry ch16: U8
  telemetry ch17: I64
  telemetry ch18: I8 update on change
  telemetry ch19: U64
  telemetry ch20: M.A5 id 0x3C
  telemetry ch21: M.N.A1 update on change
  telemetry ch22: I16 id 0x42 update on change
  telemetry ch23: M.E6 id 0x45
  telemetry ch24: I32 update on change
  telemetry ch25: M.N.A1
  telemetry ch26: M.A5 id 0x4E update on change
  telemetry ch27: M.N.A1
  telemetry ch28: M.A5 id 0x54 update on change
  telemetry ch29: U32 id 0x57
  telemetry ch30: M.E6 id 0x5A update on change
  telemetry ch31: I16
  telemetry ch32: F64 id 0x60
  telemetry ch33: U16 id 0x63 update on change
  event ev0(a0: M.A5, a1: I8) severity diagnostic format "e {} {}"
  event ev1(a0: U8, a1: M.N.A1) severity activity high id 0x3 format "e {} {}"
  event ev2(a0: F64, a1: M.A3) severity activity high format "e {} {}"
  event ev3(a0: I16, a1: M.A3) severity activity high id 0x9 format "e {} {}"
  event ev4(a0: M.A3) severity diagnostic format "e {}"
  event ev5(a0: M.N.A1, a1: M.A5) severity warning low format "e {} {}"
  event ev6() severity diagnostic id 0x12 format "e"
  event ev7(a0: M.E6) severity diagnostic format "e {}"
  event ev8() severity diagnostic id 0x18 format "e"
  event ev9(a0: I16, a1: M.E6) severity activity high format "e {} {}"
  event ev10(a0: M.E6, a1: M.A3) severity diagnostic format "e {} {}"
  event ev11(a0: M.N.A1, a1: M.A3) severity diagnostic format "e {} {}"
  event ev12(a0: M.A5, a1: U64) severity warning low id 0x24 format "e {} {}"
  event ev13(a0: F32) severity activity high format "e {}"
  event ev14(a0: M.E6, a1: M.A5) severity activity high id 0x2A format "e {} {}"
  event ev15(a0: F32) severity warning low format "e {}"
  event ev16(a0: M.A5, a1: K.S2) severity activity high format "e {} {}"
  event ev17(a0: I32) severity diagnostic format "e {}"
  event ev18() severity activity high format "e"
  event ev19(a0: K.S2, a1: I8) severity activity high format "e {} {}"
  event ev20(a0: U64) severity diagnostic id 0x3C format "e {}"
  event ev21(a0: M.A3) severity activity high id 0x3F format "e {}"
  event ev22(a0: string size 4) severity diagnostic id 0x42 format "e {}"
  event ev23(a0: M.A5) severity activity high id 0x45 format "e {}"
  event ev24(a0: M.A3, a1: U16) severity diagnostic id 0x48 format "e {} {}"
  event ev25() severity diagnostic format "e"
  event ev26(a0: M.A5, a1: F64) severity activity high format "e {} {}"
  event ev27(a0: M.A5) severity activity high id 0x51 format "e {}"
  event ev28() severity warning low format "e"
  event ev29() severity warning low format "e"
  event ev30(a0: M.A5, a1: M.A5) severity activity high id 0x5A format "e {} {}"
  event ev31(a0: K.S2, a1: M.A3) severity warning low format "e {} {}"
  event ev32(a0: M.N.A1, a1: M.A5) severity activity high id 0x60 format "e {} {}"
  event ev33(a0: K.S2, a1: M.A3) severity warning low format "e {} {}"
  guarded command cmd0(a0: K.S2, a1: U64)
  sync command cmd1()
  guarded command cmd2()
  guarded command cmd3(a0: F64)
  sync command cmd4(a0: M.A3)
  guarded command cmd5(a0: K.S2, a1: string)
  sync command cmd6(a0: M.A3, a1: M.A5)
  param prm0: I8 default 1
  param prm1: I32 default 1
  param prm2: I32 default 1
  param prm3: I8 default 1 id 0x9
  param prm4: U32 default 1 id 0xC
  param prm5: I8 default 1 id 0xF
  param prm6: I16 default 1
  param prm7: I32 default 1 id 0x15
  param prm8: U8 default 1
  product record rec0: M.E6 array
  product record rec1: U64
  product record rec2: M.E6 id 0x6
  product record rec3: I32 id 0x9
  product record rec4: M.N.A1
  product record rec5: U64
  product record rec6: M.N.A1 array
  product record rec7: U64
  product record rec8: I8 array id 0x18
  product record rec9: M.A3
  product record rec10: M.N.A1
  product record rec11: M.A5
  product record rec12: U8
  product record rec13: K.S2 id 0x27
  product record rec14: U32 id 0x2A
  product record rec15: I32 id 0x2D
  product record rec16: M.A5
  product record rec17: U8 id 0x33
  product record rec18: M.A5
  product record rec19: M.A5 array
  product record rec20: I8 array
  product record rec21: M.N.A1
  product record rec22: M.A3 array
  product record rec23: bool
  product record rec24: I64
  product record rec25: M.N.A1 array
  product record rec26: M.A3 id 0x4E
  product record rec27: U64 array id 0x51
  product record rec28: M.N.A1
  product record rec29: M.A5 id 0x57
  product record rec30: U8 array id 0x5A
  product record rec31: K.S2
  product record rec32: string size 30 array id 0x60
  product record rec33: I32 id 0x63
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10
  product container cont11 id 0x21
  product container cont12
  product container cont13
  product container cont14
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18
  product container cont19 id 0x39
  product container cont20
  product container cont21
  product container cont22
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25 id 0x4B
  product container cont26
  product container cont27
  product container cont28 id 0x54
  product container cont29 id 0x57
  product container cont30 id 0x5A
  product container cont31
  product container cont32
  product container cont33 id 0x63
}
instance BBi52: M.C18 base id 0x1D0000 queue size 10
module K {
instance i35: BBC19 base id 0xC0000
}
instance i57: M.N.C22 base id 0x220000 queue size 10
module M {
module N {
port P12(a0: U32, a1: K.S2, a2: M.N.A1)
}
}
module M {
instance i43: M.N.C22 base id 0x140000 queue size 10
}
