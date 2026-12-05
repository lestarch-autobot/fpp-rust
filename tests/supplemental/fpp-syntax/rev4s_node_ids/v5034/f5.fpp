module M {
instance i14: M.C12 base id 0x10000
}
module M {
port P4()
}
module M {
state machine BBSM5 {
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
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  signal s17
  signal s18
  signal s19
  signal s20
  signal s21
  signal s22
  signal s23
  signal s24
  signal s25
  signal s26
  signal s27
  signal s28
  signal s29
  signal s30
  signal s31
  signal s32
  initial enter S0
  state S0 { on s22 enter S1
    on s31 enter S6
    on s20 enter S7
    on s29 enter S1
    on s24 enter S14
    on s32 enter S15 }
  state S1 { on s1 enter S2
    on s32 enter S1
    initial enter Sub1
    state Sub1 }
  state S2 { on s30 enter S3
    on s9 if g1 enter S3
    on s5 enter S1
    initial enter Sub2
    state Sub2 }
  state S3 { on s3 enter S4
    on s21 enter S0
    on s13 enter S14 }
  state S4 { on s19 enter S5
    on s17 enter S15
    on s27 enter S6
    on s24 enter S15
    initial enter Sub4
    state Sub4 }
  state S5 { on s31 enter S6
    on s16 if g0 enter S14
    on s6 if g0 enter S5 }
  state S6 { on s13 enter S7
    on s19 if g1 enter S9
    on s4 enter S15
    on s10 enter S13
    on s23 enter S9 }
  state S7 { on s25 enter S8 }
  state S8 { on s16 enter S9
    on s2 enter S9 }
  state S9 { on s13 enter S10
    on s11 enter S3
    on s28 enter S0
    on s31 enter S10 }
  state S10 { on s18 enter S11
    on s2 enter S2
    on s11 if g1 enter S11
    on s32 enter S4
    on s21 enter S11 }
  state S11 { on s13 enter S12
    on s10 if g0 enter S5
    on s31 if g1 enter S10
    on s18 enter S2 }
  state S12 { on s12 enter S13
    on s27 enter S6
    on s10 enter S10 }
  state S13 { on s4 enter S14
    on s14 enter S5
    on s31 if g1 enter S11
    on s30 enter S8
    on s23 enter S16 }
  state S14 { on s15 enter S15
    on s8 enter S3
    on s3 enter S5
    on s18 enter S14
    on s19 enter S1
    on s17 enter S3 }
  state S15 { on s25 enter S16
    on s20 if g0 enter S12 }
  state S16 { on s19 enter S12 }
}
}
module M {
state machine BBSM8 {
  action a0
  action a1
  action a2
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
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  initial enter S0
  choice C0 { if g1 do { a0 } enter S0 else enter S6 }
  state S0 { on s3 enter S1
    on s16 do { a1, a1 } enter C0 }
  state S1 { on s0 enter S2
    on s2 do { a0 } }
  state S2 { on s11 enter S3
    on s13 do { a2, a2 } enter C0
    on s8 do { a2, a2 } enter S6
    on s7 do { a2, a1 } enter S0
    on s5 if g1 do { a2, a1 } enter S4
    on s0 if g1 enter S1 }
  state S3 { on s16 enter S4
    on s6 if g0 enter S1
    on s2 enter S6
    on s10 enter S2
    on s11 do { a2 } }
  state S4 { on s9 do { a0, a0 } enter S5 }
  state S5 { on s3 enter S6
    on s15 enter S2 }
  state S6 { on s3 do { a1, a2 } enter C0 }
}
}
module M {
passive component C12 {
  command recv port cmdIn
  product request port productRequestOut
  time get port timeGetOut
  text event port textEventOut
  telemetry port tlmOut
  param set port prmSetOut
  command resp port cmdResponseOut
  param get port prmGetOut
  command reg port cmdRegOut
  product get port productGetOut
  sync product recv port productRecvIn
  product send port productSendOut
  event port eventOut
  output port po0: [6] M.P4
  sync input port pi1: M.P4
  guarded input port pi2: [1] M.P4
  output port po3: [6] M.P4
  output port po4: [6] M.P4
  guarded input port pi5: [3] M.P4
  sync input port pi6: [6] M.P4
  guarded input port pi7: M.P4
  guarded input port pi8: [6] M.P4
  telemetry ch0: M.N.T1 id 0x0 update on change
  telemetry ch1: U32 id 0x3
  telemetry ch2: I8 id 0x6 update on change
  event ev0(a0: M.T2, a1: string) severity warning low id 0x0 format "e {} {}"
  event ev1() severity diagnostic format "e"
  event ev2() severity diagnostic id 0x6 format "e"
  event ev3(a0: U64, a1: M.N.S3) severity warning low format "e {} {}"
  event ev4(a0: F32, a1: M.N.T1) severity diagnostic id 0xC format "e {} {}"
  event ev5(a0: M.N.S3, a1: I16) severity activity high format "e {} {}"
  event ev6() severity warning low format "e"
  event ev7(a0: bool) severity diagnostic format "e {}"
  event ev8(a0: M.N.T1) severity warning low id 0x18 format "e {}"
  event ev9() severity warning low id 0x1B format "e"
  event ev10() severity diagnostic id 0x1E format "e"
  event ev11() severity diagnostic format "e"
  event ev12() severity warning low format "e"
  event ev13(a0: M.N.S3) severity diagnostic id 0x27 format "e {}"
  event ev14(a0: M.N.S3) severity diagnostic format "e {}"
  event ev15() severity diagnostic format "e"
  event ev16(a0: M.T2, a1: I8) severity warning low format "e {} {}"
  guarded command cmd0(a0: U32)
  sync command cmd1(a0: U8, a1: F32)
  sync command cmd2()
  sync command cmd3(a0: M.N.T1)
  guarded command cmd4()
  sync command cmd5(a0: M.T2, a1: M.T2)
  sync command cmd6()
  sync command cmd7(a0: M.N.T1, a1: I64)
  sync command cmd8(a0: M.N.T1, a1: M.N.T1)
  guarded command cmd9(a0: M.N.T1, a1: F32)
  sync command cmd10(a0: string)
  sync command cmd11(a0: U64)
  sync command cmd12(a0: M.N.S3, a1: I32)
  guarded command cmd13(a0: F64, a1: M.N.T1)
  sync command cmd14(a0: M.T2, a1: M.T2)
  sync command cmd15(a0: M.N.S3)
  guarded command cmd16(a0: M.N.S3)
  sync command cmd17(a0: I8, a1: M.T2)
  sync command cmd18(a0: string size 10, a1: M.N.T1)
  guarded command cmd19(a0: M.N.T1)
  sync command cmd20(a0: M.N.T1)
  sync command cmd21(a0: string, a1: M.N.T1)
  guarded command cmd22(a0: F32, a1: I32)
  sync command cmd23(a0: M.N.T1, a1: I64)
  guarded command cmd24(a0: M.N.S3)
  guarded command cmd25()
  guarded command cmd26(a0: U64)
  sync command cmd27(a0: M.N.T1, a1: F64)
  guarded command cmd28(a0: M.N.S3)
  guarded command cmd29(a0: M.N.S3)
  sync command cmd30()
  guarded command cmd31(a0: M.N.S3, a1: I32)
  sync command cmd32()
  guarded command cmd33(a0: M.N.S3, a1: F32)
  param prm0: I16 default 1
  param prm1: U64 default 1 id 0x3
  param prm2: I64 default 1
  param prm3: I64 default 1
  param prm4: I64 default 1 id 0xC
  param prm5: I16 default 1
  param prm6: I32 default 1
  param prm7: U32 default 1
  param prm8: F64 default 1 id 0x18
  param prm9: I8 default 1 id 0x1B
  param prm10: I32 default 1
  param prm11: U64 default 1
  param prm12: U32 default 1
  param prm13: I8 default 1
  param prm14: I8 default 1
  param prm15: I64 default 1
  param prm16: U64 default 1 id 0x30
  product record rec0: M.T2
  product record rec1: U64
  product record rec2: bool array id 0x6
  product container cont0
  product container cont1
  product container cont2
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11
  product container cont12
  product container cont13 id 0x27
  product container cont14
  product container cont15 id 0x2D
  product container cont16
}
}
