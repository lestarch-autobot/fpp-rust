module M {
struct S5 { f5: U64, f4: F64, f0: I32, f3: I16, f2: [3] U32, f1: U32 }
}
module M {
dictionary array A10 = [5] U32
}
module M {
port P21()
}
module M {
instance i33: M.N.BBC27 base id 0x60000 queue size 10
}
module M {
instance i36: M.N.BBC27 base id 0x90000 queue size 10
}
module M {
deployment topology Top40 {
  instance M.i37
  instance i39
  instance i29
  instance K.i30
  instance M.i36
  instance M.i33
  instance K.i38
  instance K.i31
  instance K.i32
  instance M.i35
  instance K.i34
  instance M.i28
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  text event connections instance Fx.txtLog
  telemetry connections instance Fx.tlmDb
  event connections instance Fx.evLog
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc
  connections G0 {
    K.i30.po3[0] -> M.i28.pi6[0]
    i29.po2 -> i39.pi1[1]
    M.i28.x1o1[0] -> M.i37.pi0
    i39.po2[0] -> K.i32.pi0
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      K.i32.ch0
      K.i30.ch0
    }
    packet Pk1 id 2 group 1 {
      K.i34.ch1
      M.i37.ch0
    }
    packet Pk2 id 4 group 0 {
      i39.ch0
      i29.ch1
    }
    packet Pk3 id 6 group 0 {
      K.i34.ch0
      K.i32.ch1
    }
    packet Pk4 id 8 group 0 {
      K.i38.ch0
      M.i28.ch0
    }
    packet Pk5 id 10 group 0 {
      M.i35.ch0
      i39.ch1
    }
    packet Pk6 id 12 group 0 {
      K.i31.ch1
      K.i31.ch0
      K.i31.ch1
    }
    packet Pk7 id 14 group 1 {
      M.i33.ch0
    }
    packet Pk8 group 1 {
      i29.ch0
      i29.ch0
    }
  } omit {
    M.i36.ch0
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      K.i32.ch0
      M.i28.ch0
      i39.ch1
      i39.ch0
      M.i37.ch0
      M.i36.ch0
    }
    packet Pk1 group 1 {
      K.i34.ch1
      M.i35.ch0
      K.i32.ch1
      K.i34.ch0
      K.i38.ch0
      i29.ch1
    }
  } omit {
    K.i31.ch0
    M.i33.ch0
    K.i30.ch0
    K.i31.ch1
    i29.ch0
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 3 {
      M.i35.ch0
    }
    packet Pk1 group 2 {
      M.i37.ch0
    }
    packet Pk2 id 4 group 2 {
      K.i38.ch0
    }
    packet Pk3 id 6 group 2 {
      M.i36.ch0
      M.i36.ch0
    }
    packet Pk4 id 8 group 0 {
      K.i32.ch1
    }
    packet Pk5 group 0 {
      
    }
    packet Pk6 id 12 group 1 {
      
    }
    packet Pk7 id 14 group 3 {
      
    }
    packet Pk8 id 16 group 2 {
      
    }
    packet Pk9 id 18 group 2 {
      K.i38.ch0
    }
    packet Pk10 group 1 {
      
    }
    packet Pk11 group 0 {
      
    }
    packet Pk12 id 24 group 0 {
      
    }
    packet Pk13 id 26 group 3 {
      
    }
    packet Pk14 id 28 group 0 {
      
    }
    packet Pk15 group 0 {
      
    }
    packet Pk16 id 32 group 0 {
      
    }
    packet Pk17 group 1 {
      
    }
    packet Pk18 id 36 group 0 {
      K.i32.ch1
    }
    packet Pk19 id 38 group 3 {
      
    }
    packet Pk20 id 40 group 3 {
      
    }
    packet Pk21 group 0 {
      
    }
    packet Pk22 group 1 {
      
    }
    packet Pk23 group 0 {
      
    }
    packet Pk24 id 48 group 1 {
      
    }
    packet Pk25 group 2 {
      
    }
    packet Pk26 group 1 {
      
    }
    packet Pk27 group 0 {
      
    }
    packet Pk28 id 56 group 2 {
      M.i35.ch0
    }
    packet Pk29 id 58 group 3 {
      
    }
    packet Pk30 id 60 group 1 {
      
    }
    packet Pk31 group 3 {
      
    }
    packet Pk32 id 64 group 0 {
      
    }
  } omit {
    i29.ch1
    K.i31.ch0
    M.i33.ch0
    K.i30.ch0
    K.i32.ch0
    K.i34.ch0
    K.i34.ch1
    i39.ch1
    i29.ch0
    M.i28.ch0
    K.i31.ch1
    i39.ch0
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 2 {
      K.i34.ch0
    }
    packet Pk1 group 0 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 group 1 {
      
    }
    packet Pk4 group 3 {
      
    }
  } omit {
    M.i37.ch0
    K.i30.ch0
    K.i34.ch1
    K.i31.ch0
    K.i31.ch1
    K.i32.ch0
    M.i33.ch0
    M.i35.ch0
    K.i32.ch1
    M.i36.ch0
    i29.ch0
    i39.ch0
    K.i38.ch0
    i29.ch1
    M.i28.ch0
    i39.ch1
  }
  telemetry packets PS4 {
    packet Pk0 group 0 {
      i29.ch1
    }
    packet Pk1 group 3 {
      i29.ch0
    }
    packet Pk2 group 3 {
      M.i28.ch0
    }
    packet Pk3 group 2 {
      
    }
    packet Pk4 group 0 {
      
    }
    packet Pk5 group 1 {
      
    }
    packet Pk6 group 2 {
      M.i28.ch0
    }
    packet Pk7 id 14 group 0 {
      
    }
    packet Pk8 id 16 group 0 {
      
    }
    packet Pk9 group 3 {
      
    }
    packet Pk10 id 20 group 0 {
      
    }
    packet Pk11 group 1 {
      
    }
  } omit {
    M.i33.ch0
    i39.ch0
    K.i34.ch0
    K.i31.ch0
    M.i36.ch0
    M.i35.ch0
    K.i32.ch1
    K.i30.ch0
    i39.ch1
    K.i31.ch1
    K.i32.ch0
    K.i38.ch0
    M.i37.ch0
    K.i34.ch1
  }
}
}
