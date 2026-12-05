module M {
dictionary array AaA9 = [6] bool
}
module M {
enum E12: U8 { K0, K1 }
}
module M {
instance i33: C27 base id 0x40000 queue size 10 stack size 1024 priority 5
}
module M {
instance i38: M.AaC26 base id 0x90000 queue size 10 stack size 1024 priority 5
}
module M {
struct AaS8 { f0: I16, f1: F32, f3: F32, f2: [1] K.S3, f4: I64 }
}
queued component C29 {
  telemetry port tlmOut
  param get port prmGetOut
  product get port productGetOut
  command recv port cmdIn
  text event port textEventOut
  product send port productSendOut
  event port eventOut
  command resp port cmdResponseOut
  time get port timeGetOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  param set port prmSetOut
  product request port productRequestOut
  event ev3(a0: M.N.A6, a1: K.S3) severity activity high format "e {} {}"
  product record rec1: string size 29
  event ev33(a0: string size 38) severity warning low format "e {}"
  internal port ip8(a0: I16)
  product container cont18
  telemetry ch0: I16
  event ev6() severity warning low format "e"
  product container cont24
  event ev5(a0: U32) severity diagnostic format "e {}"
  product container cont4
  async input port pi3: [6] K.AaP17
  async command cmd26(a0: I32)
  event ev16(a0: I32) severity diagnostic format "e {}"
  async command cmd28()
  event ev27(a0: F32, a1: M.N.A2) severity warning low format "e {} {}"
  product container cont19
  sync command cmd2(a0: F32)
  product record rec0: I64
  output port po2: M.P13
  event ev31(a0: M.N.A6) severity warning low format "e {}"
  internal port ip4()
  output port po21: [6] M.P13
  telemetry ch3: I8 update on change
  event ev10() severity activity high format "e"
  param prm0: U32 default 1
  telemetry ch12: I8
  product container cont8
  guarded command cmd21(a0: I16, a1: M.N.S1)
  sync input port pi18: [2] M.N.P14
  telemetry ch14: K.S3
  event ev22() severity warning low format "e"
  sync command cmd30(a0: M.N.A6, a1: M.AaS8)
  internal port ip0(a0: M.N.S1)
  output port po17: M.P13
  telemetry ch27: K.S3
  product container cont12
  internal port ip5()
  guarded input port pi15: [6] M.N.P14
  product container cont31
  telemetry ch19: I64 update on change
  product container cont32
  internal port ip1(a0: M.N.A6, a1: U8)
  telemetry ch17: string
  output port po13: M.N.P14
  sync input port pi31: [2] M.P13
  async input port pi11: [1] M.N.P14
  event ev14(a0: K.S3) severity diagnostic format "e {}"
  sync input port pi14: [2] M.N.P14
  telemetry ch4: U64 update on change
  product container cont7
  event ev13() severity diagnostic format "e"
  telemetry ch1: U32 update on change
  telemetry ch11: K.S3
  async command cmd12()
  sync input port pi16: [2] M.N.P14
  telemetry ch5: F64
  telemetry ch33: I32
  event ev26(a0: M.AaS8) severity activity high format "e {}"
  guarded input port pi20: [2] M.N.P14
  sync command cmd6()
  telemetry ch26: I32
  async input port pi6: [6] M.P13
  guarded command cmd9()
  output port po8: [2] M.P16
  event ev23(a0: I8, a1: I32) severity activity high format "e {} {}"
  guarded command cmd23(a0: K.E4, a1: M.S11)
  product container cont11
  async command cmd0(a0: K.E4, a1: E5)
  output port po28: [3] M.N.P14
  event ev15() severity warning low format "e"
  async command cmd7(a0: I32)
  event ev17() severity activity high format "e"
  product container cont25
  sync command cmd20()
  event ev11(a0: M.N.A6, a1: M.S11) severity diagnostic format "e {} {}"
  telemetry ch16: U32
  event ev8() severity warning low format "e"
  product container cont5
  telemetry ch31: I16 update on change
  async command cmd1(a0: I16)
  async command cmd16(a0: M.S11, a1: M.S11)
  sync command cmd18()
  event ev18(a0: I64, a1: M.AaA9) severity activity high format "e {} {}"
  state machine instance smi1: M.N.SM18
  telemetry ch15: I8 update on change
  telemetry ch18: I64 update on change
  product container cont14
  output port po23: M.N.P15
  event ev12(a0: E5, a1: K.S3) severity diagnostic format "e {} {}"
  telemetry ch32: M.N.S1
  async input port pi24: [6] M.P13
  sync command cmd19()
  guarded command cmd17(a0: M.N.A2)
  product container cont15
  event ev29(a0: bool) severity diagnostic format "e {}"
  output port po9: [1] M.P13
  guarded command cmd5()
  event ev0(a0: M.N.S1, a1: M.N.A6) severity activity high format "e {} {}"
  product container cont10
  async command cmd14(a0: U64, a1: M.N.A2)
  product container cont29
  sync input port pi12: [2] M.P16
  product container cont16
  product container cont0
  async command cmd13(a0: M.N.A6, a1: K.E4)
  output port po19: [3] M.P16
  async input port pi4: M.P13
  event ev21() severity activity high format "e"
  event ev24() severity diagnostic format "e"
  guarded input port pi32: [2] K.AaP17
  product container cont6
  output port po33: [2] K.AaP17
  product container cont28
  telemetry ch29: M.N.S1 update on change
  product container cont26
  sync command cmd31(a0: U8)
  guarded command cmd11(a0: M.AaA9)
  output port po5: M.P13
  telemetry ch28: M.N.A2
  product container cont1
  internal port ip7(a0: U32)
  sync input port pi1: [2] M.N.P14
  event ev1(a0: U16, a1: U32) severity activity high format "e {} {}"
  telemetry ch21: F32 update on change
  output port po0: K.AaP17
  event ev7(a0: I8) severity diagnostic format "e {}"
  telemetry ch13: U32 update on change
  product container cont17
  async input port pi27: [3] K.AaP17
  sync command cmd22()
  telemetry ch24: M.S11
  guarded command cmd29(a0: U32, a1: I16)
  telemetry ch2: I32 update on change
  product container cont13
  event ev19() severity diagnostic format "e"
  sync command cmd3(a0: U8)
  telemetry ch25: U8 update on change
  event ev25(a0: I64) severity activity high format "e {}"
  guarded command cmd15(a0: M.AaA9, a1: M.N.A2)
  product container cont33
  product container cont9
  telemetry ch23: M.E12 update on change
  product container cont20
  event ev32(a0: M.N.A2) severity diagnostic format "e {}"
  telemetry ch22: U32
  internal port ip2()
  product container cont27
  event ev2(a0: M.AaS8, a1: I8) severity diagnostic format "e {} {}"
  guarded input port pi30: [1] M.N.P15
  state machine instance smi0: M.N.SM18
  product container cont30
  telemetry ch10: K.E4
  guarded input port pi22: [3] M.N.P15
  async command cmd4(a0: bool, a1: K.S3)
  event ev30(a0: M.E12, a1: I16) severity activity high format "e {} {}"
  sync input port pi29: M.P13
  internal port ip3()
  guarded command cmd10(a0: M.AaA9, a1: I64)
  telemetry ch30: M.AaS8 update on change
  guarded command cmd25(a0: K.E4)
  guarded command cmd24(a0: string size 19)
  product container cont22
  event ev28() severity diagnostic format "e"
  guarded input port pi25: [1] M.P13
  product record rec2: M.N.A2
  telemetry ch9: F64 update on change
  event ev4(a0: K.E4) severity activity high format "e {}"
  telemetry ch7: U16 update on change
  telemetry ch8: I64
  telemetry ch6: M.N.A6 update on change
  product container cont21
  output port po26: M.N.P15
  product container cont2
  event ev20() severity diagnostic format "e"
  param prm1: I16 default 1
  product container cont3
  internal port ip6()
  product container cont23
  sync command cmd32()
  guarded command cmd27(a0: F32, a1: bool)
  sync command cmd8(a0: K.S3, a1: F64)
  output port po7: [2] K.AaP17
  event ev9(a0: I64, a1: M.S11) severity activity high format "e {} {}"
  output port po10: [3] M.P13
  sync command cmd33(a0: F64)
  telemetry ch20: M.N.A6
}
instance BBi37: M.C28 base id 0x80000
