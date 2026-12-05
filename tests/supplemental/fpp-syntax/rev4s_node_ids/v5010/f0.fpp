module M {
interface If11 {
  sync input port x1i0: [3] M.P4
  sync input port x1i1: [3] M.P4
  output port x1o2: [6] M.BBP7
  sync input port x1i3: [1] M.BBP7
  output port x1o4: [1] M.BBP7
  output port x1o5: [3] M.BBP7
  output port x1o6: [2] M.P4
  output port x1o7: [3] M.P6
  output port x1o8: [3] M.P4
}
}
module K {
instance i16: M.N.C15 base id 0x10000 queue size 10 stack size 1024 priority 5
}
module M {
interface AaIf14 {
  sync input port x4i0: [2] M.P5
  sync input port x4i1: [2] M.P5
  output port x4o2: M.P4
  guarded input port x4i3: [6] M.P4
  sync input port x4i4: M.P4
  sync input port x4i5: [2] M.P5
  output port x4o6: [2] M.P5
  sync input port x4i7: M.BBP7
  sync input port x4i8: [3] M.BBP7
  output port x4o9: [6] M.P5
  output port x4o10: [3] M.P6
  guarded input port x4i11: [3] M.P4
  output port x4o12: [1] M.P6
  output port x4o13: [2] M.P6
  output port x4o14: [6] M.P4
  guarded input port x4i15: [2] M.P5
  output port x4o16: M.P6
  output port x4o17: [2] M.P5
  output port x4o18: [6] M.P6
  output port x4o19: M.P4
  output port x4o20: [1] M.P5
  output port x4o21: M.P4
  sync input port x4i22: [2] M.P4
  sync input port x4i23: M.BBP7
  sync input port x4i24: [6] M.P6
  sync input port x4i25: [6] M.P4
  output port x4o26: [3] M.P5
  output port x4o27: [6] M.BBP7
  output port x4o28: [3] M.P5
  output port x4o29: M.P4
  sync input port x4i30: [6] M.P5
  output port x4o31: M.BBP7
  sync input port x4i32: [2] M.BBP7
}
}
module M {
port P5(a0: M.A2, a1: S3, ref a2: U16)
}
module M {
module N {
active component C15 {
  param get port prmGetOut
  sync product recv port productRecvIn
  product request port productRequestOut
  telemetry port tlmOut
  command reg port cmdRegOut
  event port eventOut
  product get port productGetOut
  param set port prmSetOut
  text event port textEventOut
  product send port productSendOut
  time get port timeGetOut
  command resp port cmdResponseOut
  command recv port cmdIn
  output port po0: [2] M.P6
  output port po1: [3] M.BBP7
  output port po2: M.P4
  guarded input port pi3: M.P6
  async command NOP
  telemetry ch0: M.A1 update on change
  telemetry ch1: I8 id 0x3
  telemetry ch2: I64 update on change
  telemetry ch3: S3
  telemetry ch4: U64 update on change
  telemetry ch5: M.A1 id 0xF update on change
  event ev0(a0: M.A2, a1: U32) severity diagnostic id 0x0 format "e {} {}"
  event ev1(a0: M.A2) severity activity high format "e {}"
  event ev2() severity activity high format "e"
  event ev3(a0: bool) severity activity high format "e {}"
  event ev4(a0: M.A2, a1: S3) severity diagnostic id 0xC format "e {} {}"
  event ev5(a0: M.A1) severity diagnostic format "e {}"
  event ev6(a0: M.A1, a1: I16) severity activity high format "e {} {}"
  event ev7(a0: F32, a1: I8) severity warning low id 0x15 format "e {} {}"
  event ev8() severity activity high format "e"
  sync command cmd0(a0: string, a1: M.A1)
  guarded command cmd1() opcode 0x4
  guarded command cmd2(a0: string, a1: S3)
  guarded command cmd3(a0: I8) opcode 0xA
  async command cmd4() opcode 0xD
  guarded command cmd5()
  sync command cmd6()
  async command cmd7(a0: U64) opcode 0x16
  sync command cmd8(a0: I64, a1: S3)
  async command cmd9()
  async command cmd10(a0: F64)
  guarded command cmd11(a0: M.A1, a1: M.A1) opcode 0x22
  async command cmd12()
  sync command cmd13(a0: I8, a1: M.A2) opcode 0x28
  sync command cmd14(a0: S3, a1: I8) opcode 0x2B
  sync command cmd15(a0: M.A1)
  sync command cmd16(a0: M.A2)
  async command cmd17(a0: S3, a1: M.A1) opcode 0x34
  async command cmd18(a0: I64, a1: M.A1)
  guarded command cmd19(a0: bool)
  async command cmd20() opcode 0x3D
  async command cmd21(a0: M.A2)
  guarded command cmd22() opcode 0x43
  async command cmd23() opcode 0x46
  async command cmd24(a0: S3, a1: I64) opcode 0x49
  async command cmd25(a0: M.A2) opcode 0x4C
  sync command cmd26(a0: M.A2, a1: I32)
  guarded command cmd27(a0: M.A2, a1: M.A1)
  guarded command cmd28(a0: U32) opcode 0x55
  guarded command cmd29()
  guarded command cmd30(a0: U32)
  async command cmd31(a0: U8) opcode 0x5E
  async command cmd32(a0: M.A1) opcode 0x61
  sync command cmd33(a0: M.A2)
  param prm0: F64 default 1
  param prm1: I64 default 1
  param prm2: I16 default 1
  param prm3: U16 default 1
  param prm4: U16 default 1
  param prm5: U64 default 1 id 0xF
  param prm6: I64 default 1
  param prm7: I32 default 1 id 0x15
  param prm8: F32 default 1 id 0x18
  product record rec0: M.A2
  product record rec1: M.A1 id 0x3
  product record rec2: M.A2 array
  product record rec3: U32
  product record rec4: M.A2 id 0xC
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  internal port ip0(a0: M.A2)
  internal port ip1(a0: I16)
  internal port ip2(a0: M.A1, a1: S3)
  internal port ip3()
  internal port ip4(a0: S3)
  internal port ip5(a0: I32, a1: M.A2)
  internal port ip6(a0: bool, a1: M.A2)
  internal port ip7()
  internal port ip8()
}
}
}
interface If10 {
  guarded input port x0i0: [3] M.P6
  sync input port x0i1: [2] M.P5
  output port x0o2: [2] M.P5
  output port x0o3: [6] M.P6
  sync input port x0i4: [1] M.P4
  sync input port x0i5: [3] M.BBP7
  guarded input port x0i6: [3] M.P4
  sync input port x0i7: [6] M.P4
  sync input port x0i8: [1] M.P5
  output port x0o9: M.P5
  sync input port x0i10: [3] M.P5
  guarded input port x0i11: M.P5
  output port x0o12: M.P4
  guarded input port x0i13: [6] M.P4
  output port x0o14: M.BBP7
  output port x0o15: [6] M.P5
  guarded input port x0i16: [1] M.BBP7
}
struct S3 { f3: [2] M.A1, f0: U8, f4: U16, f2: U16, f1: I8 }
instance i17: M.N.C15 base id 0x20000 queue size 10 stack size 1024 priority 5
module M {
dictionary array A2 = [3] U64
}
deployment topology Top20 {
  instance K.i16
  instance M.i18
  instance i17
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog
  text event connections instance Fx.txtLog { M.i18, K.i16, i17 }
  time connections instance Fx.timeSrc
  telemetry connections instance Fx.tlmDb
  param connections instance Fx.prmDb { K.i16, M.i18, i17 }
  connections G0 {
    i17.po0 -> M.i18.pi3
    M.i18.po0 -> K.i16.pi3
    M.i18.po0 -> i17.pi3[0]
  }
  connections G1 {
    K.i16.po0[0] -> M.i18.pi3
  }
  connections G2 {
    K.i16.po0[1] -> K.i16.pi3
  }
  connections G3 {

  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      i17.ch3
      i17.ch3
    }
    packet Pk1 id 2 group 0 {
      i17.ch1
    }
    packet Pk2 group 3 {
      M.i18.ch3
    }
    packet Pk3 id 6 group 3 {
      
    }
    packet Pk4 group 3 {
      
    }
    packet Pk5 id 10 group 0 {
      i17.ch3
    }
    packet Pk6 id 12 group 1 {
      
    }
    packet Pk7 group 3 {
      i17.ch3
    }
    packet Pk8 group 0 {
      
    }
    packet Pk9 id 18 group 1 {
      
    }
    packet Pk10 group 2 {
      
    }
    packet Pk11 group 1 {
      
    }
  } omit {
    M.i18.ch0
    M.i18.ch5
    i17.ch4
    K.i16.ch3
    K.i16.ch1
    i17.ch5
    M.i18.ch2
    M.i18.ch1
    M.i18.ch4
    K.i16.ch2
    i17.ch0
    K.i16.ch4
    i17.ch2
    K.i16.ch0
    K.i16.ch5
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      K.i16.ch5
      K.i16.ch1
      M.i18.ch1
      K.i16.ch3
      K.i16.ch3
    }
    packet Pk1 id 2 group 3 {
      i17.ch1
      i17.ch4
      i17.ch3
    }
    packet Pk2 id 4 group 1 {
      i17.ch0
      M.i18.ch0
      M.i18.ch2
    }
    packet Pk3 group 2 {
      i17.ch5
      M.i18.ch4
      K.i16.ch0
    }
    packet Pk4 id 8 group 2 {
      M.i18.ch5
      K.i16.ch4
      i17.ch2
    }
  } omit {
    M.i18.ch3
    K.i16.ch2
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 2 {
      M.i18.ch0
    }
    packet Pk1 id 2 group 1 {
      M.i18.ch1
    }
    packet Pk2 group 1 {
      K.i16.ch3
      K.i16.ch3
    }
    packet Pk3 id 6 group 0 {
      M.i18.ch5
    }
    packet Pk4 id 8 group 0 {
      K.i16.ch4
    }
    packet Pk5 group 2 {
      M.i18.ch5
    }
    packet Pk6 group 1 {
      M.i18.ch1
    }
    packet Pk7 group 0 {
      
    }
    packet Pk8 group 2 {
      
    }
    packet Pk9 id 18 group 1 {
      
    }
    packet Pk10 group 1 {
      
    }
    packet Pk11 group 2 {
      
    }
    packet Pk12 id 24 group 1 {
      
    }
    packet Pk13 id 26 group 2 {
      M.i18.ch1
    }
    packet Pk14 id 28 group 1 {
      
    }
    packet Pk15 id 30 group 1 {
      
    }
    packet Pk16 group 2 {
      K.i16.ch4
    }
  } omit {
    i17.ch5
    i17.ch1
    i17.ch4
    M.i18.ch3
    K.i16.ch2
    K.i16.ch1
    i17.ch0
    i17.ch2
    M.i18.ch2
    i17.ch3
    K.i16.ch0
    K.i16.ch5
    M.i18.ch4
  }
  telemetry packets PS3 {
    packet Pk0 group 1 {
      K.i16.ch1
    }
    packet Pk1 id 2 group 0 {
      K.i16.ch5
    }
    packet Pk2 group 2 {
      K.i16.ch2
    }
    packet Pk3 group 1 {
      M.i18.ch4
    }
    packet Pk4 id 8 group 0 {
      M.i18.ch2
      M.i18.ch2
    }
    packet Pk5 id 10 group 3 {
      i17.ch3
    }
    packet Pk6 group 0 {
      
    }
    packet Pk7 id 14 group 3 {
      
    }
    packet Pk8 group 1 {
      M.i18.ch4
    }
  } omit {
    i17.ch5
    K.i16.ch4
    M.i18.ch3
    M.i18.ch0
    K.i16.ch3
    K.i16.ch0
    M.i18.ch1
    i17.ch1
    i17.ch4
    i17.ch0
    i17.ch2
    M.i18.ch5
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 2 {
      M.i18.ch3
      K.i16.ch3
    }
    packet Pk1 id 2 group 0 {
      K.i16.ch4
      M.i18.ch1
    }
    packet Pk2 id 4 group 0 {
      M.i18.ch5
      i17.ch1
    }
    packet Pk3 id 6 group 3 {
      i17.ch0
      K.i16.ch1
    }
    packet Pk4 group 3 {
      i17.ch5
      M.i18.ch2
    }
    packet Pk5 group 0 {
      i17.ch2
    }
  } omit {
    M.i18.ch0
    K.i16.ch5
    K.i16.ch2
    i17.ch4
    M.i18.ch4
    i17.ch3
    K.i16.ch0
  }
}
module M {
array A1 = [6] string
}
module M {
interface If13 {
  output port x3o0: M.BBP7
  output port x3o1: M.P6
  sync input port x3i2: [3] M.P4
}
}
module M {
port P6()
}
module M {
port P4(a0: S3)
}
module M {
interface If12 {
  sync input port x2i0: M.P6
  guarded input port x2i1: [2] M.P5
  sync input port x2i2: M.P6
  sync input port x2i3: M.P5
  sync input port x2i4: [6] M.BBP7
  sync input port x2i5: [6] M.BBP7
  output port x2o6: M.BBP7
  output port x2o7: [6] M.P4
  output port x2o8: [2] M.BBP7
}
}
module M {
state machine SM8 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  signal s7
  signal s8
  initial enter S0
  state S0 { on s5 enter S1
    on s6 if g0 enter S4
    on s3 do { a2 } enter S3 }
  state S1 { on s3 enter S2 }
  state S2 { on s6 enter S3
    on s8 if g0 enter S4
    on s2 enter S1
    on s1 if g0 enter S3
    on s4 if g0 enter S5
    on s3 if g0 enter S3 }
  state S3 { on s7 do { a0, a1 } enter S4
    on s4 enter S2
    on s1 if g0 enter S5
    on s3 if g0 enter S1 }
  state S4 { on s5 enter S5
    on s6 enter S2
    on s7 do { a2, a0 } enter S5
    on s1 enter S5
    on s2 enter S1
    on s8 do { a0 } }
  state S5 { on s4 if g0 enter S4
    initial enter Sub5
    state Sub5 }
}
}
module M {
instance i18: M.N.C15 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module M {
port BBP7(a0: S3, a1: I64, a2: S3)
}
module M {
state machine SM9 {
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  initial enter C0
  choice C0 { if g0 enter C1 else enter C5 }
  choice C1 { if g0 enter C2 else enter S23 }
  choice C2 { if g0 enter C3 else enter C3 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 enter C5 else enter C5 }
  choice C5 { if g0 enter S0 else enter S5 }
  state S0 { on s0 enter S1
    on s4 enter S33 }
  state S1 { on s1 enter S2 }
  state S2 { on s4 enter S3 }
  state S3 { on s0 enter S4
    on s4 enter S3
    on s2 enter C3 }
  state S4 { on s3 enter S5
    on s5 enter S25
    on s0 if g0 enter S10
    on s2 if g0 enter S4 }
  state S5 { on s3 enter S6 }
  state S6 { on s3 enter S7
    on s1 enter C5
    on s2 enter C3
    on s0 enter S1 }
  state S7 { on s1 enter S8
    on s2 if g0 enter C0
    on s0 enter S20 }
  state S8 { on s1 enter S9
    on s5 enter S33
    on s2 enter S9
    on s0 enter C5
    on s3 enter S8
    initial enter Sub8
    state Sub8 }
  state S9 { on s5 enter S10
    on s4 if g0 enter S27 }
  state S10 { on s4 enter S11
    on s5 enter S32
    on s3 enter C3
    on s1 enter S3
    on s0 enter C2
    on s2 if g0 enter C0 }
  state S11 { on s3 enter S12 }
  state S12 { on s1 enter S13
    initial enter Sub12
    state Sub12 }
  state S13 { on s4 enter S14 }
  state S14 { on s1 enter S15 }
  state S15 { on s5 enter S16 }
  state S16 { on s5 enter S17
    on s1 enter S7
    on s4 enter S31
    on s2 enter S12
    initial enter Sub16
    state Sub16 }
  state S17 { on s3 enter S18 }
  state S18 { on s1 enter S19
    initial enter Sub18
    state Sub18 }
  state S19 { on s5 enter S20
    on s2 enter C1
    on s1 if g0 enter C1 }
  state S20 { on s5 enter S21 }
  state S21 { on s2 enter S22
    initial enter Sub21
    state Sub21 }
  state S22 { on s3 enter S23 }
  state S23 { on s4 enter S24 }
  state S24 { on s4 enter S25
    on s1 enter S26
    on s5 enter S31
    on s0 enter S29
    on s2 if g0 enter S12
    initial enter Sub24
    state Sub24 }
  state S25 { on s1 enter S26
    on s5 enter C1
    on s4 enter C1
    on s0 enter S17
    on s3 if g0 enter C0
    on s2 if g0 enter C2 }
  state S26 { on s1 enter S27
    on s0 enter C5
    on s2 if g0 enter C1
    on s3 enter S12 }
  state S27 { on s4 enter S28 }
  state S28 { on s2 enter S29
    initial enter Sub28
    state Sub28 }
  state S29 { on s1 enter S30 }
  state S30 { on s5 enter S31 }
  state S31 { on s1 enter S32
    on s4 enter S21
    on s3 enter S28
    on s5 if g0 enter C0 }
  state S32 { on s1 enter S33
    on s5 enter S25
    on s3 if g0 enter S25 }
  state S33 { on s1 enter C0
    on s4 enter S2
    on s0 enter C1
    on s2 enter S33
    on s5 enter S29 }
}
}
module M {
deployment topology Top19 {
  instance i17
  instance M.i18
  instance K.i16
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { K.i16, i17, M.i18 }
  time connections instance Fx.timeSrc
  command connections instance Fx.cmdDisp
  text event connections instance Fx.txtLog
  event connections instance Fx.evLog
  param connections instance Fx.prmDb { i17, M.i18, K.i16 }
  connections G0 {
    M.i18.po0 -> M.i18.pi3
    M.i18.po0 -> M.i18.pi3
  }
  connections G1 {

  }
}
}
