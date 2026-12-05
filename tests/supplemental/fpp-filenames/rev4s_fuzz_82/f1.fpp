module M {
struct S1 { f4: I8, f3: [1] U16, f0: I32, f5: U16, f2: [2] U32, f1: I64 } default { f1 = 2, f0 = 0, f4 = 1, f3 = 2 }
}
module M {
constant c2 = 6
}
module M {
dictionary struct S6 { f5: I32, f4: U64, f6: BBS4, f0: I64, f1: U64, f2: I8, f3: U32 }
}
module M {
module N {
constant c7 = 36
}
}
constant Aac8 = [0, 1, 2]
constant c18 = [0, 1, 2]
module K {
port P19(ref a0: I8, a1: M.AaS16, a2: string size 9)
}
module M {
state machine SM21 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  signal s7
  signal s8
  signal s9
  signal s10
  signal s11
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  signal s17
  signal s18
  signal s19
  signal s20
  signal s21
  signal s22
  signal s23
  signal s24
  signal s25
  signal s26
  signal s27
  signal s28
  signal s29
  signal s30
  signal s31
  signal s32
  initial enter S0
  state S0 { on s17 enter S1
    on s24 enter S4
    on s32 enter S0
    on s9 enter S4
    on s25 enter S2
    on s31 enter S0 }
  state S1 { on s0 enter S2
    on s31 enter S2
    on s13 enter S1 }
  state S2 { on s11 enter S3
    on s8 if g1 enter S1
    on s24 enter S2 }
  state S3 { on s19 enter S4
    on s9 enter S1
    on s25 enter S5
    on s10 if g1 enter S4
    on s30 enter S5 }
  state S4 { on s5 enter S5
    on s9 enter S4
    initial enter Sub4
    state Sub4 }
  state S5 { on s23 enter S4
    on s11 if g1 enter S1
    on s15 if g0 enter S5
    on s22 enter S1
    on s2 if g1 enter S3
    on s29 enter S1 }
}
}
module M {
queued component C25 {
  product send port productSendOut
  event port eventOut
  command resp port cmdResponseOut
  param set port prmSetOut
  product request port productRequestOut
  text event port textEventOut
  telemetry port tlmOut
  time get port timeGetOut
  command recv port cmdIn
  product get port productGetOut
  param get port prmGetOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  sync command cmd13(a0: M.N.S11, a1: U32)
  async command cmd19()
  async command NOP
  state machine instance smi0: M.SM21
  product container cont2
  product record rec4: U16
  async command cmd1()
  sync command cmd18()
  async command cmd25(a0: U32)
  async command cmd12()
  product record rec0: K.S12 array
  sync command cmd14()
  state machine instance smi3: M.SM21
  param prm3: I32 default 1
  event ev1(a0: M.BBT5) severity warning low format "e {}"
  async command cmd29(a0: I16)
  product container cont4
  state machine instance smi1: M.SM21
  async command cmd33(a0: K.S12, a1: bool)
  async command cmd22(a0: BBS4, a1: F32)
  async command cmd10()
  sync command cmd3(a0: string size 39, a1: M.N.S11)
  product container cont5
  state machine instance smi4: M.SM21
  telemetry ch1: U8 update on change
  product container cont0
  product record rec5: I32
  guarded command cmd8(a0: M.S6)
  guarded command cmd7(a0: M.E15, a1: F64)
  sync command cmd31(a0: M.E15)
  telemetry ch0: I8
  sync command cmd0(a0: U16, a1: M.T13)
  guarded command cmd27()
  guarded command cmd5(a0: I16)
  sync command cmd16()
  param prm2: I64 default 1
  param prm4: U16 default 1
  internal port ip0()
  async command cmd23(a0: M.T13)
  param prm5: F64 default 1
  product container cont3
  sync command cmd15(a0: M.E15, a1: M.T17)
  async command cmd30()
  param prm0: U8 default 1
  async command cmd24(a0: M.E15)
  event ev4(a0: M.S6) severity warning low format "e {}"
  guarded command cmd32(a0: M.S6, a1: M.N.S11)
  async command cmd28()
  event ev5() severity warning low format "e"
  guarded command cmd4(a0: M.T14, a1: BBS4)
  sync command cmd6(a0: F64, a1: BBS4)
  event ev2() severity activity high format "e"
  product record rec3: I8 array
  product container cont1
  async command cmd21(a0: U64)
  guarded command cmd26(a0: U8)
  product record rec2: M.T13
  state machine instance smi2: M.SM21
  guarded command cmd2(a0: M.T14)
  sync command cmd9()
  async command cmd17()
  event ev3(a0: K.S12) severity diagnostic format "e {}"
  async command cmd11()
  product record rec1: M.S1
  event ev0() severity warning low format "e"
  async command cmd20()
  param prm1: F64 default 1
}
}
module K {
instance i27: C26 base id 0x10000 queue size 10 stack size 1024 priority 5
}
module M {
instance i28: C26 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module M {
instance i32: M.C24 base id 0x60000 queue size 10
}
module K {
instance i33: C26 base id 0x70000 queue size 10 stack size 1024 priority 5
}
module M {
deployment topology Top39 {
  instance M.BBi36
  instance K.i33
  instance M.i29
  instance M.N.i37
  connections G0 {
    M.i29.po0[0] -> K.i33.pi0[2]
    unmatched M.i29.po2 -> M.i29.pi9[0]
    unmatched M.i29.po3[0] -> M.i29.pi7
    M.BBi36.po2 -> M.BBi36.pi0[1]
    K.i33.po2 -> M.i29.pi8
    unmatched K.i33.po4 -> K.i33.pi0
  }
  connections G1 {

  }
  connections G2 {
    M.BBi36.po1[0] -> M.i29.pi9
    unmatched M.BBi36.po3[0] -> M.i29.pi5[1]
    unmatched M.i29.po3 -> M.i29.pi8
  }
  connections G3 {
    M.N.i37.po3 -> M.i29.pi5
    unmatched M.BBi36.po3[1] -> M.i29.pi5[2]
    M.BBi36.po4 -> M.i29.pi8[1]
    M.i29.po4[0] -> K.i33.pi0[0]
  }
  connections G4 {
    M.i29.po3[2] -> M.BBi36.pi0
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      K.i33.ch3
      K.i33.ch1
      M.BBi36.ch8
      K.i33.ch8
      K.i33.ch2
      M.N.i37.ch1
      M.BBi36.ch5
      K.i33.ch6
      K.i33.ch7
      K.i33.ch0
      K.i33.ch4
      K.i33.ch5
      M.BBi36.ch1
      M.i29.ch2
    }
  } omit {
    M.i29.ch3
    M.N.i37.ch3
    M.BBi36.ch2
    M.BBi36.ch0
    M.BBi36.ch7
    M.N.i37.ch2
    M.BBi36.ch6
    M.BBi36.ch3
    M.N.i37.ch0
    M.BBi36.ch4
    M.i29.ch0
    M.i29.ch1
    M.i29.ch4
  }
  telemetry packets PS1 {
    packet Pk0 group 2 {
      K.i33.ch7
      M.BBi36.ch0
      M.BBi36.ch3
    }
    packet Pk1 id 2 group 3 {
      M.BBi36.ch4
      M.i29.ch1
      M.N.i37.ch2
    }
    packet Pk2 group 0 {
      M.N.i37.ch1
      K.i33.ch8
      M.BBi36.ch7
    }
    packet Pk3 group 2 {
      K.i33.ch2
      M.N.i37.ch3
      M.i29.ch2
    }
    packet Pk4 id 8 group 0 {
      M.i29.ch4
      M.BBi36.ch2
      M.i29.ch0
    }
    packet Pk5 group 1 {
      M.BBi36.ch5
      M.BBi36.ch8
      M.i29.ch3
    }
    packet Pk6 id 12 group 3 {
      K.i33.ch6
      M.BBi36.ch1
      K.i33.ch5
    }
    packet Pk7 id 14 group 3 {
      M.N.i37.ch0
      M.BBi36.ch6
      K.i33.ch0
    }
    packet Pk8 group 3 {
      K.i33.ch4
      K.i33.ch1
      K.i33.ch3
      K.i33.ch4
    }
  }
}
}
