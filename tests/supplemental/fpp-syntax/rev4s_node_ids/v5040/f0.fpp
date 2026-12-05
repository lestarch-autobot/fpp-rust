module M {
constant c14 = [0, 1, 2, 3, 4]
}
module M {
interface If22 {
  guarded input port x0i0: [2] M.P17
  sync input port x0i1: [3] M.P20
  guarded input port x0i2: M.P19
  sync input port x0i3: [3] M.P17
  output port x0o4: [2] M.P19
}
}
module M {
port P18(a0: I64, ref a1: AaS10)
}
struct AaS10 { f0: F64, f3: M.N.S2, f1: [1] U64, f4: F64, f2: I16 }
module K {
deployment topology BBTop26 {
  instance M.i25
  connections G0 {

  }
}
}
module M {
module N {
dictionary struct S2 { f0: U16, f3: I16, f1: U16, f4: F32, f2: I16 }
}
}
module M {
dictionary struct S5 { f1: M.N.S2, f2: U64, f3: M.N.T3, f4: U8, f0: [2] F32 }
}
module M {
port P17(ref a0: bool, a1: AaS10)
}
module M {
deployment topology Top28 {
  instance M.i25
  import M.Top27
  connections G0 {
    M.i25.x0o4[0] -> M.i25.x0i2[0]
    M.i25.x0o4 -> M.i25.x0i2[0]
  }
  connections G1 {

  }
  connections G2 {

  }
  connections G3 {

  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.i25.ch4
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 group 1 {
      
    }
    packet Pk3 id 6 group 1 {
      
    }
    packet Pk4 group 1 {
      
    }
    packet Pk5 id 10 group 0 {
      
    }
    packet Pk6 group 0 {
      
    }
    packet Pk7 id 14 group 2 {
      
    }
    packet Pk8 id 16 group 3 {
      
    }
    packet Pk9 id 18 group 3 {
      
    }
    packet Pk10 group 3 {
      
    }
    packet Pk11 id 22 group 1 {
      
    }
    packet Pk12 id 24 group 1 {
      
    }
    packet Pk13 id 26 group 2 {
      
    }
    packet Pk14 group 2 {
      M.i25.ch4
    }
    packet Pk15 group 1 {
      
    }
    packet Pk16 group 1 {
      
    }
  } omit {
    M.i25.ch1
    M.i25.ch3
    M.i25.ch0
    M.i25.ch2
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      
    }
  } omit {
    M.i25.ch3
    M.i25.ch0
    M.i25.ch2
    M.i25.ch1
    M.i25.ch4
  }
}
}
module M {
constant c16 = { m4 = "s", m1 = [1,2], m3 = [1,2], m0 = [1,2], m2 = "s" }
}
module K {
constant c6 = 42
}
module M {
port P20()
}
module K {
dictionary enum E13 { K0, K1, K2, K3, K4 }
}
module M {
topology Top27 {
  instance M.i25
}
}
module M {
array A15 = [1] U16
}
module M {
enum E9: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module M {
struct S12 { f1: U8, f6: I64, f5: I8, f7: U16, f0: M.N.T3, f4: F64, f2: [1] AaS10, f9: A8, f3: U32, f11: U64, f10: F32, f8: U32 }
}
module M {
interface If23 {
  output port x1o0: [3] M.P19
  output port x1o1: M.P20
  guarded input port x1i2: [1] M.P20
  output port x1o3: [3] M.P17
  sync input port x1i4: M.P20
}
}
module M {
constant c7 = [0, 1, 2, 3, 4]
}
module M {
dictionary type T11 = M.E9
}
port P21(a0: M.A15, a1: M.S5, a2: I32)
array A8 = [8] M.N.S2
module M {
constant c1 = 1
}
module M {
module N {
dictionary type T3 = M.N.S2
}
}
module M {
port P19(a0: M.T11)
}
module K {
passive component C24 {
  time get port timeGetOut
  text event port textEventOut
  product request port productRequestOut
  param set port prmSetOut
  event port eventOut
  product send port productSendOut
  command resp port cmdResponseOut
  product get port productGetOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  param get port prmGetOut
  command recv port cmdIn
  telemetry port tlmOut
  sync command cmd3()
  product record rec2: F32
  sync command cmd4(a0: M.N.S2, a1: M.BBA4)
  param prm30: I64 default 1
  param prm18: I32 default 1
  telemetry ch0: I32 update on change
  param prm29: U8 default 1
  param prm13: I8 default 1
  param prm0: U8 default 1
  param prm9: F64 default 1
  telemetry ch2: U16 update on change
  param prm8: I32 default 1
  product container cont0
  param prm21: I16 default 1
  product container cont3
  event ev1() severity diagnostic format "e"
  guarded command cmd0(a0: A8, a1: M.E9)
  param prm3: F32 default 1
  param prm14: I64 default 1
  param prm10: F32 default 1
  param prm4: U64 default 1
  event ev2(a0: I64) severity warning low format "e {}"
  param prm27: I32 default 1
  import M.If22
  guarded command cmd6(a0: U32)
  product container cont1
  param prm24: U64 default 1
  guarded command cmd2()
  param prm31: I64 default 1
  param prm15: I8 default 1
  event ev0(a0: M.E9) severity activity high format "e {}"
  product record rec1: M.S12 array
  product record rec0: M.S5
  telemetry ch3: M.S12 update on change
  param prm19: I8 default 1
  param prm1: I64 default 1
  param prm7: I64 default 1
  param prm5: I8 default 1
  param prm23: F32 default 1
  param prm17: F32 default 1
  param prm16: I32 default 1
  param prm28: U32 default 1
  param prm2: F64 default 1
  param prm22: I32 default 1
  product container cont4
  param prm11: F64 default 1
  param prm6: I32 default 1
  guarded command cmd5(a0: M.S5)
  product container cont2
  telemetry ch1: U8 update on change
  param prm25: U32 default 1
  telemetry ch4: M.BBA4
  param prm20: U32 default 1
  param prm12: U32 default 1
  param prm26: I32 default 1
  param prm32: I8 default 1
  output port po0: [6] M.P18
  guarded command cmd1(a0: F64)
}
}
module M {
dictionary array BBA4 = [3] U64
}
module M {
instance i25: K.C24 base id 0x10000
}
