module M {
dictionary type T2 = I32
}
module M {
module N {
constant c4 = [0, 1, 2, 3, 4]
}
}
module M {
dictionary array A5 = [6] M.BBA1
}
module K {
port P7(a0: M.T2)
}
module M {
module N {
interface If9 {
  sync input port x0i0: [2] K.P7
  sync input port x0i1: K.AaP6
  guarded input port x0i2: [6] K.AaP6
  output port x0o3: [6] K.AaP6
  output port x0o4: [2] K.P7
  output port x0o5: [3] K.P7
  sync input port x0i6: [6] K.AaP6
  output port x0o7: K.AaP6
  sync input port x0i8: [3] K.P7
  sync input port x0i9: K.P7
  output port x0o10: K.P7
  sync input port x0i11: [3] K.P7
  sync input port x0i12: [1] K.P7
  output port x0o13: [2] K.AaP6
  sync input port x0i14: [3] K.AaP6
  guarded input port x0i15: K.P7
  sync input port x0i16: K.P7
  guarded input port x0i17: [2] K.P7
  output port x0o18: [3] K.AaP6
  guarded input port x0i19: [3] K.AaP6
  output port x0o20: K.AaP6
  guarded input port x0i21: [3] K.AaP6
  sync input port x0i22: K.AaP6
  guarded input port x0i23: [2] K.AaP6
  output port x0o24: [6] K.AaP6
  sync input port x0i25: K.AaP6
  sync input port x0i26: [3] K.AaP6
  output port x0o27: [6] K.P7
  sync input port x0i28: [2] K.AaP6
  output port x0o29: [2] K.AaP6
  sync input port x0i30: [1] K.AaP6
  sync input port x0i31: [2] K.AaP6
  output port x0o32: K.AaP6
  output port x0o33: K.P7
}
}
}
module M {
module N {
interface If10 {
  output port x1o0: [3] K.AaP6
  output port x1o1: [3] K.AaP6
  sync input port x1i2: [3] K.P7
  output port x1o3: [6] K.AaP6
  output port x1o4: K.AaP6
  guarded input port x1i5: [6] K.AaP6
  output port x1o6: [2] K.P7
  sync input port x1i7: [6] K.P7
  output port x1o8: K.AaP6
  import M.N.If9
}
}
}
module M {
active component C11 {
  text event port textEventOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  product get port productGetOut
  param get port prmGetOut
  command recv port cmdIn
  event port eventOut
  param set port prmSetOut
  product request port productRequestOut
  time get port timeGetOut
  product send port productSendOut
  output port po0: K.AaP6
  output port po1: [3] K.P7
  async command NOP
  telemetry ch0: M.T2 update on change
  telemetry ch1: U64 id 0x3
  telemetry ch2: I64
  telemetry ch3: F32 id 0x9
  telemetry ch4: M.A5 id 0xC update on change
  telemetry ch5: U16 id 0xF update on change
  telemetry ch6: M.BBA1 id 0x12 update on change
  telemetry ch7: I8 id 0x15 update on change
  telemetry ch8: M.A3 id 0x18
  event ev0(a0: M.T2) severity diagnostic format "e {}"
  event ev1() severity activity high format "e"
  event ev2(a0: M.T2) severity activity high id 0x6 format "e {}"
  event ev3(a0: I8, a1: I8) severity diagnostic id 0x9 format "e {} {}"
  event ev4(a0: M.A3, a1: M.A5) severity activity high format "e {} {}"
  event ev5(a0: I16, a1: U16) severity diagnostic format "e {} {}"
  event ev6(a0: U16, a1: M.T2) severity warning low id 0x12 format "e {} {}"
  event ev7() severity diagnostic format "e"
  event ev8(a0: M.A3) severity warning low id 0x18 format "e {}"
  sync command cmd0()
  async command cmd1()
  sync command cmd2()
  sync command cmd3()
  sync command cmd4()
  guarded command cmd5(a0: M.T2, a1: F64)
  async command cmd6(a0: M.A3, a1: M.A3)
  sync command cmd7(a0: I8)
  async command cmd8(a0: M.A5, a1: U8)
  param prm0: I64 default 1 id 0x0
  param prm1: I64 default 1
  param prm2: U64 default 1 id 0x6
  param prm3: U8 default 1
  param prm4: I32 default 1
  param prm5: I16 default 1
  param prm6: U32 default 1
  param prm7: U32 default 1
  param prm8: I8 default 1 id 0x18
  product record rec0: I8 array id 0x0
  product record rec1: M.A3 id 0x3
  product record rec2: M.A3
  product record rec3: M.A3 array
  product record rec4: F32 id 0xC
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  state machine instance smi0: M.SM8
  state machine instance smi1: M.SM8
}
}
queued component C12 {
  event port eventOut
  param set port prmSetOut
  product get port productGetOut
  product request port productRequestOut
  telemetry port tlmOut
  text event port textEventOut
  command reg port cmdRegOut
  param get port prmGetOut
  product send port productSendOut
  time get port timeGetOut
  sync product recv port productRecvIn
  command recv port cmdIn
  command resp port cmdResponseOut
  output port po0: [6] K.AaP6
  output port po1: [6] K.AaP6
  output port po2: [6] K.P7
  async input port pi3: K.AaP6
  guarded input port pi4: K.P7
  output port po5: K.P7
  async input port pi6: [3] K.P7
  async input port pi7: [6] K.AaP6
  guarded input port pi8: K.P7
  import M.N.If9
  telemetry ch0: M.BBA1 update on change
  telemetry ch1: U64
  telemetry ch2: U8 id 0x6 update on change
  event ev0(a0: M.T2) severity activity high id 0x0 format "e {}"
  event ev1() severity warning low id 0x3 format "e"
  event ev2() severity diagnostic format "e"
  event ev3(a0: U64) severity activity high id 0x9 format "e {}"
  event ev4() severity diagnostic id 0xC format "e"
  event ev5(a0: M.BBA1, a1: M.A3) severity diagnostic format "e {} {}"
  event ev6() severity activity high format "e"
  event ev7() severity warning low format "e"
  event ev8(a0: M.BBA1, a1: I32) severity diagnostic id 0x18 format "e {} {}"
  event ev9() severity diagnostic id 0x1B format "e"
  event ev10() severity warning low id 0x1E format "e"
  event ev11(a0: I16) severity diagnostic id 0x21 format "e {}"
  event ev12(a0: M.T2, a1: M.A5) severity diagnostic format "e {} {}"
  event ev13(a0: F32) severity warning low format "e {}"
  event ev14(a0: I16) severity warning low format "e {}"
  event ev15() severity diagnostic id 0x2D format "e"
  event ev16(a0: U8, a1: M.T2) severity diagnostic id 0x30 format "e {} {}"
  event ev17(a0: M.T2, a1: M.BBA1) severity warning low format "e {} {}"
  event ev18(a0: F64) severity activity high id 0x36 format "e {}"
  event ev19() severity warning low id 0x39 format "e"
  event ev20() severity diagnostic format "e"
  event ev21(a0: U16, a1: I64) severity warning low id 0x3F format "e {} {}"
  event ev22() severity warning low id 0x42 format "e"
  event ev23(a0: I8, a1: M.A5) severity warning low format "e {} {}"
  event ev24(a0: F64, a1: M.T2) severity warning low format "e {} {}"
  event ev25(a0: M.A5) severity diagnostic id 0x4B format "e {}"
  event ev26(a0: M.T2, a1: M.A5) severity diagnostic id 0x4E format "e {} {}"
  event ev27(a0: M.A3) severity diagnostic id 0x51 format "e {}"
  event ev28(a0: U16) severity warning low format "e {}"
  event ev29() severity warning low id 0x57 format "e"
  event ev30(a0: U8, a1: M.A3) severity activity high id 0x5A format "e {} {}"
  event ev31(a0: M.T2) severity activity high id 0x5D format "e {}"
  event ev32() severity warning low id 0x60 format "e"
  event ev33(a0: F32, a1: M.A5) severity warning low id 0x63 format "e {} {}"
  guarded command cmd0(a0: M.T2)
  sync command cmd1(a0: M.A5)
  guarded command cmd2(a0: F64, a1: M.T2)
  guarded command cmd3(a0: I32, a1: M.A5)
  guarded command cmd4(a0: M.A3)
  async command cmd5()
  sync command cmd6(a0: U16, a1: M.T2)
  guarded command cmd7(a0: I64, a1: I32)
  async command cmd8(a0: M.T2)
  param prm0: I32 default 1 id 0x0
  param prm1: U8 default 1 id 0x3
  param prm2: I8 default 1 id 0x6
  param prm3: F64 default 1 id 0x9
  param prm4: U32 default 1
  param prm5: I8 default 1
  param prm6: U16 default 1 id 0x12
  param prm7: I32 default 1
  param prm8: U64 default 1
  param prm9: U32 default 1 id 0x1B
  param prm10: I16 default 1 id 0x1E
  param prm11: U32 default 1
  product record rec0: M.A3 id 0x0
  product record rec1: M.A5 array
  product record rec2: M.T2
  product record rec3: U64 id 0x9
  product record rec4: M.BBA1 id 0xC
  product record rec5: M.BBA1 array id 0xF
  product record rec6: bool array
  product record rec7: F64 id 0x15
  product record rec8: bool array
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
}
module M {
passive component C14 {
  telemetry port tlmOut
  param get port prmGetOut
  command resp port cmdResponseOut
  param set port prmSetOut
  text event port textEventOut
  product request port productRequestOut
  command reg port cmdRegOut
  event port eventOut
  sync product recv port productRecvIn
  time get port timeGetOut
  command recv port cmdIn
  product get port productGetOut
  product send port productSendOut
  guarded input port pi0: [2] K.P7
  output port po1: [2] K.AaP6
  sync input port pi2: K.P7
  sync input port pi3: [6] K.AaP6
  output port po4: [2] K.AaP6
  output port po5: [3] K.AaP6
  output port po6: [6] K.AaP6
  guarded input port pi7: K.P7
  guarded input port pi8: K.P7
  import M.N.If9
  telemetry ch0: U8 id 0x0
  telemetry ch1: U64
  telemetry ch2: I64
  telemetry ch3: U8 id 0x9 update on change
  event ev0(a0: bool) severity warning low id 0x0 format "e {}"
  event ev1() severity activity high id 0x3 format "e"
  event ev2(a0: I64, a1: M.A3) severity diagnostic id 0x6 format "e {} {}"
  event ev3(a0: F32) severity diagnostic id 0x9 format "e {}"
  event ev4(a0: M.A5, a1: M.T2) severity diagnostic id 0xC format "e {} {}"
  event ev5(a0: I16) severity warning low id 0xF format "e {}"
  event ev6(a0: I16) severity warning low id 0x12 format "e {}"
  event ev7(a0: M.A5, a1: M.T2) severity warning low format "e {} {}"
  event ev8(a0: U16, a1: I64) severity warning low format "e {} {}"
  guarded command cmd0()
  guarded command cmd1(a0: U32)
  sync command cmd2()
  sync command cmd3()
  sync command cmd4()
  guarded command cmd5()
  sync command cmd6(a0: M.BBA1, a1: M.A3)
  sync command cmd7()
  sync command cmd8()
  param prm0: I16 default 1
  param prm1: I64 default 1
  param prm2: I64 default 1
  param prm3: U64 default 1 id 0x9
  param prm4: F64 default 1 id 0xC
  param prm5: U64 default 1
  param prm6: U8 default 1
  param prm7: I32 default 1 id 0x15
  param prm8: F32 default 1 id 0x18
  product record rec0: bool array
  product record rec1: M.A3
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
}
}
module M {
instance i16: C13 base id 0x10000 queue size 10 stack size 1024 priority 5
}
instance i18: M.C14 base id 0x30000
