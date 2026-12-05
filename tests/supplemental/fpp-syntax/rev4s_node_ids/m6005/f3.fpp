array A1 = [7] I16
module M {
struct S6 { f0: I32 }
}
module M {
module N {
topology Top41 {
  instance i31
  instance M.i22
  instance M.N.i32
  instance i21
  instance i24
  instance M.i30
  import M.N.Top38
  instance K.i23
  instance M.i28
  instance M.i29
  instance M.N.BBi27
  instance K.i25
  import K.Top35
  import M.Top39
  instance M.i26
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  param connections instance Fx.prmDb { M.N.BBi27, M.i28, i21, M.N.i32, K.i23 }
  connections G0 {
    i21.po0 -> M.i30.pi1
    i24.po2[0] -> M.i22.pi3
    M.N.BBi27.po2[0] -> M.N.BBi27.pi3
    i21.po0[1] -> M.i30.pi1
  }
}
}
}
module M {
state machine AaSM18 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  initial enter S0
  state S0 { on s0 do { a0 } }
}
}
module K {
instance i25: M.N.C20 base id 0x50000 queue size 10 stack size 1024 priority 5
}
module M {
instance i28: M.N.C20 base id 0x80000 queue size 10 stack size 1024 priority 5
}
instance i31: M.N.C20 base id 0xB0000 queue size 10 stack size 1024 priority 5
module M {
topology Top39 {
  instance i31
  instance i24
  instance M.i30
  instance M.i22
}
}
