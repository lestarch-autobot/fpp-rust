constant c3 = 80
module M {
array A5 = [4] K.A4
}
module K {
dictionary enum E7: U8 { K0, K1, K2, K3, K4 }
}
module M {
port P17(a0: M.N.A10)
}
module M {
state machine SM19 {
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
  initial enter C0
  choice C0 { if g0 enter S0 else enter S1 }
  state S0 { on s6 enter S1
    on s4 enter S1
    on s0 enter S2
    on s7 if g0 enter S7
    on s3 enter S4 }
  state S1 { on s8 enter S2
    on s7 if g0 enter S5
    on s4 enter C0
    on s6 if g0 enter C0
    on s5 enter C0 }
  state S2 { on s4 enter S3 }
  state S3 { on s4 enter S4
    on s5 if g0 enter S2
    on s0 enter S4
    on s7 enter C0 }
  state S4 { on s7 enter S5
    on s6 if g0 enter C0
    on s8 enter S5
    on s2 if g0 enter C0
    initial enter Sub4
    state Sub4 }
  state S5 { on s0 enter S6
    on s1 enter S1
    on s5 if g0 enter S8 }
  state S6 { on s4 enter S7
    on s7 enter S6 }
  state S7 { on s7 enter S8
    on s4 enter S3
    on s8 if g0 enter S7
    on s0 if g0 enter S1 }
  state S8 { on s8 enter C0
    on s6 enter C0
    initial enter Sub8
    state Sub8 }
}
}
module M {
module N {
interface If27 {
  guarded input port x3i0: M.P16
  output port x3o1: [2] M.P17
  output port x3o2: [3] K.BBP18
  output port x3o3: M.N.P15
  guarded input port x3i4: K.BBP18
  output port x3o5: [2] M.P14
  sync input port x3i6: M.P16
  output port x3o7: [6] M.N.P15
  sync input port x3i8: [2] K.BBP18
}
}
}
module M {
passive component BBC29 {
  param set port prmSetOut
  time get port timeGetOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  param get port prmGetOut
  product request port productRequestOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  product get port productGetOut
  text event port textEventOut
  event port eventOut
  command recv port cmdIn
  product send port productSendOut
  output port po0: [3] M.P17
  sync input port pi1: [2] M.P17
  output port po2: K.BBP18
  sync input port pi3: [3] M.P14
  guarded input port pi4: M.P13
  import M.N.If27
  import M.If26
  telemetry ch0: M.S1 id 0x0 update on change
  telemetry ch1: F32
  telemetry ch2: I16 id 0x6 update on change
  telemetry ch3: I64 id 0x9
  telemetry ch4: M.S1 update on change
  telemetry ch5: I32 update on change
  telemetry ch6: U8 update on change
  telemetry ch7: K.A4 id 0x15
  telemetry ch8: M.T12 update on change
  event ev0(a0: M.A11) severity activity high format "e {}"
  event ev1() severity warning low format "e"
  event ev2() severity diagnostic id 0x6 format "e"
  event ev3() severity warning low id 0x9 format "e"
  guarded command cmd0(a0: string, a1: U8)
  sync command cmd1(a0: K.E7, a1: BBS2)
  guarded command cmd2()
  guarded command cmd3(a0: I64, a1: M.T12)
  sync command cmd4(a0: K.A4, a1: M.T12)
  guarded command cmd5()
  guarded command cmd6(a0: I16)
  guarded command cmd7(a0: M.S9, a1: K.A4)
  guarded command cmd8(a0: I16)
  sync command cmd9(a0: I8, a1: K.A4)
  guarded command cmd10()
  guarded command cmd11(a0: bool)
  guarded command cmd12()
  guarded command cmd13()
  sync command cmd14(a0: U16, a1: U64)
  guarded command cmd15(a0: M.N.A10, a1: U8)
  guarded command cmd16()
  param prm0: I64 default 1
  param prm1: U32 default 1
  param prm2: F64 default 1 id 0x6
  param prm3: F32 default 1 id 0x9
  param prm4: I32 default 1
  param prm5: U16 default 1 id 0xF
  param prm6: U64 default 1 id 0x12
  param prm7: F32 default 1
  param prm8: F64 default 1 id 0x18
  product record rec0: M.S9
  product record rec1: K.E7 id 0x3
  product record rec2: BBS2
  product record rec3: U32 array id 0x9
  product record rec4: M.S1 id 0xC
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
}
}
