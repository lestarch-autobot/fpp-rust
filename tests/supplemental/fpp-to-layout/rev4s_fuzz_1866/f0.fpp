module M {
constant c3 = 3
}
module M {
dictionary type T4 = K.E2
}
struct S16 { f15: U32, f6: M.T14, f23: F64, f26: [2] U16, f16: K.BBS8, f0: [3] U8, f2: K.A9, f32: I64, f3: F64, f13: U64, f8: [3] I16, f11: I16, f7: U8, f21: U64, f27: I16, f25: K.A9, f30: I8, f28: I8, f9: U16, f33: [1] M.T14, f19: K.A9, f10: I32, f20: [3] F64, f5: I8, f17: U64, f14: F64, f18: F32, f22: U64, f31: I16, f24: I64, f12: U8, f4: U64, f1: K.E2, f29: I64 }
module M {
struct S18 { f4: F64, f2: M.T14, f1: U16, f0: [1] M.S6, f5: F64, f8: I32, f3: U16, f7: F32, f6: [1] U16 }
}
module K {
passive component BBC23 {
  product get port productGetOut
  time get port timeGetOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  product request port productRequestOut
  param get port prmGetOut
  telemetry port tlmOut
  text event port textEventOut
  product send port productSendOut
  param set port prmSetOut
  command recv port cmdIn
  event port eventOut
  product container cont23
  param prm25: U16 default 1
  sync input port pi8: AaP20
  product record rec8: K.BBS8
  param prm15: I64 default 1
  telemetry ch3: E11
  product container cont27
  param prm20: F64 default 1
  param prm13: U8 default 1
  product container cont6
  product container cont25
  telemetry ch16: U32 update on change
  param prm14: I64 default 1
  sync input port pi11: [3] P21
  param prm1: F32 default 1
  telemetry ch15: M.BBS10 update on change
  sync input port pi4: P21
  product container cont32
  product record rec11: bool
  telemetry ch22: K.E2 update on change
  product record rec2: I16
  telemetry ch9: K.E2
  product container cont11
  product container cont19
  product container cont31
  param prm26: F32 default 1
  product record rec4: M.AaS7
  product container cont9
  telemetry ch33: M.S6 update on change
  param prm28: U64 default 1
  param prm12: I32 default 1
  param prm9: U16 default 1
  product container cont5
  telemetry ch30: F32
  param prm4: U64 default 1
  product container cont22
  telemetry ch24: M.T14
  sync input port pi2: AaP20
  param prm5: I64 default 1
  telemetry ch11: I16 update on change
  product container cont18
  telemetry ch32: M.S18
  param prm24: F64 default 1
  param prm7: U16 default 1
  param prm18: I64 default 1
  product record rec3: I8
  product container cont7
  output port po3: [1] P21
  product container cont0
  telemetry ch29: M.S17 update on change
  telemetry ch25: K.A9 update on change
  product container cont30
  telemetry ch17: M.T14
  telemetry ch10: U64 update on change
  param prm21: F64 default 1
  product record rec6: E11
  telemetry ch6: I64 update on change
  product container cont3
  param prm11: I64 default 1
  telemetry ch14: M.N.E12
  output port po10: [6] AaP20
  product container cont29
  param prm32: F64 default 1
  param prm0: I8 default 1
  telemetry ch13: U16
  telemetry ch28: U32
  telemetry ch12: U8 update on change
  guarded input port pi9: [3] M.N.P19
  param prm17: U64 default 1
  guarded input port pi0: [2] M.N.P19
  param prm33: U64 default 1
  product container cont12
  product container cont21
  product container cont28
  product record rec10: string
  param prm22: F32 default 1
  telemetry ch31: K.A9 update on change
  sync input port pi1: [6] AaP20
  telemetry ch20: U64 update on change
  telemetry ch18: U64 update on change
  product record rec0: U64 array
  output port po6: [3] AaP20
  param prm31: U32 default 1
  telemetry ch21: I32 update on change
  product container cont20
  param prm16: I16 default 1
  product container cont26
  product container cont17
  param prm27: I16 default 1
  sync input port pi7: M.N.P19
  product container cont8
  product container cont16
  import If22
  param prm6: I64 default 1
  param prm3: U32 default 1
  telemetry ch23: I8
  telemetry ch0: U8 update on change
  sync input port pi5: M.N.P19
  product container cont2
  product container cont13
  param prm10: F64 default 1
  product record rec1: M.N.E12
  telemetry ch19: M.AaS7 update on change
  telemetry ch7: U16
  product container cont10
  product record rec7: M.T14
  telemetry ch5: M.S17 update on change
  telemetry ch2: F32
  telemetry ch4: M.S17 update on change
  telemetry ch26: I64 update on change
  product container cont33
  product record rec9: I64
  product container cont1
  product container cont24
  param prm2: U32 default 1
  telemetry ch1: M.S17
  param prm23: I16 default 1
  product container cont4
  product record rec5: M.BBS10 array
  telemetry ch27: I16 update on change
  product container cont15
  product container cont14
  param prm29: I8 default 1
  param prm19: I64 default 1
  telemetry ch8: M.AaS7 update on change
  param prm8: F64 default 1
  param prm30: I8 default 1
}
}
module M {
queued component C26 {
  command recv port cmdIn
  time get port timeGetOut
  product get port productGetOut
  event port eventOut
  sync product recv port productRecvIn
  text event port textEventOut
  product request port productRequestOut
  param get port prmGetOut
  param set port prmSetOut
  telemetry port tlmOut
  product send port productSendOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  output port po0: [2] M.N.P19
  guarded input port pi1: [2] M.N.P19
  output port po2: P21
  sync input port pi3: [6] AaP20
  guarded input port pi4: AaP20
  import If22
  async command NOP
  telemetry ch0: I8 update on change
  telemetry ch1: I32 update on change
  telemetry ch2: I8 id 0x6 update on change
  telemetry ch3: M.T14 id 0x9
  telemetry ch4: M.AaS7 id 0xC
  telemetry ch5: M.T14
  telemetry ch6: I16 id 0x12
  event ev0(a0: bool, a1: K.A9) severity warning low format "e {} {}"
  event ev1(a0: M.AaS7) severity warning low format "e {}"
  event ev2() severity diagnostic format "e"
  event ev3(a0: U64, a1: A15) severity activity high id 0x9 format "e {} {}"
  event ev4() severity diagnostic id 0xC format "e"
  event ev5(a0: M.S17, a1: string) severity diagnostic id 0xF format "e {} {}"
  event ev6(a0: K.E2, a1: U32) severity warning low format "e {} {}"
  event ev7(a0: U8) severity warning low format "e {}"
  event ev8(a0: I64, a1: M.T14) severity activity high format "e {} {}"
  event ev9(a0: I8, a1: string size 23) severity warning low id 0x1B format "e {} {}"
  event ev10(a0: K.BBS8, a1: string) severity diagnostic format "e {} {}"
  event ev11() severity diagnostic format "e"
  event ev12() severity diagnostic format "e"
  event ev13(a0: M.N.E12, a1: E11) severity diagnostic id 0x27 format "e {} {}"
  event ev14(a0: K.A9) severity diagnostic id 0x2A format "e {}"
  event ev15(a0: I64, a1: F32) severity diagnostic id 0x2D format "e {} {}"
  event ev16() severity activity high format "e"
  event ev17(a0: F64) severity activity high format "e {}"
  event ev18() severity diagnostic format "e"
  event ev19(a0: F32) severity diagnostic format "e {}"
  event ev20(a0: I8) severity warning low format "e {}"
  event ev21() severity warning low id 0x3F format "e"
  event ev22() severity activity high format "e"
  event ev23(a0: M.BBS10) severity diagnostic format "e {}"
  event ev24() severity activity high id 0x48 format "e"
  event ev25(a0: I16, a1: E11) severity diagnostic id 0x4B format "e {} {}"
  event ev26() severity diagnostic format "e"
  event ev27() severity warning low format "e"
  event ev28(a0: U32) severity diagnostic format "e {}"
  event ev29(a0: M.T14, a1: F32) severity activity high id 0x57 format "e {} {}"
  event ev30(a0: F64) severity warning low format "e {}"
  event ev31(a0: M.N.E12) severity activity high format "e {}"
  event ev32(a0: M.N.E12) severity diagnostic format "e {}"
  event ev33(a0: F64, a1: E11) severity warning low id 0x63 format "e {} {}"
  sync command cmd0() opcode 0x1
  sync command cmd1() opcode 0x4
  async command cmd2(a0: I64, a1: I64)
  sync command cmd3(a0: I32)
  guarded command cmd4(a0: M.S17, a1: E11)
  product record rec0: A15 id 0x0
  product record rec1: I32 id 0x3
  product record rec2: M.S6 array
  product record rec3: M.T4 id 0x9
  product record rec4: K.A9 array id 0xC
  product record rec5: K.BBS8 array
  product record rec6: M.S17
  product container cont0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  internal port ip0(a0: M.T4, a1: M.S6)
  internal port ip1(a0: I64, a1: U16)
  internal port ip2(a0: M.T14)
  internal port ip3(a0: E11)
  internal port ip4(a0: F64, a1: S16)
  internal port ip5()
  internal port ip6(a0: U32)
  internal port ip7()
  internal port ip8()
}
}
passive component C27 {
  telemetry port tlmOut
  text event port textEventOut
  product request port productRequestOut
  command resp port cmdResponseOut
  param set port prmSetOut
  param get port prmGetOut
  product send port productSendOut
  command reg port cmdRegOut
  time get port timeGetOut
  sync product recv port productRecvIn
  product get port productGetOut
  command recv port cmdIn
  event port eventOut
  guarded input port pi0: AaP20
  output port po1: [2] P21
  sync input port pi2: M.N.P19
  output port po3: [3] AaP20
  sync input port pi4: [6] AaP20
  output port po5: AaP20
  output port po6: [3] M.N.P19
  output port po7: [6] P21
  sync input port pi8: M.N.P19
  output port po9: [6] P21
  output port po10: [1] P21
  sync input port pi11: M.N.P19
  output port po12: [6] AaP20
  guarded input port pi13: [6] M.N.P19
  output port po14: [6] AaP20
  output port po15: [6] P21
  guarded input port pi16: M.N.P19
  telemetry ch0: F64 id 0x0 update on change
  telemetry ch1: string size 25
  telemetry ch2: M.BBS10 id 0x6
  telemetry ch3: U16 id 0x9 update on change
  telemetry ch4: I8 update on change
  telemetry ch5: U16 update on change
  telemetry ch6: U64 id 0x12
  telemetry ch7: I16 id 0x15 update on change
  telemetry ch8: S16 id 0x18 update on change
  telemetry ch9: bool update on change
  telemetry ch10: M.BBS10 update on change
  telemetry ch11: M.BBS10 id 0x21
  telemetry ch12: M.S17 id 0x24
  telemetry ch13: S16 update on change
  telemetry ch14: I64 id 0x2A
  telemetry ch15: K.BBS8
  telemetry ch16: K.E2 id 0x30 update on change
  event ev0(a0: M.T4, a1: M.N.E12) severity warning low format "e {} {}"
  event ev1(a0: M.S17) severity activity high format "e {}"
  event ev2(a0: S16, a1: M.BBS10) severity warning low id 0x6 format "e {} {}"
  event ev3(a0: M.S6) severity warning low format "e {}"
  event ev4(a0: M.T14) severity warning low format "e {}"
  event ev5(a0: M.N.E12) severity warning low format "e {}"
  event ev6(a0: I64) severity warning low id 0x12 format "e {}"
  event ev7(a0: M.S18) severity diagnostic id 0x15 format "e {}"
  event ev8(a0: K.BBS8) severity diagnostic format "e {}"
  event ev9(a0: U8, a1: S16) severity warning low format "e {} {}"
  event ev10(a0: U32) severity diagnostic id 0x1E format "e {}"
  event ev11(a0: I16) severity diagnostic id 0x21 format "e {}"
  event ev12(a0: U8) severity warning low id 0x24 format "e {}"
  event ev13(a0: F32) severity diagnostic format "e {}"
  event ev14(a0: U16, a1: M.T14) severity activity high format "e {} {}"
  event ev15(a0: M.S6) severity diagnostic id 0x2D format "e {}"
  event ev16(a0: M.S6) severity diagnostic format "e {}"
  event ev17(a0: U8) severity activity high format "e {}"
  event ev18(a0: U8) severity activity high format "e {}"
  event ev19(a0: I32, a1: M.BBS10) severity warning low id 0x39 format "e {} {}"
  event ev20(a0: M.N.E12, a1: M.N.E12) severity diagnostic id 0x3C format "e {} {}"
  event ev21(a0: U16) severity warning low id 0x3F format "e {}"
  event ev22(a0: F64) severity diagnostic format "e {}"
  event ev23(a0: K.BBS8, a1: U32) severity warning low id 0x45 format "e {} {}"
  event ev24() severity activity high id 0x48 format "e"
  event ev25() severity diagnostic id 0x4B format "e"
  event ev26() severity activity high format "e"
  event ev27(a0: F32, a1: U8) severity warning low id 0x51 format "e {} {}"
  event ev28(a0: M.S6) severity diagnostic format "e {}"
  event ev29(a0: U32, a1: M.T4) severity activity high format "e {} {}"
  event ev30(a0: I8, a1: I32) severity diagnostic format "e {} {}"
  event ev31() severity diagnostic format "e"
  event ev32(a0: K.BBS8) severity diagnostic format "e {}"
  event ev33(a0: I16, a1: M.S6) severity warning low format "e {} {}"
  sync command cmd0(a0: M.S18)
  guarded command cmd1()
  sync command cmd2(a0: K.A9, a1: A15)
  guarded command cmd3(a0: M.S6, a1: K.E2)
  sync command cmd4(a0: U16)
  guarded command cmd5(a0: M.T4)
  sync command cmd6(a0: I16)
  sync command cmd7(a0: I8, a1: M.T4)
  guarded command cmd8(a0: K.E2, a1: I8)
  guarded command cmd9(a0: K.BBS8)
  guarded command cmd10(a0: M.S17)
  guarded command cmd11(a0: I32, a1: E11)
  sync command cmd12(a0: M.N.E12, a1: M.BBS10)
  guarded command cmd13(a0: I8)
  guarded command cmd14(a0: M.T14, a1: U16)
  sync command cmd15(a0: M.S6)
  sync command cmd16(a0: M.T14)
  sync command cmd17(a0: M.T4, a1: I32)
  sync command cmd18(a0: K.BBS8)
  guarded command cmd19()
  sync command cmd20(a0: U16)
  guarded command cmd21(a0: M.N.E12)
  guarded command cmd22(a0: I16, a1: I32)
  guarded command cmd23()
  sync command cmd24(a0: A15)
  guarded command cmd25(a0: F32)
  sync command cmd26(a0: bool, a1: M.AaS7)
  guarded command cmd27(a0: F32)
  guarded command cmd28(a0: M.S6)
  guarded command cmd29(a0: F32)
  guarded command cmd30(a0: M.S6, a1: M.N.E12)
  sync command cmd31()
  sync command cmd32()
  sync command cmd33(a0: K.BBS8)
  param prm0: U64 default 1 id 0x0
  param prm1: I32 default 1
  param prm2: U16 default 1
  param prm3: U8 default 1 id 0x9
  param prm4: I16 default 1
  param prm5: U64 default 1 id 0xF
  product record rec0: string id 0x0
  product record rec1: M.BBS10
  product record rec2: I64
  product record rec3: M.S6
  product record rec4: U32 id 0xC
  product record rec5: K.E2
  product record rec6: M.T14 id 0x12
  product container cont0
  product container cont1 id 0x3
}
module M {
deployment topology Top35 {
  instance M.i28
  instance K.i30
  instance i29
  instance K.i32
  instance M.N.i31
  connections G0 {
    K.i32.x0o26 -> i29.x0i31[1]
    K.i32.po10 -> i29.x0i23[0]
    K.i32.x0o8 -> M.i28.pi11[0]
    K.i30.x0o24 -> K.i32.x0i23
    M.i28.po10[0] -> i29.pi31[0]
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      K.i32.ch13
      K.i32.ch13
    }
    packet Pk1 group 0 {
      K.i32.ch13
    }
    packet Pk2 group 1 {
      
    }
    packet Pk3 id 6 group 2 {
      K.i32.ch13
    }
    packet Pk4 id 8 group 0 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 id 12 group 1 {
      
    }
    packet Pk7 id 14 group 1 {
      K.i32.ch13
    }
    packet Pk8 group 2 {
      
    }
    packet Pk9 group 3 {
      
    }
    packet Pk10 group 2 {
      
    }
    packet Pk11 group 3 {
      
    }
    packet Pk12 id 24 group 2 {
      
    }
    packet Pk13 id 26 group 1 {
      
    }
    packet Pk14 id 28 group 0 {
      
    }
    packet Pk15 group 0 {
      
    }
    packet Pk16 group 3 {
      
    }
    packet Pk17 id 34 group 1 {
      
    }
    packet Pk18 group 3 {
      
    }
    packet Pk19 id 38 group 3 {
      
    }
    packet Pk20 group 0 {
      
    }
    packet Pk21 id 42 group 3 {
      
    }
    packet Pk22 id 44 group 0 {
      K.i32.ch13
    }
    packet Pk23 id 46 group 0 {
      
    }
    packet Pk24 group 2 {
      
    }
    packet Pk25 group 1 {
      
    }
    packet Pk26 group 2 {
      
    }
    packet Pk27 group 3 {
      
    }
    packet Pk28 id 56 group 1 {
      
    }
    packet Pk29 group 0 {
      
    }
    packet Pk30 group 2 {
      
    }
    packet Pk31 group 2 {
      K.i32.ch13
    }
    packet Pk32 group 0 {
      
    }
    packet Pk33 group 2 {
      
    }
  } omit {
    M.N.i31.ch16
    K.i32.ch24
    K.i32.ch26
    i29.ch14
    M.N.i31.ch4
    i29.ch22
    M.i28.ch8
    K.i32.ch19
    K.i32.ch12
    M.N.i31.ch2
    M.i28.ch6
    M.N.i31.ch15
    i29.ch13
    i29.ch5
    i29.ch10
    i29.ch33
    M.N.i31.ch3
    K.i32.ch8
    M.i28.ch15
    M.i28.ch14
    K.i32.ch27
    M.i28.ch7
    i29.ch21
    i29.ch7
    M.N.i31.ch0
    K.i32.ch18
    K.i32.ch30
    i29.ch1
    i29.ch16
    K.i32.ch23
    K.i32.ch7
    i29.ch15
    K.i32.ch33
    K.i32.ch22
    i29.ch20
    i29.ch0
    M.N.i31.ch5
    K.i32.ch9
    M.N.i31.ch9
    K.i30.ch2
    i29.ch28
    i29.ch27
    i29.ch23
    i29.ch30
    K.i30.ch1
    K.i32.ch20
    i29.ch4
    K.i32.ch11
    M.i28.ch11
    K.i32.ch4
    i29.ch29
    K.i32.ch14
    M.i28.ch16
    i29.ch6
    M.N.i31.ch13
    M.N.i31.ch11
    i29.ch19
    M.N.i31.ch1
    i29.ch12
    i29.ch31
    M.i28.ch4
    K.i32.ch6
    K.i32.ch16
    M.i28.ch1
    K.i32.ch15
    M.N.i31.ch14
    K.i32.ch17
    i29.ch11
    K.i32.ch21
    M.i28.ch9
    M.i28.ch13
    K.i32.ch10
    K.i30.ch5
    M.N.i31.ch7
    K.i30.ch4
    i29.ch2
    K.i32.ch31
    K.i32.ch2
    M.i28.ch0
    K.i30.ch0
    M.N.i31.ch10
    M.N.i31.ch8
    i29.ch3
    K.i32.ch3
    K.i30.ch3
    K.i30.ch6
    K.i32.ch1
    M.i28.ch5
    i29.ch18
    M.N.i31.ch12
    K.i32.ch0
    K.i32.ch29
    i29.ch9
    i29.ch26
    i29.ch17
    i29.ch8
    M.i28.ch10
    M.i28.ch2
    M.i28.ch12
    K.i32.ch32
    i29.ch32
    K.i32.ch5
    K.i32.ch28
    M.i28.ch3
    M.N.i31.ch6
    i29.ch25
    K.i32.ch25
    i29.ch24
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 1 {
      
    }
    packet Pk1 id 2 group 2 {
      
    }
    packet Pk2 id 4 group 1 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 group 1 {
      
    }
    packet Pk5 group 1 {
      
    }
    packet Pk6 id 12 group 1 {
      
    }
    packet Pk7 group 1 {
      
    }
    packet Pk8 group 3 {
      
    }
    packet Pk9 id 18 group 1 {
      
    }
    packet Pk10 group 0 {
      
    }
    packet Pk11 id 22 group 3 {
      
    }
    packet Pk12 id 24 group 1 {
      
    }
    packet Pk13 group 1 {
      
    }
    packet Pk14 id 28 group 2 {
      
    }
    packet Pk15 group 3 {
      
    }
    packet Pk16 group 3 {
      
    }
    packet Pk17 id 34 group 3 {
      
    }
    packet Pk18 group 0 {
      
    }
    packet Pk19 id 38 group 1 {
      
    }
    packet Pk20 id 40 group 2 {
      
    }
    packet Pk21 group 0 {
      
    }
    packet Pk22 group 3 {
      
    }
    packet Pk23 id 46 group 3 {
      
    }
    packet Pk24 group 3 {
      
    }
    packet Pk25 id 50 group 0 {
      
    }
    packet Pk26 group 3 {
      
    }
    packet Pk27 id 54 group 3 {
      
    }
    packet Pk28 group 0 {
      
    }
    packet Pk29 id 58 group 3 {
      
    }
    packet Pk30 id 60 group 1 {
      
    }
    packet Pk31 group 1 {
      
    }
    packet Pk32 group 3 {
      
    }
    packet Pk33 id 66 group 0 {
      
    }
  } omit {
    K.i32.ch12
    i29.ch29
    i29.ch30
    K.i32.ch27
    i29.ch5
    M.N.i31.ch7
    K.i32.ch17
    i29.ch10
    i29.ch4
    i29.ch17
    K.i32.ch3
    M.i28.ch3
    M.N.i31.ch15
    M.i28.ch6
    K.i32.ch25
    i29.ch14
    K.i32.ch24
    M.N.i31.ch12
    K.i32.ch23
    M.N.i31.ch13
    i29.ch1
    K.i32.ch2
    K.i32.ch11
    M.N.i31.ch16
    i29.ch20
    K.i32.ch21
    K.i32.ch19
    M.i28.ch12
    M.N.i31.ch2
    i29.ch26
    K.i32.ch5
    i29.ch21
    K.i32.ch31
    K.i32.ch7
    K.i30.ch6
    M.i28.ch16
    K.i32.ch9
    M.N.i31.ch5
    i29.ch18
    i29.ch0
    M.i28.ch8
    K.i30.ch1
    K.i32.ch18
    M.i28.ch4
    M.i28.ch14
    K.i30.ch0
    K.i32.ch6
    i29.ch12
    K.i32.ch4
    K.i32.ch32
    M.N.i31.ch3
    K.i32.ch29
    M.N.i31.ch0
    i29.ch7
    K.i30.ch3
    K.i32.ch1
    M.N.i31.ch1
    K.i30.ch2
    K.i32.ch22
    M.i28.ch9
    K.i32.ch0
    i29.ch31
    K.i32.ch26
    K.i32.ch16
    M.i28.ch2
    K.i32.ch14
    i29.ch33
    i29.ch6
    M.N.i31.ch14
    M.i28.ch15
    K.i30.ch4
    M.i28.ch11
    K.i32.ch15
    i29.ch8
    M.N.i31.ch9
    i29.ch27
    i29.ch11
    K.i32.ch30
    i29.ch22
    i29.ch25
    i29.ch13
    i29.ch2
    K.i30.ch5
    i29.ch9
    K.i32.ch20
    M.i28.ch13
    K.i32.ch8
    M.i28.ch7
    K.i32.ch10
    i29.ch23
    M.N.i31.ch10
    M.N.i31.ch6
    M.i28.ch1
    M.N.i31.ch4
    M.N.i31.ch11
    K.i32.ch28
    K.i32.ch33
    i29.ch24
    M.i28.ch10
    i29.ch32
    i29.ch15
    M.i28.ch0
    i29.ch19
    i29.ch28
    M.N.i31.ch8
    i29.ch3
    i29.ch16
    M.i28.ch5
    K.i32.ch13
  }
  telemetry packets PS2 {
    packet Pk0 id 0 group 2 {
      M.i28.ch16
      K.i32.ch21
      i29.ch16
      i29.ch7
      i29.ch4
      K.i32.ch28
      M.i28.ch12
      K.i30.ch6
      M.N.i31.ch15
      K.i32.ch10
      i29.ch13
    }
    packet Pk1 id 2 group 0 {
      i29.ch10
      K.i30.ch5
      M.i28.ch1
      i29.ch19
      i29.ch3
      i29.ch28
      M.N.i31.ch3
      K.i30.ch2
      i29.ch6
      M.i28.ch0
      K.i30.ch4
    }
    packet Pk2 id 4 group 0 {
      K.i32.ch20
      M.N.i31.ch10
      M.N.i31.ch8
      i29.ch17
      i29.ch24
      K.i32.ch4
      i29.ch18
      M.i28.ch3
      K.i32.ch1
      K.i32.ch0
      M.N.i31.ch7
      K.i32.ch1
    }
    packet Pk3 group 2 {
      K.i32.ch6
      i29.ch25
      M.N.i31.ch0
      i29.ch1
      M.N.i31.ch9
      K.i32.ch33
      i29.ch5
      K.i32.ch29
      i29.ch14
      i29.ch23
      M.N.i31.ch11
    }
    packet Pk4 group 3 {
      K.i32.ch7
      K.i30.ch0
      K.i32.ch16
      i29.ch15
      M.N.i31.ch13
      K.i32.ch8
      i29.ch2
      M.i28.ch5
      M.i28.ch8
      K.i32.ch22
      M.i28.ch14
    }
    packet Pk5 id 10 group 1 {
      i29.ch20
      i29.ch33
      i29.ch21
      M.N.i31.ch12
      i29.ch11
      M.i28.ch15
      K.i32.ch11
      M.i28.ch9
      M.i28.ch10
      M.i28.ch11
    }
    packet Pk6 id 12 group 2 {
      K.i32.ch27
      K.i32.ch18
      K.i32.ch17
      K.i30.ch3
      i29.ch26
      M.N.i31.ch5
      i29.ch9
      i29.ch8
      K.i32.ch26
      K.i32.ch25
    }
  } omit {
    K.i32.ch19
    M.N.i31.ch14
    i29.ch29
    i29.ch32
    i29.ch12
    M.N.i31.ch1
    i29.ch30
    K.i32.ch5
    M.i28.ch6
    K.i32.ch32
    K.i32.ch12
    M.i28.ch2
    M.N.i31.ch2
    M.i28.ch7
    M.N.i31.ch4
    K.i32.ch30
    M.N.i31.ch6
    M.i28.ch13
    K.i32.ch2
    K.i32.ch3
    M.i28.ch4
    M.N.i31.ch16
    K.i32.ch24
    i29.ch27
    K.i32.ch23
    i29.ch22
    i29.ch31
    K.i32.ch15
    K.i32.ch13
    K.i32.ch31
    K.i32.ch14
    K.i30.ch1
    K.i32.ch9
    i29.ch0
  }
  telemetry packets PS3 {
    packet Pk0 group 2 {
      M.N.i31.ch7
      M.i28.ch13
    }
    packet Pk1 id 2 group 3 {
      K.i32.ch17
      i29.ch1
    }
    packet Pk2 group 1 {
      K.i30.ch3
      M.N.i31.ch10
    }
    packet Pk3 id 6 group 2 {
      i29.ch27
      K.i32.ch22
    }
    packet Pk4 id 8 group 2 {
      K.i32.ch33
      K.i32.ch33
    }
    packet Pk5 id 10 group 2 {
      K.i32.ch3
    }
    packet Pk6 group 3 {
      K.i32.ch25
    }
    packet Pk7 group 1 {
      i29.ch16
    }
    packet Pk8 id 16 group 1 {
      i29.ch23
    }
    packet Pk9 group 0 {
      M.i28.ch3
    }
    packet Pk10 group 2 {
      M.i28.ch8
    }
    packet Pk11 group 3 {
      K.i32.ch13
    }
    packet Pk12 group 1 {
      i29.ch12
    }
    packet Pk13 id 26 group 2 {
      i29.ch24
    }
    packet Pk14 id 28 group 2 {
      M.N.i31.ch5
    }
    packet Pk15 group 3 {
      K.i30.ch1
    }
    packet Pk16 id 32 group 0 {
      i29.ch19
    }
    packet Pk17 id 34 group 2 {
      K.i32.ch14
    }
    packet Pk18 id 36 group 2 {
      K.i32.ch15
    }
    packet Pk19 id 38 group 3 {
      M.i28.ch11
    }
    packet Pk20 id 40 group 2 {
      K.i32.ch19
    }
    packet Pk21 id 42 group 1 {
      K.i32.ch1
      K.i32.ch1
    }
    packet Pk22 group 2 {
      i29.ch7
    }
    packet Pk23 id 46 group 1 {
      M.N.i31.ch0
    }
    packet Pk24 id 48 group 3 {
      i29.ch11
    }
    packet Pk25 id 50 group 2 {
      i29.ch4
    }
    packet Pk26 group 2 {
      M.N.i31.ch14
    }
    packet Pk27 id 54 group 3 {
      i29.ch5
    }
    packet Pk28 id 56 group 3 {
      i29.ch25
    }
    packet Pk29 id 58 group 2 {
      K.i32.ch6
    }
    packet Pk30 id 60 group 0 {
      M.i28.ch10
    }
    packet Pk31 group 0 {
      M.i28.ch0
    }
    packet Pk32 group 2 {
      K.i30.ch4
    }
    packet Pk33 group 2 {
      i29.ch15
    }
  } omit {
    M.N.i31.ch3
    i29.ch18
    i29.ch33
    K.i32.ch21
    M.i28.ch9
    i29.ch20
    K.i32.ch2
    i29.ch0
    K.i32.ch10
    M.N.i31.ch16
    M.i28.ch16
    M.N.i31.ch12
    i29.ch29
    K.i32.ch8
    M.N.i31.ch9
    M.i28.ch5
    i29.ch21
    i29.ch28
    i29.ch8
    K.i32.ch12
    K.i32.ch5
    K.i32.ch26
    M.i28.ch1
    K.i30.ch0
    i29.ch9
    i29.ch6
    K.i32.ch27
    i29.ch32
    i29.ch22
    M.N.i31.ch2
    i29.ch3
    K.i32.ch9
    i29.ch26
    i29.ch17
    M.i28.ch2
    M.N.i31.ch8
    i29.ch10
    K.i30.ch5
    K.i32.ch31
    K.i32.ch32
    i29.ch30
    K.i32.ch4
    K.i30.ch2
    K.i32.ch18
    K.i32.ch20
    i29.ch2
    K.i32.ch7
    K.i32.ch0
    K.i30.ch6
    M.i28.ch7
    M.N.i31.ch4
    M.N.i31.ch13
    M.i28.ch12
    M.i28.ch6
    M.i28.ch14
    M.N.i31.ch1
    K.i32.ch24
    K.i32.ch11
    M.N.i31.ch15
    i29.ch31
    K.i32.ch29
    i29.ch13
    M.i28.ch15
    K.i32.ch28
    K.i32.ch23
    i29.ch14
    M.i28.ch4
    K.i32.ch30
    M.N.i31.ch11
    K.i32.ch16
    M.N.i31.ch6
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 3 {
      M.N.i31.ch4
    }
    packet Pk1 id 2 group 1 {
      K.i32.ch13
    }
    packet Pk2 id 4 group 3 {
      i29.ch19
    }
    packet Pk3 id 6 group 2 {
      i29.ch18
    }
    packet Pk4 group 3 {
      M.N.i31.ch16
    }
    packet Pk5 group 1 {
      M.i28.ch9
    }
    packet Pk6 group 0 {
      i29.ch16
    }
    packet Pk7 group 2 {
      M.i28.ch3
    }
    packet Pk8 group 1 {
      K.i32.ch11
    }
    packet Pk9 group 1 {
      i29.ch31
      i29.ch31
    }
    packet Pk10 id 20 group 3 {
      i29.ch11
    }
    packet Pk11 group 1 {
      i29.ch10
    }
    packet Pk12 id 24 group 2 {
      K.i30.ch0
    }
    packet Pk13 id 26 group 0 {
      
    }
    packet Pk14 id 28 group 3 {
      i29.ch11
    }
    packet Pk15 id 30 group 3 {
      
    }
    packet Pk16 id 32 group 3 {
      
    }
  } omit {
    i29.ch17
    M.N.i31.ch5
    i29.ch6
    i29.ch2
    K.i32.ch29
    K.i30.ch6
    M.i28.ch6
    K.i32.ch6
    i29.ch13
    M.i28.ch5
    M.N.i31.ch13
    K.i30.ch1
    i29.ch15
    M.i28.ch13
    i29.ch26
    K.i32.ch28
    i29.ch8
    K.i32.ch26
    K.i32.ch4
    K.i32.ch17
    i29.ch29
    i29.ch20
    M.i28.ch2
    M.N.i31.ch7
    i29.ch22
    K.i32.ch12
    i29.ch5
    i29.ch1
    i29.ch4
    i29.ch7
    M.i28.ch1
    K.i32.ch20
    K.i32.ch2
    K.i32.ch5
    K.i32.ch18
    i29.ch27
    K.i32.ch0
    M.N.i31.ch2
    K.i30.ch3
    i29.ch33
    K.i32.ch16
    K.i32.ch22
    K.i32.ch1
    M.i28.ch0
    i29.ch28
    M.i28.ch10
    i29.ch23
    K.i32.ch27
    K.i32.ch15
    K.i32.ch33
    i29.ch0
    M.N.i31.ch14
    M.N.i31.ch3
    i29.ch3
    i29.ch24
    K.i30.ch2
    M.i28.ch15
    M.N.i31.ch12
    K.i32.ch32
    M.N.i31.ch8
    K.i32.ch19
    K.i32.ch23
    K.i30.ch4
    M.N.i31.ch9
    i29.ch14
    M.N.i31.ch10
    M.i28.ch8
    M.i28.ch11
    M.N.i31.ch6
    K.i32.ch24
    M.N.i31.ch0
    K.i32.ch31
    i29.ch32
    K.i32.ch30
    K.i32.ch10
    i29.ch9
    M.i28.ch14
    M.i28.ch12
    K.i32.ch21
    K.i32.ch3
    M.N.i31.ch1
    i29.ch21
    M.N.i31.ch11
    M.i28.ch4
    M.i28.ch16
    i29.ch30
    M.i28.ch7
    K.i32.ch9
    i29.ch12
    i29.ch25
    M.N.i31.ch15
    K.i32.ch25
    K.i32.ch14
    K.i32.ch7
    K.i30.ch5
    K.i32.ch8
  }
}
}
module K {
topology Top37 {
  instance K.i30
  instance i29
  instance K.i32
  instance M.N.i31
  connections G0 {
    i29.x0o25[0] -> K.i32.x0i3
    i29.po30 -> K.i32.pi9
    K.i32.x0o13[0] -> K.i30.pi3
    i29.x0o8 -> K.i30.x0i17
    i29.x0o16 -> M.N.i31.pi11[0]
    K.i32.x0o14[0] -> i29.x0i15[0]
    K.i30.x0o4 -> i29.pi20
    i29.po10[0] -> K.i30.x0i31
    K.i30.x0o28 -> K.i30.x0i11[1]
  }
}
}
