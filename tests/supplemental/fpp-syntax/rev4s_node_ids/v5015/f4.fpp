module K {
dictionary enum E4: U8 { K0, K1, K2, K3, K4, K5, K6 }
}
module M {
module N {
constant c16 = "x"
}
}
module M {
active component C25 {
  param get port prmGetOut
  product request port productRequestOut
  time get port timeGetOut
  product send port productSendOut
  telemetry port tlmOut
  param set port prmSetOut
  command reg port cmdRegOut
  event port eventOut
  command recv port cmdIn
  sync product recv port productRecvIn
  product get port productGetOut
  text event port textEventOut
  command resp port cmdResponseOut
  telemetry ch4: I32 update on change
  async command NOP
  internal port ip0(a0: U8)
  param prm0: U16 default 1
  telemetry ch7: I16
  sync input port pi4: M.N.P22
  param prm10: I32 default 1
  telemetry ch1: I32 update on change
  product container cont3
  param prm11: U64 default 1
  param prm16: I8 default 1
  output port po0: [3] BBP19
  param prm7: I16 default 1
  param prm8: U32 default 1
  param prm15: U32 default 1
  product container cont5
  param prm1: I16 default 1
  guarded input port pi3: [6] BBP19
  param prm13: I64 default 1
  telemetry ch6: M.E6 update on change
  param prm4: I16 default 1
  param prm3: I32 default 1
  product container cont4
  sync command cmd1(a0: M.N.S9, a1: U32)
  param prm2: U64 default 1
  param prm5: U8 default 1
  param prm14: I16 default 1
  product container cont0
  event ev0(a0: S2) severity activity high format "e {}"
  telemetry ch0: M.T1
  product container cont2
  telemetry ch8: U64 update on change
  telemetry ch3: I32
  async command cmd0()
  param prm12: U16 default 1
  telemetry ch2: U8 update on change
  param prm9: F32 default 1
  param prm6: F64 default 1
  guarded input port pi1: [2] BBP19
  output port po2: BBP19
  product container cont1
  product record rec1: F64
  telemetry ch5: F64
  product record rec0: bool array
}
}
module M {
topology Top32 {
  instance M.N.Aai29
  connections G0 {
    M.N.Aai29.po0 -> M.N.Aai29.pi1[1]
    M.N.Aai29.po0 -> M.N.Aai29.pi3
    M.N.Aai29.po2[0] -> M.N.Aai29.pi1
    M.N.Aai29.po0 -> M.N.Aai29.pi1
  }
  connections G1 {

  }
}
}
module M {
deployment topology Top34 {
  instance i28
  instance M.N.Aai29
  import M.Top32
  instance K.i27
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { M.N.Aai29, K.i27, i28 }
  text event connections instance Fx.txtLog { i28, M.N.Aai29, K.i27 }
  param connections instance Fx.prmDb
  command connections instance Fx.cmdDisp
  time connections instance Fx.timeSrc
  event connections instance Fx.evLog { K.i27, M.N.Aai29, i28 }
  connections G0 {
    i28.po2 -> K.i27.pi1
    i28.po0 -> K.i27.pi3[1]
    M.N.Aai29.po2 -> i28.pi1
    K.i27.po0[0] -> M.N.Aai29.pi3
    K.i27.po0 -> K.i27.pi3
  }
}
}
