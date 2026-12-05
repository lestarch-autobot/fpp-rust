module M {
module N {
dictionary enum E4 { K0, K1 }
}
}
module M {
module N {
dictionary enum E4 { K0, K1 }
}
}
module M {
module N {
port AaP11(a0: F64, a1: I32)
}
}
module M {
dictionary enum E2: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
module M {
module N {
port BBP12(ref a0: string, a1: U8)
}
}
module M {
port P10(a0: M.E2)
}
module M {
dictionary constant c1 = 4
}
module M {
port P8(a0: K.E3, a1: string)
}
module M {
interface If15 {
  output port x1o0: M.P13
  output port x1o1: [2] M.P8
  output port x1o2: [3] M.N.AaP11
  output port x1o3: [6] M.P8
  output port x1o4: [3] M.P13
  output port x1o5: [6] M.N.AaP11
  output port x1o6: M.P10
  output port x1o7: [2] M.P8
  sync input port x1i8: [3] M.N.AaP11
}
}
interface If14 {
  output port x0o0: [3] M.N.AaP11
  output port x0o1: [3] M.N.AaP11
  guarded input port x0i2: M.N.AaP11
  output port x0o3: M.N.BBP12
  guarded input port x0i4: M.N.BBP12
  output port x0o5: [1] M.P8
  guarded input port x0i6: [3] M.P10
  sync input port x0i7: [6] M.N.AaP11
  guarded input port x0i8: [2] M.P8
  sync input port x0i9: M.N.BBP12
  sync input port x0i10: [6] M.P10
  output port x0o11: K.BBP9
}
module M {
deployment topology Top25 {
  instance M.N.i20
  instance M.i22
  import M.Top23
  instance M.i17
  instance M.i18
  instance M.i21
  instance M.i19
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  telemetry connections instance Fx.tlmDb
  text event connections instance Fx.txtLog { M.i17, M.i21, M.N.i20, M.i18, M.i19, M.i22 }
  command connections instance Fx.cmdDisp
  connections G0 {
    M.i19.x0o1 -> M.i21.x1i8
    M.i21.x1o3[0] -> M.N.i20.pi24
    M.i19.po22[0] -> M.i17.pi27
    M.i19.x1o2 -> M.i19.x0i7
    M.i17.po5 -> M.i18.pi10
    M.i19.x0o5 -> M.N.i20.pi24
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.i17.ch18
      M.i22.ch18
      M.i17.ch16
      M.N.i20.ch2
      M.i21.ch3
      M.N.i20.ch9
    }
    packet Pk1 group 0 {
      M.i18.ch14
      M.i21.ch12
      M.i19.ch7
      M.i19.ch5
      M.N.i20.ch22
      M.i18.ch8
    }
    packet Pk2 id 4 group 0 {
      M.i17.ch17
      M.i19.ch29
      M.i21.ch4
      M.i21.ch22
      M.i22.ch31
      M.i21.ch25
    }
    packet Pk3 group 0 {
      M.i21.ch0
      M.i22.ch29
      M.N.i20.ch6
      M.i22.ch5
      M.i21.ch14
      M.i21.ch31
    }
    packet Pk4 id 8 group 3 {
      M.i21.ch7
      M.i21.ch21
      M.i18.ch13
      M.i21.ch18
      M.N.i20.ch10
    }
    packet Pk5 id 10 group 2 {
      M.i18.ch19
      M.i17.ch28
      M.i18.ch24
      M.i19.ch25
      M.N.i20.ch20
    }
  } omit {
    M.i17.ch25
    M.i21.ch1
    M.i18.ch18
    M.N.i20.ch18
    M.i22.ch10
    M.i21.ch26
    M.i19.ch28
    M.i22.ch11
    M.i19.ch30
    M.N.i20.ch7
    M.i18.ch5
    M.i22.ch9
    M.i17.ch32
    M.i19.ch1
    M.i19.ch16
    M.i22.ch12
    M.i22.ch22
    M.i21.ch5
    M.i22.ch28
    M.i18.ch17
    M.i21.ch24
    M.i17.ch2
    M.i18.ch26
    M.i19.ch13
    M.i22.ch26
    M.i18.ch7
    M.i21.ch20
    M.i17.ch23
    M.i22.ch13
    M.i22.ch32
    M.i21.ch10
    M.N.i20.ch28
    M.i19.ch3
    M.i17.ch1
    M.i22.ch15
    M.i19.ch18
    M.i18.ch9
    M.i18.ch20
    M.i19.ch27
    M.N.i20.ch17
    M.i22.ch16
    M.N.i20.ch30
    M.i22.ch25
    M.i18.ch23
    M.i17.ch31
    M.N.i20.ch4
    M.i19.ch23
    M.N.i20.ch5
    M.i18.ch12
    M.i22.ch6
    M.i22.ch14
    M.N.i20.ch8
    M.i19.ch9
    M.i22.ch0
    M.i18.ch31
    M.i17.ch22
    M.i21.ch11
    M.i17.ch8
    M.N.i20.ch31
    M.i18.ch22
    M.i22.ch27
    M.i19.ch12
    M.N.i20.ch27
    M.i17.ch3
    M.i21.ch28
    M.i17.ch30
    M.i19.ch14
    M.i21.ch17
    M.i21.ch30
    M.i17.ch9
    M.i18.ch30
    M.i19.ch31
    M.i21.ch2
    M.i18.ch27
    M.N.i20.ch15
    M.i19.ch24
    M.i21.ch29
    M.i17.ch26
    M.N.i20.ch23
    M.i18.ch25
    M.i19.ch21
    M.i17.ch21
    M.i19.ch22
    M.i19.ch26
    M.i19.ch4
    M.i17.ch13
    M.i19.ch8
    M.i22.ch1
    M.N.i20.ch29
    M.i22.ch4
    M.i18.ch6
    M.i17.ch15
    M.i19.ch19
    M.i18.ch32
    M.i21.ch9
    M.i17.ch4
    M.i18.ch11
    M.i21.ch32
    M.N.i20.ch14
    M.i21.ch6
    M.i21.ch13
    M.i18.ch4
    M.i21.ch23
    M.i22.ch17
    M.i19.ch11
    M.i22.ch2
    M.N.i20.ch21
    M.N.i20.ch0
    M.i17.ch0
    M.i17.ch11
    M.i22.ch30
    M.i17.ch29
    M.i22.ch24
    M.N.i20.ch16
    M.N.i20.ch11
    M.i19.ch20
    M.i18.ch10
    M.i18.ch29
    M.i17.ch20
    M.i21.ch27
    M.i22.ch7
    M.i17.ch10
    M.i22.ch8
    M.i18.ch28
    M.i22.ch23
    M.N.i20.ch3
    M.i19.ch15
    M.N.i20.ch24
    M.N.i20.ch32
    M.N.i20.ch1
    M.i19.ch32
    M.i22.ch3
    M.i21.ch16
    M.i17.ch14
    M.i19.ch10
    M.i17.ch24
    M.i18.ch15
    M.i17.ch27
    M.i18.ch16
    M.N.i20.ch26
    M.i19.ch17
    M.i17.ch5
    M.i19.ch0
    M.N.i20.ch19
    M.N.i20.ch25
    M.N.i20.ch12
    M.i17.ch12
    M.i17.ch7
    M.N.i20.ch13
    M.i18.ch3
    M.i18.ch2
    M.i21.ch19
    M.i18.ch1
    M.i21.ch8
    M.i22.ch20
    M.i18.ch21
    M.i17.ch6
    M.i18.ch0
    M.i17.ch19
    M.i21.ch15
    M.i22.ch21
    M.i19.ch6
    M.i22.ch19
    M.i19.ch2
  }
}
}
module M {
instance i18: C16 base id 0x20000 queue size 10
}
module M {
instance i17: C16 base id 0x10000 queue size 10
}
module M {
module N {
deployment topology Top24 {
  instance M.i21
  instance M.i19
  instance M.i17
  import M.Top23
  instance M.i22
  instance M.N.i20
  instance M.i18
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
  text event connections instance Fx.txtLog
  connections G0 {
    M.i17.po18 -> M.i19.x0i6
    M.i19.x1o2[0] -> M.N.i20.x1i8[2]
    M.i21.po9[0] -> M.i17.x0i4[0]
    M.i18.x1o0 -> M.i18.pi32[0]
    M.i19.po9 -> M.i17.pi1[1]
  }
  connections G1 {
    M.i17.po6 -> M.i22.x0i8[1]
    M.i18.x1o4 -> M.i21.pi32
  }
  connections G2 {
    M.i21.po5[0] -> M.i19.pi32[0]
    M.i18.x1o2[0] -> M.i21.x0i7
    M.i19.po18 -> M.i19.pi29
    M.i22.po28 -> M.i18.pi27
    M.i19.x1o6[0] -> M.i18.x0i6
    M.i21.po8 -> M.i17.pi32
    M.N.i20.po18 -> M.i17.pi15[4]
    M.N.i20.po16 -> M.N.i20.pi27
    M.i17.po28 -> M.i19.pi27[2]
    M.N.i20.po3 -> M.i21.pi10[0]
    M.i21.po22 -> M.i22.pi27
    M.N.i20.po9 -> M.i18.x0i4[0]
  }
  connections G3 {
    M.N.i20.po16 -> M.i17.pi27
    M.i18.x1o6[0] -> M.i22.pi11
    M.i17.x0o11 -> M.i18.pi27
    M.i21.po18 -> M.i22.pi11[0]
    M.i22.po9 -> M.i17.x0i4[0]
    M.i19.po20 -> M.i19.pi27
    M.i22.x1o2 -> M.i18.pi0[0]
    M.i22.x1o7[0] -> M.i19.pi24
    M.i17.x0o1 -> M.N.i20.pi0
    M.i17.po16 -> M.i18.pi27
    M.N.i20.po31 -> M.i18.x0i4
    M.i17.po9[0] -> M.i22.x0i4
    M.i18.x0o0 -> M.i21.pi0[0]
    M.i17.po16 -> M.N.i20.pi27
    M.i22.po31[0] -> M.i22.x0i9
    M.i21.po6 -> M.i18.pi7[2]
    M.i22.x0o0[0] -> M.i19.x0i7[4]
    M.i17.po25[0] -> M.i19.pi32
    M.i19.po6[0] -> M.i21.pi17
    M.i17.x1o1 -> M.i17.pi2
    M.i22.x1o7 -> M.i21.x0i8[0]
    M.i17.po3 -> M.i17.pi32
    M.i21.x0o1 -> M.i17.x0i7[1]
    M.N.i20.po12 -> M.i18.pi27[4]
    M.N.i20.po4 -> M.i19.x0i10[2]
    M.i19.po13 -> M.i18.x0i7
    M.i18.x1o7 -> M.i17.pi2
    M.N.i20.x1o2[0] -> M.i22.x0i7
    M.i19.po22 -> M.N.i20.pi27[0]
    M.i22.x1o1[0] -> M.i17.pi2[0]
  }
  connections G4 {
    M.N.i20.po22[0] -> M.i18.pi27
    M.i22.po31 -> M.N.i20.x0i4[0]
    M.i21.x0o0 -> M.N.i20.x0i7
    M.i22.po5[0] -> M.i21.pi10
    M.i18.po18 -> M.N.i20.pi26[4]
    M.N.i20.po22 -> M.i19.pi27[0]
    M.N.i20.x0o5[0] -> M.i22.x0i8[0]
    M.i21.x1o2 -> M.i18.x0i7
    M.i21.x1o6[0] -> M.i18.pi21
    M.i21.x1o1[0] -> M.i21.pi24
    M.i19.po25 -> M.N.i20.pi14
    M.i19.po23[0] -> M.i21.pi27[4]
    M.i17.po23 -> M.i21.pi27[1]
    M.i18.po25 -> M.i22.pi14
    M.i22.po13[0] -> M.i18.x0i7
    M.i21.po22 -> M.N.i20.pi27[3]
    M.i21.x0o3 -> M.i17.pi1
    M.i21.po28 -> M.i19.pi27
    M.i22.x1o4[0] -> M.i17.pi32
    M.i22.x1o0 -> M.i17.pi14[0]
    M.i18.x1o7 -> M.N.i20.pi7[0]
    M.i17.po31 -> M.i22.x0i9[0]
    M.i22.x1o2[1] -> M.i19.x0i2
    M.N.i20.po18[1] -> M.i18.pi11[0]
    M.i19.po23 -> M.i18.pi27[2]
    M.i17.x1o2[0] -> M.N.i20.x0i7[4]
    M.i22.x1o4[1] -> M.i21.pi32
    M.i17.po30 -> M.i21.pi27
    M.i21.x1o4 -> M.N.i20.pi32
  }
  connections G5 {
    M.i19.x1o3 -> M.i18.pi2
    M.i19.x1o0 -> M.i19.pi32[0]
    M.i17.po23[1] -> M.i17.pi27
    M.i17.po28[1] -> M.i18.pi27
    M.i22.po12 -> M.i19.pi27[1]
    M.i18.po8[0] -> M.i21.pi10[0]
    M.i21.x0o0 -> M.i22.pi0[0]
    M.i17.x1o5[0] -> M.i22.x0i7
    M.i17.po5[0] -> M.i19.pi10
    M.i22.po30 -> M.i22.pi27
    M.i18.po5 -> M.i17.pi14[0]
    M.i19.po4 -> M.N.i20.pi29
    M.i18.x1o4[1] -> M.i17.pi14[0]
    M.i19.po3 -> M.i18.pi14[0]
    M.N.i20.po22 -> M.i18.pi27[4]
    M.i17.x1o2 -> M.i17.pi0
    M.i22.x1o2[2] -> M.i21.x1i8[1]
    M.i22.po8[0] -> M.N.i20.pi32[0]
    M.i21.po30 -> M.i18.pi27[3]
    M.i22.po25 -> M.i22.pi10
    M.i22.po20[0] -> M.i21.pi27[2]
    M.i17.po12 -> M.i17.pi27[0]
    M.i22.po30[1] -> M.i19.pi27
    M.N.i20.po25 -> M.i18.pi10
    M.i18.po31 -> M.i21.x0i9
    M.N.i20.po20[0] -> M.i22.pi27[2]
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.i17.ch30
      M.N.i20.ch24
      M.i21.ch19
      M.i17.ch18
      M.N.i20.ch16
      M.i17.ch26
      M.N.i20.ch5
      M.i18.ch28
      M.i18.ch7
      M.i19.ch21
      M.N.i20.ch18
      M.i18.ch30
      M.i19.ch32
      M.i21.ch21
      M.i22.ch18
      M.i21.ch24
    }
    packet Pk1 id 2 group 3 {
      M.i17.ch21
      M.N.i20.ch27
      M.i22.ch25
      M.N.i20.ch25
      M.i17.ch14
      M.i18.ch10
      M.i19.ch10
      M.i17.ch11
      M.i18.ch2
      M.i18.ch27
      M.i21.ch13
      M.i21.ch28
      M.i22.ch28
      M.i19.ch23
      M.N.i20.ch3
      M.i22.ch31
    }
    packet Pk2 group 0 {
      M.i19.ch1
      M.i19.ch31
      M.i18.ch18
      M.i22.ch22
      M.i19.ch2
      M.i18.ch21
      M.i17.ch7
      M.i22.ch30
      M.N.i20.ch15
      M.i17.ch0
      M.i21.ch27
      M.i22.ch0
      M.i22.ch32
      M.i17.ch16
      M.N.i20.ch19
      M.i17.ch17
    }
    packet Pk3 group 0 {
      M.N.i20.ch12
      M.i21.ch9
      M.i21.ch0
      M.i21.ch16
      M.i21.ch11
      M.i19.ch5
      M.i19.ch26
      M.i21.ch32
      M.i21.ch2
      M.i21.ch12
      M.i19.ch7
      M.i19.ch20
      M.i18.ch31
      M.i17.ch12
      M.i21.ch22
      M.i21.ch6
    }
    packet Pk4 group 1 {
      M.N.i20.ch0
      M.i17.ch23
      M.i22.ch21
      M.i21.ch20
      M.i17.ch2
      M.i22.ch5
      M.i19.ch14
      M.i19.ch6
      M.i21.ch23
      M.i18.ch5
      M.N.i20.ch29
      M.i18.ch26
      M.i21.ch7
      M.i18.ch9
      M.i19.ch18
      M.i19.ch30
    }
    packet Pk5 group 2 {
      M.i18.ch23
      M.i18.ch12
      M.i17.ch25
      M.i21.ch1
      M.i19.ch9
      M.i19.ch27
      M.i22.ch10
      M.i17.ch29
      M.i19.ch12
      M.N.i20.ch9
      M.i17.ch32
      M.i18.ch3
      M.i22.ch17
      M.i22.ch9
      M.i21.ch8
      M.i17.ch28
    }
    packet Pk6 group 0 {
      M.i18.ch16
      M.i18.ch29
      M.N.i20.ch21
      M.i18.ch6
      M.N.i20.ch14
      M.N.i20.ch10
      M.i22.ch13
      M.i17.ch6
      M.i22.ch4
      M.i17.ch27
      M.i21.ch26
      M.i21.ch31
      M.i17.ch20
      M.i17.ch22
      M.i19.ch13
      M.i18.ch17
    }
    packet Pk7 group 1 {
      M.i19.ch8
      M.i19.ch11
      M.i22.ch1
      M.i22.ch23
      M.i18.ch8
      M.i22.ch12
      M.i21.ch18
      M.i22.ch14
      M.i22.ch15
      M.i18.ch13
      M.i18.ch32
      M.N.i20.ch23
      M.i22.ch8
      M.i22.ch29
      M.i21.ch14
    }
    packet Pk8 group 1 {
      M.N.i20.ch1
      M.i21.ch17
      M.i21.ch30
      M.N.i20.ch32
      M.i21.ch4
      M.i18.ch19
      M.i17.ch19
      M.i19.ch3
      M.i22.ch19
      M.i21.ch10
      M.i17.ch3
      M.N.i20.ch30
      M.i22.ch24
      M.i22.ch6
      M.i19.ch24
    }
  } omit {
    M.i17.ch31
    M.i18.ch20
    M.i22.ch20
    M.i22.ch11
    M.N.i20.ch8
    M.N.i20.ch2
    M.i18.ch11
    M.N.i20.ch11
    M.i19.ch17
    M.i18.ch24
    M.i19.ch25
    M.i19.ch22
    M.N.i20.ch20
    M.N.i20.ch4
    M.i17.ch9
    M.N.i20.ch13
    M.i18.ch4
    M.i18.ch1
    M.i22.ch7
    M.i17.ch24
    M.N.i20.ch22
    M.i19.ch16
    M.i17.ch13
    M.i17.ch15
    M.i17.ch1
    M.N.i20.ch6
    M.i22.ch2
    M.i21.ch29
    M.i17.ch8
    M.i22.ch27
    M.N.i20.ch28
    M.N.i20.ch26
    M.i21.ch15
    M.i18.ch25
    M.N.i20.ch17
    M.N.i20.ch31
    M.i21.ch3
    M.i18.ch0
    M.i18.ch22
    M.i22.ch16
    M.i17.ch4
    M.i21.ch5
    M.i19.ch28
    M.i22.ch26
    M.i22.ch3
    M.i19.ch29
    M.i21.ch25
    M.i19.ch15
    M.i18.ch14
    M.i18.ch15
    M.N.i20.ch7
    M.i19.ch4
    M.i19.ch19
    M.i19.ch0
    M.i17.ch10
    M.i17.ch5
  }
}
}
}
