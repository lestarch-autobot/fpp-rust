module M {
module N {
struct S1 { f12: I8, f10: U8, f13: F64, f1: I64, f28: U32, f15: I32, f19: [1] F32, f16: F64, f9: bool, f14: I8, f18: [2] F64, f29: [3] U16, f5: I32, f3: I16, f7: U64, f22: U8, f24: I16, f0: bool, f23: bool, f4: U16, f31: U64, f6: I64, f26: [2] U32, f2: I64, f30: F32, f17: [3] I32, f27: I16, f11: string size 19, f25: I64, f21: U16, f32: I32, f20: U8, f8: U64 }
}
}
constant c2 = [0, 1, 2]
module M {
dictionary array BBA3 = [8] M.N.S1
}
module K {
dictionary constant c4 = 6
}
module M {
module N {
struct S5 { f7: I64, f23: I32, f13: U16, f12: [1] bool, f1: I64, f4: U8, f26: I8, f2: U32, f9: I32, f11: I8, f6: I32, f10: M.BBA3, f18: U64, f28: F32, f16: string, f25: F32, f14: M.BBA3, f29: U16, f21: M.N.S1, f15: M.BBA3, f30: F64, f0: F32, f20: M.N.S1, f17: [1] I32, f8: I64, f24: I8, f31: U8, f22: I64, f27: [3] F32, f32: I16, f3: U32, f19: string, f5: [2] I64 }
}
}
module K {
dictionary struct S6 { f4: [3] M.N.S5, f1: M.BBA3, f2: F64, f0: M.N.S1, f3: F32 }
}
dictionary constant c7 = "x"
dictionary array A8 = [5] M.N.S5
module M {
type T9 = U64
}
constant Aac10 = 52
module M {
struct S11 { f11: U16, f24: [2] I64, f23: M.N.S1, f26: F32, f17: F64, f32: U64, f4: I64, f15: M.T9, f5: [3] I16, f10: [1] U32, f16: M.N.S1, f20: K.S6, f21: I64, f30: F32, f7: M.BBA3, f31: I16, f12: F32, f0: [1] F32, f8: U8, f14: U16, f1: [1] I64, f6: I16, f22: U8, f28: [3] U16, f25: U16, f18: I16, f9: bool, f3: U32, f27: I64, f33: I32, f2: U16, f13: I32, f29: [3] F64, f19: F32 }
}
module K {
dictionary type BBT12 = I8
}
module K {
dictionary constant c13 = 7
}
module K {
enum E14: U8 { K0, K1, K2, K3, K4, K5 }
}
module M {
constant c15 = 6
}
module M {
constant c16 = K.E14.K1
}
module M {
module N {
constant c17 = 45
}
}
constant c18 = { m2 = "s", m1 = [1,2], m7 = [1,2], m4 = 1, m8 = [1,2], m6 = true, m0 = true, m3 = 1, m5 = true }
module M {
module N {
dictionary array A19 = [6] M.N.S5
}
}
module K {
array A20 = [3] K.E14
}
module M {
struct S21 { f20: U32, f3: U32, f31: [2] F64, f30: U16, f23: M.N.S1, f1: U32, f27: U8, f19: F64, f11: U64, f16: U8, f5: F64, f26: F32, f10: [2] F64, f32: F32, f24: U16, f13: M.N.A19, f9: [2] F32, f12: U8, f29: I32, f22: bool, f15: [2] F32, f25: F64, f17: F64, f4: I32, f14: F64, f2: U16, f0: U8, f6: M.N.S5, f8: I8, f18: U16, f7: F64, f28: M.S11, f21: U16 }
}
module M {
module N {
dictionary struct S22 { f0: M.BBA3 }
}
}
module M {
module N {
dictionary enum E23: U8 { K0, K1, K2, K3, K4, K5 }
}
}
module M {
dictionary struct S24 { f4: I8, f11: I8, f14: U64, f10: M.S21, f31: M.S11, f1: M.T9, f0: M.N.E23, f24: I32, f27: I16, f20: I8, f25: U32, f15: U16, f8: M.N.E23, f29: [1] I64, f13: [2] I64, f19: U32, f26: I32, f16: U8, f17: U16, f9: U32, f23: bool, f18: U64, f22: F64, f6: I64, f5: M.S21, f12: I32, f32: F32, f21: string size 5, f28: M.N.S5, f30: U16, f7: F32, f2: I8, f3: U32 }
}
module M {
module N {
port P25(a0: F32, ref a1: M.T9, ref a2: K.E14)
}
}
module M {
port P26()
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
  state S0 { on s2 enter S1
    on s1 enter S21
    on s3 enter S6
    on s6 if g0 enter S16
    on s0 enter S25
    on s4 enter S4 }
  state S1 { on s0 enter S2
    on s6 enter S7
    on s2 enter S17
    on s1 enter S24 }
  state S2 { on s6 enter S3 }
  state S3 { on s1 enter S4
    on s3 enter S14
    on s4 enter S2
    on s6 enter S2
    on s2 enter S17 }
  state S4 { on s6 enter S5
    on s0 enter S31
    on s5 enter S3
    on s3 enter S15
    on s4 if g0 enter S13
    on s2 if g0 enter S4 }
  state S5 { on s3 enter S6
    on s5 if g0 enter S15
    on s0 enter S26
    on s4 enter S3
    on s2 enter S6
    on s1 enter S2 }
  state S6 { on s1 enter S7
    on s6 enter S17
    on s2 if g0 enter S32
    on s0 enter S15
    on s3 enter S5 }
  state S7 { on s0 enter S8 }
  state S8 { on s0 enter S9
    on s3 enter S10
    on s2 enter S9
    on s6 enter S30 }
  state S9 { on s1 enter S10
    on s4 enter S0
    on s2 enter S27
    on s3 if g0 enter S28
    on s0 enter S10 }
  state S10 { on s5 enter S11
    on s1 enter S3 }
  state S11 { on s2 enter S12 }
  state S12 { on s4 enter S13 }
  state S13 { on s6 enter S14
    on s2 enter S19
    on s4 enter S31
    on s5 enter S32
    on s0 if g0 enter S30
    on s3 enter S29
    initial enter Sub13
    state Sub13 }
  state S14 { on s3 enter S15
    on s2 enter S11
    on s5 enter S10
    on s4 if g0 enter S4
    on s1 if g0 enter S2
    on s6 enter S24 }
  state S15 { on s0 enter S16
    on s2 enter S25
    on s1 if g0 enter S32 }
  state S16 { on s5 enter S17 }
  state S17 { on s4 enter S18
    on s0 enter S6
    on s1 if g0 enter S27
    initial enter Sub17
    state Sub17 }
  state S18 { on s3 enter S19
    on s0 if g0 enter S27
    on s1 enter S9 }
  state S19 { on s2 enter S20
    on s3 enter S30
    on s1 enter S25
    on s5 enter S21
    on s4 if g0 enter S20
    on s0 enter S3
    initial enter Sub19
    state Sub19 }
  state S20 { on s3 enter S21
    on s0 enter S27
    on s5 enter S10 }
  state S21 { on s0 enter S22
    on s2 enter S29
    initial enter Sub21
    state Sub21 }
  state S22 { on s0 enter S23
    on s4 enter S19
    on s1 enter S25
    on s3 if g0 enter S31
    on s6 if g0 enter S10
    on s5 if g0 enter S2 }
  state S23 { on s2 enter S24 }
  state S24 { on s4 enter S25
    on s2 enter S5
    on s6 enter S15 }
  state S25 { on s0 enter S26 }
  state S26 { on s4 enter S27
    on s1 enter S13
    on s2 if g0 enter S19 }
  state S27 { on s1 enter S28
    initial enter Sub27
    state Sub27 }
  state S28 { on s0 enter S29
    on s2 enter S20
    on s6 enter S2
    on s5 enter S2
    on s3 enter S17
    on s4 enter S1 }
  state S29 { on s0 enter S30
    on s2 enter S19
    on s5 enter S1
    on s6 enter S27 }
  state S30 { on s5 enter S31
    on s6 enter S17
    initial enter Sub30
    state Sub30 }
  state S31 { on s6 enter S32 }
  state S32
}
}
}
module M {
state machine SM28 {
  action a0
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 enter C1 else enter S12 }
  choice C1 { if g0 enter C2 else enter S21 }
  choice C2 { if g0 do { a0, a0 } enter C3 else do { a0, a0 } enter C8 }
  choice C3 { if g0 enter C4 else enter S14 }
  choice C4 { if g0 enter C5 else enter C7 }
  choice C5 { if g0 do { a0 } enter C6 else enter S25 }
  choice C6 { if g0 enter C7 else enter C8 }
  choice C7 { if g0 do { a0 } enter C8 else do { a0, a0 } enter S25 }
  choice C8 { if g0 do { a0, a0 } enter S0 else enter S16 }
  state S0 { on s0 do { a0, a0 } enter S1
    on s2 do { a0 }
    on s4 enter C7
    on s3 do { a0 } enter S4 }
  state S1 { on s0 do { a0, a0 } enter S2 }
  state S2 { on s1 do { a0 } enter S3
    initial enter Sub2
    state Sub2 }
  state S3 { on s0 enter S4
    on s4 do { a0 } enter S3
    on s2 do { a0 }
    on s1 if g0 do { a0, a0 } enter S6
    on s3 do { a0 } }
  state S4 { on s3 enter S5
    on s4 if g0 enter S20 }
  state S5 { on s1 enter S6 }
  state S6 { on s0 enter S7 }
  state S7 { on s4 enter S8
    on s3 enter C5 }
  state S8 { on s0 enter S9
    on s4 enter C0
    on s3 do { a0 }
    on s2 do { a0 } enter S5
    on s1 enter C1 }
  state S9 { on s0 enter S10
    on s2 enter S0
    on s4 enter C3
    on s3 enter S31
    on s1 if g0 do { a0, a0 } enter C3 }
  state S10 { on s3 enter S11
    on s1 do { a0 } enter S18 }
  state S11 { on s1 enter S12 }
  state S12 { on s1 do { a0 } enter S13 }
  state S13 { on s1 do { a0 } enter S14
    on s4 enter S32 }
  state S14 { on s1 enter S15
    on s0 enter C3
    on s2 do { a0 }
    on s4 do { a0 }
    on s3 enter S32 }
  state S15 { on s0 do { a0 } enter S16 }
  state S16 { on s2 do { a0 } enter S17
    on s3 enter S25
    on s4 do { a0 }
    on s1 enter C0
    on s0 enter S15 }
  state S17 { on s4 enter S18 }
  state S18 { on s1 enter S19
    on s3 do { a0 }
    on s0 if g0 do { a0, a0 } enter S27 }
  state S19 { on s3 enter S20
    initial enter Sub19
    state Sub19 }
  state S20 { on s4 enter S21
    on s0 if g0 enter S31
    on s1 enter C7 }
  state S21 { on s3 do { a0 } enter S22
    on s2 enter C5
    on s0 do { a0 } }
  state S22 { on s4 do { a0, a0 } enter S23 }
  state S23 { on s4 enter S24
    on s0 do { a0 } enter S10
    on s3 enter S30 }
  state S24 { on s4 do { a0, a0 } enter S25 }
  state S25 { on s2 enter S26
    on s0 do { a0 }
    on s1 enter C4
    on s3 do { a0 } enter C5 }
  state S26 { on s4 enter S27 }
  state S27 { on s3 enter S28
    on s2 if g0 enter C8
    on s4 if g0 enter C1
    on s1 enter S24
    initial enter Sub27
    state Sub27 }
  state S28 { on s0 enter S29
    on s4 if g0 enter S32
    on s3 do { a0 } enter S8
    on s2 enter C7
    on s1 do { a0 } enter C5 }
  state S29 { on s4 enter S30
    on s3 if g0 enter C2
    on s1 enter S23 }
  state S30 { on s3 do { a0 } enter S31
    initial enter Sub30
    state Sub30 }
  state S31 { on s0 do { a0 } enter S32 }
  state S32 { on s4 enter C0
    on s0 enter S29
    on s3 enter C5
    on s1 if g0 enter C5 }
}
}
module M {
state machine SM29 {
  action a0
  action a1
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
  choice C0 { if g0 enter C1 else enter C8 }
  choice C1 { if g0 enter C2 else do { a0, a1 } enter S2 }
  choice C2 { if g0 enter C3 else enter C4 }
  choice C3 { if g0 enter C4 else enter S3 }
  choice C4 { if g0 enter C5 else do { a1 } enter S6 }
  choice C5 { if g0 enter C6 else enter S4 }
  choice C6 { if g0 enter C7 else enter S2 }
  choice C7 { if g0 enter C8 else enter C8 }
  choice C8 { if g0 do { a1 } enter S0 else enter S4 }
  state S0 { on s23 enter S1 }
  state S1 { on s6 enter S2
    initial enter Sub1
    state Sub1 }
  state S2 { on s0 enter S3
    on s7 if g0 enter S6
    initial enter Sub2
    state Sub2 }
  state S3 { on s2 enter S4
    initial enter Sub3
    state Sub3 }
  state S4 { on s20 do { a0 } enter S5
    on s9 do { a1 }
    on s4 do { a1 } enter S0
    on s18 do { a0 } }
  state S5 { on s5 enter S6
    on s3 do { a0, a0 } enter C6
    on s10 enter C3
    on s11 do { a1 }
    on s17 do { a1 } }
  state S6 { on s0 do { a0, a1 } enter C0 }
}
}
module K {
state machine SM30 {
  action a0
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
  choice C0 { if g0 enter S0 else enter S12 }
  state S0 { on s6 enter S1
    on s8 do { a0 } }
  state S1 { on s7 enter S2
    on s2 if g0 do { a0 } enter S1
    on s3 do { a0 }
    on s8 enter C0 }
  state S2 { on s5 enter S3
    initial enter Sub2
    state Sub2 }
  state S3 { on s1 enter S4 }
  state S4 { on s7 enter S5
    on s6 if g0 enter C0
    on s5 if g0 enter C0
    on s2 do { a0 } }
  state S5 { on s3 enter S6
    on s7 enter S9
    initial enter Sub5
    state Sub5 }
  state S6 { on s0 enter S7
    on s4 do { a0 }
    on s2 do { a0 } enter C0
    initial enter Sub6
    state Sub6 }
  state S7 { on s2 enter S8
    on s6 do { a0, a0 } enter S16 }
  state S8 { on s2 enter S9
    on s8 enter S9
    on s0 do { a0 }
    on s5 enter S8 }
  state S9 { on s6 enter S10
    on s1 do { a0, a0 } enter C0
    on s7 do { a0, a0 } enter S5
    on s0 enter C0
    on s3 do { a0 }
    on s4 enter S12 }
  state S10 { on s3 enter S11
    on s2 enter S14
    on s5 do { a0, a0 } enter S12
    initial enter Sub10
    state Sub10 }
  state S11 { on s3 enter S12 }
  state S12 { on s0 enter S13
    on s3 do { a0 } enter C0
    on s1 do { a0 } }
  state S13 { on s8 do { a0 } enter S14 }
  state S14 { on s4 enter S15
    on s7 enter S3
    on s3 enter S16
    on s2 enter C0 }
  state S15 { on s3 enter S16
    on s6 do { a0 } enter S13
    on s5 if g0 enter C0
    on s4 do { a0 }
    on s8 enter C0
    on s2 if g0 enter S1 }
  state S16 { on s1 do { a0, a0 } enter C0
    on s0 enter S1
    on s7 enter C0
    on s5 if g0 enter C0
    on s2 enter S15
    on s8 if g0 do { a0, a0 } enter C0 }
}
}
module M {
state machine SM31 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  initial enter S0
  state S0 { on s0 do { a0, a2 } enter S1
    initial enter Sub0
    state Sub0 }
  state S1 { on s0 do { a0, a2 } enter S2 }
  state S2 { on s0 do { a2, a0 } enter S3
    initial enter Sub2
    state Sub2 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 enter S5 }
  state S5 { on s0 do { a2, a0 } enter S6 }
  state S6 { on s0 do { a1 } enter S7 }
  state S7 { on s0 enter S8 }
  state S8 { on s0 do { a1 } enter S0
    initial enter Sub8
    state Sub8 }
}
}
module K {
interface If32 {
  sync input port x0i0: [2] M.P26
  guarded input port x0i1: [6] M.P26
  output port x0o2: M.N.P25
  output port x0o3: M.P26
  output port x0o4: [6] M.P26
  guarded input port x0i5: [2] M.N.P25
  output port x0o6: [6] M.N.P25
  guarded input port x0i7: [2] M.P26
  guarded input port x0i8: M.P26
  output port x0o9: M.N.P25
  output port x0o10: M.N.P25
  output port x0o11: [6] M.P26
  output port x0o12: [3] M.N.P25
  output port x0o13: [3] M.N.P25
  guarded input port x0i14: [3] M.N.P25
  output port x0o15: [2] M.P26
  output port x0o16: [3] M.N.P25
  output port x0o17: M.P26
  sync input port x0i18: M.P26
  sync input port x0i19: M.N.P25
  output port x0o20: [3] M.N.P25
  guarded input port x0i21: [2] M.P26
  guarded input port x0i22: M.N.P25
  output port x0o23: M.P26
  output port x0o24: [2] M.N.P25
  guarded input port x0i25: M.P26
  sync input port x0i26: [3] M.N.P25
  output port x0o27: [2] M.P26
  sync input port x0i28: [2] M.P26
  output port x0o29: [3] M.N.P25
  guarded input port x0i30: [2] M.N.P25
  output port x0o31: [3] M.N.P25
  guarded input port x0i32: M.P26
}
}
module M {
interface If33 {
  output port x1o0: [2] M.P26
  output port x1o1: M.N.P25
  import K.If32
}
}
interface If34 {
  output port x2o0: [1] M.P26
  sync input port x2i1: [3] M.P26
  output port x2o2: M.P26
  guarded input port x2i3: [2] M.N.P25
  guarded input port x2i4: M.N.P25
  output port x2o5: [2] M.P26
  output port x2o6: [1] M.P26
  sync input port x2i7: [2] M.N.P25
  guarded input port x2i8: [3] M.P26
  guarded input port x2i9: [3] M.P26
  sync input port x2i10: [6] M.P26
  sync input port x2i11: M.N.P25
  sync input port x2i12: M.N.P25
  output port x2o13: M.P26
  sync input port x2i14: M.N.P25
  guarded input port x2i15: M.P26
  output port x2o16: [2] M.N.P25
  sync input port x2i17: [2] M.N.P25
  guarded input port x2i18: [1] M.N.P25
  output port x2o19: M.N.P25
  output port x2o20: [6] M.P26
  sync input port x2i21: [2] M.P26
  sync input port x2i22: [1] M.P26
  output port x2o23: [3] M.N.P25
  guarded input port x2i24: [6] M.P26
  sync input port x2i25: [1] M.N.P25
  output port x2o26: [6] M.N.P25
  guarded input port x2i27: [6] M.N.P25
  output port x2o28: [3] M.P26
  output port x2o29: [6] M.P26
  sync input port x2i30: [3] M.N.P25
  guarded input port x2i31: [2] M.P26
  output port x2o32: [6] M.N.P25
  import M.If33
}
module M {
interface If35 {
  output port x3o0: [3] M.P26
  guarded input port x3i1: M.N.P25
  sync input port x3i2: M.N.P25
  output port x3o3: [3] M.N.P25
  guarded input port x3i4: M.P26
  output port x3o5: M.N.P25
  output port x3o6: [6] M.N.P25
  sync input port x3i7: [1] M.N.P25
  output port x3o8: [6] M.P26
}
}
module K {
interface If36 {
  sync input port x4i0: M.P26
  guarded input port x4i1: M.P26
  sync input port x4i2: [2] M.P26
  output port x4o3: M.N.P25
  sync input port x4i4: [2] M.N.P25
  output port x4o5: M.N.P25
}
}
module M {
passive component AaC37 {
  product get port productGetOut
  command resp port cmdResponseOut
  product send port productSendOut
  text event port textEventOut
  sync product recv port productRecvIn
  param set port prmSetOut
  telemetry port tlmOut
  product request port productRequestOut
  command reg port cmdRegOut
  command recv port cmdIn
  event port eventOut
  param get port prmGetOut
  time get port timeGetOut
  output port po0: [6] M.P26
  sync input port pi1: [3] M.P26
  output port po2: [1] M.N.P25
  guarded input port pi3: M.N.P25
  import M.If33
  import K.If36
  telemetry ch0: U8
  telemetry ch1: F32
  telemetry ch2: M.S24 update on change
  telemetry ch3: U16 update on change
  telemetry ch4: I32 update on change
  telemetry ch5: I64 update on change
  telemetry ch6: F32
  telemetry ch7: I8
  telemetry ch8: U8 id 0x18
  telemetry ch9: I16 update on change
  telemetry ch10: M.N.S1
  telemetry ch11: F64 update on change
  event ev0() severity diagnostic format "e"
  event ev1(a0: I16, a1: I16) severity activity high id 0x3 format "e {} {}"
  event ev2() severity activity high id 0x6 format "e"
  event ev3() severity warning low format "e"
  event ev4(a0: U8, a1: F64) severity diagnostic id 0xC format "e {} {}"
  event ev5(a0: K.S6, a1: K.A20) severity activity high format "e {} {}"
  guarded command cmd0()
  guarded command cmd1(a0: K.A20, a1: K.BBT12)
  sync command cmd2(a0: M.S11, a1: I16)
  guarded command cmd3(a0: M.BBA3, a1: I8)
  guarded command cmd4()
  sync command cmd5(a0: M.N.E23, a1: M.N.S22)
  guarded command cmd6(a0: K.BBT12, a1: I8)
  guarded command cmd7()
  guarded command cmd8(a0: I32)
  guarded command cmd9()
  sync command cmd10(a0: U32)
  sync command cmd11(a0: U8, a1: M.N.S22)
  sync command cmd12(a0: M.N.S5, a1: I16)
  guarded command cmd13()
  sync command cmd14(a0: I8)
  guarded command cmd15()
  sync command cmd16(a0: M.T9)
  guarded command cmd17()
  sync command cmd18(a0: U8, a1: I8)
  sync command cmd19(a0: U8, a1: U8)
  sync command cmd20()
  sync command cmd21(a0: I16, a1: K.BBT12)
  guarded command cmd22()
  guarded command cmd23(a0: K.E14)
  guarded command cmd24()
  sync command cmd25(a0: I32, a1: M.N.S5)
  guarded command cmd26()
  sync command cmd27()
  sync command cmd28(a0: M.S24, a1: M.S21)
  sync command cmd29(a0: F32, a1: M.N.S5)
  sync command cmd30(a0: A8, a1: I32)
  guarded command cmd31(a0: I16)
  sync command cmd32(a0: U16, a1: M.BBA3)
  param prm0: F32 default 1
  param prm1: I8 default 1
  param prm2: U16 default 1 id 0x6
  param prm3: I16 default 1
  param prm4: F32 default 1 id 0xC
  product record rec0: M.T9 id 0x0
  product record rec1: K.S6 id 0x3
  product record rec2: bool id 0x6
  product record rec3: M.N.A19
  product record rec4: M.N.A19 id 0xC
  product record rec5: M.BBA3 array id 0xF
  product record rec6: U8 id 0x12
  product record rec7: I16
  product record rec8: M.S21 id 0x18
  product record rec9: U32 array
  product record rec10: M.N.S1
  product record rec11: M.N.A19 id 0x21
  product record rec12: U64 id 0x24
  product record rec13: I64 id 0x27
  product record rec14: M.N.S5 id 0x2A
  product record rec15: F64 array id 0x2D
  product record rec16: M.N.S22
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8
  product container cont9 id 0x1B
  product container cont10
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14
  product container cont15 id 0x2D
  product container cont16
  product container cont17
  product container cont18 id 0x36
  product container cont19 id 0x39
  product container cont20
  product container cont21 id 0x3F
  product container cont22
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29
  product container cont30
  product container cont31
  product container cont32 id 0x60
  product container cont33 id 0x63
}
}
module M {
module N {
passive component C38 {
  product send port productSendOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  command recv port cmdIn
  param get port prmGetOut
  event port eventOut
  time get port timeGetOut
  param set port prmSetOut
  product request port productRequestOut
  command reg port cmdRegOut
  product get port productGetOut
  text event port textEventOut
  sync product recv port productRecvIn
  guarded input port pi0: [2] M.N.P25
  sync input port pi1: [2] M.P26
  output port po2: M.P26
  sync input port pi3: [2] M.P26
  output port po4: [2] M.N.P25
  sync input port pi5: M.P26
  telemetry ch0: U8 id 0x0
  telemetry ch1: A8 id 0x3
  telemetry ch2: U32 id 0x6 update on change
  telemetry ch3: U64 id 0x9 update on change
  telemetry ch4: U16 id 0xC
  telemetry ch5: U64 id 0xF update on change
  telemetry ch6: F32 id 0x12 update on change
  telemetry ch7: M.S11 id 0x15 update on change
  telemetry ch8: M.N.E23 id 0x18 update on change
  telemetry ch9: I64 update on change
  telemetry ch10: I64 id 0x1E update on change
  telemetry ch11: U32 id 0x21 update on change
  telemetry ch12: U32 update on change
  telemetry ch13: I32 id 0x27 update on change
  telemetry ch14: M.T9 update on change
  telemetry ch15: M.S11 id 0x2D update on change
  telemetry ch16: U64
  telemetry ch17: M.S21 id 0x33 update on change
  telemetry ch18: F64 id 0x36
  telemetry ch19: F32 update on change
  telemetry ch20: F64 update on change
  telemetry ch21: F64 id 0x3F update on change
  telemetry ch22: F32 update on change
  telemetry ch23: M.N.S22
  telemetry ch24: A8 update on change
  telemetry ch25: I64
  telemetry ch26: I16
  telemetry ch27: M.S24 id 0x51 update on change
  telemetry ch28: I32
  telemetry ch29: U64 id 0x57
  telemetry ch30: I64 id 0x5A update on change
  telemetry ch31: F64 id 0x5D update on change
  telemetry ch32: U16 id 0x60
  event ev0() severity activity high id 0x0 format "e"
  event ev1(a0: M.N.S1, a1: K.E14) severity activity high id 0x3 format "e {} {}"
  event ev2(a0: F64, a1: U32) severity diagnostic id 0x6 format "e {} {}"
  event ev3() severity activity high format "e"
  event ev4() severity activity high id 0xC format "e"
  event ev5(a0: U64, a1: I16) severity diagnostic format "e {} {}"
  event ev6() severity diagnostic id 0x12 format "e"
  event ev7(a0: U8) severity warning low format "e {}"
  event ev8(a0: M.BBA3) severity activity high format "e {}"
  event ev9() severity activity high format "e"
  event ev10(a0: M.N.S22) severity diagnostic format "e {}"
  event ev11(a0: string size 13) severity warning low format "e {}"
  event ev12(a0: U8, a1: M.N.S1) severity activity high format "e {} {}"
  event ev13(a0: M.S24, a1: M.S21) severity warning low format "e {} {}"
  event ev14(a0: M.BBA3) severity diagnostic id 0x2A format "e {}"
  event ev15() severity warning low format "e"
  event ev16() severity activity high id 0x30 format "e"
  event ev17() severity activity high format "e"
  event ev18() severity activity high format "e"
  event ev19() severity diagnostic id 0x39 format "e"
  event ev20() severity diagnostic format "e"
  event ev21(a0: M.N.S5, a1: I8) severity warning low format "e {} {}"
  event ev22() severity diagnostic format "e"
  event ev23(a0: U32, a1: A8) severity diagnostic id 0x45 format "e {} {}"
  event ev24(a0: M.S11) severity activity high id 0x48 format "e {}"
  event ev25() severity diagnostic format "e"
  event ev26() severity diagnostic id 0x4E format "e"
  event ev27() severity warning low id 0x51 format "e"
  event ev28() severity warning low id 0x54 format "e"
  event ev29() severity warning low id 0x57 format "e"
  event ev30(a0: M.S11) severity warning low id 0x5A format "e {}"
  event ev31(a0: M.S21) severity diagnostic format "e {}"
  event ev32() severity activity high format "e"
  guarded command cmd0(a0: M.N.E23, a1: F32)
  guarded command cmd1()
  guarded command cmd2(a0: M.S21)
  guarded command cmd3()
  sync command cmd4(a0: I8)
  sync command cmd5()
  sync command cmd6()
  sync command cmd7()
  guarded command cmd8()
  guarded command cmd9(a0: string size 20)
  sync command cmd10(a0: string)
  guarded command cmd11(a0: A8, a1: bool)
  guarded command cmd12(a0: M.BBA3)
  sync command cmd13(a0: M.N.E23, a1: I8)
  sync command cmd14(a0: I16, a1: K.E14)
  guarded command cmd15()
  sync command cmd16(a0: I16, a1: A8)
  sync command cmd17(a0: U16)
  guarded command cmd18()
  guarded command cmd19(a0: I8, a1: I8)
  sync command cmd20(a0: M.BBA3, a1: K.E14)
  sync command cmd21()
  sync command cmd22()
  sync command cmd23()
  guarded command cmd24()
  guarded command cmd25(a0: string size 5)
  guarded command cmd26(a0: U8, a1: M.T9)
  guarded command cmd27(a0: I8)
  sync command cmd28(a0: K.E14, a1: K.A20)
  guarded command cmd29(a0: string size 25)
  sync command cmd30(a0: M.N.E23, a1: M.N.S5)
  sync command cmd31(a0: U64, a1: M.BBA3)
  guarded command cmd32(a0: bool, a1: string size 9)
  param prm0: I16 default 1
  param prm1: F32 default 1
  param prm2: I32 default 1
  param prm3: I32 default 1
  param prm4: I8 default 1 id 0xC
  param prm5: I64 default 1 id 0xF
  param prm6: U8 default 1
  param prm7: F32 default 1 id 0x15
  param prm8: U16 default 1 id 0x18
  param prm9: U8 default 1
  param prm10: U16 default 1 id 0x1E
  param prm11: I8 default 1 id 0x21
  param prm12: I8 default 1 id 0x24
  param prm13: I16 default 1
  param prm14: I8 default 1 id 0x2A
  param prm15: U16 default 1 id 0x2D
  param prm16: I64 default 1 id 0x30
  param prm17: U16 default 1 id 0x33
  param prm18: U64 default 1 id 0x36
  param prm19: I32 default 1
  param prm20: U8 default 1
  param prm21: U32 default 1 id 0x3F
  param prm22: F32 default 1 id 0x42
  param prm23: I64 default 1
  param prm24: I64 default 1
  param prm25: U64 default 1 id 0x4B
  param prm26: I16 default 1
  param prm27: I16 default 1
  param prm28: I32 default 1 id 0x54
  param prm29: I16 default 1
  param prm30: I32 default 1 id 0x5A
  param prm31: F32 default 1
  param prm32: U64 default 1
  product record rec0: string size 27 id 0x0
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
}
}
}
module M {
module N {
queued component C39 {
  command resp port cmdResponseOut
  param set port prmSetOut
  event port eventOut
  telemetry port tlmOut
  text event port textEventOut
  command recv port cmdIn
  command reg port cmdRegOut
  product request port productRequestOut
  param get port prmGetOut
  product get port productGetOut
  time get port timeGetOut
  product send port productSendOut
  sync product recv port productRecvIn
  async input port pi0: [2] M.P26
  guarded input port pi1: [2] M.P26
  output port po2: [2] M.N.P25
  async input port pi3: [6] M.P26
  output port po4: [6] M.N.P25
  async input port pi5: [3] M.P26
  guarded input port pi6: M.P26
  output port po7: M.P26
  output port po8: M.N.P25
  telemetry ch0: K.E14 id 0x0 update on change
  telemetry ch1: M.T9 id 0x3
  telemetry ch2: M.S11 id 0x6 update on change
  telemetry ch3: U16 id 0x9 update on change
  telemetry ch4: M.S21 id 0xC update on change
  telemetry ch5: I64 update on change
  telemetry ch6: U8 update on change
  telemetry ch7: M.S11
  telemetry ch8: U16 id 0x18 update on change
  telemetry ch9: I64
  telemetry ch10: U32 id 0x1E update on change
  telemetry ch11: I16 id 0x21
  telemetry ch12: K.A20
  telemetry ch13: I16
  telemetry ch14: M.BBA3
  telemetry ch15: I64
  telemetry ch16: I32
  telemetry ch17: K.E14 id 0x33
  telemetry ch18: A8 update on change
  telemetry ch19: M.S11 update on change
  telemetry ch20: M.N.S22 update on change
  telemetry ch21: F64
  telemetry ch22: M.S21 update on change
  telemetry ch23: I32 update on change
  telemetry ch24: F32 id 0x48 update on change
  telemetry ch25: M.N.S5 id 0x4B update on change
  telemetry ch26: M.N.S1 id 0x4E update on change
  telemetry ch27: I16 id 0x51 update on change
  telemetry ch28: M.N.S1
  telemetry ch29: U32 update on change
  telemetry ch30: U8 id 0x5A
  telemetry ch31: I16 update on change
  telemetry ch32: M.S21 id 0x60
  event ev0(a0: M.S21) severity activity high id 0x0 format "e {}"
  event ev1() severity diagnostic id 0x3 format "e"
  event ev2(a0: K.E14, a1: K.E14) severity diagnostic format "e {} {}"
  event ev3(a0: M.N.S22) severity diagnostic id 0x9 format "e {}"
  sync command cmd0(a0: I64, a1: I16)
  guarded command cmd1(a0: U16, a1: K.A20)
  guarded command cmd2(a0: I8)
  sync command cmd3(a0: M.N.S5, a1: F64)
  sync command cmd4(a0: K.BBT12)
  param prm0: U8 default 1
  param prm1: U8 default 1
  param prm2: U64 default 1 id 0x6
  param prm3: I8 default 1 id 0x9
  param prm4: F32 default 1 id 0xC
  param prm5: F64 default 1
  param prm6: I16 default 1
  param prm7: I64 default 1 id 0x15
  param prm8: U64 default 1
  param prm9: I16 default 1
  param prm10: U64 default 1
  param prm11: I32 default 1
  param prm12: I32 default 1 id 0x24
  param prm13: U8 default 1 id 0x27
  param prm14: U16 default 1
  param prm15: I32 default 1 id 0x2D
  param prm16: I16 default 1
  param prm17: U8 default 1
  param prm18: F64 default 1
  param prm19: U64 default 1
  param prm20: F64 default 1 id 0x3C
  param prm21: F32 default 1 id 0x3F
  param prm22: F64 default 1
  param prm23: F32 default 1
  param prm24: U16 default 1 id 0x48
  param prm25: I32 default 1
  param prm26: I16 default 1 id 0x4E
  param prm27: F64 default 1
  param prm28: I16 default 1 id 0x54
  param prm29: F64 default 1 id 0x57
  param prm30: I8 default 1
  param prm31: U16 default 1
  param prm32: F32 default 1 id 0x60
  product record rec0: M.S24 id 0x0
  product record rec1: M.BBA3 array id 0x3
  product record rec2: U32 array id 0x6
  product record rec3: M.S11
  product record rec4: I8
  product record rec5: M.S11 id 0xF
  product record rec6: F32 id 0x12
  product record rec7: A8
  product record rec8: I64
  product record rec9: U8 id 0x1B
  product record rec10: K.BBT12
  product record rec11: M.N.A19 id 0x21
  product record rec12: M.N.E23 id 0x24
  product record rec13: M.S24
  product record rec14: I64 array
  product record rec15: K.E14 id 0x2D
  product record rec16: M.S21 id 0x30
  product record rec17: K.A20 array
  product record rec18: M.S11 array
  product record rec19: I16
  product record rec20: K.A20
  product record rec21: A8 id 0x3F
  product record rec22: I64 array id 0x42
  product record rec23: M.S11
  product record rec24: M.N.A19 id 0x48
  product record rec25: I32
  product record rec26: M.N.S5
  product record rec27: F64 array id 0x51
  product record rec28: M.N.E23 id 0x54
  product record rec29: M.BBA3 id 0x57
  product record rec30: A8
  product record rec31: M.N.S1 array
  product record rec32: M.S24
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8
  product container cont9
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18
  product container cont19
  product container cont20 id 0x3C
  product container cont21
  product container cont22 id 0x42
  product container cont23
  product container cont24
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29
  product container cont30 id 0x5A
  product container cont31
  product container cont32
  internal port ip0()
  internal port ip1(a0: I16, a1: M.N.E23)
  internal port ip2()
  internal port ip3(a0: K.BBT12, a1: M.S21)
  internal port ip4()
  internal port ip5()
  internal port ip6(a0: F64)
  internal port ip7()
  internal port ip8()
  state machine instance smi0: K.SM30
  state machine instance smi1: M.N.SM27
  state machine instance smi2: M.N.SM27
  state machine instance smi3: M.SM28
  state machine instance smi4: K.SM30
  state machine instance smi5: M.SM29
}
}
}
passive component C40 {
  command resp port cmdResponseOut
  param set port prmSetOut
  text event port textEventOut
  product request port productRequestOut
  sync product recv port productRecvIn
  time get port timeGetOut
  command reg port cmdRegOut
  param get port prmGetOut
  command recv port cmdIn
  product send port productSendOut
  telemetry port tlmOut
  event port eventOut
  product get port productGetOut
  sync input port pi0: [2] M.N.P25
  sync input port pi1: M.N.P25
  guarded input port pi2: [6] M.P26
  output port po3: [6] M.N.P25
  sync input port pi4: [3] M.P26
  guarded input port pi5: M.P26
  sync input port pi6: [3] M.P26
  guarded input port pi7: M.N.P25
  guarded input port pi8: M.N.P25
  guarded input port pi9: [3] M.N.P25
  sync input port pi10: [2] M.N.P25
  output port po11: [3] M.P26
  output port po12: M.P26
  output port po13: M.N.P25
  output port po14: M.N.P25
  sync input port pi15: [6] M.N.P25
  output port po16: M.P26
  guarded input port pi17: M.N.P25
  output port po18: M.N.P25
  output port po19: [6] M.N.P25
  sync input port pi20: [1] M.N.P25
  output port po21: [6] M.P26
  sync input port pi22: [1] M.N.P25
  output port po23: [3] M.N.P25
  output port po24: [6] M.N.P25
  sync input port pi25: [2] M.N.P25
  sync input port pi26: [3] M.N.P25
  guarded input port pi27: M.N.P25
  output port po28: M.N.P25
  sync input port pi29: M.N.P25
  output port po30: [2] M.P26
  output port po31: [3] M.N.P25
  sync input port pi32: [3] M.P26
  import K.If36
  telemetry ch0: A8 update on change
  telemetry ch1: M.N.S5 id 0x3
  telemetry ch2: M.S21 update on change
  telemetry ch3: U8 update on change
  telemetry ch4: F64
  telemetry ch5: I64 update on change
  telemetry ch6: I64
  telemetry ch7: M.N.S1 id 0x15
  telemetry ch8: bool id 0x18
  telemetry ch9: I32 id 0x1B
  telemetry ch10: F32
  telemetry ch11: U64
  telemetry ch12: I16
  telemetry ch13: I64 id 0x27
  telemetry ch14: F32 update on change
  telemetry ch15: M.T9 update on change
  telemetry ch16: U64
  telemetry ch17: F64 id 0x33 update on change
  telemetry ch18: I32
  telemetry ch19: F32 id 0x39 update on change
  telemetry ch20: F64 id 0x3C update on change
  telemetry ch21: F32 id 0x3F
  telemetry ch22: M.BBA3 id 0x42
  telemetry ch23: I64
  telemetry ch24: K.A20 update on change
  telemetry ch25: K.S6
  telemetry ch26: I8 id 0x4E update on change
  telemetry ch27: F64
  telemetry ch28: F64 id 0x54
  telemetry ch29: I16
  telemetry ch30: I16 id 0x5A update on change
  telemetry ch31: M.N.S5 id 0x5D
  telemetry ch32: K.E14 id 0x60 update on change
  event ev0(a0: F64, a1: I8) severity diagnostic format "e {} {}"
  event ev1(a0: bool) severity activity high format "e {}"
  event ev2() severity warning low format "e"
  event ev3(a0: K.A20) severity activity high format "e {}"
  event ev4(a0: I64, a1: K.S6) severity diagnostic format "e {} {}"
  guarded command cmd0(a0: I64, a1: A8)
  guarded command cmd1(a0: M.N.S1)
  guarded command cmd2(a0: M.T9, a1: M.N.A19)
  sync command cmd3(a0: K.A20, a1: F32)
  guarded command cmd4(a0: I8, a1: U32)
  sync command cmd5()
  guarded command cmd6()
  sync command cmd7()
  guarded command cmd8(a0: M.N.E23)
  guarded command cmd9()
  sync command cmd10(a0: string, a1: U64)
  sync command cmd11(a0: U8)
  sync command cmd12(a0: M.S24)
  guarded command cmd13()
  sync command cmd14(a0: M.N.S5)
  sync command cmd15()
  guarded command cmd16(a0: I32)
  guarded command cmd17(a0: M.N.A19, a1: M.N.S1)
  guarded command cmd18(a0: M.S11)
  sync command cmd19(a0: I8)
  sync command cmd20(a0: A8)
  sync command cmd21(a0: I8, a1: U8)
  guarded command cmd22()
  sync command cmd23(a0: bool)
  guarded command cmd24()
  guarded command cmd25(a0: A8)
  sync command cmd26(a0: K.S6)
  sync command cmd27(a0: M.BBA3)
  sync command cmd28(a0: M.T9, a1: I8)
  guarded command cmd29(a0: A8)
  sync command cmd30(a0: M.N.S1)
  guarded command cmd31(a0: U16)
  sync command cmd32(a0: M.BBA3)
  param prm0: I16 default 1
  param prm1: I8 default 1
  param prm2: I8 default 1
  param prm3: I64 default 1 id 0x9
  param prm4: F64 default 1
  param prm5: I16 default 1 id 0xF
  param prm6: U64 default 1
  param prm7: U64 default 1 id 0x15
  param prm8: U16 default 1 id 0x18
  product record rec0: M.T9 array
  product record rec1: U16 array
  product record rec2: I8 id 0x6
  product record rec3: bool id 0x9
  product record rec4: I64
  product record rec5: U64 array
  product record rec6: U32 array id 0x12
  product record rec7: K.BBT12
  product record rec8: M.BBA3
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16
  product container cont17
  product container cont18
  product container cont19
  product container cont20
  product container cont21
  product container cont22
  product container cont23
  product container cont24
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27
  product container cont28
  product container cont29
  product container cont30 id 0x5A
  product container cont31 id 0x5D
  product container cont32
  product container cont33
}
module M {
module N {
passive component C41 {
  product request port productRequestOut
  text event port textEventOut
  param get port prmGetOut
  product send port productSendOut
  time get port timeGetOut
  command resp port cmdResponseOut
  command recv port cmdIn
  command reg port cmdRegOut
  product get port productGetOut
  event port eventOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  param set port prmSetOut
  guarded input port pi0: [6] M.N.P25
  output port po1: M.P26
  guarded input port pi2: [2] M.P26
  guarded input port pi3: M.P26
  sync input port pi4: M.P26
  output port po5: [3] M.P26
  guarded input port pi6: [2] M.P26
  sync input port pi7: [2] M.P26
  output port po8: [1] M.N.P25
  output port po9: M.N.P25
  guarded input port pi10: [3] M.P26
  output port po11: [3] M.N.P25
  telemetry ch0: M.S21
  telemetry ch1: bool update on change
  telemetry ch2: U32 id 0x6 update on change
  telemetry ch3: K.A20 id 0x9
  telemetry ch4: K.A20 id 0xC update on change
  telemetry ch5: U8 update on change
  telemetry ch6: U16 id 0x12 update on change
  telemetry ch7: U64 id 0x15 update on change
  telemetry ch8: M.N.S22 update on change
  telemetry ch9: I64 id 0x1B update on change
  telemetry ch10: M.S24 id 0x1E
  telemetry ch11: F64 update on change
  telemetry ch12: M.S11 id 0x24 update on change
  telemetry ch13: F32 id 0x27 update on change
  telemetry ch14: U8 update on change
  telemetry ch15: I64
  telemetry ch16: I64 update on change
  telemetry ch17: I64 id 0x33
  telemetry ch18: F64 update on change
  telemetry ch19: U64
  telemetry ch20: M.S21 update on change
  telemetry ch21: K.BBT12 id 0x3F
  telemetry ch22: U32 id 0x42
  telemetry ch23: M.S11
  telemetry ch24: I32 update on change
  telemetry ch25: I8 id 0x4B
  telemetry ch26: A8 update on change
  telemetry ch27: U16 id 0x51
  telemetry ch28: U16 update on change
  telemetry ch29: U32
  telemetry ch30: U16 update on change
  telemetry ch31: I32 id 0x5D update on change
  telemetry ch32: I16 update on change
  event ev0() severity activity high format "e"
  event ev1(a0: A8) severity warning low format "e {}"
  event ev2() severity activity high id 0x6 format "e"
  event ev3() severity warning low id 0x9 format "e"
  event ev4(a0: bool, a1: U16) severity warning low format "e {} {}"
  guarded command cmd0(a0: bool, a1: M.N.S1)
  sync command cmd1()
  sync command cmd2(a0: M.N.E23, a1: bool)
  guarded command cmd3(a0: M.N.S5, a1: K.E14)
  sync command cmd4()
  sync command cmd5()
  guarded command cmd6()
  guarded command cmd7(a0: U8, a1: M.S11)
  sync command cmd8()
  sync command cmd9()
  guarded command cmd10()
  guarded command cmd11(a0: A8, a1: M.N.E23)
  guarded command cmd12(a0: bool, a1: M.N.S22)
  sync command cmd13(a0: A8, a1: U8)
  sync command cmd14(a0: M.N.S1)
  sync command cmd15()
  sync command cmd16()
  sync command cmd17(a0: string size 6)
  sync command cmd18(a0: M.T9, a1: U8)
  guarded command cmd19()
  sync command cmd20(a0: M.N.E23)
  guarded command cmd21(a0: M.N.E23, a1: I64)
  guarded command cmd22(a0: M.N.S5)
  guarded command cmd23()
  sync command cmd24(a0: K.E14, a1: U8)
  sync command cmd25(a0: M.S24)
  guarded command cmd26()
  guarded command cmd27()
  guarded command cmd28()
  sync command cmd29()
  sync command cmd30()
  guarded command cmd31(a0: I8)
  sync command cmd32()
  param prm0: I16 default 1
  param prm1: U8 default 1
  param prm2: I64 default 1
  param prm3: I32 default 1 id 0x9
  param prm4: F32 default 1 id 0xC
  param prm5: F32 default 1
  param prm6: U8 default 1 id 0x12
  param prm7: I32 default 1
  param prm8: I16 default 1 id 0x18
  param prm9: I32 default 1 id 0x1B
  param prm10: U32 default 1 id 0x1E
  param prm11: U64 default 1 id 0x21
  param prm12: U64 default 1 id 0x24
  param prm13: I8 default 1 id 0x27
  param prm14: U64 default 1 id 0x2A
  param prm15: F32 default 1 id 0x2D
  param prm16: I32 default 1
  param prm17: U8 default 1
  param prm18: I16 default 1
  param prm19: U64 default 1 id 0x39
  param prm20: U32 default 1
  param prm21: U16 default 1
  param prm22: U64 default 1 id 0x42
  param prm23: F32 default 1 id 0x45
  param prm24: I32 default 1
  param prm25: U8 default 1
  param prm26: U8 default 1
  param prm27: U64 default 1 id 0x51
  param prm28: U16 default 1
  param prm29: U16 default 1
  param prm30: U32 default 1 id 0x5A
  param prm31: I32 default 1 id 0x5D
  param prm32: I8 default 1 id 0x60
  param prm33: U16 default 1 id 0x63
  product record rec0: I16
  product record rec1: F32 array id 0x3
  product record rec2: K.S6 id 0x6
  product record rec3: K.A20
  product record rec4: U64 id 0xC
  product record rec5: M.N.E23 id 0xF
  product record rec6: F32 array id 0x12
  product record rec7: M.N.S5
  product record rec8: K.E14 id 0x18
  product record rec9: U8
  product record rec10: M.S11 id 0x1E
  product record rec11: M.N.A19 id 0x21
  product record rec12: M.S24
  product record rec13: string array id 0x27
  product record rec14: M.S11
  product record rec15: K.BBT12 id 0x2D
  product record rec16: M.S24 id 0x30
  product record rec17: U8 id 0x33
  product record rec18: K.A20
  product record rec19: M.N.E23 array id 0x39
  product record rec20: M.N.S5 array id 0x3C
  product record rec21: I8 array id 0x3F
  product record rec22: I32 array id 0x42
  product record rec23: M.BBA3 id 0x45
  product record rec24: A8 array id 0x48
  product record rec25: A8 id 0x4B
  product record rec26: K.A20
  product record rec27: U16 array id 0x51
  product record rec28: M.S24 id 0x54
  product record rec29: bool id 0x57
  product record rec30: K.E14 array
  product record rec31: I64
  product record rec32: M.N.S22
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
}
}
}
module K {
queued component C42 {
  event port eventOut
  text event port textEventOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  param set port prmSetOut
  command recv port cmdIn
  param get port prmGetOut
  product send port productSendOut
  product request port productRequestOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  product get port productGetOut
  time get port timeGetOut
  event ev2() severity activity high format "e"
  product record rec5: M.N.S5 array
  product container cont5
  event ev29(a0: M.N.E23, a1: string size 38) severity warning low format "e {} {}"
  event ev16(a0: M.T9) severity warning low format "e {}"
  event ev23(a0: I64, a1: M.T9) severity diagnostic format "e {} {}"
  event ev10(a0: I64, a1: I32) severity warning low format "e {} {}"
  guarded command cmd20()
  event ev19(a0: M.S24) severity warning low format "e {}"
  product container cont7
  event ev9() severity diagnostic format "e"
  guarded command cmd33(a0: M.S21, a1: K.BBT12)
  product container cont8
  event ev4(a0: A8, a1: I32) severity activity high format "e {} {}"
  guarded input port pi2: [2] M.N.P25
  guarded command cmd29(a0: M.N.E23, a1: F32)
  async input port pi6: [6] M.N.P25
  event ev20() severity activity high format "e"
  sync command cmd4()
  product container cont3
  product container cont1
  product container cont6
  guarded command cmd32(a0: I64, a1: U8)
  event ev1() severity warning low format "e"
  import If34
  guarded command cmd10(a0: K.A20)
  product record rec7: F32
  internal port ip3()
  sync command cmd11(a0: I16)
  guarded command cmd13(a0: I32)
  sync command cmd1(a0: M.S21, a1: U8)
  event ev22(a0: K.E14, a1: K.BBT12) severity activity high format "e {} {}"
  sync input port pi9: [6] M.P26
  guarded command cmd26(a0: M.N.S22, a1: K.BBT12)
  async command cmd18(a0: U32)
  internal port ip0(a0: string, a1: M.S24)
  telemetry ch5: F64 update on change
  event ev28(a0: U16, a1: U32) severity activity high format "e {} {}"
  guarded command cmd31(a0: F64, a1: U16)
  internal port ip4(a0: bool)
  event ev21() severity warning low format "e"
  product record rec10: M.S21 array
  product record rec1: string size 21
  guarded command cmd12()
  guarded command cmd27(a0: I16)
  param prm0: U16 default 1
  event ev8() severity warning low format "e"
  sync command cmd5(a0: I32, a1: M.N.S5)
  async input port pi0: M.P26
  internal port ip1()
  event ev18(a0: U32) severity activity high format "e {}"
  event ev11(a0: M.S11) severity diagnostic format "e {}"
  sync command cmd23(a0: M.S24)
  event ev7(a0: U8) severity activity high format "e {}"
  event ev0(a0: I8) severity warning low format "e {}"
  guarded input port pi4: M.N.P25
  sync command cmd15(a0: M.T9, a1: M.S24)
  event ev15(a0: M.S11) severity warning low format "e {}"
  guarded command cmd6()
  guarded command cmd3(a0: M.S24)
  telemetry ch4: I8
  param prm2: I16 default 1
  product record rec0: M.N.S5
  guarded command cmd25(a0: I8, a1: bool)
  state machine instance smi0: K.SM30
  event ev5() severity diagnostic format "e"
  event ev26(a0: I32) severity warning low format "e {}"
  sync input port pi11: M.P26
  product container cont11
  param prm1: F32 default 1
  product record rec3: I32
  telemetry ch2: I32 update on change
  guarded command cmd0(a0: K.E14)
  event ev12(a0: M.N.S1, a1: I32) severity warning low format "e {} {}"
  sync command cmd24(a0: M.S24)
  event ev24(a0: K.A20) severity diagnostic format "e {}"
  guarded command cmd30()
  event ev14() severity activity high format "e"
  event ev6(a0: K.BBT12, a1: M.S24) severity warning low format "e {} {}"
  param prm4: F64 default 1
  sync command cmd22()
  param prm5: I16 default 1
  product record rec4: string
  product container cont9
  sync command cmd8(a0: M.N.S22, a1: M.N.E23)
  guarded input port pi8: [2] M.P26
  param prm3: U32 default 1
  event ev27(a0: U64, a1: M.T9) severity diagnostic format "e {} {}"
  event ev25(a0: I16, a1: A8) severity activity high format "e {} {}"
  event ev32(a0: I16) severity warning low format "e {}"
  guarded command cmd28(a0: M.S21, a1: I64)
  event ev30(a0: K.BBT12) severity activity high format "e {}"
  sync command cmd19(a0: U64)
  product record rec8: M.N.S22 array
  async command cmd16()
  product container cont0
  product record rec2: M.N.E23
  event ev13() severity warning low format "e"
  event ev3(a0: M.N.A19, a1: U64) severity diagnostic format "e {} {}"
  event ev33() severity warning low format "e"
  output port po1: M.N.P25
  telemetry ch3: U32 update on change
  async command cmd21()
  product record rec6: I64
  guarded command cmd7()
  sync command cmd14(a0: M.T9, a1: A8)
  product container cont4
  async command cmd9(a0: F32)
  guarded command cmd17()
  event ev17(a0: M.S24, a1: bool) severity diagnostic format "e {} {}"
  product container cont10
  event ev31() severity warning low format "e"
  output port po10: [2] M.P26
  output port po5: [2] M.N.P25
  param prm6: U16 default 1
  output port po3: M.P26
  guarded command cmd2(a0: I64)
  internal port ip2(a0: U64)
  product container cont2
  telemetry ch1: I32 update on change
  telemetry ch0: U16 update on change
  product record rec11: I8 array
  product record rec9: I64
  sync input port pi7: M.P26
}
}
module K {
instance Aai43: M.N.C38 base id 0x10000
}
module M {
module N {
instance i44: M.N.C38 base id 0x20000
}
}
module M {
instance i45: M.N.C39 base id 0x30000 queue size 10
}
instance i46: M.N.C41 base id 0x40000
module M {
module N {
instance i47: M.N.C41 base id 0x50000
}
}
module M {
instance i48: K.C42 base id 0x60000 queue size 10
}
module M {
module N {
instance i49: M.N.C41 base id 0x70000
}
}
module M {
module N {
instance i50: M.AaC37 base id 0x80000
}
}
instance i51: M.N.C41 base id 0x90000
module M {
instance i52: C40 base id 0xA0000
}
module K {
instance i53: M.N.C38 base id 0xB0000
}
module M {
instance i54: C40 base id 0xC0000
}
module M {
topology Top55 {
  instance M.i48
  instance i46
  instance M.N.i50
  instance K.Aai43
  instance M.i45
  instance M.N.i44
  instance M.i54
  instance M.N.i49
  instance i51
  instance M.i52
  instance M.N.i47
  instance K.i53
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
  connections G0 {
    M.i48.x0o3[0] -> M.N.i50.x0i0
    M.N.i49.po9 -> M.i52.pi15
    M.i54.po11[0] -> M.i45.pi0
    M.i45.po2 -> M.i54.pi26
    M.i52.po14 -> i51.pi0
  }
  connections G1 {
    M.i45.po8[0] -> M.i48.x2i18[0]
    M.N.i44.po2 -> M.i54.pi32
    K.Aai43.po2[0] -> M.N.i50.x0i28
    M.N.i44.po4[0] -> M.i52.pi27
  }
}
}
