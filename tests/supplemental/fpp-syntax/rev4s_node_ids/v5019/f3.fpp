module K {
constant c4 = [0, 1, 2, 3]
}
constant c5 = [0]
dictionary struct S6 { f0: I16, f1: U32, f2: I64 } default { f0 = 3, f1 = 1, f2 = 3 }
module M {
struct S8 { f0: U64 } default { f0 = 4 }
}
module K {
constant c20 = { m20 = [1,2], m2 = 2.5, m16 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m7 = true, m17 = 2.5, m3 = 1, m6 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m4 = 1, m5 = [1,2], m24 = "s", m13 = "s", m11 = 2.5, m0 = 1, m18 = 2.5, m25 = 2.5, m10 = 2.5, m8 = [1,2], m31 = "s", m23 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m15 = true, m26 = [1,2], m32 = [1,2], m28 = 1, m21 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m29 = 1, m9 = 1, m14 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m19 = 2.5, m22 = true, m27 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m30 = true, m1 = 2.5, m12 = 1 }
}
module M {
port P22()
}
module M {
port P23(ref a0: A9, a1: M.N.E10, ref a2: U16)
}
module M {
port P25(ref a0: U16, a1: M.E17, a2: U32)
}
module M {
interface If27 {
  output port x0o0: [1] M.P25
  output port x0o1: [2] M.P22
  guarded input port x0i2: [6] AaP21
  output port x0o3: [3] AaP21
  guarded input port x0i4: [6] AaP21
  sync input port x0i5: [2] M.P25
  guarded input port x0i6: [6] AaP21
}
}
module M {
deployment topology Top33 {
  instance M.N.i32
  instance M.i30
  connections G0 {
    M.i30.po6 -> M.N.i32.pi2
    M.i30.po8[0] -> M.N.i32.pi0
    M.N.i32.po6 -> M.i30.pi2[3]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.i30.ch2
    }
    packet Pk1 group 0 {
      
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 group 1 {
      
    }
    packet Pk4 group 3 {
      
    }
    packet Pk5 group 3 {
      
    }
    packet Pk6 group 3 {
      
    }
    packet Pk7 group 0 {
      
    }
    packet Pk8 group 1 {
      
    }
    packet Pk9 id 18 group 3 {
      
    }
    packet Pk10 id 20 group 3 {
      
    }
    packet Pk11 group 1 {
      
    }
    packet Pk12 id 24 group 2 {
      
    }
    packet Pk13 group 1 {
      
    }
    packet Pk14 id 28 group 2 {
      
    }
    packet Pk15 id 30 group 0 {
      
    }
    packet Pk16 group 1 {
      
    }
    packet Pk17 group 3 {
      
    }
    packet Pk18 group 1 {
      
    }
    packet Pk19 id 38 group 1 {
      
    }
    packet Pk20 group 2 {
      
    }
    packet Pk21 group 0 {
      M.i30.ch2
    }
    packet Pk22 group 1 {
      M.i30.ch2
    }
    packet Pk23 id 46 group 1 {
      
    }
    packet Pk24 group 0 {
      
    }
    packet Pk25 id 50 group 2 {
      
    }
    packet Pk26 id 52 group 0 {
      
    }
    packet Pk27 id 54 group 2 {
      
    }
    packet Pk28 group 2 {
      
    }
    packet Pk29 group 3 {
      
    }
    packet Pk30 id 60 group 1 {
      
    }
    packet Pk31 group 2 {
      
    }
    packet Pk32 id 64 group 2 {
      M.i30.ch2
    }
  } omit {
    M.N.i32.ch0
    M.i30.ch4
    M.N.i32.ch1
    M.N.i32.ch4
    M.N.i32.ch5
    M.i30.ch1
    M.i30.ch0
    M.i30.ch5
    M.i30.ch6
    M.N.i32.ch3
    M.N.i32.ch2
    M.i30.ch3
    M.N.i32.ch6
  }
}
}
