module M {
module N {
port P14(a0: M.T7, a1: I8)
}
}
module M {
interface If17 {
  sync input port x2i0: [3] M.N.P11
  output port x2o1: [3] M.P12
  guarded input port x2i2: [2] M.P12
  sync input port x2i3: [1] M.P13
  guarded input port x2i4: [6] M.N.P14
  output port x2o5: [1] M.P12
  import M.If15
}
}
module M {
active component C25 {
  event port eventOut
  sync product recv port productRecvIn
  product get port productGetOut
  command reg port cmdRegOut
  param set port prmSetOut
  command recv port cmdIn
  telemetry port tlmOut
  product send port productSendOut
  text event port textEventOut
  product request port productRequestOut
  time get port timeGetOut
  command resp port cmdResponseOut
  param get port prmGetOut
  event ev1(a0: M.BBS2) severity activity high format "e {}"
  event ev2(a0: M.BBS2, a1: bool) severity warning low format "e {} {}"
  product record rec4: F32
  output port po4: [2] M.P12
  guarded input port pi3: [1] M.P12
  product record rec2: I8
  product container cont0
  product record rec3: M.N.AaE6
  event ev4() severity activity high format "e"
  product record rec5: M.N.AaE6
  product container cont3
  sync input port pi5: [1] M.P13
  product container cont4
  product container cont2
  param prm5: U32 default 1
  event ev6(a0: A1, a1: bool) severity warning low format "e {} {}"
  param prm2: F64 default 1
  param prm1: U32 default 1
  import M.If15
  param prm0: U16 default 1
  async input port pi1: M.P12
  event ev5(a0: M.T7, a1: string) severity warning low format "e {} {}"
  event ev3(a0: U8) severity diagnostic format "e {}"
  param prm3: I64 default 1
  event ev0() severity warning low format "e"
  product record rec1: A1 array
  guarded input port pi0: [3] M.P12
  product container cont5
  guarded input port pi2: M.N.P14
  product container cont1
  product record rec0: U8
  param prm4: I32 default 1
}
}
module M {
interface If15 {
  output port x0o0: [6] M.P12
  sync input port x0i1: [6] M.N.P11
  output port x0o2: [3] M.P12
  output port x0o3: [1] M.P13
  output port x0o4: [1] M.P12
  output port x0o5: M.P12
}
}
deployment topology Top36 {
  instance K.i30
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  event connections instance Fx.evLog { K.i30 }
  text event connections instance Fx.txtLog
  time connections instance Fx.timeSrc
}
module K {
instance i30: M.C22 base id 0x40000 queue size 10 stack size 1024 priority 5
}
