module M {
module N {
array A6 = [5] T3
}
}
module M {
state machine SM12 {
  guard g0
  signal s0
  initial enter C0
  choice C0 { if g0 enter C1 else enter S0 }
  choice C1 { if g0 enter C2 else enter C5 }
  choice C2 { if g0 enter C3 else enter C8 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 enter C5 else enter C7 }
  choice C5 { if g0 enter C6 else enter C7 }
  choice C6 { if g0 enter C7 else enter C7 }
  choice C7 { if g0 enter C8 else enter S0 }
  choice C8 { if g0 enter S0 else enter S0 }
  state S0 { on s0 enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter C0 }
}
}
module M {
interface AaIf14 {
  output port x0o0: M.P11
  output port x0o1: [3] M.P11
  guarded input port x0i2: [6] M.P11
  output port x0o3: M.P8
}
}
instance i23: AaC20 base id 0x30000 queue size 10
instance i25: AaC20 base id 0x50000 queue size 10
module M {
instance i27: AaC20 base id 0x70000 queue size 10
}
module M {
module N {
instance i30: AaC20 base id 0xA0000 queue size 10
}
}
instance i31: AaC20 base id 0xB0000 queue size 10
module M {
instance i38: AaC20 base id 0x120000 queue size 10
}
module K {
instance i39: AaC20 base id 0x130000 queue size 10
}
module M {
instance i45: AaC20 base id 0x190000 queue size 10
}
module K {
instance i48: AaC20 base id 0x1C0000 queue size 10
}
module K {
instance i54: AaC20 base id 0x220000 queue size 10
}
module M {
topology Top56 {
  instance K.i36
  instance K.i50
  instance i34
  instance K.i54
  instance K.i29
  instance K.i52
  instance K.i48
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  text event connections instance Fx.txtLog
  telemetry connections instance Fx.tlmDb { K.i52, K.i29, K.i48, K.i54, K.i36 }
  connections G0 {

  }
  connections G1 {
    K.i29.po29[0] -> K.i52.pi24
    unmatched K.i52.po25 -> K.i50.pi20[1]
    unmatched K.i54.po29 -> K.i52.pi24
    K.i29.po0 -> i34.pi13
    unmatched K.i54.po25[0] -> K.i36.pi24[0]
    i34.po30[0] -> K.i52.pi13
  }
  connections G2 {
    i34.po19 -> K.i29.pi8[0]
    unmatched K.i50.po32[0] -> i34.pi27[0]
    K.i52.po29[0] -> K.i54.pi20[0]
    unmatched K.i50.po0 -> K.i36.pi13[0]
    K.i54.po15 -> K.i48.pi8
    unmatched K.i54.po0[0] -> K.i36.pi18
    i34.po28 -> K.i29.pi8[0]
  }
  connections G3 {
    K.i29.po6 -> K.i29.pi20[0]
    unmatched K.i48.po32 -> K.i50.pi8[1]
    K.i50.po17 -> i34.pi22[0]
    unmatched K.i36.po3 -> K.i48.pi16
    unmatched K.i52.po11 -> K.i54.pi9
  }
  connections G4 {
    i34.po3[0] -> K.i52.pi16
    K.i50.po0 -> i34.pi4[0]
    unmatched K.i52.po3[0] -> K.i36.pi16
    unmatched K.i50.po29 -> K.i29.pi24
    K.i29.po17[0] -> K.i54.pi31[1]
    unmatched K.i54.po5[0] -> i34.pi10[0]
    K.i52.po0[0] -> K.i48.pi18
    K.i36.po11[0] -> K.i29.pi16
    K.i52.po15 -> K.i50.pi27[1]
  }
}
}
