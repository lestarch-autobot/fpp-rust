module M {
enum E6: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
dictionary struct S17 { f1: U64, f3: A15, f0: M.T1, f2: F32 }
}
module M {
module N {
port P20(a0: F32)
}
}
module K {
instance i27: M.C25 base id 0x10000 queue size 10 stack size 1024 priority 5
}
instance i28: M.C25 base id 0x20000 queue size 10 stack size 1024 priority 5
module M {
module N {
instance Aai29: M.C25 base id 0x30000 queue size 10 stack size 1024 priority 5
}
}
module M {
module N {
deployment topology Top31 {
  instance i28
  instance M.N.Aai29
  instance K.i27
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb { K.i27 }
  text event connections instance Fx.txtLog { K.i27, i28, M.N.Aai29 }
  time connections instance Fx.timeSrc
  telemetry connections instance Fx.tlmDb { K.i27, M.N.Aai29, i28 }
  command connections instance Fx.cmdDisp
  connections G0 {
    K.i27.po2 -> M.N.Aai29.pi1[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      i28.ch1
    }
    packet Pk1 id 2 group 2 {
      K.i27.ch6
    }
    packet Pk2 group 1 {
      K.i27.ch7
    }
    packet Pk3 group 2 {
      K.i27.ch1
    }
    packet Pk4 id 8 group 1 {
      K.i27.ch2
      K.i27.ch2
    }
    packet Pk5 id 10 group 2 {
      M.N.Aai29.ch2
    }
    packet Pk6 group 0 {
      
    }
    packet Pk7 group 1 {
      
    }
    packet Pk8 group 3 {
      
    }
  } omit {
    M.N.Aai29.ch5
    M.N.Aai29.ch4
    M.N.Aai29.ch1
    i28.ch6
    i28.ch0
    M.N.Aai29.ch3
    i28.ch5
    i28.ch2
    K.i27.ch0
    K.i27.ch8
    i28.ch4
    K.i27.ch4
    K.i27.ch5
    i28.ch8
    M.N.Aai29.ch0
    M.N.Aai29.ch8
    i28.ch7
    K.i27.ch3
    M.N.Aai29.ch7
    M.N.Aai29.ch6
    i28.ch3
  }
}
}
}
