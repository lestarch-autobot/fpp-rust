module M {
dictionary type T1 = U16
}
module M {
module N {
state machine SM12 {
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
  choice C0 { if g0 enter S0 else enter S0 }
  state S0 { on s16 enter S1 }
  state S1 { on s19 do { a0 } enter S2
    on s1 enter C0 }
  state S2 { on s27 do { a0 } enter S3
    on s24 enter S1
    on s9 enter S3
    on s31 do { a1 }
    on s16 enter C0 }
  state S3 { on s15 enter S4
    on s20 enter S0
    on s12 do { a2, a1 } enter C0
    on s2 enter S3 }
  state S4 { on s6 enter S5 }
  state S5 { on s0 do { a2 } enter C0
    on s27 enter S1 }
}
}
}
module M {
interface If15 {
  guarded input port x0i0: M.P8
  output port x0o1: [3] M.P8
  output port x0o2: [6] M.P8
  output port x0o3: [3] M.P9
  sync input port x0i4: [3] M.P8
}
}
module M {
instance i26: M.C19 base id 0x50000
}
module M {
module N {
instance i27: M.N.C20 base id 0x60000 queue size 10 stack size 1024 priority 5
}
}
module K {
instance i28: M.C18 base id 0x70000 queue size 10 stack size 1024 priority 5
}
module M {
deployment topology Top37 {
  instance i23
  instance i29
  instance M.N.i22
  instance M.N.i27
  instance K.Aai25
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog { i29, M.N.i27, M.N.i22, K.Aai25, i23 }
  time connections instance Fx.timeSrc
  command connections instance Fx.cmdDisp { i23, M.N.i27, K.Aai25, M.N.i22, i29 }
  param connections instance Fx.prmDb
  connections G0 {
    M.N.i22.po1 -> M.N.i22.pi4
    unmatched i23.po1 -> i23.pi0
  }
}
}
