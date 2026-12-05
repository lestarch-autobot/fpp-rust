queued component C36 {
  command reg port cmdRegOut
  product send port productSendOut
  product request port productRequestOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  event port eventOut
  param get port prmGetOut
  command recv port cmdIn
  sync product recv port productRecvIn
  param set port prmSetOut
  text event port textEventOut
  product get port productGetOut
  time get port timeGetOut
  async input port pi0: [1] P27
  output port po1: [3] M.P26
  output port po2: M.P26
  guarded input port pi3: [2] P27
  output port po4: [1] P24
  telemetry ch0: U64 id 0x0 update on change
  telemetry ch1: U64 id 0x3 update on change
  telemetry ch2: F32 id 0x6 update on change
  telemetry ch3: T5 id 0x9 update on change
  telemetry ch4: F32 id 0xC update on change
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1(a0: I32, a1: string size 10) severity activity high format "e {} {}"
  event ev2(a0: I64) severity warning low format "e {}"
  event ev3() severity warning low id 0x9 format "e"
  event ev4(a0: U32) severity warning low id 0xC format "e {}"
  guarded command cmd0(a0: F32)
  sync command cmd1(a0: M.N.T13)
  async command cmd2(a0: I64, a1: M.T17)
  guarded command cmd3(a0: bool)
  guarded command cmd4(a0: M.N.E15)
  param prm0: U32 default 1 id 0x0
  param prm1: U64 default 1
  param prm2: U16 default 1
  param prm3: I64 default 1 id 0x9
  param prm4: I16 default 1
  product record rec0: I32 array id 0x0
  product record rec1: F32 id 0x3
  product record rec2: M.BBS3 id 0x6
  product record rec3: M.N.S23 array id 0x9
  product record rec4: M.A8 id 0xC
  product record rec5: M.S22
  product record rec6: M.BBS14 id 0x12
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  state machine instance smi0: M.SM29
  state machine instance smi1: M.SM29
  state machine instance smi2: M.N.SM30
  state machine instance smi3: M.SM29
  state machine instance smi4: M.SM29
}
module M {
module N {
passive component C37 {
  event port eventOut
  param get port prmGetOut
  command reg port cmdRegOut
  command recv port cmdIn
  time get port timeGetOut
  telemetry port tlmOut
  product send port productSendOut
  product request port productRequestOut
  text event port textEventOut
  sync product recv port productRecvIn
  product get port productGetOut
  param set port prmSetOut
  command resp port cmdResponseOut
  telemetry ch0: S12
  telemetry ch1: U16 id 0x3
  telemetry ch2: U32 update on change
  event ev0(a0: U32, a1: U16) severity activity high format "e {} {}"
  event ev1() severity activity high id 0x3 format "e"
  event ev2() severity warning low id 0x6 format "e"
  event ev3() severity diagnostic format "e"
  event ev4() severity diagnostic format "e"
  event ev5(a0: U16) severity diagnostic id 0xF format "e {}"
  event ev6() severity warning low format "e"
  event ev7(a0: U16) severity diagnostic id 0x15 format "e {}"
  event ev8() severity diagnostic id 0x18 format "e"
  event ev9() severity warning low format "e"
  event ev10(a0: U32, a1: S12) severity warning low id 0x1E format "e {} {}"
  event ev11() severity diagnostic format "e"
  event ev12() severity activity high format "e"
  event ev13(a0: M.N.A20, a1: I8) severity activity high format "e {} {}"
  event ev14(a0: F32, a1: F64) severity warning low id 0x2A format "e {} {}"
  event ev15(a0: M.S2, a1: M.BBS3) severity warning low id 0x2D format "e {} {}"
  event ev16(a0: M.A6) severity diagnostic format "e {}"
  event ev17(a0: F64) severity warning low format "e {}"
  event ev18(a0: U32, a1: M.S22) severity activity high format "e {} {}"
  event ev19() severity activity high format "e"
  event ev20() severity activity high format "e"
  event ev21(a0: I8, a1: string) severity warning low id 0x3F format "e {} {}"
  event ev22(a0: bool) severity activity high format "e {}"
  event ev23() severity activity high id 0x45 format "e"
  event ev24() severity warning low id 0x48 format "e"
  event ev25() severity activity high id 0x4B format "e"
  event ev26(a0: M.S2) severity warning low id 0x4E format "e {}"
  event ev27(a0: S12) severity activity high format "e {}"
  event ev28(a0: U8, a1: bool) severity warning low id 0x54 format "e {} {}"
  event ev29(a0: M.N.T4, a1: M.S22) severity activity high format "e {} {}"
  event ev30(a0: U64) severity warning low format "e {}"
  event ev31(a0: F32, a1: M.S2) severity activity high format "e {} {}"
  event ev32(a0: F64, a1: I16) severity warning low format "e {} {}"
  guarded command cmd0()
  guarded command cmd1()
  param prm0: F32 default 1
  param prm1: U32 default 1
  param prm2: I8 default 1
  param prm3: F32 default 1
  param prm4: U64 default 1 id 0xC
  product record rec0: U8
  product container cont0
}
}
}
module M {
constant c19 = M.N.E15.K2
}
module M {
struct BBS3 { f1: U16, f2: I32, f0: U64 }
}
module K {
deployment topology Top52 {
  instance M.i46
  instance K.i39
  instance M.i47
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i46.ch2
    }
    packet Pk1 group 2 {
      M.i46.ch0
    }
    packet Pk2 id 4 group 3 {
      M.i46.ch3
      M.i46.ch3
    }
    packet Pk3 id 6 group 1 {
      M.i47.ch2
    }
    packet Pk4 id 8 group 3 {
      K.i39.ch2
    }
    packet Pk5 id 10 group 2 {
      M.i47.ch3
    }
    packet Pk6 id 12 group 0 {
      M.i46.ch1
    }
    packet Pk7 group 0 {
      M.i47.ch1
    }
    packet Pk8 id 16 group 3 {
      K.i39.ch0
    }
    packet Pk9 group 2 {
      M.i47.ch4
    }
    packet Pk10 id 20 group 0 {
      M.i46.ch4
    }
    packet Pk11 id 22 group 3 {
      K.i39.ch1
    }
    packet Pk12 group 3 {
      M.i47.ch0
    }
    packet Pk13 id 26 group 2 {
      K.i39.ch3
    }
    packet Pk14 group 1 {
      
    }
    packet Pk15 id 30 group 0 {
      
    }
    packet Pk16 group 0 {
      
    }
    packet Pk17 group 2 {
      
    }
    packet Pk18 id 36 group 1 {
      
    }
    packet Pk19 group 0 {
      
    }
    packet Pk20 group 1 {
      
    }
    packet Pk21 group 0 {
      
    }
    packet Pk22 id 44 group 0 {
      
    }
    packet Pk23 id 46 group 1 {
      
    }
    packet Pk24 group 0 {
      
    }
    packet Pk25 group 1 {
      
    }
    packet Pk26 group 2 {
      
    }
    packet Pk27 id 54 group 1 {
      
    }
    packet Pk28 group 1 {
      
    }
    packet Pk29 id 58 group 2 {
      
    }
    packet Pk30 id 60 group 0 {
      
    }
    packet Pk31 group 3 {
      
    }
    packet Pk32 id 64 group 0 {
      
    }
    packet Pk33 id 66 group 2 {
      
    }
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      M.i46.ch0
      K.i39.ch0
    }
    packet Pk1 id 2 group 1 {
      M.i47.ch0
      M.i47.ch2
    }
    packet Pk2 group 3 {
      M.i47.ch3
      M.i47.ch1
      M.i47.ch3
    }
    packet Pk3 id 6 group 3 {
      K.i39.ch2
      M.i46.ch1
    }
    packet Pk4 id 8 group 0 {
      M.i46.ch2
    }
  } omit {
    M.i46.ch4
    K.i39.ch1
    M.i46.ch3
    M.i47.ch4
    K.i39.ch3
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 0 {
      M.i47.ch2
    }
    packet Pk1 group 0 {
      M.i46.ch2
    }
    packet Pk2 group 0 {
      M.i47.ch3
    }
    packet Pk3 id 6 group 1 {
      K.i39.ch1
    }
    packet Pk4 group 2 {
      M.i47.ch0
    }
    packet Pk5 id 10 group 0 {
      M.i46.ch1
    }
    packet Pk6 id 12 group 1 {
      
    }
    packet Pk7 id 14 group 0 {
      
    }
    packet Pk8 id 16 group 3 {
      
    }
    packet Pk9 group 3 {
      
    }
    packet Pk10 id 20 group 2 {
      
    }
    packet Pk11 group 1 {
      
    }
  } omit {
    M.i46.ch3
    K.i39.ch2
    M.i47.ch4
    K.i39.ch3
    M.i46.ch0
    M.i46.ch4
    K.i39.ch0
    M.i47.ch1
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 0 {
      M.i47.ch2
      M.i47.ch3
      M.i47.ch2
    }
    packet Pk1 group 0 {
      K.i39.ch1
      K.i39.ch0
    }
    packet Pk2 group 0 {
      M.i46.ch0
      M.i47.ch4
    }
    packet Pk3 id 6 group 2 {
      K.i39.ch2
      K.i39.ch3
    }
    packet Pk4 group 3 {
      M.i46.ch4
      M.i47.ch1
    }
  } omit {
    M.i46.ch2
    M.i47.ch0
    M.i46.ch1
    M.i46.ch3
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 2 {
      K.i39.ch3
      M.i46.ch1
    }
    packet Pk1 group 1 {
      M.i46.ch2
      K.i39.ch1
    }
    packet Pk2 group 2 {
      M.i47.ch0
      K.i39.ch0
    }
    packet Pk3 group 3 {
      M.i47.ch4
      K.i39.ch2
      M.i47.ch4
    }
    packet Pk4 id 8 group 2 {
      M.i47.ch3
    }
    packet Pk5 id 10 group 2 {
      M.i46.ch3
    }
    packet Pk6 id 12 group 0 {
      M.i46.ch4
    }
    packet Pk7 group 3 {
      M.i47.ch1
    }
    packet Pk8 group 3 {
      M.i47.ch2
    }
  } omit {
    M.i46.ch0
  }
}
}
module M {
type T1 = I8
}
module M {
deployment topology Top54 {
  instance M.i42
  instance M.i50
  instance M.i47
  instance i45
  instance M.i40
  instance M.i41
  connections G0 {
    M.i40.po2 -> i45.pi20[0]
    M.i42.po1 -> i45.pi31[0]
    M.i47.po1 -> M.i42.x0i1
    M.i40.po1[0] -> M.i42.x0i1[0]
    i45.po22 -> M.i42.x0i3
    M.i42.x0o6[0] -> M.i42.x0i3[0]
    M.i42.x0o7 -> i45.pi6
    M.i47.po4 -> M.i42.x0i3
    M.i40.po1[1] -> M.i42.x0i2
    M.i42.x0o6[1] -> M.i42.x0i3
    M.i41.po2 -> i45.pi31
    M.i47.po2[0] -> i45.pi5
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i47.ch2
    }
    packet Pk1 group 1 {
      M.i47.ch3
      M.i47.ch3
    }
    packet Pk2 group 2 {
      M.i47.ch4
    }
    packet Pk3 id 6 group 3 {
      i45.ch3
    }
    packet Pk4 group 3 {
      i45.ch2
    }
    packet Pk5 id 10 group 0 {
      M.i40.ch3
    }
    packet Pk6 group 2 {
      M.i40.ch4
    }
    packet Pk7 id 14 group 1 {
      M.i40.ch2
    }
    packet Pk8 id 16 group 0 {
      
    }
    packet Pk9 group 1 {
      
    }
    packet Pk10 group 0 {
      
    }
    packet Pk11 id 22 group 2 {
      
    }
    packet Pk12 group 3 {
      
    }
    packet Pk13 id 26 group 0 {
      
    }
    packet Pk14 group 0 {
      
    }
    packet Pk15 id 30 group 2 {
      
    }
    packet Pk16 id 32 group 2 {
      
    }
    packet Pk17 id 34 group 0 {
      
    }
    packet Pk18 id 36 group 2 {
      
    }
    packet Pk19 id 38 group 1 {
      
    }
    packet Pk20 id 40 group 1 {
      
    }
    packet Pk21 id 42 group 2 {
      
    }
    packet Pk22 id 44 group 1 {
      i45.ch2
    }
    packet Pk23 id 46 group 2 {
      
    }
    packet Pk24 group 3 {
      
    }
    packet Pk25 group 3 {
      
    }
    packet Pk26 id 52 group 2 {
      i45.ch3
    }
    packet Pk27 id 54 group 1 {
      M.i47.ch2
    }
    packet Pk28 group 3 {
      
    }
    packet Pk29 id 58 group 1 {
      M.i40.ch4
    }
    packet Pk30 group 2 {
      
    }
    packet Pk31 id 62 group 1 {
      
    }
    packet Pk32 id 64 group 2 {
      
    }
  } omit {
    i45.ch4
    M.i40.ch1
    M.i50.ch3
    i45.ch1
    M.i40.ch0
    M.i50.ch2
    M.i47.ch0
    M.i41.ch0
    i45.ch0
    M.i50.ch0
    M.i41.ch2
    M.i50.ch1
    M.i41.ch1
    M.i41.ch3
    M.i47.ch1
  }
}
}
module K {
constant c16 = { m4 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m0 = true, m2 = 2.5, m3 = "s", m1 = 2.5 }
}
module M {
module N {
instance i49: K.C35 base id 0xB0000 queue size 10
}
}
