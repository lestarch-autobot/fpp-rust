module K {
dictionary struct S2 { f5: string size 24, f0: K.S1, f6: U16, f2: string size 39, f1: I64, f4: string size 25, f3: I64 }
}
module M {
dictionary enum E4: U8 { K0 }
}
module M {
dictionary enum E13 { K0, K1, K2, K3, K4 }
}
constant c19 = { m8 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m2 = 2.5, m5 = [1,2], m4 = 2.5, m3 = true, m11 = "s", m0 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m7 = [1,2], m1 = 2.5, m9 = [1,2], m6 = true, m10 = "s" }
port P21(a0: K.E11)
module M {
module N {
port P23(a0: AaS17, a1: M.E4)
}
}
module K {
port BBP25(a0: K.S2, a1: S9, a2: S9)
}
passive component C30 {
  command recv port cmdIn
  telemetry port tlmOut
  product get port productGetOut
  sync product recv port productRecvIn
  event port eventOut
  command reg port cmdRegOut
  param set port prmSetOut
  command resp port cmdResponseOut
  param get port prmGetOut
  product request port productRequestOut
  product send port productSendOut
  text event port textEventOut
  time get port timeGetOut
  event ev4() severity activity high format "e"
  event ev1() severity warning low format "e"
  product container cont2
  product record rec1: U64
  product record rec4: U64
  import M.If28
  telemetry ch3: A15 update on change
  output port po0: [2] M.P22
  telemetry ch0: M.S10 update on change
  event ev2() severity warning low format "e"
  sync input port pi1: [6] P21
  guarded command cmd1(a0: AaS17, a1: M.S16)
  event ev3() severity activity high format "e"
  guarded command cmd2()
  output port po3: K.BBP25
  sync command cmd5(a0: U32, a1: U16)
  guarded command cmd6()
  telemetry ch1: U64
  product record rec0: M.E4
  sync command cmd3(a0: I8, a1: K.S2)
  event ev0(a0: bool) severity activity high format "e {}"
  sync command cmd4()
  sync command cmd0()
  telemetry ch4: U32
  telemetry ch2: I64 update on change
  product record rec3: M.E4
  product record rec2: F64
  telemetry ch5: F64
  product container cont0
  telemetry ch6: U64 update on change
  output port po2: M.P22
  product container cont1
}
module M {
instance BBi44: C31 base id 0xA0000 queue size 10
}
module M {
module N {
instance i47: M.C32 base id 0xD0000
}
}
module M {
instance i50: M.C34 base id 0x100000 queue size 10
}
module K {
instance i53: C30 base id 0x130000
}
module M {
instance i56: M.C34 base id 0x160000 queue size 10
}
module M {
module N {
instance i60: M.C33 base id 0x1A0000
}
}
module M {
instance i65: C31 base id 0x1F0000 queue size 10
}
module M {
instance i68: M.C32 base id 0x220000
}
module M {
module N {
deployment topology Top69 {
  instance M.i62
  instance M.N.BBi51
  instance M.i57
  instance i41
  connections G0 {
    unmatched i41.po1[0] -> M.N.BBi51.pi6
    unmatched i41.po6 -> M.N.BBi51.pi1
    M.i57.x0o3 -> M.i62.pi1
    unmatched M.i57.x0o4 -> M.N.BBi51.pi11[0]
  }
  connections G1 {
    i41.po8[0] -> M.N.BBi51.pi2[0]
    M.i62.x0o3 -> M.i62.pi1[3]
    unmatched i41.po8 -> M.N.BBi51.pi2
    unmatched M.i62.x0o0 -> i41.pi3
    M.i62.po3 -> M.N.BBi51.pi12[0]
    unmatched M.i57.x0o0 -> M.N.BBi51.pi5
  }
  connections G2 {
    M.i62.x0o0 -> M.N.BBi51.pi5
    M.i62.x0o5 -> i41.pi2
    M.N.BBi51.po9 -> M.N.BBi51.pi2[0]
    M.i57.x0o6 -> M.N.BBi51.pi12
    M.i57.x0o5 -> i41.pi2
    M.N.BBi51.po16 -> i41.pi3
    M.i57.x0o4 -> M.N.BBi51.pi11[0]
    M.i57.x0o4[2] -> M.N.BBi51.pi11
    M.i62.x0o6 -> M.N.BBi51.pi12
    M.N.BBi51.po16 -> i41.pi3
    unmatched M.i57.x0o0[1] -> i41.pi3
    unmatched M.N.BBi51.po4 -> M.i62.x0i1
    unmatched M.N.BBi51.po16[2] -> i41.pi3
  }
  connections G3 {
    unmatched M.i62.x0o4 -> M.N.BBi51.pi6
    unmatched i41.po6 -> M.N.BBi51.pi1
    unmatched M.i62.x0o4[1] -> M.N.BBi51.pi11
    unmatched M.N.BBi51.po7 -> M.N.BBi51.pi3
  }
  connections G4 {
    M.i57.x0o0 -> i41.pi3
    M.i62.x0o0[2] -> i41.pi3
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.i57.ch0
      i41.ch0
      i41.ch0
    }
    packet Pk1 group 1 {
      M.i57.ch4
      M.i57.ch6
    }
    packet Pk2 id 4 group 0 {
      i41.ch3
      M.i57.ch3
    }
    packet Pk3 group 0 {
      M.i62.ch1
      M.i62.ch0
    }
    packet Pk4 id 8 group 1 {
      M.i62.ch4
    }
    packet Pk5 id 10 group 2 {
      M.i62.ch3
    }
    packet Pk6 group 3 {
      i41.ch1
    }
  } omit {
    i41.ch2
    M.i57.ch5
    M.i62.ch5
    M.i57.ch2
    i41.ch4
    M.i62.ch2
    M.N.BBi51.ch0
    M.i62.ch6
    M.i57.ch1
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      M.i57.ch2
      i41.ch3
      M.i57.ch5
      M.i62.ch6
      M.i62.ch2
      M.i62.ch5
      M.i62.ch4
      M.i57.ch4
      M.i57.ch3
      M.N.BBi51.ch0
      i41.ch0
      M.i62.ch0
      M.i57.ch0
      M.i57.ch1
      M.i62.ch1
      i41.ch4
      i41.ch2
      M.i62.ch3
    }
  } omit {
    M.i57.ch6
    i41.ch1
  }
  telemetry packets PS2 {
    packet Pk0 group 3 {
      M.i62.ch4
      M.i62.ch4
    }
    packet Pk1 id 2 group 3 {
      i41.ch0
    }
    packet Pk2 id 4 group 3 {
      M.i62.ch6
    }
    packet Pk3 group 3 {
      M.i57.ch6
      M.i57.ch6
    }
    packet Pk4 group 2 {
      M.i57.ch1
    }
    packet Pk5 id 10 group 1 {
      M.i57.ch5
    }
    packet Pk6 id 12 group 3 {
      M.i62.ch2
    }
    packet Pk7 id 14 group 3 {
      i41.ch4
    }
    packet Pk8 id 16 group 1 {
      i41.ch2
    }
    packet Pk9 group 0 {
      M.i62.ch0
    }
    packet Pk10 group 0 {
      M.N.BBi51.ch0
    }
    packet Pk11 group 1 {
      M.i62.ch1
      M.i62.ch1
    }
    packet Pk12 group 0 {
      M.i57.ch2
      M.i57.ch2
    }
    packet Pk13 group 0 {
      M.i57.ch4
    }
    packet Pk14 group 2 {
      M.i62.ch3
    }
    packet Pk15 id 30 group 2 {
      M.i62.ch5
    }
    packet Pk16 id 32 group 3 {
      
    }
  } omit {
    M.i57.ch3
    i41.ch3
    M.i57.ch0
    i41.ch1
  }
  telemetry packets PS3 {
    packet Pk0 group 0 {
      i41.ch3
    }
    packet Pk1 group 3 {
      i41.ch1
    }
    packet Pk2 group 2 {
      i41.ch2
    }
    packet Pk3 group 1 {
      M.i62.ch1
    }
    packet Pk4 id 8 group 2 {
      M.i62.ch4
      M.i62.ch4
    }
    packet Pk5 group 2 {
      M.i57.ch4
    }
    packet Pk6 group 0 {
      M.i57.ch0
    }
    packet Pk7 id 14 group 0 {
      M.i62.ch2
    }
    packet Pk8 id 16 group 1 {
      M.i57.ch5
    }
    packet Pk9 id 18 group 2 {
      i41.ch4
    }
    packet Pk10 group 0 {
      i41.ch0
    }
    packet Pk11 group 0 {
      M.i62.ch5
    }
    packet Pk12 group 3 {
      M.i62.ch3
    }
    packet Pk13 group 2 {
      M.i57.ch6
      M.i57.ch6
    }
    packet Pk14 id 28 group 2 {
      M.i57.ch2
    }
    packet Pk15 id 30 group 3 {
      M.i62.ch0
    }
    packet Pk16 id 32 group 0 {
      M.i57.ch3
    }
    packet Pk17 id 34 group 0 {
      M.N.BBi51.ch0
    }
    packet Pk18 group 3 {
      M.i62.ch6
    }
    packet Pk19 id 38 group 0 {
      M.i57.ch1
    }
    packet Pk20 id 40 group 3 {
      
    }
    packet Pk21 id 42 group 2 {
      i41.ch2
    }
    packet Pk22 id 44 group 2 {
      
    }
    packet Pk23 group 1 {
      
    }
    packet Pk24 id 48 group 3 {
      
    }
    packet Pk25 id 50 group 2 {
      
    }
    packet Pk26 group 0 {
      
    }
    packet Pk27 group 0 {
      
    }
    packet Pk28 id 56 group 2 {
      
    }
    packet Pk29 id 58 group 3 {
      
    }
    packet Pk30 group 3 {
      
    }
    packet Pk31 id 62 group 3 {
      
    }
    packet Pk32 group 2 {
      
    }
    packet Pk33 group 1 {
      
    }
  } omit {
    
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 3 {
      
    }
    packet Pk1 id 2 group 0 {
      
    }
    packet Pk2 id 4 group 1 {
      
    }
    packet Pk3 group 0 {
      
    }
  } omit {
    M.i62.ch1
    i41.ch1
    M.i62.ch4
    M.i62.ch0
    M.i62.ch5
    M.i57.ch0
    i41.ch3
    i41.ch0
    M.i62.ch6
    M.i62.ch2
    M.N.BBi51.ch0
    M.i57.ch6
    M.i57.ch3
    M.i57.ch5
    i41.ch4
    i41.ch2
    M.i57.ch1
    M.i57.ch2
    M.i57.ch4
    M.i62.ch3
  }
}
}
}
