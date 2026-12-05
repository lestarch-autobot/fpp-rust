module K {
enum AaE2: I32 { K0, K1, K2, K3 }
}
dictionary type BBT4 = F64
module M {
dictionary array A5 = [3] M.A3
}
module M {
module N {
struct S7 { f3: BBT4, f2: M.A3, f1: F64, f0: F64, f4: M.A3 }
}
}
module M {
module N {
dictionary array A8 = [2] M.A5
}
}
module M {
dictionary type T9 = M.A5
}
module M {
array A11 = [4] M.A5
}
module M {
constant c12 = 7
}
module M {
port P19(a0: BBT4, a1: I64, a2: M.BBA16)
}
module M {
module N {
port P21(a0: I8, ref a1: K.E1, a2: M.N.A8)
}
}
interface BBIf23 {
  output port x0o0: [2] M.N.P21
  output port x0o1: M.N.P18
  output port x0o2: [3] M.P20
  sync input port x0i3: [3] M.P19
  sync input port x0i4: [6] K.P22
  sync input port x0i5: [2] K.P22
  sync input port x0i6: M.P17
}
module K {
interface If24 {
  sync input port x1i0: M.P20
  output port x1o1: [3] M.N.P18
  guarded input port x1i2: [6] M.N.P18
  output port x1o3: [6] M.N.P18
  sync input port x1i4: M.P19
  output port x1o5: M.N.P21
  sync input port x1i6: M.P20
}
}
module K {
interface If25 {
  guarded input port x2i0: [2] M.P20
  sync input port x2i1: M.P17
  output port x2o2: [3] M.P17
  guarded input port x2i3: [3] M.N.P21
  output port x2o4: [1] M.P20
  output port x2o5: [6] K.P22
  guarded input port x2i6: M.N.P18
  output port x2o7: M.P20
  output port x2o8: [6] M.P19
}
}
module M {
interface If28 {
  sync input port x5i0: K.P22
  output port x5o1: M.N.P21
  guarded input port x5i2: M.N.P21
  sync input port x5i3: [6] M.P20
  guarded input port x5i4: [2] M.P17
  sync input port x5i5: [3] M.P20
  output port x5o6: [3] K.P22
}
}
instance i38: M.C31 base id 0x40000
module M {
instance i41: K.C30 base id 0x70000 queue size 10 stack size 1024 priority 5
}
module K {
instance i42: M.C31 base id 0x80000
}
instance i44: M.N.C29 base id 0xA0000
module K {
instance i46: M.C31 base id 0xC0000
}
module M {
topology Top47 {
  instance M.i40
  instance M.i41
  instance M.N.i43
  instance M.i36
  instance K.i42
  instance K.i46
  instance i38
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  event connections instance Fx.evLog { M.N.i43 }
  param connections instance Fx.prmDb
  text event connections instance Fx.txtLog
  telemetry connections instance Fx.tlmDb
  time connections instance Fx.timeSrc
  connections G0 {
    M.i40.x5o6[0] -> M.i41.x0i4[2]
    M.N.i43.po6 -> K.i46.pi5[0]
    unmatched M.N.i43.po1[0] -> M.i41.pi2[1]
    unmatched K.i46.po0 -> i38.x3i0
    unmatched M.i36.x0o0 -> K.i46.pi6[1]
  }
  connections G1 {
    unmatched i38.x3o2[0] -> M.i41.pi1
    M.i40.x5o1 -> K.i42.pi6[1]
  }
  connections G2 {
    M.i36.po3[0] -> K.i42.x3i3
    unmatched i38.x3o1 -> K.i46.pi6
    unmatched K.i46.po0 -> K.i46.x3i0[0]
    unmatched M.N.i43.po6 -> M.i40.x5i3[4]
    unmatched K.i46.x3o1 -> K.i46.pi6[1]
    unmatched K.i42.x3o2 -> K.i46.pi3[0]
    K.i42.x3o1 -> M.N.i43.pi5
    M.i40.x5o6[1] -> M.i41.pi2
    K.i42.po0 -> M.i40.x5i4
    M.N.i43.po1[1] -> M.i36.pi2[1]
    M.N.i43.po2 -> M.i41.x0i5
    M.i40.x5o6 -> M.i41.x0i5
    K.i46.po0 -> K.i46.pi4
    unmatched M.i41.po3 -> K.i46.pi5
    M.i41.x0o0[0] -> K.i46.pi6[1]
    K.i46.po1[0] -> M.N.i43.pi4
    M.i41.x0o2 -> K.i42.pi5
  }
  connections G3 {
    unmatched K.i42.po0 -> i38.x3i0
  }
  connections G4 {
    unmatched i38.x3o1[1] -> K.i46.pi6
    i38.po1 -> K.i46.x3i3
  }
}
}
