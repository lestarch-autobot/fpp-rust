module M {
struct S1 { f1: [2] I8, f6: I8, f3: I32, f0: [2] I8, f5: I8, f4: U64, f7: bool, f2: U8, f8: [1] I8 }
}
module M {
module N {
constant c3 = [0, 1, 2, 3]
}
}
module K {
enum E6: I32 { K0, K1 }
}
module M {
dictionary array BBA7 = [K.BBc4 * 2] U16
}
module M {
array A9 = [M.c8 * 2] M.S2
}
module M {
enum E13: I32 { K0, K1, K2, K3, K4, K5 }
}
module M {
port P14(a0: F64)
}
module M {
port P15(ref a0: U8, a1: F64, ref a2: M.S2)
}
module M {
interface If18 {
  output port x2o0: [6] M.P14
  sync input port x2i1: [2] M.P15
  output port x2o2: M.P15
  output port x2o3: [2] M.P15
  output port x2o4: M.P14
  guarded input port x2i5: [1] M.P15
  guarded input port x2i6: [2] M.P14
  guarded input port x2i7: M.P14
  sync input port x2i8: M.P15
  sync input port x2i9: [6] M.P14
  guarded input port x2i10: [6] M.P14
  guarded input port x2i11: [6] M.P15
  output port x2o12: M.P14
  output port x2o13: M.P15
  output port x2o14: M.P15
  sync input port x2i15: [6] M.P15
  guarded input port x2i16: [6] M.P14
  output port x2o17: M.P14
  output port x2o18: [3] M.P14
  output port x2o19: [6] M.P14
  guarded input port x2i20: M.P15
  output port x2o21: [2] M.P15
  guarded input port x2i22: [6] M.P15
  output port x2o23: [6] M.P15
  guarded input port x2i24: [2] M.P15
  guarded input port x2i25: M.P14
  output port x2o26: M.P14
  output port x2o27: M.P15
  sync input port x2i28: M.P15
  output port x2o29: [6] M.P14
  sync input port x2i30: [2] M.P14
  output port x2o31: [6] M.P15
  output port x2o32: [2] M.P15
}
}
module M {
module N {
interface If19 {
  import M.N.If17
}
}
}
module M {
interface If20 {
  output port x4o0: [2] M.P14
  output port x4o1: [3] M.P15
  guarded input port x4i2: M.P14
  output port x4o3: M.P14
  output port x4o4: [1] M.P14
  sync input port x4i5: M.P14
  guarded input port x4i6: M.P14
  guarded input port x4i7: M.P15
  sync input port x4i8: [2] M.P15
  import M.N.If19
}
}
passive component C24 {
  command recv port cmdIn
  param set port prmSetOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  product request port productRequestOut
  telemetry port tlmOut
  product send port productSendOut
  param get port prmGetOut
  time get port timeGetOut
  text event port textEventOut
  product get port productGetOut
  event port eventOut
  sync input port pi0: M.P15
  output port po1: [1] M.P14
  output port po2: [6] M.P14
  import M.If18
  import M.N.If19
  telemetry ch0: K.A12 id 0x0
  telemetry ch1: U16 update on change
  telemetry ch2: U32 update on change
  telemetry ch3: I8 id 0x9
  telemetry ch4: U8 id 0xC update on change
  telemetry ch5: K.E6 id 0xF
  telemetry ch6: S11
  telemetry ch7: F32 id 0x15
  telemetry ch8: I8 update on change
  event ev0(a0: M.A9, a1: U32) severity diagnostic format "e {} {}"
  sync command cmd0()
  product record rec0: M.BBA7
  product record rec1: U64
  product record rec2: M.BBA7 array
  product record rec3: M.S2
  product record rec4: U64 array
  product record rec5: I32 id 0xF
  product record rec6: bool
  product record rec7: M.E5 id 0x15
  product record rec8: M.E5 array id 0x18
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  product container cont9
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13
  product container cont14
  product container cont15
  product container cont16
  product container cont17
  product container cont18
  product container cont19
  product container cont20
  product container cont21
  product container cont22 id 0x42
  product container cont23 id 0x45
  product container cont24
  product container cont25
  product container cont26 id 0x4E
  product container cont27
  product container cont28
  product container cont29 id 0x57
  product container cont30
  product container cont31 id 0x5D
  product container cont32 id 0x60
}
module M {
active component C26 {
  command reg port cmdRegOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  command recv port cmdIn
  sync product recv port productRecvIn
  product get port productGetOut
  param get port prmGetOut
  param set port prmSetOut
  event port eventOut
  time get port timeGetOut
  product send port productSendOut
  product request port productRequestOut
  text event port textEventOut
  guarded input port pi0: [3] M.P15
  import K.If21
  async command NOP
  telemetry ch0: F64 update on change
  telemetry ch1: I8 update on change
  telemetry ch2: U16 id 0x6
  telemetry ch3: F32 id 0x9 update on change
  telemetry ch4: I64 update on change
  telemetry ch5: I8 id 0xF
  telemetry ch6: U64 id 0x12 update on change
  telemetry ch7: I64 update on change
  telemetry ch8: U64 id 0x18
  telemetry ch9: F32
  telemetry ch10: M.E13 id 0x1E
  telemetry ch11: M.BBA7 id 0x21
  telemetry ch12: K.E6 id 0x24 update on change
  telemetry ch13: I64 update on change
  telemetry ch14: M.S2
  telemetry ch15: K.A12
  telemetry ch16: M.E5 id 0x30 update on change
  telemetry ch17: M.E13
  telemetry ch18: U64 id 0x36 update on change
  telemetry ch19: M.BBA7
  telemetry ch20: I32 id 0x3C
  telemetry ch21: U64 id 0x3F
  telemetry ch22: U32 id 0x42 update on change
  telemetry ch23: U64 update on change
  telemetry ch24: F64 update on change
  telemetry ch25: K.A12 id 0x4B
  telemetry ch26: I8 id 0x4E update on change
  telemetry ch27: I32 id 0x51
  telemetry ch28: K.A12 id 0x54
  telemetry ch29: U16 update on change
  telemetry ch30: M.BBA7 id 0x5A
  telemetry ch31: U16 id 0x5D update on change
  telemetry ch32: U32 update on change
  event ev0() severity diagnostic format "e"
  event ev1() severity warning low format "e"
  event ev2(a0: string) severity diagnostic format "e {}"
  event ev3() severity activity high format "e"
  event ev4(a0: S11) severity activity high format "e {}"
  event ev5(a0: U16, a1: M.A9) severity diagnostic format "e {} {}"
  sync command cmd0()
  async command cmd1(a0: M.A9, a1: M.E5)
  guarded command cmd2(a0: M.E5)
  async command cmd3()
  sync command cmd4(a0: M.BBA7, a1: M.E5)
  sync command cmd5(a0: K.E6)
  sync command cmd6()
  guarded command cmd7()
  guarded command cmd8()
  param prm0: I32 default 1 id 0x0
  product record rec0: I32
  product record rec1: K.E6 id 0x3
  product record rec2: I16 id 0x6
  product record rec3: M.BBA7
  product record rec4: U64 array id 0xC
  product record rec5: K.A12
  product record rec6: U16
  product record rec7: M.S2 id 0x15
  product record rec8: K.A12
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  internal port ip0(a0: U16, a1: S11)
  internal port ip1(a0: M.S2)
  internal port ip2(a0: M.S2)
  internal port ip3(a0: bool)
  internal port ip4(a0: S11)
  internal port ip5()
  internal port ip6()
  internal port ip7(a0: M.S1)
  internal port ip8(a0: M.S2)
}
}
module K {
deployment topology AaTop30 {
  instance M.N.i27
  import M.AaTop29
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.N.i27.ch25
      M.N.i27.ch30
      M.N.i27.ch7
      M.N.i27.ch12
    }
    packet Pk1 id 2 group 0 {
      M.N.i27.ch3
      M.N.i27.ch27
      M.N.i27.ch24
      M.N.i27.ch0
    }
    packet Pk2 id 4 group 0 {
      M.N.i27.ch5
      M.N.i27.ch9
      M.N.i27.ch21
      M.N.i27.ch26
    }
  } omit {
    M.N.i27.ch19
    M.N.i27.ch23
    M.N.i27.ch6
    M.N.i27.ch2
    M.N.i27.ch15
    M.N.i27.ch8
    M.N.i27.ch32
    M.N.i27.ch28
    M.N.i27.ch14
    M.N.i27.ch17
    M.N.i27.ch22
    M.N.i27.ch31
    M.N.i27.ch1
    M.N.i27.ch11
    M.N.i27.ch29
    M.N.i27.ch16
    M.N.i27.ch20
    M.N.i27.ch10
    M.N.i27.ch18
    M.N.i27.ch13
    M.N.i27.ch4
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      M.N.i27.ch3
      M.N.i27.ch17
      M.N.i27.ch14
    }
    packet Pk1 id 2 group 3 {
      M.N.i27.ch16
      M.N.i27.ch1
      M.N.i27.ch21
    }
    packet Pk2 id 4 group 1 {
      M.N.i27.ch22
      M.N.i27.ch0
    }
    packet Pk3 id 6 group 1 {
      M.N.i27.ch27
      M.N.i27.ch26
    }
    packet Pk4 group 1 {
      M.N.i27.ch2
      M.N.i27.ch4
    }
    packet Pk5 group 1 {
      M.N.i27.ch23
      M.N.i27.ch30
    }
    packet Pk6 group 2 {
      M.N.i27.ch12
      M.N.i27.ch5
    }
  } omit {
    M.N.i27.ch9
    M.N.i27.ch20
    M.N.i27.ch6
    M.N.i27.ch28
    M.N.i27.ch18
    M.N.i27.ch32
    M.N.i27.ch10
    M.N.i27.ch11
    M.N.i27.ch31
    M.N.i27.ch8
    M.N.i27.ch25
    M.N.i27.ch13
    M.N.i27.ch7
    M.N.i27.ch15
    M.N.i27.ch19
    M.N.i27.ch29
    M.N.i27.ch24
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 0 {
      M.N.i27.ch27
    }
    packet Pk1 group 0 {
      M.N.i27.ch6
    }
    packet Pk2 group 2 {
      M.N.i27.ch4
      M.N.i27.ch4
    }
    packet Pk3 id 6 group 1 {
      M.N.i27.ch29
    }
    packet Pk4 id 8 group 2 {
      M.N.i27.ch20
    }
    packet Pk5 group 3 {
      M.N.i27.ch0
      M.N.i27.ch0
    }
    packet Pk6 id 12 group 2 {
      M.N.i27.ch8
    }
    packet Pk7 id 14 group 0 {
      
    }
    packet Pk8 group 0 {
      
    }
    packet Pk9 id 18 group 0 {
      
    }
    packet Pk10 id 20 group 0 {
      
    }
    packet Pk11 id 22 group 1 {
      
    }
    packet Pk12 id 24 group 2 {
      
    }
    packet Pk13 group 1 {
      
    }
    packet Pk14 id 28 group 0 {
      
    }
    packet Pk15 group 3 {
      
    }
    packet Pk16 id 32 group 1 {
      
    }
    packet Pk17 group 0 {
      
    }
    packet Pk18 group 0 {
      
    }
    packet Pk19 group 2 {
      M.N.i27.ch27
    }
    packet Pk20 group 3 {
      
    }
    packet Pk21 id 42 group 1 {
      
    }
    packet Pk22 id 44 group 2 {
      
    }
    packet Pk23 id 46 group 0 {
      
    }
    packet Pk24 group 3 {
      
    }
    packet Pk25 group 2 {
      
    }
    packet Pk26 id 52 group 3 {
      
    }
    packet Pk27 id 54 group 3 {
      
    }
    packet Pk28 group 3 {
      
    }
    packet Pk29 id 58 group 3 {
      
    }
    packet Pk30 group 3 {
      
    }
    packet Pk31 group 2 {
      
    }
    packet Pk32 id 64 group 3 {
      
    }
    packet Pk33 id 66 group 1 {
      
    }
  } omit {
    M.N.i27.ch12
    M.N.i27.ch3
    M.N.i27.ch11
    M.N.i27.ch30
    M.N.i27.ch5
    M.N.i27.ch24
    M.N.i27.ch32
    M.N.i27.ch1
    M.N.i27.ch22
    M.N.i27.ch18
    M.N.i27.ch25
    M.N.i27.ch15
    M.N.i27.ch2
    M.N.i27.ch31
    M.N.i27.ch21
    M.N.i27.ch7
    M.N.i27.ch10
    M.N.i27.ch16
    M.N.i27.ch23
    M.N.i27.ch14
    M.N.i27.ch26
    M.N.i27.ch13
    M.N.i27.ch17
    M.N.i27.ch28
    M.N.i27.ch9
    M.N.i27.ch19
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 0 {
      M.N.i27.ch32
    }
    packet Pk1 id 2 group 0 {
      M.N.i27.ch14
    }
    packet Pk2 id 4 group 0 {
      M.N.i27.ch3
    }
    packet Pk3 group 3 {
      M.N.i27.ch11
    }
    packet Pk4 group 2 {
      M.N.i27.ch28
    }
    packet Pk5 id 10 group 0 {
      
    }
    packet Pk6 group 2 {
      
    }
    packet Pk7 group 3 {
      
    }
    packet Pk8 group 1 {
      M.N.i27.ch11
    }
    packet Pk9 group 3 {
      
    }
    packet Pk10 group 3 {
      
    }
    packet Pk11 id 22 group 3 {
      
    }
    packet Pk12 group 1 {
      M.N.i27.ch11
    }
    packet Pk13 group 0 {
      
    }
    packet Pk14 group 2 {
      
    }
    packet Pk15 group 3 {
      M.N.i27.ch14
    }
    packet Pk16 group 1 {
      
    }
    packet Pk17 group 2 {
      
    }
    packet Pk18 group 0 {
      
    }
    packet Pk19 group 2 {
      M.N.i27.ch11
    }
    packet Pk20 id 40 group 1 {
      
    }
    packet Pk21 group 3 {
      
    }
    packet Pk22 id 44 group 2 {
      
    }
    packet Pk23 id 46 group 2 {
      
    }
    packet Pk24 id 48 group 2 {
      
    }
    packet Pk25 id 50 group 3 {
      
    }
    packet Pk26 group 0 {
      
    }
    packet Pk27 group 3 {
      
    }
    packet Pk28 group 3 {
      
    }
    packet Pk29 id 58 group 2 {
      
    }
    packet Pk30 id 60 group 2 {
      
    }
    packet Pk31 group 2 {
      
    }
    packet Pk32 id 64 group 1 {
      
    }
    packet Pk33 id 66 group 2 {
      
    }
  } omit {
    M.N.i27.ch5
    M.N.i27.ch18
    M.N.i27.ch19
    M.N.i27.ch17
    M.N.i27.ch16
    M.N.i27.ch25
    M.N.i27.ch13
    M.N.i27.ch2
    M.N.i27.ch12
    M.N.i27.ch10
    M.N.i27.ch22
    M.N.i27.ch21
    M.N.i27.ch7
    M.N.i27.ch26
    M.N.i27.ch20
    M.N.i27.ch27
    M.N.i27.ch4
    M.N.i27.ch9
    M.N.i27.ch23
    M.N.i27.ch24
    M.N.i27.ch29
    M.N.i27.ch0
    M.N.i27.ch8
    M.N.i27.ch30
    M.N.i27.ch1
    M.N.i27.ch31
    M.N.i27.ch6
    M.N.i27.ch15
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 3 {
      M.N.i27.ch17
      M.N.i27.ch22
      M.N.i27.ch23
      M.N.i27.ch19
      M.N.i27.ch20
      M.N.i27.ch13
      M.N.i27.ch2
      M.N.i27.ch12
      M.N.i27.ch9
      M.N.i27.ch3
      M.N.i27.ch6
      M.N.i27.ch28
      M.N.i27.ch24
      M.N.i27.ch4
      M.N.i27.ch14
      M.N.i27.ch16
      M.N.i27.ch21
      M.N.i27.ch25
      M.N.i27.ch8
      M.N.i27.ch18
      M.N.i27.ch1
      M.N.i27.ch29
      M.N.i27.ch11
      M.N.i27.ch26
      M.N.i27.ch15
      M.N.i27.ch5
      M.N.i27.ch30
      M.N.i27.ch31
      M.N.i27.ch27
      M.N.i27.ch0
      M.N.i27.ch7
      M.N.i27.ch8
    }
  } omit {
    M.N.i27.ch32
    M.N.i27.ch10
  }
}
}
