module M {
array BBA1 = [2] I32
}
module K {
port AaP6(a0: F64, ref a1: M.BBA1)
}
module M {
state machine SM8 {
  action a0
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  signal s7
  signal s8
  signal s9
  signal s10
  signal s11
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  initial enter S0
  choice C0 { if g0 enter C1 else enter C1 }
  choice C1 { if g0 do { a0 } enter C2 else enter C7 }
  choice C2 { if g0 enter C3 else do { a0 } enter S6 }
  choice C3 { if g0 enter C4 else enter C5 }
  choice C4 { if g0 enter C5 else enter C5 }
  choice C5 { if g0 enter C6 else enter S8 }
  choice C6 { if g0 enter C7 else do { a0 } enter C8 }
  choice C7 { if g0 enter C8 else do { a0 } enter C8 }
  choice C8 { if g0 enter S0 else enter S8 }
  state S0 { on s10 enter S1
    on s13 do { a0 }
    on s7 if g0 enter C6 }
  state S1 { on s1 enter S2
    on s16 enter S8 }
  state S2 { on s1 enter S3
    on s8 enter S5
    on s6 do { a0, a0 } enter S6
    on s13 do { a0 } }
  state S3 { on s6 enter S4
    on s9 do { a0 } }
  state S4 { on s5 enter S5
    on s14 if g0 enter C0
    on s7 if g0 enter S6
    on s2 if g0 do { a0 } enter S2
    on s9 do { a0 } }
  state S5 { on s2 do { a0, a0 } enter S6 }
  state S6 { on s13 enter S7
    on s0 do { a0 } }
  state S7 { on s3 do { a0, a0 } enter S8
    on s5 enter S8 }
  state S8 { on s3 enter C0
    on s7 do { a0, a0 } enter S5
    on s1 if g0 enter S2
    on s15 if g0 do { a0 } enter S7
    on s8 do { a0 } enter C0 }
}
}
active component C13 {
  telemetry port tlmOut
  event port eventOut
  command reg port cmdRegOut
  param get port prmGetOut
  product send port productSendOut
  time get port timeGetOut
  command recv port cmdIn
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  product get port productGetOut
  text event port textEventOut
  product request port productRequestOut
  param set port prmSetOut
  async input port pi0: [3] K.P7
  guarded input port pi1: K.P7
  output port po2: K.AaP6
  async input port pi3: K.P7
  guarded input port pi4: [3] K.AaP6
  output port po5: [2] K.AaP6
  output port po6: K.AaP6
  sync input port pi7: [6] K.P7
  sync input port pi8: [6] K.P7
  import M.N.If9
  telemetry ch0: M.BBA1 id 0x0 update on change
  telemetry ch1: U64
  telemetry ch2: M.BBA1 id 0x6 update on change
  telemetry ch3: M.T2 id 0x9
  telemetry ch4: I16 id 0xC update on change
  telemetry ch5: M.T2 id 0xF update on change
  telemetry ch6: M.T2
  telemetry ch7: M.A5 update on change
  telemetry ch8: I64 id 0x18
  telemetry ch9: U32 id 0x1B
  telemetry ch10: U64
  telemetry ch11: I16
  event ev0(a0: M.BBA1, a1: M.BBA1) severity activity high id 0x0 format "e {} {}"
  event ev1(a0: I16) severity diagnostic format "e {}"
  event ev2(a0: M.BBA1, a1: U32) severity diagnostic format "e {} {}"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4() severity activity high id 0xC format "e"
  event ev5() severity warning low id 0xF format "e"
  event ev6() severity diagnostic id 0x12 format "e"
  event ev7(a0: M.T2, a1: M.BBA1) severity warning low id 0x15 format "e {} {}"
  event ev8(a0: F32, a1: M.A5) severity warning low format "e {} {}"
  async command cmd0(a0: M.A3, a1: I32)
  sync command cmd1(a0: M.A3, a1: string)
  guarded command cmd2(a0: M.T2)
  guarded command cmd3(a0: M.BBA1)
  param prm0: U32 default 1
  param prm1: I16 default 1
  param prm2: I16 default 1
  param prm3: F64 default 1
  param prm4: I16 default 1
  product record rec0: F64
  product record rec1: F32 id 0x3
  product record rec2: M.A3 id 0x6
  product record rec3: M.A3 id 0x9
  product record rec4: M.BBA1
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8
  internal port ip0(a0: M.A5)
}
module M {
active component C15 {
  command recv port cmdIn
  product send port productSendOut
  param get port prmGetOut
  command resp port cmdResponseOut
  text event port textEventOut
  event port eventOut
  product get port productGetOut
  param set port prmSetOut
  sync product recv port productRecvIn
  time get port timeGetOut
  command reg port cmdRegOut
  telemetry port tlmOut
  product request port productRequestOut
  output port po0: [2] K.P7
  guarded input port pi1: [6] K.P7
  sync input port pi2: K.AaP6
  guarded input port pi3: [3] K.P7
  output port po4: [6] K.AaP6
  sync input port pi5: K.AaP6
  output port po6: [6] K.P7
  output port po7: [6] K.P7
  async input port pi8: [6] K.AaP6
  telemetry ch0: U16 update on change
  telemetry ch1: U64 id 0x3 update on change
  telemetry ch2: M.T2
  telemetry ch3: F32 id 0x9 update on change
  telemetry ch4: M.A3 id 0xC
  telemetry ch5: U8
  telemetry ch6: U16 id 0x12 update on change
  telemetry ch7: F64 id 0x15
  telemetry ch8: I64 id 0x18
  event ev0(a0: I32, a1: I64) severity warning low id 0x0 format "e {} {}"
  event ev1(a0: I16) severity activity high id 0x3 format "e {}"
  event ev2(a0: M.A3) severity warning low format "e {}"
  event ev3(a0: M.A5, a1: I32) severity diagnostic format "e {} {}"
  event ev4(a0: M.A5, a1: I32) severity warning low id 0xC format "e {} {}"
  event ev5(a0: U64, a1: M.A5) severity diagnostic format "e {} {}"
  event ev6(a0: U32, a1: F32) severity diagnostic format "e {} {}"
  event ev7(a0: I8) severity diagnostic format "e {}"
  event ev8(a0: F64, a1: bool) severity activity high id 0x18 format "e {} {}"
  sync command cmd0()
  async command cmd1(a0: U64)
  sync command cmd2()
  guarded command cmd3(a0: U16, a1: bool)
  guarded command cmd4(a0: M.BBA1, a1: I8)
  async command cmd5(a0: M.BBA1, a1: M.A3)
  sync command cmd6()
  guarded command cmd7(a0: I32, a1: I64)
  guarded command cmd8(a0: M.T2, a1: M.T2)
  sync command cmd9(a0: bool)
  guarded command cmd10(a0: F32)
  async command cmd11(a0: M.A3, a1: M.T2)
  sync command cmd12(a0: M.T2)
  sync command cmd13(a0: I64, a1: M.T2)
  guarded command cmd14(a0: M.BBA1, a1: M.A5)
  sync command cmd15(a0: M.T2)
  async command cmd16(a0: M.T2)
  sync command cmd17()
  async command cmd18()
  guarded command cmd19(a0: U8)
  guarded command cmd20()
  async command cmd21(a0: M.A3)
  sync command cmd22()
  guarded command cmd23(a0: U32, a1: I64)
  sync command cmd24(a0: M.A5)
  async command cmd25()
  sync command cmd26()
  sync command cmd27(a0: F64)
  guarded command cmd28()
  guarded command cmd29(a0: M.A5)
  async command cmd30(a0: F64, a1: U8)
  async command cmd31()
  async command cmd32(a0: M.A3, a1: M.A5)
  param prm0: U8 default 1 id 0x0
  param prm1: U32 default 1 id 0x3
  param prm2: I8 default 1
  param prm3: I64 default 1
  param prm4: U8 default 1 id 0xC
  param prm5: U32 default 1 id 0xF
  param prm6: F32 default 1 id 0x12
  param prm7: I8 default 1 id 0x15
  param prm8: U64 default 1 id 0x18
  product record rec0: M.A3 id 0x0
  product record rec1: M.BBA1
  product record rec2: I16
  product record rec3: I32 id 0x9
  product record rec4: F64
  product record rec5: I32 array
  product record rec6: bool id 0x12
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7
  product container cont8
  internal port ip0(a0: U16)
  internal port ip1(a0: F64, a1: M.A5)
  internal port ip2(a0: M.A3, a1: U16)
  internal port ip3(a0: I16, a1: U16)
  internal port ip4()
  internal port ip5(a0: I32, a1: M.BBA1)
  internal port ip6(a0: U8)
  internal port ip7(a0: M.A3)
  internal port ip8(a0: U32)
  state machine instance smi0: M.SM8
  state machine instance smi1: M.SM8
  state machine instance smi2: M.SM8
  state machine instance smi3: M.SM8
  state machine instance smi4: M.SM8
  state machine instance smi5: M.SM8
  state machine instance smi6: M.SM8
  state machine instance smi7: M.SM8
  state machine instance smi8: M.SM8
}
}
