module M {
module N {
instance i56: M.C18 base id 0x210000 queue size 10
}
}
module K {
instance i39: M.C18 base id 0x100000 queue size 10
}
module M {
instance i34: BBC19 base id 0xB0000
}
module M {
module N {
dictionary array A1 = [4] U32
}
}
module K {
instance i55: M.C21 base id 0x200000 queue size 10
}
module K {
struct S2 { f9: [1] I8, f2: U64, f1: F64, f18: M.N.A1, f23: U16, f20: U16, f10: [1] M.N.A1, f16: U64, f22: U32, f5: M.N.A1, f25: I64, f29: [3] I16, f33: U32, f3: [3] U32, f31: [3] M.N.A1, f17: U8, f14: I32, f27: U32, f11: M.N.A1, f24: I8, f12: U32, f28: M.N.A1, f0: I64, f32: I32, f7: [2] I32, f26: [1] I8, f30: U32, f21: M.N.A1, f8: I64, f19: M.N.A1, f4: U32, f6: M.N.A1, f13: M.N.A1, f15: F32 }
}
module M {
interface If17 {
  sync input port x4i0: [6] M.N.P9
  output port x4o1: [6] M.N.P12
  sync input port x4i2: M.N.P9
  guarded input port x4i3: P11
  output port x4o4: [3] M.N.P12
  sync input port x4i5: [6] P11
  output port x4o6: [3] M.P8
  output port x4o7: [3] M.N.P9
  sync input port x4i8: [3] M.P8
  output port x4o9: [6] P11
  output port x4o10: [6] M.P7
  output port x4o11: [2] P11
  sync input port x4i12: M.N.P12
  guarded input port x4i13: [2] P11
  output port x4o14: [6] M.N.P9
  output port x4o15: [2] M.N.P9
  guarded input port x4i16: [3] M.N.P12
  guarded input port x4i17: M.N.P9
  output port x4o18: [2] M.P7
  output port x4o19: M.N.P12
  output port x4o20: M.N.P12
  output port x4o21: [6] M.P7
  sync input port x4i22: [2] M.N.P9
  output port x4o23: [6] P11
  sync input port x4i24: [6] M.N.P12
  guarded input port x4i25: [6] M.P7
  output port x4o26: [6] M.P8
  output port x4o27: P11
  output port x4o28: M.P8
  sync input port x4i29: K.AaP10
  output port x4o30: K.AaP10
  sync input port x4i31: [3] K.AaP10
  sync input port x4i32: M.P8
  guarded input port x4i33: [3] M.N.P12
  import M.N.If13
}
}
module M {
module N {
queued component C22 {
  param set port prmSetOut
  time get port timeGetOut
  text event port textEventOut
  telemetry port tlmOut
  product send port productSendOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  product get port productGetOut
  product request port productRequestOut
  event port eventOut
  param get port prmGetOut
  command recv port cmdIn
  async input port pi0: P11
  output port po1: K.AaP10
  output port po2: [3] M.P7
  async input port pi3: M.N.P12
  sync input port pi4: M.P7
  async input port pi5: K.AaP10
  sync input port pi6: K.AaP10
  output port po7: M.N.P12
  async input port pi8: [2] K.AaP10
  output port po9: [2] M.N.P12
  output port po10: [3] M.P7
  guarded input port pi11: K.AaP10
  output port po12: [6] M.N.P12
  guarded input port pi13: [2] M.N.P9
  sync input port pi14: [1] M.N.P9
  async input port pi15: [2] M.N.P9
  guarded input port pi16: M.P7
  output port po17: P11
  sync input port pi18: [6] K.AaP10
  output port po19: [2] M.N.P12
  output port po20: P11
  sync input port pi21: M.P8
  guarded input port pi22: [3] M.N.P9
  output port po23: [6] M.P8
  guarded input port pi24: K.AaP10
  output port po25: [6] M.N.P9
  guarded input port pi26: M.P8
  output port po27: K.AaP10
  output port po28: [6] M.P8
  output port po29: [3] M.N.P12
  async input port pi30: [3] K.AaP10
  output port po31: M.P8
  sync input port pi32: M.P8
  output port po33: [6] M.P8
  telemetry ch0: U32 id 0x0 update on change
  telemetry ch1: U8 id 0x3 update on change
  telemetry ch2: M.A3 id 0x6
  telemetry ch3: M.N.A1 update on change
  telemetry ch4: U32 id 0xC update on change
  telemetry ch5: K.S2 id 0xF update on change
  telemetry ch6: U16
  telemetry ch7: M.N.A1 update on change
  telemetry ch8: M.A5
  telemetry ch9: U16 update on change
  telemetry ch10: U8
  telemetry ch11: F32 id 0x21
  telemetry ch12: U32
  telemetry ch13: M.A5 id 0x27
  telemetry ch14: U8
  telemetry ch15: M.E6
  telemetry ch16: K.S2 update on change
  telemetry ch17: I8
  telemetry ch18: I64
  telemetry ch19: U64 id 0x39 update on change
  telemetry ch20: I64 id 0x3C update on change
  telemetry ch21: M.N.A1 id 0x3F
  telemetry ch22: I64 update on change
  telemetry ch23: U8 id 0x45 update on change
  telemetry ch24: M.A5 id 0x48
  telemetry ch25: K.S2 id 0x4B
  telemetry ch26: I32 update on change
  telemetry ch27: F32 id 0x51 update on change
  telemetry ch28: U32 update on change
  telemetry ch29: I8 update on change
  telemetry ch30: M.A5 id 0x5A update on change
  telemetry ch31: M.E6 update on change
  telemetry ch32: U16 update on change
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1() severity activity high id 0x3 format "e"
  event ev2(a0: I32) severity warning low id 0x6 format "e {}"
  event ev3(a0: F32, a1: M.A3) severity diagnostic id 0x9 format "e {} {}"
  event ev4(a0: M.E6, a1: M.N.A1) severity warning low id 0xC format "e {} {}"
  guarded command cmd0(a0: M.A5)
  guarded command cmd1(a0: F64, a1: F32)
  async command cmd2(a0: bool)
  sync command cmd3(a0: M.N.A1)
  sync command cmd4()
  guarded command cmd5(a0: M.A5)
  param prm0: I32 default 1
  param prm1: F64 default 1 id 0x3
  param prm2: I32 default 1 id 0x6
  param prm3: I64 default 1
  param prm4: U16 default 1
  param prm5: I64 default 1
  param prm6: I64 default 1 id 0x12
  param prm7: I64 default 1 id 0x15
  param prm8: U32 default 1
  param prm9: I8 default 1 id 0x1B
  param prm10: U16 default 1 id 0x1E
  param prm11: U64 default 1
  product record rec0: I32 array
  product record rec1: M.A3 array
  product record rec2: K.S2
  product record rec3: M.A5 array
  product record rec4: F32
  product record rec5: U8 id 0xF
  product record rec6: K.S2
  product record rec7: I8
  product record rec8: I64 id 0x18
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6
  internal port ip0()
  internal port ip1(a0: M.A5)
  internal port ip2(a0: K.S2, a1: F32)
  internal port ip3(a0: U64, a1: F64)
  internal port ip4()
}
}
}
module M {
instance i44: M.N.C20 base id 0x150000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
deployment topology Top62 {
  instance M.i33
  instance i57
  instance M.i45
  instance K.BBi24
  instance M.i32
  import M.Top60
  instance M.Aai49
  instance M.N.i56
  instance K.i42
  instance M.N.i41
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp { M.i33, i57, M.Aai49, K.BBi24 }
  connections G0 {
    M.i32.po1[0] -> i57.pi24[0]
    M.i32.po6 -> M.Aai49.pi2[1]
    M.i32.po1[1] -> i57.pi11
    M.N.i41.po3 -> K.i42.pi30
    i57.po28[0] -> i57.pi26
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i33.ch4
      M.Aai49.ch26
      i57.ch16
      BBi52.ch29
      K.BBi24.ch28
      K.i42.ch31
      K.i55.ch2
      M.Aai49.ch33
      K.i55.ch4
      M.N.i56.ch22
      M.i33.ch4
    }
    packet Pk1 group 1 {
      M.N.i54.ch1
      M.N.i54.ch13
      M.i33.ch13
      M.i45.ch12
      M.N.i56.ch29
      M.i33.ch32
      K.i55.ch30
      M.i45.ch15
      i57.ch30
      M.N.i56.ch5
    }
    packet Pk2 id 4 group 1 {
      M.i45.ch6
      K.BBi24.ch18
      i57.ch1
      M.N.i54.ch16
      M.i45.ch0
      M.i45.ch17
      i57.ch20
      BBi52.ch18
      K.BBi24.ch13
      K.i55.ch18
      M.i45.ch17
    }
    packet Pk3 group 3 {
      K.i42.ch6
      M.i33.ch27
      M.N.i54.ch23
      M.N.i56.ch13
      K.i55.ch29
      i57.ch28
      K.BBi24.ch32
      K.i55.ch9
      i57.ch17
      M.N.i56.ch10
    }
    packet Pk4 group 3 {
      K.i42.ch33
      i57.ch21
      K.i51.ch18
      K.i42.ch7
      K.i42.ch30
      K.i55.ch5
      K.BBi24.ch21
      M.i33.ch24
      M.Aai49.ch7
      M.N.i41.ch5
    }
    packet Pk5 group 3 {
      M.N.i41.ch20
      BBi52.ch0
      BBi52.ch4
      M.Aai49.ch18
      i57.ch29
      M.N.i41.ch30
      M.i45.ch14
      K.i55.ch19
      M.N.i56.ch4
      K.i42.ch14
    }
    packet Pk6 id 12 group 0 {
      i57.ch22
      M.i45.ch9
      K.i42.ch22
      M.N.i54.ch11
      M.N.i56.ch25
      M.Aai49.ch16
      K.BBi24.ch23
      M.i33.ch5
      M.N.i56.ch26
      K.i51.ch32
    }
    packet Pk7 group 3 {
      M.N.i54.ch6
      M.N.i56.ch8
      K.i51.ch26
      M.Aai49.ch31
      M.N.i41.ch10
      i57.ch9
      M.N.i54.ch29
      K.i42.ch15
      K.i55.ch7
      M.Aai49.ch13
    }
    packet Pk8 id 16 group 2 {
      BBi52.ch7
      K.BBi24.ch14
      M.i45.ch23
      M.N.i54.ch32
      i57.ch13
      M.i45.ch22
      BBi52.ch12
      K.i51.ch5
      K.BBi24.ch31
      BBi52.ch14
    }
    packet Pk9 group 1 {
      BBi52.ch33
      M.N.i41.ch18
      M.N.i41.ch14
      M.Aai49.ch11
      M.N.i54.ch9
      M.i33.ch21
      K.i55.ch28
      M.N.i41.ch3
      M.Aai49.ch22
      K.i42.ch11
    }
    packet Pk10 id 20 group 2 {
      M.i33.ch15
      BBi52.ch10
      BBi52.ch1
      K.i42.ch3
      M.N.i56.ch24
      K.BBi24.ch0
      M.i33.ch22
      BBi52.ch26
      M.N.i56.ch2
      K.i55.ch32
    }
    packet Pk11 group 3 {
      i57.ch0
      M.N.i41.ch2
      M.N.i41.ch22
      K.i55.ch16
      M.N.i56.ch1
      M.i33.ch29
      i57.ch31
      M.Aai49.ch9
      K.i51.ch27
      K.i51.ch1
    }
    packet Pk12 id 24 group 1 {
      M.N.i54.ch7
      K.i42.ch8
      M.Aai49.ch1
      i57.ch19
      M.N.i41.ch12
      K.i42.ch24
      M.N.i54.ch20
      K.i55.ch15
      M.N.i54.ch22
      M.i45.ch13
    }
    packet Pk13 id 26 group 1 {
      BBi52.ch16
      K.BBi24.ch8
      M.i45.ch19
      M.N.i54.ch19
      M.N.i54.ch5
      M.Aai49.ch30
      i57.ch14
      K.i42.ch21
      BBi52.ch2
      K.i42.ch10
    }
    packet Pk14 group 3 {
      K.i51.ch13
      M.N.i41.ch24
      M.N.i54.ch28
      BBi52.ch25
      M.Aai49.ch12
      K.i55.ch24
      M.Aai49.ch25
      K.i51.ch15
      M.Aai49.ch15
      K.i42.ch23
    }
    packet Pk15 id 30 group 2 {
      M.N.i56.ch3
      M.i45.ch30
      K.BBi24.ch1
      M.N.i41.ch9
      M.i32.ch2
      BBi52.ch15
      BBi52.ch9
      M.N.i41.ch19
      i57.ch12
      M.Aai49.ch32
    }
    packet Pk16 id 32 group 0 {
      M.i45.ch25
      M.i33.ch28
      i57.ch8
      M.N.i41.ch11
      M.N.i56.ch19
      M.i45.ch18
      M.i45.ch31
      M.Aai49.ch20
      M.i33.ch20
      K.BBi24.ch29
    }
    packet Pk17 group 1 {
      M.N.i56.ch7
      M.i45.ch27
      K.i51.ch8
      K.i51.ch12
      M.i33.ch33
      K.i42.ch27
      M.i45.ch11
      M.N.i54.ch4
      K.i51.ch25
      K.i55.ch14
    }
    packet Pk18 group 3 {
      BBi52.ch24
      M.Aai49.ch10
      M.N.i56.ch21
      i57.ch23
      M.N.i56.ch30
      K.BBi24.ch10
      M.Aai49.ch3
      M.i45.ch3
      M.N.i54.ch10
      M.N.i56.ch16
    }
    packet Pk19 group 2 {
      K.BBi24.ch30
      K.i55.ch20
      K.i42.ch25
      K.i51.ch11
      M.N.i56.ch27
      M.N.i41.ch1
      M.N.i41.ch13
      M.i32.ch4
      M.N.i54.ch27
      BBi52.ch13
    }
    packet Pk20 id 40 group 3 {
      M.N.i41.ch4
      K.BBi24.ch12
      K.i42.ch17
      BBi52.ch21
      M.i33.ch6
      K.BBi24.ch6
      M.N.i41.ch17
      M.N.i41.ch16
      M.N.i54.ch17
      M.i33.ch16
    }
    packet Pk21 id 42 group 0 {
      M.N.i54.ch30
      M.i32.ch3
      M.i45.ch24
      K.i55.ch23
      M.i45.ch2
      M.i45.ch29
      K.BBi24.ch33
      M.i32.ch0
      i57.ch3
      M.i33.ch26
      M.i32.ch3
    }
    packet Pk22 group 0 {
      K.BBi24.ch25
      M.i45.ch28
      M.N.i56.ch33
      K.i51.ch10
      K.i42.ch16
      K.i55.ch12
      K.i55.ch10
      i57.ch24
      K.BBi24.ch7
      M.N.i56.ch14
    }
    packet Pk23 id 46 group 1 {
      M.Aai49.ch8
      K.BBi24.ch19
      M.i45.ch20
      M.Aai49.ch28
      K.BBi24.ch9
      M.i45.ch5
      M.N.i41.ch29
      M.N.i56.ch0
      K.i55.ch11
      M.Aai49.ch5
    }
    packet Pk24 group 0 {
      BBi52.ch20
      M.N.i54.ch0
      M.N.i41.ch23
      K.BBi24.ch26
      M.N.i41.ch8
      M.N.i41.ch26
      K.i51.ch17
      M.N.i41.ch32
      M.i33.ch8
      i57.ch11
    }
    packet Pk25 group 3 {
      M.i45.ch8
      K.i42.ch19
      M.N.i56.ch17
      K.i51.ch7
      M.i45.ch7
      M.N.i54.ch18
      M.N.i56.ch23
      M.N.i41.ch33
      K.i55.ch8
      M.i33.ch1
    }
    packet Pk26 group 0 {
      M.N.i54.ch26
      M.Aai49.ch2
      M.N.i41.ch27
      M.i33.ch12
      K.i51.ch28
      K.i51.ch9
      M.i33.ch7
      M.Aai49.ch27
      i57.ch2
      BBi52.ch3
    }
    packet Pk27 group 2 {
      M.i33.ch10
      K.i42.ch2
      K.i42.ch26
      M.i33.ch18
      M.Aai49.ch29
      K.i51.ch6
      BBi52.ch5
      M.N.i54.ch14
      M.N.i54.ch21
      M.i45.ch33
    }
    packet Pk28 id 56 group 3 {
      M.N.i54.ch24
      K.i55.ch31
      BBi52.ch31
      K.i42.ch0
      M.N.i54.ch2
      M.N.i56.ch9
      K.i51.ch29
      M.Aai49.ch4
      BBi52.ch6
      K.i51.ch4
    }
    packet Pk29 group 0 {
      K.BBi24.ch17
      K.i55.ch13
      M.N.i41.ch31
      K.i55.ch25
      K.i55.ch33
      i57.ch7
      K.i42.ch29
      K.BBi24.ch2
      M.N.i41.ch28
      K.BBi24.ch11
    }
    packet Pk30 id 60 group 3 {
      K.BBi24.ch15
      M.N.i56.ch31
      BBi52.ch28
      K.i51.ch23
      M.Aai49.ch21
      M.Aai49.ch6
      M.N.i54.ch31
      M.N.i54.ch15
      K.i55.ch17
      M.N.i41.ch15
    }
    packet Pk31 id 62 group 0 {
      M.N.i56.ch15
      K.BBi24.ch4
      M.Aai49.ch19
      BBi52.ch8
      BBi52.ch30
      M.Aai49.ch24
      i57.ch10
      K.i55.ch21
      K.i51.ch0
      K.i55.ch27
    }
    packet Pk32 id 64 group 0 {
      K.i42.ch28
      M.N.i41.ch0
      K.i42.ch20
      i57.ch6
      M.i33.ch11
      K.i55.ch0
      K.i42.ch5
      M.Aai49.ch23
      M.N.i56.ch32
    }
    packet Pk33 id 66 group 0 {
      BBi52.ch17
      M.i45.ch32
      M.i33.ch25
      M.i45.ch1
      K.BBi24.ch3
      K.i42.ch1
      M.N.i41.ch6
      K.i51.ch30
      M.i45.ch4
    }
  } omit {
    M.N.i54.ch12
    BBi52.ch11
    K.i51.ch3
    K.i42.ch9
    K.i51.ch20
    M.N.i54.ch25
    K.i51.ch24
    i57.ch4
    K.i51.ch16
    K.BBi24.ch24
    M.N.i56.ch6
    M.N.i54.ch3
    M.Aai49.ch14
    K.i51.ch2
    K.BBi24.ch20
    BBi52.ch32
    M.N.i56.ch11
    M.i33.ch31
    K.i51.ch31
    M.i33.ch3
    i57.ch5
    K.i55.ch26
    K.i55.ch3
    i57.ch27
    M.i45.ch16
    M.N.i56.ch28
    i57.ch15
    M.i33.ch23
    K.BBi24.ch16
    i57.ch32
    K.i55.ch1
    K.i42.ch4
    M.Aai49.ch17
    M.N.i41.ch25
    K.BBi24.ch22
    M.N.i56.ch20
    BBi52.ch27
    M.N.i56.ch12
    K.i51.ch14
    K.i51.ch19
    K.i42.ch32
    i57.ch25
    M.i45.ch10
    M.N.i54.ch8
    M.N.i41.ch7
    M.i33.ch19
    M.N.i41.ch21
    K.i55.ch22
    i57.ch18
    K.BBi24.ch27
    M.N.i56.ch18
    M.i45.ch21
    K.i55.ch6
    M.i33.ch9
    K.i42.ch13
    BBi52.ch22
    M.i33.ch0
    M.i33.ch30
    M.N.i54.ch33
    K.i42.ch12
    M.i33.ch2
    K.BBi24.ch5
    M.i32.ch1
    M.Aai49.ch0
    K.i42.ch18
    M.i45.ch26
    M.i33.ch17
    BBi52.ch19
    i57.ch26
    M.i33.ch14
    K.i51.ch21
    BBi52.ch23
    K.i51.ch22
  }
}
}
}
module M {
dictionary array A3 = [3] M.N.A1
}
module M {
queued component C21 {
  command recv port cmdIn
  product request port productRequestOut
  param set port prmSetOut
  param get port prmGetOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  time get port timeGetOut
  product get port productGetOut
  text event port textEventOut
  product send port productSendOut
  event port eventOut
  telemetry port tlmOut
  guarded input port pi0: [2] M.P7
  async input port pi1: [3] K.AaP10
  guarded input port pi2: [2] M.P8
  output port po3: M.N.P9
  telemetry ch0: I8 id 0x0
  telemetry ch1: M.A3 update on change
  telemetry ch2: U16
  telemetry ch3: M.A3 update on change
  telemetry ch4: I16
  telemetry ch5: U32 id 0xF update on change
  telemetry ch6: F64 id 0x12
  telemetry ch7: M.A3 id 0x15
  telemetry ch8: F32
  telemetry ch9: U64 update on change
  telemetry ch10: U8 id 0x1E update on change
  telemetry ch11: M.N.A1 update on change
  telemetry ch12: I8
  telemetry ch13: I16 id 0x27 update on change
  telemetry ch14: F32 id 0x2A
  telemetry ch15: U32 update on change
  telemetry ch16: U32 id 0x30
  telemetry ch17: M.E6 update on change
  telemetry ch18: M.A3 id 0x36
  telemetry ch19: M.A3 update on change
  telemetry ch20: M.E6 id 0x3C update on change
  telemetry ch21: M.A3 update on change
  telemetry ch22: I32 id 0x42
  telemetry ch23: I32
  telemetry ch24: U32 id 0x48
  telemetry ch25: M.A5 id 0x4B update on change
  telemetry ch26: K.S2 id 0x4E
  telemetry ch27: I16 id 0x51 update on change
  telemetry ch28: I16
  telemetry ch29: I32 id 0x57
  telemetry ch30: bool id 0x5A
  telemetry ch31: I32 id 0x5D update on change
  telemetry ch32: M.A3 id 0x60
  telemetry ch33: I32
  event ev0(a0: M.E6, a1: M.N.A1) severity activity high format "e {} {}"
  event ev1(a0: M.N.A1, a1: I32) severity warning low format "e {} {}"
  event ev2() severity activity high id 0x6 format "e"
  guarded command cmd0(a0: bool)
  guarded command cmd1(a0: M.E6)
  async command cmd2()
  guarded command cmd3(a0: I32, a1: bool)
  async command cmd4()
  async command cmd5()
  guarded command cmd6()
  param prm0: I32 default 1
  param prm1: I16 default 1
  product record rec0: M.E6
  product record rec1: M.E6 id 0x3
  product record rec2: string size 17
  product record rec3: M.N.A1
  product record rec4: I32 array
  product record rec5: M.A5 id 0xF
  product record rec6: M.E6 array
  product record rec7: M.A3 id 0x15
  product record rec8: U16
  product container cont0
}
}
module M {
module N {
instance i54: C23 base id 0x1F0000
}
}
module M {
queued component C18 {
  telemetry port tlmOut
  text event port textEventOut
  product send port productSendOut
  param get port prmGetOut
  command resp port cmdResponseOut
  time get port timeGetOut
  product get port productGetOut
  command recv port cmdIn
  product request port productRequestOut
  command reg port cmdRegOut
  event port eventOut
  sync product recv port productRecvIn
  param set port prmSetOut
  telemetry ch14: U64 update on change
  guarded command cmd5(a0: bool, a1: F32)
  event ev1(a0: K.S2, a1: M.A5) severity activity high format "e {} {}"
  product container cont26
  param prm31: I8 default 1
  event ev9(a0: I16) severity diagnostic format "e {}"
  async command cmd8()
  telemetry ch30: U8 update on change
  param prm16: U32 default 1
  event ev19() severity activity high format "e"
  param prm1: F64 default 1
  event ev29() severity warning low format "e"
  async input port pi4: [3] M.N.P9
  telemetry ch33: U16 update on change
  telemetry ch18: M.E6 update on change
  product container cont13
  param prm17: U16 default 1
  event ev13() severity diagnostic format "e"
  telemetry ch26: U16
  event ev23(a0: bool) severity activity high format "e {}"
  telemetry ch7: I8 update on change
  product container cont27
  event ev2(a0: M.A5, a1: string) severity diagnostic format "e {} {}"
  guarded input port pi0: P11
  product container cont25
  event ev21(a0: U64) severity activity high format "e {}"
  param prm13: I8 default 1
  event ev3(a0: I8) severity activity high format "e {}"
  product container cont33
  param prm15: U32 default 1
  telemetry ch20: M.N.A1
  product container cont4
  async command cmd2(a0: U64, a1: M.A3)
  param prm21: U8 default 1
  event ev6(a0: M.A5) severity warning low format "e {}"
  param prm25: F32 default 1
  telemetry ch10: U64 update on change
  product container cont23
  param prm27: I8 default 1
  param prm24: I64 default 1
  param prm12: U32 default 1
  param prm14: I32 default 1
  sync command cmd10()
  product container cont8
  product container cont32
  param prm33: U8 default 1
  sync command cmd7(a0: U16, a1: I8)
  product container cont2
  output port po1: [2] M.P8
  product container cont15
  product container cont28
  param prm22: U16 default 1
  telemetry ch11: I8
  event ev17() severity diagnostic format "e"
  event ev11() severity activity high format "e"
  param prm19: I16 default 1
  product container cont18
  param prm10: U8 default 1
  param prm29: U64 default 1
  telemetry ch21: I64 update on change
  telemetry ch15: F64
  event ev24(a0: I8, a1: M.E6) severity warning low format "e {} {}"
  telemetry ch28: U32
  param prm11: I64 default 1
  product record rec0: U64
  param prm0: U64 default 1
  product container cont5
  product container cont22
  param prm20: I64 default 1
  event ev25() severity activity high format "e"
  telemetry ch9: I8 update on change
  event ev10() severity activity high format "e"
  event ev28(a0: M.E6) severity activity high format "e {}"
  telemetry ch6: M.N.A1 update on change
  param prm23: U64 default 1
  event ev20(a0: M.A3, a1: M.A3) severity warning low format "e {} {}"
  product container cont16
  param prm4: I64 default 1
  event ev5() severity diagnostic format "e"
  telemetry ch13: U64 update on change
  telemetry ch31: I16 update on change
  param prm2: U16 default 1
  event ev0() severity warning low format "e"
  event ev8(a0: M.N.A1, a1: F64) severity activity high format "e {} {}"
  product container cont9
  param prm6: U32 default 1
  event ev33(a0: M.A3, a1: M.E6) severity warning low format "e {} {}"
  event ev18(a0: M.A5) severity diagnostic format "e {}"
  event ev4(a0: F64, a1: M.E6) severity warning low format "e {} {}"
  param prm32: I16 default 1
  product container cont11
  telemetry ch27: K.S2
  param prm7: I32 default 1
  event ev26(a0: U16, a1: U8) severity warning low format "e {} {}"
  guarded command cmd3(a0: F32, a1: M.E6)
  product container cont20
  telemetry ch22: bool update on change
  telemetry ch25: U16 update on change
  product container cont3
  param prm8: U8 default 1
  param prm28: U32 default 1
  event ev30(a0: M.N.A1) severity warning low format "e {}"
  telemetry ch23: I32
  telemetry ch2: M.N.A1
  product container cont1
  product container cont10
  param prm3: F64 default 1
  param prm9: I32 default 1
  sync command cmd9()
  telemetry ch4: U16
  telemetry ch12: I64
  product container cont24
  product container cont21
  internal port ip0(a0: I64, a1: bool)
  event ev12() severity diagnostic format "e"
  guarded command cmd0()
  telemetry ch3: M.A3 update on change
  param prm5: F32 default 1
  event ev16() severity diagnostic format "e"
  product container cont17
  telemetry ch29: U32
  product container cont12
  sync command cmd4(a0: M.E6, a1: string size 13)
  sync input port pi3: M.N.P9
  product container cont29
  output port po2: [2] M.N.P12
  telemetry ch17: F64
  telemetry ch0: K.S2
  event ev32(a0: F32) severity activity high format "e {}"
  telemetry ch5: M.E6
  sync command cmd6(a0: M.A5)
  event ev22(a0: I16) severity diagnostic format "e {}"
  telemetry ch19: I16 update on change
  telemetry ch24: I64 update on change
  product container cont0
  event ev7(a0: M.E6) severity activity high format "e {}"
  telemetry ch32: U64 update on change
  product container cont7
  product container cont19
  event ev15() severity activity high format "e"
  param prm30: I64 default 1
  telemetry ch16: I16
  event ev31() severity activity high format "e"
  event ev14(a0: M.N.A1, a1: I8) severity activity high format "e {} {}"
  product container cont14
  telemetry ch8: M.N.A1 update on change
  product container cont30
  param prm18: U16 default 1
  event ev27(a0: M.A5, a1: U32) severity warning low format "e {} {}"
  telemetry ch1: I32 update on change
  product container cont6
  product container cont31
  async command cmd1(a0: I16, a1: M.A3)
  sync command cmd11(a0: I32)
  param prm26: U32 default 1
}
}
module M {
instance i33: M.C21 base id 0xA0000 queue size 10
}
interface If14 {
  output port x1o0: M.P8
  guarded input port x1i1: [6] M.P7
  guarded input port x1i2: M.N.P12
  sync input port x1i3: [3] M.N.P9
  output port x1o4: [2] M.N.P9
}
module M {
module N {
instance i41: M.C21 base id 0x120000 queue size 10
}
}
module M {
instance i36: BBC19 base id 0xD0000
}
