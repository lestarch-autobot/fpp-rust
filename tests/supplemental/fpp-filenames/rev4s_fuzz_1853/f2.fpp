module M {
module N {
enum E10: U8 { K0, K1, K2, K3, K4, K5, K6 }
}
}
module M {
constant c13 = { m0 = true }
}
module M {
array BBA16 = [8] K.AaE2
}
module M {
port P17(a0: bool, a1: string, ref a2: M.BBA16)
}
module M {
module N {
port P18(a0: M.BBA16, a1: I64)
}
}
module M {
port P20()
}
module M {
interface BBIf26 {
  sync input port x3i0: M.P17
  output port x3o1: [2] M.N.P21
  output port x3o2: [1] M.P19
  guarded input port x3i3: M.P20
  output port x3o4: [2] M.N.P18
}
}
module M {
active component C33 {
  param set port prmSetOut
  text event port textEventOut
  telemetry port tlmOut
  time get port timeGetOut
  command reg port cmdRegOut
  product get port productGetOut
  sync product recv port productRecvIn
  command recv port cmdIn
  event port eventOut
  product send port productSendOut
  param get port prmGetOut
  product request port productRequestOut
  command resp port cmdResponseOut
  sync command cmd4(a0: M.A3, a1: K.E1)
  async command cmd2(a0: U64)
  telemetry ch6: BBT4
  internal port ip6(a0: M.BBA16, a1: BBT4)
  telemetry ch2: U8
  product container cont0
  internal port ip7(a0: I64, a1: K.E1)
  event ev1(a0: I16, a1: I32) severity diagnostic format "e {} {}"
  product record rec0: M.T9
  async input port pi3: M.N.P18
  param prm6: U16 default 1
  sync command cmd1()
  event ev0() severity warning low format "e"
  event ev2() severity warning low format "e"
  telemetry ch3: I64
  telemetry ch0: F64 update on change
  product container cont1
  product record rec4: M.T9
  output port po5: [6] M.P17
  telemetry ch1: U8 update on change
  param prm1: U32 default 1
  guarded input port pi4: [2] M.P17
  internal port ip5()
  sync command cmd3(a0: F32)
  param prm5: U16 default 1
  internal port ip1(a0: U32)
  output port po0: [6] M.P20
  param prm2: U8 default 1
  async command cmd5(a0: M.N.A8)
  async command cmd0(a0: I16, a1: K.AaE2)
  product record rec5: bool
  product container cont2
  param prm4: F32 default 1
  internal port ip8()
  telemetry ch4: M.BBA16
  output port po1: [2] M.N.P21
  output port po6: [6] M.N.P21
  guarded command cmd6()
  telemetry ch5: I8 update on change
  internal port ip4(a0: string)
  product container cont3
  internal port ip0(a0: BBT4)
  product record rec1: M.A3 array
  param prm0: F32 default 1
  internal port ip2(a0: M.N.A8, a1: I64)
  internal port ip3()
  guarded input port pi2: [2] M.P20
  product record rec6: M.A3 array
  product record rec2: M.A3 array
  param prm3: U32 default 1
  product record rec3: K.E1
}
}
module M {
queued component C34 {
  text event port textEventOut
  telemetry port tlmOut
  command reg port cmdRegOut
  product send port productSendOut
  command resp port cmdResponseOut
  param get port prmGetOut
  time get port timeGetOut
  product request port productRequestOut
  param set port prmSetOut
  command recv port cmdIn
  event port eventOut
  sync product recv port productRecvIn
  product get port productGetOut
  guarded input port pi0: M.P17
  output port po1: [2] K.P22
  output port po2: K.P22
  guarded input port pi3: [6] M.P17
  async input port pi4: [3] M.P20
  sync input port pi5: [6] M.N.P21
  output port po6: [2] M.P20
  event ev0(a0: M.N.A8) severity activity high id 0x0 format "e {}"
  event ev1() severity warning low id 0x3 format "e"
  event ev2(a0: F64, a1: BBT4) severity diagnostic id 0x6 format "e {} {}"
  event ev3(a0: string, a1: U32) severity activity high format "e {} {}"
  event ev4(a0: M.A11) severity warning low format "e {}"
  event ev5() severity activity high format "e"
  event ev6(a0: bool, a1: BBT4) severity diagnostic id 0x12 format "e {} {}"
  async command cmd0(a0: I64)
  sync command cmd1() opcode 0x4
  guarded command cmd2(a0: U8)
  sync command cmd3(a0: M.A3, a1: U8)
  guarded command cmd4(a0: bool) opcode 0xD
  async command cmd5(a0: K.AaE2) opcode 0x10
  guarded command cmd6(a0: I16) opcode 0x13
  async command cmd7(a0: I16) opcode 0x16
  sync command cmd8(a0: U8, a1: I8) opcode 0x19
  sync command cmd9(a0: bool) opcode 0x1C
  async command cmd10(a0: M.A3, a1: U32) opcode 0x1F
  sync command cmd11(a0: M.N.E10) opcode 0x22
  async command cmd12()
  guarded command cmd13(a0: BBT4, a1: U32) opcode 0x28
  sync command cmd14() opcode 0x2B
  guarded command cmd15()
  sync command cmd16() opcode 0x31
  guarded command cmd17(a0: I32, a1: F64)
  async command cmd18()
  async command cmd19(a0: F64)
  async command cmd20(a0: BBT4, a1: U64) opcode 0x3D
  sync command cmd21() opcode 0x40
  async command cmd22() opcode 0x43
  async command cmd23(a0: bool)
  sync command cmd24(a0: I8)
  guarded command cmd25(a0: U64, a1: F64) opcode 0x4C
  guarded command cmd26(a0: I32)
  sync command cmd27(a0: BBT4, a1: M.A11) opcode 0x52
  sync command cmd28(a0: K.AaE2, a1: U8) opcode 0x55
  async command cmd29(a0: M.N.S7)
  guarded command cmd30() opcode 0x5B
  sync command cmd31(a0: K.AaE2) opcode 0x5E
  guarded command cmd32(a0: M.E15) opcode 0x61
  async command cmd33() opcode 0x64
  param prm0: I16 default 1 id 0x0
  param prm1: I16 default 1 id 0x3
  param prm2: I32 default 1 id 0x6
  param prm3: U64 default 1 id 0x9
  param prm4: F64 default 1
  product record rec0: M.A5 array id 0x0
  product record rec1: M.T9
  product record rec2: M.A5 array
  product record rec3: U8 id 0x9
  product record rec4: F64 array id 0xC
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5 id 0xF
  internal port ip0(a0: U8, a1: U64)
  internal port ip1(a0: M.N.E10)
  internal port ip2()
  internal port ip3(a0: K.E1)
  internal port ip4(a0: M.N.A8)
}
}
module M {
instance i35: M.C33 base id 0x10000 queue size 10 stack size 1024 priority 5
}
