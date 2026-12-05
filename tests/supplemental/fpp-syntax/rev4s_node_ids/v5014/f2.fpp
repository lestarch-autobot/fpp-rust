module M {
dictionary constant c3 = 3
}
module K {
dictionary enum BBE4: I32 { K0, K1, K2, K3, K4, K5 }
}
module M {
topology Top33 {
  instance i29
  instance M.N.i31
  import K.Top32
  instance K.i30
  instance i28
  instance M.N.i27
  connections G0 {
    K.i30.po3[0] -> i29.x5i0[0]
    K.i30.po3 -> K.i30.pi6
    M.N.i31.x0o2 -> M.N.i31.pi1[0]
    M.N.i27.x0o2[0] -> K.i30.pi5
  }
}
}
instance i29: M.N.C24 base id 0x30000 queue size 10 stack size 1024 priority 5
module M {
queued component C26 {
  param get port prmGetOut
  event port eventOut
  command resp port cmdResponseOut
  product send port productSendOut
  command reg port cmdRegOut
  product get port productGetOut
  text event port textEventOut
  command recv port cmdIn
  time get port timeGetOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  param set port prmSetOut
  product request port productRequestOut
  output port po0: [2] M.P12
  output port po1: M.P13
  async input port pi2: [2] M.N.P14
  output port po3: [6] M.N.P14
  output port po4: [1] M.P12
  import M.If19
  telemetry ch0: I64
  telemetry ch1: M.T7 id 0x3 update on change
  telemetry ch2: I8
  telemetry ch3: M.T7 update on change
  event ev0(a0: M.N.AaE6, a1: K.BBE4) severity diagnostic format "e {} {}"
  event ev1(a0: M.BBS2) severity warning low format "e {}"
  event ev2() severity warning low id 0x6 format "e"
  event ev3() severity warning low format "e"
  event ev4(a0: I32) severity activity high id 0xC format "e {}"
  guarded command cmd0(a0: I32)
  sync command cmd1(a0: M.N.AaE6)
  sync command cmd2(a0: A1)
  async command cmd3(a0: K.BBE4, a1: string)
  sync command cmd4(a0: I16, a1: K.BBE4)
  guarded command cmd5()
  param prm0: I8 default 1 id 0x0
  param prm1: I32 default 1
  param prm2: U64 default 1
  param prm3: I32 default 1 id 0x9
  param prm4: I16 default 1 id 0xC
  param prm5: I8 default 1 id 0xF
  product record rec0: A1 id 0x0
  product record rec1: M.BBS2
  product record rec2: K.BBS9 id 0x6
  product record rec3: I16
  product record rec4: M.T7
  product record rec5: K.BBE4 array id 0xF
  product record rec6: U64
  product record rec7: I16 id 0x15
  product record rec8: string size 19 id 0x18
  product record rec9: K.BBS9 array
  product record rec10: I8
  product record rec11: K.BBE4
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  internal port ip0(a0: K.BBE4, a1: I8)
}
}
module M {
queued component C23 {
  command resp port cmdResponseOut
  product send port productSendOut
  command reg port cmdRegOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  event port eventOut
  param set port prmSetOut
  product get port productGetOut
  param get port prmGetOut
  text event port textEventOut
  product request port productRequestOut
  command recv port cmdIn
  time get port timeGetOut
  product record rec1: string size 33
  telemetry ch1: U8 update on change
  param prm1: U16 default 1
  guarded input port pi0: M.N.P11
  output port po2: [3] M.P12
  event ev0() severity warning low format "e"
  param prm5: F64 default 1
  event ev1(a0: M.T7, a1: string size 27) severity diagnostic format "e {} {}"
  event ev3(a0: K.BBE4) severity warning low format "e {}"
  product container cont2
  param prm0: U16 default 1
  event ev2(a0: M.BBS2) severity activity high format "e {}"
  output port po5: [3] M.N.P11
  param prm4: I8 default 1
  telemetry ch2: K.BBS9
  match po3 with pi1
  internal port ip3(a0: K.BBE4, a1: I8)
  product record rec5: I8
  event ev4(a0: I64) severity diagnostic format "e {}"
  internal port ip2(a0: I64, a1: M.N.AaE6)
  product record rec0: I8
  product container cont0
  internal port ip4()
  telemetry ch0: I8
  sync command cmd4(a0: I8, a1: I32)
  internal port ip0(a0: K.BBE4, a1: M.BBS2)
  sync command cmd3(a0: F64)
  product container cont1
  param prm7: F32 default 1
  sync command cmd5()
  param prm8: I16 default 1
  event ev5(a0: I8, a1: K.BBE4) severity warning low format "e {} {}"
  product record rec2: U16
  async command cmd1(a0: K.BBS9)
  telemetry ch4: I16
  param prm2: I64 default 1
  output port po3: [2] M.N.P11
  telemetry ch5: I32 update on change
  internal port ip1()
  telemetry ch3: U64 update on change
  async command cmd2()
  product record rec3: U16 array
  param prm6: U8 default 1
  sync command cmd0()
  async input port pi4: [2] M.P13
  guarded input port pi1: [2] M.N.P11
  param prm3: U16 default 1
  product record rec4: U8
}
}
module M {
module N {
port P11()
}
}
instance i28: M.C25 base id 0x20000 queue size 10 stack size 1024 priority 5
module M {
interface If16 {
  output port x1o0: M.N.P14
}
}
module M {
topology Top34 {
  instance K.i30
  import M.Top33
  instance i28
  instance M.N.i27
  import K.Top32
  instance i29
  instance M.N.i31
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
}
}
