module M {
constant BBc4 = [0]
}
module M {
dictionary constant c11 = 4
}
module M {
constant c12 = [0, 1, 2, 3]
}
instance i24: M.N.C20 base id 0x40000 queue size 10 stack size 1024 priority 5
module K {
topology Top35 {
  instance M.i30
  instance M.i22
  instance M.i26
  instance i31
  instance M.N.i32
  instance M.i28
  instance K.i23
  instance M.N.BBi27
  instance M.i29
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  param connections instance Fx.prmDb { M.i26, M.i28, K.i23, M.i30, M.N.BBi27, i31, M.i22, M.N.i32, M.i29 }
  text event connections instance Fx.txtLog
  event connections instance Fx.evLog
  telemetry connections instance Fx.tlmDb
}
}
