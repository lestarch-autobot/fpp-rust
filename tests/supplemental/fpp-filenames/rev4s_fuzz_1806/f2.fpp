struct AaS9 { f0: F64, f2: I32, f4: [2] I64, f1: [3] U64, f3: M.BBT3 }
module M {
port P25(a0: string size 2, a1: bool)
}
module M {
active component C31 {
  param get port prmGetOut
  telemetry port tlmOut
  time get port timeGetOut
  command recv port cmdIn
  product send port productSendOut
  command reg port cmdRegOut
  product get port productGetOut
  command resp port cmdResponseOut
  param set port prmSetOut
  text event port textEventOut
  event port eventOut
  product request port productRequestOut
  sync product recv port productRecvIn
  async command NOP
  product container cont14
  product container cont29
  product record rec0: U32
  product container cont17
  product container cont32
  product container cont9
  product container cont12
  guarded command cmd4(a0: K.E4, a1: AaS2)
  product container cont6
  state machine instance smi3: M.SM26
  product container cont1
  product container cont20
  sync input port pi1: [1] P24
  telemetry ch2: M.BBT3
  telemetry ch0: U16 update on change
  product container cont21
  guarded command cmd5(a0: U16)
  product container cont2
  product container cont11
  product container cont4
  product container cont19
  product container cont5
  product container cont23
  product container cont8
  product container cont24
  product container cont13
  product container cont3
  output port po0: [6] M.P20
  product record rec1: AaS2
  product container cont16
  sync input port pi2: M.P21
  product container cont22
  product container cont18
  state machine instance smi0: M.SM26
  guarded command cmd0()
  product container cont28
  import M.If28
  product container cont26
  product container cont7
  guarded command cmd3(a0: M.E13)
  telemetry ch1: I64 update on change
  output port po4: [2] M.P25
  product container cont33
  product container cont30
  product container cont27
  product container cont25
  sync command cmd2(a0: I16, a1: F64)
  state machine instance smi2: M.SM26
  event ev0(a0: M.E1, a1: M.S19) severity activity high format "e {} {}"
  state machine instance smi1: M.SM26
  output port po3: [3] M.P20
  product container cont0
  state machine instance smi4: M.SM26
  product container cont31
  product container cont15
  guarded command cmd6()
  product container cont10
  async command cmd1(a0: I32, a1: U8)
  param prm1: U8 default 1
  param prm0: F64 default 1
}
}
module K {
instance BBi40: K.C33 base id 0x60000 queue size 10 stack size 1024 priority 5
}
module K {
deployment topology Top45 {
  instance K.BBi40
  instance M.Aai37
  instance M.i41
  instance M.i38
  connections G0 {
    M.Aai37.po3[0] -> M.i41.pi8[0]
    M.i41.po6[0] -> K.BBi40.pi8[0]
    M.i41.po6 -> M.i41.pi8
    M.i41.po0[0] -> M.i41.pi4[0]
    K.BBi40.po1[0] -> M.Aai37.pi20
    K.BBi40.po7 -> M.Aai37.pi20
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      K.BBi40.ch0
    }
    packet Pk1 group 3 {
      K.BBi40.ch1
    }
    packet Pk2 id 4 group 1 {
      M.Aai37.ch4
      M.Aai37.ch4
    }
    packet Pk3 group 2 {
      M.i41.ch0
    }
    packet Pk4 group 2 {
      M.Aai37.ch0
    }
    packet Pk5 id 10 group 0 {
      M.Aai37.ch1
      M.Aai37.ch1
    }
    packet Pk6 id 12 group 0 {
      M.i38.ch1
    }
    packet Pk7 group 3 {
      M.i41.ch1
    }
    packet Pk8 group 2 {
      M.Aai37.ch3
    }
    packet Pk9 id 18 group 3 {
      
    }
    packet Pk10 id 20 group 3 {
      
    }
    packet Pk11 id 22 group 1 {
      
    }
  } omit {
    M.i38.ch0
    M.i38.ch2
    M.Aai37.ch2
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      M.Aai37.ch1
    }
    packet Pk1 group 3 {
      M.Aai37.ch3
    }
    packet Pk2 id 4 group 2 {
      M.i41.ch0
    }
    packet Pk3 group 3 {
      
    }
    packet Pk4 id 8 group 1 {
      
    }
    packet Pk5 group 2 {
      
    }
    packet Pk6 group 2 {
      
    }
    packet Pk7 group 1 {
      
    }
    packet Pk8 id 16 group 0 {
      
    }
  } omit {
    M.i38.ch2
    K.BBi40.ch1
    M.i38.ch0
    M.Aai37.ch0
    M.Aai37.ch2
    K.BBi40.ch0
    M.i41.ch1
    M.i38.ch1
  }
}
}
module M {
topology Top46 {
  instance M.i35
  instance M.i42
  instance M.i38
  instance M.i41
  instance K.Aai43
  instance M.Aai36
  instance K.BBi40
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog { M.i41, M.i38, K.Aai43, K.BBi40, M.Aai36 }
  telemetry connections instance Fx.tlmDb
  time connections instance Fx.timeSrc { M.i41, M.i42, M.Aai36, M.i38, K.Aai43, K.BBi40, M.i35 }
  command connections instance Fx.cmdDisp
  connections G0 {
    unmatched K.BBi40.po2 -> K.BBi40.pi10
    unmatched K.Aai43.x1o3[0] -> K.BBi40.pi10
    unmatched K.Aai43.x1o3[1] -> M.i41.pi10[0]
    M.i41.po6 -> M.i41.pi11
    K.BBi40.po6 -> K.BBi40.pi8
    K.Aai43.x1o2[0] -> M.i41.pi4
    unmatched M.i38.x1o3[0] -> M.i41.pi10[5]
    unmatched K.Aai43.po0[0] -> K.BBi40.pi4
    unmatched M.i41.po6[1] -> M.i41.pi11
    M.Aai36.po1[0] -> K.BBi40.pi11
    unmatched M.Aai36.po1[1] -> M.i41.pi11
    unmatched M.i38.po0 -> M.i41.pi4
    unmatched M.i38.po4[0] -> M.i41.pi10[5]
    unmatched M.i35.po1 -> M.i41.pi8[0]
    K.BBi40.po3 -> M.Aai36.x0i0[0]
    unmatched K.Aai43.x1o2 -> K.BBi40.pi4
    unmatched M.i41.po6 -> K.BBi40.pi11
    unmatched K.Aai43.po0 -> M.i41.pi4[0]
  }
  connections G1 {
    unmatched K.Aai43.po4 -> M.i41.pi10[2]
    unmatched K.Aai43.x1o3 -> K.BBi40.pi10
    M.i41.po2 -> M.i41.pi10
  }
}
}
