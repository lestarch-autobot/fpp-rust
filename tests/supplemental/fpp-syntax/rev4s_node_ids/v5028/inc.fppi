deployment topology Top34 {
  instance M.i29
  instance K.i31
  instance M.Aai27
  instance M.i30
  instance M.i32
  instance i28
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    M.i32.po6 -> M.i30.pi0
    i28.po4 -> M.Aai27.pi0
    M.i30.po5 -> M.i29.pi4[0]
    K.i31.po5[0] -> M.Aai27.pi4[3]
    M.Aai27.po3 -> K.i31.pi2
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      K.i31.ch3
    }
    packet Pk1 group 2 {
      M.i32.ch2
    }
    packet Pk2 group 0 {
      i28.ch2
    }
    packet Pk3 id 6 group 2 {
      M.Aai27.ch1
    }
    packet Pk4 group 3 {
      M.i29.ch0
    }
    packet Pk5 group 3 {
      M.i30.ch4
    }
    packet Pk6 id 12 group 2 {
      M.i30.ch3
    }
    packet Pk7 group 2 {
      
    }
    packet Pk8 id 16 group 1 {
      
    }
  } omit {
    K.i31.ch0
    M.Aai27.ch2
    M.i30.ch1
    M.i29.ch4
    M.i29.ch1
    M.i32.ch4
    M.i30.ch2
    M.i29.ch2
    M.i29.ch3
    M.i30.ch0
    K.i31.ch4
    M.i32.ch0
    M.Aai27.ch0
    M.i32.ch1
    i28.ch1
    M.i32.ch3
    i28.ch3
    K.i31.ch2
    i28.ch4
    K.i31.ch1
    i28.ch0
    M.Aai27.ch3
    M.Aai27.ch4
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      i28.ch1
      M.i29.ch4
    }
    packet Pk1 id 2 group 1 {
      M.i29.ch1
      K.i31.ch0
      M.i29.ch1
    }
    packet Pk2 group 2 {
      i28.ch3
      M.i29.ch2
    }
    packet Pk3 id 6 group 1 {
      M.Aai27.ch3
      M.i32.ch4
    }
    packet Pk4 id 8 group 1 {
      M.i32.ch2
    }
  } omit {
    i28.ch0
    K.i31.ch2
    i28.ch2
    M.i30.ch3
    M.Aai27.ch2
    M.i30.ch0
    M.i30.ch2
    M.Aai27.ch1
    K.i31.ch4
    M.i29.ch0
    M.Aai27.ch4
    M.Aai27.ch0
    M.i30.ch4
    M.i30.ch1
    K.i31.ch3
    M.i32.ch1
    K.i31.ch1
    i28.ch4
    M.i32.ch3
    M.i29.ch3
    M.i32.ch0
  }
}
