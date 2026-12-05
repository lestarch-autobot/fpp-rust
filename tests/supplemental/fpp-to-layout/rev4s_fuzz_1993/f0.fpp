module M {
module N {
enum AaE1: U8 { K0, K1, K2, K3, K4 }
}
}
module M {
interface If27 {
  sync input port x1i0: [6] M.P23
  output port x1o1: M.P23
  output port x1o2: [1] M.P23
  sync input port x1i3: M.P23
  guarded input port x1i4: M.P23
  guarded input port x1i5: [2] M.P23
  sync input port x1i6: [3] M.P23
}
}
module M {
constant c14 = M.E3.K1
}
module M {
module N {
type T18 = F64
}
}
module M {
dictionary constant c5 = 8
}
module M {
instance i35: M.C32 base id 0x30000
}
module M {
constant c16 = { m4 = [1,2], m3 = true, m1 = 1, m0 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m5 = [1,2], m2 = 2.5, m6 = true }
}
module M {
dictionary array A13 = [7] M.N.E9
}
module M {
instance i34: M.C32 base id 0x20000
}
module M {
dictionary enum E3 { K0, K1, K2 }
}
module M {
instance i36: M.C32 base id 0x40000
}
module M {
module N {
state machine SM25 {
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
  initial do { a2, a0 } enter S0
  state S0 { on s5 enter S1
    on s10 do { a0 }
    on s2 do { a1 } enter S16
    on s16 if g1 enter S23 }
  state S1 { on s8 enter S2
    on s15 if g0 enter S15
    on s1 if g0 enter S18
    on s9 do { a1 } }
  state S2 { on s8 enter S3 }
  state S3 { on s14 do { a1 } enter S4
    on s6 if g0 enter S12
    on s11 enter S17
    on s13 enter S21 }
  state S4 { on s16 enter S5
    on s14 do { a2 } enter S4
    on s7 do { a1 }
    on s1 do { a0 } enter S8 }
  state S5 { on s5 do { a0, a2 } enter S6
    on s9 if g0 do { a0 } enter S27
    on s11 if g0 enter S31
    on s6 enter S29
    on s0 enter S7
    on s13 if g0 do { a1, a1 } enter S31
    initial enter Sub5
    state Sub5 }
  state S6 { on s14 enter S7
    on s12 enter S33
    on s13 enter S32
    on s15 do { a1 }
    on s11 enter S5 }
  state S7 { on s0 do { a1 } enter S8
    on s5 if g0 enter S27
    on s4 enter S6
    on s14 do { a0, a0 } enter S32
    on s6 enter S33 }
  state S8 { on s9 enter S9
    on s7 do { a2 }
    on s12 enter S0
    on s2 do { a0 }
    on s13 enter S12
    initial enter Sub8
    state Sub8 }
  state S9 { on s6 enter S10
    on s15 do { a0 } }
  state S10 { on s7 enter S11
    on s9 do { a2 } }
  state S11 { on s0 enter S12
    on s10 if g0 enter S26 }
  state S12 { on s10 enter S13 }
  state S13 { on s0 enter S14 }
  state S14 { on s8 enter S15
    on s5 enter S4
    on s7 do { a0 } enter S17
    on s1 enter S18
    on s9 do { a1 } enter S24 }
  state S15 { on s15 enter S16
    on s12 do { a0 }
    on s5 do { a1 } enter S30
    on s7 if g0 enter S10 }
  state S16 { on s8 do { a1, a2 } enter S17
    on s15 if g0 do { a1, a0 } enter S5
    on s2 if g0 do { a0 } enter S2
    on s1 enter S29
    on s16 enter S21
    on s5 if g1 enter S25 }
  state S17 { on s7 do { a0 } enter S18
    on s13 if g1 do { a0, a0 } enter S31
    on s3 enter S32
    on s4 do { a2, a2 } enter S21
    on s11 do { a2 }
    initial enter Sub17
    state Sub17 }
  state S18 { on s5 enter S19
    on s4 if g0 enter S33
    on s14 do { a2, a1 } enter S31
    initial enter Sub18
    state Sub18 }
  state S19 { on s4 enter S20
    on s10 enter S27
    on s5 do { a1 } }
  state S20 { on s8 enter S21
    on s3 enter S24
    on s4 do { a0 } }
  state S21 { on s9 do { a2 } enter S22 }
  state S22 { on s7 enter S23 }
  state S23 { on s1 enter S24
    on s14 enter S33
    on s11 if g1 do { a2 } enter S31
    on s16 enter S12
    initial enter Sub23
    state Sub23 }
  state S24 { on s15 enter S25
    on s0 enter S9
    on s10 enter S21
    on s13 if g1 enter S9 }
  state S25 { on s5 do { a0 } enter S26
    on s14 do { a0 } enter S10
    on s6 enter S20 }
  state S26 { on s4 enter S27
    on s3 if g1 enter S19 }
  state S27 { on s1 enter S28
    on s8 do { a2 }
    on s15 do { a0 }
    on s11 if g0 do { a1 } enter S3
    on s16 if g0 enter S8 }
  state S28 { on s10 enter S29 }
  state S29 { on s4 do { a0, a2 } enter S30 }
  state S30 { on s14 enter S31 }
  state S31 { on s1 enter S32 }
  state S32 { on s9 enter S33
    on s1 enter S6
    on s11 do { a0 }
    on s2 do { a2 }
    on s14 enter S11
    on s8 enter S26 }
  state S33
}
}
}
module K {
dictionary enum E4: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
}
module M {
enum E21: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
enum E17 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
}
module M {
dictionary struct S15 { f1: M.A13, f12: U64, f0: I8, f5: I64, f9: F64, f11: [1] M.A8, f15: U16, f10: [3] M.A8, f3: I64, f6: I16, f2: AaA10, f16: I64, f13: I16, f7: U64, f8: U64, f14: I16, f4: U16 }
}
module M {
dictionary array A8 = [M.c5] M.S2
}
module K {
interface BBIf28 {
  output port x2o0: M.P24
}
}
module K {
type T7 = K.E4
}
module M {
module N {
instance i37: M.C32 base id 0x50000
}
}
module M {
module N {
dictionary enum E9: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
}
module M {
instance i38: M.C32 base id 0x60000
}
module M {
constant c6 = 19
}
module M {
module N {
interface If26 {
  output port x0o0: [2] M.P23
  output port x0o1: [2] M.P24
  guarded input port x0i2: [2] M.P23
  output port x0o3: [3] M.P23
  output port x0o4: M.P24
}
}
}
array AaA10 = [M.c5 * 2] U32
module M {
dictionary type BBT11 = I32
}
interface If29 {

}
module M {
type T19 = M.A13
}
module K {
interface If30 {
  output port x4o0: [6] M.P24
  guarded input port x4i1: [3] M.P24
}
}
instance BBi33: M.C32 base id 0x10000
module M {
passive component C32 {
  param set port prmSetOut
  command recv port cmdIn
  time get port timeGetOut
  text event port textEventOut
  product request port productRequestOut
  event port eventOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  param get port prmGetOut
  command reg port cmdRegOut
  product send port productSendOut
  sync product recv port productRecvIn
  product get port productGetOut
  output port po0: M.P24
  guarded input port pi1: [6] M.P23
  guarded input port pi2: [2] M.P24
  output port po3: M.P23
  output port po4: M.P23
  output port po5: [3] M.P24
  event ev0(a0: I32, a1: U16) severity diagnostic id 0x0 format "e {} {}"
  event ev1(a0: M.S2, a1: U64) severity activity high id 0x3 format "e {} {}"
  event ev2() severity warning low format "e"
  event ev3() severity warning low format "e"
  event ev4(a0: M.BBT11) severity warning low id 0xC format "e {}"
  event ev5() severity activity high id 0xF format "e"
  event ev6(a0: I16, a1: M.S2) severity warning low id 0x12 format "e {} {}"
  event ev7(a0: M.N.AaE1) severity diagnostic format "e {}"
  event ev8() severity warning low id 0x18 format "e"
  event ev9() severity activity high id 0x1B format "e"
  event ev10() severity activity high format "e"
  event ev11(a0: M.E3) severity activity high id 0x21 format "e {}"
  event ev12() severity activity high format "e"
  event ev13(a0: K.S20, a1: U32) severity activity high format "e {} {}"
  event ev14(a0: AaA10, a1: M.A8) severity activity high id 0x2A format "e {} {}"
  event ev15() severity activity high format "e"
  event ev16(a0: I16, a1: M.N.E9) severity warning low format "e {} {}"
  sync command cmd0()
  sync command cmd1(a0: K.T7)
  guarded command cmd2(a0: M.S2)
  sync command cmd3(a0: M.A13)
  guarded command cmd4(a0: M.S2, a1: U8)
  sync command cmd5()
  guarded command cmd6(a0: M.S15)
  guarded command cmd7()
  guarded command cmd8()
  sync command cmd9(a0: I64)
  guarded command cmd10(a0: string, a1: bool)
  guarded command cmd11()
  sync command cmd12(a0: U16, a1: M.E17)
  sync command cmd13(a0: I16)
  sync command cmd14()
  sync command cmd15()
  sync command cmd16(a0: M.E17, a1: M.S15)
  param prm0: U32 default 1 id 0x0
  product record rec0: M.N.T18 id 0x0
  product record rec1: I8
  product record rec2: F64 id 0x6
  product record rec3: M.A13 id 0x9
  product record rec4: U32 id 0xC
  product record rec5: I8
  product record rec6: K.T7 id 0x12
  product record rec7: U16
  product record rec8: U64 id 0x18
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
}
}
module M {
dictionary struct S2 { f0: F32, f1: [1] I8, f3: S2.N.AaE1, f2: I64 }
}
module M {
module N {
dictionary array A12 = [8] F32
}
}
module K {
struct S20 { f0: U32 }
}
module M {
interface BBIf31 {
  sync input port x5i0: M.P24
  output port x5o1: [3] M.P24
  sync input port x5i2: [2] M.P23
  output port x5o3: M.P24
  output port x5o4: [1] M.P23
  sync input port x5i5: [2] M.P24
  import If29
}
}
module M {
module N {
dictionary constant c22 = 0
}
}
module M {
port P24(a0: I8, a1: U8)
}
module M {
port P23(ref a0: M.N.AaE1, a1: M.N.A12, a2: M.E21)
}
module M {
deployment topology Top39 {
  instance BBi33
  instance M.i36
  connections G0 {
    BBi33.po0[0] -> M.i36.pi2
    BBi33.po5[0] -> M.i36.pi2[0]
    M.i36.po5 -> BBi33.pi2
    BBi33.po3[0] -> M.i36.pi1[4]
  }
}
}
