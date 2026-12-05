module M {
instance i47: K.C41 base id 0x60000 queue size 10 stack size 1024 priority 5
}
module K {
state machine SM32 {
  action a0
  action a1
  guard g0
  signal s0
  initial do { a0, a0 } enter S0
  state S0 { on s0 do { a0 } enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 do { a1, a1 } enter S3
    initial enter Sub2
    state Sub2 }
  state S3 { on s0 do { a1, a1 } enter S4 }
  state S4 { on s0 enter S5 }
  state S5 { on s0 enter S6
    initial enter Sub5
    state Sub5 }
  state S6 { on s0 enter S7 }
  state S7 { on s0 enter S8 }
  state S8 { on s0 enter S9 }
  state S9 { on s0 do { a0, a1 } enter S10 }
  state S10 { on s0 enter S11 }
  state S11 { initial enter Sub11
    state Sub11 }
}
}
module M {
dictionary array AaA23 = [6] S8
}
module M {
module N {
dictionary constant c14 = 1.5
}
}
module M {
module N {
topology Top55 {
  instance M.N.i43
  instance M.N.i53
  import M.Top54
  instance M.N.i52
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog
  param connections instance Fx.prmDb
  telemetry connections instance Fx.tlmDb { M.N.i53, M.N.i52, M.N.i43 }
  text event connections instance Fx.txtLog
  time connections instance Fx.timeSrc { M.N.i43, M.N.i53, M.N.i52 }
  command connections instance Fx.cmdDisp { M.N.i52, M.N.i53, M.N.i43 }
}
}
}
module M {
dictionary type T24 = string size 13
}
module M {
state machine SM33 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  signal s1
  signal s2
  initial enter C0
  choice C0 { if g0 do { a2, a0 } enter C1 else enter S1 }
  choice C1 { if g0 enter S0 else enter S15 }
  state S0 { on s2 enter S1 }
  state S1 { on s0 do { a0, a1 } enter S2
    initial enter Sub1
    state Sub1 }
  state S2 { on s0 enter S3
    on s2 enter S2 }
  state S3 { on s0 do { a2 } enter S4
    on s2 enter C1 }
  state S4 { on s2 enter S5
    on s0 do { a2 }
    initial enter Sub4
    state Sub4 }
  state S5 { on s2 enter S6 }
  state S6 { on s1 enter S7
    on s0 if g0 do { a1 } enter S12 }
  state S7 { on s0 enter S8
    on s2 enter S13
    on s1 enter S5 }
  state S8 { on s2 enter S9
    on s0 enter S6
    on s1 enter S4 }
  state S9 { on s0 enter S10 }
  state S10 { on s1 enter S11 }
  state S11 { on s2 enter S12 }
  state S12 { on s1 enter S13
    on s2 if g0 enter C0
    on s0 enter C0 }
  state S13 { on s1 do { a2 } enter S14
    on s0 enter S10
    on s2 do { a2 } enter C1 }
  state S14 { on s2 enter S15
    on s0 if g0 enter C0 }
  state S15 { on s2 enter S16 }
  state S16 { on s1 enter C0 }
}
}
module M {
instance i49: M.C40 base id 0x80000
}
interface If34 {
  sync input port x0i0: K.P27
  guarded input port x0i1: [1] M.P28
  output port x0o2: [6] M.P28
  output port x0o3: [3] M.P28
  guarded input port x0i4: K.P25
  output port x0o5: [3] M.N.P26
  guarded input port x0i6: K.P27
  output port x0o7: [1] M.N.P26
  output port x0o8: [6] K.P27
}
module M {
topology Top54 {
  instance M.N.i50
  instance M.i46
  instance M.N.i52
  instance M.i49
  instance M.N.i43
  instance M.N.i48
  instance M.i42
  instance i44
  instance M.i45
  instance M.i47
  instance M.N.i53
  instance M.i51
}
}
module M {
state machine SM30 {
  action a0
  action a1
  action a2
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
  initial do { a1, a0 } enter S0
  choice C0 { if g0 enter C1 else enter C5 }
  choice C1 { if g0 enter C2 else enter C3 }
  choice C2 { if g0 enter C3 else enter C4 }
  choice C3 { if g0 enter C4 else enter S16 }
  choice C4 { if g0 enter C5 else enter S6 }
  choice C5 { if g0 enter S0 else enter S7 }
  state S0 { on s7 do { a1, a2 } enter S1
    on s11 if g0 enter S6
    on s12 do { a1 }
    on s3 do { a1, a2 } enter S0 }
  state S1 { on s11 enter S2
    on s14 if g0 enter S0
    on s12 do { a2, a0 } enter C3
    on s6 enter S6
    on s3 if g0 enter S9 }
  state S2 { on s3 enter S3
    on s6 do { a0 }
    on s2 enter S2
    on s14 do { a1 } }
  state S3 { on s4 enter S4
    on s7 do { a1 } enter S6
    on s5 enter C3 }
  state S4 { on s14 do { a1 } enter S5
    on s5 do { a1 } enter S6 }
  state S5 { on s3 enter S6
    on s6 enter S12 }
  state S6 { on s4 enter S7 }
  state S7 { on s7 enter S8
    on s3 if g0 enter C5
    on s14 do { a0, a2 } enter S10
    on s5 do { a0 } }
  state S8 { on s16 do { a2 } enter S9
    on s13 enter S11
    on s8 enter S14
    on s7 enter S14
    on s12 do { a1 } }
  state S9 { on s13 enter S10 }
  state S10 { on s6 do { a2 } enter S11
    on s2 if g0 enter C1
    on s10 enter C0
    on s11 enter S12
    initial enter Sub10
    state Sub10 }
  state S11 { on s9 do { a1 } enter S12
    on s3 enter S4
    on s6 do { a2 }
    on s13 do { a1, a1 } enter S11
    on s12 do { a2 }
    on s7 do { a1 } enter S13 }
  state S12 { on s2 enter S13
    on s11 enter C3
    on s12 do { a2 }
    on s5 enter S15
    on s7 enter S16 }
  state S13 { on s2 do { a2, a1 } enter S14
    on s5 do { a2 }
    on s15 do { a1 }
    on s14 if g0 enter S15
    on s7 enter C2 }
  state S14 { on s1 enter S15
    on s6 if g0 enter S10
    on s2 enter S11 }
  state S15 { on s3 enter S16
    on s10 do { a2, a2 } enter C5
    on s0 if g0 enter S11 }
  state S16 { on s1 enter C0
    initial enter Sub16
    state Sub16 }
}
}
module M {
module N {
constant BBc20 = [0]
}
}
interface If37 {
  output port x3o0: [2] M.P28
  sync input port x3i1: K.P25
  import M.If36
}
module K {
port P27(a0: M.N.AaS17, ref a1: I8, ref a2: AaE6)
}
