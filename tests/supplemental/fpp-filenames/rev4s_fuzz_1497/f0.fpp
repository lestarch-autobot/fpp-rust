module K {
dictionary type T2 = bool
}
type T3 = K.T2
module M {
constant c4 = M.E1.K9
}
module M {
dictionary array A5 = [1] F64
}
module M {
port P7(a0: F32, ref a1: M.N.A6, a2: I32)
}
module M {
port P8(a0: K.T2, a1: U64)
}
module M {
state machine SM13 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 enter S0 else enter S3 }
  state S0 { on s0 do { a0 } enter S1 }
  state S1 { on s0 enter S2
    on s3 do { a1 } enter S2
    on s1 enter S3
    on s2 do { a2 }
    on s4 do { a0 } }
  state S2 { on s1 enter S3
    on s2 if g0 enter S1
    on s0 enter S4
    on s3 if g0 enter S0
    initial enter Sub2
    state Sub2 }
  state S3 { on s4 enter S4 }
  state S4 { on s4 enter C0
    on s1 do { a1 }
    on s3 do { a1 } enter S4
    on s2 do { a1 } }
}
}
module M {
interface If15 {
  output port x1o0: M.P8
  output port x1o1: [6] M.P8
  sync input port x1i2: [3] M.P10
  sync input port x1i3: [2] M.P8
  sync input port x1i4: [6] M.P9
}
}
module K {
instance i21: AaC20 base id 0x10000 queue size 10
}
module K {
instance i29: AaC20 base id 0x90000 queue size 10
}
module M {
instance i32: AaC20 base id 0xC0000 queue size 10
}
instance i34: AaC20 base id 0xE0000 queue size 10
instance i35: AaC20 base id 0xF0000 queue size 10
module K {
instance i36: AaC20 base id 0x100000 queue size 10
}
module M {
instance i37: AaC20 base id 0x110000 queue size 10
}
module K {
instance BBi40: AaC20 base id 0x140000 queue size 10
}
module M {
instance i44: AaC20 base id 0x180000 queue size 10
}
module M {
module N {
instance i46: AaC20 base id 0x1A0000 queue size 10
}
}
module M {
module N {
instance i47: AaC20 base id 0x1B0000 queue size 10
}
}
module M {
module N {
instance i51: AaC20 base id 0x1F0000 queue size 10
}
}
module K {
deployment topology BBTop55 {
  instance M.i45
  instance K.i53
  instance M.BBi22
  instance M.i24
  instance K.i54
  instance M.BBi33
  instance i25
  instance M.N.i51
  instance M.i38
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  connections G0 {
    M.N.i51.po29 -> M.i24.pi24
    M.BBi22.po11[0] -> K.i53.pi7
    unmatched M.i38.po25[0] -> K.i54.pi24[0]
    i25.po32 -> M.N.i51.pi8[0]
    K.i54.po32 -> M.BBi22.pi8[0]
    unmatched M.BBi22.po32 -> M.i45.pi8[1]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      K.i53.ch0
      M.i38.ch0
    }
    packet Pk1 group 3 {
      M.BBi22.ch0
      K.i54.ch0
      M.BBi22.ch0
    }
    packet Pk2 group 2 {
      M.BBi33.ch0
    }
    packet Pk3 group 3 {
      M.i45.ch0
    }
    packet Pk4 id 8 group 1 {
      i25.ch0
    }
  } omit {
    M.i24.ch0
    M.N.i51.ch0
  }
}
}
