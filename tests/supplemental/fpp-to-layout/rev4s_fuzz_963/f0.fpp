module M {
dictionary constant c1 = 6
}
dictionary array A3 = [M.c1 + 1] M.S2
struct S4 { f2: A3, f4: M.S2, f0: I64, f3: F32, f1: [1] U16 }
module M {
struct S6 { f3: I8, f5: I32, f32: U16, f11: [2] I32, f12: I64, f28: M.S2, f23: U32, f18: [3] I8, f17: [2] I16, f13: bool, f27: S4, f25: [1] bool, f22: I16, f33: F64, f2: I16, f0: I8, f24: U32, f19: U32, f7: I8, f6: F32, f16: F64, f9: U32, f10: I64, f8: M.S2, f21: M.S2, f29: [3] U32, f4: I64, f1: U8, f26: F32, f14: U32, f20: A3, f15: F64, f30: [3] U16, f31: U64 }
}
module M {
dictionary struct S9 { f5: U8, f19: I64, f15: U16, f18: [1] U32, f8: I64, f22: I8, f2: I32, f24: F32, f6: U64, f16: U8, f21: [1] U64, f17: I16, f30: U8, f0: [3] U8, f20: U8, f1: K.T7, f25: string, f14: U8, f11: A3, f23: [2] F64, f27: [1] U32, f26: S4, f31: S4, f10: I16, f28: I8, f13: S4, f3: [1] U64, f32: U8, f9: F32, f4: S4, f7: U16, f12: [2] F32, f29: [3] K.T7 }
}
state machine SM20 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  signal s7
  signal s8
  signal s9
  signal s10
  signal s11
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  signal s17
  signal s18
  signal s19
  signal s20
  signal s21
  signal s22
  signal s23
  signal s24
  signal s25
  signal s26
  signal s27
  signal s28
  signal s29
  signal s30
  signal s31
  signal s32
  initial enter S0
  state S0 { on s1 enter S1 }
  state S1 { on s12 enter S2 }
  state S2 { on s26 do { a1 } enter S3
    on s9 if g0 enter S1
    on s7 do { a1 }
    on s30 do { a0 }
    on s1 enter S18
    on s5 if g0 do { a1 } enter S8 }
  state S3 { on s14 enter S4
    on s7 enter S24
    on s6 do { a1, a0 } enter S30
    initial enter Sub3
    state Sub3 }
  state S4 { on s4 enter S5
    on s9 if g0 enter S12
    on s19 enter S22
    on s32 do { a0 } }
  state S5 { on s7 do { a0, a0 } enter S6
    on s25 if g0 do { a1, a1 } enter S16 }
  state S6 { on s3 enter S7 }
  state S7 { on s8 do { a0, a1 } enter S8 }
  state S8 { on s3 enter S9
    on s26 enter S2
    on s0 enter S14
    on s1 if g0 enter S19
    on s22 do { a0 }
    on s13 do { a0 } enter S4 }
  state S9 { on s14 enter S10
    on s21 if g1 enter S9 }
  state S10 { on s30 enter S11
    on s9 enter S10
    on s22 enter S24
    on s6 do { a1 }
    on s31 do { a0 }
    on s29 enter S19 }
  state S11 { on s5 enter S12
    on s11 enter S11
    on s30 do { a0, a0 } enter S18 }
  state S12 { on s12 enter S13
    on s25 do { a0, a0 } enter S12
    on s27 do { a0 } enter S13 }
  state S13 { on s1 enter S14
    on s26 do { a1 }
    on s25 if g0 enter S3 }
  state S14 { on s10 enter S15
    on s22 if g0 enter S21
    on s16 do { a0 }
    on s26 do { a0 }
    on s18 if g1 enter S25 }
  state S15 { on s5 enter S16 }
  state S16 { on s6 enter S17
    on s7 enter S29 }
  state S17 { on s31 enter S18
    on s27 enter S22
    on s26 enter S11
    on s22 if g1 enter S27 }
  state S18 { on s21 do { a0, a0 } enter S19 }
  state S19 { on s25 enter S20
    on s12 enter S27
    on s15 enter S26
    on s22 enter S8
    on s5 if g1 enter S22 }
  state S20 { on s5 enter S21
    on s21 enter S22 }
  state S21 { on s27 enter S22
    on s23 enter S17
    on s29 enter S11 }
  state S22 { on s15 enter S23
    on s11 do { a0 }
    on s31 enter S20
    on s8 if g1 enter S19
    on s9 if g1 do { a1 } enter S27 }
  state S23 { on s27 enter S24
    on s13 enter S13 }
  state S24 { on s30 enter S25
    on s15 do { a0 }
    on s4 enter S32 }
  state S25 { on s18 enter S26 }
  state S26 { on s22 enter S27
    on s26 enter S15
    on s3 do { a0, a0 } enter S8
    on s0 enter S1
    on s23 enter S28
    on s24 do { a0 } }
  state S27 { on s20 do { a0 } enter S28
    initial enter Sub27
    state Sub27 }
  state S28 { on s31 enter S29
    on s28 enter S19
    on s13 do { a0, a1 } enter S21
    on s20 if g1 do { a1, a0 } enter S0
    on s27 enter S3
    on s5 enter S24 }
  state S29 { on s15 enter S30
    on s4 if g1 enter S31
    on s20 do { a0 } }
  state S30 { on s5 enter S31
    on s22 if g0 enter S19
    on s15 enter S18
    on s11 if g0 enter S27
    on s21 enter S30
    on s8 do { a0 } }
  state S31 { on s29 enter S32
    on s0 enter S18
    on s8 enter S6 }
  state S32 { on s5 if g0 enter S16
    on s27 do { a0, a1 } enter S32
    on s12 enter S7
    on s13 if g1 do { a1, a1 } enter S30
    on s6 do { a1, a0 } enter S26
    on s24 do { a1 } enter S28 }
}
queued component C24 {
  text event port textEventOut
  command resp port cmdResponseOut
  param get port prmGetOut
  command recv port cmdIn
  product send port productSendOut
  event port eventOut
  telemetry port tlmOut
  param set port prmSetOut
  product request port productRequestOut
  command reg port cmdRegOut
  product get port productGetOut
  time get port timeGetOut
  sync product recv port productRecvIn
  output port po0: [2] M.N.P13
  output port po1: [3] M.N.P13
  output port po2: [1] M.P15
  output port po3: M.N.P13
  sync input port pi4: [6] M.P14
  async command NOP
  telemetry ch0: I8
  telemetry ch1: U32 id 0x3
  telemetry ch2: F64 update on change
  telemetry ch3: U16 update on change
  telemetry ch4: F32 id 0xC
  telemetry ch5: I8
  telemetry ch6: I32 id 0x12 update on change
  telemetry ch7: S4 id 0x15 update on change
  telemetry ch8: F64
  telemetry ch9: M.S9
  telemetry ch10: U8
  telemetry ch11: U8 id 0x21
  telemetry ch12: S4 update on change
  telemetry ch13: F32 update on change
  telemetry ch14: M.S9
  telemetry ch15: F64 update on change
  telemetry ch16: K.E10 id 0x30
  event ev0(a0: F32, a1: S4) severity diagnostic format "e {} {}"
  event ev1(a0: K.T7, a1: K.E10) severity warning low format "e {} {}"
  event ev2(a0: string, a1: string) severity diagnostic id 0x6 format "e {} {}"
  event ev3(a0: T11) severity diagnostic id 0x9 format "e {}"
  event ev4(a0: U8, a1: S4) severity warning low format "e {} {}"
  event ev5(a0: A3) severity diagnostic id 0xF format "e {}"
  event ev6() severity activity high id 0x12 format "e"
  event ev7(a0: K.E10) severity activity high format "e {}"
  event ev8(a0: I64) severity activity high id 0x18 format "e {}"
  guarded command cmd0(a0: I64, a1: S4)
  sync command cmd1(a0: U16, a1: bool)
  async command cmd2(a0: M.S6)
  sync command cmd3()
  guarded command cmd4(a0: K.E8, a1: T11)
  async command cmd5(a0: M.S6)
  async command cmd6(a0: F32)
  guarded command cmd7(a0: string)
  guarded command cmd8(a0: F32, a1: S4)
  async command cmd9()
  async command cmd10(a0: A3)
  async command cmd11(a0: M.S2)
  guarded command cmd12(a0: K.E10)
  sync command cmd13(a0: M.S9, a1: U8)
  async command cmd14()
  async command cmd15()
  guarded command cmd16(a0: bool, a1: F32)
  sync command cmd17(a0: K.E10)
  sync command cmd18()
  sync command cmd19(a0: A3, a1: M.S6)
  sync command cmd20(a0: K.T7)
  async command cmd21(a0: U32)
  sync command cmd22()
  sync command cmd23(a0: K.T7, a1: string size 10)
  sync command cmd24(a0: U64, a1: M.S6)
  async command cmd25(a0: M.S6, a1: K.E8)
  sync command cmd26(a0: K.E8)
  sync command cmd27(a0: I64, a1: U32)
  guarded command cmd28(a0: A3, a1: K.E8)
  sync command cmd29(a0: I8, a1: I16)
  guarded command cmd30()
  async command cmd31()
  sync command cmd32(a0: I16)
  param prm0: I64 default 1 id 0x0
  param prm1: U64 default 1
  param prm2: I8 default 1 id 0x6
  param prm3: I32 default 1
  param prm4: I16 default 1
  param prm5: I8 default 1 id 0xF
  product record rec0: M.S2 id 0x0
  product record rec1: S4 id 0x3
  product record rec2: I8 id 0x6
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16
  product container cont17 id 0x33
  product container cont18 id 0x36
  product container cont19
  product container cont20
  product container cont21
  product container cont22
  product container cont23 id 0x45
  product container cont24
  product container cont25
  product container cont26
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29 id 0x57
  product container cont30
  product container cont31
  product container cont32
  internal port ip0(a0: K.T7, a1: M.S2)
}
module K {
instance i27: C24 base id 0x30000 queue size 10
}
deployment topology Top34 {
  instance M.i26
  instance M.i33
  instance K.i27
  instance i31
  instance M.i28
  instance M.N.i29
  instance M.i25
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i25.ch23
      M.i28.ch1
      M.i33.ch1
    }
    packet Pk1 id 2 group 0 {
      i31.ch21
      M.i25.ch31
      i31.ch20
      M.i25.ch31
    }
    packet Pk2 group 1 {
      M.N.i29.ch5
      M.N.i29.ch13
      M.i28.ch30
      M.i28.ch30
    }
    packet Pk3 id 6 group 3 {
      M.N.i29.ch18
      M.i25.ch14
      M.i33.ch8
    }
    packet Pk4 group 1 {
      K.i27.ch13
      M.i26.ch9
      i31.ch7
    }
    packet Pk5 group 3 {
      M.i26.ch10
      M.i28.ch15
      M.i25.ch15
    }
    packet Pk6 id 12 group 2 {
      K.i27.ch2
      K.i27.ch6
      M.i28.ch8
    }
    packet Pk7 group 3 {
      M.i28.ch31
      M.N.i29.ch1
      M.N.i29.ch24
    }
    packet Pk8 group 1 {
      i31.ch22
      M.N.i29.ch7
      M.i28.ch6
    }
    packet Pk9 group 1 {
      K.i27.ch0
      M.i28.ch28
      M.i26.ch12
    }
    packet Pk10 group 1 {
      M.i25.ch2
      M.i33.ch7
      M.N.i29.ch2
    }
    packet Pk11 group 1 {
      M.i25.ch28
      M.i33.ch13
      i31.ch29
    }
    packet Pk12 id 24 group 0 {
      M.i25.ch21
      M.i33.ch11
      K.i27.ch14
    }
    packet Pk13 group 1 {
      M.i28.ch5
      M.i28.ch21
      M.N.i29.ch17
      M.N.i29.ch17
    }
    packet Pk14 id 28 group 2 {
      M.i28.ch13
      M.N.i29.ch26
      i31.ch27
    }
    packet Pk15 group 0 {
      M.N.i29.ch28
      M.N.i29.ch27
      i31.ch25
    }
    packet Pk16 group 1 {
      M.i28.ch11
      i31.ch9
      M.N.i29.ch8
    }
    packet Pk17 id 34 group 2 {
      K.i27.ch8
      i31.ch11
      i31.ch12
    }
    packet Pk18 group 0 {
      M.i28.ch9
      M.i33.ch16
      i31.ch31
    }
    packet Pk19 id 38 group 0 {
      M.i28.ch17
      M.i26.ch11
      i31.ch23
    }
    packet Pk20 id 40 group 2 {
      M.N.i29.ch9
      i31.ch24
      M.i33.ch6
    }
    packet Pk21 id 42 group 3 {
      M.i25.ch26
      M.i25.ch17
      M.N.i29.ch15
    }
    packet Pk22 id 44 group 0 {
      i31.ch28
      i31.ch15
      M.N.i29.ch30
    }
    packet Pk23 id 46 group 2 {
      M.i25.ch22
      M.i25.ch3
      M.i28.ch19
    }
    packet Pk24 group 2 {
      M.N.i29.ch25
      M.N.i29.ch20
      M.i28.ch16
    }
    packet Pk25 group 3 {
      i31.ch8
      M.i26.ch3
      i31.ch3
    }
    packet Pk26 id 52 group 2 {
      M.i33.ch2
      M.i25.ch1
      M.i33.ch3
    }
    packet Pk27 id 54 group 3 {
      M.i25.ch8
      i31.ch5
    }
    packet Pk28 id 56 group 1 {
      M.i33.ch15
      i31.ch18
    }
    packet Pk29 id 58 group 1 {
      i31.ch19
      M.i25.ch24
    }
    packet Pk30 group 0 {
      M.i33.ch12
      M.i25.ch25
    }
    packet Pk31 group 3 {
      M.i33.ch14
      M.N.i29.ch16
    }
    packet Pk32 id 64 group 1 {
      i31.ch13
      M.i26.ch8
    }
  } omit {
    i31.ch30
    K.i27.ch4
    M.i28.ch22
    M.i25.ch30
    M.i28.ch26
    i31.ch6
    M.i25.ch32
    i31.ch14
    M.i33.ch5
    i31.ch0
    M.i28.ch20
    M.i25.ch10
    M.i26.ch6
    K.i27.ch11
    i31.ch32
    M.N.i29.ch31
    M.i28.ch0
    M.i26.ch7
    M.i28.ch29
    i31.ch2
    M.i25.ch20
    M.i25.ch11
    i31.ch1
    M.i26.ch5
    M.i28.ch10
    i31.ch17
    M.N.i29.ch0
    M.i28.ch24
    i31.ch16
    M.i25.ch12
    K.i27.ch16
    M.N.i29.ch32
    M.i25.ch19
    M.i26.ch13
    M.N.i29.ch3
    M.i26.ch15
    K.i27.ch3
    M.i25.ch29
    M.N.i29.ch10
    M.N.i29.ch4
    M.i28.ch14
    M.i25.ch16
    i31.ch26
    M.i28.ch32
    M.i28.ch25
    M.i28.ch23
    M.i26.ch4
    M.i28.ch3
    K.i27.ch10
    M.N.i29.ch6
    K.i27.ch9
    M.i25.ch18
    M.i33.ch10
    M.i33.ch0
    M.N.i29.ch23
    M.i28.ch18
    M.i28.ch12
    M.i25.ch6
    K.i27.ch7
    M.i25.ch27
    M.N.i29.ch12
    M.N.i29.ch11
    M.i26.ch0
    K.i27.ch12
    M.i25.ch0
    M.i28.ch2
    M.i25.ch7
    M.i33.ch4
    M.N.i29.ch22
    M.i25.ch9
    K.i27.ch15
    M.i28.ch4
    i31.ch4
    M.i25.ch4
    M.N.i29.ch29
    K.i27.ch5
    M.i28.ch27
    M.i26.ch2
    M.i33.ch9
    M.N.i29.ch21
    M.i25.ch13
    i31.ch10
    K.i27.ch1
    M.N.i29.ch14
    M.i26.ch14
    M.i25.ch5
    M.i26.ch1
    M.i28.ch7
    M.i26.ch16
    M.N.i29.ch19
  }
  telemetry packets PS1 {
    packet Pk0 group 0 {
      K.i27.ch5
      M.i28.ch25
      M.N.i29.ch5
      M.i25.ch22
      M.i28.ch17
    }
    packet Pk1 id 2 group 2 {
      M.i26.ch2
      i31.ch16
      M.i28.ch1
      i31.ch5
      M.i33.ch7
    }
    packet Pk2 id 4 group 2 {
      M.i33.ch10
      K.i27.ch10
      i31.ch26
      M.i25.ch0
      M.i28.ch24
    }
    packet Pk3 id 6 group 2 {
      M.i25.ch30
      M.i25.ch9
      M.i25.ch26
      M.i25.ch15
      M.i25.ch20
    }
    packet Pk4 id 8 group 3 {
      M.i28.ch26
      M.N.i29.ch15
      M.i25.ch29
      M.i28.ch12
      M.i28.ch32
    }
    packet Pk5 group 2 {
      M.i28.ch20
      M.i33.ch13
      M.i33.ch11
      i31.ch23
      M.i28.ch9
    }
    packet Pk6 group 1 {
      i31.ch0
      M.i28.ch23
      i31.ch4
      M.i25.ch3
      M.i25.ch25
    }
    packet Pk7 id 14 group 3 {
      M.N.i29.ch2
      M.i25.ch32
      M.i25.ch23
      M.N.i29.ch25
      M.i25.ch8
    }
    packet Pk8 group 2 {
      M.i25.ch2
      M.i28.ch22
      K.i27.ch8
      M.N.i29.ch12
      M.N.i29.ch24
    }
    packet Pk9 group 1 {
      M.i25.ch10
      M.i26.ch5
      i31.ch6
      K.i27.ch7
      M.N.i29.ch21
    }
    packet Pk10 group 0 {
      M.N.i29.ch29
      M.i26.ch4
      M.i26.ch13
      M.i28.ch27
      M.i26.ch11
    }
    packet Pk11 group 3 {
      i31.ch28
      M.N.i29.ch18
      i31.ch8
      M.i25.ch16
      M.i28.ch8
      M.i25.ch16
    }
    packet Pk12 id 24 group 0 {
      M.i25.ch5
      M.N.i29.ch28
      M.i28.ch14
      i31.ch27
      K.i27.ch13
    }
    packet Pk13 group 1 {
      i31.ch14
      M.i26.ch10
      M.i25.ch12
      M.i28.ch16
      M.i33.ch8
    }
    packet Pk14 group 3 {
      K.i27.ch15
      M.N.i29.ch1
      M.i28.ch31
      i31.ch20
      M.N.i29.ch22
    }
    packet Pk15 group 3 {
      M.N.i29.ch13
      M.i25.ch13
      M.i33.ch5
      M.i33.ch1
      M.i33.ch15
    }
    packet Pk16 group 0 {
      K.i27.ch16
      M.i28.ch5
      K.i27.ch0
      K.i27.ch12
      M.i26.ch7
    }
    packet Pk17 id 34 group 2 {
      i31.ch18
      i31.ch1
      M.i33.ch6
      M.i25.ch1
      i31.ch24
    }
    packet Pk18 group 3 {
      M.i28.ch11
      i31.ch21
      M.N.i29.ch30
      i31.ch7
      M.i25.ch6
    }
    packet Pk19 group 1 {
      M.i28.ch21
      M.i28.ch18
      M.N.i29.ch17
      M.i28.ch6
      M.i28.ch0
    }
    packet Pk20 group 3 {
      M.i25.ch28
      i31.ch13
      K.i27.ch9
      M.i26.ch16
      M.i26.ch3
      M.i25.ch28
    }
    packet Pk21 group 0 {
      M.i26.ch6
      M.i28.ch15
      M.i25.ch4
      K.i27.ch2
      M.i25.ch17
    }
    packet Pk22 group 2 {
      M.N.i29.ch9
      M.i28.ch13
      M.i33.ch12
      K.i27.ch1
      M.i33.ch0
    }
    packet Pk23 group 0 {
      K.i27.ch3
      K.i27.ch14
      M.i28.ch7
      M.i25.ch11
      M.i33.ch16
      M.i25.ch11
    }
    packet Pk24 group 3 {
      M.i28.ch4
      M.i26.ch0
      M.i26.ch8
      M.N.i29.ch4
      i31.ch15
    }
    packet Pk25 id 50 group 1 {
      i31.ch2
      M.i25.ch14
      i31.ch31
      M.N.i29.ch26
      M.N.i29.ch3
    }
    packet Pk26 group 3 {
      M.i33.ch9
      M.N.i29.ch16
      i31.ch29
      M.N.i29.ch8
      i31.ch3
    }
    packet Pk27 id 54 group 1 {
      M.i33.ch4
      M.N.i29.ch0
      M.N.i29.ch14
      M.N.i29.ch7
      M.i28.ch19
    }
    packet Pk28 id 56 group 2 {
      i31.ch12
      M.i28.ch2
      M.N.i29.ch19
      M.i25.ch19
      i31.ch10
    }
    packet Pk29 id 58 group 1 {
      M.i26.ch12
      i31.ch9
      M.i26.ch9
      K.i27.ch4
      M.i28.ch10
    }
    packet Pk30 id 60 group 2 {
      i31.ch19
      M.i26.ch15
      M.N.i29.ch20
      M.i25.ch31
    }
    packet Pk31 group 3 {
      M.i25.ch27
      M.N.i29.ch23
      i31.ch30
      M.i25.ch7
    }
    packet Pk32 group 3 {
      M.i25.ch18
      M.i26.ch1
      M.N.i29.ch6
      M.i28.ch29
    }
  } omit {
    M.i28.ch30
    M.N.i29.ch11
    M.N.i29.ch32
    M.i33.ch3
    i31.ch11
    M.N.i29.ch27
    i31.ch22
    M.i28.ch3
    K.i27.ch6
    M.i25.ch24
    i31.ch17
    M.i25.ch21
    i31.ch25
    K.i27.ch11
    M.i28.ch28
    i31.ch32
    M.i26.ch14
    M.N.i29.ch31
    M.i33.ch2
    M.i33.ch14
    M.N.i29.ch10
  }
}
