module M {
module N {
constant c1 = 1
}
}
array A9 = [7] M.N.S3
module M {
module N {
constant c14 = { m0 = 2.5, m2 = "s", m4 = true, m1 = true, m3 = "s", m5 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 } }
}
}
module M {
enum E17: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32 }
}
module M {
struct S18 { f6: S6, f10: [3] U8, f13: I16, f12: F32, f7: U64, f11: U64, f9: [1] S13, f0: M.N.S3, f8: S13, f3: U8, f5: F32, f1: [3] M.N.S3, f15: F32, f16: U32, f14: M.E17, f2: A11, f4: U8 }
}
module M {
port BBP26(a0: I64)
}
module M {
instance i30: C29 base id 0x10000 queue size 10 stack size 1024 priority 5
}
module M {
instance i31: C29 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module M {
deployment topology Top34 {
  instance M.i31
  instance M.N.i32
  instance M.i30
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {

  }
  connections G1 {
    M.i30.po8 -> M.i30.pi0[0]
    M.i31.po8 -> M.i31.pi0[3]
    M.i31.po6 -> M.i31.pi2[4]
    M.N.i32.po3 -> M.N.i32.pi2[5]
  }
  connections G2 {
    M.i30.po6[0] -> M.i30.pi2
  }
  connections G3 {
    M.i30.po3 -> M.i31.pi2[4]
    M.N.i32.po8 -> M.i31.pi0
  }
  connections G4 {
    M.N.i32.po3[1] -> M.i31.pi2
    M.N.i32.po3[2] -> M.N.i32.pi2[3]
  }
  connections G5 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      M.i31.ch0
    }
    packet Pk1 id 2 group 0 {
      M.i30.ch3
    }
    packet Pk2 id 4 group 2 {
      M.N.i32.ch1
    }
    packet Pk3 id 6 group 3 {
      M.N.i32.ch3
    }
    packet Pk4 id 8 group 0 {
      M.i31.ch2
    }
    packet Pk5 id 10 group 3 {
      M.i30.ch5
    }
    packet Pk6 id 12 group 1 {
      
    }
  } omit {
    M.N.i32.ch2
    M.i31.ch3
    M.N.i32.ch0
    M.N.i32.ch4
    M.i30.ch1
    M.i30.ch4
    M.i31.ch1
    M.N.i32.ch5
    M.i30.ch0
    M.i30.ch6
    M.i30.ch2
    M.i31.ch5
    M.i31.ch4
    M.N.i32.ch6
    M.i31.ch6
  }
}
}
