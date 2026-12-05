module K {
enum E1 { K0, K1, K2, K3 }
}
module M {
dictionary array A3 = [5] I16
}
module M {
module N {
dictionary constant c6 = 1.5
}
}
module M {
constant c14 = K.AaE2.K3
}
module M {
dictionary enum E15 { K0, K1, K2, K3, K4, K5, K6 }
}
module K {
port P22(a0: M.N.E10, ref a1: U8, ref a2: U8)
}
module K {
interface If27 {
  guarded input port x4i0: [6] M.N.P18
  output port x4o1: [6] M.N.P21
  guarded input port x4i2: [2] M.N.P18
  output port x4o3: [3] M.N.P18
  output port x4o4: [1] M.N.P18
  sync input port x4i5: [2] K.P22
  output port x4o6: [6] M.N.P18
}
}
module M {
module N {
passive component C29 {
  sync product recv port productRecvIn
  text event port textEventOut
  param get port prmGetOut
  product send port productSendOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  product request port productRequestOut
  command recv port cmdIn
  event port eventOut
  time get port timeGetOut
  product get port productGetOut
  param set port prmSetOut
  command reg port cmdRegOut
  sync command cmd3(a0: M.N.E10)
  sync command cmd4()
  product record rec5: M.T9
  product container cont0
  guarded command cmd2(a0: M.N.A8, a1: M.A5)
  telemetry ch0: F64 update on change
  product record rec3: I8
  param prm4: I64 default 1
  event ev7() severity warning low format "e"
  event ev3() severity diagnostic format "e"
  guarded command cmd5(a0: M.A11)
  param prm0: U32 default 1
  event ev4() severity diagnostic format "e"
  product record rec6: M.N.A8 array
  import M.If28
  event ev2(a0: M.A3, a1: M.E15) severity diagnostic format "e {} {}"
  event ev5(a0: bool) severity warning low format "e {}"
  product record rec1: M.N.E10
  product record rec4: F32 array
  guarded command cmd1(a0: M.N.E10)
  event ev11(a0: U8, a1: M.BBA16) severity warning low format "e {} {}"
  product record rec0: M.BBA16 array
  param prm5: F64 default 1
  product record rec2: M.A11 array
  param prm2: U16 default 1
  product container cont2
  sync command cmd6()
  event ev9(a0: bool) severity diagnostic format "e {}"
  telemetry ch1: U32
  event ev0(a0: K.E1, a1: M.A11) severity warning low format "e {} {}"
  guarded command cmd0()
  param prm1: I32 default 1
  param prm3: U64 default 1
  event ev6() severity warning low format "e"
  product container cont1
  event ev1(a0: F32, a1: M.BBA16) severity activity high format "e {} {}"
  event ev8(a0: I8, a1: I64) severity activity high format "e {} {}"
  event ev10(a0: I16, a1: M.N.E10) severity activity high format "e {} {}"
}
}
}
module K {
active component C30 {
  telemetry port tlmOut
  product send port productSendOut
  product get port productGetOut
  param set port prmSetOut
  param get port prmGetOut
  product request port productRequestOut
  event port eventOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  time get port timeGetOut
  command reg port cmdRegOut
  command recv port cmdIn
  text event port textEventOut
  event ev1() severity activity high format "e"
  async command cmd2(a0: M.N.E10)
  telemetry ch3: I32 update on change
  product container cont2
  sync command cmd5(a0: M.A3)
  telemetry ch0: F64
  guarded command cmd0(a0: BBT4)
  telemetry ch1: BBT4
  guarded input port pi2: [3] K.P22
  output port po0: [3] M.N.P18
  import BBIf23
  telemetry ch6: U64
  guarded input port pi4: M.P19
  telemetry ch5: I32
  sync command cmd4(a0: K.E1, a1: M.N.A8)
  product record rec1: F32
  event ev3() severity diagnostic format "e"
  product container cont0
  output port po3: M.P20
  event ev2() severity diagnostic format "e"
  param prm2: U16 default 1
  telemetry ch2: string size 17
  sync input port pi1: [6] M.P19
  product container cont1
  telemetry ch4: U16 update on change
  async command NOP
  event ev0(a0: M.BBA16, a1: M.E15) severity warning low format "e {} {}"
  product container cont4
  async command cmd7()
  product record rec0: U64
  product container cont3
  async command cmd1()
  guarded command cmd3(a0: F64)
  internal port ip0()
  param prm1: I32 default 1
  sync command cmd8(a0: I8)
  async command cmd6(a0: M.A3)
  param prm0: U16 default 1
}
}
module M {
passive component C31 {
  sync product recv port productRecvIn
  product send port productSendOut
  event port eventOut
  product request port productRequestOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  command reg port cmdRegOut
  param get port prmGetOut
  product get port productGetOut
  command resp port cmdResponseOut
  param set port prmSetOut
  command recv port cmdIn
  output port po0: [3] M.P17
  output port po1: M.P20
  sync input port pi2: [2] K.P22
  guarded input port pi3: [2] M.P19
  sync input port pi4: M.P17
  guarded input port pi5: [6] M.P20
  sync input port pi6: [3] M.N.P21
  import M.BBIf26
  telemetry ch0: string size 29 id 0x0 update on change
  event ev0(a0: M.N.E10, a1: string) severity activity high format "e {} {}"
  event ev1(a0: BBT4) severity activity high id 0x3 format "e {}"
  event ev2(a0: K.AaE2) severity diagnostic id 0x6 format "e {}"
  event ev3(a0: U64) severity diagnostic format "e {}"
  event ev4(a0: M.N.S7, a1: BBT4) severity warning low id 0xC format "e {} {}"
  event ev5(a0: K.E1) severity warning low format "e {}"
  event ev6(a0: U8) severity diagnostic id 0x12 format "e {}"
  sync command cmd0(a0: U64, a1: M.N.E10)
  guarded command cmd1()
  guarded command cmd2()
  sync command cmd3(a0: M.N.E10)
  sync command cmd4(a0: M.A5, a1: string)
  guarded command cmd5(a0: U8)
  guarded command cmd6(a0: M.A3)
  sync command cmd7(a0: string size 11, a1: I16)
  sync command cmd8(a0: I16)
  guarded command cmd9()
  sync command cmd10(a0: I32)
  sync command cmd11(a0: M.A5)
  sync command cmd12()
  sync command cmd13(a0: F32)
  guarded command cmd14()
  guarded command cmd15(a0: I32)
  sync command cmd16(a0: K.AaE2, a1: F32)
  guarded command cmd17(a0: bool, a1: string size 35)
  sync command cmd18()
  sync command cmd19(a0: M.N.A8, a1: U32)
  guarded command cmd20(a0: I8)
  guarded command cmd21(a0: I32, a1: M.N.S7)
  sync command cmd22(a0: U32)
  sync command cmd23(a0: M.BBA16)
  guarded command cmd24(a0: U8, a1: M.A3)
  sync command cmd25(a0: U64)
  guarded command cmd26(a0: U16, a1: string size 34)
  sync command cmd27()
  guarded command cmd28(a0: bool)
  guarded command cmd29()
  sync command cmd30()
  sync command cmd31()
  sync command cmd32(a0: U8)
  sync command cmd33(a0: F64)
  param prm0: I64 default 1 id 0x0
  param prm1: F32 default 1
  param prm2: I16 default 1
  product record rec0: M.E15 array
  product record rec1: I32
  product record rec2: U32
  product record rec3: K.AaE2
  product record rec4: U32 array id 0xC
  product record rec5: M.A5
  product record rec6: I64
  product record rec7: U16 id 0x15
  product record rec8: M.E15 id 0x18
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6 id 0x12
}
}
module M {
active component BBC32 {
  product request port productRequestOut
  param get port prmGetOut
  telemetry port tlmOut
  event port eventOut
  sync product recv port productRecvIn
  product send port productSendOut
  command resp port cmdResponseOut
  product get port productGetOut
  command recv port cmdIn
  param set port prmSetOut
  time get port timeGetOut
  command reg port cmdRegOut
  text event port textEventOut
  guarded input port pi13: M.N.P18
  telemetry ch6: U8
  output port po10: [1] M.P20
  guarded input port pi0: [6] M.N.P21
  sync command cmd5()
  guarded command cmd9()
  telemetry ch2: M.E15 update on change
  sync command cmd32(a0: F32)
  telemetry ch4: U16 update on change
  async command cmd27(a0: U32)
  sync command cmd29(a0: M.A11)
  telemetry ch1: I64
  internal port ip4()
  output port po8: [6] M.N.P18
  product container cont0
  output port po16: [3] M.P19
  event ev1(a0: U8) severity activity high format "e {}"
  guarded input port pi29: [6] M.N.P21
  sync command cmd21()
  sync command cmd23()
  sync command cmd12(a0: F32)
  event ev6(a0: U16, a1: M.N.S7) severity diagnostic format "e {} {}"
  async command cmd8(a0: I64)
  async command cmd15(a0: F64)
  sync command cmd16(a0: K.E1)
  output port po31: M.N.P21
  guarded command cmd20()
  sync command cmd13()
  guarded input port pi20: [3] K.P22
  telemetry ch3: M.A3
  output port po23: [6] M.P17
  guarded command cmd6(a0: F64, a1: K.E1)
  event ev5(a0: string, a1: M.A3) severity diagnostic format "e {} {}"
  internal port ip3()
  event ev4(a0: M.T9, a1: M.A11) severity warning low format "e {} {}"
  param prm2: I8 default 1
  guarded command cmd17(a0: M.N.S7)
  param prm6: U32 default 1
  internal port ip0(a0: I16, a1: M.E15)
  async command cmd3()
  sync input port pi27: [3] M.P17
  output port po7: [2] M.P19
  sync command cmd14()
  param prm1: U32 default 1
  internal port ip2(a0: F32)
  telemetry ch0: U32
  sync input port pi12: [3] K.P22
  event ev3() severity diagnostic format "e"
  internal port ip1(a0: U64, a1: M.N.S7)
  sync command cmd19()
  async command cmd10(a0: M.BBA16, a1: U8)
  telemetry ch5: I64 update on change
  sync command cmd24()
  sync command cmd2()
  param prm3: U8 default 1
  async input port pi2: M.P17
  async input port pi14: M.P17
  param prm5: F64 default 1
  guarded command cmd11()
  guarded input port pi30: [3] M.P19
  async command cmd1(a0: I64, a1: K.E1)
  guarded input port pi24: [1] M.N.P21
  event ev0(a0: U64, a1: U8) severity warning low format "e {} {}"
  output port po9: [6] M.N.P21
  product record rec1: M.N.S7 array
  sync command cmd4(a0: U32)
  async input port pi1: [3] K.P22
  guarded input port pi26: [3] K.P22
  sync command cmd22(a0: M.BBA16)
  event ev7() severity warning low format "e"
  event ev2(a0: U64) severity warning low format "e {}"
  sync command cmd25(a0: M.T9)
  param prm4: U16 default 1
  output port po4: [6] M.P20
  output port po22: [3] M.N.P18
  sync command cmd31()
  output port po28: [1] M.N.P18
  async input port pi25: [6] M.P17
  event ev8(a0: M.N.S7) severity warning low format "e {}"
  output port po33: K.P22
  output port po3: [1] M.P19
  sync command cmd7()
  output port po11: [2] K.P22
  output port po6: [2] M.N.P18
  guarded input port pi18: [2] M.P20
  sync command cmd0(a0: M.N.A8)
  async command cmd26()
  param prm0: I16 default 1
  guarded input port pi19: [6] K.P22
  product record rec0: I64
  guarded input port pi21: [2] M.P17
  async command cmd18(a0: F64, a1: M.BBA16)
  output port po32: [2] M.P20
  async command cmd30(a0: M.BBA16, a1: U16)
  async input port pi15: M.P19
  guarded input port pi17: [6] M.N.P21
  sync command cmd28(a0: BBT4)
  output port po5: [3] M.P17
}
}
module M {
instance i36: K.C30 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module M {
instance i37: M.BBC32 base id 0x30000 queue size 10 stack size 1024 priority 5
}
instance BBi39: M.C31 base id 0x50000
module M {
instance i40: M.N.C29 base id 0x60000
}
module M {
module N {
instance i43: M.C34 base id 0x90000 queue size 10
}
}
module M {
instance i45: M.C31 base id 0xB0000
}
deployment topology Top48 {
  import M.Top47
  instance M.i41
  instance M.i37
  connections G0 {
    M.i41.x0o0 -> M.i37.pi17[5]
    M.i41.x0o0[1] -> M.i37.pi17[1]
    M.i41.x0o2[0] -> M.i37.pi18
    M.i37.po31[0] -> M.i37.pi17
    M.i37.po5 -> M.i41.x0i6[0]
  }
  connections G1 {
    M.i37.po22[0] -> M.i37.pi13
    M.i41.x0o2 -> M.i37.pi18
    M.i41.po3 -> M.i37.pi18
    M.i37.po4 -> M.i37.pi18
    M.i37.po5[1] -> M.i41.x0i6
    M.i37.po16[0] -> M.i41.x0i3[1]
    M.i37.po4[1] -> M.i37.pi18[1]
    M.i37.po16[1] -> M.i41.pi4
    M.i37.po33 -> M.i37.pi19[1]
    M.i41.x0o2[2] -> M.i37.pi18[0]
    M.i41.po0 -> M.i37.pi13[0]
    M.i37.po3[0] -> M.i37.pi30[2]
    M.i41.x0o1[0] -> M.i37.pi13
    M.i37.po11 -> M.i41.x0i4[2]
    M.i41.po0[1] -> M.i37.pi13
    M.i37.po16 -> M.i41.pi4[0]
    M.i37.po11[1] -> M.i37.pi19
    M.i37.po5[2] -> M.i37.pi2[0]
    M.i41.po0 -> M.i37.pi13[0]
    M.i37.po10 -> M.i37.pi18[1]
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      K.i46.ch0
    }
    packet Pk1 id 2 group 0 {
      M.i41.ch3
    }
    packet Pk2 group 3 {
      M.i36.ch5
    }
    packet Pk3 id 6 group 2 {
      M.i37.ch2
    }
    packet Pk4 group 2 {
      i38.ch0
    }
    packet Pk5 id 10 group 2 {
      M.i41.ch0
    }
    packet Pk6 group 2 {
      M.i37.ch1
    }
    packet Pk7 group 0 {
      M.i36.ch1
    }
    packet Pk8 id 16 group 1 {
      M.i36.ch6
    }
    packet Pk9 id 18 group 0 {
      M.i41.ch6
    }
    packet Pk10 group 0 {
      K.i42.ch0
    }
    packet Pk11 id 22 group 0 {
      M.i36.ch3
    }
    packet Pk12 group 2 {
      M.i41.ch2
    }
    packet Pk13 group 1 {
      M.i37.ch5
    }
    packet Pk14 group 1 {
      M.i40.ch0
    }
    packet Pk15 group 2 {
      M.i36.ch4
    }
    packet Pk16 id 32 group 1 {
      M.i36.ch2
    }
    packet Pk17 id 34 group 1 {
      M.i37.ch3
    }
    packet Pk18 group 0 {
      M.i41.ch4
    }
    packet Pk19 group 1 {
      M.i37.ch4
    }
    packet Pk20 group 3 {
      M.i37.ch6
    }
    packet Pk21 group 2 {
      M.i36.ch0
    }
    packet Pk22 id 44 group 1 {
      M.i40.ch1
    }
    packet Pk23 id 46 group 0 {
      
    }
    packet Pk24 group 2 {
      
    }
    packet Pk25 group 0 {
      
    }
    packet Pk26 id 52 group 1 {
      
    }
    packet Pk27 group 0 {
      M.i41.ch0
    }
    packet Pk28 group 3 {
      
    }
    packet Pk29 group 0 {
      
    }
    packet Pk30 group 1 {
      
    }
    packet Pk31 id 62 group 2 {
      
    }
    packet Pk32 group 3 {
      
    }
  } omit {
    M.i37.ch0
    M.i41.ch5
    M.i41.ch1
  }
}
