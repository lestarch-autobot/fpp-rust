module M {
type BBT7 = U32
}
module M {
module N {
struct S9 { f4: K.T2, f1: K.T2, f3: [2] I64, f0: [1] U64, f2: U8 }
}
}
module M {
instance i22: M.N.C20 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module M {
instance i30: M.N.C20 base id 0xA0000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
topology Top38 {
  instance M.i26
  import K.Top35
  instance M.i29
  instance M.i30
  instance i31
  instance i21
  instance M.N.i32
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  text event connections instance Fx.txtLog
  connections G0 {
    M.i30.po2 -> M.i26.pi3
    M.i30.po2[1] -> M.N.i32.pi3
    i21.po0 -> M.i30.pi1
    i31.po0[0] -> M.N.i32.pi1[3]
    M.i30.po0 -> M.i29.pi1
  }
}
}
}
