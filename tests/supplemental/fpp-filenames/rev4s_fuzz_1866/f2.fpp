module M {
constant c1 = { m4 = 2.5, m0 = 1, m2 = 1, m1 = "s", m3 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 } }
}
module K {
dictionary enum E2: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module M {
dictionary struct AaS7 { f5: [1] U64, f8: F32, f2: U64, f4: U64, f6: [2] I32, f0: K.E2, f1: F32, f3: I16, f7: F64 }
}
enum E11: U8 { K0, K1, K2, K3 }
port AaP20()
port P21(a0: M.N.E12)
module M {
queued component C25 {
  command recv port cmdIn
  time get port timeGetOut
  command reg port cmdRegOut
  product get port productGetOut
  param set port prmSetOut
  event port eventOut
  param get port prmGetOut
  sync product recv port productRecvIn
  text event port textEventOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  product request port productRequestOut
  product send port productSendOut
  guarded input port pi0: [6] AaP20
  sync input port pi1: [1] P21
  output port po2: [2] P21
  async input port pi3: [6] M.N.P19
  output port po4: M.N.P19
  sync input port pi5: [3] P21
  output port po6: M.N.P19
  guarded input port pi7: P21
  sync input port pi8: [2] P21
  output port po9: [1] M.N.P19
  output port po10: AaP20
  output port po11: [6] AaP20
  output port po12: AaP20
  output port po13: AaP20
  output port po14: [3] AaP20
  output port po15: [6] AaP20
  guarded input port pi16: AaP20
  output port po17: [3] P21
  sync input port pi18: [6] AaP20
  guarded input port pi19: P21
  sync input port pi20: [3] M.N.P19
  sync input port pi21: [3] AaP20
  sync input port pi22: [1] M.N.P19
  async input port pi23: [2] P21
  output port po24: M.N.P19
  output port po25: [2] AaP20
  sync input port pi26: [6] P21
  async input port pi27: [2] AaP20
  output port po28: [2] M.N.P19
  output port po29: AaP20
  output port po30: [6] M.N.P19
  sync input port pi31: P21
  output port po32: M.N.P19
  import If22
  telemetry ch0: I64 id 0x0
  telemetry ch1: U32 id 0x3
  telemetry ch2: I64
  telemetry ch3: M.S6 id 0x9 update on change
  telemetry ch4: M.S6 id 0xC
  telemetry ch5: I64 id 0xF update on change
  telemetry ch6: U16 id 0x12
  telemetry ch7: M.S17
  telemetry ch8: U32 update on change
  telemetry ch9: U32 update on change
  telemetry ch10: I64 update on change
  telemetry ch11: A15 update on change
  telemetry ch12: F32 id 0x24
  telemetry ch13: I32 id 0x27
  telemetry ch14: I16
  telemetry ch15: U16
  telemetry ch16: M.T4 id 0x30 update on change
  telemetry ch17: E11
  telemetry ch18: M.AaS7 id 0x36 update on change
  telemetry ch19: U32 id 0x39 update on change
  telemetry ch20: U8
  telemetry ch21: I8 id 0x3F update on change
  telemetry ch22: I64 id 0x42 update on change
  telemetry ch23: I8 id 0x45
  telemetry ch24: I64 update on change
  telemetry ch25: F32 id 0x4B update on change
  telemetry ch26: bool id 0x4E update on change
  telemetry ch27: K.A9 update on change
  telemetry ch28: I32 update on change
  telemetry ch29: I64 id 0x57
  telemetry ch30: F32
  telemetry ch31: K.E2 update on change
  telemetry ch32: M.T14
  telemetry ch33: M.T4 id 0x63
  event ev0() severity diagnostic format "e"
  event ev1(a0: K.A9) severity warning low id 0x3 format "e {}"
  event ev2(a0: I16) severity warning low format "e {}"
  event ev3() severity warning low id 0x9 format "e"
  event ev4() severity warning low format "e"
  event ev5(a0: M.BBS10, a1: K.BBS8) severity warning low id 0xF format "e {} {}"
  event ev6() severity activity high format "e"
  event ev7(a0: M.AaS7, a1: E11) severity activity high format "e {} {}"
  event ev8() severity diagnostic format "e"
  sync command cmd0(a0: M.N.E12, a1: I64)
  guarded command cmd1(a0: F64, a1: M.AaS7)
  guarded command cmd2(a0: M.T14)
  sync command cmd3()
  async command cmd4()
  async command cmd5(a0: K.E2)
  guarded command cmd6(a0: I32)
  sync command cmd7()
  guarded command cmd8(a0: M.T4)
  async command cmd9()
  guarded command cmd10()
  async command cmd11()
  guarded command cmd12(a0: S16)
  async command cmd13()
  sync command cmd14()
  sync command cmd15(a0: F32, a1: U8)
  sync command cmd16(a0: A15)
  sync command cmd17()
  async command cmd18(a0: U32, a1: M.N.E12)
  sync command cmd19(a0: E11)
  sync command cmd20(a0: I32, a1: F64)
  sync command cmd21(a0: K.BBS8, a1: U16)
  async command cmd22()
  async command cmd23(a0: M.BBS10)
  sync command cmd24()
  guarded command cmd25(a0: M.T14, a1: U8)
  sync command cmd26(a0: F64, a1: M.S17)
  async command cmd27(a0: M.T14, a1: M.S6)
  guarded command cmd28(a0: string size 25, a1: M.T4)
  sync command cmd29()
  guarded command cmd30()
  guarded command cmd31(a0: bool)
  guarded command cmd32()
  sync command cmd33(a0: string size 10, a1: K.E2)
  param prm0: F32 default 1
  param prm1: I32 default 1
  param prm2: U32 default 1 id 0x6
  param prm3: I64 default 1
  param prm4: U8 default 1
  param prm5: F32 default 1 id 0xF
  param prm6: U32 default 1 id 0x12
  param prm7: U64 default 1 id 0x15
  param prm8: U8 default 1
  param prm9: U16 default 1 id 0x1B
  param prm10: I16 default 1
  param prm11: U16 default 1
  product record rec0: M.S18 id 0x0
  product record rec1: I64 id 0x3
  product record rec2: bool array id 0x6
  product record rec3: M.S18 id 0x9
  product record rec4: I8
  product record rec5: M.N.E12
  product record rec6: M.BBS10 id 0x12
  product record rec7: M.T4
  product record rec8: string id 0x18
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
  product container cont7
  product container cont8
  product container cont9 id 0x1B
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18 id 0x36
  product container cont19 id 0x39
  product container cont20 id 0x3C
  product container cont21
  product container cont22 id 0x42
  product container cont23 id 0x45
  product container cont24
  product container cont25
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29 id 0x57
  product container cont30 id 0x5A
  product container cont31
  product container cont32
  product container cont33 id 0x63
  internal port ip0(a0: M.BBS10)
  internal port ip1(a0: I32)
  internal port ip2(a0: U64, a1: M.BBS10)
  internal port ip3(a0: M.T4)
  internal port ip4(a0: S16)
  internal port ip5(a0: M.T14)
  internal port ip6(a0: M.S18)
  internal port ip7(a0: K.A9)
  internal port ip8(a0: K.BBS8, a1: I32)
}
}
module M {
instance i28: C27 base id 0x10000
}
module K {
instance i30: M.C26 base id 0x30000 queue size 10
}
module M {
topology AaTop36 {
  instance M.N.i31
  instance i29
  instance K.i32
  instance M.i28
  connections G0 {
    i29.po32 -> i29.pi3
    K.i32.x0o8 -> K.i32.x0i17[0]
    i29.x0o29 -> M.i28.pi0[0]
    M.i28.po6 -> i29.x0i22
    M.i28.po5 -> M.N.i31.pi4[5]
    M.i28.po10 -> i29.pi8
    M.i28.po3 -> K.i32.x0i1[1]
    i29.x0o16 -> K.i32.x0i17[0]
    M.N.i31.po9 -> i29.pi1
  }
  connections G1 {
    M.N.i31.po1[0] -> i29.pi26
    M.N.i31.po7 -> K.i32.x0i18[1]
    M.i28.po7[0] -> K.i32.pi4
    K.i32.x0o29[0] -> i29.pi16
    M.N.i31.po1 -> i29.pi23
  }
}
}
