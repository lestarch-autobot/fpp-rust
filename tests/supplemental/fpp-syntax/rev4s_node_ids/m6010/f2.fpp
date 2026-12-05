interface If36 {
  sync input port x4i0: P25
  guarded input port x4i1: [6] M.P29
  output port x4o2: [6] P25
  sync input port x4i3: [6] P25
  output port x4o4: M.P27
  output port x4o5: [6] P25
  guarded input port x4i6: [3] K.P28
  guarded input port x4i7: M.P27
  sync input port x4i8: [2] K.P28
}
enum E20: U8 { K0, K1 }
module M {
enum E3: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module K {
constant c19 = 11
}
module M {
instance i54: M.C39 base id 0xC0000
}
module M {
dictionary array A4 = [3] M.E3
}
dictionary type T23 = M.N.S22
module K {
interface If37 {
  output port x5o0: [3] M.P27
  output port x5o1: [3] K.P28
  output port x5o2: [6] M.P27
  guarded input port x5i3: M.P29
  guarded input port x5i4: [3] P25
  output port x5o5: [3] M.P27
  output port x5o6: P25
  import M.If32
}
}
module K {
state machine SM31 {
  guard g0
  signal s0
  initial enter S0
  choice C0 { if g0 enter C1 else enter S7 }
  choice C1 { if g0 enter S0 else enter S1 }
  state S0 { on s0 enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter S4
    initial enter Sub3
    state Sub3 }
  state S4 { on s0 enter S5
    initial enter Sub4
    state Sub4 }
  state S5 { on s0 enter S6 }
  state S6 { on s0 enter S7 }
  state S7 { on s0 enter S8 }
  state S8 { on s0 enter C0 }
}
}
module M {
port P29()
}
module M {
instance i63: K.C38 base id 0x150000 queue size 10 stack size 1024 priority 5
}
module M {
struct S18 { f1: I8, f0: bool, f2: M.N.T9 }
}
passive component C40 {
  telemetry port tlmOut
  product request port productRequestOut
  product get port productGetOut
  command recv port cmdIn
  sync product recv port productRecvIn
  time get port timeGetOut
  param get port prmGetOut
  text event port textEventOut
  command resp port cmdResponseOut
  event port eventOut
  command reg port cmdRegOut
  param set port prmSetOut
  product send port productSendOut
  output port po0: [2] M.P29
  guarded input port pi1: [1] M.P27
  guarded input port pi2: K.P28
  output port po3: M.P29
  output port po4: K.P28
  output port po5: [3] M.P29
  sync input port pi6: [6] M.P27
  guarded input port pi7: P25
  sync input port pi8: [2] K.P28
  import M.If35
  import M.If34
  telemetry ch0: I8 id 0x0
  telemetry ch1: I16 update on change
  telemetry ch2: I64 update on change
  telemetry ch3: I32 update on change
  event ev0(a0: M.S15) severity activity high id 0x0 format "e {}"
  event ev1() severity diagnostic id 0x3 format "e"
  event ev2(a0: U16) severity warning low id 0x6 format "e {}"
  event ev3(a0: M.N.AaA7, a1: M.AaE6) severity warning low format "e {} {}"
  event ev4() severity activity high id 0xC format "e"
  event ev5(a0: M.N.S22, a1: T23) severity warning low id 0xF format "e {} {}"
  event ev6(a0: M.T13) severity diagnostic id 0x12 format "e {}"
  event ev7() severity diagnostic id 0x15 format "e"
  event ev8(a0: M.AaE6, a1: I16) severity activity high format "e {} {}"
  guarded command cmd0(a0: U8)
  sync command cmd1(a0: I8)
  guarded command cmd2()
  param prm0: I64 default 1 id 0x0
  product record rec0: M.N.T9 id 0x0
  product record rec1: M.E12 array
  product record rec2: M.E21
  product record rec3: M.E21 id 0x9
  product record rec4: T16 id 0xC
  product record rec5: U8
  product record rec6: F64 id 0x12
  product record rec7: U8 id 0x15
  product record rec8: U64
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7
  product container cont8
  product container cont9
  product container cont10
  product container cont11 id 0x21
  product container cont12
  product container cont13
  product container cont14 id 0x2A
  product container cont15
  product container cont16 id 0x30
}
module M {
type T13 = M.N.T5
}
module M {
interface If34 {
  import M.If32
}
}
module M {
state machine SM30 {
  guard g0
  signal s0
  initial enter C0
  choice C0 { if g0 enter C1 else enter S4 }
  choice C1 { if g0 enter C2 else enter S0 }
  choice C2 { if g0 enter C3 else enter S5 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 enter S0 else enter S0 }
  state S0 { on s0 enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 enter S5 }
  state S5 { on s0 enter S6 }
  state S6 { on s0 enter S7 }
  state S7 { on s0 enter S8 }
  state S8 { on s0 enter C0 }
}
}
module M {
instance BBi61: M.C41 base id 0x130000
}
instance i64: M.C39 base id 0x160000
module K {
instance i67: C40 base id 0x190000
}
module M {
instance i48: M.C42 base id 0x60000
}
module M {
dictionary struct S15 { f3: U16, f2: F32, f7: I16, f5: I8, f6: I32, f8: M.AaE6, f1: U16, f0: U32, f4: F64 }
}
module M {
passive component C39 {
  time get port timeGetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  product get port productGetOut
  param get port prmGetOut
  command recv port cmdIn
  param set port prmSetOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  event port eventOut
  product send port productSendOut
  text event port textEventOut
  product request port productRequestOut
  sync input port pi0: [2] M.P24
  output port po1: [6] M.P24
  import M.If34
  telemetry ch0: F64 id 0x0
  telemetry ch1: U64 id 0x3
  telemetry ch2: F32
  telemetry ch3: I8 update on change
  telemetry ch4: F32 update on change
  telemetry ch5: I64 update on change
  telemetry ch6: I8
  telemetry ch7: I64 update on change
  telemetry ch8: M.N.AaA7
  event ev0() severity activity high format "e"
  event ev1() severity activity high id 0x3 format "e"
  event ev2() severity warning low id 0x6 format "e"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4(a0: M.E3) severity diagnostic id 0xC format "e {}"
  event ev5() severity warning low id 0xF format "e"
  event ev6(a0: M.N.S22, a1: M.E12) severity diagnostic id 0x12 format "e {} {}"
  event ev7(a0: I32, a1: U8) severity activity high format "e {} {}"
  event ev8(a0: M.E21) severity activity high id 0x18 format "e {}"
  guarded command cmd0()
  guarded command cmd1(a0: T16)
  sync command cmd2(a0: M.E21)
  sync command cmd3(a0: M.E12, a1: U8)
  guarded command cmd4(a0: I16)
  guarded command cmd5()
  sync command cmd6()
  product record rec0: M.T13 id 0x0
  product record rec1: U16 id 0x3
  product record rec2: M.A4 array id 0x6
  product record rec3: M.E12 id 0x9
  product record rec4: M.T13
  product record rec5: M.N.AaA8 id 0xF
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
}
}
module M {
enum AaE6: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
instance i47: K.C38 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module M {
instance BBi49: M.C42 base id 0x70000
}
instance i74: M.C41 base id 0x200000
module K {
dictionary constant c2 = 38
}
instance i70: M.C41 base id 0x1C0000
module M {
instance i59: C40 base id 0x110000
}
module M {
instance i43: K.C38 base id 0x10000 queue size 10 stack size 1024 priority 5
}
