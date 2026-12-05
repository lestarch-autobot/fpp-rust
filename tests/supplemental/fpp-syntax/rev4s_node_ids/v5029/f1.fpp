instance i26: M.C21 base id 0x50000 queue size 10
module M {
module N {
port P19(a0: U16, a1: M.N.S12, a2: K.T5)
}
}
module M {
deployment topology Top31 {
  instance M.i25
  instance K.i23
  import M.N.Top30
  instance i26
  instance M.i24
  connections G0 {
    M.i24.x0o18[0] -> K.i23.x0i11
    i26.x0o21[0] -> K.i23.pi5[2]
    M.i25.po10 -> M.i24.x0i19
    i26.x0o21 -> M.i24.x0i2[0]
    K.i23.po10 -> M.i24.pi0[0]
    M.i25.x0o22 -> K.i23.x0i14
  }
  connections G1 {
    i26.x0o16 -> M.i25.pi11
    M.i25.x0o23[0] -> M.i24.pi8
    M.i25.x0o5[0] -> M.i24.pi11[1]
    i26.po7 -> M.i25.pi0
    K.i23.x0o29[0] -> M.i25.x0i31
  }
  connections G2 {
    K.i23.x0o23[0] -> K.i23.x0i2[1]
    i26.x0o21 -> M.i24.x0i30
    K.i23.x0o4[0] -> M.i25.x0i27
  }
  connections G3 {
    M.i24.x0o12[0] -> K.i23.x0i6[0]
    M.i24.x0o1[0] -> i26.pi1
    K.i23.x0o26 -> M.i25.x0i13
    i26.x0o24[0] -> K.i23.pi8
    M.i25.x0o16 -> K.i23.x0i6
    i26.po6 -> K.i23.pi0[1]
    M.i25.x0o5[1] -> M.i24.pi8
  }
  connections G4 {
    M.i24.x0o9 -> M.i24.x0i14[1]
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i22.ch0
      K.i23.ch1
      M.i24.ch4
      K.i23.ch2
    }
    packet Pk1 id 2 group 3 {
      M.i25.ch1
      M.i24.ch5
      i26.ch1
      M.i22.ch3
    }
    packet Pk2 id 4 group 1 {
      M.i24.ch2
      M.i25.ch4
      K.i23.ch4
      M.i22.ch5
    }
    packet Pk3 id 6 group 2 {
      M.i24.ch3
      i26.ch0
      K.i23.ch3
      M.i27.ch5
      i26.ch0
    }
    packet Pk4 group 3 {
      M.i27.ch2
      K.i23.ch5
      i26.ch5
      M.i27.ch4
    }
    packet Pk5 group 1 {
      i26.ch3
      M.i27.ch3
      i26.ch2
    }
  } omit {
    M.i22.ch2
    M.i24.ch1
    M.i24.ch0
    M.i25.ch0
    M.i25.ch5
    M.i27.ch0
    M.i22.ch4
    K.i23.ch0
    M.i27.ch1
    M.i25.ch2
    i26.ch4
    M.i25.ch3
    M.i22.ch1
  }
}
}
dictionary struct S10 { f2: U16, f0: I8, f3: U16, f4: U32, f5: I8, f1: F32 }
module M {
type T15 = K.T5
}
module M {
dictionary struct S18 { f0: I64, f1: U64 }
}
module M {
module N {
topology Top30 {
  instance M.i27
  instance M.i24
  instance i26
  instance M.i25
  instance K.i23
  instance M.i22
  import K.Top29
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  command connections instance Fx.cmdDisp { M.i27, M.i24, K.i23, M.i25, M.i22, i26 }
  telemetry connections instance Fx.tlmDb
  text event connections instance Fx.txtLog
  connections G0 {
    K.i23.x0o1[0] -> M.i25.x0i6[1]
    K.i23.x0o15[0] -> M.i27.x0i13[0]
    M.i25.x0o28[0] -> M.i25.x0i27
    K.i23.x0o4 -> K.i23.pi8[0]
    i26.x0o22 -> i26.pi1[1]
    M.i22.x0o4[0] -> M.i22.x0i31[2]
    M.i27.x0o21 -> K.i23.x0i27
  }
}
}
}
module M {
instance i25: M.C21 base id 0x40000 queue size 10
}
module M {
instance i27: M.C21 base id 0x60000 queue size 10
}
module M {
dictionary constant c14 = 4
}
module M {
instance i24: M.C21 base id 0x30000 queue size 10
}
module M {
array A13 = [2] M.S8
}
module K {
array BBA3 = [6] M.N.S2
}
module K {
topology Top29 {
  instance M.i27
  instance M.i24
  instance M.i22
  instance M.i25
  instance i26
  instance K.i23
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    M.i25.x0o16 -> M.i25.x0i2[0]
    M.i24.x0o18 -> M.i27.x0i14[0]
    M.i24.x0o23 -> i26.x0i8[0]
    i26.x0o15 -> K.i23.x0i11[1]
    K.i23.x0o15[0] -> K.i23.x0i13
    K.i23.x0o5[0] -> M.i22.x0i14[1]
  }
}
}
