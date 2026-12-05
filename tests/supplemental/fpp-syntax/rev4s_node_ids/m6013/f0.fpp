module M {
dictionary struct S1 { f2: F32, f12: string, f10: [2] U64, f4: I16, f8: F32, f7: F32, f6: string size 35, f15: U16, f13: I16, f11: string size 27, f16: I64, f1: bool, f3: U64, f5: I16, f0: I64, f9: U64, f14: U32 }
}
module M {
module N {
dictionary constant c2 = 6
}
}
module M {
constant c5 = [0, 1, 2, 3]
}
module M {
dictionary array BBA7 = [M.N.c2] E4
}
module M {
constant c8 = { m1 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m3 = [1,2], m0 = "s", m2 = 1 }
}
module M {
port P11(a0: bool)
}
module K {
interface If14 {
  guarded input port x0i0: [6] M.P10
  output port x0o1: M.P11
}
}
module M {
interface If18 {
  output port x4o0: [6] M.P12
  sync input port x4i1: [6] M.P9
}
}
module M {
queued component C21 {
  event port eventOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  param set port prmSetOut
  product send port productSendOut
  telemetry port tlmOut
  command recv port cmdIn
  product get port productGetOut
  text event port textEventOut
  time get port timeGetOut
  command reg port cmdRegOut
  param get port prmGetOut
  product request port productRequestOut
  import M.If16
  import If15
  async command NOP
  telemetry ch0: M.S1 id 0x0
  telemetry ch1: U16
  telemetry ch2: M.BBA7 update on change
  telemetry ch3: M.BBA7 id 0x9
  telemetry ch4: I16 id 0xC
  telemetry ch5: M.S1 id 0xF
  telemetry ch6: M.S6 update on change
  telemetry ch7: E4 id 0x15
  telemetry ch8: string update on change
  telemetry ch9: M.BBA7
  telemetry ch10: F32
  telemetry ch11: M.S6 id 0x21 update on change
  telemetry ch12: U8
  telemetry ch13: E4
  telemetry ch14: string size 3 id 0x2A update on change
  telemetry ch15: E4
  telemetry ch16: U64 id 0x30
  telemetry ch17: M.S6 update on change
  telemetry ch18: E4 update on change
  telemetry ch19: M.BBA7 id 0x39 update on change
  telemetry ch20: U64
  telemetry ch21: U8 id 0x3F
  telemetry ch22: I32 id 0x42
  telemetry ch23: M.S1 update on change
  telemetry ch24: F64
  telemetry ch25: I64 update on change
  telemetry ch26: F64 id 0x4E update on change
  telemetry ch27: U64 id 0x51 update on change
  telemetry ch28: E4 id 0x54
  telemetry ch29: U64 id 0x57
  telemetry ch30: I16 id 0x5A update on change
  telemetry ch31: F64 id 0x5D update on change
  telemetry ch32: M.BBA7 id 0x60 update on change
  event ev0(a0: M.S1) severity activity high format "e {}"
  event ev1() severity warning low format "e"
  event ev2(a0: string size 23, a1: M.S1) severity warning low format "e {} {}"
  event ev3(a0: M.BBA7, a1: I8) severity warning low format "e {} {}"
  event ev4(a0: I32, a1: I8) severity warning low id 0xC format "e {} {}"
  event ev5() severity activity high id 0xF format "e"
  event ev6(a0: I16) severity activity high id 0x12 format "e {}"
  event ev7(a0: E4) severity activity high format "e {}"
  event ev8(a0: E4) severity diagnostic format "e {}"
  event ev9(a0: M.S6, a1: M.S6) severity warning low format "e {} {}"
  event ev10(a0: M.S1, a1: U8) severity warning low id 0x1E format "e {} {}"
  event ev11(a0: M.S6, a1: E4) severity diagnostic id 0x21 format "e {} {}"
  event ev12(a0: U32, a1: E4) severity activity high format "e {} {}"
  event ev13(a0: I32) severity warning low format "e {}"
  event ev14(a0: M.S6, a1: U32) severity diagnostic format "e {} {}"
  event ev15(a0: U16, a1: string size 22) severity diagnostic format "e {} {}"
  event ev16(a0: bool, a1: M.S1) severity diagnostic id 0x30 format "e {} {}"
  event ev17(a0: M.BBA7, a1: U32) severity diagnostic format "e {} {}"
  event ev18() severity activity high id 0x36 format "e"
  event ev19(a0: M.S1) severity diagnostic format "e {}"
  event ev20(a0: I16, a1: bool) severity activity high format "e {} {}"
  event ev21(a0: M.S1, a1: E4) severity activity high id 0x3F format "e {} {}"
  event ev22(a0: I32, a1: M.S1) severity activity high id 0x42 format "e {} {}"
  event ev23(a0: M.S1) severity diagnostic id 0x45 format "e {}"
  event ev24(a0: E4, a1: M.S1) severity diagnostic id 0x48 format "e {} {}"
  event ev25(a0: F32) severity activity high format "e {}"
  event ev26() severity activity high id 0x4E format "e"
  event ev27(a0: M.BBA7, a1: M.S6) severity activity high id 0x51 format "e {} {}"
  event ev28() severity warning low id 0x54 format "e"
  event ev29(a0: M.S1) severity diagnostic format "e {}"
  event ev30(a0: E4) severity warning low format "e {}"
  event ev31() severity activity high id 0x5D format "e"
  event ev32(a0: M.S1, a1: U16) severity warning low format "e {} {}"
  event ev33(a0: string size 21) severity activity high format "e {}"
  async command cmd0(a0: M.S6, a1: M.S6)
  guarded command cmd1(a0: U64, a1: string)
  guarded command cmd2(a0: M.S6, a1: U8)
  async command cmd3()
  async command cmd4(a0: E4)
  async command cmd5()
  sync command cmd6(a0: M.S1)
  sync command cmd7(a0: E4)
  guarded command cmd8()
  async command cmd9(a0: M.S6)
  guarded command cmd10()
  guarded command cmd11()
  guarded command cmd12(a0: M.BBA7)
  guarded command cmd13(a0: string size 34, a1: F32)
  guarded command cmd14(a0: M.S1, a1: F32)
  guarded command cmd15()
  guarded command cmd16()
  sync command cmd17()
  guarded command cmd18(a0: F32, a1: F32)
  async command cmd19(a0: M.S1)
  sync command cmd20(a0: M.S1, a1: M.S1)
  async command cmd21(a0: bool, a1: U16)
  async command cmd22(a0: E4, a1: bool)
  sync command cmd23()
  guarded command cmd24(a0: I64, a1: I8)
  async command cmd25()
  sync command cmd26(a0: M.S1)
  sync command cmd27(a0: M.S6, a1: E4)
  async command cmd28()
  guarded command cmd29(a0: string, a1: M.S6)
  async command cmd30()
  sync command cmd31(a0: M.S6)
  sync command cmd32(a0: M.S1, a1: M.S1)
  guarded command cmd33(a0: F32)
  param prm0: U64 default 1 id 0x0
  param prm1: U8 default 1
  param prm2: I64 default 1 id 0x6
  param prm3: U64 default 1
  param prm4: I32 default 1 id 0xC
  param prm5: I32 default 1 id 0xF
  param prm6: I32 default 1
  param prm7: U8 default 1
  param prm8: U32 default 1
  product record rec0: U32 id 0x0
  product record rec1: E4
  product record rec2: M.S6 id 0x6
  product record rec3: E4
  product record rec4: M.S1
  product record rec5: M.S1
  product record rec6: string
  product record rec7: M.S1 id 0x15
  product record rec8: I8 id 0x18
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  internal port ip0(a0: I16)
  state machine instance smi0: M.N.SM13
  state machine instance smi1: M.N.SM13
  state machine instance smi2: M.N.SM13
  state machine instance smi3: M.N.SM13
  state machine instance smi4: M.N.SM13
  state machine instance smi5: M.N.SM13
}
}
module M {
module N {
instance i25: M.C21 base id 0x40000 queue size 10
}
}
module M {
instance BBi26: M.C20 base id 0x50000 queue size 10
}
module M {
topology Top27 {
  instance M.i24
  instance M.Aai23
  instance M.BBi26
  instance M.N.i25
  instance M.i22
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog
  time connections instance Fx.timeSrc { M.i22, M.BBi26, M.i24, M.Aai23, M.N.i25 }
  command connections instance Fx.cmdDisp
  text event connections instance Fx.txtLog { M.i22, M.BBi26, M.Aai23, M.i24, M.N.i25 }
  param connections instance Fx.prmDb { M.Aai23, M.N.i25, M.i24, M.BBi26, M.i22 }
  telemetry connections instance Fx.tlmDb
}
}
