module M {
module N {
dictionary array A2 = [5] M.E1
}
}
module M {
constant c4 = 3
}
module M {
array A5 = [M.c4 * 2] U16
}
module M {
constant Aac7 = M.c4
}
module M {
module N {
enum E8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
}
module K {
array A13 = [1] M.A6
}
module M {
module N {
dictionary enum E15: U8 { K0, K1, K2, K3, K4 }
}
}
type T16 = string
module M {
port P22()
}
port P23(a0: K.S12)
module M {
module N {
port P25(a0: M.N.A2, a1: K.T14)
}
}
interface BBIf27 {
  output port x0o0: [2] M.P22
  output port x0o1: [3] K.P24
  sync input port x0i2: [3] K.P24
  output port x0o3: K.P24
  output port x0o4: [6] P23
  guarded input port x0i5: [2] M.P22
  guarded input port x0i6: [6] K.P24
  guarded input port x0i7: [3] M.N.P25
  output port x0o8: [2] M.P22
  output port x0o9: [3] M.P22
  guarded input port x0i10: M.N.P25
  output port x0o11: M.P22
  output port x0o12: [1] M.P22
  sync input port x0i13: [2] K.P24
  output port x0o14: [3] P23
  sync input port x0i15: [6] M.N.P25
  guarded input port x0i16: [2] M.P22
  output port x0o17: P23
  sync input port x0i18: [3] M.N.P25
  output port x0o19: [3] M.P22
  output port x0o20: [6] M.P22
  output port x0o21: [6] M.N.P25
  output port x0o22: [3] M.N.P25
  guarded input port x0i23: [2] K.P24
  guarded input port x0i24: M.P22
  output port x0o25: K.P24
  guarded input port x0i26: [3] M.P22
  sync input port x0i27: [3] M.N.P25
  output port x0o28: [3] K.P24
  output port x0o29: M.P22
  output port x0o30: M.N.P25
  output port x0o31: M.P22
  sync input port x0i32: [2] P23
  output port x0o33: [2] M.P22
}
module M {
module N {
interface If28 {
  output port x1o0: P23
  output port x1o1: [6] M.P22
  output port x1o2: [6] K.P24
  output port x1o3: [6] K.P24
  output port x1o4: [2] P23
  output port x1o5: [2] P23
  sync input port x1i6: [6] K.P24
  output port x1o7: [1] K.P24
  output port x1o8: [6] P23
  output port x1o9: [6] M.N.P25
  sync input port x1i10: [3] K.P24
  output port x1o11: [2] M.N.P25
  import BBIf27
}
}
}
module M {
instance Aai35: M.C32 base id 0x10000 queue size 10
}
module M {
deployment topology Top37 {
  instance M.Aai35
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { M.Aai35 }
  event connections instance Fx.evLog { M.Aai35 }
  text event connections instance Fx.txtLog
  time connections instance Fx.timeSrc { M.Aai35 }
  command connections instance Fx.cmdDisp
  connections G0 {
    M.Aai35.x1o4[0] -> M.Aai35.pi9
    M.Aai35.x0o4 -> M.Aai35.pi5
    M.Aai35.x0o12 -> M.Aai35.x0i26[0]
    M.Aai35.x0o14 -> M.Aai35.x0i32[0]
    M.Aai35.x0o25 -> M.Aai35.x0i13
    M.Aai35.x1o0[0] -> M.Aai35.x0i32
    M.Aai35.x1o1 -> M.Aai35.x0i26
    M.Aai35.po8[0] -> M.Aai35.x0i13[0]
    M.Aai35.x1o8 -> M.Aai35.pi9[0]
    M.Aai35.x1o2 -> M.Aai35.x3i2
    M.Aai35.po8 -> M.Aai35.pi11[1]
    M.Aai35.x0o28[0] -> M.Aai35.x0i23
    M.Aai35.x0o17[0] -> M.Aai35.x0i32
    M.Aai35.x1o3[0] -> M.Aai35.x1i10[0]
    M.Aai35.x1o3 -> M.Aai35.x1i6[2]
    M.Aai35.po2[0] -> M.Aai35.x0i26
    M.Aai35.x1o3 -> M.Aai35.pi6[0]
    M.Aai35.x1o3 -> M.Aai35.x1i6[2]
    M.Aai35.x1o5[0] -> M.Aai35.pi5[0]
    M.Aai35.x0o19 -> M.Aai35.x0i26[1]
    M.Aai35.x1o11 -> M.Aai35.x0i27
    M.Aai35.x0o0 -> M.Aai35.x0i26[1]
    M.Aai35.x0o0 -> M.Aai35.x4i1
    M.Aai35.x0o31 -> M.Aai35.x0i26[0]
    M.Aai35.x1o5[1] -> M.Aai35.pi5
    M.Aai35.x1o9 -> M.Aai35.x0i18[2]
    M.Aai35.x1o4[1] -> M.Aai35.x0i32[1]
    M.Aai35.x1o3 -> M.Aai35.x0i2[0]
    M.Aai35.x0o19[1] -> M.Aai35.x0i26
    M.Aai35.x0o29 -> M.Aai35.x0i16
    M.Aai35.po0 -> M.Aai35.x0i32[1]
    M.Aai35.x0o19[2] -> M.Aai35.x4i1
    M.Aai35.x0o28[1] -> M.Aai35.pi11[2]
  }
}
}
