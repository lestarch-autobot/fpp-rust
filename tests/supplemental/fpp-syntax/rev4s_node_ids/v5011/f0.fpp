module M {
struct S1 { f8: I64, f3: I8, f2: I64, f4: U64, f16: [2] I16, f9: F32, f0: [2] F64, f13: I8, f11: U64, f7: I64, f10: U64, f12: [2] I64, f15: string size 9, f14: [3] U64, f5: U16, f1: [1] bool, f6: [2] U64 }
}
module M {
dictionary constant c2 = 1.5
}
dictionary struct S3 { f2: U32, f5: U8, f3: U64, f1: U32, f0: U64, f6: I32, f4: U8 }
module M {
dictionary constant c4 = 7
}
module M {
module N {
struct S5 { f0: S3 }
}
}
module M {
module N {
constant c6 = 7
}
}
module K {
type T7 = S3
}
module M {
enum E8: I32 { K0 }
}
module M {
module N {
dictionary struct S9 { f7: I32, f2: F32, f12: I16, f3: U16, f6: I8, f5: [3] I16, f4: U64, f16: U8, f0: U64, f9: I32, f15: [2] S3, f10: I16, f8: M.E8, f13: F64, f14: M.N.S5, f11: F64, f1: [3] U16 }
}
}
module M {
constant c10 = M.N.c6
}
module K {
dictionary enum E11: I32 { K0, K1, K2, K3, K4, K5, K6 }
}
module M {
constant Aac12 = K.E11.K1
}
module M {
module N {
constant c13 = M.N.c6
}
}
dictionary type BBT14 = M.N.S5
module M {
dictionary struct S15 { f0: [1] S3, f1: U64, f4: F32, f2: I16, f3: U32, f5: [2] K.E11, f6: U8 }
}
module M {
enum E16 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32 }
}
module M {
dictionary constant BBc17 = 36
}
module M {
module N {
constant c18 = K.E11.K2
}
}
module M {
dictionary struct S19 { f0: U32, f2: U8, f7: U8, f1: I64, f6: M.E8, f4: [3] U16, f8: K.T7, f3: [3] I32, f5: [3] M.S1 }
}
dictionary enum BBE20 { K0, K1, K2, K3, K4, K5, K6 }
module M {
module N {
dictionary type T21 = bool
}
}
module M {
enum BBE22: U8 { K0 }
}
module M {
dictionary struct S23 { f4: U64, f2: U64, f3: K.T7, f1: F64, f5: BBE20, f0: M.E16, f6: [1] U64 }
}
module K {
array A24 = [3] I32
}
module M {
port P25()
}
module M {
port P26(a0: S3)
}
module M {
module N {
state machine SM27 {
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  initial enter S0
  state S0 { on s3 enter S1
    on s5 if g0 enter S0 }
  state S1 { on s1 enter S1
    on s6 if g0 enter S1 }
}
}
}
module K {
state machine SM28 {
  action a0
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
  signal s33
  initial do { a0 } enter C0
  choice C0 { if g0 enter C1 else enter C1 }
  choice C1 { if g1 enter S0 else enter S8 }
  state S0 { on s28 enter S1
    on s7 do { a0 }
    on s8 enter C1 }
  state S1 { on s16 enter S2
    on s21 if g1 enter C0
    on s14 if g1 enter S3
    on s15 do { a0 } }
  state S2 { on s7 do { a0, a0 } enter S3
    on s19 do { a0 }
    on s0 enter S3
    on s8 if g1 do { a0, a0 } enter C1
    on s10 do { a0, a0 } enter S8
    on s32 if g1 enter S8 }
  state S3 { on s28 enter S4 }
  state S4 { on s27 do { a0, a0 } enter S5 }
  state S5 { on s17 do { a0 } enter S6
    on s21 do { a0 } }
  state S6 { on s3 enter S7 }
  state S7 { on s0 enter S8
    on s22 do { a0 } }
  state S8 { on s27 enter C0
    on s25 if g0 enter S1
    on s32 enter S4
    on s3 do { a0 }
    on s18 if g0 enter C0
    on s4 do { a0 } }
}
}
module M {
queued component C29 {
  sync product recv port productRecvIn
  command reg port cmdRegOut
  param get port prmGetOut
  text event port textEventOut
  telemetry port tlmOut
  event port eventOut
  time get port timeGetOut
  product request port productRequestOut
  product get port productGetOut
  product send port productSendOut
  command resp port cmdResponseOut
  command recv port cmdIn
  param set port prmSetOut
  async command cmd1()
  guarded command cmd0()
  event ev1() severity diagnostic format "e"
  telemetry ch0: U32 update on change
  guarded input port pi2: [3] M.P26
  product container cont1
  product record rec6: U8
  state machine instance smi3: K.SM28
  telemetry ch7: I8
  param prm5: I32 default 1
  event ev4(a0: M.E16) severity warning low format "e {}"
  param prm0: F32 default 1
  param prm1: I64 default 1
  internal port ip0()
  state machine instance smi1: M.N.SM27
  internal port ip4()
  telemetry ch10: F64
  telemetry ch8: F64 update on change
  param prm8: F32 default 1
  internal port ip1(a0: I16, a1: M.S19)
  guarded command cmd2()
  state machine instance smi0: M.N.SM27
  param prm7: F32 default 1
  product record rec0: F32 array
  telemetry ch11: F64 update on change
  event ev5(a0: U32) severity warning low format "e {}"
  internal port ip2()
  telemetry ch3: K.A24
  output port po0: [2] M.P25
  telemetry ch4: M.BBE22 update on change
  product container cont0
  event ev3(a0: M.S19) severity diagnostic format "e {}"
  param prm4: U32 default 1
  product record rec1: K.T7
  telemetry ch1: K.T7
  internal port ip8(a0: M.N.S9)
  param prm3: U16 default 1
  telemetry ch9: M.E16 update on change
  state machine instance smi4: M.N.SM27
  event ev2() severity diagnostic format "e"
  param prm6: F64 default 1
  internal port ip6(a0: M.N.S9, a1: S3)
  telemetry ch2: U8 update on change
  product record rec3: F32 array
  telemetry ch6: F64 update on change
  product record rec5: U8
  product record rec2: M.S19
  state machine instance smi2: K.SM28
  event ev6(a0: M.E8, a1: M.N.S9) severity diagnostic format "e {} {}"
  async command NOP
  product record rec4: F64
  telemetry ch5: bool
  internal port ip3(a0: U32)
  event ev0() severity activity high format "e"
  internal port ip7(a0: U64)
  internal port ip5()
  state machine instance smi5: K.SM28
  param prm2: I8 default 1
  guarded input port pi1: [6] M.P26
}
}
queued component BBC30 {
  product get port productGetOut
  command resp port cmdResponseOut
  product send port productSendOut
  telemetry port tlmOut
  command recv port cmdIn
  event port eventOut
  param set port prmSetOut
  product request port productRequestOut
  time get port timeGetOut
  text event port textEventOut
  param get port prmGetOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  sync input port pi0: [3] M.P26
  async input port pi1: [6] M.P25
  async input port pi2: [6] M.P26
  guarded input port pi3: M.P25
  sync input port pi4: [1] M.P26
  output port po5: M.P26
  output port po6: [3] M.P25
  output port po7: [6] M.P26
  output port po8: [2] M.P25
  output port po9: [3] M.P26
  output port po10: [6] M.P26
  output port po11: M.P26
  telemetry ch0: string id 0x0 update on change
  telemetry ch1: U8 id 0x3
  telemetry ch2: F32 id 0x6
  telemetry ch3: U64
  telemetry ch4: U16 update on change
  telemetry ch5: I16 id 0xF
  telemetry ch6: U8
  telemetry ch7: F64
  telemetry ch8: U32 update on change
  telemetry ch9: M.BBE22 id 0x1B
  telemetry ch10: K.A24 update on change
  telemetry ch11: U64 update on change
  telemetry ch12: K.A24 id 0x24 update on change
  telemetry ch13: U16 id 0x27
  telemetry ch14: U32 id 0x2A update on change
  telemetry ch15: S3 id 0x2D
  telemetry ch16: F32
  telemetry ch17: I8
  telemetry ch18: U8
  telemetry ch19: M.N.S9 update on change
  telemetry ch20: K.T7
  telemetry ch21: I64 id 0x3F
  telemetry ch22: M.N.T21 id 0x42
  telemetry ch23: F64 id 0x45
  telemetry ch24: M.BBE22 id 0x48
  telemetry ch25: string
  telemetry ch26: U32 id 0x4E update on change
  telemetry ch27: M.N.T21
  telemetry ch28: U16
  telemetry ch29: U32
  telemetry ch30: U32
  telemetry ch31: I16
  telemetry ch32: M.E8
  telemetry ch33: I64
  event ev0() severity activity high id 0x0 format "e"
  event ev1() severity diagnostic id 0x3 format "e"
  event ev2(a0: M.S23, a1: U64) severity diagnostic id 0x6 format "e {} {}"
  event ev3(a0: U8) severity diagnostic id 0x9 format "e {}"
  event ev4(a0: M.N.T21, a1: M.N.S5) severity activity high id 0xC format "e {} {}"
  event ev5(a0: I8, a1: BBT14) severity warning low id 0xF format "e {} {}"
  event ev6(a0: BBT14) severity activity high id 0x12 format "e {}"
  event ev7() severity activity high id 0x15 format "e"
  event ev8(a0: M.S19) severity activity high format "e {}"
  event ev9(a0: M.N.S9) severity warning low id 0x1B format "e {}"
  event ev10(a0: K.T7) severity diagnostic format "e {}"
  event ev11(a0: I32) severity activity high id 0x21 format "e {}"
  event ev12(a0: F64, a1: I32) severity activity high format "e {} {}"
  event ev13(a0: string size 21) severity diagnostic id 0x27 format "e {}"
  event ev14() severity warning low id 0x2A format "e"
  event ev15() severity diagnostic id 0x2D format "e"
  event ev16(a0: U16) severity activity high id 0x30 format "e {}"
  event ev17() severity activity high id 0x33 format "e"
  event ev18(a0: string) severity diagnostic id 0x36 format "e {}"
  event ev19(a0: M.S15) severity diagnostic id 0x39 format "e {}"
  event ev20(a0: I16, a1: I8) severity warning low format "e {} {}"
  event ev21(a0: K.A24) severity diagnostic format "e {}"
  event ev22() severity warning low format "e"
  event ev23(a0: K.E11) severity activity high id 0x45 format "e {}"
  event ev24(a0: I64, a1: K.A24) severity warning low format "e {} {}"
  event ev25() severity warning low id 0x4B format "e"
  event ev26(a0: BBE20, a1: F64) severity diagnostic format "e {} {}"
  event ev27() severity diagnostic format "e"
  event ev28() severity diagnostic format "e"
  event ev29(a0: I8) severity warning low format "e {}"
  event ev30(a0: U8) severity activity high id 0x5A format "e {}"
  event ev31(a0: K.E11) severity activity high format "e {}"
  event ev32(a0: U64) severity activity high format "e {}"
  sync command cmd0()
  sync command cmd1()
  guarded command cmd2(a0: U64)
  guarded command cmd3()
  sync command cmd4(a0: U32, a1: M.E16)
  guarded command cmd5()
  sync command cmd6()
  sync command cmd7(a0: U64, a1: M.S15)
  sync command cmd8(a0: M.S15)
  param prm0: F64 default 1
  param prm1: F64 default 1 id 0x3
  param prm2: U32 default 1
  param prm3: U16 default 1 id 0x9
  param prm4: U8 default 1 id 0xC
  param prm5: I16 default 1 id 0xF
  param prm6: I8 default 1
  param prm7: U64 default 1 id 0x15
  param prm8: F64 default 1
  param prm9: F32 default 1 id 0x1B
  param prm10: I32 default 1
  param prm11: F64 default 1
  param prm12: I8 default 1 id 0x24
  param prm13: U32 default 1
  param prm14: I16 default 1
  param prm15: I64 default 1
  param prm16: I8 default 1 id 0x30
  param prm17: U8 default 1
  param prm18: F64 default 1
  param prm19: F64 default 1
  param prm20: I64 default 1
  param prm21: F64 default 1
  param prm22: I32 default 1 id 0x42
  param prm23: I64 default 1 id 0x45
  param prm24: I16 default 1
  param prm25: I32 default 1
  param prm26: F32 default 1 id 0x4E
  param prm27: F64 default 1
  param prm28: F32 default 1
  param prm29: U8 default 1 id 0x57
  param prm30: I32 default 1 id 0x5A
  param prm31: U8 default 1 id 0x5D
  param prm32: I8 default 1
  param prm33: I64 default 1 id 0x63
  product record rec0: M.S15
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  internal port ip0(a0: K.A24, a1: S3)
  state machine instance smi0: M.N.SM27
  state machine instance smi1: K.SM28
  state machine instance smi2: K.SM28
  state machine instance smi3: M.N.SM27
  state machine instance smi4: K.SM28
  state machine instance smi5: K.SM28
}
module K {
passive component AaC31 {
  product request port productRequestOut
  command recv port cmdIn
  command reg port cmdRegOut
  sync product recv port productRecvIn
  time get port timeGetOut
  param set port prmSetOut
  telemetry port tlmOut
  product send port productSendOut
  param get port prmGetOut
  text event port textEventOut
  product get port productGetOut
  command resp port cmdResponseOut
  event port eventOut
  output port po0: [6] M.P25
  output port po1: [1] M.P25
  sync input port pi2: [6] M.P25
  output port po3: M.P26
  output port po4: M.P26
  output port po5: [6] M.P25
  output port po6: [2] M.P26
  output port po7: M.P25
  sync input port pi8: M.P26
  output port po9: [2] M.P26
  output port po10: [1] M.P25
  output port po11: [1] M.P25
  sync input port pi12: M.P25
  sync input port pi13: [2] M.P25
  guarded input port pi14: M.P25
  sync input port pi15: [1] M.P26
  output port po16: M.P25
  telemetry ch0: I8 id 0x0 update on change
  event ev0(a0: F32) severity warning low id 0x0 format "e {}"
  event ev1() severity activity high format "e"
  event ev2() severity activity high id 0x6 format "e"
  event ev3(a0: F64) severity diagnostic id 0x9 format "e {}"
  event ev4(a0: I64) severity warning low id 0xC format "e {}"
  event ev5() severity activity high format "e"
  sync command cmd0()
  guarded command cmd1(a0: M.N.S5, a1: M.N.S9)
  sync command cmd2(a0: M.S1)
  guarded command cmd3(a0: M.N.S9, a1: U32)
  sync command cmd4()
  sync command cmd5()
  guarded command cmd6(a0: K.A24)
  param prm0: U32 default 1
  param prm1: U64 default 1
  param prm2: I32 default 1 id 0x6
  param prm3: F32 default 1
  param prm4: I8 default 1
  param prm5: F32 default 1
  param prm6: I16 default 1
  product record rec0: S3
  product record rec1: M.E16
  product record rec2: M.S19
  product record rec3: M.E16 id 0x9
  product record rec4: BBT14
  product record rec5: S3 array
  product record rec6: M.E8 id 0x12
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
}
}
active component C32 {
  time get port timeGetOut
  event port eventOut
  param get port prmGetOut
  command reg port cmdRegOut
  text event port textEventOut
  command recv port cmdIn
  product request port productRequestOut
  product get port productGetOut
  param set port prmSetOut
  product send port productSendOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  event ev2(a0: M.N.S9) severity diagnostic format "e {}"
  telemetry ch32: F64 update on change
  product container cont0
  product record rec6: K.T7
  event ev8() severity activity high format "e"
  event ev4() severity diagnostic format "e"
  telemetry ch12: I8 update on change
  telemetry ch3: I32 update on change
  state machine instance smi4: M.N.SM27
  output port po1: M.P25
  async command NOP
  telemetry ch25: F32
  product record rec15: M.N.S5 array
  product record rec14: string array
  param prm4: U8 default 1
  telemetry ch7: M.S1 update on change
  telemetry ch11: S3 update on change
  state machine instance smi8: K.SM28
  telemetry ch29: U64 update on change
  state machine instance smi2: M.N.SM27
  product container cont1
  event ev3(a0: M.N.S9, a1: string) severity warning low format "e {} {}"
  telemetry ch6: F64 update on change
  event ev11(a0: U8, a1: M.S1) severity diagnostic format "e {} {}"
  event ev6(a0: K.E11) severity warning low format "e {}"
  param prm5: I8 default 1
  telemetry ch22: I32 update on change
  state machine instance smi6: M.N.SM27
  output port po0: [2] M.P26
  telemetry ch19: M.S19 update on change
  product record rec2: K.T7
  product container cont4
  product record rec3: M.N.S5
  telemetry ch14: U32
  state machine instance smi0: K.SM28
  product container cont5
  product record rec12: I16
  state machine instance smi7: K.SM28
  telemetry ch33: S3
  param prm0: F64 default 1
  telemetry ch23: M.N.S9
  product record rec13: M.N.S9
  product record rec9: M.S19 array
  state machine instance smi1: K.SM28
  event ev10() severity warning low format "e"
  telemetry ch15: I32 update on change
  event ev9(a0: U64) severity activity high format "e {}"
  event ev0() severity warning low format "e"
  telemetry ch28: I16
  telemetry ch5: U64 update on change
  telemetry ch24: M.S1
  event ev1(a0: BBE20, a1: string size 39) severity warning low format "e {} {}"
  state machine instance smi5: K.SM28
  param prm1: I64 default 1
  async command cmd1(a0: M.E8)
  telemetry ch16: K.E11
  telemetry ch1: I64 update on change
  product record rec4: U16
  state machine instance smi3: M.N.SM27
  telemetry ch10: M.N.S9
  telemetry ch2: M.S19 update on change
  telemetry ch21: U64 update on change
  telemetry ch18: F64 update on change
  product record rec1: I64
  guarded command cmd2(a0: U32, a1: M.S23)
  telemetry ch30: F64
  product record rec8: K.A24
  product record rec0: BBE20
  product record rec16: M.S15
  telemetry ch31: K.E11
  telemetry ch4: M.N.S5 update on change
  sync command cmd0()
  event ev7(a0: F32, a1: BBE20) severity diagnostic format "e {} {}"
  product record rec11: I64 array
  product container cont2
  telemetry ch9: U8
  product container cont3
  telemetry ch17: F32 update on change
  event ev5(a0: F32) severity activity high format "e {}"
  telemetry ch27: K.E11
  product record rec5: I64
  param prm3: F64 default 1
  telemetry ch13: U64
  param prm2: I16 default 1
  telemetry ch0: I64
  telemetry ch20: F64 update on change
  telemetry ch8: BBT14
  param prm6: U64 default 1
  telemetry ch26: I8 update on change
  product record rec10: M.N.S5
  product record rec7: I32 array
}
passive component C33 {
  product send port productSendOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  product request port productRequestOut
  command recv port cmdIn
  text event port textEventOut
  command reg port cmdRegOut
  product get port productGetOut
  event port eventOut
  param set port prmSetOut
  param get port prmGetOut
  time get port timeGetOut
  sync product recv port productRecvIn
  output port po0: [2] M.P26
  output port po1: [3] M.P26
  guarded input port pi2: [2] M.P25
  sync input port pi3: M.P25
  output port po4: [1] M.P26
  sync input port pi5: [1] M.P26
  guarded input port pi6: [3] M.P25
  telemetry ch0: I32 update on change
  telemetry ch1: K.T7
  telemetry ch2: U64 id 0x6 update on change
  telemetry ch3: M.N.S9
  telemetry ch4: U8
  telemetry ch5: U64 update on change
  telemetry ch6: U8 id 0x12
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1() severity activity high format "e"
  event ev2(a0: string size 35, a1: BBT14) severity diagnostic id 0x6 format "e {} {}"
  event ev3(a0: M.N.S5) severity activity high id 0x9 format "e {}"
  event ev4(a0: M.S15, a1: M.S23) severity activity high format "e {} {}"
  event ev5() severity warning low format "e"
  event ev6(a0: K.T7, a1: U16) severity diagnostic id 0x12 format "e {} {}"
  event ev7() severity diagnostic id 0x15 format "e"
  event ev8(a0: S3, a1: S3) severity warning low id 0x18 format "e {} {}"
  event ev9(a0: M.S1, a1: I32) severity diagnostic id 0x1B format "e {} {}"
  event ev10() severity diagnostic id 0x1E format "e"
  event ev11(a0: K.T7) severity diagnostic id 0x21 format "e {}"
  event ev12() severity activity high id 0x24 format "e"
  event ev13() severity activity high id 0x27 format "e"
  event ev14(a0: F32, a1: I16) severity activity high id 0x2A format "e {} {}"
  event ev15(a0: F64, a1: K.A24) severity warning low id 0x2D format "e {} {}"
  event ev16(a0: string size 11, a1: K.E11) severity diagnostic id 0x30 format "e {} {}"
  event ev17(a0: F32, a1: U16) severity diagnostic format "e {} {}"
  event ev18() severity warning low format "e"
  event ev19() severity activity high id 0x39 format "e"
  event ev20(a0: F32) severity diagnostic id 0x3C format "e {}"
  event ev21() severity diagnostic format "e"
  event ev22() severity activity high id 0x42 format "e"
  event ev23() severity activity high format "e"
  event ev24(a0: M.N.T21) severity diagnostic id 0x48 format "e {}"
  event ev25(a0: string, a1: I64) severity warning low id 0x4B format "e {} {}"
  event ev26(a0: BBE20, a1: S3) severity diagnostic format "e {} {}"
  event ev27(a0: K.E11) severity diagnostic format "e {}"
  event ev28() severity diagnostic id 0x54 format "e"
  event ev29(a0: M.S23) severity diagnostic id 0x57 format "e {}"
  event ev30() severity warning low id 0x5A format "e"
  event ev31(a0: S3) severity warning low id 0x5D format "e {}"
  event ev32(a0: M.E8) severity warning low format "e {}"
  sync command cmd0()
  guarded command cmd1(a0: M.N.S9)
  guarded command cmd2(a0: M.S1)
  sync command cmd3(a0: M.S15, a1: K.T7)
  sync command cmd4(a0: BBE20)
  guarded command cmd5()
  guarded command cmd6(a0: string size 31, a1: U32)
  sync command cmd7(a0: BBT14)
  guarded command cmd8(a0: U8)
  param prm0: I8 default 1
  param prm1: I16 default 1
  param prm2: I16 default 1
  product record rec0: M.S23
  product record rec1: U8 array
  product container cont0
  product container cont1
}
module M {
instance i34: K.AaC31 base id 0x10000
}
instance i35: K.AaC31 base id 0x20000
module M {
instance i36: C33 base id 0x30000
}
module M {
instance i37: C33 base id 0x40000
}
module M {
module N {
instance i38: C33 base id 0x50000
}
}
module M {
module N {
instance i39: K.AaC31 base id 0x60000
}
}
module M {
instance i40: M.C29 base id 0x70000 queue size 10
}
module M {
instance BBi41: K.AaC31 base id 0x80000
}
instance i42: BBC30 base id 0x90000 queue size 10
instance i43: C33 base id 0xA0000
module M {
instance i44: C32 base id 0xB0000 queue size 10 stack size 1024 priority 5
}
module M {
instance BBi45: K.AaC31 base id 0xC0000
}
module M {
deployment topology Top46 {
  instance i42
  instance M.N.i39
  instance M.i37
  instance M.BBi45
  instance M.i44
  instance i35
  instance M.i36
  instance i43
  instance M.N.i38
  instance M.BBi41
  instance M.i34
  instance M.i40
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  connections G0 {
    M.BBi41.po16 -> i43.pi3[0]
    i35.po16 -> M.i37.pi6
    M.i40.po0 -> M.i34.pi14
    M.i44.po0[0] -> M.i34.pi8
    M.i44.po1 -> M.i37.pi3[0]
    M.i34.po10 -> M.i37.pi2[1]
    i43.po4[0] -> i42.pi0
  }
  connections G1 {
    M.i44.po0[1] -> M.BBi41.pi8
    M.i37.po1 -> i43.pi5
    i43.po0 -> M.i34.pi15
    M.i40.po0 -> M.i34.pi2[3]
    M.i37.po1[1] -> M.i40.pi2[1]
    M.i37.po1[2] -> M.BBi41.pi15[0]
    M.N.i39.po6 -> M.BBi41.pi8[0]
    M.N.i39.po4[0] -> i42.pi4[0]
    i43.po1 -> M.i40.pi2
    M.i34.po7 -> M.BBi45.pi12[0]
    M.BBi41.po6[0] -> M.BBi41.pi15
    M.i37.po0[0] -> M.i36.pi5
    M.N.i38.po1[0] -> M.i40.pi1
    M.N.i38.po0 -> M.BBi45.pi15[0]
    M.i37.po0 -> M.N.i39.pi15
    i42.po5[0] -> i42.pi0
    i42.po7 -> M.i34.pi15[0]
    M.BBi45.po5 -> M.i36.pi3[0]
    M.i36.po1[0] -> M.N.i39.pi8[0]
    M.i34.po1 -> M.i36.pi2
    i43.po0[1] -> M.i40.pi1
    M.N.i39.po10 -> i35.pi13
    M.BBi45.po3 -> M.BBi41.pi15[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      i42.ch11
      i42.ch19
      M.i36.ch1
      i42.ch28
      i42.ch25
      i42.ch16
      i42.ch20
      M.i36.ch3
      i42.ch15
      M.i44.ch27
    }
    packet Pk1 group 3 {
      i42.ch3
      i42.ch26
      i42.ch31
      M.i40.ch8
      M.i44.ch18
      i42.ch29
      M.i44.ch10
      M.i44.ch15
      M.i37.ch5
    }
    packet Pk2 group 3 {
      M.i44.ch12
      M.N.i39.ch0
      M.i44.ch26
      M.i36.ch6
      M.i40.ch3
      M.i44.ch13
      M.i44.ch20
      i43.ch0
      M.i44.ch24
    }
    packet Pk3 group 0 {
      M.i37.ch4
      M.i44.ch22
      i43.ch1
      M.N.i38.ch0
      M.i44.ch7
      i42.ch27
      i43.ch3
      i42.ch14
      i43.ch2
    }
    packet Pk4 id 8 group 2 {
      M.i44.ch2
      i42.ch22
      M.i44.ch14
      M.i37.ch2
      M.N.i38.ch6
      M.i44.ch9
      M.i44.ch11
      M.i44.ch1
      i35.ch0
      M.i44.ch14
    }
  } omit {
    M.N.i38.ch2
    M.i40.ch2
    i42.ch0
    M.i44.ch8
    i42.ch21
    M.BBi45.ch0
    M.i37.ch6
    M.i37.ch1
    i42.ch17
    M.i44.ch6
    M.BBi41.ch0
    i42.ch12
    M.i44.ch5
    M.i44.ch4
    M.i44.ch28
    M.i44.ch19
    M.i36.ch5
    i42.ch33
    i42.ch8
    i42.ch10
    M.i40.ch11
    M.i40.ch7
    M.i40.ch10
    M.i37.ch0
    M.i44.ch23
    M.i40.ch4
    M.i40.ch6
    i42.ch5
    i42.ch6
    M.i40.ch9
    i42.ch30
    M.i40.ch1
    M.i36.ch2
    i42.ch9
    M.N.i38.ch4
    M.i44.ch32
    M.i37.ch3
    i42.ch18
    M.i44.ch3
    M.i44.ch25
    M.i44.ch0
    M.i44.ch29
    i42.ch24
    i43.ch5
    i43.ch4
    M.N.i38.ch1
    M.i44.ch16
    M.i40.ch5
    i42.ch32
    M.i34.ch0
    M.i44.ch33
    M.i36.ch4
    i42.ch1
    M.i44.ch21
    i42.ch13
    M.i40.ch0
    M.N.i38.ch5
    M.N.i38.ch3
    M.i44.ch31
    M.i44.ch30
    i42.ch23
    M.i36.ch0
    i43.ch6
    M.i44.ch17
    i42.ch4
    i42.ch2
    i42.ch7
  }
}
}
module M {
topology Top47 {
  instance M.N.i39
  instance M.BBi45
  instance M.i37
  instance i35
  instance M.N.i38
  instance M.i34
  connections G0 {
    M.N.i38.po0 -> M.i34.pi15[0]
    M.N.i38.po1 -> M.BBi45.pi15
    M.N.i39.po6 -> M.N.i38.pi5[0]
  }
}
}
include "inc.fppi"
module M {
module N {
deployment topology Top49 {
  instance i35
  instance M.BBi45
  instance M.i44
  instance M.i36
  instance M.BBi41
  instance i43
  instance M.i34
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { i43, M.BBi45, i35, M.i34, M.BBi41, M.i36, M.i44 }
  event connections instance Fx.evLog { i35, M.BBi45, M.i34, M.i36, i43, M.i44, M.BBi41 }
  text event connections instance Fx.txtLog
  param connections instance Fx.prmDb { M.i44, i43, M.BBi45, M.BBi41, i35, M.i34, M.i36 }
  connections G0 {
    i43.po0 -> M.BBi41.pi15[0]
    i43.po1 -> i35.pi15
    M.i34.po1 -> i43.pi6
    i35.po9 -> M.BBi45.pi15
    M.i34.po4 -> i35.pi8
    M.i44.po1[0] -> M.i34.pi14
  }
  connections G1 {
    M.i34.po11 -> M.i36.pi6
    M.i36.po1[0] -> i35.pi8
    M.i36.po4 -> i35.pi8[0]
    i43.po1 -> M.BBi41.pi8
    M.i44.po0 -> i35.pi15[0]
  }
  connections G2 {
    M.i44.po0 -> M.BBi41.pi8
    M.i34.po0[0] -> M.i36.pi6[1]
    M.BBi41.po6[0] -> i35.pi8
    i35.po5[0] -> i43.pi6[0]
    i43.po0[1] -> M.BBi41.pi8[0]
    M.i34.po7 -> M.BBi41.pi13[1]
  }
  connections G3 {
    M.BBi45.po1 -> M.BBi41.pi12
    M.i34.po5 -> M.i36.pi3
    i43.po4[0] -> M.BBi45.pi15[0]
    M.BBi45.po7 -> i43.pi2
    i35.po3 -> M.BBi45.pi8
  }
  connections G4 {
    i43.po1 -> M.BBi41.pi15[0]
    M.i34.po10 -> i43.pi3[0]
    M.BBi45.po6 -> M.i34.pi15
  }
  connections G5 {
    M.BBi41.po6 -> i35.pi8
    M.BBi41.po16[0] -> i43.pi6[1]
    M.i36.po0 -> i43.pi5
    M.BBi41.po10 -> M.BBi45.pi13
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.i44.ch22
      M.i44.ch16
    }
    packet Pk1 group 3 {
      M.i44.ch17
      i43.ch3
    }
    packet Pk2 group 2 {
      M.i44.ch31
      i43.ch6
    }
    packet Pk3 group 1 {
      M.i44.ch29
      M.i36.ch3
    }
    packet Pk4 group 0 {
      M.i44.ch10
      M.BBi41.ch0
    }
    packet Pk5 id 10 group 3 {
      M.i44.ch18
      M.i44.ch4
    }
    packet Pk6 group 2 {
      M.i44.ch6
    }
  } omit {
    M.i44.ch19
    M.i44.ch32
    M.i44.ch24
    M.i44.ch11
    M.i34.ch0
    M.i44.ch20
    M.i44.ch30
    M.i44.ch25
    M.i36.ch1
    M.i36.ch4
    M.i44.ch7
    M.i36.ch6
    M.i44.ch33
    i43.ch1
    M.i44.ch0
    i43.ch5
    i43.ch4
    M.i44.ch21
    M.BBi45.ch0
    i43.ch2
    i43.ch0
    M.i36.ch0
    M.i44.ch28
    M.i44.ch14
    M.i44.ch12
    M.i44.ch27
    M.i36.ch2
    M.i44.ch23
    M.i44.ch5
    M.i44.ch2
    M.i44.ch15
    M.i36.ch5
    i35.ch0
    M.i44.ch1
    M.i44.ch3
    M.i44.ch26
    M.i44.ch13
    M.i44.ch8
    M.i44.ch9
  }
}
}
}
module M {
topology Top50 {
  import M.Top47
  instance M.i40
  instance i35
  instance M.N.i39
  instance M.i36
  instance M.N.i38
  instance M.BBi41
  instance M.BBi45
  instance M.i37
  instance M.i44
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  telemetry connections instance Fx.tlmDb
  command connections instance Fx.cmdDisp
  text event connections instance Fx.txtLog
  param connections instance Fx.prmDb
  event connections instance Fx.evLog
}
}
deployment topology Top51 {
  instance M.i36
  instance M.N.i39
  instance M.i34
  import M.Top50
  instance M.BBi41
  instance M.i44
  connections G0 {
    unmatched M.N.i39.po1[0] -> M.i34.pi13[0]
    M.N.i39.po7 -> M.BBi41.pi13[0]
    unmatched M.i44.po0 -> M.N.i39.pi15
    unmatched M.i36.po4[0] -> M.i34.pi15[0]
    unmatched M.i44.po0[1] -> M.i36.pi5
    unmatched M.N.i39.po4 -> M.BBi41.pi8
    M.i34.po11[0] -> M.BBi41.pi13
  }
  connections G1 {
    unmatched M.BBi41.po7 -> M.N.i39.pi12[0]
    M.N.i39.po3 -> M.i34.pi15[0]
    M.N.i39.po5[0] -> M.i34.pi13[0]
    unmatched M.i34.po4 -> M.i34.pi15
    unmatched M.N.i39.po10[0] -> M.N.i39.pi13
    unmatched M.BBi41.po6 -> M.i34.pi8
    unmatched M.BBi41.po10 -> M.BBi41.pi12
    unmatched M.i36.po0 -> M.BBi41.pi15
    unmatched M.i44.po1[0] -> M.N.i39.pi13[1]
    unmatched M.N.i39.po9 -> M.BBi41.pi8
    M.i34.po7[0] -> M.i34.pi12
    unmatched M.i36.po1 -> M.i34.pi15
    unmatched M.BBi41.po6 -> M.i34.pi8[0]
    M.i34.po5[0] -> M.i34.pi14[0]
    M.i34.po16[0] -> M.BBi41.pi14[0]
    M.i34.po5[1] -> M.N.i39.pi14
    M.i36.po0[1] -> M.i34.pi15
    unmatched M.BBi41.po4[0] -> M.N.i39.pi15[0]
    unmatched M.BBi41.po16[0] -> M.i34.pi2[1]
    M.BBi41.po9[0] -> M.BBi41.pi15[0]
    M.i34.po9[0] -> M.BBi41.pi15[0]
  }
  connections G2 {
    M.N.i39.po11 -> M.BBi41.pi12[0]
    M.i36.po1[1] -> M.i34.pi15
  }
  connections G3 {
    M.i34.po9[1] -> M.BBi41.pi15
    M.i34.po10 -> M.i34.pi2
    unmatched M.BBi41.po5 -> M.N.i39.pi14
    M.i36.po1 -> M.i36.pi5
    M.i34.po6[0] -> M.BBi41.pi15
    M.i34.po5 -> M.i34.pi2
  }
  connections G4 {
    unmatched M.N.i39.po6 -> M.i34.pi15
    unmatched M.i34.po6[1] -> M.i34.pi8
    unmatched M.N.i39.po16 -> M.BBi41.pi2[2]
    M.BBi41.po1[0] -> M.BBi41.pi13
    unmatched M.BBi41.po11 -> M.i34.pi12[0]
    unmatched M.i34.po1 -> M.N.i39.pi14
    unmatched M.BBi41.po9 -> M.i34.pi15[0]
    unmatched M.i34.po0 -> M.N.i39.pi13
    M.BBi41.po5 -> M.i36.pi6
    unmatched M.BBi41.po0 -> M.BBi41.pi12
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i44.ch8
      M.i44.ch6
      M.i44.ch33
      M.N.i39.ch0
      M.N.i38.ch1
      M.i44.ch29
      M.i36.ch1
      M.i44.ch26
      M.BBi41.ch0
    }
    packet Pk1 id 2 group 0 {
      M.i37.ch2
      M.N.i38.ch0
      M.i36.ch0
      M.i44.ch10
      M.N.i38.ch5
      M.i44.ch30
      M.i44.ch14
      M.i37.ch5
      M.i37.ch6
    }
    packet Pk2 id 4 group 3 {
      M.i44.ch13
      i35.ch0
      M.i37.ch3
      M.i44.ch2
      M.i34.ch0
      M.i44.ch7
      M.i44.ch16
      M.i44.ch24
      M.i36.ch5
    }
    packet Pk3 group 1 {
      M.i44.ch11
      M.i40.ch7
      M.i44.ch22
      M.i44.ch25
      M.i44.ch12
      M.BBi45.ch0
      M.i44.ch1
      M.i44.ch4
      M.N.i38.ch3
    }
    packet Pk4 id 8 group 3 {
      M.i37.ch1
      M.i40.ch2
      M.i44.ch18
      M.i44.ch20
      M.i44.ch9
      M.i44.ch28
      M.i36.ch4
      M.i40.ch4
      M.N.i38.ch6
    }
    packet Pk5 id 10 group 3 {
      M.i37.ch4
      M.i44.ch32
      M.i40.ch5
      M.i44.ch3
      M.i36.ch3
      M.N.i38.ch4
      M.i44.ch19
      M.i44.ch21
      M.i36.ch2
    }
    packet Pk6 id 12 group 2 {
      M.i40.ch10
      M.i40.ch3
      M.i40.ch6
      M.i44.ch27
      M.i40.ch0
      M.i40.ch8
      M.i40.ch11
      M.i44.ch31
    }
  } omit {
    M.i36.ch6
    M.i37.ch0
    M.i44.ch23
    M.i40.ch1
    M.i44.ch17
    M.i44.ch0
    M.i44.ch5
    M.N.i38.ch2
    M.i40.ch9
    M.i44.ch15
  }
}
module M {
module N {
deployment topology Top52 {
  instance i43
  instance M.BBi41
  connections G0 {
    M.BBi41.po4 -> i43.pi5
    i43.po1[0] -> M.BBi41.pi8
    M.BBi41.po1 -> i43.pi6
    i43.po4[0] -> M.BBi41.pi8
    i43.po1 -> M.BBi41.pi8
    M.BBi41.po3 -> M.BBi41.pi15[0]
    M.BBi41.po5[0] -> i43.pi3[0]
  }
  connections G1 {

  }
  connections G2 {
    M.BBi41.po11 -> i43.pi6[1]
    i43.po1 -> M.BBi41.pi8
    M.BBi41.po16 -> M.BBi41.pi2[4]
    M.BBi41.po7[0] -> M.BBi41.pi13
    i43.po0[0] -> M.BBi41.pi8
    i43.po0 -> M.BBi41.pi8
    M.BBi41.po9 -> i43.pi5
    M.BBi41.po6[0] -> M.BBi41.pi15
    M.BBi41.po6[1] -> M.BBi41.pi15
    M.BBi41.po0 -> M.BBi41.pi2[5]
    M.BBi41.po9 -> i43.pi5[0]
    M.BBi41.po5[1] -> M.BBi41.pi14[0]
  }
  connections G3 {

  }
  connections G4 {
    M.BBi41.po10[0] -> M.BBi41.pi13[1]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.BBi41.ch0
    }
    packet Pk1 id 2 group 1 {
      i43.ch3
    }
    packet Pk2 group 1 {
      i43.ch6
    }
    packet Pk3 id 6 group 3 {
      i43.ch4
    }
    packet Pk4 group 1 {
      i43.ch5
    }
    packet Pk5 id 10 group 1 {
      i43.ch4
    }
    packet Pk6 group 1 {
      i43.ch3
    }
    packet Pk7 group 2 {
      
    }
    packet Pk8 id 16 group 1 {
      
    }
    packet Pk9 id 18 group 0 {
      
    }
    packet Pk10 group 0 {
      
    }
    packet Pk11 group 1 {
      
    }
    packet Pk12 group 2 {
      
    }
    packet Pk13 group 1 {
      
    }
    packet Pk14 id 28 group 3 {
      
    }
    packet Pk15 id 30 group 3 {
      
    }
    packet Pk16 group 0 {
      
    }
    packet Pk17 group 3 {
      
    }
    packet Pk18 id 36 group 0 {
      
    }
    packet Pk19 group 2 {
      
    }
    packet Pk20 group 2 {
      
    }
    packet Pk21 group 2 {
      
    }
    packet Pk22 group 2 {
      
    }
    packet Pk23 group 3 {
      
    }
    packet Pk24 id 48 group 0 {
      
    }
    packet Pk25 group 1 {
      
    }
    packet Pk26 id 52 group 0 {
      
    }
    packet Pk27 id 54 group 2 {
      
    }
    packet Pk28 id 56 group 2 {
      
    }
    packet Pk29 id 58 group 0 {
      
    }
    packet Pk30 group 2 {
      
    }
    packet Pk31 group 0 {
      M.BBi41.ch0
    }
    packet Pk32 group 2 {
      
    }
    packet Pk33 id 66 group 0 {
      
    }
  } omit {
    i43.ch2
    i43.ch0
    i43.ch1
  }
}
}
}
module M {
deployment topology Top53 {
  instance M.i37
  import M.Top47
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  text event connections instance Fx.txtLog { M.i37 }
  connections G0 {
    M.i37.po4 -> M.i37.pi5
    M.i37.po1 -> M.i37.pi5
    M.i37.po0 -> M.i37.pi5[0]
    M.i37.po0[1] -> M.i37.pi5
  }
  connections G1 {
    M.i37.po1[1] -> M.i37.pi5[0]
    M.i37.po1 -> M.i37.pi5
  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      M.N.i38.ch5
      M.N.i38.ch4
    }
    packet Pk1 group 2 {
      M.i37.ch2
      M.BBi45.ch0
      M.BBi45.ch0
    }
    packet Pk2 group 0 {
      M.i37.ch6
      M.i37.ch3
    }
    packet Pk3 id 6 group 1 {
      M.N.i38.ch6
    }
    packet Pk4 id 8 group 2 {
      M.N.i38.ch1
    }
    packet Pk5 group 3 {
      M.N.i38.ch3
    }
    packet Pk6 group 2 {
      M.N.i38.ch0
    }
  } omit {
    M.i34.ch0
    M.i37.ch0
    M.i37.ch5
    M.N.i39.ch0
    M.N.i38.ch2
    i35.ch0
    M.i37.ch4
    M.i37.ch1
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      M.N.i38.ch4
    }
    packet Pk1 id 2 group 0 {
      M.i37.ch0
    }
    packet Pk2 group 2 {
      M.N.i38.ch5
    }
    packet Pk3 group 0 {
      M.i37.ch4
    }
    packet Pk4 id 8 group 3 {
      M.i37.ch5
    }
    packet Pk5 group 2 {
      M.N.i38.ch3
    }
    packet Pk6 id 12 group 2 {
      
    }
    packet Pk7 id 14 group 1 {
      
    }
    packet Pk8 id 16 group 0 {
      M.i37.ch5
    }
  } omit {
    M.i37.ch2
    i35.ch0
    M.N.i38.ch0
    M.N.i38.ch1
    M.N.i38.ch6
    M.N.i39.ch0
    M.i37.ch3
    M.i34.ch0
    M.N.i38.ch2
    M.i37.ch6
    M.BBi45.ch0
    M.i37.ch1
  }
  telemetry packets PS2 {
    packet Pk0 group 0 {
      M.i37.ch3
      M.i37.ch3
    }
    packet Pk1 group 2 {
      M.N.i38.ch6
      M.N.i38.ch6
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 id 8 group 1 {
      
    }
    packet Pk5 group 3 {
      
    }
    packet Pk6 id 12 group 0 {
      
    }
  } omit {
    M.N.i38.ch4
    i35.ch0
    M.N.i38.ch3
    M.BBi45.ch0
    M.N.i38.ch5
    M.i37.ch4
    M.N.i38.ch2
    M.i37.ch0
    M.N.i38.ch1
    M.i37.ch5
    M.N.i39.ch0
    M.i37.ch6
    M.N.i38.ch0
    M.i34.ch0
    M.i37.ch1
    M.i37.ch2
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 0 {
      M.i37.ch6
      M.i37.ch6
    }
    packet Pk1 group 1 {
      M.N.i38.ch2
    }
    packet Pk2 id 4 group 3 {
      M.i37.ch1
    }
    packet Pk3 group 0 {
      M.i37.ch3
    }
    packet Pk4 id 8 group 0 {
      M.N.i38.ch6
    }
    packet Pk5 id 10 group 2 {
      
    }
    packet Pk6 group 2 {
      
    }
  } omit {
    M.N.i39.ch0
    i35.ch0
    M.N.i38.ch3
    M.i37.ch4
    M.BBi45.ch0
    M.N.i38.ch5
    M.i37.ch2
    M.N.i38.ch1
    M.N.i38.ch4
    M.N.i38.ch0
    M.i37.ch0
    M.i37.ch5
    M.i34.ch0
  }
  telemetry packets PS4 {
    packet Pk0 group 1 {
      M.i37.ch1
    }
    packet Pk1 id 2 group 0 {
      M.i37.ch5
      M.i37.ch5
    }
    packet Pk2 group 3 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 id 8 group 2 {
      
    }
    packet Pk5 id 10 group 0 {
      
    }
    packet Pk6 group 2 {
      
    }
    packet Pk7 id 14 group 1 {
      
    }
    packet Pk8 id 16 group 1 {
      
    }
    packet Pk9 group 2 {
      
    }
    packet Pk10 id 20 group 0 {
      
    }
    packet Pk11 group 2 {
      
    }
  } omit {
    M.N.i38.ch4
    M.i37.ch6
    M.i37.ch2
    i35.ch0
    M.i34.ch0
    M.BBi45.ch0
    M.N.i38.ch0
    M.N.i38.ch5
    M.N.i38.ch6
    M.N.i38.ch2
    M.N.i39.ch0
    M.i37.ch0
    M.i37.ch4
    M.i37.ch3
    M.N.i38.ch3
    M.N.i38.ch1
  }
}
}
module M {
deployment topology Top54 {
  instance M.i44
  instance M.N.i39
  instance M.i40
  import M.Top50
  import M.Top47
  instance M.N.i38
  instance i42
  instance i43
  instance M.BBi45
  instance M.i34
  instance i35
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    i35.po5 -> M.N.i39.pi12
    M.i40.po0[0] -> M.N.i39.pi12
    M.BBi45.po16[0] -> M.N.i39.pi2
    M.BBi45.po0 -> M.i34.pi12[0]
    i43.po1 -> i42.pi0
  }
  connections G1 {
    M.N.i38.po4[0] -> i42.pi4
    M.N.i38.po1[0] -> M.i34.pi15
    i42.po7 -> M.i34.pi8
  }
  connections G2 {
    M.i44.po0[0] -> M.i34.pi8[0]
  }
  connections G3 {
    M.N.i39.po11[0] -> i35.pi13
    M.BBi45.po6 -> M.BBi45.pi8
    i35.po10 -> M.BBi45.pi14[0]
    M.N.i39.po1[0] -> i43.pi6
    M.BBi45.po9 -> M.BBi45.pi15[0]
    i35.po4[0] -> M.N.i39.pi8
    M.N.i38.po0[0] -> M.N.i39.pi15[0]
  }
  connections G4 {
    i42.po7[1] -> i42.pi2
    M.BBi45.po1[0] -> i43.pi3[0]
    M.i44.po0 -> i42.pi2
    i35.po6 -> M.N.i38.pi5[0]
    M.BBi45.po6[1] -> M.i40.pi1[4]
    i43.po0[0] -> i35.pi8
    i43.po0 -> M.i34.pi15
    i35.po1[0] -> M.i34.pi12
    M.N.i39.po16[0] -> M.BBi45.pi2[2]
    i43.po1[1] -> i42.pi0[0]
    M.i34.po11 -> M.i34.pi14[0]
    M.N.i38.po1 -> M.i40.pi1[0]
    M.BBi45.po4[0] -> M.N.i39.pi8[0]
  }
  connections G5 {
    i42.po5 -> i35.pi8[0]
    M.i40.po0[1] -> i42.pi3[0]
    i43.po1[2] -> i35.pi8
    M.BBi45.po9[1] -> M.i40.pi2[2]
    M.BBi45.po10[0] -> M.N.i39.pi12[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.i44.ch17
      M.i44.ch16
      i42.ch7
      i42.ch26
      M.N.i38.ch5
      i42.ch10
      i43.ch1
      M.N.i38.ch3
      i42.ch14
      M.i40.ch7
      i43.ch3
      M.i36.ch4
    }
    packet Pk1 id 2 group 1 {
      M.i36.ch0
      M.i44.ch1
      i42.ch18
      i42.ch2
      M.i40.ch10
      M.i44.ch28
      i42.ch0
      i35.ch0
      M.i44.ch13
      M.i44.ch3
      i42.ch25
    }
    packet Pk2 id 4 group 3 {
      M.i40.ch0
      i42.ch28
      M.i44.ch11
      M.i40.ch3
      i42.ch27
      M.i44.ch31
      i42.ch3
      i43.ch2
      M.i44.ch23
      M.i40.ch5
      M.i44.ch27
    }
    packet Pk3 group 1 {
      M.i44.ch20
      i42.ch17
      M.N.i38.ch0
      M.i44.ch10
      i42.ch31
      M.i44.ch29
      M.i44.ch14
      i42.ch30
      M.i40.ch2
      M.BBi45.ch0
      M.i44.ch0
    }
    packet Pk4 id 8 group 1 {
      M.N.i38.ch1
      M.N.i39.ch0
      M.i36.ch2
      i42.ch1
      M.i44.ch19
      M.i44.ch7
      M.i44.ch33
      M.i40.ch11
      i42.ch4
      M.i44.ch12
      i42.ch20
    }
    packet Pk5 id 10 group 1 {
      M.i44.ch2
      i42.ch19
      i42.ch5
      M.N.i38.ch4
      M.BBi41.ch0
      i42.ch23
      M.i44.ch21
      M.i37.ch5
      M.i37.ch2
      M.N.i38.ch6
      M.i44.ch5
    }
    packet Pk6 group 1 {
      i42.ch11
      M.i44.ch9
      i42.ch21
      M.i36.ch3
      M.i37.ch0
      M.i37.ch1
      i42.ch8
      i42.ch24
      i42.ch13
      M.i36.ch5
      i43.ch0
      i43.ch0
    }
  } omit {
    i42.ch32
    M.i40.ch6
    M.i40.ch9
    i42.ch6
    M.i36.ch6
    M.i37.ch3
    i42.ch16
    M.N.i38.ch2
    i42.ch29
    M.i44.ch6
    M.i44.ch26
    M.i36.ch1
    M.i44.ch15
    M.i44.ch22
    i43.ch4
    i42.ch33
    M.i40.ch8
    i42.ch15
    i42.ch22
    M.i44.ch30
    M.i37.ch6
    M.i34.ch0
    M.i44.ch18
    M.i44.ch8
    M.i44.ch4
    M.i40.ch1
    M.i44.ch24
    i43.ch6
    M.i37.ch4
    M.i44.ch25
    M.i40.ch4
    i42.ch9
    i42.ch12
    i43.ch5
    M.i44.ch32
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      i43.ch5
    }
    packet Pk1 group 3 {
      M.i40.ch4
    }
    packet Pk2 id 4 group 3 {
      
    }
    packet Pk3 id 6 group 0 {
      
    }
    packet Pk4 id 8 group 3 {
      
    }
    packet Pk5 group 0 {
      
    }
    packet Pk6 group 0 {
      
    }
    packet Pk7 group 0 {
      
    }
    packet Pk8 group 0 {
      
    }
    packet Pk9 id 18 group 3 {
      
    }
    packet Pk10 group 1 {
      
    }
    packet Pk11 id 22 group 3 {
      
    }
    packet Pk12 id 24 group 2 {
      i43.ch5
    }
    packet Pk13 group 2 {
      
    }
    packet Pk14 group 0 {
      
    }
    packet Pk15 group 1 {
      
    }
    packet Pk16 id 32 group 0 {
      
    }
    packet Pk17 id 34 group 1 {
      
    }
    packet Pk18 id 36 group 2 {
      
    }
    packet Pk19 group 1 {
      
    }
    packet Pk20 group 1 {
      
    }
    packet Pk21 group 1 {
      
    }
    packet Pk22 id 44 group 2 {
      
    }
    packet Pk23 id 46 group 0 {
      
    }
    packet Pk24 group 0 {
      
    }
    packet Pk25 id 50 group 0 {
      i43.ch5
    }
    packet Pk26 id 52 group 0 {
      
    }
    packet Pk27 group 0 {
      
    }
    packet Pk28 group 2 {
      
    }
    packet Pk29 group 1 {
      i43.ch5
    }
    packet Pk30 group 2 {
      
    }
    packet Pk31 id 62 group 1 {
      
    }
    packet Pk32 id 64 group 1 {
      i43.ch5
    }
  } omit {
    M.i44.ch16
    M.i37.ch0
    i42.ch22
    M.i44.ch0
    i42.ch26
    M.i44.ch26
    M.i40.ch2
    M.i44.ch24
    M.i44.ch32
    M.i36.ch3
    i42.ch6
    M.i36.ch4
    M.i37.ch5
    M.i44.ch8
    M.i34.ch0
    M.i44.ch19
    i42.ch4
    M.i44.ch27
    i42.ch5
    M.i44.ch18
    M.i44.ch6
    M.BBi45.ch0
    i43.ch1
    M.i40.ch10
    M.i44.ch14
    M.i44.ch22
    M.i36.ch2
    M.N.i38.ch4
    i35.ch0
    M.BBi41.ch0
    M.i44.ch31
    M.i44.ch2
    M.i44.ch3
    i42.ch30
    M.i44.ch25
    M.N.i38.ch2
    M.i40.ch8
    M.i40.ch3
    M.i44.ch5
    M.i44.ch17
    i42.ch10
    i42.ch12
    i42.ch33
    M.i40.ch7
    M.i36.ch1
    M.i37.ch1
    M.i37.ch3
    M.i44.ch11
    i42.ch24
    M.i40.ch11
    M.N.i39.ch0
    i42.ch14
    i42.ch28
    i43.ch2
    M.N.i38.ch1
    i43.ch0
    M.N.i38.ch0
    M.N.i38.ch5
    i42.ch32
    M.i40.ch0
    i42.ch16
    M.i37.ch6
    i42.ch19
    i42.ch11
    M.i44.ch21
    M.i44.ch4
    M.i44.ch20
    i42.ch3
    i42.ch29
    M.i44.ch15
    i42.ch17
    M.i44.ch13
    i43.ch6
    M.N.i38.ch3
    M.i37.ch4
    M.i44.ch10
    M.N.i38.ch6
    i42.ch23
    M.i44.ch23
    M.i40.ch1
    i43.ch4
    i42.ch1
    i42.ch20
    i43.ch3
    i42.ch21
    M.i44.ch29
    i42.ch27
    M.i40.ch6
    M.i44.ch33
    M.i44.ch9
    i42.ch9
    M.i44.ch30
    M.i44.ch12
    i42.ch13
    M.i44.ch7
    i42.ch7
    M.i37.ch2
    M.i44.ch28
    M.i36.ch5
    M.i36.ch0
    i42.ch31
    M.i40.ch5
    i42.ch2
    M.i44.ch1
    i42.ch18
    i42.ch0
    M.i40.ch9
    i42.ch15
    i42.ch25
    M.i36.ch6
    i42.ch8
  }
}
}
