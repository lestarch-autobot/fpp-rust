module M {
instance Aai34: C25 base id 0x50000
}
module M {
interface If22 {
  guarded input port x3i0: [6] M.N.P14
  output port x3o1: M.P16
}
}
deployment topology Top39 {
  instance K.i36
  instance M.i30
  instance M.Aai34
  instance M.i31
  instance BBi37
  instance M.i38
  instance M.BBi35
  instance M.N.i32
  instance M.i33
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb
  time connections instance Fx.timeSrc
  telemetry packets PS0 {
    packet Pk0 group 1 {
      M.BBi35.ch1
      M.i33.ch18
      M.i33.ch3
      K.i36.ch0
      M.i31.ch18
      M.i30.ch4
      M.i30.ch2
      M.i31.ch19
      BBi37.ch0
      M.i33.ch19
      M.i31.ch33
      M.i31.ch9
    }
  } omit {
    M.i33.ch32
    M.i33.ch29
    M.N.i32.ch0
    M.i33.ch23
    M.i30.ch3
    M.i31.ch30
    M.i33.ch28
    M.i33.ch1
    M.i33.ch15
    M.i31.ch1
    M.i33.ch6
    M.i33.ch22
    M.i31.ch4
    M.i30.ch1
    M.i33.ch10
    M.i33.ch12
    M.i31.ch3
    M.i38.ch8
    M.i33.ch7
    M.i31.ch22
    M.i31.ch15
    M.i31.ch29
    M.i38.ch3
    M.i31.ch0
    M.Aai34.ch3
    M.i31.ch7
    M.i33.ch26
    M.i38.ch5
    M.i33.ch21
    M.i33.ch25
    M.i38.ch6
    M.i31.ch27
    M.i31.ch8
    M.N.i32.ch1
    M.i31.ch23
    M.N.i32.ch4
    M.i33.ch13
    M.BBi35.ch4
    BBi37.ch4
    M.i31.ch17
    M.i31.ch32
    M.i33.ch0
    BBi37.ch2
    M.i38.ch4
    M.i33.ch2
    M.i31.ch10
    M.i31.ch5
    M.i31.ch24
    M.i33.ch30
    M.Aai34.ch2
    K.i36.ch2
    M.i38.ch7
    M.i38.ch1
    M.i31.ch2
    M.i33.ch31
    M.i31.ch16
    M.i33.ch5
    M.i33.ch9
    M.Aai34.ch1
    BBi37.ch3
    M.BBi35.ch0
    M.i33.ch24
    M.i33.ch11
    M.N.i32.ch3
    M.i31.ch14
    M.i31.ch6
    M.i31.ch25
    M.BBi35.ch3
    M.i31.ch12
    M.i33.ch27
    K.i36.ch1
    M.i38.ch0
    M.N.i32.ch2
    M.i33.ch14
    M.i31.ch11
    M.i33.ch33
    M.i31.ch26
    M.i33.ch8
    M.i33.ch16
    K.i36.ch3
    M.BBi35.ch2
    M.i30.ch0
    M.i33.ch4
    BBi37.ch1
    M.i31.ch13
    M.Aai34.ch4
    M.i31.ch20
    M.i33.ch20
    M.i33.ch17
    M.i38.ch2
    M.i31.ch31
    M.i31.ch28
    M.i31.ch21
    M.Aai34.ch0
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 3 {
      M.i33.ch16
      M.i33.ch8
      M.N.i32.ch0
      M.i38.ch8
      M.i31.ch26
      M.i30.ch1
      M.i33.ch23
      M.BBi35.ch2
      M.i33.ch14
      K.i36.ch1
      M.i31.ch6
      M.N.i32.ch4
      M.i33.ch28
      M.i30.ch2
      M.i31.ch11
      M.i33.ch11
      M.i33.ch19
      M.i33.ch31
      M.N.i32.ch2
      M.i33.ch2
      M.Aai34.ch4
      M.i33.ch13
      M.i33.ch29
      M.i31.ch2
      M.i33.ch9
    }
    packet Pk1 id 2 group 2 {
      M.i31.ch20
      M.i33.ch15
      M.BBi35.ch3
      M.i33.ch5
      K.i36.ch0
      M.i33.ch21
      M.i31.ch21
      M.i33.ch3
      M.i31.ch12
      M.i31.ch28
      M.i31.ch24
      M.N.i32.ch1
      M.i33.ch20
      K.i36.ch2
      M.i31.ch4
      M.i33.ch27
      M.i31.ch33
      M.i31.ch29
      M.i33.ch0
      M.i33.ch25
      M.i31.ch14
      M.i33.ch1
      M.i31.ch18
      M.i33.ch32
    }
    packet Pk2 id 4 group 1 {
      M.i38.ch1
      M.i38.ch6
      M.i38.ch0
      M.i31.ch8
      M.Aai34.ch2
      BBi37.ch2
      M.i31.ch10
      M.i31.ch25
      M.i33.ch17
      M.BBi35.ch4
      M.i33.ch12
      M.i31.ch15
      M.Aai34.ch0
      M.i33.ch33
      M.Aai34.ch3
      M.i33.ch24
      BBi37.ch3
      M.BBi35.ch1
      M.i31.ch32
      M.i31.ch3
      M.i31.ch23
      M.i31.ch27
      M.i31.ch30
      M.i38.ch7
    }
    packet Pk3 group 2 {
      M.i31.ch5
      M.i31.ch22
      BBi37.ch1
      BBi37.ch0
      M.i31.ch13
      M.Aai34.ch1
      M.i33.ch10
      M.i31.ch0
      M.i33.ch22
      BBi37.ch4
      M.i31.ch19
      M.i33.ch7
      M.i31.ch17
      M.i38.ch3
      K.i36.ch3
      M.i33.ch26
      M.BBi35.ch0
      M.i38.ch4
      M.i33.ch4
      M.i31.ch1
      M.i31.ch16
      M.i33.ch18
      M.i31.ch9
      M.i33.ch6
      M.i38.ch3
    }
  } omit {
    M.i30.ch3
    M.i33.ch30
    M.N.i32.ch3
    M.i31.ch31
    M.i30.ch0
    M.i30.ch4
    M.i38.ch2
    M.i31.ch7
    M.i38.ch5
  }
}
module M {
struct S11 { f5: U32, f1: [1] M.AaS8, f2: I16, f7: [1] F32, f4: I8, f3: I16, f10: U8, f11: I64, f0: U8, f8: U16, f9: M.AaA9, f6: I64 }
}
module M {
module N {
state machine SM18 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  initial enter S0
  choice C0 { if g0 enter S0 else enter S6 }
  state S0 { on s5 enter S1
    initial enter Sub0
    state Sub0 }
  state S1 { on s4 enter S2 }
  state S2 { on s4 enter S3
    on s6 if g0 enter C0
    on s3 if g1 enter S0 }
  state S3 { on s0 enter S4
    on s1 enter S2
    on s3 if g0 enter S3 }
  state S4 { on s3 enter S5
    on s4 enter C0
    on s5 if g0 enter S3 }
  state S5 { on s3 enter S6 }
  state S6 { on s1 enter S7
    on s6 enter C0
    on s2 if g1 enter S1
    on s5 enter C0
    on s3 enter S8 }
  state S7 { on s5 enter S8
    on s6 enter S8 }
  state S8 { on s5 enter C0
    on s3 enter S3
    on s0 enter C0
    on s6 if g1 enter C0 }
}
}
}
module M {
instance i31: C29 base id 0x20000 queue size 10
}
module M {
module N {
deployment topology Top43 {
  instance BBi37
  import M.Top41
  instance M.N.i32
  instance K.i36
  instance M.BBi35
  instance M.i31
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry packets PS0 {
    packet Pk0 group 1 {
      M.i33.ch4
      M.N.i32.ch2
      M.i31.ch7
      M.i33.ch30
      M.i30.ch1
      M.i33.ch6
      M.i33.ch8
      M.i33.ch20
      M.i31.ch30
      M.i30.ch3
      M.i31.ch5
      M.i33.ch12
      M.i38.ch5
      M.i38.ch2
      M.i31.ch2
      K.i36.ch0
      M.i31.ch17
      M.i31.ch11
      M.i31.ch31
      M.i33.ch20
    }
    packet Pk1 group 0 {
      M.i33.ch26
      M.Aai34.ch3
      M.i33.ch27
      M.i33.ch14
      M.BBi35.ch2
      M.i31.ch20
      M.i33.ch15
      M.i31.ch19
      M.i31.ch9
      M.i31.ch21
      M.i33.ch3
      M.i31.ch13
      M.N.i32.ch0
      M.i33.ch16
      M.Aai34.ch2
      M.BBi35.ch3
      M.N.i32.ch4
      M.i31.ch18
      M.i33.ch17
    }
    packet Pk2 group 0 {
      M.i33.ch1
      M.i38.ch1
      M.i38.ch3
      M.i31.ch16
      M.N.i32.ch1
      M.i31.ch26
      M.i30.ch2
      M.i33.ch31
      M.i33.ch18
      M.i38.ch4
      M.i33.ch22
      M.i33.ch11
      K.i36.ch1
      BBi37.ch0
      M.i31.ch29
      M.i31.ch1
      M.i38.ch7
      K.i36.ch3
      BBi37.ch3
    }
    packet Pk3 group 3 {
      M.i33.ch24
      M.i33.ch0
      M.i38.ch8
      M.BBi35.ch1
      M.i31.ch8
      M.i33.ch7
      M.BBi35.ch4
      M.i33.ch9
      M.i33.ch21
      M.Aai34.ch4
      M.i33.ch23
      BBi37.ch4
      M.i33.ch2
      M.BBi35.ch0
      M.i33.ch33
      M.i33.ch13
      M.i38.ch0
      M.i31.ch15
    }
  } omit {
    M.i33.ch32
    M.i31.ch6
    M.i33.ch19
    M.i31.ch27
    M.i33.ch5
    M.N.i32.ch3
    M.i31.ch3
    M.i31.ch0
    M.i33.ch28
    M.i31.ch10
    M.i33.ch29
    M.i33.ch25
    M.i31.ch14
    M.i31.ch22
    M.i33.ch10
    M.i31.ch24
    M.i31.ch25
    M.Aai34.ch0
    M.i31.ch33
    M.i31.ch23
    M.i30.ch4
    M.i38.ch6
    M.i30.ch0
    M.Aai34.ch1
    M.i31.ch4
    BBi37.ch2
    M.i31.ch32
    BBi37.ch1
    M.i31.ch12
    M.i31.ch28
    K.i36.ch2
  }
}
}
}
module M {
instance i30: C25 base id 0x10000
}
