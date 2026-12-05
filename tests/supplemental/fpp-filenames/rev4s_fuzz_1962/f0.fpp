module K {
dictionary constant c5 = 71
}
module K {
interface If13 {
  sync input port x3i0: [2] P7
  sync input port x3i1: [6] P8
  guarded input port x3i2: P8
  output port x3o3: [1] P8
  sync input port x3i4: [2] P7
  sync input port x3i5: [6] P8
  import K.If10
}
}
module M {
module N {
instance i22: M.C16 base id 0x60000
}
}
deployment topology Top26 {
  instance M.i17
  instance K.i18
  import M.BBTop25
  instance i19
  instance K.i21
  instance M.i20
  instance M.N.i22
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    M.N.i22.x1o5 -> i19.x1i2[0]
    M.N.i22.x1o0[0] -> i19.x1i4[0]
  }
}
module M {
deployment topology Top27 {
  instance K.i18
  instance K.i21
  instance M.N.i22
  import M.BBTop25
  instance M.i17
  instance M.i20
  connections G0 {
    K.i18.x1o5 -> K.i21.pi1
    M.i17.po3[0] -> M.N.i22.x1i2
    M.i17.po2 -> M.i20.pi4
    K.i18.po2 -> M.i17.x1i4
    M.N.i22.x1o1[0] -> M.i17.x1i4[0]
    K.i18.x1o0 -> M.i17.x1i4
  }
  connections G1 {
    M.i17.x1o5[0] -> M.i17.pi1[0]
    M.i17.x1o1[0] -> K.i21.x1i4[0]
    M.i17.po3 -> M.i20.pi1[0]
    M.i20.x1o0 -> K.i18.pi4
    K.i21.x1o5[0] -> K.i21.pi1[0]
    K.i18.po2 -> M.N.i22.x1i4
    M.i17.x1o0 -> M.N.i22.pi4
    K.i18.po3 -> M.i17.x1i2
  }
  connections G2 {
    M.N.i22.x1o5[0] -> K.i21.pi1
    K.i21.po3[0] -> M.N.i22.pi0[0]
  }
  connections G3 {
    K.i18.po3 -> M.N.i22.pi0
  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 id 4 group 1 {
      
    }
    packet Pk3 id 6 group 2 {
      
    }
    packet Pk4 id 8 group 3 {
      
    }
    packet Pk5 id 10 group 0 {
      
    }
  } omit {
    
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 3 {
      
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 id 6 group 3 {
      
    }
    packet Pk4 id 8 group 2 {
      
    }
    packet Pk5 group 1 {
      
    }
  } omit {
    
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 1 {
      
    }
    packet Pk1 group 2 {
      
    }
    packet Pk2 id 4 group 3 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 group 1 {
      
    }
    packet Pk5 group 1 {
      
    }
  } omit {
    
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 2 {
      
    }
    packet Pk1 group 2 {
      
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 group 2 {
      
    }
    packet Pk4 id 8 group 1 {
      
    }
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 1 {
      
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 id 6 group 2 {
      
    }
    packet Pk4 id 8 group 3 {
      
    }
    packet Pk5 id 10 group 2 {
      
    }
    packet Pk6 group 2 {
      
    }
  }
}
}
