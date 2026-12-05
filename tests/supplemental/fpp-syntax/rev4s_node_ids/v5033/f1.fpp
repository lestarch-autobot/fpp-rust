module K {
dictionary constant BBc4 = 5
}
module M {
constant c8 = 6
}
constant c10 = M.E5.K6
dictionary struct S11 { f26: F32, f12: U64, f18: U64, f6: U16, f17: K.E6, f31: [3] U16, f22: [3] I16, f11: I32, f29: I16, f32: F32, f15: I16, f0: U64, f9: I32, f13: U16, f27: I64, f4: F64, f14: F32, f23: K.E6, f5: [3] K.E6, f7: U32, f10: U32, f19: U16, f8: F64, f1: U32, f24: U64, f16: I8, f30: U8, f21: U32, f25: M.BBA7, f28: U32, f3: M.E5, f20: M.BBA7, f2: [3] I16 }
module K {
interface If16 {
  guarded input port x0i0: [3] M.P14
  output port x0o1: [1] M.P15
  output port x0o2: [3] M.P14
  sync input port x0i3: [3] M.P14
}
}
module M {
module N {
interface If17 {
  output port x1o0: [6] M.P14
  guarded input port x1i1: [3] M.P15
  sync input port x1i2: [3] M.P14
  output port x1o3: [6] M.P14
  sync input port x1i4: [2] M.P14
  output port x1o5: [3] M.P15
  output port x1o6: [6] M.P14
  output port x1o7: M.P14
  output port x1o8: M.P15
  guarded input port x1i9: M.P14
  guarded input port x1i10: M.P14
  sync input port x1i11: [6] M.P15
  output port x1o12: [2] M.P14
  guarded input port x1i13: [2] M.P14
  sync input port x1i14: [3] M.P14
  sync input port x1i15: [6] M.P15
  output port x1o16: M.P15
  output port x1o17: [3] M.P14
  guarded input port x1i18: [1] M.P14
  output port x1o19: M.P15
  output port x1o20: [6] M.P14
  guarded input port x1i21: [1] M.P14
  guarded input port x1i22: [2] M.P15
  output port x1o23: M.P14
  sync input port x1i24: [6] M.P15
  sync input port x1i25: [2] M.P15
  output port x1o26: [2] M.P14
  output port x1o27: [2] M.P15
  output port x1o28: [1] M.P14
  output port x1o29: [2] M.P15
  guarded input port x1i30: M.P15
  output port x1o31: [1] M.P15
  sync input port x1i32: [6] M.P14
  import K.If16
}
}
}
module K {
interface If21 {
  sync input port x5i0: M.P15
  guarded input port x5i1: [2] M.P15
  guarded input port x5i2: M.P15
  sync input port x5i3: M.P14
  output port x5o4: M.P15
  import M.If20
}
}
module M {
module N {
queued component BBC23 {
  command recv port cmdIn
  command resp port cmdResponseOut
  command reg port cmdRegOut
  time get port timeGetOut
  text event port textEventOut
  telemetry port tlmOut
  product request port productRequestOut
  event port eventOut
  param get port prmGetOut
  sync product recv port productRecvIn
  product get port productGetOut
  product send port productSendOut
  param set port prmSetOut
  output port po30: [2] M.P15
  sync input port pi17: M.P14
  telemetry ch23: M.E13 update on change
  sync input port pi4: M.P14
  output port po12: [3] M.P14
  telemetry ch15: I8
  async input port pi18: M.P15
  product record rec3: S11 array
  telemetry ch8: I16
  product record rec0: M.E13 array
  sync input port pi31: M.P14
  telemetry ch22: M.E13 update on change
  guarded input port pi23: [3] M.P14
  param prm3: U32 default 1
  async input port pi16: [6] M.P15
  output port po8: [6] M.P15
  output port po22: [3] M.P15
  telemetry ch25: F32
  telemetry ch17: U32
  async command cmd1()
  guarded command cmd3(a0: U8)
  telemetry ch32: I64 update on change
  telemetry ch26: I16 update on change
  telemetry ch4: U16 update on change
  product record rec2: I64
  telemetry ch12: I16
  telemetry ch30: U16
  telemetry ch20: I8 update on change
  telemetry ch5: M.S2 update on change
  param prm7: F32 default 1
  event ev4(a0: F32) severity warning low format "e {}"
  telemetry ch1: I32
  param prm6: U8 default 1
  output port po26: M.P15
  event ev1(a0: U32, a1: M.S1) severity activity high format "e {} {}"
  output port po13: [2] M.P14
  output port po28: M.P14
  telemetry ch27: M.E5
  param prm8: I64 default 1
  output port po1: M.P15
  telemetry ch13: K.E6
  telemetry ch0: U8 update on change
  async input port pi14: M.P14
  product container cont2
  sync input port pi24: M.P15
  async input port pi7: M.P15
  telemetry ch18: U16
  async command cmd2(a0: I64, a1: U32)
  telemetry ch6: I8 update on change
  product container cont1
  guarded input port pi27: M.P14
  event ev2() severity activity high format "e"
  event ev7() severity activity high format "e"
  output port po10: [6] M.P15
  sync input port pi29: M.P15
  param prm1: I16 default 1
  output port po32: [3] M.P15
  guarded input port pi3: [6] M.P15
  param prm5: F32 default 1
  telemetry ch14: S11 update on change
  telemetry ch9: U32 update on change
  event ev5() severity activity high format "e"
  telemetry ch16: F64
  telemetry ch19: U16
  output port po9: [6] M.P14
  sync input port pi0: M.P15
  telemetry ch21: M.BBA7
  async command cmd5(a0: I64)
  product record rec8: F64
  guarded command cmd0(a0: I64)
  telemetry ch7: U8 update on change
  telemetry ch28: M.E13
  param prm2: U8 default 1
  event ev8(a0: U16, a1: string size 29) severity activity high format "e {} {}"
  event ev6(a0: U16) severity diagnostic format "e {}"
  async command cmd4()
  product record rec6: bool
  param prm4: I8 default 1
  telemetry ch24: I16
  telemetry ch3: M.S1 update on change
  product record rec4: S11 array
  event ev3() severity diagnostic format "e"
  guarded input port pi20: M.P15
  async input port pi19: M.P15
  output port po5: M.P15
  telemetry ch2: M.S2
  product record rec1: I32
  product container cont0
  async input port pi21: M.P15
  param prm0: I64 default 1
  guarded input port pi25: [3] M.P15
  product record rec7: M.BBA7 array
  async input port pi2: [1] M.P14
  product record rec5: I16
  sync input port pi11: [3] M.P14
  sync input port pi6: M.P14
  telemetry ch10: I32 update on change
  event ev0(a0: K.A12) severity activity high format "e {}"
  telemetry ch31: I16 update on change
  import K.If21
  output port po15: [2] M.P14
  telemetry ch11: F32
  telemetry ch29: K.E6
}
}
}
module M {
active component C25 {
  sync product recv port productRecvIn
  command recv port cmdIn
  param set port prmSetOut
  product request port productRequestOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  product send port productSendOut
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  text event port textEventOut
  event port eventOut
  product get port productGetOut
  guarded command cmd25(a0: I8)
  guarded command cmd7()
  async command cmd10(a0: M.BBA7)
  sync command cmd12()
  sync command cmd27(a0: M.E13)
  guarded command cmd17()
  event ev5(a0: S11, a1: M.E13) severity activity high format "e {} {}"
  product record rec5: M.A9 array
  async command cmd21()
  guarded command cmd28()
  import M.N.If19
  param prm0: U32 default 1
  guarded command cmd1(a0: M.E5, a1: I32)
  guarded command cmd2(a0: F64)
  async command cmd3(a0: I64, a1: bool)
  event ev4() severity diagnostic format "e"
  async command cmd31()
  product record rec4: M.S2
  async command cmd24(a0: M.A9)
  guarded command cmd29()
  event ev8(a0: K.E6) severity diagnostic format "e {}"
  product container cont0
  sync command cmd22()
  sync command cmd14(a0: M.E5)
  telemetry ch3: F64
  async command NOP
  product record rec3: M.A9
  product container cont6
  product container cont3
  sync command cmd5()
  event ev2(a0: M.S1, a1: M.S1) severity warning low format "e {} {}"
  guarded command cmd20(a0: U32)
  event ev6() severity warning low format "e"
  event ev3() severity warning low format "e"
  product record rec2: U8
  event ev7(a0: U32) severity diagnostic format "e {}"
  async command cmd0(a0: I32)
  guarded command cmd13(a0: M.A9)
  product record rec1: string
  event ev1(a0: S11) severity activity high format "e {}"
  async command cmd9(a0: F64)
  product container cont4
  async command cmd8()
  sync command cmd32(a0: I8, a1: U16)
  async command cmd16()
  sync input port pi0: [6] M.P15
  output port po2: [2] M.P15
  output port po4: M.P14
  output port po1: [3] M.P15
  guarded command cmd30()
  product container cont1
  async command cmd6()
  output port po3: M.P15
  async command cmd19(a0: M.S2)
  product container cont5
  async command cmd4(a0: string size 16)
  product record rec0: M.E13
  guarded command cmd26(a0: S11, a1: U64)
  async command cmd18()
  telemetry ch0: U8
  telemetry ch1: F32 update on change
  async command cmd33(a0: M.E13, a1: U64)
  guarded command cmd23(a0: I32)
  event ev0() severity diagnostic format "e"
  telemetry ch2: U64 update on change
  guarded command cmd11(a0: bool, a1: F32)
  async command cmd15(a0: F32)
  product container cont2
}
}
module M {
module N {
instance i27: M.C26 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
