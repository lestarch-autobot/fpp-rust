module M {
array A16 = [8] I16
}
module M {
struct S19 { f0: M.T15 }
}
enum BBE20 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
module M {
state machine SM27 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  initial enter S0
  state S0 { on s2 do { a0, a0 } enter S1
    on s0 do { a1, a1 } enter S1
    on s1 do { a1, a0 } enter S2 }
  state S1 { on s5 do { a1 } enter S2
    on s0 enter S2
    on s6 do { a0, a0 } enter S1
    on s2 do { a0 }
    on s1 if g1 enter S0 }
  state S2 { on s6 if g1 enter S1 }
}
}
module M {
interface If30 {
  sync input port x1i0: [1] M.N.P25
  output port x1o1: M.P22
  output port x1o2: [1] M.N.P25
  output port x1o3: M.P23
  output port x1o4: [2] M.P26
  import M.If29
}
}
module M {
module N {
interface If31 {
  sync input port x2i0: [3] M.P26
  guarded input port x2i1: M.P26
  sync input port x2i2: M.P23
  output port x2o3: [1] M.N.P24
  output port x2o4: [2] M.N.P24
  sync input port x2i5: M.P22
  sync input port x2i6: [1] M.N.P24
}
}
}
interface If32 {
  output port x3o0: M.N.P24
  guarded input port x3i1: M.N.P25
}
module M {
passive component C35 {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  text event port textEventOut
  product send port productSendOut
  param get port prmGetOut
  event port eventOut
  time get port timeGetOut
  product get port productGetOut
  product request port productRequestOut
  param set port prmSetOut
  event ev4(a0: U16, a1: M.S19) severity diagnostic format "e {} {}"
  sync input port pi1: M.N.P25
  product record rec4: I8
  event ev6() severity diagnostic format "e"
  event ev5(a0: M.S4) severity diagnostic format "e {}"
  guarded command cmd0()
  telemetry ch1: F32 update on change
  product container cont3
  guarded command cmd4(a0: M.S19, a1: M.A5)
  guarded command cmd6(a0: M.A5, a1: I8)
  sync input port pi5: [2] M.P23
  product container cont0
  output port po8: [2] M.N.P24
  output port po3: [2] M.N.P25
  sync input port pi13: [3] M.N.P25
  output port po2: [3] M.P22
  product record rec7: K.BBS11
  product container cont4
  product record rec0: M.A6
  product container cont2
  output port po9: M.N.P25
  output port po6: M.P26
  product record rec2: M.N.T10
  telemetry ch2: M.N.A13 update on change
  event ev2(a0: I64, a1: K.BBS11) severity activity high format "e {} {}"
  product record rec1: string size 29
  telemetry ch0: M.T2 update on change
  guarded command cmd5(a0: I64, a1: M.A6)
  output port po0: [2] M.P22
  sync input port pi7: M.P23
  product container cont5
  param prm2: F32 default 1
  output port po11: [6] M.P26
  sync input port pi12: [2] M.N.P25
  event ev3(a0: I16) severity diagnostic format "e {}"
  product record rec8: M.S4 array
  product container cont1
  guarded command cmd2()
  event ev0(a0: M.N.A17) severity diagnostic format "e {}"
  sync input port pi10: [6] M.P22
  sync input port pi4: [1] M.P23
  guarded input port pi15: M.N.P24
  product record rec5: M.A16
  product container cont6
  product record rec3: S7
  event ev7(a0: F64) severity warning low format "e {}"
  product record rec6: M.S19
  output port po16: [2] M.P22
  event ev8() severity diagnostic format "e"
  event ev1() severity warning low format "e"
  import M.N.If31
  output port po14: [3] M.P26
  param prm1: I16 default 1
  param prm0: F32 default 1
  guarded command cmd3()
  guarded command cmd1(a0: F32, a1: M.A5)
}
}
module M {
instance BBi38: M.N.C36 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i41: M.BBC34 base id 0x50000 queue size 10
}
}
module M {
deployment topology Top49 {
  instance M.N.i41
  instance M.N.Aai45
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { M.N.Aai45, M.N.i41 }
  connections G0 {
    M.N.Aai45.po1 -> M.N.i41.x1i0
    M.N.Aai45.po3 -> M.N.i41.x0i2[0]
    M.N.Aai45.po4[0] -> M.N.i41.x0i2[0]
    M.N.i41.x0o0 -> M.N.i41.pi2
    M.N.Aai45.po4 -> M.N.i41.x0i2
    M.N.i41.x0o0[1] -> M.N.Aai45.pi2[1]
    M.N.Aai45.po5[0] -> M.N.i41.x0i2[0]
  }
  connections G1 {
    M.N.i41.po11[0] -> M.N.i41.pi9[0]
    M.N.Aai45.po3 -> M.N.i41.x0i2
    M.N.i41.po6 -> M.N.Aai45.pi0
    M.N.Aai45.po3 -> M.N.i41.x0i2[0]
  }
}
}
