module K {
interface If10 {
  output port x0o0: [3] M.P4
  sync input port x0i1: [6] M.P4
  output port x0o2: M.P4
  sync input port x0i3: [2] M.P4
  output port x0o4: M.P4
  output port x0o5: [6] M.P4
  sync input port x0i6: M.P4
  sync input port x0i7: M.P4
  output port x0o8: [3] M.P4
  output port x0o9: [2] M.P4
  sync input port x0i10: M.P4
  guarded input port x0i11: [3] M.P4
  guarded input port x0i12: [2] M.P4
  output port x0o13: M.P4
  output port x0o14: [3] M.P4
  sync input port x0i15: [6] M.P4
  output port x0o16: [2] M.P4
}
}
state machine BBSM9 {
  action a0
  action a1
  guard g0
  signal s0
  signal s1
  initial enter C0
  choice C0 { if g0 do { a0 } enter C1 else enter C1 }
  choice C1 { if g0 do { a1, a1 } enter C2 else enter C4 }
  choice C2 { if g0 enter C3 else do { a0 } enter S0 }
  choice C3 { if g0 do { a0, a1 } enter C4 else enter S0 }
  choice C4 { if g0 enter S0 else do { a1, a1 } enter S1 }
  state S0 { on s0 do { a0, a1 } enter S1 }
  state S1 { on s1 do { a0, a1 } enter S2 }
  state S2 { on s1 do { a1 } enter C0 }
}
instance i16: M.C12 base id 0x30000
module M {
state machine SM7 {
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
  initial do { a0, a0 } enter S0
  choice C0 { if g0 enter C1 else enter C1 }
  choice C1 { if g1 do { a0, a0 } enter C2 else enter S0 }
  choice C2 { if g0 enter C3 else do { a0 } enter S2 }
  choice C3 { if g1 enter C4 else do { a0 } enter S7 }
  choice C4 { if g0 enter C5 else enter C7 }
  choice C5 { if g1 enter C6 else do { a0, a0 } enter C8 }
  choice C6 { if g1 enter C7 else enter C8 }
  choice C7 { if g0 enter C8 else do { a0 } enter S14 }
  choice C8 { if g0 enter S0 else do { a0, a0 } enter S2 }
  state S0 { on s6 enter S1 }
  state S1 { on s2 do { a0, a0 } enter S2
    on s4 do { a0, a0 } enter S27 }
  state S2 { on s3 enter S3
    on s1 enter S0
    on s0 enter C4
    on s4 enter S27
    on s6 if g0 enter S23
    on s2 enter S13 }
  state S3 { on s3 do { a0 } enter S4
    on s0 if g0 enter C1
    on s5 enter S19
    on s6 if g1 enter C4
    on s4 do { a0 } }
  state S4 { on s0 enter S5
    on s4 if g1 enter S28
    on s5 if g0 do { a0 } enter C5
    on s3 do { a0 }
    on s1 if g0 enter C2 }
  state S5 { on s6 do { a0, a0 } enter S6
    on s0 enter S0
    on s2 do { a0 }
    on s1 if g1 enter S29 }
  state S6 { on s2 enter S7 }
  state S7 { on s5 enter S8
    on s4 if g0 enter S28
    on s3 enter C7
    on s0 enter S31
    on s1 do { a0, a0 } enter S23 }
  state S8 { on s4 enter S9
    on s6 if g0 enter C6
    on s5 enter S23
    on s2 do { a0, a0 } enter S26
    on s1 enter C4
    on s3 enter C4 }
  state S9 { on s5 enter S10
    on s1 enter C1
    on s2 enter S8
    on s0 do { a0 } enter S30
    on s3 do { a0, a0 } enter S23 }
  state S10 { on s0 enter S11
    on s3 enter S27
    on s1 if g1 enter S6
    initial enter Sub10
    state Sub10 }
  state S11 { on s4 do { a0 } enter S12 }
  state S12 { on s6 enter S13
    on s1 enter S30
    on s3 enter S8
    on s0 enter C5
    on s2 enter S12
    on s4 enter S16 }
  state S13 { on s0 do { a0, a0 } enter S14 }
  state S14 { on s1 enter S15
    on s0 enter C1
    on s6 enter C1
    initial enter Sub14
    state Sub14 }
  state S15 { on s2 enter S16
    on s6 enter C6 }
  state S16 { on s1 enter S17
    on s6 if g0 enter C0
    on s0 enter C5
    on s5 do { a0 }
    on s4 if g0 enter C4 }
  state S17 { on s2 enter S18
    on s1 do { a0 }
    on s0 enter C3
    on s6 if g1 enter S15
    on s3 if g0 do { a0 } enter C1
    on s4 enter C3 }
  state S18 { on s4 do { a0 } enter S19 }
  state S19 { on s6 enter S20 }
  state S20 { on s2 enter S21
    on s0 if g0 enter C5
    on s6 enter S22
    on s1 do { a0 }
    on s3 if g0 enter S19
    on s4 enter C2 }
  state S21 { on s4 enter S22 }
  state S22 { on s3 enter S23
    on s0 enter C5 }
  state S23 { on s1 enter S24
    on s0 enter C8
    on s5 enter S19
    on s6 do { a0 } }
  state S24 { on s3 do { a0, a0 } enter S25
    on s5 if g1 enter S8
    on s1 if g0 do { a0 } enter C0
    on s0 do { a0, a0 } enter C7
    on s2 if g0 enter C4
    on s6 enter C7 }
  state S25 { on s0 enter S26
    on s2 do { a0 } enter S31
    on s5 enter S18
    on s3 if g0 do { a0 } enter S13 }
  state S26 { on s5 enter S27 }
  state S27 { on s2 do { a0 } enter S28
    on s3 enter S1
    on s5 if g0 do { a0 } enter C5 }
  state S28 { on s6 enter S29
    on s1 if g1 do { a0, a0 } enter S19
    on s2 do { a0 } enter C1
    on s4 enter C8
    on s0 if g0 enter C4 }
  state S29 { on s1 do { a0, a0 } enter S30
    on s5 enter S3
    on s0 do { a0, a0 } enter C8
    on s6 enter C2
    on s4 if g0 enter S3
    on s3 if g0 enter C7 }
  state S30 { on s6 enter S31
    on s1 do { a0 }
    on s0 do { a0, a0 } enter S2
    on s4 enter C5
    initial enter Sub30
    state Sub30 }
  state S31 { on s2 enter S32
    on s0 do { a0 }
    initial enter Sub31
    state Sub31 }
  state S32 { on s6 do { a0 } enter C0 }
}
}
