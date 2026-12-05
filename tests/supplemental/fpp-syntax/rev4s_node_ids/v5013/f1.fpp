module M {
module N {
dictionary type T1 = F32
}
}
dictionary struct S3 { f3: M.N.T1, f8: I8, f4: bool, f5: [3] U16, f7: U32, f0: M.N.E2, f6: M.N.T1, f2: M.N.E2, f1: I16 }
module M {
dictionary array A4 = [3] I16
}
module M {
dictionary enum E5: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
dictionary constant c7 = 93
module M {
module N {
dictionary type T9 = M.A4
}
}
module M {
dictionary struct S13 { f6: [2] I32, f7: [2] F32, f4: U64, f3: F64, f2: U8, f8: [1] U8, f0: U64, f1: M.N.E2, f5: I64 }
}
module M {
constant c14 = 7
}
dictionary enum E16 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
active component C28 {
  product get port productGetOut
  command reg port cmdRegOut
  product request port productRequestOut
  param set port prmSetOut
  event port eventOut
  telemetry port tlmOut
  text event port textEventOut
  command recv port cmdIn
  sync product recv port productRecvIn
  param get port prmGetOut
  command resp port cmdResponseOut
  time get port timeGetOut
  product send port productSendOut
  sync input port pi0: [2] M.P21
  import M.If26
  async command NOP
  telemetry ch0: M.N.E2 id 0x0
  telemetry ch1: F64 id 0x3 update on change
  telemetry ch2: U8 update on change
  telemetry ch3: I64 id 0x9
  telemetry ch4: I64 update on change
  telemetry ch5: F32 update on change
  telemetry ch6: I64 id 0x12 update on change
  async command cmd0()
  sync command cmd1(a0: F32, a1: S3)
  param prm0: U32 default 1
  param prm1: I8 default 1
  param prm2: U32 default 1 id 0x6
  param prm3: U8 default 1
  param prm4: U64 default 1 id 0xC
  param prm5: I16 default 1
  param prm6: I16 default 1 id 0x12
  param prm7: I32 default 1 id 0x15
  param prm8: U32 default 1
  product record rec0: M.S6
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
  internal port ip0(a0: I32)
  internal port ip1(a0: M.N.T8, a1: bool)
  internal port ip2()
  internal port ip3(a0: U16, a1: M.E5)
  internal port ip4(a0: M.A4)
  state machine instance smi0: M.SM22
  state machine instance smi1: M.SM22
  state machine instance smi2: M.SM22
  state machine instance smi3: M.SM22
  state machine instance smi4: M.SM22
  state machine instance smi5: M.SM22
}
active component C29 {
  text event port textEventOut
  command recv port cmdIn
  event port eventOut
  param set port prmSetOut
  param get port prmGetOut
  command reg port cmdRegOut
  product request port productRequestOut
  product get port productGetOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  time get port timeGetOut
  product send port productSendOut
  sync input port pi0: M.P20
  output port po1: [2] M.P20
  output port po2: [6] M.P20
  sync input port pi3: [6] M.P20
  guarded input port pi4: [6] M.P20
  output port po5: M.P21
  guarded input port pi6: M.P21
  async input port pi7: [6] M.P20
  guarded input port pi8: M.P21
  import M.If26
  telemetry ch0: F64 id 0x0
  telemetry ch1: F32 id 0x3 update on change
  telemetry ch2: bool update on change
  telemetry ch3: U8
  event ev0(a0: M.E5) severity activity high format "e {}"
  event ev1() severity diagnostic id 0x3 format "e"
  event ev2(a0: string) severity activity high id 0x6 format "e {}"
  event ev3() severity diagnostic format "e"
  event ev4() severity activity high id 0xC format "e"
  guarded command cmd0(a0: U8)
  async command cmd1()
  guarded command cmd2(a0: M.N.E2, a1: S3)
  sync command cmd3(a0: M.N.S19)
  async command cmd4()
  async command cmd5()
  sync command cmd6(a0: F32)
  async command cmd7()
  async command cmd8()
  param prm0: U64 default 1
  param prm1: U32 default 1
  product record rec0: M.N.S19 array id 0x0
  product record rec1: M.S6 id 0x3
  product record rec2: S3
  product record rec3: string
  product record rec4: A17
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4
  internal port ip0()
  internal port ip1(a0: I32)
  internal port ip2(a0: I32)
  internal port ip3(a0: M.N.S19, a1: U64)
  internal port ip4(a0: U32)
  state machine instance smi0: M.SM22
  state machine instance smi1: M.SM22
  match po1 with x3i1
  match po2 with pi3
  match po5 with x3i15
  match x3o2 with x3i8
  match x3o3 with x0i4
  match x3o11 with x3i1
  match x3o18 with x3i23
  match x3o20 with x3i1
  match x3o22 with x3i14
  match x3o24 with x3i0
  match x3o25 with x0i1
  match x3o33 with x3i31
  match x0o7 with x3i8
}
module M {
module N {
instance i34: M.N.C30 base id 0x20000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i35: C28 base id 0x30000 queue size 10 stack size 1024 priority 5
}
instance i37: M.C32 base id 0x50000 queue size 10
module M {
instance i38: M.N.C30 base id 0x60000 queue size 10 stack size 1024 priority 5
}
instance i39: C29 base id 0x70000 queue size 10 stack size 1024 priority 5
instance i41: C28 base id 0x90000 queue size 10 stack size 1024 priority 5
module M {
deployment topology Top43 {
  instance M.i35
  instance i39
  instance M.i33
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog { i39 }
  connections G0 {
    M.i35.x3o10[0] -> M.i33.x0i1[0]
    M.i35.x3o11 -> i39.x3i8[0]
    M.i33.x3o20[0] -> i39.x3i14
    M.i35.x0o8 -> M.i35.x3i14
    M.i33.x3o2[0] -> M.i33.x0i4[2]
    M.i35.x3o18[0] -> i39.x3i32
    M.i33.x0o7 -> M.i35.x3i5[5]
    M.i35.x3o2[0] -> i39.x3i4[0]
    M.i35.x3o21 -> i39.x3i4
  }
  connections G1 {
    i39.x3o7[0] -> i39.pi4
    i39.x0o5[0] -> i39.x0i1
  }
  connections G2 {
    M.i35.x0o2 -> M.i33.pi0[0]
    M.i35.x3o18 -> M.i35.pi0
    M.i33.x3o29 -> M.i33.pi0[0]
    M.i35.x0o5[0] -> M.i35.x3i0
    M.i35.x3o29 -> i39.pi3[4]
    i39.x3o33[0] -> i39.x3i1[0]
    i39.x3o21 -> M.i33.pi7
    M.i35.x3o33 -> M.i33.x3i9[1]
    M.i35.x0o7[0] -> M.i35.x3i8[1]
  }
  connections G3 {
    M.i33.x3o11 -> i39.x0i6[2]
    i39.x3o10 -> M.i35.x3i5[4]
    i39.x3o25[0] -> i39.x0i6
    i39.x3o18[0] -> M.i35.x3i0
    M.i35.x3o12[0] -> M.i35.x3i28
    M.i33.x0o8 -> M.i33.x3i4
    i39.x3o11 -> i39.x0i1
    i39.po5[0] -> M.i33.x3i0[0]
    M.i33.x3o24[0] -> i39.x3i31[0]
    i39.x3o18 -> M.i35.x0i6
    M.i35.x3o24 -> M.i35.x3i31
    i39.x3o12 -> M.i33.x3i0
    M.i33.x3o25[0] -> M.i35.x3i26
    M.i33.x3o3 -> i39.x3i6[0]
    i39.x3o20 -> M.i35.x3i19[4]
    i39.x3o18 -> M.i35.pi0
    M.i33.x0o7[1] -> M.i35.x3i16
    i39.x3o11 -> M.i35.x3i28[0]
    M.i33.po5[0] -> i39.pi6[0]
    M.i33.x3o3 -> M.i33.x3i6[1]
    M.i35.x3o21 -> M.i35.x3i19
    M.i33.x0o5 -> i39.pi8[0]
    M.i33.x3o22 -> i39.x3i17
    M.i35.x0o7 -> i39.x3i0
    M.i35.x0o2[1] -> M.i33.x3i17
    i39.x0o2 -> i39.x3i9
  }
  connections G4 {
    M.i33.x3o7 -> M.i33.x0i4
    M.i33.po1 -> M.i35.x3i15
    M.i33.x3o20[1] -> i39.x3i17
    M.i35.x3o3 -> i39.x0i6
    i39.x3o7[1] -> i39.pi7
    i39.po1 -> M.i33.x3i27
    M.i33.x3o10 -> M.i35.x0i3
    M.i35.x3o20 -> M.i35.x0i4[1]
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.i35.ch1
      M.i33.ch0
    }
    packet Pk1 id 2 group 2 {
      M.i35.ch2
      M.i35.ch0
    }
    packet Pk2 group 0 {
      M.i35.ch6
      M.i35.ch5
    }
    packet Pk3 group 3 {
      i39.ch0
      i39.ch2
    }
    packet Pk4 id 8 group 2 {
      M.i35.ch3
      i39.ch3
    }
    packet Pk5 group 3 {
      i39.ch1
      M.i33.ch3
    }
    packet Pk6 id 12 group 2 {
      M.i33.ch2
      M.i33.ch1
    }
  } omit {
    M.i35.ch4
  }
}
}
