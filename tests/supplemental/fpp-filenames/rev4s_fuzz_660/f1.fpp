module M {
module N {
dictionary struct S1 { f3: [2] U64, f0: F64, f2: [1] I8, f4: U8, f1: bool }
}
}
module M {
dictionary constant c4 = 8
}
module K {
dictionary struct S5 { f0: [2] U16 }
}
module M {
module N {
struct S7 { f3: [2] T3, f5: U8, f2: U16, f0: string size 17, f4: [1] U8, f1: I8 }
}
}
module M {
type T12 = M.T2
}
module M {
dictionary enum E16 { K0, K1, K2 }
}
module M {
port P25(a0: string size 6, a1: U8)
}
module M {
port P26(ref a0: U64)
}
module M {
module N {
state machine SM28 {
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
  initial enter S0
  choice C0 { if g0 do { a2 } enter C1 else enter C5 }
  choice C1 { if g0 enter C2 else do { a0, a1 } enter S2 }
  choice C2 { if g0 enter C3 else enter C5 }
  choice C3 { if g0 enter C4 else enter C5 }
  choice C4 { if g0 do { a2, a1 } enter C5 else enter S0 }
  choice C5 { if g0 enter S0 else do { a1 } enter S3 }
  state S0 { on s4 enter S1
    on s2 enter S0
    on s1 enter C2
    on s7 if g0 enter C4 }
  state S1 { on s7 enter S2 }
  state S2 { on s8 enter S3
    on s5 if g0 enter S2
    on s4 do { a0 }
    on s2 if g0 enter S1
    initial enter Sub2
    state Sub2 }
  state S3 { on s1 enter S4
    on s8 enter C0
    on s0 enter S1
    on s5 enter C2
    on s7 enter C0
    on s3 if g0 enter S4 }
  state S4 { on s1 do { a1, a1 } enter C0
    on s2 enter C4
    on s6 do { a2 } }
}
}
}
module M {
interface If30 {
  sync input port x1i0: M.P25
  output port x1o1: M.P26
  output port x1o2: [3] M.P25
  output port x1o3: [2] M.P26
  output port x1o4: M.P26
}
}
module M {
interface If33 {
  output port x4o0: [2] M.P25
  output port x4o1: [3] M.P25
  output port x4o2: [3] M.P25
  import M.If29
}
}
module M {
module N {
topology Top37 {
  instance M.i36
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc
  event connections instance Fx.evLog
  text event connections instance Fx.txtLog
  command connections instance Fx.cmdDisp
  telemetry connections instance Fx.tlmDb
  connections G0 {
    M.i36.po5[0] -> M.i36.pi12[1]
    M.i36.po2 -> M.i36.pi0[4]
    M.i36.po2 -> M.i36.pi0
    unmatched M.i36.po13[0] -> M.i36.pi10
    unmatched M.i36.po2[2] -> M.i36.pi0
  }
  connections G1 {
    M.i36.po2 -> M.i36.pi0[3]
    unmatched M.i36.po4[0] -> M.i36.pi12
    unmatched M.i36.po16 -> M.i36.pi10
    M.i36.po13 -> M.i36.pi10[0]
    M.i36.po14 -> M.i36.pi12
    unmatched M.i36.po5 -> M.i36.pi12[0]
  }
  connections G2 {
    unmatched M.i36.po6 -> M.i36.pi10
    M.i36.po5 -> M.i36.pi12
    unmatched M.i36.po4 -> M.i36.pi12[2]
    M.i36.po8[0] -> M.i36.pi11
  }
  connections G3 {
    M.i36.po2 -> M.i36.pi0[1]
    unmatched M.i36.po4[2] -> M.i36.pi11[1]
    unmatched M.i36.po7 -> M.i36.pi11
    M.i36.po7 -> M.i36.x0i0
    unmatched M.i36.po7[2] -> M.i36.pi11
  }
  connections G4 {
    M.i36.po2[5] -> M.i36.pi0
  }
}
}
}
