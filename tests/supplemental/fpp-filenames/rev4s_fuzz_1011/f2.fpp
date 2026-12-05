module M {
module N {
enum E3: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
}
module M {
array A11 = [3] K.S9
}
port P13()
port P14(a0: I64)
module M {
port P15(ref a0: U64, a1: I32)
}
module M {
module N {
port P16(ref a0: string, ref a1: M.E8)
}
}
queued component C18 {
  time get port timeGetOut
  command resp port cmdResponseOut
  product request port productRequestOut
  command recv port cmdIn
  event port eventOut
  param set port prmSetOut
  telemetry port tlmOut
  text event port textEventOut
  product get port productGetOut
  product send port productSendOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  param get port prmGetOut
  guarded input port pi0: M.P12
  guarded input port pi1: M.N.P16
  async input port pi2: M.N.P16
  output port po3: [2] M.P12
  sync input port pi4: M.P17
  output port po5: [2] M.P12
  output port po6: M.N.P16
  async input port pi7: [2] P13
  output port po8: [6] M.P15
  telemetry ch0: bool
  telemetry ch1: M.S2 update on change
  telemetry ch2: U32
  telemetry ch3: U64
  telemetry ch4: I64
  telemetry ch5: K.S9 id 0xF
  telemetry ch6: M.A11 update on change
  telemetry ch7: I32 id 0x15 update on change
  telemetry ch8: U8 id 0x18 update on change
  event ev0(a0: U16) severity diagnostic format "e {}"
  event ev1(a0: M.N.E3, a1: I32) severity diagnostic id 0x3 format "e {} {}"
  event ev2() severity warning low format "e"
  event ev3(a0: I8) severity diagnostic id 0x9 format "e {}"
  event ev4(a0: M.N.A6, a1: M.S2) severity activity high id 0xC format "e {} {}"
  event ev5() severity warning low format "e"
  event ev6(a0: M.E8) severity warning low format "e {}"
  event ev7(a0: I8) severity warning low format "e {}"
  event ev8() severity warning low format "e"
  async command cmd0(a0: M.N.E3, a1: M.A11)
  async command cmd1(a0: M.N.E3)
  guarded command cmd2(a0: U8)
  guarded command cmd3(a0: U64, a1: string size 21)
  sync command cmd4()
  async command cmd5()
  async command cmd6()
  guarded command cmd7(a0: M.A5, a1: M.A5)
  guarded command cmd8()
  param prm0: I32 default 1
  param prm1: U64 default 1 id 0x3
  product record rec0: M.S2 array
  product record rec1: M.A11 array id 0x3
  product record rec2: I64 id 0x6
  product record rec3: M.AaT10 id 0x9
  product record rec4: BBS4
  product record rec5: U32
  product record rec6: M.N.E3 array id 0x12
  product record rec7: U8 array id 0x15
  product record rec8: M.AaT10 array
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
}
module K {
instance BBi23: K.C19 base id 0x30000
}
module M {
instance i26: C18 base id 0x60000 queue size 10
}
deployment topology Top30 {
  instance M.i28
  instance M.i26
  instance K.BBi23
  instance K.i22
  instance M.i24
  instance M.i29
  connections G0 {
    K.BBi23.po1 -> M.i26.pi1
    unmatched K.BBi23.po1 -> K.BBi23.pi4[2]
    M.i28.po2 -> M.i26.pi1
    unmatched M.i28.po1 -> K.i22.pi2[0]
    unmatched K.BBi23.po2 -> M.i24.pi4[0]
    unmatched M.i26.po5 -> M.i24.pi7
    M.i28.po1 -> M.i24.pi4
  }
  connections G1 {
    unmatched M.i28.po5[0] -> M.i29.pi1
    K.i22.po3 -> K.i22.pi0
    unmatched K.i22.po8 -> M.i24.pi0[0]
    unmatched M.i26.po8 -> K.BBi23.pi0
    unmatched M.i24.po2 -> K.i22.pi2[0]
    unmatched M.i28.po2[1] -> K.i22.pi1[0]
    K.i22.po5[0] -> M.i28.pi7
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      K.BBi23.ch8
      K.i22.ch0
      M.i26.ch6
      M.i29.ch2
    }
    packet Pk1 group 0 {
      M.i24.ch3
      K.BBi23.ch6
      M.i28.ch7
      K.BBi23.ch5
      M.i24.ch3
    }
    packet Pk2 id 4 group 0 {
      K.BBi23.ch4
      M.i24.ch5
      M.i24.ch7
      M.i29.ch0
    }
    packet Pk3 group 1 {
      K.i22.ch7
      M.i28.ch0
      M.i26.ch2
      M.i29.ch1
    }
    packet Pk4 group 1 {
      K.BBi23.ch7
      M.i24.ch8
      M.i26.ch3
    }
    packet Pk5 group 3 {
      M.i28.ch5
      M.i24.ch1
      K.BBi23.ch2
    }
    packet Pk6 id 12 group 3 {
      M.i28.ch4
      M.i26.ch0
      K.i22.ch3
    }
    packet Pk7 group 3 {
      M.i26.ch7
      K.BBi23.ch1
      M.i28.ch8
    }
    packet Pk8 group 3 {
      M.i26.ch1
      M.i28.ch2
      M.i26.ch8
    }
  } omit {
    K.i22.ch2
    M.i24.ch0
    K.i22.ch8
    K.BBi23.ch0
    M.i28.ch3
    M.i28.ch1
    M.i26.ch5
    K.i22.ch5
    K.i22.ch4
    K.i22.ch1
    M.i24.ch2
    K.BBi23.ch3
    M.i28.ch6
    M.i24.ch6
    K.i22.ch6
    M.i26.ch4
    M.i24.ch4
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      K.BBi23.ch5
    }
    packet Pk1 id 2 group 2 {
      M.i24.ch8
    }
    packet Pk2 group 2 {
      M.i28.ch6
      M.i28.ch6
    }
    packet Pk3 group 1 {
      M.i29.ch2
    }
    packet Pk4 id 8 group 2 {
      K.i22.ch2
    }
    packet Pk5 group 3 {
      
    }
    packet Pk6 group 3 {
      
    }
    packet Pk7 id 14 group 3 {
      
    }
    packet Pk8 id 16 group 0 {
      
    }
  } omit {
    K.BBi23.ch7
    M.i24.ch0
    M.i28.ch8
    K.BBi23.ch2
    M.i28.ch1
    M.i28.ch7
    M.i26.ch2
    M.i28.ch2
    M.i29.ch0
    K.i22.ch1
    K.i22.ch0
    K.i22.ch4
    K.BBi23.ch3
    M.i24.ch7
    K.BBi23.ch8
    M.i26.ch1
    M.i26.ch6
    K.BBi23.ch4
    M.i26.ch5
    M.i26.ch7
    K.i22.ch5
    K.BBi23.ch1
    M.i24.ch4
    M.i28.ch0
    M.i26.ch3
    M.i24.ch3
    M.i24.ch5
    K.BBi23.ch0
    K.i22.ch3
    M.i28.ch5
    K.i22.ch7
    M.i24.ch1
    M.i24.ch2
    M.i26.ch8
    M.i26.ch4
    M.i26.ch0
    M.i29.ch1
    K.i22.ch8
    M.i24.ch6
    K.BBi23.ch6
    M.i28.ch3
    K.i22.ch6
    M.i28.ch4
  }
}
