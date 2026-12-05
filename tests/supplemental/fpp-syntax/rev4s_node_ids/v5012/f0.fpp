module K {
constant c21 = 7
}
struct S10 { f1: U32, f20: M.S2, f14: I16, f26: M.A6, f21: U32, f3: I32, f12: U16, f13: string size 13, f29: M.S2, f15: M.A6, f19: I16, f24: M.BBS3, f28: I16, f27: U8, f10: [2] F64, f17: string size 16, f22: M.N.T4, f6: U32, f16: [1] M.T1, f30: I16, f11: M.A8, f7: U8, f31: I8, f5: M.N.T4, f2: U32, f25: I32, f32: U32, f18: I8, f9: M.S2, f4: I32, f0: [2] U64, f23: [2] U16, f8: I8 }
module M {
instance i47: C36 base id 0x90000 queue size 10
}
module M {
module N {
dictionary type T4 = F64
}
}
module M {
module N {
deployment topology Top53 {
  instance M.i46
  instance M.i50
  instance M.i40
  instance M.N.i44
  instance i43
  instance K.i39
  instance M.N.i48
  import M.N.Top51
  instance M.i42
  instance M.i47
  instance M.i41
  instance M.N.i49
  instance i45
  connections G0 {

  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.i47.ch0
      M.i41.ch2
    }
    packet Pk1 group 1 {
      K.i39.ch1
      M.N.i48.ch4
    }
    packet Pk2 id 4 group 2 {
      M.i40.ch0
      M.i46.ch4
    }
    packet Pk3 group 1 {
      M.N.i48.ch3
      M.i47.ch1
    }
    packet Pk4 id 8 group 0 {
      M.i47.ch4
    }
    packet Pk5 id 10 group 2 {
      i45.ch2
    }
    packet Pk6 group 0 {
      M.i46.ch0
    }
  } omit {
    i45.ch3
    M.i47.ch3
    M.i41.ch3
    M.N.i49.ch1
    M.i46.ch3
    M.i40.ch1
    i45.ch4
    i45.ch1
    i43.ch1
    K.i39.ch3
    i43.ch2
    M.N.i49.ch3
    M.N.i48.ch0
    M.N.i49.ch0
    M.N.i44.ch0
    M.i41.ch1
    M.i50.ch1
    M.N.i48.ch2
    M.i40.ch4
    M.i46.ch2
    i43.ch0
    M.N.i49.ch2
    M.i47.ch2
    M.i50.ch3
    M.i41.ch0
    K.i39.ch0
    M.i46.ch1
    M.i50.ch2
    K.i39.ch2
    i45.ch0
    M.i50.ch0
    M.i40.ch3
    M.i40.ch2
    M.N.i48.ch1
  }
}
}
}
module M {
active component C38 {
  product get port productGetOut
  command reg port cmdRegOut
  product send port productSendOut
  param set port prmSetOut
  product request port productRequestOut
  event port eventOut
  text event port textEventOut
  telemetry port tlmOut
  time get port timeGetOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  param get port prmGetOut
  command recv port cmdIn
  product record rec0: T5
  state machine instance smi1: M.SM29
  internal port ip0()
  param prm18: U8 default 1
  internal port ip4(a0: U16)
  output port po16: M.P26
  product record rec11: M.A9
  telemetry ch0: I8
  param prm16: U64 default 1
  param prm8: I16 default 1
  state machine instance smi2: M.SM29
  output port po7: [2] M.P28
  product record rec4: I16
  output port po12: [6] P25
  guarded input port pi6: [2] P27
  param prm5: I8 default 1
  guarded input port pi25: [1] P27
  output port po22: [2] P24
  sync input port pi10: [6] P27
  product record rec10: M.A8 array
  output port po19: [6] P25
  output port po9: M.P28
  event ev1(a0: string) severity diagnostic format "e {}"
  param prm26: U16 default 1
  product record rec3: I16
  param prm13: U64 default 1
  output port po15: P27
  param prm31: F64 default 1
  param prm19: I64 default 1
  param prm9: U8 default 1
  output port po18: [3] P27
  output port po1: P24
  output port po30: [6] P27
  param prm21: U16 default 1
  output port po14: P27
  param prm22: I64 default 1
  product record rec7: M.N.T4
  telemetry ch3: I64 update on change
  product record rec9: M.T17
  product container cont3
  output port po3: [2] P24
  param prm4: I16 default 1
  async command cmd6()
  sync command cmd1(a0: M.S2)
  product container cont1
  guarded input port pi4: [3] P27
  product record rec8: string size 11
  async input port pi11: [2] P25
  telemetry ch2: I16
  param prm7: F64 default 1
  product record rec1: M.S22
  sync input port pi31: [2] M.P26
  sync input port pi23: M.P28
  output port po8: [3] P25
  sync input port pi32: P25
  param prm12: I8 default 1
  event ev0(a0: U8) severity activity high format "e {}"
  output port po21: M.P26
  telemetry ch1: I16 update on change
  internal port ip3()
  product record rec6: M.S22
  state machine instance smi0: M.N.SM30
  param prm10: F64 default 1
  state machine instance smi3: M.SM29
  param prm14: U8 default 1
  param prm2: U16 default 1
  output port po17: P24
  async command cmd4()
  product record rec2: U32 array
  event ev2(a0: M.T1, a1: F32) severity diagnostic format "e {} {}"
  product record rec5: I8 array
  param prm11: I32 default 1
  output port po2: [6] M.P26
  internal port ip2()
  output port po24: P24
  param prm33: I64 default 1
  event ev4(a0: M.A9, a1: bool) severity activity high format "e {} {}"
  param prm30: I64 default 1
  state machine instance smi4: M.N.SM30
  output port po27: [6] M.P28
  product container cont2
  param prm0: U8 default 1
  param prm25: U64 default 1
  sync command cmd0(a0: M.A9, a1: M.A9)
  param prm32: I8 default 1
  param prm20: U16 default 1
  guarded command cmd3(a0: I32)
  guarded command cmd5()
  guarded input port pi33: M.P28
  async command cmd2(a0: I64)
  param prm27: U16 default 1
  param prm24: F64 default 1
  param prm1: F32 default 1
  sync input port pi20: M.P26
  guarded command cmd8(a0: M.A9, a1: M.N.T13)
  sync input port pi29: P25
  async input port pi5: [1] M.P26
  async input port pi28: [1] P27
  param prm23: U64 default 1
  product container cont4
  param prm15: U64 default 1
  event ev3() severity warning low format "e"
  param prm28: I64 default 1
  guarded input port pi13: [3] M.P26
  param prm29: U16 default 1
  param prm17: U8 default 1
  internal port ip1()
  param prm6: U16 default 1
  telemetry ch4: U16 update on change
  sync input port pi0: [2] P25
  param prm3: I8 default 1
  product container cont0
  sync command cmd7(a0: I64, a1: M.A6)
  async input port pi26: P27
}
}
module M {
module N {
active component C33 {
  event port eventOut
  product request port productRequestOut
  param get port prmGetOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  param set port prmSetOut
  text event port textEventOut
  time get port timeGetOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  command recv port cmdIn
  product get port productGetOut
  product send port productSendOut
  async input port pi0: M.P26
  output port po1: [6] M.P28
  sync input port pi2: [3] P27
  output port po3: [6] P27
  import M.If31
  telemetry ch0: U8
  event ev0() severity warning low id 0x0 format "e"
  event ev1(a0: bool) severity activity high format "e {}"
  event ev2(a0: S10) severity diagnostic id 0x6 format "e {}"
  event ev3() severity diagnostic format "e"
  event ev4() severity diagnostic format "e"
  sync command cmd0(a0: M.BBS14)
  sync command cmd1()
  guarded command cmd2(a0: string size 38)
  sync command cmd3()
  guarded command cmd4()
  async command cmd5()
  sync command cmd6()
  guarded command cmd7(a0: S10)
  sync command cmd8()
  async command cmd9(a0: M.N.T4)
  guarded command cmd10(a0: M.N.E15)
  guarded command cmd11(a0: M.S22, a1: S10)
  sync command cmd12()
  async command cmd13(a0: U8)
  guarded command cmd14(a0: S10)
  async command cmd15(a0: string size 33)
  async command cmd16(a0: M.T17)
  param prm0: F64 default 1 id 0x0
  param prm1: I64 default 1 id 0x3
  param prm2: F32 default 1 id 0x6
  param prm3: F32 default 1 id 0x9
  param prm4: I32 default 1
  product record rec0: U8
  product record rec1: M.T17
  product record rec2: M.T17
  product record rec3: M.N.T13 id 0x9
  product container cont0
  state machine instance smi0: M.N.SM30
  state machine instance smi1: M.N.SM30
}
}
}
port P24(a0: U32, a1: U8, a2: F32)
module M {
dictionary struct S2 { f1: I64, f2: bool, f0: [2] I8 }
}
module M {
dictionary struct S22 { f0: U32, f2: U16, f1: I8, f3: F32, f4: I8 }
}
dictionary constant c11 = 7
module M {
instance i50: K.C35 base id 0xC0000 queue size 10
}
dictionary struct S12 { f4: U16, f0: U16, f1: F32, f2: U32, f3: U8, f5: U16 }
module M {
dictionary array A6 = [2] M.BBS3
}
