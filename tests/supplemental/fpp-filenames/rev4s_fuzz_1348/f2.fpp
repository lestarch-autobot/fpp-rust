module M {
enum E4: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
module M {
passive component C13 {
  product request port productRequestOut
  command reg port cmdRegOut
  command recv port cmdIn
  event port eventOut
  product get port productGetOut
  product send port productSendOut
  sync product recv port productRecvIn
  text event port textEventOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  param get port prmGetOut
  time get port timeGetOut
  param set port prmSetOut
  product container cont2
  sync input port pi6: [3] M.P8
  product container cont3
  product container cont1
  param prm3: I32 default 1
  telemetry ch6: I32
  output port po2: [3] M.P8
  param prm9: I64 default 1
  product record rec11: M.N.E2
  param prm7: U64 default 1
  product container cont4
  product record rec4: M.E4
  telemetry ch1: U64 update on change
  param prm24: U16 default 1
  product container cont10
  param prm14: U64 default 1
  product container cont9
  param prm23: I16 default 1
  param prm10: F64 default 1
  product container cont11
  param prm21: U64 default 1
  guarded input port pi3: [3] M.P8
  param prm25: F32 default 1
  param prm28: I16 default 1
  product record rec9: M.N.E2
  product container cont8
  product record rec10: I32
  output port po9: [3] M.P8
  param prm22: I64 default 1
  product container cont5
  param prm1: U16 default 1
  param prm8: U8 default 1
  param prm26: U8 default 1
  param prm4: U16 default 1
  param prm32: F64 default 1
  telemetry ch8: I16 update on change
  telemetry ch7: I64 update on change
  param prm0: U32 default 1
  param prm2: U8 default 1
  telemetry ch11: I64 update on change
  import M.If10
  event ev4() severity diagnostic format "e"
  sync input port pi4: [3] M.P8
  param prm13: U16 default 1
  guarded input port pi10: M.P8
  product container cont0
  output port po0: M.P8
  param prm27: I32 default 1
  product record rec3: M.E4
  telemetry ch5: U32 update on change
  param prm17: I64 default 1
  param prm20: I64 default 1
  product record rec7: M.E4
  sync input port pi5: M.P8
  param prm19: F32 default 1
  product record rec8: M.E4
  product record rec2: M.N.E2
  telemetry ch0: M.N.E2 update on change
  param prm12: I32 default 1
  param prm29: F32 default 1
  import K.AaIf11
  param prm5: I32 default 1
  param prm18: I64 default 1
  product container cont6
  telemetry ch9: U16 update on change
  event ev2(a0: M.E4) severity activity high format "e {}"
  product record rec5: U64 array
  telemetry ch2: I16
  event ev0() severity warning low format "e"
  product record rec0: F64
  param prm6: U32 default 1
  param prm16: I8 default 1
  event ev3(a0: K.S7) severity warning low format "e {}"
  param prm31: I16 default 1
  product record rec1: M.E4
  telemetry ch4: K.S7
  output port po11: [2] M.P8
  param prm11: I16 default 1
  output port po1: [6] M.P8
  event ev1() severity diagnostic format "e"
  param prm30: U64 default 1
  output port po7: M.P8
  param prm15: F64 default 1
  product container cont7
  telemetry ch10: U32
  sync input port pi8: M.P8
  telemetry ch3: F32
  product record rec6: U8
  event ev5() severity diagnostic format "e"
}
}
instance i18: M.C12 base id 0x50000
module K {
interface AaIf11 {
  sync input port x1i0: [2] M.P8
  output port x1o1: M.P8
  guarded input port x1i2: M.P8
  output port x1o3: [6] M.P8
  output port x1o4: M.P8
  output port x1o5: [2] M.P8
  output port x1o6: [3] M.P8
  guarded input port x1i7: [3] M.P8
  output port x1o8: [2] M.P8
  output port x1o9: [3] M.P8
  sync input port x1i10: [1] M.P8
  output port x1o11: [6] M.P8
}
}
module M {
deployment topology Top52 {
  instance M.N.i32
  instance M.i28
  instance i44
  instance i37
  instance M.i45
  instance M.N.i21
  instance M.N.i34
  instance M.N.i33
  instance i18
  instance i40
  instance M.Aai39
  instance K.i22
  connections G0 {
    M.i45.po2 -> M.N.i21.x1i7
    M.i28.po4 -> i18.pi11
    i37.x1o1 -> M.N.i34.x0i10[0]
    M.N.i32.po2 -> i40.x0i1[0]
    i40.po1 -> i18.pi5
    M.N.i33.x1o6 -> M.N.i21.x1i0
    M.i45.po6 -> M.N.i34.pi8[0]
    M.N.i32.po2[1] -> M.N.i34.pi5
    M.N.i34.x1o8 -> i37.pi10[0]
    M.N.i21.po7[0] -> i37.pi5[0]
    M.Aai39.x1o1 -> i44.pi10[2]
    i44.po2 -> i40.x0i11
  }
  connections G1 {
    i18.po0 -> M.N.i34.x1i10
    M.i45.po8 -> M.N.i33.x0i0[0]
    i44.po1[0] -> M.N.i33.x0i5[1]
    M.i28.po8 -> M.Aai39.x0i7
    M.N.i32.po1 -> M.N.i32.pi11
    i18.po1[0] -> M.Aai39.pi10
    i37.x1o5 -> i40.pi6
    M.N.i32.po0[0] -> i40.x0i3[5]
    i18.po8 -> i40.pi3
    i18.po6[0] -> M.Aai39.x0i4
    M.N.i33.x0o2 -> i40.x0i9[0]
    K.i22.po1 -> M.N.i34.x1i0
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.i45.ch9
      M.i28.ch11
      M.i28.ch7
      M.i28.ch11
    }
    packet Pk1 id 2 group 2 {
      i44.ch8
      K.i22.ch6
      M.N.i34.ch10
    }
    packet Pk2 id 4 group 3 {
      i37.ch1
      M.i28.ch2
      i40.ch0
    }
    packet Pk3 id 6 group 1 {
      i40.ch2
      M.N.i21.ch11
      i40.ch5
    }
    packet Pk4 id 8 group 2 {
      M.Aai39.ch2
      M.i28.ch6
      i18.ch2
    }
    packet Pk5 group 3 {
      i44.ch5
      M.i45.ch2
      M.i28.ch8
    }
    packet Pk6 group 3 {
      M.N.i21.ch4
      M.N.i33.ch6
      M.N.i21.ch3
    }
    packet Pk7 id 14 group 2 {
      M.N.i21.ch2
      M.N.i34.ch1
      M.i45.ch11
    }
    packet Pk8 id 16 group 3 {
      M.Aai39.ch4
      M.N.i33.ch8
      i44.ch7
    }
    packet Pk9 group 0 {
      M.i45.ch10
      M.N.i34.ch5
      M.i45.ch6
    }
    packet Pk10 id 20 group 1 {
      M.Aai39.ch7
      i18.ch6
      M.i45.ch1
    }
    packet Pk11 id 22 group 0 {
      i18.ch0
      K.i22.ch2
      i44.ch3
      K.i22.ch2
    }
    packet Pk12 id 24 group 3 {
      M.N.i34.ch7
      M.i28.ch0
      M.i45.ch7
    }
    packet Pk13 group 3 {
      i37.ch6
      M.N.i32.ch3
      M.N.i32.ch11
    }
    packet Pk14 id 28 group 0 {
      M.N.i34.ch9
      K.i22.ch1
      i37.ch7
    }
    packet Pk15 id 30 group 0 {
      M.Aai39.ch9
      M.i28.ch5
      M.N.i21.ch0
    }
    packet Pk16 id 32 group 2 {
      M.N.i21.ch10
      M.N.i32.ch0
      M.N.i33.ch9
    }
    packet Pk17 group 2 {
      i40.ch4
      K.i22.ch5
      M.N.i34.ch6
      M.N.i34.ch6
    }
    packet Pk18 id 36 group 3 {
      M.N.i33.ch2
      M.i45.ch4
      M.i28.ch4
    }
    packet Pk19 id 38 group 0 {
      M.i28.ch10
      i18.ch1
      M.N.i33.ch4
    }
    packet Pk20 id 40 group 3 {
      i44.ch4
      M.N.i33.ch7
      M.N.i33.ch3
    }
    packet Pk21 group 3 {
      M.N.i21.ch5
      M.N.i32.ch5
      M.i28.ch3
    }
    packet Pk22 group 3 {
      i18.ch9
      i40.ch9
      i40.ch11
    }
    packet Pk23 id 46 group 1 {
      K.i22.ch8
      M.N.i21.ch7
      i18.ch7
    }
    packet Pk24 group 3 {
      i18.ch10
      K.i22.ch7
      i44.ch9
    }
    packet Pk25 group 2 {
      i40.ch10
      M.Aai39.ch10
      i18.ch3
    }
    packet Pk26 id 52 group 2 {
      M.N.i21.ch1
      i40.ch7
    }
    packet Pk27 group 3 {
      K.i22.ch9
      M.i45.ch3
    }
    packet Pk28 group 0 {
      i37.ch2
      M.N.i21.ch8
    }
    packet Pk29 id 58 group 1 {
      M.N.i33.ch10
      K.i22.ch10
    }
    packet Pk30 group 3 {
      i44.ch6
      M.N.i34.ch4
      M.N.i34.ch4
    }
    packet Pk31 id 62 group 2 {
      M.i45.ch0
      M.N.i34.ch8
    }
    packet Pk32 group 3 {
      M.N.i32.ch10
      i44.ch11
    }
  } omit {
    M.Aai39.ch8
    M.i28.ch9
    i44.ch10
    i18.ch11
    K.i22.ch3
    M.i45.ch5
    i37.ch4
    M.Aai39.ch11
    K.i22.ch4
    M.N.i32.ch6
    M.Aai39.ch3
    i40.ch8
    M.N.i34.ch0
    M.Aai39.ch6
    i37.ch10
    i40.ch1
    i18.ch5
    i37.ch8
    M.N.i21.ch6
    M.i28.ch1
    K.i22.ch0
    M.N.i32.ch4
    M.N.i32.ch9
    i44.ch2
    M.N.i34.ch11
    M.N.i33.ch5
    i40.ch6
    K.i22.ch11
    i37.ch5
    M.N.i21.ch9
    i18.ch8
    M.N.i33.ch11
    M.N.i33.ch1
    M.Aai39.ch0
    M.N.i34.ch3
    M.N.i32.ch2
    i37.ch11
    i18.ch4
    M.N.i34.ch2
    M.N.i32.ch7
    M.i45.ch8
    i40.ch3
    M.N.i32.ch1
    M.N.i33.ch0
    i44.ch0
    i37.ch3
    M.Aai39.ch1
    i44.ch1
    M.N.i32.ch8
    i37.ch9
    i37.ch0
    M.Aai39.ch5
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      M.i45.ch7
      M.N.i34.ch11
      i44.ch7
      M.N.i21.ch7
      i44.ch4
      M.N.i32.ch1
      M.Aai39.ch7
      M.N.i21.ch3
      M.i28.ch5
    }
    packet Pk1 group 0 {
      i37.ch1
      i44.ch9
      i40.ch2
      M.i45.ch6
      M.N.i32.ch5
      i37.ch2
      M.N.i21.ch11
      M.i28.ch11
      M.N.i33.ch2
    }
    packet Pk2 id 4 group 3 {
      M.N.i34.ch9
      M.N.i34.ch6
      M.N.i34.ch10
      M.i28.ch3
      M.N.i21.ch6
      i18.ch2
      M.i45.ch0
      M.N.i34.ch8
    }
    packet Pk3 group 0 {
      K.i22.ch7
      i18.ch8
      i40.ch8
      M.N.i32.ch3
      M.N.i32.ch4
      M.i28.ch2
      M.i28.ch4
      M.N.i33.ch5
    }
    packet Pk4 id 8 group 3 {
      M.N.i32.ch6
      M.N.i33.ch6
      K.i22.ch0
      M.N.i33.ch7
      M.Aai39.ch8
      i44.ch0
      i37.ch9
      i37.ch3
    }
    packet Pk5 id 10 group 3 {
      i40.ch0
      i40.ch7
      K.i22.ch4
      i44.ch5
      M.N.i32.ch11
      i40.ch5
      i40.ch4
      i18.ch10
    }
    packet Pk6 id 12 group 3 {
      K.i22.ch10
      i37.ch6
      M.i45.ch1
      i44.ch1
      i44.ch2
      M.Aai39.ch3
      M.i45.ch5
      M.N.i33.ch8
    }
    packet Pk7 id 14 group 0 {
      M.Aai39.ch2
      i37.ch5
      M.N.i21.ch0
      M.N.i33.ch1
      K.i22.ch3
      M.N.i32.ch0
      M.i45.ch8
      M.N.i21.ch10
    }
    packet Pk8 group 2 {
      M.i28.ch10
      i40.ch1
      M.N.i34.ch1
      M.N.i33.ch0
      M.N.i33.ch11
      M.N.i34.ch5
      i18.ch9
      M.N.i33.ch9
    }
  } omit {
    M.N.i21.ch1
    M.N.i34.ch2
    M.N.i33.ch4
    M.N.i34.ch3
    M.N.i33.ch10
    i44.ch6
    M.i28.ch7
    i37.ch8
    i44.ch3
    i44.ch8
    i40.ch6
    M.Aai39.ch10
    M.i28.ch9
    M.N.i34.ch7
    i18.ch4
    i44.ch10
    M.Aai39.ch11
    M.N.i21.ch5
    K.i22.ch5
    M.i45.ch3
    M.N.i21.ch4
    M.N.i21.ch9
    M.i28.ch1
    M.Aai39.ch1
    M.N.i34.ch4
    M.i45.ch9
    M.i45.ch11
    M.i45.ch2
    M.i28.ch6
    M.Aai39.ch5
    M.i28.ch8
    K.i22.ch6
    K.i22.ch8
    M.i45.ch10
    M.N.i32.ch2
    i18.ch5
    K.i22.ch9
    i40.ch9
    i44.ch11
    i40.ch3
    i37.ch0
    M.N.i32.ch8
    M.N.i34.ch0
    i37.ch4
    M.Aai39.ch6
    i18.ch11
    M.N.i21.ch8
    M.N.i32.ch10
    i18.ch1
    M.N.i32.ch7
    i18.ch6
    i37.ch7
    M.Aai39.ch4
    i18.ch0
    M.N.i33.ch3
    i40.ch11
    i18.ch3
    M.N.i32.ch9
    M.i45.ch4
    M.N.i21.ch2
    K.i22.ch2
    K.i22.ch11
    M.i28.ch0
    i18.ch7
    K.i22.ch1
    M.Aai39.ch0
    i37.ch11
    i40.ch10
    M.Aai39.ch9
    i37.ch10
  }
}
}
module M {
instance i14: M.C13 base id 0x10000
}
topology Top51 {
  instance M.N.i41
  instance M.N.i32
  instance i40
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    unmatched M.N.i32.po8[0] -> M.N.i41.x0i5
    unmatched i40.x1o6 -> M.N.i41.x0i9
    M.N.i41.x1o3 -> i40.pi8[0]
    unmatched i40.x1o1[0] -> i40.pi5
    unmatched M.N.i32.po0[0] -> i40.x1i2
    unmatched M.N.i41.po9 -> M.N.i41.x1i2
    unmatched M.N.i32.po4 -> M.N.i32.pi3
    i40.x1o9 -> M.N.i41.x0i1
    unmatched M.N.i41.po2[0] -> i40.x0i9
    unmatched i40.x0o2[0] -> M.N.i41.pi5[0]
  }
  connections G1 {
    unmatched M.N.i41.po1[0] -> M.N.i41.x0i1[0]
    i40.po2 -> i40.x0i10[0]
    M.N.i41.x1o9[0] -> M.N.i41.x0i11
    M.N.i41.po2 -> M.N.i41.pi10
    i40.po0 -> i40.x1i0[0]
    unmatched M.N.i41.x1o3 -> M.N.i41.x0i11
    unmatched M.N.i32.po4[1] -> i40.x0i11[1]
    i40.x1o3 -> i40.x0i6[0]
    M.N.i41.x1o6 -> M.N.i41.x0i1[0]
    i40.x1o8[0] -> M.N.i32.pi9
    unmatched i40.x1o3 -> i40.x0i4
    i40.po11 -> M.N.i41.x0i6
    M.N.i41.po0 -> M.N.i41.pi5
    i40.po11 -> i40.x0i8[0]
    M.N.i41.po9 -> M.N.i41.x0i7
    M.N.i41.po7 -> M.N.i41.x0i7
    unmatched M.N.i41.x1o6[1] -> i40.pi3[0]
    i40.x1o9 -> M.N.i41.pi4
    unmatched M.N.i41.po2[2] -> M.N.i41.x1i7
    unmatched i40.x1o3 -> M.N.i41.pi10
    i40.x1o11 -> M.N.i41.x1i2
    M.N.i41.x1o11[0] -> M.N.i41.x0i9[0]
    unmatched M.N.i32.po6 -> M.N.i41.pi8
    M.N.i41.x1o9 -> i40.x0i6
    M.N.i41.x1o6[2] -> M.N.i41.x1i0
    unmatched i40.po7 -> M.N.i41.x0i0
  }
  connections G2 {
    i40.x1o11 -> M.N.i32.pi7[3]
    M.N.i41.x1o8[0] -> i40.pi5[0]
    M.N.i41.po1 -> M.N.i32.pi7[4]
  }
  connections G3 {
    unmatched i40.x1o8 -> M.N.i41.x1i2[0]
    i40.po9[0] -> i40.x0i1
    unmatched i40.po1[0] -> M.N.i41.x0i8
    unmatched M.N.i32.po2[0] -> M.N.i41.x0i5
    M.N.i41.x1o5 -> i40.x1i10
    unmatched M.N.i41.po11 -> M.N.i41.x0i0[0]
    i40.x0o2 -> M.N.i41.x0i10
    unmatched i40.po1 -> i40.x0i7
  }
  connections G4 {
    i40.x1o6 -> M.N.i41.x0i0
    i40.x1o11[2] -> i40.x0i5[1]
    i40.x1o11 -> i40.x0i0
    unmatched M.N.i32.po2 -> M.N.i41.x0i8[0]
    unmatched M.N.i41.x1o5 -> M.N.i32.pi11[2]
    M.N.i41.x1o4 -> i40.pi4[0]
    M.N.i32.po2 -> i40.pi3[1]
    M.N.i32.po1 -> M.N.i41.x1i0[0]
  }
}
module M {
instance i42: M.C12 base id 0x1D0000
}
instance i44: M.C12 base id 0x1F0000
module M {
instance i36: M.C13 base id 0x170000
}
module M {
instance i30: M.C12 base id 0x110000
}
module M {
deployment topology Top48 {
  instance M.i45
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog { M.i45 }
  command connections instance Fx.cmdDisp { M.i45 }
  param connections instance Fx.prmDb
  telemetry connections instance Fx.tlmDb
  connections G0 {
    M.i45.po1[0] -> M.i45.pi3
    M.i45.po8 -> M.i45.pi11
    M.i45.po6[0] -> M.i45.pi11
    M.i45.po2 -> M.i45.pi5
    M.i45.po1 -> M.i45.pi11[0]
    M.i45.po0 -> M.i45.pi11
    M.i45.po2 -> M.i45.pi11
    M.i45.po4[0] -> M.i45.pi10
  }
  connections G1 {
    M.i45.po2 -> M.i45.pi11[2]
    M.i45.po4 -> M.i45.pi5[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.i45.ch4
      M.i45.ch10
    }
    packet Pk1 id 2 group 1 {
      M.i45.ch11
      M.i45.ch5
    }
  } omit {
    M.i45.ch7
    M.i45.ch0
    M.i45.ch2
    M.i45.ch1
    M.i45.ch6
    M.i45.ch3
    M.i45.ch9
    M.i45.ch8
  }
}
}
module K {
dictionary struct S7 { f1: I32, f15: bool, f8: F64, f7: [3] M.E4, f2: [1] U32, f5: string size 12, f11: I32, f22: I64, f17: F32, f28: M.E4, f14: U8, f29: M.E4, f0: [1] M.N.E2, f24: U32, f20: bool, f21: M.N.E2, f18: F32, f26: U8, f23: M.N.E2, f10: M.N.E2, f9: I8, f12: I8, f25: [1] U16, f27: M.E4, f6: [3] F64, f3: M.E4, f31: U32, f30: M.N.E2, f19: [1] M.N.E2, f16: I8, f4: I64, f13: U8, f32: U16 }
}
module M {
instance i28: M.C12 base id 0xF0000
}
