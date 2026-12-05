module M {
constant c1 = 3
}
module M {
dictionary enum E2 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module M {
constant c3 = { m6 = true, m14 = true, m10 = 2.5, m24 = [1,2], m19 = 1, m0 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m32 = "s", m9 = "s", m26 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m13 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m31 = [1,2], m18 = "s", m4 = true, m25 = 2.5, m17 = "s", m30 = 2.5, m16 = true, m8 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m23 = 2.5, m12 = true, m20 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m5 = 1, m28 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m21 = 2.5, m1 = "s", m2 = 1, m27 = "s", m22 = 1, m33 = [1,2], m29 = 2.5, m15 = [1,2], m7 = "s", m3 = [1,2], m11 = [1,2] }
}
module M {
dictionary type T4 = M.E2
}
type T5 = I32
include "inc.fppi"
module M {
struct S10 { f0: U16 } default { f0 = 1 }
}
module M {
enum E12 { K0, K1 }
}
module M {
port P17(a0: U8)
}
module M {
port P18(a0: U8, a1: U16, a2: F64)
}
module M {
state machine BBSM19 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  initial do { a1, a0 } enter C0
  choice C0 { if g1 enter S0 else enter S25 }
  state S0 { on s0 do { a1, a1 } enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 do { a0 } enter S3 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 enter S5 }
  state S5 { on s0 do { a0, a1 } enter S6 }
  state S6 { on s0 do { a1, a0 } enter S7 }
  state S7 { on s0 enter S8
    initial enter Sub7
    state Sub7 }
  state S8 { on s0 enter S9 }
  state S9 { on s0 do { a1, a0 } enter S10
    initial enter Sub9
    state Sub9 }
  state S10 { on s0 enter S11 }
  state S11 { on s0 do { a0 } enter S12
    initial enter Sub11
    state Sub11 }
  state S12 { on s0 enter S13 }
  state S13 { on s0 do { a1 } enter S14 }
  state S14 { on s0 enter S15 }
  state S15 { on s0 enter S16
    initial enter Sub15
    state Sub15 }
  state S16 { on s0 enter S17 }
  state S17 { on s0 enter S18 }
  state S18 { on s0 enter S19 }
  state S19 { on s0 enter S20 }
  state S20 { on s0 enter S21 }
  state S21 { on s0 enter S22 }
  state S22 { on s0 do { a1 } enter S23 }
  state S23 { on s0 enter S24 }
  state S24 { on s0 enter S25 }
  state S25 { on s0 enter S26 }
  state S26 { on s0 enter S27 }
  state S27 { on s0 enter S28 }
  state S28 { on s0 enter S29 }
  state S29 { on s0 enter S30 }
  state S30 { on s0 enter S31 }
  state S31 { on s0 enter S32 }
  state S32 { on s0 enter S33 }
  state S33 { on s0 enter C0 }
}
}
module K {
state machine SM20 {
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
  choice C0 { if g0 enter C1 else enter C3 }
  choice C1 { if g0 enter C2 else enter C4 }
  choice C2 { if g0 enter C3 else enter C5 }
  choice C3 { if g0 enter C4 else enter S13 }
  choice C4 { if g0 enter C5 else enter C5 }
  choice C5 { if g0 enter S0 else enter S3 }
  state S0 { on s8 enter S1 }
  state S1 { on s5 enter S2
    on s6 enter S31
    initial enter Sub1
    state Sub1 }
  state S2 { on s7 enter S3 }
  state S3 { on s1 enter S4
    on s3 enter C1
    on s7 if g0 enter S30
    on s4 enter C4
    on s2 enter C2 }
  state S4 { on s4 enter S5
    on s3 if g0 enter S22
    on s8 enter S14
    on s5 enter S27 }
  state S5 { on s7 enter S6
    on s0 enter C4
    on s1 enter C0
    on s5 if g0 enter S16
    on s3 if g0 enter S24
    on s6 enter S1 }
  state S6 { on s3 enter S7
    on s1 if g0 enter S18
    on s6 enter C1 }
  state S7 { on s4 enter S8
    on s0 if g0 enter S23 }
  state S8 { on s4 enter S9 }
  state S9 { on s3 enter S10
    on s1 enter S6
    on s5 enter C2
    on s2 enter C0 }
  state S10 { on s7 enter S11
    on s6 enter S12
    on s8 enter C2
    on s3 enter S0
    on s0 enter S13
    on s1 if g0 enter C0 }
  state S11 { on s8 enter S12
    on s1 if g0 enter C1 }
  state S12 { on s1 enter S13
    on s8 if g0 enter C3
    on s6 enter C3
    on s5 if g0 enter C3
    on s2 enter S15 }
  state S13 { on s8 enter S14
    on s1 enter S0
    on s5 enter S4
    on s4 enter S30
    on s3 enter S6
    on s7 enter S9 }
  state S14 { on s0 enter S15
    on s3 if g0 enter C1 }
  state S15 { on s2 enter S16 }
  state S16 { on s3 enter S17
    initial enter Sub16
    state Sub16 }
  state S17 { on s8 enter S18 }
  state S18 { on s7 enter S19
    on s6 if g0 enter C4 }
  state S19 { on s0 enter S20
    on s5 enter C2
    on s4 enter S2 }
  state S20 { on s5 enter S21
    on s3 enter C2
    on s0 if g0 enter S7
    on s8 if g0 enter S27
    on s4 enter S5 }
  state S21 { on s6 enter S22
    on s7 enter S29
    on s2 enter C4
    on s1 enter S20 }
  state S22 { on s0 enter S23 }
  state S23 { on s6 enter S24
    on s0 enter S30
    on s4 enter S17 }
  state S24 { on s6 enter S25
    on s7 enter S7
    on s1 if g0 enter C3
    on s3 enter C0
    on s0 if g0 enter C1 }
  state S25 { on s0 enter S26
    on s7 if g0 enter C5 }
  state S26 { on s5 enter S27
    on s1 enter S19
    on s3 enter C4 }
  state S27 { on s7 enter S28
    on s0 enter S25
    on s6 if g0 enter S6
    on s4 enter S29
    initial enter Sub27
    state Sub27 }
  state S28 { on s7 enter S29
    on s0 enter C3
    on s6 enter C3
    on s3 enter S16 }
  state S29 { on s7 enter S30
    on s5 enter S12
    on s8 enter C0 }
  state S30 { on s8 enter S31 }
  state S31 { on s1 enter S32
    on s0 enter S17 }
  state S32 { on s2 enter S33 }
  state S33 { on s1 enter C0
    on s3 if g0 enter C5
    on s2 if g0 enter S23
    on s7 if g0 enter S4 }
}
}
module K {
state machine SM23 {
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
  initial enter S0
  choice C0 { if g0 enter C1 else enter C1 }
  choice C1 { if g0 enter C2 else enter S1 }
  choice C2 { if g1 enter C3 else enter S8 }
  choice C3 { if g1 enter C4 else enter S1 }
  choice C4 { if g1 enter C5 else enter S6 }
  choice C5 { if g0 enter S0 else enter S4 }
  state S0 { on s21 enter S1
    on s1 enter S0
    on s29 if g0 enter S0
    on s27 enter C2 }
  state S1 { on s18 enter S2 }
  state S2 { on s30 enter S3
    on s33 enter C1
    on s14 enter C0
    on s3 enter S1 }
  state S3 { on s16 enter S4
    on s29 enter S0
    on s26 enter C0
    on s18 enter S6
    on s22 enter S6
    on s3 enter C2 }
  state S4 { on s22 enter S5
    on s8 enter S7
    on s2 if g1 enter S6
    on s25 if g1 enter S1 }
  state S5 { on s10 enter S6
    on s26 enter C0
    on s7 if g1 enter S5
    on s12 enter S2 }
  state S6 { on s3 enter S7 }
  state S7 { on s16 enter S8
    on s0 if g0 enter S5 }
  state S8 { on s29 enter C0
    on s10 if g0 enter C3
    on s33 enter C2
    on s15 enter S6
    initial enter Sub8
    state Sub8 }
}
}
module M {
module N {
topology Top29 {
  instance M.N.i28
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog { M.N.i28 }
  text event connections instance Fx.txtLog
  connections G0 {
    M.N.i28.po31[0] -> M.N.i28.pi14
    unmatched M.N.i28.po28[0] -> M.N.i28.x0i1
    unmatched M.N.i28.po26[0] -> M.N.i28.pi9
    M.N.i28.po7[0] -> M.N.i28.x0i0[1]
    unmatched M.N.i28.po15 -> M.N.i28.pi6[1]
  }
  connections G1 {
    unmatched M.N.i28.po17[0] -> M.N.i28.pi14
    unmatched M.N.i28.po5 -> M.N.i28.pi6
    unmatched M.N.i28.po31[1] -> M.N.i28.pi8[4]
  }
  connections G2 {
    unmatched M.N.i28.po26 -> M.N.i28.pi9
    M.N.i28.po13[0] -> M.N.i28.pi6
    unmatched M.N.i28.po17[1] -> M.N.i28.pi8
    M.N.i28.po10 -> M.N.i28.x0i1
    unmatched M.N.i28.po23[0] -> M.N.i28.pi1
    unmatched M.N.i28.po16 -> M.N.i28.pi19
    unmatched M.N.i28.po15 -> M.N.i28.pi21
    unmatched M.N.i28.po18[0] -> M.N.i28.pi21[1]
    M.N.i28.po3 -> M.N.i28.pi9
    unmatched M.N.i28.po0 -> M.N.i28.pi20
    M.N.i28.po3 -> M.N.i28.pi29
    M.N.i28.po18 -> M.N.i28.x0i1[1]
    unmatched M.N.i28.po18[2] -> M.N.i28.pi6
    unmatched M.N.i28.po2[0] -> M.N.i28.pi6
    M.N.i28.po22[0] -> M.N.i28.pi1[1]
    unmatched M.N.i28.po23[1] -> M.N.i28.pi30[1]
    M.N.i28.po11 -> M.N.i28.pi21
  }
  connections G3 {
    unmatched M.N.i28.po2 -> M.N.i28.pi6[1]
    unmatched M.N.i28.po7[1] -> M.N.i28.pi25
    unmatched M.N.i28.po2 -> M.N.i28.x0i1[0]
    M.N.i28.po23 -> M.N.i28.pi8
    unmatched M.N.i28.po2 -> M.N.i28.pi6
    unmatched M.N.i28.po2 -> M.N.i28.x0i1
    M.N.i28.po11[1] -> M.N.i28.pi21[5]
  }
  connections G4 {
    M.N.i28.po28[1] -> M.N.i28.x0i1[1]
    unmatched M.N.i28.po31[2] -> M.N.i28.pi8
    M.N.i28.po31[3] -> M.N.i28.pi30[0]
    unmatched M.N.i28.po2[5] -> M.N.i28.x0i1[0]
    M.N.i28.po28 -> M.N.i28.pi6[0]
    unmatched M.N.i28.po4[0] -> M.N.i28.pi27
    M.N.i28.po28 -> M.N.i28.x0i1[1]
    unmatched M.N.i28.po28 -> M.N.i28.pi21
    unmatched M.N.i28.po28 -> M.N.i28.x0i1
  }
}
}
}
