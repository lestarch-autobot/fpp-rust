constant c1 = 1
module M {
struct S2 { f4: I16, f0: I8, f1: I8, f3: I16, f2: I32 }
}
module K {
struct BBS3 { f0: bool }
}
struct S4 { f1: I16, f4: U64, f0: U64, f3: K.BBS3, f2: [3] F64, f5: U16 }
module K {
dictionary enum E5: U8 { K0, K1, K2, K3, K4 }
}
dictionary type T6 = I64
module M {
struct S7 { f0: [2] F32, f30: I32, f21: I32, f6: M.S2, f7: [1] I64, f4: M.S2, f10: [1] I32, f5: I8, f15: U8, f29: U16, f20: [3] I64, f27: U16, f26: I64, f11: K.E5, f22: U16, f13: string size 6, f3: I32, f1: I16, f28: I32, f17: U16, f19: U16, f9: I64, f24: [3] bool, f14: T6, f25: I16, f8: [3] U64, f16: K.E5, f18: F64, f32: U32, f31: F32, f23: I8, f12: U32, f2: [2] T6 }
}
module M {
module N {
constant c8 = 5
}
}
module M {
enum AaE9: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
dictionary struct S10 { f0: I64, f3: [1] S4, f2: [3] T6, f4: F64, f1: [3] U32 }
}
dictionary struct S11 { f2: F64, f3: F64, f4: I16, f6: U32, f5: I16, f1: [2] I64, f0: U32 }
module K {
dictionary type T12 = M.S7
}
module M {
dictionary struct S13 { f0: I8 } default { f0 = 0 }
}
module M {
struct S14 { f17: U8, f9: I8, f3: I16, f20: I64, f7: U32, f16: U64, f13: [1] U8, f31: T6, f10: F32, f26: [3] M.S13, f21: T6, f18: U64, f29: I64, f2: T6, f0: M.S10, f25: [3] U8, f22: [3] M.S10, f19: I16, f23: U8, f27: U64, f24: U16, f11: M.AaE9, f6: T6, f5: bool, f15: T6, f14: bool, f12: S4, f30: string size 34, f4: [3] K.BBS3, f1: I32, f28: U8, f8: U32, f32: I16 }
}
module M {
module N {
dictionary enum E15: I32 { K0, K1, K2, K3, K4, K5, K6 }
}
}
module M {
module N {
array A16 = [M.N.c8 + 1] I8
}
}
module M {
constant c17 = 1.5
}
module M {
struct BBS18 { f3: U8, f1: I32, f0: [1] F32, f4: S11, f2: [3] U32 }
}
module M {
constant c19 = { m3 = 2.5, m0 = 1, m1 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m4 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m6 = true, m5 = "s", m2 = "s" }
}
module M {
constant c20 = 7
}
module M {
module N {
type T21 = M.S13
}
}
module K {
port P22(ref a0: I8, a1: S11)
}
module M {
port P23(a0: M.N.A16)
}
module M {
port P24()
}
port P25()
module M {
port P26(a0: M.N.A16)
}
module M {
port P27(a0: I16, a1: I16)
}
module K {
state machine SM28 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g1 enter C1 else enter S0 }
  choice C1 { if g0 enter C2 else do { a0 } enter S0 }
  choice C2 { if g1 do { a0, a0 } enter C3 else do { a0, a0 } enter S1 }
  choice C3 { if g0 do { a0 } enter C4 else enter S4 }
  choice C4 { if g0 do { a1 } enter C5 else enter S2 }
  choice C5 { if g0 enter C6 else enter C8 }
  choice C6 { if g1 enter C7 else enter C7 }
  choice C7 { if g1 do { a0 } enter C8 else enter S1 }
  choice C8 { if g0 enter S0 else enter S2 }
  state S0 { on s3 do { a1 } enter S1
    on s0 enter C6
    on s2 enter S5
    on s4 enter S1
    on s1 if g1 enter S4 }
  state S1 { on s3 enter S2 }
  state S2 { on s4 enter S3
    on s3 if g1 enter C4
    on s1 enter C8 }
  state S3 { on s3 enter S4 }
  state S4 { on s0 enter S5
    on s1 enter S3
    on s2 enter C1
    on s4 if g1 enter S0
    initial enter Sub4
    state Sub4 }
  state S5 { on s3 enter C0
    on s1 enter C8
    on s0 if g0 enter S0
    on s2 if g0 enter S5 }
}
}
module M {
state machine BBSM29 {
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 enter C1 else enter C2 }
  choice C1 { if g0 enter C2 else enter C3 }
  choice C2 { if g0 enter C3 else enter C4 }
  choice C3 { if g0 enter C4 else enter C5 }
  choice C4 { if g0 enter C5 else enter S3 }
  choice C5 { if g0 enter S0 else enter S13 }
  state S0 { on s4 enter S1
    on s2 enter S2 }
  state S1 { on s0 enter S2 }
  state S2 { on s2 enter S3
    on s4 enter C3
    on s3 enter S9 }
  state S3 { on s0 enter S4
    on s3 enter S6
    on s2 if g0 enter S1
    on s1 enter S9
    on s4 enter S7 }
  state S4 { on s3 enter S5
    on s1 if g0 enter C1
    on s0 if g0 enter C3 }
  state S5 { on s4 enter S6
    on s1 enter C4
    on s2 enter S1
    on s0 enter S0 }
  state S6 { on s2 enter S7
    on s4 if g0 enter S1
    on s0 if g0 enter S0 }
  state S7 { on s3 enter S8
    on s2 enter S5
    on s1 if g0 enter C2
    on s4 if g0 enter C5
    on s0 enter S11 }
  state S8 { on s3 enter S9
    on s2 enter S4
    on s1 enter C1
    on s4 enter S7 }
  state S9 { on s2 enter S10
    on s1 if g0 enter S10
    on s3 if g0 enter C4
    on s4 if g0 enter S8 }
  state S10 { on s3 enter S11
    on s2 if g0 enter S10 }
  state S11 { on s4 enter S12
    on s2 if g0 enter S1 }
  state S12 { on s2 enter S13 }
  state S13 { on s1 enter S14
    on s4 if g0 enter C1
    on s0 enter S3
    initial enter Sub13
    state Sub13 }
  state S14 { on s1 enter S15
    on s3 enter S6
    initial enter Sub14
    state Sub14 }
  state S15 { on s0 enter S16
    initial enter Sub15
    state Sub15 }
  state S16 { on s0 enter C0 }
}
}
module M {
module N {
state machine SM30 {
  guard g0
  signal s0
  initial enter C0
  choice C0 { if g0 enter C1 else enter C1 }
  choice C1 { if g0 enter S0 else enter S1 }
  state S0 { on s0 enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 enter C0 }
}
}
}
module M {
state machine SM31 {
  action a0
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 enter C1 else enter S0 }
  choice C1 { if g0 enter C2 else enter S4 }
  choice C2 { if g0 do { a0 } enter C3 else do { a0, a0 } enter C4 }
  choice C3 { if g0 enter C4 else enter S3 }
  choice C4 { if g0 enter S0 else do { a0 } enter S1 }
  state S0 { on s1 enter S1
    on s4 enter S1 }
  state S1 { on s0 enter S2
    on s2 do { a0, a0 } enter C4
    on s3 if g0 enter S2
    on s4 enter C1 }
  state S2 { on s2 do { a0, a0 } enter S3
    on s3 do { a0 } }
  state S3 { on s3 enter S4
    on s0 do { a0 }
    on s2 if g0 enter S0 }
  state S4 { on s3 enter C0
    on s1 do { a0, a0 } enter C4
    on s0 if g0 enter S4
    on s2 enter S3
    on s4 enter S2 }
}
}
module K {
state machine SM32 {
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
  initial do { a1 } enter S0
  choice C0 { if g1 enter C1 else enter C2 }
  choice C1 { if g1 enter C2 else do { a1, a2 } enter S0 }
  choice C2 { if g0 enter C3 else do { a2 } enter C5 }
  choice C3 { if g1 enter C4 else enter C4 }
  choice C4 { if g0 enter C5 else enter S3 }
  choice C5 { if g0 do { a2 } enter S0 else do { a0, a2 } enter S4 }
  state S0 { on s4 enter S1 }
  state S1 { on s3 enter S2
    on s0 do { a0 } }
  state S2 { on s3 enter S3
    on s1 do { a1, a1 } enter S4 }
  state S3 { on s0 enter S4
    on s3 do { a0 }
    on s1 if g1 enter S1
    on s2 enter S2
    initial enter Sub3
    state Sub3 }
  state S4 { on s3 do { a2 } enter C0
    on s2 enter C5 }
}
}
module M {
interface If33 {
  output port x0o0: [2] M.P24
}
}
module M {
passive component C34 {
  time get port timeGetOut
  sync product recv port productRecvIn
  command recv port cmdIn
  command reg port cmdRegOut
  product get port productGetOut
  product send port productSendOut
  command resp port cmdResponseOut
  product request port productRequestOut
  param set port prmSetOut
  telemetry port tlmOut
  text event port textEventOut
  param get port prmGetOut
  event port eventOut
  output port po0: [6] K.P22
  sync input port pi1: [3] M.P23
  output port po2: [2] M.P27
  output port po3: [3] M.P27
  output port po4: [6] P25
  guarded input port pi5: [2] M.P23
  sync input port pi6: [6] M.P23
  output port po7: [6] M.P27
  output port po8: P25
  output port po9: M.P26
  output port po10: M.P26
  sync input port pi11: [3] M.P26
  sync input port pi12: M.P26
  guarded input port pi13: [2] M.P23
  output port po14: M.P26
  output port po15: [3] M.P24
  output port po16: M.P26
  sync input port pi17: [2] M.P27
  output port po18: K.P22
  guarded input port pi19: [3] M.P23
  output port po20: [6] M.P26
  output port po21: K.P22
  sync input port pi22: M.P23
  guarded input port pi23: [2] M.P26
  sync input port pi24: [1] M.P26
  output port po25: [2] M.P23
  output port po26: [3] M.P23
  sync input port pi27: [6] M.P26
  output port po28: [2] K.P22
  output port po29: [2] M.P24
  output port po30: [2] M.P23
  guarded input port pi31: P25
  guarded input port pi32: [2] P25
  import M.If33
  telemetry ch0: F32 id 0x0 update on change
  telemetry ch1: I8 id 0x3 update on change
  telemetry ch2: I8 id 0x6 update on change
  telemetry ch3: I32 id 0x9 update on change
  telemetry ch4: F64 id 0xC update on change
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1(a0: M.N.T21, a1: F64) severity diagnostic id 0x3 format "e {} {}"
  event ev2(a0: M.S2) severity activity high format "e {}"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4(a0: M.N.E15) severity activity high format "e {}"
  sync command cmd0()
  param prm0: U32 default 1
  param prm1: U64 default 1
  param prm2: U32 default 1
  param prm3: U16 default 1 id 0x9
  param prm4: U32 default 1 id 0xC
  product record rec0: K.E5
  product record rec1: I8
  product record rec2: M.S13 array
  product record rec3: M.N.T21
  product record rec4: M.N.E15 id 0xC
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
}
}
module M {
module N {
passive component C35 {
  text event port textEventOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  product request port productRequestOut
  product get port productGetOut
  param set port prmSetOut
  command recv port cmdIn
  event port eventOut
  param get port prmGetOut
  sync product recv port productRecvIn
  time get port timeGetOut
  product send port productSendOut
  telemetry port tlmOut
  guarded command cmd8(a0: F32)
  param prm3: U8 default 1
  product record rec4: U8
  import M.If33
  guarded command cmd32(a0: M.N.A16)
  event ev3(a0: U8, a1: S4) severity warning low format "e {} {}"
  product record rec0: K.T12 array
  param prm2: U64 default 1
  product record rec2: M.N.T21
  sync command cmd15(a0: U32, a1: M.S2)
  event ev2() severity diagnostic format "e"
  sync command cmd18(a0: K.E5)
  guarded command cmd28(a0: K.E5)
  product container cont1
  product container cont3
  sync command cmd12(a0: K.E5)
  sync command cmd30(a0: M.AaE9, a1: M.N.E15)
  sync command cmd24()
  telemetry ch0: I16
  guarded command cmd2()
  guarded command cmd29()
  product container cont2
  sync command cmd13(a0: U32)
  output port po4: K.P22
  guarded command cmd10(a0: M.S13)
  guarded command cmd20()
  guarded command cmd9()
  guarded command cmd14()
  product record rec1: M.S7
  event ev1(a0: M.N.T21, a1: bool) severity diagnostic format "e {} {}"
  guarded command cmd31(a0: M.N.A16, a1: K.T12)
  sync command cmd1(a0: I64, a1: F32)
  output port po3: [3] P25
  product container cont0
  event ev4(a0: M.S10, a1: F64) severity diagnostic format "e {} {}"
  sync command cmd5(a0: M.S14)
  product record rec3: I32
  guarded command cmd25()
  guarded command cmd19(a0: M.S10, a1: T6)
  sync command cmd0(a0: M.N.A16)
  guarded command cmd26(a0: M.BBS18)
  output port po2: M.P26
  sync command cmd17(a0: F64, a1: K.E5)
  guarded command cmd6()
  sync input port pi0: [6] M.P24
  product container cont4
  guarded command cmd27(a0: M.N.T21, a1: I16)
  param prm1: U8 default 1
  telemetry ch1: I32 update on change
  sync input port pi1: [3] M.P24
  guarded command cmd23(a0: I8, a1: F64)
  sync command cmd11()
  guarded command cmd16()
  sync command cmd7()
  sync command cmd22(a0: F32)
  param prm0: F32 default 1
  guarded command cmd3(a0: M.AaE9, a1: S11)
  guarded command cmd21(a0: K.E5)
  event ev0() severity activity high format "e"
  sync command cmd4(a0: K.T12, a1: I16)
}
}
}
module K {
queued component C36 {
  param get port prmGetOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  product send port productSendOut
  product request port productRequestOut
  product get port productGetOut
  text event port textEventOut
  event port eventOut
  time get port timeGetOut
  command recv port cmdIn
  telemetry port tlmOut
  command resp port cmdResponseOut
  param set port prmSetOut
  guarded command cmd1()
  product record rec12: M.AaE9
  state machine instance smi4: M.N.SM30
  product record rec9: M.N.T21
  guarded input port pi3: [6] M.P23
  sync input port pi4: [3] P25
  product record rec1: K.BBS3
  telemetry ch6: T6 update on change
  product record rec3: M.S14 array
  telemetry ch8: U8
  output port po2: K.P22
  product container cont1
  product record rec14: M.S14 array
  product record rec4: bool array
  param prm0: U16 default 1
  telemetry ch1: M.S14 update on change
  product record rec11: U8
  product record rec7: M.AaE9
  state machine instance smi2: K.SM32
  product record rec2: M.N.T21
  product record rec16: M.N.A16
  telemetry ch2: U16
  telemetry ch14: U64
  telemetry ch10: U32 update on change
  product record rec8: K.T12
  state machine instance smi1: M.N.SM30
  async command cmd0(a0: S11, a1: F64)
  sync command cmd2(a0: K.E5, a1: M.N.T21)
  telemetry ch16: bool
  guarded input port pi1: [2] M.P24
  telemetry ch11: I8
  product record rec0: bool
  state machine instance smi3: K.SM32
  product container cont2
  telemetry ch9: F32
  telemetry ch7: M.S10
  state machine instance smi0: K.SM28
  product record rec10: M.S14
  telemetry ch15: S4 update on change
  async input port pi5: [1] K.P22
  telemetry ch3: F64
  telemetry ch12: I32
  telemetry ch5: U16 update on change
  product record rec6: T6
  product container cont0
  product record rec13: U32 array
  guarded input port pi0: M.P24
  telemetry ch13: S11 update on change
  param prm1: I64 default 1
  telemetry ch4: I64
  product record rec5: M.S10
  telemetry ch0: U16
  product record rec15: I16
}
}
module M {
active component C37 {
  param set port prmSetOut
  param get port prmGetOut
  command reg port cmdRegOut
  text event port textEventOut
  product request port productRequestOut
  command recv port cmdIn
  product send port productSendOut
  telemetry port tlmOut
  event port eventOut
  sync product recv port productRecvIn
  product get port productGetOut
  time get port timeGetOut
  command resp port cmdResponseOut
  output port po0: [2] M.P23
  guarded input port pi1: [3] M.P27
  output port po2: [6] P25
  guarded input port pi3: [1] M.P23
  async input port pi4: M.P23
  sync input port pi5: [6] M.P24
  sync input port pi6: [1] M.P26
  telemetry ch0: U64 id 0x0 update on change
  telemetry ch1: M.S10 id 0x3
  telemetry ch2: S11 update on change
  telemetry ch3: M.S2 update on change
  telemetry ch4: S4 update on change
  event ev0() severity diagnostic format "e"
  event ev1() severity activity high format "e"
  event ev2(a0: K.E5) severity warning low format "e {}"
  guarded command cmd0(a0: M.S2)
  sync command cmd1(a0: M.AaE9, a1: M.S13)
  guarded command cmd2(a0: I16)
  param prm0: F32 default 1 id 0x0
  param prm1: U64 default 1 id 0x3
  param prm2: I16 default 1 id 0x6
  param prm3: U64 default 1 id 0x9
  param prm4: U16 default 1 id 0xC
  product record rec0: K.T12 array
  product record rec1: U64 id 0x3
  product record rec2: S4 id 0x6
  product record rec3: M.N.T21 array
  product record rec4: M.S13 id 0xC
  product record rec5: U8 id 0xF
  product record rec6: U64 array
  product record rec7: S11 id 0x15
  product record rec8: U16 id 0x18
  product record rec9: M.S7
  product record rec10: F32 id 0x1E
  product record rec11: M.S13 array id 0x21
  product record rec12: I32 id 0x24
  product record rec13: M.S7 id 0x27
  product record rec14: M.S7 array id 0x2A
  product record rec15: F64
  product record rec16: M.N.A16 id 0x30
  product record rec17: bool id 0x33
  product record rec18: K.E5 id 0x36
  product record rec19: T6
  product record rec20: I8 array
  product record rec21: K.T12 array
  product record rec22: I8
  product record rec23: U32
  product record rec24: I8 id 0x48
  product record rec25: M.S7
  product record rec26: M.S10 id 0x4E
  product record rec27: M.AaE9 array
  product record rec28: I32 id 0x54
  product record rec29: F64 array id 0x57
  product record rec30: F32 array
  product record rec31: T6 array id 0x5D
  product record rec32: T6
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4 id 0xC
  state machine instance smi0: M.SM31
  state machine instance smi1: M.N.SM30
  state machine instance smi2: K.SM32
  state machine instance smi3: M.BBSM29
  state machine instance smi4: K.SM32
  state machine instance smi5: M.BBSM29
  state machine instance smi6: M.BBSM29
  state machine instance smi7: M.BBSM29
  state machine instance smi8: K.SM32
}
}
module M {
queued component C38 {
  telemetry port tlmOut
  param set port prmSetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  event port eventOut
  product get port productGetOut
  sync product recv port productRecvIn
  product send port productSendOut
  time get port timeGetOut
  param get port prmGetOut
  text event port textEventOut
  product request port productRequestOut
  command recv port cmdIn
  param prm2: I32 default 1
  telemetry ch1: U32
  product record rec0: I64
  state machine instance smi3: M.N.SM30
  async command cmd2()
  telemetry ch3: F32 update on change
  product record rec4: K.E5
  param prm1: I32 default 1
  telemetry ch2: M.S14 update on change
  output port po2: [3] M.P26
  state machine instance smi2: K.SM28
  event ev0(a0: F64, a1: M.S7) severity activity high format "e {} {}"
  product container cont0
  event ev2(a0: I32, a1: I64) severity diagnostic format "e {} {}"
  async command cmd1(a0: bool, a1: M.N.E15)
  product record rec2: M.N.A16 array
  event ev3() severity activity high format "e"
  output port po3: P25
  telemetry ch5: S11
  output port po4: [3] K.P22
  sync command cmd0(a0: M.S10, a1: K.BBS3)
  product record rec3: M.N.A16
  product container cont1
  state machine instance smi4: K.SM28
  product container cont3
  param prm0: F32 default 1
  product container cont2
  telemetry ch4: F32 update on change
  telemetry ch0: M.BBS18
  product record rec6: U32 array
  state machine instance smi0: M.SM31
  guarded input port pi8: [6] M.P23
  async input port pi1: K.P22
  state machine instance smi1: K.SM28
  output port po5: [2] M.P24
  output port po7: M.P23
  product record rec5: I16
  param prm3: I32 default 1
  output port po0: [3] P25
  event ev1(a0: U8, a1: U32) severity activity high format "e {} {}"
  output port po6: [3] P25
  product record rec1: K.E5
  product container cont4
  event ev4(a0: S4, a1: K.BBS3) severity activity high format "e {} {}"
  param prm4: F64 default 1
}
}
queued component C39 {
  product send port productSendOut
  command recv port cmdIn
  product request port productRequestOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  event port eventOut
  param get port prmGetOut
  product get port productGetOut
  param set port prmSetOut
  text event port textEventOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  time get port timeGetOut
  output port po0: K.P22
  guarded input port pi1: [2] M.P23
  sync input port pi2: [2] M.P26
  output port po3: [1] K.P22
  sync input port pi4: M.P24
  output port po5: [1] K.P22
  output port po6: [3] M.P23
  output port po7: [2] M.P26
  output port po8: [1] K.P22
  async command NOP
  telemetry ch0: M.N.T21 id 0x0 update on change
  telemetry ch1: F64 id 0x3
  telemetry ch2: M.S14 id 0x6 update on change
  telemetry ch3: U32 id 0x9
  telemetry ch4: U32
  event ev0() severity warning low id 0x0 format "e"
  event ev1(a0: M.N.A16, a1: M.S7) severity diagnostic id 0x3 format "e {} {}"
  event ev2(a0: F64) severity diagnostic id 0x6 format "e {}"
  event ev3(a0: K.E5) severity activity high id 0x9 format "e {}"
  event ev4(a0: I16) severity diagnostic format "e {}"
  event ev5(a0: K.BBS3) severity activity high format "e {}"
  event ev6(a0: M.BBS18, a1: string) severity activity high format "e {} {}"
  event ev7() severity activity high format "e"
  event ev8(a0: U64, a1: F64) severity diagnostic format "e {} {}"
  event ev9(a0: string size 20) severity diagnostic id 0x1B format "e {}"
  event ev10(a0: U32, a1: F32) severity diagnostic id 0x1E format "e {} {}"
  event ev11(a0: F64) severity diagnostic format "e {}"
  event ev12() severity warning low format "e"
  event ev13() severity activity high format "e"
  event ev14(a0: I16) severity warning low format "e {}"
  event ev15(a0: M.AaE9, a1: U8) severity warning low format "e {} {}"
  event ev16() severity activity high id 0x30 format "e"
  event ev17(a0: M.N.E15) severity warning low id 0x33 format "e {}"
  event ev18(a0: U32, a1: bool) severity diagnostic id 0x36 format "e {} {}"
  event ev19() severity activity high format "e"
  event ev20() severity warning low id 0x3C format "e"
  event ev21(a0: I64, a1: M.S10) severity activity high format "e {} {}"
  event ev22(a0: U16, a1: M.S10) severity activity high id 0x42 format "e {} {}"
  event ev23() severity activity high format "e"
  event ev24() severity warning low format "e"
  event ev25(a0: I32, a1: M.AaE9) severity warning low format "e {} {}"
  event ev26(a0: F64) severity diagnostic format "e {}"
  event ev27(a0: U16, a1: M.S7) severity diagnostic id 0x51 format "e {} {}"
  event ev28(a0: F64, a1: I16) severity activity high id 0x54 format "e {} {}"
  event ev29(a0: bool) severity warning low id 0x57 format "e {}"
  event ev30() severity activity high format "e"
  event ev31(a0: M.S13) severity warning low format "e {}"
  event ev32(a0: bool, a1: M.AaE9) severity warning low id 0x60 format "e {} {}"
  event ev33(a0: M.N.A16, a1: M.S7) severity diagnostic format "e {} {}"
  guarded command cmd0(a0: U8)
  async command cmd1(a0: M.N.T21, a1: bool)
  guarded command cmd2()
  async command cmd3(a0: M.N.T21, a1: U8)
  sync command cmd4()
  param prm0: U32 default 1 id 0x0
  param prm1: F64 default 1 id 0x3
  param prm2: F32 default 1 id 0x6
  product record rec0: S4
  product record rec1: I64 id 0x3
  product record rec2: I8 id 0x6
  product record rec3: M.N.E15 id 0x9
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6
  product container cont7
  product container cont8
  product container cont9
  product container cont10
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13
  product container cont14
  product container cont15 id 0x2D
  product container cont16
  product container cont17
  product container cont18 id 0x36
  product container cont19
  product container cont20
  product container cont21 id 0x3F
  product container cont22 id 0x42
  product container cont23
  product container cont24
  product container cont25 id 0x4B
  product container cont26
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29 id 0x57
  product container cont30 id 0x5A
  product container cont31
  product container cont32 id 0x60
  internal port ip0(a0: T6)
  internal port ip1()
  internal port ip2(a0: M.S14, a1: I16)
  internal port ip3(a0: I32)
  internal port ip4()
  internal port ip5(a0: K.T12)
  internal port ip6()
  internal port ip7(a0: F32)
  internal port ip8(a0: M.S2, a1: M.BBS18)
}
module M {
instance i40: M.C34 base id 0x10000
}
module K {
instance i41: M.C34 base id 0x20000
}
module M {
instance i42: K.C36 base id 0x30000 queue size 10
}
module M {
module N {
instance i43: M.N.C35 base id 0x40000
}
}
module M {
instance i44: K.C36 base id 0x50000 queue size 10
}
module M {
instance BBi45: M.C38 base id 0x60000 queue size 10
}
instance i46: M.C34 base id 0x70000
module M {
instance i47: C39 base id 0x80000 queue size 10
}
module M {
module N {
instance i48: M.C37 base id 0x90000 queue size 10 stack size 1024 priority 5
}
}
module K {
instance i49: M.C38 base id 0xA0000 queue size 10
}
instance i50: M.C34 base id 0xB0000
module M {
instance i51: M.C34 base id 0xC0000
}
module M {
deployment topology Top52 {
  instance M.i51
  instance M.i44
  instance K.i41
  instance M.i47
  instance i50
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    M.i44.po2 -> M.i44.pi5
    i50.po2[0] -> i50.pi17
  }
  connections G1 {

  }
}
}
module M {
deployment topology Top53 {
  instance M.N.i48
  instance M.i51
  instance K.i49
  instance i46
  instance M.i47
  instance M.i42
  instance M.i44
  instance K.i41
  instance M.N.i43
  instance M.BBi45
  instance M.i40
  instance i50
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog
  connections G0 {
    M.i47.po3 -> M.i42.pi5[0]
    M.i42.po2 -> M.i44.pi5[0]
    M.N.i48.po0[0] -> M.i40.pi1[0]
    M.i51.po14 -> K.i41.pi11
    M.i47.po5[0] -> M.i42.pi5
    M.i47.po7[0] -> M.i51.pi11
    K.i41.po10 -> M.i47.pi2[0]
    M.N.i48.po0 -> i50.pi5
    M.i44.po2 -> M.i42.pi5
  }
}
}
