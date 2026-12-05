module M {
deployment topology Top48 {
  instance M.BBi45
  instance i42
  instance M.N.i38
  instance i43
  instance i35
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  command connections instance Fx.cmdDisp { i43, M.N.i38, i35, i42, M.BBi45 }
  telemetry connections instance Fx.tlmDb
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      i42.ch28
    }
    packet Pk1 group 3 {
      M.N.i38.ch1
    }
    packet Pk2 group 1 {
      M.N.i38.ch2
      M.N.i38.ch2
    }
    packet Pk3 group 0 {
      i42.ch5
    }
    packet Pk4 id 8 group 3 {
      i42.ch22
    }
    packet Pk5 group 0 {
      i42.ch7
    }
    packet Pk6 group 1 {
      i42.ch26
    }
    packet Pk7 id 14 group 3 {
      i42.ch29
    }
    packet Pk8 group 0 {
      i42.ch12
    }
  } omit {
    i43.ch5
    i42.ch27
    i42.ch8
    i42.ch32
    i42.ch0
    i42.ch17
    i42.ch25
    i42.ch14
    M.N.i38.ch0
    i42.ch23
    i43.ch3
    i42.ch10
    i42.ch15
    i42.ch20
    M.N.i38.ch5
    i42.ch13
    i42.ch9
    i42.ch1
    i42.ch4
    i42.ch31
    i42.ch3
    i43.ch0
    i35.ch0
    i42.ch24
    M.N.i38.ch4
    M.BBi45.ch0
    i42.ch30
    M.N.i38.ch6
    i43.ch6
    i43.ch4
    i42.ch21
    i43.ch1
    i42.ch19
    i42.ch18
    i42.ch33
    i42.ch16
    i42.ch2
    i42.ch11
    M.N.i38.ch3
    i43.ch2
    i42.ch6
  }
}
}
