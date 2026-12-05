module M {
dictionary type T5 = M.T1
}
module M {
struct S13 { f2: U64, f0: [3] U8, f1: [1] U64, f4: U64, f7: I64, f5: K.E4, f8: F64, f6: M.N.S9, f3: I32 }
}
module M {
dictionary struct S18 { f4: [3] I8, f6: [1] F32, f2: I64, f5: I16, f3: [2] M.T8, f8: U32, f1: K.E4, f7: [1] F32, f0: U16 }
}
module M {
module N {
active component C26 {
  time get port timeGetOut
  text event port textEventOut
  sync product recv port productRecvIn
  product send port productSendOut
  param get port prmGetOut
  param set port prmSetOut
  product request port productRequestOut
  command recv port cmdIn
  product get port productGetOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  event port eventOut
  async input port pi23: [6] BBP19
  output port po7: [3] M.N.P20
  sync command cmd23(a0: U8)
  product record rec0: string array
  guarded command cmd15()
  guarded command cmd30(a0: U8, a1: F64)
  async command cmd0(a0: M.A11, a1: bool)
  product container cont2
  telemetry ch14: F64
  guarded command cmd19()
  param prm0: I64 default 1
  param prm4: U64 default 1
  param prm3: I64 default 1
  output port po28: [6] M.N.P20
  telemetry ch2: K.E4
  async command cmd25(a0: F64, a1: M.N.S9)
  guarded command cmd13(a0: I16, a1: I32)
  async command cmd3(a0: M.T8, a1: I64)
  sync input port pi12: [3] BBP19
  guarded command cmd12(a0: U64)
  async command cmd7(a0: A15)
  output port po5: [3] K.P21
  sync input port pi21: [6] M.N.P22
  async input port pi20: M.N.P20
  event ev6(a0: M.S17) severity diagnostic format "e {}"
  guarded input port pi8: BBP19
  async command cmd29()
  sync command cmd2()
  guarded command cmd31(a0: K.AaS12)
  sync command cmd27()
  sync input port pi30: [6] BBP19
  async input port pi6: [1] M.N.P22
  async input port pi29: [6] K.P21
  event ev8() severity diagnostic format "e"
  product container cont1
  telemetry ch10: U8
  sync input port pi11: [1] M.N.P20
  sync command cmd32(a0: F32)
  event ev1(a0: I8) severity activity high format "e {}"
  guarded input port pi19: [2] M.N.P20
  output port po14: [6] BBP19
  async command cmd18()
  async input port pi3: [3] BBP19
  guarded command cmd22(a0: F32, a1: K.E4)
  async command cmd17(a0: U64, a1: I64)
  telemetry ch1: M.E6
  async command cmd1(a0: M.S18, a1: M.T8)
  telemetry ch16: U64 update on change
  telemetry ch11: K.AaS12 update on change
  param prm1: U8 default 1
  event ev2(a0: I16) severity activity high format "e {}"
  telemetry ch3: U8
  output port po13: [3] BBP19
  product container cont3
  async command cmd26(a0: string size 31, a1: string)
  telemetry ch5: I16 update on change
  sync input port pi32: BBP19
  event ev4(a0: F32, a1: I32) severity warning low format "e {} {}"
  telemetry ch15: M.A11 update on change
  output port po22: [6] M.N.P22
  output port po15: [6] M.N.P22
  telemetry ch7: M.S13 update on change
  async input port pi26: M.N.P20
  product container cont4
  telemetry ch13: bool update on change
  output port po17: [6] K.P21
  guarded command cmd6()
  output port po27: [1] BBP19
  telemetry ch4: I64
  async command cmd28()
  event ev7() severity activity high format "e"
  import If23
  telemetry ch9: M.T1 update on change
  output port po0: [6] M.N.P20
  product container cont5
  async command cmd9()
  async input port pi18: [2] M.N.P20
  output port po25: [1] BBP19
  guarded command cmd5()
  async command cmd4(a0: M.E6, a1: U32)
  event ev5(a0: M.T5, a1: M.T5) severity diagnostic format "e {} {}"
  sync command cmd20()
  sync input port pi24: BBP19
  output port po1: M.N.P22
  guarded command cmd14(a0: F64)
  product container cont0
  sync input port pi2: [3] M.N.P22
  event ev3() severity diagnostic format "e"
  event ev0() severity activity high format "e"
  guarded input port pi10: [2] K.P21
  telemetry ch12: U8
  telemetry ch0: M.S13 update on change
  output port po16: [2] K.P21
  async command cmd16(a0: I8)
  param prm2: I64 default 1
  sync command cmd24(a0: M.S13)
  guarded command cmd8(a0: bool)
  guarded command cmd10()
  output port po33: M.N.P22
  telemetry ch8: F64 update on change
  output port po4: [2] K.P21
  telemetry ch6: I32 update on change
  sync command cmd11(a0: I8)
  sync command cmd21(a0: bool, a1: U64)
  async input port pi31: [3] M.N.P22
  output port po9: BBP19
}
}
}
deployment topology Top30 {
  instance M.N.Aai29
  instance K.i27
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog { K.i27, M.N.Aai29 }
  event connections instance Fx.evLog
  command connections instance Fx.cmdDisp { M.N.Aai29, K.i27 }
  connections G0 {
    K.i27.po0 -> K.i27.pi1
    M.N.Aai29.po0[0] -> K.i27.pi3
    K.i27.po2 -> M.N.Aai29.pi1
    M.N.Aai29.po2[0] -> K.i27.pi3
    M.N.Aai29.po0 -> K.i27.pi3[0]
    M.N.Aai29.po0 -> M.N.Aai29.pi3
  }
  connections G1 {

  }
  connections G2 {
    K.i27.po0 -> K.i27.pi1
    K.i27.po0[2] -> M.N.Aai29.pi1
  }
  connections G3 {

  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      K.i27.ch0
      M.N.Aai29.ch4
      K.i27.ch4
      K.i27.ch4
    }
  } omit {
    K.i27.ch5
    M.N.Aai29.ch7
    K.i27.ch1
    M.N.Aai29.ch5
    M.N.Aai29.ch2
    K.i27.ch6
    M.N.Aai29.ch0
    M.N.Aai29.ch1
    K.i27.ch3
    K.i27.ch7
    M.N.Aai29.ch3
    M.N.Aai29.ch8
    K.i27.ch8
    M.N.Aai29.ch6
    K.i27.ch2
  }
}
module M {
deployment topology Top33 {
  import M.Top32
  instance K.i27
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc { K.i27 }
  text event connections instance Fx.txtLog
  telemetry connections instance Fx.tlmDb
  command connections instance Fx.cmdDisp
  connections G0 {
    K.i27.po0 -> K.i27.pi1
    K.i27.po0 -> K.i27.pi1[0]
  }
  connections G1 {
    K.i27.po0 -> K.i27.pi3[2]
    K.i27.po2 -> K.i27.pi3
  }
  connections G2 {

  }
  connections G3 {

  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      K.i27.ch8
    }
    packet Pk1 group 0 {
      K.i27.ch7
    }
    packet Pk2 id 4 group 2 {
      M.N.Aai29.ch8
    }
    packet Pk3 group 0 {
      K.i27.ch2
    }
    packet Pk4 id 8 group 2 {
      M.N.Aai29.ch7
    }
    packet Pk5 group 1 {
      M.N.Aai29.ch0
    }
    packet Pk6 group 2 {
      M.N.Aai29.ch2
    }
    packet Pk7 group 1 {
      
    }
    packet Pk8 group 2 {
      M.N.Aai29.ch2
    }
    packet Pk9 group 0 {
      
    }
    packet Pk10 group 3 {
      
    }
    packet Pk11 id 22 group 2 {
      
    }
    packet Pk12 group 0 {
      
    }
    packet Pk13 id 26 group 0 {
      
    }
    packet Pk14 group 3 {
      M.N.Aai29.ch2
    }
    packet Pk15 group 1 {
      
    }
    packet Pk16 id 32 group 1 {
      
    }
    packet Pk17 group 3 {
      
    }
    packet Pk18 group 1 {
      
    }
    packet Pk19 id 38 group 0 {
      M.N.Aai29.ch8
    }
    packet Pk20 group 3 {
      
    }
    packet Pk21 id 42 group 1 {
      
    }
    packet Pk22 group 2 {
      
    }
    packet Pk23 id 46 group 2 {
      
    }
    packet Pk24 id 48 group 2 {
      M.N.Aai29.ch2
    }
    packet Pk25 group 0 {
      
    }
    packet Pk26 group 0 {
      
    }
    packet Pk27 group 0 {
      
    }
    packet Pk28 group 0 {
      
    }
    packet Pk29 group 2 {
      
    }
    packet Pk30 id 60 group 0 {
      K.i27.ch2
    }
    packet Pk31 group 1 {
      
    }
    packet Pk32 id 64 group 3 {
      
    }
  } omit {
    K.i27.ch0
    K.i27.ch3
    M.N.Aai29.ch1
    M.N.Aai29.ch6
    K.i27.ch4
    M.N.Aai29.ch4
    M.N.Aai29.ch3
    K.i27.ch1
    M.N.Aai29.ch5
    K.i27.ch6
    K.i27.ch5
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      M.N.Aai29.ch4
      M.N.Aai29.ch2
    }
    packet Pk1 id 2 group 3 {
      K.i27.ch2
      K.i27.ch8
    }
    packet Pk2 group 1 {
      K.i27.ch5
      K.i27.ch7
    }
    packet Pk3 id 6 group 1 {
      M.N.Aai29.ch5
      K.i27.ch3
    }
    packet Pk4 group 3 {
      K.i27.ch0
      M.N.Aai29.ch6
    }
    packet Pk5 group 3 {
      M.N.Aai29.ch0
      M.N.Aai29.ch7
    }
    packet Pk6 id 12 group 3 {
      K.i27.ch1
      K.i27.ch1
    }
  } omit {
    K.i27.ch4
    M.N.Aai29.ch3
    M.N.Aai29.ch8
    K.i27.ch6
    M.N.Aai29.ch1
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 2 {
      M.N.Aai29.ch3
    }
    packet Pk1 id 2 group 1 {
      M.N.Aai29.ch2
    }
    packet Pk2 id 4 group 0 {
      K.i27.ch4
    }
    packet Pk3 id 6 group 3 {
      K.i27.ch2
    }
    packet Pk4 group 2 {
      K.i27.ch3
      K.i27.ch3
    }
    packet Pk5 id 10 group 0 {
      M.N.Aai29.ch5
    }
    packet Pk6 group 2 {
      M.N.Aai29.ch1
    }
    packet Pk7 id 14 group 3 {
      M.N.Aai29.ch4
      M.N.Aai29.ch4
    }
    packet Pk8 id 16 group 2 {
      
    }
    packet Pk9 group 2 {
      
    }
    packet Pk10 id 20 group 2 {
      
    }
    packet Pk11 group 2 {
      M.N.Aai29.ch4
    }
    packet Pk12 group 3 {
      
    }
    packet Pk13 group 1 {
      
    }
    packet Pk14 group 1 {
      
    }
    packet Pk15 group 0 {
      
    }
    packet Pk16 group 3 {
      
    }
  } omit {
    K.i27.ch8
    K.i27.ch5
    K.i27.ch0
    M.N.Aai29.ch0
    K.i27.ch7
    M.N.Aai29.ch7
    M.N.Aai29.ch8
    M.N.Aai29.ch6
    K.i27.ch6
    K.i27.ch1
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 1 {
      M.N.Aai29.ch6
      K.i27.ch1
    }
    packet Pk1 group 3 {
      M.N.Aai29.ch0
      M.N.Aai29.ch1
    }
    packet Pk2 id 4 group 2 {
      K.i27.ch0
      M.N.Aai29.ch7
    }
    packet Pk3 id 6 group 2 {
      K.i27.ch8
      K.i27.ch2
    }
    packet Pk4 group 0 {
      M.N.Aai29.ch2
      K.i27.ch3
      K.i27.ch3
    }
    packet Pk5 group 1 {
      K.i27.ch4
      M.N.Aai29.ch3
    }
    packet Pk6 group 0 {
      K.i27.ch5
      K.i27.ch7
      K.i27.ch7
    }
    packet Pk7 id 14 group 0 {
      M.N.Aai29.ch8
      M.N.Aai29.ch4
    }
    packet Pk8 group 1 {
      K.i27.ch6
      M.N.Aai29.ch5
    }
  } omit {
    
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 3 {
      K.i27.ch2
    }
    packet Pk1 id 2 group 3 {
      M.N.Aai29.ch1
    }
    packet Pk2 group 1 {
      K.i27.ch8
    }
    packet Pk3 group 3 {
      
    }
    packet Pk4 group 1 {
      
    }
    packet Pk5 group 3 {
      K.i27.ch8
    }
    packet Pk6 id 12 group 1 {
      
    }
    packet Pk7 group 2 {
      
    }
    packet Pk8 id 16 group 3 {
      
    }
    packet Pk9 group 3 {
      
    }
    packet Pk10 group 3 {
      
    }
    packet Pk11 group 1 {
      
    }
    packet Pk12 group 0 {
      
    }
    packet Pk13 group 2 {
      
    }
    packet Pk14 group 2 {
      
    }
    packet Pk15 id 30 group 3 {
      
    }
    packet Pk16 id 32 group 1 {
      M.N.Aai29.ch1
    }
    packet Pk17 id 34 group 0 {
      
    }
    packet Pk18 id 36 group 2 {
      
    }
    packet Pk19 id 38 group 1 {
      
    }
    packet Pk20 group 0 {
      
    }
    packet Pk21 group 3 {
      
    }
    packet Pk22 group 0 {
      
    }
    packet Pk23 id 46 group 0 {
      
    }
    packet Pk24 id 48 group 1 {
      
    }
    packet Pk25 group 1 {
      
    }
    packet Pk26 group 2 {
      
    }
    packet Pk27 group 0 {
      
    }
    packet Pk28 id 56 group 3 {
      
    }
    packet Pk29 group 2 {
      
    }
    packet Pk30 id 60 group 1 {
      
    }
    packet Pk31 group 0 {
      
    }
    packet Pk32 group 1 {
      M.N.Aai29.ch1
    }
  } omit {
    K.i27.ch6
    M.N.Aai29.ch6
    M.N.Aai29.ch3
    K.i27.ch0
    K.i27.ch3
    K.i27.ch5
    M.N.Aai29.ch5
    K.i27.ch7
    M.N.Aai29.ch0
    K.i27.ch4
    K.i27.ch1
    M.N.Aai29.ch8
    M.N.Aai29.ch7
    M.N.Aai29.ch2
    M.N.Aai29.ch4
  }
}
}
