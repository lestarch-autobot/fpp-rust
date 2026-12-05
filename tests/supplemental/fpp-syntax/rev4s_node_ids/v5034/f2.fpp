module M {
queued component C13 {
  sync product recv port productRecvIn
  command reg port cmdRegOut
  product send port productSendOut
  time get port timeGetOut
  product request port productRequestOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  command recv port cmdIn
  product get port productGetOut
  text event port textEventOut
  event port eventOut
  param set port prmSetOut
  param get port prmGetOut
  output port po0: M.P4
  output port po1: M.P4
  output port po2: [1] M.P4
  sync input port pi3: [2] M.P4
  output port po4: [3] M.P4
  async input port pi5: M.P4
  output port po6: [6] M.P4
  async input port pi7: [3] M.P4
  output port po8: M.P4
  output port po9: M.P4
  output port po10: [1] M.P4
  output port po11: [3] M.P4
  async input port pi12: [2] M.P4
  sync input port pi13: [6] M.P4
  guarded input port pi14: [1] M.P4
  guarded input port pi15: [6] M.P4
  async input port pi16: M.P4
  output port po17: M.P4
  guarded input port pi18: [6] M.P4
  output port po19: [6] M.P4
  output port po20: [6] M.P4
  sync input port pi21: [6] M.P4
  guarded input port pi22: M.P4
  async input port pi23: [3] M.P4
  async input port pi24: [3] M.P4
  output port po25: M.P4
  async input port pi26: [1] M.P4
  output port po27: [2] M.P4
  guarded input port pi28: M.P4
  output port po29: [3] M.P4
  guarded input port pi30: M.P4
  output port po31: M.P4
  sync input port pi32: M.P4
  guarded input port pi33: M.P4
  telemetry ch0: F32 update on change
  telemetry ch1: U32 update on change
  telemetry ch2: I32 update on change
  telemetry ch3: bool
  telemetry ch4: F64 id 0xC
  telemetry ch5: M.N.T1 id 0xF update on change
  telemetry ch6: U8 update on change
  telemetry ch7: U64 id 0x15
  telemetry ch8: M.N.S3 id 0x18
  telemetry ch9: M.T2 id 0x1B update on change
  telemetry ch10: M.N.S3 id 0x1E
  telemetry ch11: I16
  telemetry ch12: string size 39 update on change
  telemetry ch13: M.N.S3 id 0x27
  telemetry ch14: I32 update on change
  telemetry ch15: M.N.S3
  telemetry ch16: I32 update on change
  telemetry ch17: U8 id 0x33 update on change
  telemetry ch18: M.T2 update on change
  telemetry ch19: M.N.T1 id 0x39
  telemetry ch20: M.N.T1 id 0x3C
  telemetry ch21: U8
  telemetry ch22: I16
  telemetry ch23: M.T2 id 0x45
  telemetry ch24: M.N.S3 update on change
  telemetry ch25: M.N.S3 id 0x4B update on change
  telemetry ch26: string size 38 id 0x4E update on change
  telemetry ch27: F64 update on change
  telemetry ch28: M.N.T1 id 0x54
  telemetry ch29: M.N.T1 id 0x57
  telemetry ch30: U16
  telemetry ch31: I16
  telemetry ch32: U8 update on change
  event ev0(a0: U32, a1: U64) severity warning low id 0x0 format "e {} {}"
  event ev1() severity activity high format "e"
  event ev2(a0: M.N.S3, a1: M.T2) severity warning low id 0x6 format "e {} {}"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4() severity warning low id 0xC format "e"
  event ev5() severity activity high id 0xF format "e"
  event ev6(a0: F64, a1: M.N.S3) severity warning low format "e {} {}"
  event ev7(a0: string size 24) severity diagnostic id 0x15 format "e {}"
  event ev8(a0: M.N.S3, a1: I64) severity activity high id 0x18 format "e {} {}"
  async command cmd0(a0: M.N.S3)
  async command cmd1(a0: U64, a1: F64)
  sync command cmd2(a0: M.N.T1, a1: string size 27)
  guarded command cmd3(a0: F64, a1: M.N.T1)
  async command cmd4(a0: M.T2, a1: U16)
  sync command cmd5(a0: I16, a1: U16)
  async command cmd6()
  async command cmd7()
  guarded command cmd8()
  async command cmd9(a0: M.N.T1)
  guarded command cmd10(a0: M.T2, a1: U8)
  guarded command cmd11(a0: M.T2)
  guarded command cmd12(a0: M.N.S3, a1: F64)
  async command cmd13(a0: M.N.S3)
  async command cmd14(a0: M.N.S3, a1: U32)
  async command cmd15()
  guarded command cmd16(a0: M.T2, a1: string)
  sync command cmd17(a0: M.T2, a1: string size 3)
  sync command cmd18(a0: M.T2, a1: M.T2)
  sync command cmd19(a0: M.N.S3, a1: M.N.T1)
  async command cmd20(a0: M.N.S3)
  guarded command cmd21(a0: M.T2)
  async command cmd22(a0: M.N.T1)
  guarded command cmd23(a0: I16, a1: M.N.T1)
  sync command cmd24()
  guarded command cmd25(a0: U8)
  sync command cmd26()
  sync command cmd27(a0: I32)
  guarded command cmd28(a0: M.T2, a1: M.N.T1)
  guarded command cmd29(a0: M.T2, a1: M.N.T1)
  guarded command cmd30(a0: U16)
  async command cmd31()
  async command cmd32()
  param prm0: U8 default 1
  param prm1: F32 default 1
  param prm2: U64 default 1 id 0x6
  param prm3: U32 default 1
  param prm4: U64 default 1
  param prm5: I8 default 1 id 0xF
  param prm6: I32 default 1
  param prm7: I8 default 1 id 0x15
  param prm8: I16 default 1 id 0x18
  product record rec0: M.N.T1
  product record rec1: I16
  product record rec2: M.T2 array
  product record rec3: U64 id 0x9
  product record rec4: I8 id 0xC
  product record rec5: I16 id 0xF
  product record rec6: U8 id 0x12
  product record rec7: M.N.T1
  product record rec8: M.N.S3 array
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14
  product container cont15 id 0x2D
  product container cont16
  state machine instance smi0: M.BBSM8
  state machine instance smi1: M.SM7
  state machine instance smi2: M.BBSM5
  state machine instance smi3: M.SM6
  state machine instance smi4: M.SM7
  state machine instance smi5: M.BBSM8
}
}
module M {
state machine SM6 {
  action a0
  action a1
  guard g0
  guard g1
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
  initial enter S0
  choice C0 { if g1 enter C1 else do { a1, a0 } enter C6 }
  choice C1 { if g1 enter C2 else do { a0, a1 } enter S2 }
  choice C2 { if g0 do { a0, a1 } enter C3 else enter S4 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 do { a0 } enter C5 else enter S0 }
  choice C5 { if g1 enter C6 else enter C6 }
  choice C6 { if g1 enter C7 else do { a1, a1 } enter S3 }
  choice C7 { if g0 do { a0 } enter C8 else do { a1 } enter C8 }
  choice C8 { if g1 enter S0 else do { a1, a0 } enter S1 }
  state S0 { on s8 enter S1
    on s10 if g0 enter C0
    on s6 do { a1 }
    on s4 enter C8
    on s7 enter C2
    on s1 enter C2 }
  state S1 { on s5 enter S2
    on s8 do { a1 }
    on s10 if g0 enter C1
    on s4 do { a0, a0 } enter S3 }
  state S2 { on s1 enter S3
    on s2 if g1 enter S1
    on s3 if g1 enter C5 }
  state S3 { on s9 enter S4
    on s8 if g0 enter C1
    on s6 enter C8
    on s1 do { a1 } enter S4
    on s7 do { a1 } }
  state S4 { on s2 enter C0 }
}
}
