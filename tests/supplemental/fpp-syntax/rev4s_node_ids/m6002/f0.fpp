module M {
module N {
deployment topology Top13 {
  instance K.i12
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog { K.i12 }
  time connections instance Fx.timeSrc { K.i12 }
  telemetry connections instance Fx.tlmDb
  param connections instance Fx.prmDb
  text event connections instance Fx.txtLog
  command connections instance Fx.cmdDisp
  connections G0 {
    K.i12.x0o1 -> K.i12.x0i0[0]
  }
  connections G1 {
    K.i12.x0o3 -> K.i12.x0i2
    K.i12.po0 -> K.i12.x0i2
    K.i12.po0[1] -> K.i12.x0i2
    K.i12.x0o3 -> K.i12.x0i5
    K.i12.po0 -> K.i12.x0i5
    K.i12.po0 -> K.i12.x0i2[1]
    K.i12.po0 -> K.i12.x0i2
    K.i12.x0o3[2] -> K.i12.x0i2
    K.i12.x0o3 -> K.i12.x0i2
    K.i12.x0o3 -> K.i12.x0i2
    K.i12.x0o3[5] -> K.i12.x0i2
    K.i12.po1 -> K.i12.x0i5[0]
    K.i12.po0[5] -> K.i12.x0i2
    K.i12.po1 -> K.i12.x0i2[1]
    K.i12.po1 -> K.i12.x0i5
    K.i12.po1 -> K.i12.x0i2
  }
  connections G2 {

  }
  connections G3 {
    K.i12.po1 -> K.i12.x0i5
  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      K.i12.ch1
    }
    packet Pk1 id 2 group 2 {
      K.i12.ch1
    }
    packet Pk2 id 4 group 3 {
      
    }
    packet Pk3 group 1 {
      K.i12.ch1
    }
    packet Pk4 group 2 {
      
    }
    packet Pk5 group 1 {
      
    }
  } omit {
    K.i12.ch0
    K.i12.ch1
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      K.i12.ch0
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 id 4 group 1 {
      
    }
    packet Pk3 group 2 {
      
    }
  } omit {
    K.i12.ch1
    K.i12.ch0
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 1 {
      
    }
    packet Pk1 id 2 group 1 {
      
    }
    packet Pk2 id 4 group 2 {
      
    }
    packet Pk3 group 2 {
      
    }
    packet Pk4 id 8 group 0 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
  } omit {
    K.i12.ch1
  }
  telemetry packets PS3 {
    packet Pk0 group 0 {
      K.i12.ch1
    }
    packet Pk1 id 2 group 1 {
      
    }
    packet Pk2 id 4 group 0 {
      
    }
    packet Pk3 id 6 group 0 {
      
    }
    packet Pk4 group 3 {
      
    }
    packet Pk5 group 2 {
      
    }
  } omit {
    K.i12.ch0
    K.i12.ch1
  }
  telemetry packets PS4 {
    packet Pk0 group 0 {
      K.i12.ch0
    }
    packet Pk1 id 2 group 2 {
      K.i12.ch1
    }
    packet Pk2 group 3 {
      
    }
    packet Pk3 id 6 group 3 {
      
    }
    packet Pk4 group 2 {
      
    }
    packet Pk5 id 10 group 2 {
      
    }
  } omit {
    K.i12.ch0
  }
}
}
}
module M {
deployment topology Top17 {
  instance K.i12
}
}
module M {
interface If10 {
  output port x1o0: [1] M.P7
  guarded input port x1i1: [3] M.P7
  output port x1o2: [2] M.P8
  sync input port x1i3: M.P8
  sync input port x1i4: [3] M.P8
  guarded input port x1i5: M.P8
  import K.If9
}
}
module M {
module N {
struct AaS3 { f2: I8, f1: I64, f0: U64 }
}
}
module M {
dictionary constant c4 = 27
}
module M {
port P8(a0: E5, a1: S1, a2: string size 2)
}
module M {
module N {
topology AaTop14 {
  instance K.i12
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    K.i12.po1 -> K.i12.x0i5[0]
    K.i12.po0[0] -> K.i12.x0i2[5]
    K.i12.x0o3[0] -> K.i12.x0i5
    K.i12.po0[1] -> K.i12.x0i2
    K.i12.x0o3 -> K.i12.x0i2[3]
    K.i12.x0o3 -> K.i12.x0i5
    K.i12.po1 -> K.i12.x0i5[0]
    K.i12.x0o1 -> K.i12.x0i4[0]
    K.i12.po0 -> K.i12.x0i5[0]
    K.i12.po1 -> K.i12.x0i2
    K.i12.po0 -> K.i12.x0i5
    K.i12.po0[4] -> K.i12.x0i5[0]
    K.i12.x0o3[3] -> K.i12.x0i5
    K.i12.po0 -> K.i12.x0i2
    K.i12.x0o3[4] -> K.i12.x0i5[0]
    K.i12.po1 -> K.i12.x0i2[4]
    K.i12.x0o3[5] -> K.i12.x0i5
    K.i12.po1[4] -> K.i12.x0i5[0]
    K.i12.po1[5] -> K.i12.x0i2
  }
  connections G1 {

  }
}
}
}
constant c2 = 7
module K {
deployment topology Top16 {
  instance K.i12
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    K.i12.x0o3 -> K.i12.x0i2[1]
    K.i12.po0 -> K.i12.x0i2
    K.i12.po0[1] -> K.i12.x0i2
  }
  connections G1 {
    K.i12.x0o1[0] -> K.i12.x0i4[0]
    K.i12.x0o3 -> K.i12.x0i5
    K.i12.po0 -> K.i12.x0i2
    K.i12.po1 -> K.i12.x0i5
    K.i12.x0o3[2] -> K.i12.x0i5
    K.i12.po0 -> K.i12.x0i5[0]
  }
  connections G2 {
    K.i12.x0o3 -> K.i12.x0i5
    K.i12.po1[1] -> K.i12.x0i2
    K.i12.po1[2] -> K.i12.x0i5[0]
    K.i12.po1 -> K.i12.x0i2
  }
  connections G3 {
    K.i12.x0o3[4] -> K.i12.x0i5[0]
    K.i12.po1[4] -> K.i12.x0i5[0]
    K.i12.po1[5] -> K.i12.x0i5[0]
    K.i12.x0o3 -> K.i12.x0i2
    K.i12.po0 -> K.i12.x0i2
  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      K.i12.ch1
    }
    packet Pk1 group 1 {
      
    }
  } omit {
    K.i12.ch0
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      K.i12.ch1
    }
    packet Pk1 id 2 group 2 {
      K.i12.ch0
    }
    packet Pk2 id 4 group 0 {
      
    }
  } omit {
    
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 0 {
      K.i12.ch1
    }
    packet Pk1 id 2 group 1 {
      
    }
    packet Pk2 group 1 {
      
    }
    packet Pk3 id 6 group 0 {
      
    }
    packet Pk4 group 0 {
      
    }
    packet Pk5 id 10 group 3 {
      
    }
    packet Pk6 id 12 group 2 {
      
    }
    packet Pk7 id 14 group 2 {
      
    }
    packet Pk8 id 16 group 1 {
      
    }
    packet Pk9 group 0 {
      
    }
    packet Pk10 id 20 group 0 {
      
    }
    packet Pk11 group 2 {
      
    }
  } omit {
    K.i12.ch0
  }
  telemetry packets PS3 {
    packet Pk0 group 0 {
      K.i12.ch1
    }
    packet Pk1 id 2 group 0 {
      K.i12.ch0
      K.i12.ch0
    }
    packet Pk2 group 1 {
      
    }
    packet Pk3 group 0 {
      
    }
  } omit {
    
  }
  telemetry packets PS4 {
    packet Pk0 group 2 {
      K.i12.ch0
    }
    packet Pk1 id 2 group 2 {
      K.i12.ch1
      K.i12.ch1
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 group 3 {
      
    }
    packet Pk4 id 8 group 2 {
      K.i12.ch0
    }
    packet Pk5 id 10 group 0 {
      
    }
  } omit {
    
  }
}
}
module K {
queued component C11 {
  command resp port cmdResponseOut
  param set port prmSetOut
  param get port prmGetOut
  time get port timeGetOut
  product send port productSendOut
  event port eventOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  command recv port cmdIn
  product get port productGetOut
  product request port productRequestOut
  text event port textEventOut
  output port po0: [6] M.P7
  output port po1: [6] M.P7
  import K.If9
  async command NOP
  telemetry ch0: F32 update on change
  telemetry ch1: E5 id 0x3
  event ev0() severity warning low format "e"
  event ev1() severity warning low id 0x3 format "e"
  event ev2(a0: M.T6) severity activity high format "e {}"
  event ev3(a0: M.T6, a1: M.T6) severity activity high format "e {} {}"
  event ev4(a0: S1) severity diagnostic format "e {}"
  sync command cmd0(a0: M.T6)
  sync command cmd1(a0: E5, a1: F64)
  async command cmd2()
  guarded command cmd3(a0: M.N.AaS3)
  async command cmd4(a0: M.T6, a1: E5)
  sync command cmd5(a0: bool)
  async command cmd6(a0: S1, a1: string)
  guarded command cmd7(a0: I32)
  async command cmd8(a0: I32)
  param prm0: U64 default 1
  param prm1: I8 default 1 id 0x3
  param prm2: F64 default 1
  param prm3: U16 default 1 id 0x9
  param prm4: I64 default 1
  param prm5: I64 default 1 id 0xF
  product record rec0: S1 id 0x0
  product record rec1: M.N.AaS3 array
  product record rec2: S1 array id 0x6
  product record rec3: M.N.AaS3 id 0x9
  product record rec4: M.N.AaS3 id 0xC
  product container cont0 id 0x0
  product container cont1 id 0x3
  internal port ip0()
  internal port ip1(a0: U8)
  internal port ip2()
  internal port ip3(a0: E5)
  internal port ip4()
}
}
module K {
struct S1 { f3: I32, f1: U16, f0: U16, f4: I16, f2: U32, f5: I32 }
}
dictionary enum E5: I32 { K0, K1, K2, K3, K4, K5 }
module K {
instance i12: K.C11 base id 0x10000 queue size 10
}
module K {
interface If9 {
  sync input port x0i0: [1] M.P8
  output port x0o1: M.P8
  sync input port x0i2: [6] M.P7
  output port x0o3: [6] M.P7
  guarded input port x0i4: M.P8
  guarded input port x0i5: [1] M.P7
}
}
module K {
queued component C11 {
  command resp port cmdResponseOut
  param set port prmSetOut
  param get port prmGetOut
  time get port timeGetOut
  product send port productSendOut
  event port eventOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  command recv port cmdIn
  product get port productGetOut
  product request port productRequestOut
  text event port textEventOut
  output port po0: [6] M.P7
  output port po1: [6] M.P7
  import K.If9
  async command NOP
  telemetry ch0: F32 update on change
  telemetry ch1: E5 id 0x3
  event ev0() severity warning low format "e"
  event ev1() severity warning low id 0x3 format "e"
  event ev2(a0: M.T6) severity activity high format "e {}"
  event ev3(a0: M.T6, a1: M.T6) severity activity high format "e {} {}"
  event ev4(a0: S1) severity diagnostic format "e {}"
  sync command cmd0(a0: M.T6)
  sync command cmd1(a0: E5, a1: F64)
  async command cmd2()
  guarded command cmd3(a0: M.N.AaS3)
  async command cmd4(a0: M.T6, a1: E5)
  sync command cmd5(a0: bool)
  async command cmd6(a0: S1, a1: string)
  guarded command cmd7(a0: I32)
  async command cmd8(a0: I32)
  param prm0: U64 default 1
  param prm1: I8 default 1 id 0x3
  param prm2: F64 default 1
  param prm3: U16 default 1 id 0x9
  param prm4: I64 default 1
  param prm5: I64 default 1 id 0xF
  product record rec0: S1 id 0x0
  product record rec1: M.N.AaS3 array
  product record rec2: S1 array id 0x6
  product record rec3: M.N.AaS3 id 0x9
  product record rec4: M.N.AaS3 id 0xC
  product container cont0 id 0x0
  product container cont1 id 0x3
  internal port ip0()
  internal port ip1(a0: U8)
  internal port ip2()
  internal port ip3(a0: E5)
  internal port ip4()
}
}
module M {
dictionary type T6 = M.N.AaS3
}
module M {
deployment topology Top15 {
  instance K.i12
  import M.N.AaTop14
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp { K.i12 }
  text event connections instance Fx.txtLog
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc { K.i12 }
  connections G0 {
    K.i12.x0o1 -> K.i12.x0i4
    K.i12.po0 -> K.i12.x0i5[0]
    K.i12.po0 -> K.i12.x0i2
    K.i12.po1[0] -> K.i12.x0i5[0]
    K.i12.po1[1] -> K.i12.x0i2
    K.i12.po1 -> K.i12.x0i5
  }
  connections G1 {
    K.i12.po0 -> K.i12.x0i2
    K.i12.po1 -> K.i12.x0i2
    K.i12.po1[4] -> K.i12.x0i2[3]
    K.i12.po1 -> K.i12.x0i5[0]
    K.i12.x0o3 -> K.i12.x0i5
    K.i12.po0[3] -> K.i12.x0i5
    K.i12.po0[4] -> K.i12.x0i2
    K.i12.x0o3 -> K.i12.x0i5
    K.i12.x0o3[2] -> K.i12.x0i2
    K.i12.po0[5] -> K.i12.x0i2[0]
    K.i12.x0o3 -> K.i12.x0i2
    K.i12.x0o3[4] -> K.i12.x0i5
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      K.i12.ch1
    }
    packet Pk1 id 2 group 3 {
      K.i12.ch1
    }
    packet Pk2 id 4 group 1 {
      K.i12.ch1
    }
    packet Pk3 group 1 {
      
    }
    packet Pk4 group 0 {
      
    }
  } omit {
    K.i12.ch0
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      K.i12.ch1
    }
    packet Pk1 id 2 group 3 {
      
    }
    packet Pk2 group 3 {
      
    }
    packet Pk3 group 1 {
      
    }
    packet Pk4 group 1 {
      
    }
    packet Pk5 id 10 group 0 {
      
    }
    packet Pk6 id 12 group 3 {
      
    }
    packet Pk7 group 1 {
      
    }
    packet Pk8 id 16 group 0 {
      
    }
    packet Pk9 id 18 group 0 {
      K.i12.ch1
    }
    packet Pk10 group 3 {
      
    }
    packet Pk11 group 1 {
      
    }
  } omit {
    K.i12.ch0
  }
}
}
module M {
port P7(a0: M.T6, a1: U64)
}
