module M {
module N {
dictionary struct S2 { f0: U8, f8: U32, f3: M.BBS1, f4: M.BBS1, f5: M.BBS1, f1: I32, f2: I8, f6: U8, f7: I64 }
}
}
module K {
dictionary enum E3: I32 { K0, K1, K2, K3, K4 }
}
module M {
dictionary constant c5 = 42
}
module M {
dictionary array BBA7 = [5] M.E4
}
module M {
module N {
dictionary enum E8 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
}
module M {
dictionary struct S9 { f2: I64, f0: U32, f1: F64 }
}
module M {
dictionary constant c11 = 88
}
constant c13 = { m1 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m6 = true, m8 = 1, m3 = [1,2], m2 = [1,2], m5 = true, m4 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m0 = [1,2], m7 = [1,2] }
module K {
array A14 = [3] M.E4
}
module M {
module N {
struct S15 { f8: I16, f3: [3] F32, f6: M.S9, f0: K.T10, f5: U32, f7: U16, f4: I8, f2: U16, f1: I8 }
}
}
module M {
dictionary struct S16 { f7: I16, f4: I8, f3: I16, f2: U16, f8: M.S12, f5: I64, f0: I64, f1: [3] U64, f6: M.BBA7 }
}
dictionary type T19 = F64
module M {
port P23(a0: U64)
}
module M {
active component C27 {
  telemetry port tlmOut
  command reg port cmdRegOut
  event port eventOut
  param set port prmSetOut
  time get port timeGetOut
  command recv port cmdIn
  product send port productSendOut
  sync product recv port productRecvIn
  text event port textEventOut
  product request port productRequestOut
  product get port productGetOut
  command resp port cmdResponseOut
  param get port prmGetOut
  sync command cmd3(a0: M.N.E8, a1: I32)
  async command cmd0(a0: bool)
  async command cmd6(a0: U8)
  async command cmd8(a0: T19, a1: bool)
  product container cont5
  product record rec0: I64
  event ev15() severity activity high format "e"
  product container cont1
  product record rec5: M.S9 array
  event ev9(a0: U16, a1: M.S18) severity activity high format "e {} {}"
  product record rec6: M.S16 array
  param prm4: I32 default 1
  async command cmd10()
  guarded command cmd13()
  event ev3() severity diagnostic format "e"
  event ev14(a0: M.S16) severity activity high format "e {}"
  output port po4: [3] M.N.P21
  product container cont7
  event ev6() severity warning low format "e"
  product record rec3: string array
  telemetry ch0: M.E17 update on change
  sync command cmd11()
  product container cont6
  param prm7: I16 default 1
  product record rec1: U8
  guarded input port pi3: [3] M.P22
  param prm1: U64 default 1
  event ev13(a0: M.N.S2) severity diagnostic format "e {}"
  async command cmd16(a0: U32)
  param prm5: I16 default 1
  event ev10(a0: I16, a1: I8) severity warning low format "e {} {}"
  event ev8(a0: M.S18, a1: F32) severity warning low format "e {} {}"
  async command cmd9()
  event ev1(a0: K.E3) severity activity high format "e {}"
  guarded input port pi0: [3] M.P22
  sync input port pi1: M.N.P21
  async command cmd1()
  telemetry ch1: I8 update on change
  param prm0: F32 default 1
  async command cmd5()
  param prm2: U16 default 1
  event ev16() severity warning low format "e"
  product record rec4: I16
  product container cont0
  param prm8: I8 default 1
  product container cont3
  sync command cmd2(a0: U32, a1: U8)
  event ev12(a0: I64, a1: F64) severity warning low format "e {} {}"
  product record rec2: M.S18
  product record rec8: U32
  event ev11() severity warning low format "e"
  product container cont4
  event ev5(a0: M.E4) severity warning low format "e {}"
  async input port pi2: M.N.P21
  event ev4(a0: string, a1: I16) severity diagnostic format "e {} {}"
  event ev0(a0: I64) severity diagnostic format "e {}"
  async command cmd14(a0: I32)
  import If25
  product record rec7: U32 array
  event ev7() severity warning low format "e"
  product container cont2
  product container cont8
  guarded command cmd15(a0: M.S12, a1: M.N.S15)
  async command cmd4(a0: I64)
  param prm3: I8 default 1
  event ev2() severity diagnostic format "e"
  param prm6: U8 default 1
  sync command cmd12(a0: U32, a1: M.N.E8)
  async command cmd7()
}
}
module M {
topology Top30 {
  instance M.N.i28
}
}
module M {
topology Top31 {
  import M.Top30
  instance M.N.i28
  connections G0 {
    M.N.i28.po4[0] -> M.N.i28.pi1
    M.N.i28.x0o6[0] -> M.N.i28.x0i5
  }
  connections G1 {
    M.N.i28.x0o4 -> M.N.i28.pi1
    M.N.i28.x0o3[0] -> M.N.i28.x0i8
    M.N.i28.x0o1 -> M.N.i28.pi2[0]
    M.N.i28.x0o3 -> M.N.i28.x0i8
    M.N.i28.x0o6 -> M.N.i28.x0i5
  }
  connections G2 {
    M.N.i28.po4[1] -> M.N.i28.pi1
  }
  connections G3 {
    M.N.i28.x0o3 -> M.N.i28.pi3
  }
  connections G4 {
    M.N.i28.po4[2] -> M.N.i28.pi1
  }
}
}
module K {
deployment topology Top32 {
  instance M.N.i28
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.N.i28.ch1
    }
    packet Pk1 id 2 group 3 {
      
    }
    packet Pk2 id 4 group 2 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 id 8 group 3 {
      
    }
    packet Pk5 id 10 group 3 {
      
    }
  } omit {
    M.N.i28.ch0
  }
  telemetry packets PS1 {
    packet Pk0 group 2 {
      
    }
    packet Pk1 id 2 group 3 {
      
    }
    packet Pk2 group 1 {
      
    }
    packet Pk3 id 6 group 1 {
      
    }
    packet Pk4 id 8 group 1 {
      
    }
    packet Pk5 group 0 {
      
    }
    packet Pk6 id 12 group 2 {
      
    }
    packet Pk7 group 0 {
      
    }
    packet Pk8 id 16 group 2 {
      
    }
  } omit {
    M.N.i28.ch1
    M.N.i28.ch0
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 3 {
      M.N.i28.ch0
    }
    packet Pk1 group 0 {
      M.N.i28.ch0
    }
    packet Pk2 id 4 group 0 {
      
    }
    packet Pk3 group 2 {
      
    }
    packet Pk4 id 8 group 0 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 group 2 {
      
    }
    packet Pk7 id 14 group 2 {
      
    }
    packet Pk8 group 2 {
      
    }
  } omit {
    M.N.i28.ch1
  }
  telemetry packets PS3 {
    packet Pk0 group 1 {
      M.N.i28.ch0
      M.N.i28.ch0
    }
    packet Pk1 group 2 {
      M.N.i28.ch1
    }
    packet Pk2 id 4 group 2 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 group 2 {
      
    }
    packet Pk5 id 10 group 0 {
      
    }
    packet Pk6 id 12 group 1 {
      
    }
  }
  telemetry packets PS4 {
    packet Pk0 group 3 {
      M.N.i28.ch1
    }
    packet Pk1 group 1 {
      
    }
    packet Pk2 id 4 group 2 {
      
    }
    packet Pk3 id 6 group 1 {
      
    }
    packet Pk4 group 0 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 id 12 group 1 {
      M.N.i28.ch1
    }
    packet Pk7 group 0 {
      
    }
    packet Pk8 group 2 {
      
    }
  } omit {
    M.N.i28.ch0
  }
}
}
deployment topology Top33 {
  import M.Top31
  instance M.N.i28
  connections G0 {
    M.N.i28.x0o6 -> M.N.i28.x0i5[1]
    M.N.i28.x0o1 -> M.N.i28.pi1[0]
    M.N.i28.x0o3[0] -> M.N.i28.pi0
    M.N.i28.po4 -> M.N.i28.pi1[0]
    M.N.i28.x0o3 -> M.N.i28.pi3
    M.N.i28.po4[1] -> M.N.i28.pi2
    M.N.i28.x0o3 -> M.N.i28.pi3
    M.N.i28.x0o6[1] -> M.N.i28.x0i2[1]
    M.N.i28.x0o4 -> M.N.i28.pi1[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      
    }
    packet Pk1 group 2 {
      
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 group 3 {
      
    }
  } omit {
    M.N.i28.ch0
    M.N.i28.ch1
  }
}
module M {
topology Top34 {
  instance M.N.i28
  import M.Top31
  import M.Top30
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { M.N.i28 }
  command connections instance Fx.cmdDisp
  connections G0 {
    M.N.i28.x0o4 -> M.N.i28.pi1
    M.N.i28.x0o6 -> M.N.i28.x0i2[3]
    M.N.i28.x0o3[0] -> M.N.i28.pi0[0]
    M.N.i28.x0o3[1] -> M.N.i28.pi0
  }
}
}
