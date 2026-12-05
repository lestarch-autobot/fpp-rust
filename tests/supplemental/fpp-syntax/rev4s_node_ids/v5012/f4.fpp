module M {
module N {
array A20 = [7] I16
}
}
module K {
instance i39: K.C35 base id 0x10000 queue size 10
}
module M {
module N {
topology Top51 {
  instance M.N.i49
  instance M.N.i44
  instance M.i46
  instance M.i47
  instance M.i42
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog { M.i46, M.i47, M.N.i44, M.i42, M.N.i49 }
  command connections instance Fx.cmdDisp
  telemetry connections instance Fx.tlmDb
  param connections instance Fx.prmDb { M.i47, M.i42, M.i46, M.N.i44, M.N.i49 }
  time connections instance Fx.timeSrc { M.i42, M.N.i49 }
  connections G0 {
    M.N.i44.x0o4 -> M.i42.x0i5[2]
    M.i47.po2[0] -> M.N.i44.x0i1
  }
  connections G1 {
    M.i42.po0 -> M.N.i44.x0i5
    M.N.i44.x0o10[0] -> M.N.i44.x0i3[0]
    M.N.i44.x0o10 -> M.N.i44.x0i3
    M.N.i44.x0o6[0] -> M.N.i44.x0i3
    M.N.i49.po0 -> M.i42.pi3
    M.i42.x0o10[0] -> M.i42.x0i3
    M.N.i49.po2 -> M.i42.x0i1
    M.i46.po1 -> M.N.i44.pi0
    M.N.i44.po1 -> M.i42.x0i9
    M.i42.x0o6 -> M.i42.x0i3
    M.i46.po4[0] -> M.N.i44.x0i3[0]
    M.N.i49.po4 -> M.N.i44.x0i3[0]
    M.N.i49.po0 -> M.N.i44.x0i0
    M.i47.po4 -> M.i42.x0i3[0]
    M.N.i49.po3[0] -> M.i42.x0i3
    M.N.i44.x0o6 -> M.N.i44.x0i3
    M.N.i49.po0[2] -> M.N.i44.x0i0[0]
    M.N.i44.po1 -> M.N.i44.x0i8[1]
    M.N.i44.x0o10[2] -> M.N.i44.x0i3
    M.i46.po2 -> M.N.i44.pi0
    M.N.i44.x0o7 -> M.i46.pi3
    M.i42.po1 -> M.i42.x0i2
    M.N.i44.x0o7 -> M.i46.pi3
    M.i47.po1[0] -> M.i42.pi2
    M.i46.po1 -> M.N.i44.x0i1
    M.i46.po1 -> M.i42.pi2
    M.i47.po1 -> M.i42.x0i2[1]
  }
  connections G2 {
    M.i47.po1 -> M.N.i44.x0i2
    M.N.i44.x0o4 -> M.i42.x0i5
    M.i42.x0o6[1] -> M.i42.x0i3
    M.N.i44.po3 -> M.N.i44.x0i0[0]
    M.N.i44.x0o4 -> M.N.i44.x0i5[2]
    M.i42.x0o10 -> M.i42.x0i3
  }
  connections G3 {
    M.N.i44.x0o6[2] -> M.i42.x0i3[0]
    M.i42.x0o10 -> M.i42.x0i3
    M.i42.x0o4 -> M.N.i44.x0i5
  }
  connections G4 {

  }
  connections G5 {

  }
}
}
}
module M {
module N {
struct S23 { f6: S12, f11: U16, f1: bool, f16: F32, f8: F64, f12: F64, f7: I64, f13: I64, f15: U8, f3: T5, f9: I16, f10: I32, f4: M.T17, f2: U8, f5: [3] F64, f0: U8, f14: U16 }
}
}
module M {
module N {
instance i44: M.N.C33 base id 0x60000 queue size 10 stack size 1024 priority 5
}
}
port P25(a0: M.A9)
module K {
queued component C35 {
  product get port productGetOut
  event port eventOut
  param set port prmSetOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  product request port productRequestOut
  command resp port cmdResponseOut
  text event port textEventOut
  product send port productSendOut
  command recv port cmdIn
  command reg port cmdRegOut
  time get port timeGetOut
  param get port prmGetOut
  output port po0: [3] P27
  sync input port pi1: P25
  output port po2: [2] M.P26
  output port po3: P24
  output port po4: P24
  async command NOP
  telemetry ch0: F32 update on change
  telemetry ch1: F32 id 0x3
  telemetry ch2: U16 update on change
  telemetry ch3: I32 id 0x9
  event ev0(a0: F64) severity diagnostic format "e {}"
  event ev1(a0: I64) severity diagnostic id 0x3 format "e {}"
  event ev2(a0: bool) severity activity high id 0x6 format "e {}"
  event ev3() severity activity high format "e"
  event ev4(a0: string) severity activity high id 0xC format "e {}"
  async command cmd0(a0: U64)
  sync command cmd1(a0: M.N.T4, a1: I64)
  guarded command cmd2(a0: T5)
  param prm0: I16 default 1 id 0x0
  param prm1: U64 default 1 id 0x3
  param prm2: I8 default 1 id 0x6
  param prm3: U16 default 1 id 0x9
  param prm4: U16 default 1 id 0xC
  product record rec0: M.S22
  product record rec1: S12
  product record rec2: M.A8 id 0x6
  product record rec3: I16 id 0x9
  product record rec4: F32
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  state machine instance smi0: M.SM29
}
}
module K {
active component C34 {
  telemetry port tlmOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  param set port prmSetOut
  product request port productRequestOut
  param get port prmGetOut
  time get port timeGetOut
  text event port textEventOut
  product get port productGetOut
  product send port productSendOut
  command reg port cmdRegOut
  event port eventOut
  command recv port cmdIn
  product container cont2
  product record rec2: M.N.T13
  product container cont0
  param prm9: I64 default 1
  product record rec5: M.N.E15 array
  param prm11: U64 default 1
  event ev1() severity diagnostic format "e"
  state machine instance smi2: M.SM29
  state machine instance smi5: M.SM29
  param prm0: U64 default 1
  product record rec1: bool
  output port po0: [1] P25
  product record rec0: M.N.T13
  param prm2: I8 default 1
  event ev0() severity warning low format "e"
  product container cont3
  product container cont1
  param prm7: F64 default 1
  product container cont4
  output port po1: M.P26
  async input port pi2: M.P26
  state machine instance smi0: M.N.SM30
  sync command cmd0(a0: M.N.E15, a1: U64)
  import M.If31
  param prm10: I32 default 1
  product record rec4: U16 array
  state machine instance smi1: M.SM29
  param prm1: I16 default 1
  state machine instance smi3: M.SM29
  param prm6: I16 default 1
  state machine instance smi4: M.N.SM30
  param prm5: I8 default 1
  sync input port pi3: P27
  param prm4: I64 default 1
  param prm3: U8 default 1
  product record rec3: string size 8
  param prm8: I16 default 1
}
}
instance i43: M.N.C37 base id 0x50000
module M {
interface If32 {
  output port x1o0: [3] P25
  import M.If31
}
}
module M {
dictionary type T17 = T5
}
