module M {
array A1 = [7] F32
}
module M {
type T5 = M.A1
}
module M {
array A8 = [5] AaS7
}
module M {
dictionary struct S12 { f0: F64, f1: I64 }
}
module M {
module N {
interface If20 {
  output port x2o0: [1] K.P16
  output port x2o1: [6] K.P16
  guarded input port x2i2: [3] K.P16
  output port x2o3: [6] K.P16
  sync input port x2i4: [3] K.P16
  output port x2o5: K.P16
  guarded input port x2i6: [1] K.P16
  output port x2o7: K.P16
  output port x2o8: K.P16
  output port x2o9: [1] K.P16
  output port x2o10: [3] K.P16
  output port x2o11: [3] K.P16
  sync input port x2i12: K.P16
  guarded input port x2i13: [3] K.P16
  output port x2o14: [2] K.P16
  output port x2o15: K.P16
  guarded input port x2i16: [3] K.P16
}
}
}
module M {
interface If23 {
  guarded input port x5i0: [3] K.P16
  sync input port x5i1: K.P16
  sync input port x5i2: [2] K.P16
  sync input port x5i3: K.P16
  sync input port x5i4: [3] K.P16
  guarded input port x5i5: K.P16
  output port x5o6: [6] K.P16
  sync input port x5i7: [3] K.P16
  sync input port x5i8: [2] K.P16
}
}
module M {
instance i28: K.C26 base id 0x20000 queue size 10
}
module M {
deployment topology Top33 {
  instance M.i28
  instance M.i30
  instance i27
  instance M.i31
  instance M.i29
  connections G0 {
    M.i30.po0 -> M.i31.x4i2[0]
    i27.x4o4 -> M.i29.pi3
    M.i28.x5o6 -> M.i29.x4i3
    i27.x4o1[0] -> M.i30.x5i1[0]
    M.i29.x4o4 -> M.i31.x5i4[1]
    M.i29.x4o4 -> M.i31.x5i7[1]
    i27.x4o0 -> i27.pi2[2]
    M.i31.x4o0 -> M.i31.x4i2
    i27.po0[0] -> M.i31.x5i0[1]
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.i30.ch1
      M.i28.ch1
    }
    packet Pk1 group 1 {
      M.i30.ch2
      M.i31.ch1
    }
    packet Pk2 id 4 group 3 {
      M.i31.ch0
      M.i28.ch0
    }
    packet Pk3 group 2 {
      M.i29.ch1
      M.i29.ch2
    }
    packet Pk4 group 1 {
      M.i28.ch2
      i27.ch2
    }
    packet Pk5 group 0 {
      i27.ch0
      M.i30.ch0
    }
    packet Pk6 id 12 group 2 {
      M.i29.ch0
      i27.ch3
    }
    packet Pk7 id 14 group 2 {
      M.i31.ch2
    }
    packet Pk8 id 16 group 2 {
      M.i29.ch3
    }
  } omit {
    i27.ch1
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      M.i29.ch2
    }
    packet Pk1 id 2 group 0 {
      M.i31.ch1
      M.i31.ch1
    }
    packet Pk2 group 3 {
      M.i28.ch2
    }
    packet Pk3 group 2 {
      M.i29.ch3
    }
    packet Pk4 id 8 group 2 {
      i27.ch0
    }
    packet Pk5 id 10 group 2 {
      M.i30.ch1
      M.i30.ch1
    }
    packet Pk6 group 1 {
      M.i30.ch2
    }
    packet Pk7 group 0 {
      M.i30.ch0
    }
    packet Pk8 id 16 group 3 {
      M.i31.ch0
      M.i31.ch0
    }
    packet Pk9 group 0 {
      M.i31.ch2
    }
    packet Pk10 group 2 {
      
    }
    packet Pk11 group 0 {
      
    }
    packet Pk12 group 1 {
      
    }
    packet Pk13 group 1 {
      
    }
    packet Pk14 group 3 {
      
    }
    packet Pk15 group 2 {
      
    }
    packet Pk16 id 32 group 2 {
      
    }
    packet Pk17 id 34 group 2 {
      
    }
    packet Pk18 group 0 {
      
    }
    packet Pk19 id 38 group 1 {
      
    }
    packet Pk20 id 40 group 1 {
      
    }
    packet Pk21 id 42 group 3 {
      M.i29.ch3
    }
    packet Pk22 group 1 {
      
    }
    packet Pk23 group 3 {
      
    }
    packet Pk24 id 48 group 2 {
      
    }
    packet Pk25 id 50 group 3 {
      M.i30.ch0
    }
    packet Pk26 group 3 {
      
    }
    packet Pk27 id 54 group 1 {
      M.i31.ch0
    }
    packet Pk28 group 0 {
      
    }
    packet Pk29 group 2 {
      
    }
    packet Pk30 id 60 group 0 {
      
    }
    packet Pk31 group 0 {
      
    }
    packet Pk32 id 64 group 1 {
      
    }
  } omit {
    i27.ch3
    M.i28.ch0
    M.i29.ch1
    M.i28.ch1
    M.i29.ch0
    i27.ch1
    i27.ch2
  }
}
}
