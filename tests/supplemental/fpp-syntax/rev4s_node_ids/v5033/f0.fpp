module M {
struct S2 { f8: I16, f3: I8, f6: I32, f2: U8, f1: U16, f4: F64, f5: F64, f7: M.S1, f0: F64 }
}
module M {
dictionary enum E5: I32 { K0, K1, K2, K3, K4, K5, K6 }
}
module K {
array A12 = [M.c8 + 1] bool
}
module M {
queued component C22 {
  telemetry port tlmOut
  command recv port cmdIn
  param set port prmSetOut
  product get port productGetOut
  sync product recv port productRecvIn
  product request port productRequestOut
  event port eventOut
  command resp port cmdResponseOut
  product send port productSendOut
  text event port textEventOut
  param get port prmGetOut
  command reg port cmdRegOut
  time get port timeGetOut
  product container cont2
  internal port ip1(a0: F32, a1: M.S2)
  product record rec7: M.A9
  async input port pi21: M.P15
  async command cmd26()
  guarded input port pi8: [3] M.P14
  internal port ip3(a0: M.S2, a1: U16)
  guarded input port pi24: M.P14
  product container cont6
  output port po12: [6] M.P15
  product record rec2: F64 array
  async input port pi20: [3] M.P14
  param prm1: F32 default 1
  sync command cmd8(a0: I8, a1: M.E13)
  async command cmd13()
  async command cmd30()
  event ev2(a0: M.E13) severity diagnostic format "e {}"
  product record rec6: bool array
  event ev5(a0: I64) severity diagnostic format "e {}"
  output port po26: M.P15
  product container cont11
  guarded command cmd24(a0: M.S1)
  async input port pi29: M.P14
  sync command cmd16()
  param prm3: F64 default 1
  product container cont10
  async input port pi9: [2] M.P15
  product container cont9
  param prm4: U8 default 1
  output port po10: [3] M.P14
  sync command cmd0()
  product container cont4
  sync command cmd12()
  product record rec8: bool
  event ev0(a0: M.S1, a1: K.E6) severity activity high format "e {} {}"
  output port po2: [3] M.P15
  product record rec3: M.E13 array
  product record rec0: I32
  sync command cmd19(a0: I32)
  sync command cmd17(a0: S11)
  sync command cmd1(a0: M.A9, a1: M.S1)
  internal port ip4(a0: K.A12, a1: string)
  guarded command cmd7(a0: F32)
  product container cont1
  sync command cmd29(a0: K.A12)
  param prm7: U8 default 1
  sync command cmd25()
  event ev4(a0: U16) severity diagnostic format "e {}"
  product container cont3
  param prm8: I32 default 1
  event ev1() severity activity high format "e"
  param prm2: U64 default 1
  event ev6(a0: F64) severity warning low format "e {}"
  telemetry ch2: M.A9
  guarded input port pi11: [2] M.P14
  output port po32: M.P15
  output port po18: [3] M.P14
  guarded command cmd2()
  sync input port pi5: [3] M.P14
  product record rec11: K.A12
  async command cmd18(a0: U32, a1: M.E5)
  param prm0: I16 default 1
  output port po25: M.P15
  async command cmd14(a0: F32, a1: bool)
  async input port pi22: M.P14
  product record rec9: S11
  guarded command cmd28(a0: K.E6, a1: bool)
  guarded command cmd3(a0: M.BBA7, a1: K.A12)
  sync input port pi31: [3] M.P15
  output port po13: M.P14
  async input port pi6: M.P15
  guarded command cmd11()
  product container cont5
  output port po16: M.P14
  sync input port pi23: M.P15
  event ev3() severity activity high format "e"
  guarded command cmd15(a0: U16, a1: F32)
  telemetry ch3: I64 update on change
  async input port pi0: M.P14
  product record rec10: F32
  async input port pi27: M.P14
  output port po15: M.P15
  product record rec1: M.S1
  sync command cmd21()
  product record rec5: M.E13
  product container cont7
  guarded command cmd32(a0: M.E13)
  param prm6: I32 default 1
  sync input port pi7: [6] M.P15
  guarded command cmd20()
  guarded command cmd31(a0: F64, a1: M.BBA7)
  sync input port pi1: [1] M.P15
  async command cmd10()
  sync input port pi28: [6] M.P14
  product record rec4: I16
  async command cmd9(a0: F32)
  internal port ip2()
  internal port ip0(a0: M.BBA7)
  guarded input port pi17: [6] M.P15
  async input port pi14: [2] M.P14
  product container cont0
  param prm5: U32 default 1
  output port po4: M.P15
  telemetry ch0: I32
  guarded command cmd6(a0: M.BBA7)
  guarded command cmd27(a0: M.S2)
  guarded command cmd5(a0: K.E6, a1: I64)
  sync command cmd4(a0: U8, a1: M.E5)
  guarded input port pi3: [6] M.P14
  sync command cmd22(a0: M.S1)
  guarded input port pi19: M.P15
  product container cont8
  async input port pi30: [6] M.P14
  telemetry ch1: M.S2 update on change
  async command cmd23(a0: F64, a1: F32)
}
}
module M {
module N {
deployment topology Top28 {
  instance M.N.i27
  connections G0 {
    M.N.i27.x1o26 -> M.N.i27.x1i14
    M.N.i27.x1o20[0] -> M.N.i27.x1i21[0]
    M.N.i27.x4o1[0] -> M.N.i27.x1i11
    M.N.i27.x1o27 -> M.N.i27.x5i0
    M.N.i27.x1o19 -> M.N.i27.x1i24
  }
  connections G1 {
    M.N.i27.x1o26 -> M.N.i27.x1i4
    M.N.i27.x0o2 -> M.N.i27.x1i4
  }
  connections G2 {

  }
  connections G3 {
    M.N.i27.x1o16 -> M.N.i27.x1i1
    M.N.i27.x1o12[0] -> M.N.i27.x1i9
    M.N.i27.x4o4 -> M.N.i27.x5i3
    M.N.i27.x1o20 -> M.N.i27.x4i2[0]
    M.N.i27.x1o6[0] -> M.N.i27.x4i5
    M.N.i27.x1o20 -> M.N.i27.x4i6
    M.N.i27.x1o31[0] -> M.N.i27.x5i0
    M.N.i27.x5o4[0] -> M.N.i27.x5i0[0]
    M.N.i27.x1o5 -> M.N.i27.x5i0
    M.N.i27.x1o12 -> M.N.i27.x0i0
    M.N.i27.x1o0[0] -> M.N.i27.x0i3[2]
    M.N.i27.x4o3[0] -> M.N.i27.x1i32
    M.N.i27.x1o7[0] -> M.N.i27.x1i18
    M.N.i27.x4o1 -> M.N.i27.pi0
    M.N.i27.x1o28 -> M.N.i27.x4i6
    M.N.i27.x4o1 -> M.N.i27.x5i2
    M.N.i27.x1o3 -> M.N.i27.x0i3
    M.N.i27.x1o5 -> M.N.i27.x1i24
    M.N.i27.x1o8 -> M.N.i27.pi0
    M.N.i27.x1o6 -> M.N.i27.x0i0
    M.N.i27.x1o3 -> M.N.i27.x1i2
    M.N.i27.x1o29 -> M.N.i27.x5i0
  }
  connections G4 {
    M.N.i27.x1o29[1] -> M.N.i27.pi0
    M.N.i27.x1o17 -> M.N.i27.x1i9[0]
    M.N.i27.x1o20 -> M.N.i27.x5i3
    M.N.i27.x1o17[1] -> M.N.i27.x1i4[1]
    M.N.i27.x0o1[0] -> M.N.i27.x5i2[0]
    M.N.i27.x1o6[2] -> M.N.i27.x1i14
    M.N.i27.x0o2[1] -> M.N.i27.x1i14
    M.N.i27.x0o2[2] -> M.N.i27.x1i13[1]
    M.N.i27.x1o23 -> M.N.i27.x1i13
    M.N.i27.x1o0 -> M.N.i27.x1i4
    M.N.i27.x1o5 -> M.N.i27.x1i11[0]
    M.N.i27.x1o27 -> M.N.i27.x1i30[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.N.i27.ch5
      M.N.i27.ch24
    }
    packet Pk1 group 1 {
      M.N.i27.ch0
      M.N.i27.ch3
    }
  } omit {
    M.N.i27.ch31
    M.N.i27.ch10
    M.N.i27.ch22
    M.N.i27.ch6
    M.N.i27.ch23
    M.N.i27.ch32
    M.N.i27.ch27
    M.N.i27.ch26
    M.N.i27.ch30
    M.N.i27.ch11
    M.N.i27.ch12
    M.N.i27.ch25
    M.N.i27.ch29
    M.N.i27.ch2
    M.N.i27.ch21
    M.N.i27.ch8
    M.N.i27.ch17
    M.N.i27.ch20
    M.N.i27.ch7
    M.N.i27.ch1
    M.N.i27.ch16
    M.N.i27.ch15
    M.N.i27.ch13
    M.N.i27.ch28
    M.N.i27.ch18
    M.N.i27.ch9
    M.N.i27.ch4
    M.N.i27.ch19
    M.N.i27.ch14
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 3 {
      M.N.i27.ch27
    }
    packet Pk1 id 2 group 0 {
      M.N.i27.ch31
    }
    packet Pk2 id 4 group 0 {
      M.N.i27.ch27
    }
    packet Pk3 group 2 {
      
    }
    packet Pk4 group 1 {
      
    }
    packet Pk5 id 10 group 3 {
      
    }
    packet Pk6 group 0 {
      
    }
    packet Pk7 group 3 {
      
    }
    packet Pk8 group 3 {
      
    }
    packet Pk9 group 0 {
      
    }
    packet Pk10 id 20 group 2 {
      
    }
    packet Pk11 id 22 group 3 {
      
    }
    packet Pk12 group 0 {
      
    }
    packet Pk13 group 1 {
      
    }
    packet Pk14 group 2 {
      
    }
    packet Pk15 group 0 {
      
    }
    packet Pk16 group 0 {
      
    }
    packet Pk17 id 34 group 0 {
      M.N.i27.ch27
    }
    packet Pk18 group 1 {
      
    }
    packet Pk19 group 0 {
      M.N.i27.ch27
    }
    packet Pk20 id 40 group 1 {
      
    }
    packet Pk21 id 42 group 3 {
      
    }
    packet Pk22 group 2 {
      
    }
    packet Pk23 group 3 {
      
    }
    packet Pk24 id 48 group 2 {
      
    }
    packet Pk25 id 50 group 0 {
      M.N.i27.ch27
    }
    packet Pk26 group 0 {
      
    }
    packet Pk27 group 2 {
      
    }
    packet Pk28 group 1 {
      
    }
    packet Pk29 id 58 group 3 {
      
    }
    packet Pk30 id 60 group 3 {
      
    }
    packet Pk31 id 62 group 2 {
      
    }
    packet Pk32 group 1 {
      
    }
  } omit {
    M.N.i27.ch0
    M.N.i27.ch4
    M.N.i27.ch9
    M.N.i27.ch32
    M.N.i27.ch18
    M.N.i27.ch14
    M.N.i27.ch16
    M.N.i27.ch5
    M.N.i27.ch24
    M.N.i27.ch15
    M.N.i27.ch3
    M.N.i27.ch21
    M.N.i27.ch10
    M.N.i27.ch8
    M.N.i27.ch23
    M.N.i27.ch7
    M.N.i27.ch29
    M.N.i27.ch17
    M.N.i27.ch26
    M.N.i27.ch30
    M.N.i27.ch13
    M.N.i27.ch11
    M.N.i27.ch1
    M.N.i27.ch2
    M.N.i27.ch22
    M.N.i27.ch20
    M.N.i27.ch6
    M.N.i27.ch28
    M.N.i27.ch25
    M.N.i27.ch19
    M.N.i27.ch12
  }
}
}
}
module M {
topology AaTop29 {
  instance M.N.i27
  connections G0 {
    M.N.i27.x1o19 -> M.N.i27.x5i2
    M.N.i27.x4o0[0] -> M.N.i27.x1i10[0]
  }
  connections G1 {
    M.N.i27.x4o1 -> M.N.i27.x1i1[0]
    M.N.i27.x4o4[0] -> M.N.i27.x1i21
    M.N.i27.x1o3 -> M.N.i27.x1i4
    M.N.i27.x1o0 -> M.N.i27.x1i13[0]
    M.N.i27.x1o3[1] -> M.N.i27.x1i21[0]
    M.N.i27.x1o31[0] -> M.N.i27.x1i25
    M.N.i27.x0o1 -> M.N.i27.x5i0
    M.N.i27.x1o12 -> M.N.i27.x0i3
    M.N.i27.x1o20 -> M.N.i27.x1i18
    M.N.i27.x1o5 -> M.N.i27.x4i8[1]
    M.N.i27.x5o4[0] -> M.N.i27.x1i30
    M.N.i27.x4o1 -> M.N.i27.x1i1
    M.N.i27.x1o16 -> M.N.i27.x1i22
    M.N.i27.x1o6 -> M.N.i27.x1i9[0]
    M.N.i27.x1o28 -> M.N.i27.x0i0
    M.N.i27.x1o12 -> M.N.i27.x1i10
    M.N.i27.x1o7 -> M.N.i27.x1i14
    M.N.i27.x1o3 -> M.N.i27.x1i9
    M.N.i27.x1o27[0] -> M.N.i27.pi0
    M.N.i27.x4o0[1] -> M.N.i27.x1i21
    M.N.i27.x1o3 -> M.N.i27.x0i3[0]
    M.N.i27.x1o6 -> M.N.i27.x1i9
    M.N.i27.x1o0 -> M.N.i27.x1i21[0]
    M.N.i27.x1o5[1] -> M.N.i27.x4i8
    M.N.i27.x1o0 -> M.N.i27.x1i10
  }
  connections G2 {
    M.N.i27.x1o27[1] -> M.N.i27.x1i22[0]
    M.N.i27.x1o5 -> M.N.i27.x1i1[1]
    M.N.i27.x1o29 -> M.N.i27.pi0
  }
  connections G3 {
    M.N.i27.x4o1 -> M.N.i27.x1i11
    M.N.i27.x1o6 -> M.N.i27.x1i4
    M.N.i27.x4o3[0] -> M.N.i27.x0i0[0]
    M.N.i27.x1o23 -> M.N.i27.x4i2
    M.N.i27.x0o2[0] -> M.N.i27.x1i21[0]
    M.N.i27.x1o6 -> M.N.i27.x1i2[1]
    M.N.i27.x1o8[0] -> M.N.i27.x1i1
    M.N.i27.x1o29[1] -> M.N.i27.x1i24[1]
    M.N.i27.x1o26 -> M.N.i27.x1i14[2]
    M.N.i27.x1o0 -> M.N.i27.x0i3
    M.N.i27.x1o20[1] -> M.N.i27.x1i2
  }
  connections G4 {
    M.N.i27.x1o6 -> M.N.i27.x0i0[0]
    M.N.i27.x1o3[4] -> M.N.i27.x0i0[2]
    M.N.i27.x1o17 -> M.N.i27.x1i10[0]
    M.N.i27.x1o6[5] -> M.N.i27.x1i18
    M.N.i27.x1o17 -> M.N.i27.x5i3
    M.N.i27.x0o2[1] -> M.N.i27.x4i6
    M.N.i27.x1o20 -> M.N.i27.x1i10[0]
    M.N.i27.x1o26 -> M.N.i27.x4i5[0]
  }
}
}
