module M {
queued component C21 {
  time get port timeGetOut
  sync product recv port productRecvIn
  command recv port cmdIn
  event port eventOut
  product send port productSendOut
  product request port productRequestOut
  param get port prmGetOut
  command resp port cmdResponseOut
  param set port prmSetOut
  product get port productGetOut
  text event port textEventOut
  command reg port cmdRegOut
  telemetry port tlmOut
  output port po0: M.N.P11
  output port po1: M.P13
  async input port pi2: [3] M.N.P11
  output port po3: [2] M.N.P11
  sync input port pi4: [1] M.P13
  sync input port pi5: [1] M.P13
  telemetry ch0: M.T7 update on change
  event ev0() severity warning low format "e"
  event ev1(a0: string size 37, a1: M.T7) severity activity high format "e {} {}"
  async command cmd0(a0: U64) opcode 0x1
  sync command cmd1()
  sync command cmd2() opcode 0x7
  sync command cmd3(a0: U32) opcode 0xA
  async command cmd4()
  async command cmd5(a0: K.BBS9)
  param prm0: U32 default 1
  param prm1: F32 default 1 id 0x3
  param prm2: U16 default 1 id 0x6
  param prm3: F64 default 1
  param prm4: U8 default 1 id 0xC
  param prm5: U8 default 1
  param prm6: F64 default 1 id 0x12
  param prm7: U16 default 1 id 0x15
  param prm8: U8 default 1 id 0x18
  param prm9: F64 default 1
  param prm10: F64 default 1 id 0x1E
  param prm11: F32 default 1 id 0x21
  param prm12: U8 default 1 id 0x24
  param prm13: U8 default 1 id 0x27
  param prm14: I16 default 1 id 0x2A
  param prm15: F32 default 1
  param prm16: U64 default 1
  param prm17: U8 default 1 id 0x33
  param prm18: U16 default 1
  param prm19: U8 default 1 id 0x39
  param prm20: U8 default 1
  param prm21: U16 default 1 id 0x3F
  param prm22: F32 default 1 id 0x42
  param prm23: F32 default 1
  param prm24: F64 default 1
  param prm25: U64 default 1
  param prm26: I8 default 1
  param prm27: U32 default 1 id 0x51
  param prm28: F32 default 1
  param prm29: U8 default 1
  param prm30: I8 default 1
  param prm31: U64 default 1
  param prm32: I64 default 1 id 0x60
  param prm33: U64 default 1 id 0x63
  product record rec0: bool array id 0x0
  product record rec1: M.N.AaE6 id 0x3
  product record rec2: M.BBS2 array id 0x6
  product record rec3: I16
  product record rec4: I32
  product record rec5: U32 id 0xF
  product container cont0
  product container cont1
  product container cont2
  product container cont3 id 0x9
}
}
module M {
port P12()
}
module M {
active component C22 {
  product send port productSendOut
  param get port prmGetOut
  command recv port cmdIn
  product request port productRequestOut
  telemetry port tlmOut
  time get port timeGetOut
  text event port textEventOut
  param set port prmSetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  event port eventOut
  product get port productGetOut
  sync product recv port productRecvIn
  telemetry ch6: M.N.AaE6 update on change
  telemetry ch0: A1
  product record rec0: A1
  telemetry ch1: F64
  async input port pi0: M.P12
  guarded input port pi6: [3] M.N.P14
  product container cont0
  output port po3: [6] M.N.P14
  guarded input port pi2: [3] M.N.P14
  event ev0(a0: A1, a1: M.T7) severity warning low format "e {} {}"
  sync input port pi4: [3] M.P12
  import If20
  product record rec4: I16
  product record rec1: string size 8 array
  guarded input port pi5: M.P12
  param prm0: I64 default 1
  telemetry ch7: U64 update on change
  output port po7: [3] M.P13
  telemetry ch4: I8 update on change
  telemetry ch5: bool
  product record rec2: M.T7
  telemetry ch2: M.T7 update on change
  async input port pi8: M.P12
  product container cont1
  product record rec3: K.BBE4 array
  output port po1: [3] M.N.P11
  telemetry ch3: M.T7 update on change
  param prm1: U16 default 1
  product record rec5: K.BBS9
  telemetry ch8: bool update on change
}
}
interface If20 {
  sync input port x5i0: M.N.P14
  guarded input port x5i1: [6] M.P13
  output port x5o2: [2] M.P13
  sync input port x5i3: [2] M.N.P14
  output port x5o4: M.N.P11
  sync input port x5i5: [3] M.N.P11
}
array A1 = [8] F32
module K {
dictionary struct BBS9 { f4: I32, f2: [1] I64, f1: K.BBE4, f5: [2] F64, f3: M.T7, f0: U16 }
}
module M {
module N {
instance i31: M.C25 base id 0x50000 queue size 10 stack size 1024 priority 5
}
}
module M {
type T7 = U16
}
module M {
module N {
active component C24 {
  product request port productRequestOut
  text event port textEventOut
  product send port productSendOut
  event port eventOut
  command reg port cmdRegOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  param get port prmGetOut
  time get port timeGetOut
  command recv port cmdIn
  product get port productGetOut
  sync product recv port productRecvIn
  param set port prmSetOut
  sync command cmd6(a0: M.N.AaE6)
  telemetry ch0: K.BBS9 update on change
  product container cont4
  product container cont22
  guarded command cmd15()
  product container cont19
  event ev7(a0: K.BBE4) severity warning low format "e {}"
  product container cont1
  product container cont30
  product container cont23
  param prm2: U16 default 1
  sync command cmd12()
  sync command cmd27(a0: bool)
  guarded command cmd13(a0: F32)
  product container cont28
  product container cont13
  product record rec2: I32
  product container cont10
  guarded command cmd20(a0: M.T7, a1: K.BBS9)
  telemetry ch7: F64
  product record rec0: U64 array
  sync command cmd7(a0: bool, a1: A1)
  product container cont0
  guarded command cmd8()
  guarded input port pi2: [2] M.P13
  product container cont31
  sync command cmd25()
  telemetry ch3: I8 update on change
  internal port ip0()
  product container cont3
  async command cmd5()
  event ev5(a0: string) severity warning low format "e {}"
  import If20
  internal port ip4(a0: K.BBE4)
  sync command cmd9()
  guarded command cmd3()
  product container cont32
  sync command cmd4(a0: A1)
  sync command cmd18(a0: M.T7, a1: U32)
  event ev1(a0: M.N.AaE6) severity warning low format "e {}"
  param prm3: I16 default 1
  product container cont12
  product container cont21
  guarded command cmd1(a0: I16)
  telemetry ch10: A1 update on change
  product container cont20
  product container cont17
  async command cmd16()
  output port po4: [3] M.P12
  guarded command cmd19(a0: M.T7, a1: M.N.AaE6)
  product container cont2
  async command cmd31()
  internal port ip2(a0: K.BBE4, a1: K.BBE4)
  product container cont26
  async command cmd14(a0: I8)
  product record rec1: I32 array
  telemetry ch9: I32 update on change
  async command cmd26(a0: A1)
  event ev6(a0: U32) severity activity high format "e {}"
  async command cmd24()
  sync command cmd23(a0: K.BBE4)
  async input port pi0: [6] M.P13
  sync command cmd0(a0: M.N.AaE6, a1: M.N.AaE6)
  sync command cmd21(a0: bool)
  product container cont25
  telemetry ch4: U64 update on change
  output port po3: [2] M.P12
  product container cont7
  product container cont5
  internal port ip1(a0: U8)
  param prm5: U16 default 1
  sync command cmd22()
  guarded command cmd10(a0: U64, a1: I8)
  sync command cmd11(a0: I16, a1: K.BBE4)
  param prm4: U64 default 1
  product container cont29
  event ev3() severity diagnostic format "e"
  telemetry ch5: I32 update on change
  internal port ip3()
  guarded command cmd30(a0: M.T7)
  telemetry ch6: U32 update on change
  product container cont8
  event ev0() severity activity high format "e"
  param prm6: I8 default 1
  guarded command cmd28()
  async command cmd17()
  sync command cmd2(a0: A1, a1: K.BBS9)
  product container cont11
  event ev8(a0: U64, a1: A1) severity activity high format "e {} {}"
  output port po5: [3] M.N.P14
  product container cont24
  product container cont15
  product container cont18
  product container cont27
  product record rec3: K.BBS9
  event ev2(a0: K.BBE4) severity warning low format "e {}"
  param prm1: I64 default 1
  product container cont6
  product container cont16
  output port po1: M.P12
  event ev4(a0: F64, a1: M.T7) severity warning low format "e {} {}"
  telemetry ch2: U64
  async command cmd32(a0: M.N.AaE6, a1: M.T7)
  telemetry ch1: U16 update on change
  telemetry ch11: F64 update on change
  param prm0: U16 default 1
  product container cont9
  product container cont14
  sync command cmd29(a0: U8)
  telemetry ch8: I16
}
}
}
module M {
dictionary constant c8 = M.c5 * 2
}
