module M {
module N {
array A9 = [2] M.N.S5
}
}
module M {
active component C34 {
  text event port textEventOut
  command recv port cmdIn
  event port eventOut
  product request port productRequestOut
  sync product recv port productRecvIn
  product send port productSendOut
  product get port productGetOut
  time get port timeGetOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  param get port prmGetOut
  command reg port cmdRegOut
  param set port prmSetOut
  product record rec3: M.S17 array
  event ev33() severity warning low format "e"
  output port po14: [2] M.P26
  event ev19(a0: K.T12) severity diagnostic format "e {}"
  internal port ip2(a0: U32)
  event ev17(a0: U32) severity activity high format "e {}"
  output port po21: M.N.P24
  telemetry ch0: I8
  output port po18: [3] K.P27
  product record rec4: M.N.S14
  event ev30() severity diagnostic format "e"
  event ev27(a0: M.S13) severity activity high format "e {}"
  param prm3: U16 default 1
  output port po22: [3] M.P26
  product record rec1: I16 array
  output port po13: M.P26
  output port po9: [3] M.N.P24
  sync command cmd2()
  param prm1: U32 default 1
  output port po17: [2] M.P25
  async input port pi15: M.N.P24
  async input port pi20: M.N.P24
  event ev24() severity activity high format "e"
  product container cont0
  event ev4(a0: M.N.S14, a1: S18) severity diagnostic format "e {} {}"
  state machine instance smi3: M.SM28
  output port po16: [6] M.P26
  event ev8(a0: string size 33) severity activity high format "e {}"
  guarded input port pi8: M.N.P24
  product record rec5: M.N.A9
  guarded input port pi6: [6] M.P26
  state machine instance smi5: M.SM28
  event ev9(a0: M.S2, a1: M.AaA22) severity activity high format "e {} {}"
  sync input port pi7: [2] M.N.P24
  async input port pi32: [3] K.P27
  event ev15(a0: M.AaA22) severity warning low format "e {}"
  async input port pi0: [3] M.P25
  output port po33: [3] M.P26
  event ev18(a0: K.E11, a1: M.AaA22) severity activity high format "e {} {}"
  guarded input port pi24: [3] K.P27
  product container cont1
  guarded command cmd4(a0: M.N.S5, a1: U32)
  event ev14() severity activity high format "e"
  sync input port pi26: M.N.P24
  guarded input port pi12: [6] M.P25
  state machine instance smi1: M.SM28
  event ev29(a0: M.N.T10, a1: I64) severity diagnostic format "e {} {}"
  guarded command cmd0(a0: string)
  state machine instance smi2: M.SM28
  output port po25: M.N.P24
  telemetry ch1: I8 update on change
  telemetry ch4: M.AaA22 update on change
  product container cont3
  internal port ip3(a0: F64)
  internal port ip0(a0: U32, a1: bool)
  event ev7(a0: F64) severity warning low format "e {}"
  param prm2: U64 default 1
  event ev16() severity activity high format "e"
  product record rec2: M.N.E15 array
  telemetry ch5: I64
  output port po2: [3] M.N.P24
  output port po1: [6] K.P27
  async input port pi11: [2] K.P27
  async input port pi30: M.P25
  event ev12() severity diagnostic format "e"
  internal port ip4(a0: F32)
  event ev1() severity diagnostic format "e"
  event ev22() severity diagnostic format "e"
  output port po4: K.P27
  event ev6() severity diagnostic format "e"
  event ev31() severity warning low format "e"
  event ev10(a0: I16, a1: string) severity diagnostic format "e {} {}"
  output port po10: M.P25
  telemetry ch3: M.S2
  state machine instance smi4: M.SM28
  sync input port pi5: [3] M.P25
  output port po19: M.N.P24
  event ev23(a0: I32) severity diagnostic format "e {}"
  param prm4: U8 default 1
  state machine instance smi0: M.SM28
  product container cont2
  state machine instance smi8: M.SM28
  async input port pi28: [1] M.N.P24
  param prm0: I64 default 1
  event ev32(a0: K.E23, a1: string size 17) severity warning low format "e {} {}"
  event ev0(a0: M.S13, a1: M.N.S14) severity activity high format "e {} {}"
  async command cmd1(a0: F32)
  param prm5: I8 default 1
  event ev3() severity activity high format "e"
  event ev2() severity diagnostic format "e"
  guarded input port pi29: [2] K.P27
  async command cmd5(a0: BBS16, a1: BBS16)
  sync input port pi3: [3] M.P26
  async command cmd3(a0: M.AaS19)
  product record rec0: U8 array
  event ev25(a0: M.S2, a1: U32) severity warning low format "e {} {}"
  event ev21(a0: U8, a1: M.N.S5) severity warning low format "e {} {}"
  event ev13() severity warning low format "e"
  event ev20(a0: M.S2) severity warning low format "e {}"
  state machine instance smi6: M.SM28
  internal port ip1(a0: I64, a1: I8)
  state machine instance smi7: M.SM28
  event ev26() severity diagnostic format "e"
  event ev28() severity activity high format "e"
  sync input port pi31: [1] M.P25
  async input port pi23: [6] M.P26
  event ev5(a0: M.AaA22) severity diagnostic format "e {}"
  event ev11(a0: U64, a1: string size 2) severity diagnostic format "e {} {}"
  output port po27: M.P26
  telemetry ch2: U32 update on change
}
}
module M {
dictionary struct AaS19 { f0: U32 } default { f0 = 0 }
}
module M {
module N {
instance BBi40: M.C35 base id 0x40000 queue size 10
}
}
module M {
active component C33 {
  text event port textEventOut
  sync product recv port productRecvIn
  param get port prmGetOut
  event port eventOut
  command reg port cmdRegOut
  command recv port cmdIn
  time get port timeGetOut
  product get port productGetOut
  telemetry port tlmOut
  param set port prmSetOut
  product request port productRequestOut
  command resp port cmdResponseOut
  product send port productSendOut
  sync input port pi0: [6] M.N.P24
  async input port pi1: M.P25
  sync input port pi2: [3] M.N.P24
  output port po3: [3] K.P27
  output port po4: [2] M.P26
  guarded input port pi5: [6] M.P26
  guarded input port pi6: M.N.P24
  guarded input port pi7: K.P27
  output port po8: [6] M.N.P24
  output port po9: M.N.P24
  output port po10: [1] M.P25
  output port po11: [3] M.N.P24
  output port po12: [6] M.P25
  sync input port pi13: [1] M.N.P24
  output port po14: [2] M.N.P24
  output port po15: [2] M.P26
  output port po16: M.P26
  output port po17: [2] M.P25
  output port po18: M.P26
  sync input port pi19: [6] M.P25
  output port po20: [3] M.N.P24
  output port po21: [6] M.P25
  sync input port pi22: M.N.P24
  output port po23: K.P27
  async input port pi24: [6] M.P26
  sync input port pi25: K.P27
  guarded input port pi26: [6] M.N.P24
  output port po27: [3] M.N.P24
  guarded input port pi28: M.N.P24
  guarded input port pi29: [2] M.N.P24
  output port po30: [2] M.N.P24
  sync input port pi31: M.N.P24
  output port po32: [2] K.P27
  import M.If30
  telemetry ch0: S18 id 0x0
  telemetry ch1: U8
  telemetry ch2: M.S1 id 0x6 update on change
  telemetry ch3: F64 id 0x9
  telemetry ch4: M.AaS19 id 0xC
  telemetry ch5: I32 update on change
  telemetry ch6: I8
  event ev0(a0: I8) severity activity high format "e {}"
  event ev1(a0: M.N.A3) severity diagnostic id 0x3 format "e {}"
  event ev2() severity activity high format "e"
  event ev3(a0: bool) severity activity high format "e {}"
  event ev4(a0: M.N.A9, a1: I32) severity activity high id 0xC format "e {} {}"
  event ev5(a0: I64, a1: I32) severity warning low format "e {} {}"
  event ev6() severity warning low id 0x12 format "e"
  event ev7(a0: U32) severity diagnostic id 0x15 format "e {}"
  event ev8(a0: M.S1) severity diagnostic format "e {}"
  event ev9(a0: BBS16) severity activity high id 0x1B format "e {}"
  event ev10(a0: M.N.S5) severity diagnostic id 0x1E format "e {}"
  event ev11() severity activity high id 0x21 format "e"
  event ev12() severity diagnostic format "e"
  event ev13() severity diagnostic format "e"
  event ev14() severity diagnostic format "e"
  event ev15(a0: BBS16) severity diagnostic id 0x2D format "e {}"
  event ev16(a0: I16, a1: M.T6) severity activity high id 0x30 format "e {} {}"
  event ev17(a0: M.AaA22) severity diagnostic id 0x33 format "e {}"
  event ev18() severity warning low format "e"
  event ev19() severity activity high format "e"
  event ev20() severity diagnostic format "e"
  event ev21() severity activity high format "e"
  event ev22(a0: string size 38) severity diagnostic id 0x42 format "e {}"
  event ev23(a0: M.T6, a1: F32) severity warning low id 0x45 format "e {} {}"
  event ev24(a0: F32, a1: U64) severity diagnostic format "e {} {}"
  event ev25(a0: M.AaA22, a1: M.S1) severity diagnostic id 0x4B format "e {} {}"
  event ev26(a0: bool) severity warning low id 0x4E format "e {}"
  event ev27(a0: M.E7, a1: M.S17) severity warning low format "e {} {}"
  event ev28() severity warning low id 0x54 format "e"
  event ev29(a0: I16, a1: BBS16) severity activity high format "e {} {}"
  event ev30(a0: F32, a1: U16) severity diagnostic format "e {} {}"
  event ev31() severity activity high format "e"
  event ev32(a0: F32, a1: M.N.A9) severity diagnostic id 0x60 format "e {} {}"
  event ev33(a0: U8, a1: M.AaA22) severity diagnostic id 0x63 format "e {} {}"
  guarded command cmd0()
  async command cmd1() opcode 0x4
  guarded command cmd2(a0: M.N.E15, a1: M.E7) opcode 0x7
  async command cmd3(a0: K.E11) opcode 0xA
  async command cmd4()
  sync command cmd5(a0: I64) opcode 0x10
  async command cmd6(a0: U32) opcode 0x13
  sync command cmd7(a0: S18) opcode 0x16
  guarded command cmd8()
  async command cmd9(a0: M.N.S14, a1: M.AaS19) opcode 0x1C
  sync command cmd10(a0: string, a1: I32)
  guarded command cmd11(a0: M.S1, a1: bool) opcode 0x22
  sync command cmd12(a0: F32) opcode 0x25
  guarded command cmd13() opcode 0x28
  async command cmd14()
  async command cmd15(a0: M.T6, a1: M.S17) opcode 0x2E
  guarded command cmd16(a0: M.N.A9)
  async command cmd17() opcode 0x34
  async command cmd18()
  async command cmd19(a0: bool, a1: M.N.A9) opcode 0x3A
  guarded command cmd20(a0: M.N.A9, a1: string size 17)
  async command cmd21(a0: I16, a1: M.N.S14)
  guarded command cmd22(a0: K.E23) opcode 0x43
  async command cmd23(a0: M.AaS19, a1: M.S17)
  sync command cmd24(a0: I32, a1: K.E23) opcode 0x49
  guarded command cmd25(a0: I64, a1: U32)
  sync command cmd26(a0: F32)
  async command cmd27(a0: K.E11, a1: F32)
  async command cmd28(a0: bool)
  sync command cmd29() opcode 0x58
  async command cmd30(a0: M.T6)
  async command cmd31(a0: M.AaS19) opcode 0x5E
  guarded command cmd32() opcode 0x61
  guarded command cmd33(a0: I8, a1: M.AaA22)
  param prm0: I16 default 1 id 0x0
  param prm1: U32 default 1 id 0x3
  param prm2: I8 default 1
  param prm3: U16 default 1
  param prm4: F32 default 1
  param prm5: F64 default 1
  param prm6: I8 default 1 id 0x12
  product record rec0: string array id 0x0
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8
  internal port ip0()
  internal port ip1(a0: M.N.T10)
  internal port ip2(a0: M.T6)
  internal port ip3(a0: M.N.E15)
  internal port ip4(a0: F64, a1: F32)
  state machine instance smi0: M.SM28
  state machine instance smi1: M.SM28
  state machine instance smi2: M.SM28
  state machine instance smi3: M.SM28
  state machine instance smi4: M.SM28
}
}
module M {
module N {
port P24(ref a0: M.N.A9, a1: U16, a2: I64)
}
}
module M {
module N {
topology Top43 {
  instance M.i38
  instance M.N.BBi40
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog
  text event connections instance Fx.txtLog { M.N.BBi40, M.i38 }
  command connections instance Fx.cmdDisp
  telemetry connections instance Fx.tlmDb
  param connections instance Fx.prmDb
  connections G0 {
    M.N.BBi40.x0o33 -> M.N.BBi40.x0i9[2]
    M.N.BBi40.x1o3 -> M.N.BBi40.x1i2
    M.N.BBi40.x1o1 -> M.N.BBi40.pi5[0]
  }
}
}
}
module K {
instance BBi42: M.C31 base id 0x60000 queue size 10
}
