module M {
constant c7 = 1
}
module M {
port P16(a0: M.S10, a1: M.E9)
}
module M {
port P17()
}
module M {
module N {
queued component C20 {
  event port eventOut
  product get port productGetOut
  text event port textEventOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  product send port productSendOut
  product request port productRequestOut
  param set port prmSetOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  param get port prmGetOut
  time get port timeGetOut
  command recv port cmdIn
  output port po0: [6] M.P17
  sync input port pi1: [6] M.P17
  sync input port pi2: [3] M.P18
  output port po3: M.P17
  async command NOP
  telemetry ch0: F32
  telemetry ch1: K.E1
  telemetry ch2: U64 update on change
  telemetry ch3: I64 id 0x9
  telemetry ch4: F32 id 0xC
  telemetry ch5: F64 update on change
  event ev0(a0: E5, a1: K.E1) severity diagnostic format "e {} {}"
  event ev1(a0: M.A4, a1: U64) severity diagnostic format "e {} {}"
  event ev2(a0: string size 3, a1: M.N.E8) severity diagnostic id 0x6 format "e {} {}"
  event ev3(a0: M.S10) severity diagnostic format "e {}"
  event ev4(a0: K.E1, a1: E5) severity diagnostic format "e {} {}"
  event ev5(a0: M.A4) severity warning low format "e {}"
  event ev6() severity warning low format "e"
  event ev7() severity diagnostic format "e"
  event ev8(a0: M.T11, a1: U64) severity activity high format "e {} {}"
  guarded command cmd0()
  async command cmd1(a0: string, a1: F64)
  guarded command cmd2(a0: K.A2)
  async command cmd3(a0: I8, a1: M.A13)
  async command cmd4()
  guarded command cmd5(a0: I32)
  param prm0: U64 default 1
  param prm1: I8 default 1
  param prm2: I16 default 1
  param prm3: I32 default 1 id 0x9
  product record rec0: I64 id 0x0
  product record rec1: M.E9 array
  product record rec2: M.T11 id 0x6
  product record rec3: K.A2 array
  product record rec4: I16
  product record rec5: F64 id 0xF
  product container cont0
  product container cont1
  product container cont2
  product container cont3
  product container cont4
  product container cont5
  internal port ip0(a0: F64)
  internal port ip1()
  internal port ip2(a0: U8, a1: U16)
  internal port ip3(a0: bool, a1: F64)
  internal port ip4()
  state machine instance smi0: M.N.SM19
  state machine instance smi1: M.N.SM19
}
}
}
module K {
queued component C23 {
  sync product recv port productRecvIn
  product get port productGetOut
  event port eventOut
  telemetry port tlmOut
  product request port productRequestOut
  time get port timeGetOut
  command resp port cmdResponseOut
  param get port prmGetOut
  text event port textEventOut
  command recv port cmdIn
  param set port prmSetOut
  command reg port cmdRegOut
  product send port productSendOut
  product record rec1: M.N.E8 array
  event ev6(a0: E5) severity activity high format "e {}"
  guarded command cmd4(a0: M.N.E8, a1: I32)
  telemetry ch3: U16 update on change
  product record rec5: M.S12
  event ev19(a0: M.S15, a1: M.N.E8) severity activity high format "e {} {}"
  event ev13(a0: string size 29, a1: U16) severity diagnostic format "e {} {}"
  sync command cmd1()
  event ev12(a0: U32) severity warning low format "e {}"
  event ev10(a0: I8, a1: I16) severity activity high format "e {} {}"
  event ev23(a0: M.S10, a1: string size 14) severity warning low format "e {} {}"
  event ev24(a0: F32, a1: K.A2) severity warning low format "e {} {}"
  event ev0(a0: M.A13, a1: bool) severity diagnostic format "e {} {}"
  event ev30(a0: M.T11) severity warning low format "e {}"
  async command cmd3(a0: M.E9, a1: U16)
  event ev14(a0: K.E1) severity diagnostic format "e {}"
  product record rec16: K.A2 array
  event ev28(a0: F32, a1: K.E1) severity activity high format "e {} {}"
  event ev22() severity warning low format "e"
  event ev31(a0: M.S12, a1: M.A4) severity warning low format "e {} {}"
  product container cont0
  telemetry ch0: M.S15
  product record rec2: K.E1
  product record rec6: E5
  telemetry ch2: U16
  event ev29() severity activity high format "e"
  event ev9(a0: U8) severity activity high format "e {}"
  async command cmd0(a0: K.A2)
  event ev27(a0: U32) severity diagnostic format "e {}"
  event ev4(a0: F32, a1: M.S15) severity diagnostic format "e {} {}"
  param prm1: U16 default 1
  param prm0: F64 default 1
  product record rec10: M.S10 array
  product record rec3: M.A13 array
  product record rec12: E5
  product record rec4: K.A2
  product record rec13: U16
  event ev21() severity diagnostic format "e"
  event ev11(a0: F32, a1: M.S10) severity warning low format "e {} {}"
  product record rec7: string size 34
  event ev18(a0: M.S12, a1: string size 37) severity warning low format "e {} {}"
  product container cont2
  event ev3() severity warning low format "e"
  async command NOP
  event ev8(a0: U64, a1: M.A4) severity warning low format "e {} {}"
  event ev25() severity warning low format "e"
  event ev2(a0: M.A13, a1: K.E1) severity activity high format "e {} {}"
  telemetry ch1: M.T11
  event ev16() severity diagnostic format "e"
  event ev32(a0: U64, a1: M.T11) severity diagnostic format "e {} {}"
  event ev1() severity warning low format "e"
  product record rec14: F64 array
  event ev5() severity activity high format "e"
  event ev17(a0: M.N.E8) severity diagnostic format "e {}"
  product record rec9: string
  product record rec8: M.E9
  product container cont1
  event ev20(a0: U8, a1: M.E9) severity warning low format "e {} {}"
  event ev33(a0: bool) severity diagnostic format "e {}"
  product record rec15: U8 array
  sync command cmd5(a0: M.A13)
  event ev7() severity diagnostic format "e"
  product record rec11: K.A2
  event ev26(a0: I8) severity diagnostic format "e {}"
  product record rec0: bool
  async command cmd2()
  event ev15() severity diagnostic format "e"
}
}
module M {
instance i27: M.N.C20 base id 0x30000 queue size 10
}
