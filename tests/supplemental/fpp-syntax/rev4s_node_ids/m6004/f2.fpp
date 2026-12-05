module M {
constant c8 = [0, 1, 2, 3, 4]
}
module M {
module N {
constant c10 = 6
}
}
module M {
interface If18 {
  guarded input port x1i0: M.P13
  guarded input port x1i1: M.P14
  output port x1o2: M.N.P12
  guarded input port x1i3: [2] M.N.P12
  sync input port x1i4: [6] M.P14
  output port x1o5: [2] M.N.P12
  import M.If17
}
}
module M {
interface If20 {
  output port x3o0: M.P13
  output port x3o1: M.N.P12
  sync input port x3i2: [3] M.N.P12
}
}
module M {
module N {
interface If21 {
  output port x4o0: M.P13
}
}
}
module M {
passive component C22 {
  command recv port cmdIn
  command resp port cmdResponseOut
  command reg port cmdRegOut
  product send port productSendOut
  sync product recv port productRecvIn
  product get port productGetOut
  param get port prmGetOut
  event port eventOut
  time get port timeGetOut
  text event port textEventOut
  telemetry port tlmOut
  param set port prmSetOut
  product request port productRequestOut
  output port po7: [2] M.N.P12
  event ev5(a0: K.AaA2) severity diagnostic format "e {}"
  sync input port pi0: [3] M.N.P12
  output port po10: [2] M.P14
  product record rec20: F64
  product container cont3
  product record rec1: bool
  product record rec25: string size 21
  product record rec5: M.T6
  event ev8() severity warning low format "e"
  product container cont0
  product container cont6
  product container cont2
  guarded command cmd1(a0: M.N.T1)
  output port po1: [2] M.N.P12
  sync input port pi2: [2] M.N.P12
  guarded command cmd3()
  event ev7() severity diagnostic format "e"
  product record rec12: M.N.S4
  product record rec18: M.S11
  product record rec26: bool
  event ev1(a0: M.N.S4, a1: M.S11) severity warning low format "e {} {}"
  product record rec24: U64
  product record rec0: U8
  guarded command cmd4()
  sync input port pi8: M.P14
  sync command cmd2(a0: M.T6, a1: M.S11)
  product record rec15: M.T6
  product record rec30: M.N.S4 array
  product record rec17: F64 array
  product record rec19: I16
  product record rec6: K.AaA2
  product record rec4: K.AaA2 array
  product record rec22: M.N.S4
  product container cont5
  event ev3(a0: F64, a1: U64) severity diagnostic format "e {} {}"
  guarded input port pi11: [3] M.P13
  import M.If18
  product record rec27: U16
  guarded input port pi4: [2] M.P14
  event ev0(a0: M.N.S9) severity diagnostic format "e {}"
  product record rec28: I32
  import M.N.If21
  product record rec10: M.S11
  product record rec8: I64
  product record rec9: F32
  product record rec14: U8
  product record rec16: M.N.S9
  product record rec32: M.N.T1 array
  event ev2(a0: string) severity activity high format "e {}"
  product record rec2: M.S11
  sync command cmd6(a0: M.T6)
  product container cont4
  output port po9: [1] M.P13
  sync command cmd0(a0: U64, a1: I8)
  product container cont8
  event ev4(a0: M.N.T1) severity activity high format "e {}"
  product record rec7: M.T6
  product record rec31: M.N.S4
  sync input port pi5: [6] M.N.P12
  product record rec23: I64
  product record rec21: M.S11 array
  product record rec3: K.AaA2
  sync input port pi3: [2] M.N.P12
  product record rec13: M.T6
  telemetry ch0: U8 update on change
  product container cont7
  product record rec11: string size 34
  product record rec29: U16
  event ev6() severity warning low format "e"
  guarded command cmd5(a0: U32, a1: M.N.S9)
  guarded input port pi6: [3] M.P13
  product container cont1
}
}
passive component C23 {
  param get port prmGetOut
  product request port productRequestOut
  command resp port cmdResponseOut
  event port eventOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  time get port timeGetOut
  text event port textEventOut
  param set port prmSetOut
  telemetry port tlmOut
  product send port productSendOut
  product get port productGetOut
  command recv port cmdIn
  param prm8: U16 default 1
  output port po6: M.P13
  param prm1: I16 default 1
  event ev3(a0: U8, a1: bool) severity activity high format "e {} {}"
  event ev25() severity warning low format "e"
  event ev15() severity diagnostic format "e"
  event ev5() severity activity high format "e"
  param prm7: I16 default 1
  guarded input port pi7: [2] M.N.P12
  event ev14() severity warning low format "e"
  event ev1() severity activity high format "e"
  event ev11(a0: U16, a1: I32) severity diagnostic format "e {} {}"
  event ev19(a0: M.T6) severity diagnostic format "e {}"
  event ev6() severity activity high format "e"
  event ev8(a0: M.T6) severity diagnostic format "e {}"
  event ev17(a0: M.N.S4) severity warning low format "e {}"
  event ev7() severity warning low format "e"
  event ev16(a0: I64) severity diagnostic format "e {}"
  sync input port pi1: [2] M.P14
  output port po8: [6] M.P14
  event ev2(a0: K.AaA2, a1: M.T6) severity warning low format "e {} {}"
  event ev30() severity diagnostic format "e"
  product container cont8
  param prm2: U8 default 1
  event ev23() severity activity high format "e"
  product container cont5
  event ev18(a0: M.N.T1, a1: M.N.S9) severity warning low format "e {} {}"
  param prm6: I32 default 1
  event ev22() severity activity high format "e"
  event ev9(a0: M.N.S9, a1: I8) severity activity high format "e {} {}"
  event ev29() severity diagnostic format "e"
  product container cont2
  event ev24(a0: M.N.S9) severity activity high format "e {}"
  output port po2: [2] M.N.P12
  sync command cmd0(a0: K.AaA2, a1: M.N.T1)
  sync input port pi3: M.P13
  telemetry ch0: I32
  product record rec0: M.S11
  event ev27(a0: K.AaA2, a1: F64) severity activity high format "e {} {}"
  output port po4: [3] M.P14
  event ev28(a0: U32) severity activity high format "e {}"
  param prm5: U64 default 1
  product container cont3
  product container cont1
  event ev32(a0: I64) severity activity high format "e {}"
  product container cont4
  param prm0: I16 default 1
  telemetry ch2: U64
  product container cont0
  output port po5: [2] M.P14
  event ev31() severity warning low format "e"
  event ev20(a0: I32, a1: string size 6) severity warning low format "e {} {}"
  event ev13(a0: M.S11) severity activity high format "e {}"
  telemetry ch3: M.N.T1
  event ev10(a0: M.N.S9, a1: M.N.S9) severity diagnostic format "e {} {}"
  event ev4(a0: K.AaA2, a1: M.N.T1) severity activity high format "e {} {}"
  product container cont7
  event ev21(a0: U8) severity warning low format "e {}"
  param prm3: U64 default 1
  telemetry ch1: I8 update on change
  sync input port pi0: [1] M.P13
  product container cont6
  event ev26(a0: F32) severity warning low format "e {}"
  event ev12(a0: M.N.S4) severity diagnostic format "e {}"
  event ev0() severity warning low format "e"
  param prm4: I32 default 1
}
