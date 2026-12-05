module M {
instance i43: M.C25 base id 0x120000 queue size 10
}
state machine SM18 {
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
  initial enter S0
  choice C0 { if g1 enter S0 else do { a1 } enter S8 }
  state S0 { on s1 do { a0, a0 } enter S1
    on s4 enter S3
    on s5 do { a0 }
    on s2 do { a0, a0 } enter S8
    on s3 if g0 enter S6 }
  state S1 { on s1 do { a1 } enter S2
    on s5 enter C0
    on s3 enter S3 }
  state S2 { on s4 enter S3 }
  state S3 { on s2 do { a0 } enter S4
    on s1 enter S11
    on s6 enter S5
    on s4 do { a1 } }
  state S4 { on s1 do { a1, a0 } enter S5
    on s4 enter S10
    on s3 enter S3
    on s5 do { a1 }
    on s0 if g1 do { a1 } enter S7
    on s6 enter S3 }
  state S5 { on s0 enter S6
    on s6 enter C0
    on s1 if g0 enter S3 }
  state S6 { on s6 enter S7
    on s0 do { a0 }
    on s4 enter C0
    on s2 enter C0
    on s3 enter S4 }
  state S7 { on s5 enter S8
    on s4 if g1 enter S9 }
  state S8 { on s3 do { a1 } enter S9
    on s4 if g0 enter S4
    initial enter Sub8
    state Sub8 }
  state S9 { on s0 do { a0, a1 } enter S10
    on s5 enter C0
    initial enter Sub9
    state Sub9 }
  state S10 { on s1 enter S11
    on s5 if g1 enter S9
    on s2 enter S4 }
  state S11 { on s0 do { a1 } enter C0 }
}
module M {
dictionary enum E9 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module M {
instance i58: M.C25 base id 0x210000 queue size 10
}
module M {
instance BBi32: M.C25 base id 0x70000 queue size 10
}
module M {
instance i40: M.C25 base id 0xF0000 queue size 10
}
module K {
dictionary constant c7 = M.N.c6 * 2
}
module M {
queued component C25 {
  product send port productSendOut
  time get port timeGetOut
  command recv port cmdIn
  param get port prmGetOut
  command reg port cmdRegOut
  text event port textEventOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  product request port productRequestOut
  param set port prmSetOut
  product get port productGetOut
  event port eventOut
  sync product recv port productRecvIn
  guarded command cmd1(a0: U16)
  event ev0(a0: U8, a1: F64) severity activity high format "e {} {}"
  product container cont15
  param prm0: F64 default 1
  internal port ip5()
  event ev4() severity warning low format "e"
  product container cont3
  product container cont20
  internal port ip7(a0: I64)
  product container cont18
  product container cont13
  telemetry ch0: M.E13 update on change
  product container cont28
  product container cont21
  product container cont17
  output port po2: M.N.P17
  product container cont26
  event ev6(a0: M.A8, a1: U16) severity activity high format "e {} {}"
  product container cont0
  internal port ip1()
  product container cont8
  internal port ip2(a0: bool, a1: M.S3)
  internal port ip4(a0: M.S3)
  param prm7: I64 default 1
  event ev3(a0: string, a1: M.E9) severity activity high format "e {} {}"
  product container cont1
  product record rec3: string size 39 array
  product container cont10
  output port po1: [6] M.N.P17
  product container cont2
  product container cont22
  telemetry ch2: F32 update on change
  param prm6: F32 default 1
  async command NOP
  guarded input port pi4: [1] M.N.P17
  param prm2: U8 default 1
  event ev7(a0: I8, a1: M.N.S10) severity warning low format "e {} {}"
  sync command cmd0()
  param prm4: U16 default 1
  product container cont32
  param prm3: F32 default 1
  internal port ip8(a0: I16, a1: U16)
  event ev5(a0: F32, a1: M.A14) severity diagnostic format "e {} {}"
  param prm5: F32 default 1
  product container cont29
  event ev2(a0: F64) severity activity high format "e {}"
  product record rec4: M.E2 array
  internal port ip0()
  telemetry ch1: F64
  param prm1: I16 default 1
  product record rec0: K.BBE15
  event ev8(a0: M.E13, a1: U32) severity warning low format "e {} {}"
  product record rec2: F64
  product record rec1: string size 27
  guarded command cmd2(a0: K.BBE15)
  telemetry ch4: K.BBE15
  product container cont19
  event ev1(a0: F32) severity diagnostic format "e {}"
  product container cont11
  output port po3: [1] M.N.P17
  product container cont24
  internal port ip6(a0: M.N.S1)
  product container cont12
  product container cont6
  output port po0: M.N.P17
  telemetry ch3: M.A4 update on change
  product container cont16
  product container cont30
  param prm8: U32 default 1
  product container cont7
  product container cont27
  sync input port pi5: [2] M.N.P17
  guarded input port pi6: [2] M.N.P17
  product record rec6: M.N.S10 array
  product container cont25
  product container cont5
  product container cont23
  internal port ip3(a0: M.E2, a1: bool)
  product container cont4
  product container cont14
  product record rec5: M.A4 array
  product container cont31
  product container cont9
}
}
module M {
dictionary array A14 = [1] M.N.S10
}
module M {
module N {
constant c6 = 5
}
}
instance i56: M.C25 base id 0x1F0000 queue size 10
module M {
instance i53: M.C25 base id 0x1C0000 queue size 10
}
module M {
instance i36: M.C25 base id 0xB0000 queue size 10
}
