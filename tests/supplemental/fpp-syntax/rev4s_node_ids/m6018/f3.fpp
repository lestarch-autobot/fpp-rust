module M {
dictionary struct S2 { f18: string, f32: U8, f16: M.A1, f8: [1] U32, f20: F32, f27: [1] U32, f21: U8, f13: M.A1, f7: I16, f12: string size 9, f23: I64, f4: F32, f14: U64, f10: U64, f1: U8, f9: I64, f5: I16, f24: [3] I64, f0: M.A1, f25: I32, f6: I16, f29: I64, f17: F32, f30: M.A1, f31: I16, f15: I32, f19: F32, f26: M.A1, f3: M.A1, f22: U16, f28: F32, f11: [2] U32, f2: M.A1 }
}
dictionary struct AaS7 { f4: U64, f8: F64, f0: [3] U64, f7: U16, f5: U32, f6: [1] F32, f3: F64, f1: [3] M.S2, f2: I32 }
module M {
dictionary struct S11 { f6: F32, f7: [3] I16, f3: U16, f4: U64, f8: U32, f0: [2] F64, f1: AaS7, f2: bool, f5: U8 }
}
dictionary struct BBS13 { f1: bool, f3: [2] I8, f2: I16, f4: F32, f0: [3] U8 }
module M {
dictionary constant c14 = 98
}
module M {
dictionary enum E15: U8 { K0, K1, K2, K3, K4, K5, K6 }
}
module K {
port P16(a0: bool)
}
module M {
interface If18 {
  sync input port x0i0: [3] K.P16
  sync input port x0i1: K.P16
  sync input port x0i2: K.P16
  output port x0o3: [3] K.P16
  guarded input port x0i4: K.P16
  sync input port x0i5: [3] K.P16
  guarded input port x0i6: [3] K.P16
  guarded input port x0i7: [2] K.P16
  guarded input port x0i8: [2] K.P16
  sync input port x0i9: [6] K.P16
  output port x0o10: [6] K.P16
  sync input port x0i11: [2] K.P16
}
}
module M {
interface If21 {
  output port x3o0: [3] K.P16
  output port x3o1: K.P16
  sync input port x3i2: K.P16
  output port x3o3: [6] K.P16
}
}
module M {
interface If22 {
  output port x4o0: [3] K.P16
  output port x4o1: [1] K.P16
  guarded input port x4i2: [6] K.P16
  guarded input port x4i3: [2] K.P16
  output port x4o4: [6] K.P16
}
}
module M {
active component AaC24 {
  product send port productSendOut
  command resp port cmdResponseOut
  time get port timeGetOut
  command reg port cmdRegOut
  product request port productRequestOut
  param set port prmSetOut
  sync product recv port productRecvIn
  param get port prmGetOut
  event port eventOut
  command recv port cmdIn
  text event port textEventOut
  product get port productGetOut
  telemetry port tlmOut
  output port po0: [6] K.P16
  sync input port pi1: [2] K.P16
  async input port pi2: [3] K.P16
  sync input port pi3: [1] K.P16
  import M.If22
  telemetry ch0: I16 update on change
  telemetry ch1: BBS13
  telemetry ch2: I32 id 0x6
  telemetry ch3: M.S12
  event ev0() severity activity high format "e"
  event ev1() severity activity high id 0x3 format "e"
  async command cmd0()
  async command cmd1(a0: AaS7, a1: M.N.S10)
  sync command cmd2(a0: M.N.A4, a1: AaS7)
  async command cmd3(a0: I16)
  async command cmd4()
  async command cmd5()
  async command cmd6(a0: M.E15, a1: M.S11)
  sync command cmd7(a0: M.S2)
  async command cmd8(a0: M.N.A4)
  guarded command cmd9(a0: M.S2)
  guarded command cmd10()
  sync command cmd11(a0: bool)
  async command cmd12(a0: U16)
  guarded command cmd13()
  sync command cmd14()
  async command cmd15(a0: M.E9, a1: F64)
  sync command cmd16(a0: I64)
  sync command cmd17(a0: string size 21, a1: U32)
  sync command cmd18()
  guarded command cmd19(a0: F64)
  guarded command cmd20()
  sync command cmd21(a0: M.S2, a1: I8)
  async command cmd22()
  guarded command cmd23(a0: F64)
  async command cmd24()
  sync command cmd25(a0: F32, a1: U32)
  sync command cmd26()
  sync command cmd27(a0: M.E9, a1: I64)
  async command cmd28()
  guarded command cmd29(a0: M.A8, a1: AaS7)
  sync command cmd30(a0: M.N.S10)
  async command cmd31(a0: M.A1, a1: M.A8)
  async command cmd32()
  param prm0: F32 default 1 id 0x0
  param prm1: U64 default 1
  param prm2: I32 default 1 id 0x6
  param prm3: U32 default 1 id 0x9
  param prm4: I32 default 1
  param prm5: U32 default 1 id 0xF
  param prm6: U8 default 1
  param prm7: I8 default 1 id 0x15
  param prm8: U64 default 1
  param prm9: I8 default 1 id 0x1B
  param prm10: F64 default 1
  param prm11: U64 default 1 id 0x21
  param prm12: U8 default 1 id 0x24
  param prm13: U32 default 1
  param prm14: I64 default 1
  param prm15: U16 default 1
  param prm16: F64 default 1
  product record rec0: M.S2 id 0x0
  product record rec1: string array id 0x3
  product record rec2: M.A8
  product record rec3: M.T5
  product record rec4: U8 id 0xC
  product record rec5: M.N.A4
  product record rec6: I32 array
  product container cont0
  internal port ip0(a0: M.A1, a1: M.E15)
  state machine instance smi0: M.SM17
  state machine instance smi1: M.SM17
  state machine instance smi2: M.SM17
  state machine instance smi3: M.SM17
  state machine instance smi4: M.SM17
  state machine instance smi5: M.SM17
}
}
module M {
instance i29: M.AaC24 base id 0x30000 queue size 10 stack size 1024 priority 5
}
deployment topology Top32 {
  instance M.i28
  instance i27
  instance M.i30
  instance M.i31
  instance M.i29
  connections G0 {
    M.i30.x5o6[0] -> i27.pi3
    i27.x4o4 -> M.i30.x5i3[0]
    M.i30.x5o6 -> M.i30.x4i2[4]
    M.i28.x5o6 -> M.i29.x4i2[4]
    M.i31.x4o0 -> M.i31.x5i0
    M.i30.po0[0] -> M.i28.x5i1
    M.i30.po0 -> i27.x4i3
    M.i30.x4o4 -> M.i31.x5i3
    M.i31.x5o6[0] -> M.i31.x4i3
  }
  connections G1 {
    M.i29.x4o1 -> M.i29.x4i2
    M.i28.x5o6[1] -> i27.pi3
    M.i31.x4o0[1] -> M.i30.x5i0[0]
    M.i30.x4o4[1] -> M.i28.x5i0
    M.i28.x5o6 -> M.i28.x5i7
    M.i29.x4o4[0] -> M.i31.x5i3[0]
    i27.x4o4[1] -> M.i30.x5i3[0]
    M.i31.x5o6 -> M.i30.x5i4
    M.i29.x4o0[0] -> M.i29.x4i2
    M.i30.x4o4 -> M.i28.x4i3
    M.i28.x5o6 -> M.i31.x4i2[2]
    M.i30.x4o0[0] -> M.i30.x5i7
    M.i29.x4o0[1] -> i27.pi1
    M.i28.x4o0[0] -> M.i30.x5i7
    i27.po0[0] -> M.i29.x4i3
    i27.x4o0 -> M.i28.x4i2
    i27.x4o1[0] -> M.i31.x4i3
    i27.po0 -> M.i30.x5i1
    M.i30.x4o4 -> M.i31.x5i2
    M.i29.x4o4 -> M.i31.x5i3[0]
    i27.po0[2] -> M.i28.x5i2
    M.i30.x5o6 -> M.i30.pi1[1]
    i27.po0 -> M.i29.x4i3
    M.i29.x4o4 -> i27.pi1[0]
    M.i30.x4o0 -> M.i28.pi1
    M.i31.x4o4 -> M.i30.x5i7
    M.i28.x4o1[0] -> M.i28.x5i5[0]
    M.i28.x4o0 -> i27.x4i2[1]
    M.i30.po0 -> M.i28.x4i2[4]
    M.i29.x4o4 -> M.i28.x4i3[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.i30.ch1
      M.i30.ch2
      i27.ch2
    }
    packet Pk1 group 0 {
      M.i30.ch0
      M.i29.ch1
      M.i28.ch0
    }
    packet Pk2 id 4 group 3 {
      M.i31.ch0
      i27.ch0
      M.i31.ch1
    }
    packet Pk3 group 1 {
      M.i29.ch3
      M.i28.ch2
      M.i29.ch0
    }
    packet Pk4 id 8 group 3 {
      i27.ch3
      i27.ch1
      M.i29.ch2
    }
  } omit {
    M.i31.ch2
    M.i28.ch1
  }
  telemetry packets PS1 {
    packet Pk0 group 2 {
      M.i31.ch1
    }
    packet Pk1 id 2 group 3 {
      i27.ch2
    }
    packet Pk2 id 4 group 1 {
      M.i29.ch3
    }
    packet Pk3 group 3 {
      M.i31.ch0
    }
    packet Pk4 group 1 {
      
    }
  } omit {
    M.i28.ch1
    i27.ch1
    M.i30.ch1
    i27.ch3
    M.i29.ch0
    M.i30.ch0
    M.i30.ch2
    i27.ch0
    M.i28.ch0
    M.i28.ch2
    M.i29.ch1
    M.i29.ch2
    M.i31.ch2
  }
}
