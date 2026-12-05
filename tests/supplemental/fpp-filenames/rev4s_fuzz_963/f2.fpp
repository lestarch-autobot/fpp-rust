module M {
struct S2 { f30: U8, f28: U32, f16: F64, f27: U16, f25: U16, f1: F64, f7: I16, f26: U64, f22: I8, f0: F32, f31: U8, f23: I64, f8: I64, f13: F32, f9: F64, f11: I16, f12: bool, f32: U16, f15: I8, f17: F32, f4: [2] I64, f6: U8, f2: U32, f29: I8, f5: I64, f10: U64, f21: I64, f14: U32, f3: U32, f24: I32, f20: I8, f18: I8, f19: [1] I16 }
}
module M {
module N {
dictionary constant c5 = true
}
}
module K {
type T7 = M.S2
}
module K {
enum E10: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
dictionary type T11 = U8
module M {
constant c12 = M.c1
}
module M {
port P14(ref a0: U64)
}
module M {
port P15(a0: string)
}
module M {
state machine SM18 {
  guard g0
  signal s0
  signal s1
  initial enter S0
  choice C0 { if g0 enter C1 else enter C1 }
  choice C1 { if g0 enter S0 else enter S1 }
  state S0 { on s0 enter S1 }
  state S1 { on s0 enter S2
    on s1 enter S6 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter S4 }
  state S4 { on s1 enter S5 }
  state S5 { on s0 enter S6
    on s1 enter S2 }
  state S6 { on s1 enter S7
    on s0 enter C0 }
  state S7 { on s0 enter S8 }
  state S8 { on s1 enter S9 }
  state S9 { on s1 enter S10
    on s0 enter S32 }
  state S10 { on s1 enter S11 }
  state S11 { on s1 enter S12
    on s0 enter S25 }
  state S12 { on s0 enter S13
    on s1 if g0 enter S13 }
  state S13 { on s0 enter S14 }
  state S14 { on s0 enter S15 }
  state S15 { on s1 enter S16 }
  state S16 { on s1 enter S17 }
  state S17 { on s0 enter S18
    on s1 if g0 enter S27 }
  state S18 { on s1 enter S19
    on s0 enter C0 }
  state S19 { on s1 enter S20 }
  state S20 { on s1 enter S21 }
  state S21 { on s1 enter S22 }
  state S22 { on s0 enter S23 }
  state S23 { on s1 enter S24
    on s0 enter S7 }
  state S24 { on s0 enter S25
    on s1 enter S10 }
  state S25 { on s0 enter S26 }
  state S26 { on s0 enter S27
    on s1 enter C1 }
  state S27 { on s0 enter S28
    on s1 enter C0 }
  state S28 { on s1 enter S29
    on s0 enter C0 }
  state S29 { on s0 enter S30 }
  state S30 { on s0 enter S31 }
  state S31 { on s1 enter S32 }
  state S32 { on s1 enter C0 }
}
}
module K {
state machine SM19 {
  guard g0
  signal s0
  signal s1
  signal s2
  initial enter S0
  choice C0 { if g0 enter C1 else enter S3 }
  choice C1 { if g0 enter C2 else enter S0 }
  choice C2 { if g0 enter C3 else enter C5 }
  choice C3 { if g0 enter C4 else enter S4 }
  choice C4 { if g0 enter C5 else enter C5 }
  choice C5 { if g0 enter S0 else enter S0 }
  state S0 { on s1 enter S1
    on s2 enter C1
    on s0 enter C1 }
  state S1 { on s2 enter S2
    on s0 enter C1 }
  state S2 { on s1 enter S3
    on s0 if g0 enter S3 }
  state S3 { on s2 enter S4 }
  state S4 { on s2 enter C0
    on s1 enter S1
    on s0 if g0 enter C5 }
}
}
interface If21 {
  output port x0o0: [6] M.P14
  output port x0o1: [6] M.P15
  output port x0o2: [2] M.P14
  output port x0o3: M.P14
  output port x0o4: [6] M.P14
  sync input port x0i5: [2] M.P14
  output port x0o6: [2] M.P15
  sync input port x0i7: M.P15
  sync input port x0i8: [6] M.N.P13
  sync input port x0i9: M.N.P13
  output port x0o10: [2] M.P15
  sync input port x0i11: [3] M.P14
  sync input port x0i12: [2] M.P14
  guarded input port x0i13: [6] M.P15
  sync input port x0i14: M.N.P13
  output port x0o15: [6] M.N.P13
  sync input port x0i16: M.P15
  output port x0o17: [1] M.P14
  output port x0o18: M.N.P13
  output port x0o19: [1] M.P14
  output port x0o20: [6] M.N.P13
  guarded input port x0i21: [1] M.P14
  sync input port x0i22: [3] M.P14
  output port x0o23: M.P15
  output port x0o24: [3] M.P14
  output port x0o25: [6] M.P15
  sync input port x0i26: [2] M.P14
  sync input port x0i27: [1] M.P15
  output port x0o28: M.N.P13
  guarded input port x0i29: [6] M.P14
  sync input port x0i30: M.P15
  output port x0o31: [3] M.P15
  output port x0o32: M.P14
}
passive component C22 {
  product request port productRequestOut
  command recv port cmdIn
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  param get port prmGetOut
  time get port timeGetOut
  product send port productSendOut
  telemetry port tlmOut
  param set port prmSetOut
  command reg port cmdRegOut
  product get port productGetOut
  sync input port pi30: [3] M.N.P13
  sync command cmd16(a0: I32)
  output port po19: [2] M.P14
  telemetry ch23: M.S2
  product record rec5: U8
  telemetry ch13: I32
  guarded input port pi16: M.N.P13
  product container cont2
  guarded command cmd30()
  telemetry ch27: I32 update on change
  event ev0(a0: K.E8, a1: K.E8) severity diagnostic format "e {} {}"
  guarded command cmd9(a0: string size 8, a1: I32)
  telemetry ch3: M.S2
  sync input port pi22: M.P15
  output port po1: [2] M.P15
  output port po18: M.P14
  guarded command cmd2(a0: M.S9, a1: M.S6)
  telemetry ch20: U32
  telemetry ch2: F64 update on change
  telemetry ch4: U32 update on change
  telemetry ch22: M.S9 update on change
  sync command cmd7(a0: M.S6, a1: M.S9)
  sync command cmd21()
  telemetry ch9: F32
  output port po8: M.N.P13
  product record rec6: A3 array
  product container cont1
  guarded command cmd11()
  telemetry ch11: U64
  sync command cmd27(a0: M.S9, a1: K.E8)
  guarded command cmd18(a0: A3)
  guarded input port pi15: [2] M.N.P13
  guarded input port pi13: [1] M.N.P13
  guarded command cmd0(a0: I16)
  output port po20: [6] M.P14
  guarded command cmd29()
  telemetry ch6: I8 update on change
  guarded input port pi6: [3] M.P14
  guarded command cmd23()
  telemetry ch21: U8 update on change
  telemetry ch10: U64 update on change
  sync command cmd5(a0: U64)
  output port po32: [3] M.P15
  product container cont7
  guarded command cmd1()
  telemetry ch19: I32
  guarded input port pi5: [2] M.P15
  telemetry ch12: K.E8 update on change
  product container cont0
  product container cont5
  product record rec7: U32
  guarded input port pi29: [2] M.N.P13
  product container cont4
  product container cont3
  sync command cmd3(a0: S4)
  telemetry ch16: M.S2 update on change
  output port po23: [6] M.P15
  sync command cmd20()
  guarded input port pi27: [2] M.P15
  guarded command cmd25()
  product record rec0: F32 array
  sync command cmd32(a0: K.E10, a1: bool)
  output port po28: [6] M.P15
  sync command cmd31(a0: M.S6)
  guarded command cmd13(a0: string, a1: I64)
  output port po9: [3] M.P15
  telemetry ch26: T11
  event ev4() severity activity high format "e"
  product record rec1: K.E8
  event ev2() severity warning low format "e"
  output port po14: [3] M.P15
  product record rec3: F64
  product container cont8
  guarded command cmd17()
  telemetry ch24: A3 update on change
  telemetry ch17: F32 update on change
  telemetry ch0: I8 update on change
  telemetry ch14: K.E10
  product container cont6
  sync command cmd4(a0: I16, a1: T11)
  guarded command cmd28(a0: U64, a1: F64)
  telemetry ch15: I16
  sync input port pi2: [3] M.N.P13
  guarded command cmd24(a0: U64)
  telemetry ch25: S4
  telemetry ch5: S4
  sync command cmd6()
  sync command cmd15(a0: U16)
  output port po12: [6] M.N.P13
  guarded input port pi7: M.P15
  guarded input port pi3: [1] M.P15
  output port po21: [1] M.P15
  guarded command cmd12(a0: K.E10)
  telemetry ch1: bool
  product record rec4: K.E8 array
  event ev1(a0: F32) severity activity high format "e {}"
  output port po25: [2] M.P15
  guarded command cmd14()
  output port po26: [6] M.P14
  telemetry ch30: M.S2 update on change
  telemetry ch29: M.S9
  output port po0: [1] M.P15
  product record rec8: S4
  sync command cmd8(a0: F32, a1: K.E10)
  guarded command cmd22()
  guarded command cmd10(a0: M.S2, a1: F32)
  guarded input port pi31: [3] M.P14
  output port po4: M.P14
  telemetry ch7: S4
  output port po10: [2] M.N.P13
  telemetry ch32: M.S9
  output port po17: M.P14
  sync command cmd26(a0: M.S6, a1: T11)
  telemetry ch31: M.S2 update on change
  product record rec2: U64
  telemetry ch18: K.E10
  sync input port pi11: [3] M.N.P13
  guarded command cmd19()
  output port po24: [2] M.P14
  telemetry ch8: F32
  event ev3(a0: string) severity activity high format "e {}"
  telemetry ch28: K.E8 update on change
}
module K {
active component C23 {
  command reg port cmdRegOut
  product request port productRequestOut
  param get port prmGetOut
  telemetry port tlmOut
  time get port timeGetOut
  event port eventOut
  sync product recv port productRecvIn
  product send port productSendOut
  product get port productGetOut
  command resp port cmdResponseOut
  command recv port cmdIn
  text event port textEventOut
  param set port prmSetOut
  guarded input port pi0: [3] M.N.P13
  output port po1: [3] M.P14
  output port po2: M.N.P13
  guarded input port pi3: [3] M.N.P13
  output port po4: [6] M.P15
  sync input port pi5: M.P14
  sync input port pi6: M.N.P13
  output port po7: [2] M.P15
  output port po8: [1] M.N.P13
  async input port pi9: [2] M.P14
  output port po10: M.P15
  output port po11: M.P15
  guarded input port pi12: M.N.P13
  output port po13: [1] M.P14
  async input port pi14: [3] M.P15
  output port po15: M.N.P13
  output port po16: M.P15
  output port po17: M.N.P13
  sync input port pi18: M.P14
  output port po19: [2] M.N.P13
  output port po20: M.N.P13
  output port po21: [1] M.P14
  output port po22: M.N.P13
  output port po23: [1] M.P14
  guarded input port pi24: [6] M.N.P13
  async input port pi25: M.P15
  async input port pi26: [2] M.P14
  sync input port pi27: [3] M.N.P13
  guarded input port pi28: M.P15
  output port po29: M.P15
  async input port pi30: [2] M.P14
  async input port pi31: [6] M.P15
  output port po32: [3] M.N.P13
  import If21
  telemetry ch0: bool update on change
  telemetry ch1: I16
  telemetry ch2: M.S2 id 0x6
  telemetry ch3: I32 update on change
  telemetry ch4: U32 id 0xC update on change
  telemetry ch5: I32 id 0xF
  telemetry ch6: S4 id 0x12
  telemetry ch7: M.S9 id 0x15 update on change
  telemetry ch8: S4
  telemetry ch9: U32 update on change
  telemetry ch10: string id 0x1E
  telemetry ch11: M.S9
  telemetry ch12: I32
  telemetry ch13: U64
  telemetry ch14: F64 update on change
  telemetry ch15: bool update on change
  telemetry ch16: U8 update on change
  telemetry ch17: F64
  telemetry ch18: F32 update on change
  telemetry ch19: K.E8 update on change
  telemetry ch20: U8
  telemetry ch21: I64 update on change
  telemetry ch22: M.S2
  telemetry ch23: M.S9 id 0x45
  telemetry ch24: K.E10 id 0x48 update on change
  telemetry ch25: K.E10 id 0x4B update on change
  telemetry ch26: string id 0x4E
  telemetry ch27: K.T7 id 0x51 update on change
  telemetry ch28: U8 id 0x54
  telemetry ch29: I64 id 0x57
  telemetry ch30: U8 id 0x5A update on change
  telemetry ch31: K.E8 id 0x5D
  telemetry ch32: I32
  event ev0(a0: I16, a1: M.S6) severity warning low format "e {} {}"
  event ev1(a0: U8) severity warning low id 0x3 format "e {}"
  event ev2(a0: I8, a1: string) severity activity high id 0x6 format "e {} {}"
  event ev3(a0: S4) severity diagnostic id 0x9 format "e {}"
  event ev4(a0: K.E10, a1: I8) severity diagnostic id 0xC format "e {} {}"
  event ev5() severity warning low format "e"
  event ev6() severity warning low id 0x12 format "e"
  event ev7() severity warning low format "e"
  event ev8(a0: K.E8, a1: U32) severity activity high id 0x18 format "e {} {}"
  event ev9(a0: S4, a1: K.E10) severity warning low format "e {} {}"
  event ev10() severity diagnostic format "e"
  event ev11() severity activity high format "e"
  event ev12(a0: F64) severity activity high id 0x24 format "e {}"
  event ev13(a0: A3) severity activity high format "e {}"
  event ev14(a0: U64, a1: S4) severity activity high format "e {} {}"
  event ev15(a0: F64, a1: U8) severity diagnostic format "e {} {}"
  event ev16() severity activity high format "e"
  event ev17(a0: T11) severity warning low format "e {}"
  event ev18(a0: T11) severity diagnostic id 0x36 format "e {}"
  event ev19(a0: T11) severity activity high id 0x39 format "e {}"
  event ev20(a0: F32, a1: U8) severity warning low format "e {} {}"
  event ev21() severity activity high format "e"
  event ev22() severity diagnostic format "e"
  event ev23(a0: U64, a1: S4) severity warning low format "e {} {}"
  event ev24(a0: string size 31) severity diagnostic format "e {}"
  event ev25(a0: U16) severity activity high id 0x4B format "e {}"
  event ev26() severity activity high id 0x4E format "e"
  event ev27(a0: M.S6, a1: A3) severity warning low format "e {} {}"
  event ev28(a0: U64) severity diagnostic format "e {}"
  event ev29(a0: M.S6, a1: T11) severity activity high id 0x57 format "e {} {}"
  event ev30(a0: F32) severity diagnostic id 0x5A format "e {}"
  event ev31(a0: A3) severity activity high id 0x5D format "e {}"
  event ev32(a0: M.S2) severity diagnostic format "e {}"
  async command cmd0(a0: bool, a1: U16)
  async command cmd1(a0: S4)
  sync command cmd2()
  sync command cmd3(a0: string size 17)
  async command cmd4(a0: F64)
  async command cmd5(a0: K.E10)
  guarded command cmd6()
  guarded command cmd7()
  sync command cmd8(a0: K.E10)
  param prm0: U16 default 1
  param prm1: I64 default 1
  param prm2: F64 default 1 id 0x6
  param prm3: I8 default 1 id 0x9
  param prm4: U16 default 1
  product record rec0: A3 id 0x0
  product record rec1: F32
  product record rec2: I32
  product record rec3: F64 array
  product record rec4: I64
  product record rec5: string
  product record rec6: I8
  product record rec7: F32
  product record rec8: M.S9 array
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7 id 0x15
  product container cont8
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11
  product container cont12
  product container cont13 id 0x27
  product container cont14
  product container cont15 id 0x2D
  product container cont16
  product container cont17
  product container cont18 id 0x36
  product container cont19
  product container cont20
  product container cont21
  product container cont22 id 0x42
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25
  product container cont26
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29 id 0x57
  product container cont30 id 0x5A
  product container cont31 id 0x5D
  product container cont32 id 0x60
  product container cont33
  internal port ip0(a0: string size 16, a1: I64)
  internal port ip1()
  internal port ip2()
  internal port ip3()
  internal port ip4(a0: K.E10, a1: M.S2)
}
}
module M {
instance i25: C22 base id 0x10000
}
module M {
instance i28: C22 base id 0x40000
}
module M {
module N {
instance i29: C22 base id 0x50000
}
}
module M {
instance i30: C24 base id 0x60000 queue size 10
}
