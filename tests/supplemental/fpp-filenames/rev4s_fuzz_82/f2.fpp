dictionary array A3 = [4] U32
module M {
constant c10 = [0, 1, 2, 3]
}
module K {
struct S12 { f4: M.S6, f5: I16, f3: U8, f0: I16, f1: F64, f2: BBS4 }
}
module M {
dictionary type T13 = U8
}
module M {
dictionary type T14 = M.N.S11
}
module M {
dictionary enum E15: I32 { K0, K1, K2, K3, K4 }
}
module M {
dictionary struct AaS16 { f4: I16, f5: I8, f3: U64, f0: I32, f1: F32, f2: M.T13, f6: M.S6, f7: K.S12, f8: I32 }
}
module K {
port P20()
}
module M {
passive component C23 {
  product send port productSendOut
  product request port productRequestOut
  sync product recv port productRecvIn
  product get port productGetOut
  event port eventOut
  time get port timeGetOut
  text event port textEventOut
  param set port prmSetOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  param get port prmGetOut
  command recv port cmdIn
  command reg port cmdRegOut
  sync command cmd2(a0: A3, a1: M.E15)
  param prm7: I64 default 1
  param prm2: I32 default 1
  param prm13: I8 default 1
  product container cont0
  param prm14: I64 default 1
  event ev2(a0: M.S1) severity diagnostic format "e {}"
  param prm21: F32 default 1
  param prm11: I8 default 1
  param prm27: U32 default 1
  product container cont1
  product container cont3
  event ev4() severity diagnostic format "e"
  product record rec10: M.S6 array
  sync input port pi5: [6] K.P19
  product record rec5: M.BBT5
  param prm22: F64 default 1
  telemetry ch1: U64
  param prm5: I32 default 1
  product record rec7: A3
  event ev1() severity activity high format "e"
  product record rec1: M.T13 array
  output port po0: [2] K.P19
  param prm18: I32 default 1
  event ev0(a0: string size 31) severity diagnostic format "e {}"
  sync input port pi1: [3] K.P20
  param prm6: I64 default 1
  product container cont4
  output port po4: [3] K.P20
  sync command cmd4(a0: bool, a1: M.N.S11)
  guarded command cmd1()
  param prm3: U16 default 1
  param prm16: U8 default 1
  product record rec6: M.N.S11 array
  param prm28: U8 default 1
  product record rec0: BBS4 array
  product container cont5
  param prm9: U8 default 1
  param prm10: U32 default 1
  param prm23: U16 default 1
  event ev3() severity warning low format "e"
  product record rec11: A3
  param prm0: F64 default 1
  param prm1: I32 default 1
  param prm26: I8 default 1
  param prm15: U64 default 1
  sync command cmd0(a0: M.N.S11)
  param prm32: U8 default 1
  event ev6(a0: M.T13, a1: BBS4) severity warning low format "e {} {}"
  param prm30: F64 default 1
  param prm19: F64 default 1
  output port po2: [3] K.P19
  param prm31: I32 default 1
  guarded input port pi3: K.P19
  param prm24: U32 default 1
  param prm17: I64 default 1
  product record rec4: M.T14
  guarded command cmd3()
  param prm8: U32 default 1
  product record rec9: A3
  product container cont2
  param prm20: I64 default 1
  event ev5(a0: M.T17, a1: I64) severity warning low format "e {} {}"
  param prm4: I64 default 1
  param prm29: I64 default 1
  guarded command cmd5()
  telemetry ch0: M.E15 update on change
  product record rec2: M.BBT5
  product record rec3: I8
  param prm12: I32 default 1
  param prm25: I8 default 1
  product record rec8: BBS4
}
}
active component C26 {
  text event port textEventOut
  sync product recv port productRecvIn
  param get port prmGetOut
  time get port timeGetOut
  product send port productSendOut
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  product request port productRequestOut
  event port eventOut
  product get port productGetOut
  telemetry port tlmOut
  param set port prmSetOut
  async input port pi0: [3] K.P20
  output port po1: K.P20
  output port po2: K.P20
  output port po3: [2] K.P19
  output port po4: [2] K.P20
  telemetry ch0: M.S6 id 0x0
  telemetry ch1: U32 id 0x3
  telemetry ch2: U8 update on change
  telemetry ch3: I8 id 0x9
  telemetry ch4: M.S1 id 0xC
  telemetry ch5: U8 update on change
  telemetry ch6: U16
  telemetry ch7: F64 id 0x15
  telemetry ch8: M.T14 update on change
  event ev0(a0: M.BBT5, a1: I16) severity warning low format "e {} {}"
  event ev1() severity activity high format "e"
  sync command cmd0(a0: U64, a1: M.BBT5)
  guarded command cmd1(a0: M.N.S11)
  async command cmd2(a0: M.T13, a1: I64)
  guarded command cmd3(a0: bool, a1: A3)
  sync command cmd4(a0: F32)
  async command cmd5(a0: I8, a1: M.T13)
  param prm0: U16 default 1 id 0x0
  param prm1: U16 default 1
  param prm2: U16 default 1 id 0x6
  param prm3: I8 default 1
  param prm4: U16 default 1 id 0xC
  param prm5: U8 default 1 id 0xF
  param prm6: I16 default 1
  param prm7: F64 default 1 id 0x15
  param prm8: U8 default 1
  param prm9: U32 default 1 id 0x1B
  param prm10: F64 default 1
  param prm11: F32 default 1
  product record rec0: M.AaS16
  product record rec1: M.T13 array id 0x3
  product record rec2: U32 array
  product record rec3: M.S1 id 0x9
  product record rec4: M.BBT5 id 0xC
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  internal port ip0(a0: I64, a1: I16)
  internal port ip1()
  internal port ip2(a0: I8, a1: M.T14)
  internal port ip3()
  internal port ip4(a0: I32)
  state machine instance smi0: M.SM21
  state machine instance smi1: M.SM21
  state machine instance smi2: M.SM21
  state machine instance smi3: M.SM21
  state machine instance smi4: M.SM21
}
module M {
instance i29: M.N.C22 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module K {
instance i35: M.N.C22 base id 0x90000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i37: M.C24 base id 0xB0000 queue size 10
}
}
module K {
topology BBTop40 {
  instance Aai30
  instance M.Aai38
  instance i34
  instance K.i33
  instance M.N.i37
  instance M.i31
  connections G0 {
    M.Aai38.po1[0] -> M.i31.pi0
  }
}
}
deployment topology Top41 {
  instance K.i33
  import K.BBTop40
  connections G0 {
    K.i33.po1 -> K.i33.pi0[0]
    K.i33.po2 -> K.i33.pi0
    K.i33.po4 -> K.i33.pi0
  }
  connections G1 {

  }
  telemetry packets PS0 {
    packet Pk0 group 1 {
      M.i31.ch3
      K.i33.ch8
      i34.ch1
      K.i33.ch6
      Aai30.ch0
      M.N.i37.ch1
    }
    packet Pk1 group 1 {
      M.i31.ch2
      M.Aai38.ch1
      K.i33.ch7
      K.i33.ch0
      M.i31.ch4
      M.Aai38.ch2
    }
    packet Pk2 group 3 {
      M.Aai38.ch0
      M.i31.ch8
      M.Aai38.ch5
      M.i31.ch6
      M.i31.ch7
      M.Aai38.ch7
    }
    packet Pk3 group 3 {
      Aai30.ch1
      M.i31.ch1
      M.i31.ch0
      K.i33.ch3
      M.Aai38.ch8
    }
  } omit {
    i34.ch0
    M.N.i37.ch0
    K.i33.ch5
    M.Aai38.ch3
    K.i33.ch2
    M.Aai38.ch4
    K.i33.ch1
    M.i31.ch5
    K.i33.ch4
    M.N.i37.ch2
    M.N.i37.ch3
    M.Aai38.ch6
  }
}
