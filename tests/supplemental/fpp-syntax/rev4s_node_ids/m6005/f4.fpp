module K {
type T2 = U64
}
module M {
module N {
active component C20 {
  time get port timeGetOut
  param set port prmSetOut
  text event port textEventOut
  product send port productSendOut
  product request port productRequestOut
  param get port prmGetOut
  product get port productGetOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  command recv port cmdIn
  telemetry port tlmOut
  event port eventOut
  command resp port cmdResponseOut
  output port po0: [2] P15
  sync input port pi1: [6] P15
  output port po2: [3] M.P14
  guarded input port pi3: M.P14
  output port po4: [6] M.P16
  guarded input port pi5: M.N.P13
  sync input port pi6: [1] M.N.P13
  async command NOP
  telemetry ch0: U64 update on change
  telemetry ch1: M.N.E10 id 0x3
  telemetry ch2: I32 update on change
  telemetry ch3: F32 id 0x9
  telemetry ch4: K.T2 id 0xC
  telemetry ch5: U16 id 0xF update on change
  telemetry ch6: I64 id 0x12 update on change
  event ev0(a0: string size 22) severity warning low format "e {}"
  event ev1() severity activity high id 0x3 format "e"
  event ev2(a0: U16) severity diagnostic format "e {}"
  event ev3() severity activity high id 0x9 format "e"
  event ev4() severity diagnostic format "e"
  event ev5() severity diagnostic id 0xF format "e"
  event ev6(a0: M.S6) severity warning low format "e {}"
  async command cmd0(a0: F32)
  sync command cmd1(a0: bool, a1: M.N.E10)
  async command cmd2(a0: F64)
  sync command cmd3(a0: M.N.E10)
  guarded command cmd4(a0: F64, a1: M.BBT7)
  sync command cmd5(a0: I16, a1: M.S8)
  sync command cmd6()
  guarded command cmd7()
  sync command cmd8(a0: M.BBT7, a1: I8)
  param prm0: U32 default 1 id 0x0
  param prm1: U16 default 1
  param prm2: U16 default 1
  param prm3: F64 default 1 id 0x9
  param prm4: I64 default 1
  param prm5: F32 default 1
  product record rec0: M.S6 id 0x0
  product record rec1: F64 array
  product record rec2: K.T2
  product record rec3: U64 array
  product record rec4: M.N.S9
  product record rec5: I16
  product record rec6: M.N.E10
  product record rec7: M.N.S9 id 0x15
  product record rec8: K.T2
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6
  internal port ip0(a0: I8)
  internal port ip1(a0: M.S6)
  internal port ip2(a0: M.N.E10, a1: M.N.E10)
  internal port ip3(a0: U16)
  internal port ip4(a0: I32)
  state machine instance smi0: M.N.SM17
}
}
}
instance i21: M.N.C20 base id 0x10000 queue size 10 stack size 1024 priority 5
module K {
instance i23: M.N.C20 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module M {
instance i29: M.N.C20 base id 0x90000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i32: M.N.C20 base id 0xC0000 queue size 10 stack size 1024 priority 5
}
}
module K {
deployment topology Top36 {
  instance K.i25
  instance M.N.i32
  instance M.i30
  instance M.N.BBi27
  instance i24
  import K.Top35
  instance M.i29
  instance K.i23
  connections G0 {
    M.N.BBi27.po0 -> M.i29.pi1
    M.N.BBi27.po2 -> K.i25.pi3[0]
    K.i25.po2[0] -> M.N.BBi27.pi3[0]
    M.i30.po0 -> K.i23.pi1
    M.N.i32.po2 -> M.N.i32.pi3
    K.i25.po0 -> i24.pi1
    M.i30.po2[0] -> M.N.i32.pi3
    i24.po2[0] -> M.i29.pi3[0]
    M.i29.po2[0] -> M.N.BBi27.pi3[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i29.ch1
      M.i30.ch2
      K.i23.ch1
      M.N.i32.ch3
      M.N.i32.ch6
      i31.ch6
    }
    packet Pk1 id 2 group 3 {
      M.i26.ch6
      M.i28.ch2
      M.i26.ch2
      K.i25.ch2
      K.i23.ch6
      M.i30.ch5
    }
    packet Pk2 group 2 {
      M.i30.ch3
      i24.ch0
      K.i25.ch4
      M.i29.ch4
      M.N.i32.ch1
    }
    packet Pk3 id 6 group 2 {
      M.i29.ch5
      M.i22.ch2
      K.i23.ch0
      M.i30.ch1
      M.N.i32.ch2
    }
    packet Pk4 group 3 {
      M.i22.ch4
      K.i23.ch3
      K.i25.ch0
      M.i29.ch0
      M.N.BBi27.ch1
    }
    packet Pk5 group 3 {
      i24.ch4
      i24.ch2
      M.i22.ch3
      K.i25.ch3
      M.i28.ch3
      i24.ch4
    }
    packet Pk6 id 12 group 2 {
      M.i26.ch5
      i24.ch6
      M.i30.ch0
      K.i23.ch2
      M.i22.ch6
    }
    packet Pk7 group 1 {
      M.i30.ch6
      M.N.BBi27.ch5
      i24.ch1
      M.N.BBi27.ch6
      K.i25.ch5
    }
    packet Pk8 group 3 {
      i31.ch5
      M.i28.ch0
      K.i25.ch6
      M.i28.ch1
      M.i29.ch6
    }
  } omit {
    M.i22.ch0
    i31.ch2
    M.N.BBi27.ch3
    M.i26.ch1
    M.N.i32.ch5
    i31.ch3
    M.i22.ch1
    M.i26.ch3
    i31.ch1
    M.N.BBi27.ch0
    M.i28.ch5
    K.i25.ch1
    M.i30.ch4
    M.i29.ch3
    K.i23.ch5
    M.i26.ch0
    M.N.BBi27.ch2
    K.i23.ch4
    M.i22.ch5
    i31.ch4
    M.N.i32.ch0
    M.i29.ch2
    M.N.i32.ch4
    i31.ch0
    M.i28.ch4
    M.i26.ch4
    i24.ch3
    M.i28.ch6
    i24.ch5
    M.N.BBi27.ch4
  }
}
}
module M {
deployment topology Top37 {
  instance M.i30
  instance M.N.BBi27
  import K.Top35
  instance M.N.i32
  instance M.i26
  instance M.i22
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog { M.i26, M.N.i32, M.i30, M.i22, M.N.BBi27 }
  command connections instance Fx.cmdDisp
  connections G0 {
    M.N.BBi27.po0 -> M.i26.pi1
    M.i26.po0[0] -> M.i30.pi1[0]
    M.i22.po0 -> M.i26.pi1
    M.i22.po2[0] -> M.i26.pi3[0]
  }
}
}
