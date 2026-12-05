module M {
dictionary constant c9 = true
}
enum E2: U8 { K0 }
module K {
constant c4 = 2
}
module M {
module N {
deployment topology Top22 {
  instance M.i21
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog { M.i21 }
  telemetry connections instance Fx.tlmDb
  param connections instance Fx.prmDb
  time connections instance Fx.timeSrc
  connections G0 {
    M.i21.po7 -> M.i21.pi6[0]
    M.i21.po4 -> M.i21.pi6
    M.i21.po2 -> M.i21.pi6
  }
  connections G1 {
    M.i21.po1 -> M.i21.pi0
    M.i21.po7 -> M.i21.pi6
    M.i21.po3[0] -> M.i21.pi5
    M.i21.po7 -> M.i21.pi6[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 id 6 group 0 {
      
    }
    packet Pk4 id 8 group 0 {
      
    }
  } omit {
    M.i21.ch0
    M.i21.ch3
    M.i21.ch6
    M.i21.ch1
    M.i21.ch5
    M.i21.ch4
    M.i21.ch2
  }
}
}
}
