module M {
module N {
constant c2 = { m8 = "s", m24 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m9 = [1,2], m14 = 2.5, m5 = "s", m29 = "s", m19 = 2.5, m3 = 1, m16 = "s", m20 = 2.5, m18 = true, m2 = "s", m32 = "s", m6 = true, m0 = 1, m17 = true, m30 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m28 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m27 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m13 = "s", m10 = [1,2], m23 = 1, m26 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m1 = 2.5, m4 = true, m7 = 1, m31 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m22 = "s", m12 = true, m15 = 1, m21 = [1,2], m11 = [1,2], m25 = true }
}
}
module M {
module N {
constant c6 = 97
}
}
module M {
array A8 = [5] A4
}
module M {
module N {
struct S9 { f30: [1] K.S5, f9: I32, f29: K.T3, f23: U16, f17: [2] U16, f8: I16, f14: A4, f20: U32, f21: M.N.T7, f2: F64, f32: M.N.T7, f18: U8, f31: F32, f25: U32, f0: U8, f22: K.S5, f24: U8, f5: A4, f16: M.N.T7, f11: F32, f28: M.A8, f4: F64, f7: F64, f26: U32, f10: F32, f15: [2] F32, f19: U8, f1: I8, f6: U16, f27: I32, f13: U32, f12: string size 16, f3: F32 }
}
}
module K {
dictionary enum E11: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32 }
}
struct S15 { f7: [1] U64, f22: M.A8, f5: F64, f27: U64, f17: I64, f3: I16, f1: I32, f29: F64, f6: string, f23: M.A14, f11: F32, f25: [2] U64, f2: U32, f14: M.N.T7, f28: M.N.S9, f9: I8, f18: [3] I16, f19: K.T3, f4: U64, f21: I16, f15: I64, f31: U8, f30: I16, f32: [1] I16, f24: U32, f12: I16, f13: A4, f10: U8, f8: F64, f26: I32, f20: U16, f16: U64, f0: I32 }
module K {
type T17 = A4
}
module M {
interface If21 {
  guarded input port x0i0: [1] M.N.P20
  output port x0o1: [6] M.N.P20
  output port x0o2: M.N.P20
  output port x0o3: M.N.P20
  output port x0o4: [2] M.N.P20
  output port x0o5: [3] M.N.P20
  sync input port x0i6: M.N.P20
  guarded input port x0i7: [2] M.N.P20
  output port x0o8: [1] M.N.P20
  output port x0o9: [2] M.N.P20
  output port x0o10: [1] M.N.P20
  output port x0o11: [3] M.N.P20
  output port x0o12: M.N.P20
  output port x0o13: [2] M.N.P20
  guarded input port x0i14: [2] M.N.P20
  sync input port x0i15: [1] M.N.P20
  guarded input port x0i16: M.N.P20
  output port x0o17: [3] M.N.P20
  output port x0o18: [6] M.N.P20
  output port x0o19: [3] M.N.P20
  output port x0o20: [6] M.N.P20
  output port x0o21: M.N.P20
  sync input port x0i22: [3] M.N.P20
  guarded input port x0i23: [2] M.N.P20
  sync input port x0i24: M.N.P20
  output port x0o25: [2] M.N.P20
  output port x0o26: [3] M.N.P20
  output port x0o27: M.N.P20
  output port x0o28: M.N.P20
  output port x0o29: [1] M.N.P20
  output port x0o30: [2] M.N.P20
  guarded input port x0i31: [2] M.N.P20
  output port x0o32: [2] M.N.P20
}
}
module M {
interface If22 {
  sync input port x1i0: M.N.P20
  output port x1o1: M.N.P20
  guarded input port x1i2: [3] M.N.P20
  guarded input port x1i3: [3] M.N.P20
  output port x1o4: [2] M.N.P20
  sync input port x1i5: [2] M.N.P20
  sync input port x1i6: [2] M.N.P20
  output port x1o7: M.N.P20
  sync input port x1i8: [3] M.N.P20
  guarded input port x1i9: M.N.P20
  output port x1o10: [2] M.N.P20
  output port x1o11: M.N.P20
  sync input port x1i12: [3] M.N.P20
  output port x1o13: M.N.P20
  sync input port x1i14: M.N.P20
  guarded input port x1i15: M.N.P20
  sync input port x1i16: M.N.P20
  guarded input port x1i17: [3] M.N.P20
  output port x1o18: [3] M.N.P20
  guarded input port x1i19: M.N.P20
  output port x1o20: [3] M.N.P20
  guarded input port x1i21: [6] M.N.P20
  output port x1o22: M.N.P20
  output port x1o23: [6] M.N.P20
  sync input port x1i24: [3] M.N.P20
  output port x1o25: [6] M.N.P20
  output port x1o26: [2] M.N.P20
  sync input port x1i27: M.N.P20
  guarded input port x1i28: [6] M.N.P20
  output port x1o29: [6] M.N.P20
  output port x1o30: M.N.P20
  output port x1o31: M.N.P20
  output port x1o32: [6] M.N.P20
  import M.If21
}
}
module M {
interface If24 {
  output port x3o0: [2] M.N.P20
  output port x3o1: [2] M.N.P20
  output port x3o2: [3] M.N.P20
  import K.If23
}
}
module M {
queued component C29 {
  event port eventOut
  product send port productSendOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  param get port prmGetOut
  sync product recv port productRecvIn
  product get port productGetOut
  command reg port cmdRegOut
  param set port prmSetOut
  command recv port cmdIn
  product request port productRequestOut
  time get port timeGetOut
  text event port textEventOut
  product container cont2
  event ev13(a0: M.N.T7) severity activity high format "e {}"
  event ev7(a0: M.A8) severity diagnostic format "e {}"
  telemetry ch20: I8 update on change
  product container cont7
  telemetry ch18: U16
  event ev18(a0: M.N.A16) severity warning low format "e {}"
  event ev27() severity activity high format "e"
  product record rec2: M.N.A16
  event ev11(a0: M.A8, a1: F64) severity activity high format "e {} {}"
  internal port ip2(a0: K.T17, a1: U8)
  event ev31(a0: A4) severity diagnostic format "e {}"
  event ev16() severity warning low format "e"
  event ev30(a0: M.A8, a1: M.S13) severity warning low format "e {} {}"
  event ev20(a0: F32, a1: K.S5) severity diagnostic format "e {} {}"
  event ev6() severity diagnostic format "e"
  guarded command cmd1()
  param prm1: I16 default 1
  internal port ip0(a0: M.A8, a1: F32)
  event ev28(a0: M.N.S9) severity activity high format "e {}"
  telemetry ch17: U32 update on change
  param prm2: F64 default 1
  telemetry ch8: U64 update on change
  telemetry ch27: I64
  telemetry ch5: U16
  telemetry ch4: U16 update on change
  param prm4: I64 default 1
  event ev2(a0: K.S5, a1: I32) severity activity high format "e {} {}"
  async command NOP
  event ev32() severity warning low format "e"
  event ev1() severity activity high format "e"
  telemetry ch14: U16 update on change
  telemetry ch19: K.E11 update on change
  event ev8(a0: K.T17) severity activity high format "e {}"
  product container cont5
  telemetry ch22: F32
  telemetry ch21: M.S13
  event ev5() severity diagnostic format "e"
  telemetry ch7: F32
  event ev24(a0: K.S5) severity activity high format "e {}"
  telemetry ch11: I64
  event ev29() severity diagnostic format "e"
  telemetry ch0: U8 update on change
  telemetry ch26: U64 update on change
  telemetry ch15: string update on change
  product container cont4
  event ev23() severity warning low format "e"
  event ev4(a0: M.A8) severity diagnostic format "e {}"
  event ev14(a0: K.S5, a1: U32) severity warning low format "e {} {}"
  telemetry ch31: bool
  async command cmd2(a0: S15, a1: I8)
  event ev17(a0: K.T3) severity warning low format "e {}"
  event ev26(a0: M.N.T7, a1: M.N.A16) severity activity high format "e {} {}"
  param prm3: U16 default 1
  guarded input port pi2: [3] M.N.P20
  telemetry ch23: S15
  event ev21(a0: U16, a1: M.A8) severity activity high format "e {} {}"
  param prm0: U16 default 1
  output port po3: [1] M.N.P20
  telemetry ch32: I8 update on change
  telemetry ch9: F32 update on change
  event ev12(a0: K.T3, a1: K.S5) severity diagnostic format "e {} {}"
  telemetry ch25: M.A8 update on change
  product container cont1
  event ev3() severity diagnostic format "e"
  internal port ip1(a0: I64)
  telemetry ch12: U16 update on change
  telemetry ch29: I16
  product record rec4: K.E19 array
  event ev0(a0: M.N.T7, a1: M.S13) severity warning low format "e {} {}"
  event ev9() severity activity high format "e"
  output port po1: M.N.P20
  product record rec5: M.A18 array
  telemetry ch24: U64
  product record rec3: I32
  output port po0: [3] M.N.P20
  telemetry ch13: U64 update on change
  event ev19(a0: K.S5) severity warning low format "e {}"
  async command cmd0(a0: bool)
  event ev25(a0: bool, a1: K.E19) severity diagnostic format "e {} {}"
  telemetry ch2: I16 update on change
  product record rec1: I32
  telemetry ch3: S15
  internal port ip4()
  internal port ip3(a0: K.E11, a1: M.A8)
  telemetry ch16: I16 update on change
  product container cont6
  product record rec0: K.S5
  product container cont8
  product container cont0
  telemetry ch30: M.N.T7 update on change
  product container cont3
  event ev15(a0: M.A14) severity warning low format "e {}"
  telemetry ch10: I32 update on change
  telemetry ch28: K.E11 update on change
  sync input port pi4: [3] M.N.P20
  event ev10(a0: M.S13) severity activity high format "e {}"
  telemetry ch1: F64
  event ev22(a0: K.T17) severity diagnostic format "e {}"
  telemetry ch6: U64
}
}
module M {
queued component C30 {
  product get port productGetOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  event port eventOut
  product send port productSendOut
  text event port textEventOut
  param set port prmSetOut
  command recv port cmdIn
  product request port productRequestOut
  command reg port cmdRegOut
  param get port prmGetOut
  time get port timeGetOut
  command resp port cmdResponseOut
  guarded input port pi0: M.N.P20
  output port po1: [1] M.N.P20
  output port po2: [3] M.N.P20
  async input port pi3: [3] M.N.P20
  output port po4: [3] M.N.P20
  async input port pi5: [2] M.N.P20
  guarded input port pi6: M.N.P20
  async input port pi7: [2] M.N.P20
  sync input port pi8: [3] M.N.P20
  output port po9: [6] M.N.P20
  output port po10: M.N.P20
  output port po11: [6] M.N.P20
  import M.If21
  telemetry ch0: M.N.A16 id 0x0 update on change
  telemetry ch1: I32
  telemetry ch2: U8 update on change
  telemetry ch3: I8
  event ev0() severity warning low id 0x0 format "e"
  event ev1(a0: I8) severity activity high id 0x3 format "e {}"
  event ev2(a0: U8, a1: I64) severity activity high id 0x6 format "e {} {}"
  event ev3(a0: U16, a1: I64) severity diagnostic id 0x9 format "e {} {}"
  event ev4(a0: U32) severity activity high id 0xC format "e {}"
  async command cmd0()
  async command cmd1()
  async command cmd2(a0: I16, a1: I64)
  async command cmd3(a0: U16)
  guarded command cmd4(a0: K.E19)
  sync command cmd5(a0: U8, a1: M.N.S9)
  sync command cmd6(a0: K.S5)
  sync command cmd7()
  guarded command cmd8(a0: K.T17, a1: S15)
  sync command cmd9()
  async command cmd10(a0: bool)
  async command cmd11(a0: M.A18, a1: S15)
  sync command cmd12(a0: M.A14)
  sync command cmd13()
  sync command cmd14(a0: I32)
  guarded command cmd15(a0: U64)
  async command cmd16(a0: string size 28, a1: M.N.A16)
  guarded command cmd17()
  guarded command cmd18(a0: U16)
  guarded command cmd19(a0: M.N.T7)
  guarded command cmd20()
  async command cmd21(a0: K.E11)
  guarded command cmd22()
  guarded command cmd23(a0: M.N.T7)
  async command cmd24(a0: M.N.S9, a1: I16)
  async command cmd25(a0: A4)
  async command cmd26()
  guarded command cmd27(a0: string size 6, a1: M.N.T7)
  guarded command cmd28(a0: M.A8)
  async command cmd29(a0: F32)
  guarded command cmd30()
  async command cmd31(a0: M.N.T7)
  guarded command cmd32()
  param prm0: I16 default 1
  param prm1: U16 default 1 id 0x3
  param prm2: F32 default 1
  param prm3: U8 default 1 id 0x9
  param prm4: U16 default 1
  param prm5: U32 default 1 id 0xF
  param prm6: I64 default 1 id 0x12
  param prm7: U32 default 1
  param prm8: I8 default 1
  param prm9: I16 default 1
  param prm10: I8 default 1 id 0x1E
  param prm11: U64 default 1
  param prm12: I8 default 1
  param prm13: U32 default 1 id 0x27
  param prm14: U32 default 1
  param prm15: U16 default 1 id 0x2D
  param prm16: F32 default 1 id 0x30
  param prm17: U16 default 1 id 0x33
  param prm18: U64 default 1 id 0x36
  param prm19: F32 default 1
  param prm20: U64 default 1 id 0x3C
  param prm21: I16 default 1
  param prm22: F64 default 1 id 0x42
  param prm23: I8 default 1
  param prm24: U64 default 1
  param prm25: I16 default 1 id 0x4B
  param prm26: I32 default 1 id 0x4E
  param prm27: I64 default 1 id 0x51
  param prm28: U64 default 1
  param prm29: I16 default 1 id 0x57
  param prm30: I32 default 1 id 0x5A
  param prm31: F64 default 1
  param prm32: I16 default 1
  product record rec0: string
  product record rec1: K.E19 id 0x3
  product record rec2: I16
  product record rec3: I64
  product record rec4: U16 array
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6
  product container cont7
  product container cont8
  product container cont9
  product container cont10 id 0x1E
  product container cont11
  product container cont12 id 0x24
  product container cont13
  product container cont14 id 0x2A
  product container cont15
  product container cont16 id 0x30
  product container cont17
  product container cont18
  product container cont19 id 0x39
  product container cont20
  product container cont21 id 0x3F
  product container cont22 id 0x42
  product container cont23 id 0x45
  product container cont24 id 0x48
  product container cont25 id 0x4B
  product container cont26 id 0x4E
  product container cont27
  product container cont28
  product container cont29
  product container cont30
  product container cont31 id 0x5D
  product container cont32
  internal port ip0()
  internal port ip1(a0: M.S13)
  internal port ip2(a0: K.E11)
  internal port ip3(a0: M.S13, a1: F32)
  internal port ip4(a0: U16, a1: M.A8)
  internal port ip5(a0: M.A14)
  internal port ip6(a0: S15)
  internal port ip7(a0: M.A8)
  internal port ip8()
}
}
module M {
instance i32: C28 base id 0x10000 queue size 10
}
module M {
instance i33: M.N.C31 base id 0x20000
}
module M {
instance i35: C28 base id 0x40000 queue size 10
}
module M {
instance i36: M.N.C31 base id 0x50000
}
module M {
instance i38: C27 base id 0x70000 queue size 10 stack size 1024 priority 5
}
module K {
instance i40: C27 base id 0x90000 queue size 10 stack size 1024 priority 5
}
module M {
deployment topology AaTop41 {
  instance M.i35
  instance M.i34
  instance M.i39
  instance M.i33
  instance M.N.i37
  instance M.i32
  instance K.i40
  instance M.i38
  instance M.i36
  connections G0 {
    unmatched K.i40.x1o18 -> K.i40.x1i9
    unmatched M.i33.x0o21 -> M.i38.x1i12
    unmatched M.i36.x0o29 -> M.i32.pi26
    M.N.i37.po3 -> K.i40.x1i28[1]
    unmatched M.i38.x0o21[0] -> M.i32.x1i0
    M.N.i37.po1 -> K.i40.x1i14
    unmatched K.i40.x1o13 -> M.i35.x2i2
    M.i35.x1o7 -> K.i40.x0i24
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.i36.ch0
      M.i33.ch12
      M.N.i37.ch3
      M.i36.ch3
      M.i39.ch0
      M.i34.ch26
      M.i33.ch27
      M.i36.ch7
      M.i33.ch2
      M.i39.ch27
      M.N.i37.ch5
      M.i33.ch11
      M.i33.ch25
      M.i34.ch16
      M.i36.ch32
      M.i36.ch9
      M.i36.ch29
      M.N.i37.ch15
      M.i34.ch27
    }
    packet Pk1 id 2 group 0 {
      M.i39.ch7
      M.i34.ch11
      M.i33.ch8
      M.i34.ch24
      M.i36.ch12
      M.i36.ch24
      M.i34.ch2
      M.i34.ch14
      M.i33.ch1
      M.i34.ch17
      M.i36.ch31
      M.i32.ch2
      M.i39.ch13
      M.N.i37.ch25
      M.i34.ch22
      M.i39.ch19
      M.i39.ch25
      M.N.i37.ch4
      M.i36.ch17
    }
    packet Pk2 group 3 {
      M.i35.ch3
      M.i39.ch10
      M.i36.ch1
      M.i34.ch32
      M.i33.ch24
      M.i39.ch11
      M.i33.ch22
      M.i33.ch17
      M.i33.ch28
      M.i36.ch15
      M.N.i37.ch10
      M.N.i37.ch32
      M.N.i37.ch20
      M.i34.ch28
      M.i39.ch17
      M.N.i37.ch1
      M.i33.ch10
      M.i36.ch13
      M.i33.ch15
    }
    packet Pk3 id 6 group 2 {
      M.i32.ch4
      M.i33.ch0
      M.i39.ch12
      M.i39.ch6
      M.i36.ch11
      M.i34.ch21
      M.i34.ch18
      M.i35.ch0
      M.i34.ch9
      M.i39.ch18
      M.i34.ch7
      M.N.i37.ch19
      M.i39.ch21
      M.N.i37.ch7
      M.i39.ch22
      M.i39.ch9
      M.N.i37.ch29
      M.i36.ch16
    }
    packet Pk4 id 8 group 2 {
      M.i36.ch22
      M.i36.ch2
      M.i35.ch1
      M.i33.ch31
      M.i33.ch6
      M.i35.ch4
      M.i33.ch9
      M.i36.ch28
      M.N.i37.ch22
      M.N.i37.ch18
      M.i36.ch27
      M.i36.ch19
      M.i39.ch4
      M.i33.ch16
      M.i36.ch18
      M.i33.ch19
      M.i34.ch25
      K.i40.ch0
      M.i35.ch4
    }
  } omit {
    M.i39.ch1
    M.N.i37.ch11
    M.i34.ch15
    M.i39.ch8
    M.N.i37.ch6
    M.N.i37.ch28
    M.i33.ch7
    M.i34.ch10
    M.i33.ch30
    M.i39.ch3
    M.i39.ch16
    M.i33.ch5
    M.N.i37.ch31
    M.i38.ch0
    M.i36.ch4
    M.i34.ch12
    M.i39.ch26
    M.i36.ch25
    M.i39.ch15
    M.N.i37.ch0
    M.N.i37.ch16
    M.i34.ch31
    M.i34.ch0
    M.i34.ch23
    M.i38.ch1
    M.i32.ch3
    M.i39.ch2
    M.N.i37.ch30
    M.i35.ch2
    M.i39.ch5
    M.i33.ch29
    M.i33.ch18
    M.i39.ch30
    M.i36.ch23
    M.i39.ch32
    M.i34.ch4
    M.i34.ch29
    M.i33.ch26
    M.i34.ch20
    M.i36.ch20
    M.i33.ch20
    M.i34.ch13
    M.N.i37.ch27
    M.N.i37.ch23
    M.N.i37.ch2
    M.i32.ch1
    M.i39.ch28
    M.N.i37.ch17
    M.N.i37.ch8
    M.i36.ch6
    M.i33.ch4
    M.i39.ch31
    M.i36.ch14
    M.i33.ch3
    K.i40.ch1
    M.i36.ch8
    M.N.i37.ch21
    M.N.i37.ch13
    M.i34.ch19
    M.i34.ch3
    M.N.i37.ch9
    M.i39.ch20
    M.i39.ch29
    M.i34.ch1
    M.N.i37.ch14
    M.i36.ch30
    M.i33.ch14
    M.i39.ch24
    M.i36.ch10
    M.i33.ch32
    M.N.i37.ch26
    M.i36.ch26
    M.i33.ch13
    M.i39.ch23
    M.N.i37.ch12
    M.i33.ch23
    M.i39.ch14
    M.i32.ch0
    M.i34.ch30
    M.i34.ch5
    M.i36.ch5
    M.i33.ch21
    M.i34.ch8
    M.i34.ch6
    M.i36.ch21
    M.N.i37.ch24
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      M.i39.ch26
    }
    packet Pk1 group 3 {
      M.i32.ch2
    }
    packet Pk2 id 4 group 3 {
      M.i36.ch11
    }
    packet Pk3 group 1 {
      M.i33.ch18
      M.i33.ch18
    }
    packet Pk4 group 1 {
      M.i33.ch11
    }
    packet Pk5 group 0 {
      M.i34.ch24
    }
    packet Pk6 id 12 group 0 {
      M.N.i37.ch27
    }
    packet Pk7 group 2 {
      M.i39.ch12
      M.i39.ch12
    }
    packet Pk8 id 16 group 1 {
      M.N.i37.ch31
    }
    packet Pk9 group 0 {
      M.i36.ch13
    }
    packet Pk10 group 3 {
      M.i38.ch1
    }
    packet Pk11 group 2 {
      M.i39.ch13
    }
    packet Pk12 group 0 {
      M.i34.ch9
      M.i34.ch9
    }
    packet Pk13 id 26 group 0 {
      M.i32.ch3
    }
    packet Pk14 group 2 {
      M.i39.ch31
    }
    packet Pk15 group 3 {
      M.i34.ch21
    }
    packet Pk16 id 32 group 3 {
      M.i36.ch30
    }
    packet Pk17 group 3 {
      M.i36.ch5
    }
    packet Pk18 id 36 group 1 {
      M.N.i37.ch32
    }
    packet Pk19 id 38 group 0 {
      M.i34.ch20
    }
    packet Pk20 group 3 {
      M.i39.ch16
    }
    packet Pk21 id 42 group 2 {
      M.i33.ch6
    }
    packet Pk22 id 44 group 3 {
      M.i39.ch8
    }
    packet Pk23 id 46 group 1 {
      M.i33.ch3
    }
    packet Pk24 id 48 group 0 {
      M.i39.ch28
    }
    packet Pk25 group 3 {
      K.i40.ch1
    }
    packet Pk26 group 2 {
      M.i39.ch9
    }
    packet Pk27 group 1 {
      M.i39.ch7
    }
    packet Pk28 id 56 group 1 {
      M.i39.ch24
    }
    packet Pk29 group 2 {
      M.N.i37.ch15
    }
    packet Pk30 id 60 group 2 {
      M.i33.ch10
    }
    packet Pk31 id 62 group 2 {
      M.i39.ch27
    }
    packet Pk32 group 3 {
      M.i39.ch1
    }
  } omit {
    M.i36.ch18
    M.i34.ch0
    M.N.i37.ch5
    M.i34.ch3
    M.i35.ch1
    M.i32.ch4
    M.i33.ch24
    M.i33.ch14
    M.i33.ch31
    M.i39.ch18
    M.i36.ch0
    M.i39.ch32
    M.N.i37.ch8
    M.N.i37.ch3
    M.i34.ch17
    M.i33.ch2
    M.i33.ch29
    M.i39.ch29
    M.i33.ch19
    M.i36.ch20
    M.i36.ch10
    M.N.i37.ch1
    M.i33.ch25
    M.i39.ch10
    M.i34.ch32
    M.i39.ch6
    M.i39.ch17
    M.i36.ch24
    M.N.i37.ch26
    M.i34.ch10
    M.i36.ch15
    M.i34.ch19
    M.N.i37.ch6
    M.i35.ch0
    M.i36.ch12
    M.i39.ch4
    M.i36.ch27
    M.N.i37.ch16
    M.i34.ch7
    M.i33.ch20
    M.i36.ch32
    M.i36.ch7
    M.i34.ch13
    M.N.i37.ch12
    M.i33.ch27
    M.N.i37.ch17
    M.i34.ch27
    M.i36.ch22
    M.i34.ch8
    M.i34.ch22
    M.i34.ch11
    M.i39.ch5
    M.i33.ch4
    M.N.i37.ch13
    M.i36.ch6
    M.i33.ch26
    M.i36.ch3
    M.N.i37.ch25
    M.i39.ch3
    M.i38.ch0
    M.i36.ch23
    M.i36.ch16
    M.i34.ch16
    M.N.i37.ch29
    M.i39.ch23
    M.i33.ch17
    M.i34.ch23
    M.N.i37.ch10
    M.N.i37.ch7
    M.N.i37.ch0
    M.i34.ch14
    M.i39.ch15
    M.i39.ch2
    M.i33.ch32
    M.i36.ch19
    M.i36.ch4
    M.i35.ch3
    M.N.i37.ch9
    M.i33.ch30
    M.i33.ch7
    M.i33.ch5
    M.N.i37.ch4
    M.i36.ch31
    M.i39.ch19
    M.i33.ch0
    M.i39.ch22
    M.i34.ch18
    M.N.i37.ch20
    M.i36.ch21
    M.i33.ch8
    M.i33.ch21
    M.i32.ch1
    M.i34.ch1
    M.i39.ch20
    M.i33.ch15
    M.i33.ch28
    M.i34.ch28
    M.N.i37.ch19
    M.i34.ch4
    M.i33.ch1
    M.i39.ch11
    M.i34.ch30
    M.i33.ch16
    M.N.i37.ch2
    M.N.i37.ch18
    M.N.i37.ch28
    M.i36.ch17
    M.i34.ch2
    M.i36.ch28
    M.i36.ch1
    M.N.i37.ch21
    M.i36.ch9
    M.i34.ch15
    M.i36.ch29
    M.i35.ch4
    M.N.i37.ch14
    M.i39.ch14
    M.i34.ch29
    M.N.i37.ch30
    M.i33.ch12
    M.i36.ch14
    M.i34.ch5
    M.i36.ch8
    M.i39.ch30
    M.i32.ch0
    M.i39.ch21
    M.N.i37.ch24
    M.N.i37.ch11
    M.i33.ch9
    M.i34.ch6
    M.i36.ch26
    M.i34.ch26
    M.i36.ch25
    M.i34.ch12
    M.i33.ch13
    M.i39.ch0
    M.i33.ch23
    M.i35.ch2
    M.i36.ch2
    M.i34.ch31
    M.i34.ch25
    K.i40.ch0
    M.i39.ch25
    M.N.i37.ch22
    M.i33.ch22
    M.N.i37.ch23
  }
  telemetry packets PS2 {
    packet Pk0 group 3 {
      K.i40.ch1
    }
    packet Pk1 group 0 {
      M.i33.ch16
    }
    packet Pk2 id 4 group 3 {
      M.N.i37.ch14
    }
    packet Pk3 id 6 group 0 {
      
    }
    packet Pk4 id 8 group 3 {
      
    }
    packet Pk5 group 3 {
      
    }
    packet Pk6 id 12 group 2 {
      
    }
    packet Pk7 id 14 group 0 {
      
    }
    packet Pk8 id 16 group 2 {
      
    }
    packet Pk9 id 18 group 3 {
      
    }
    packet Pk10 id 20 group 0 {
      
    }
    packet Pk11 id 22 group 1 {
      
    }
    packet Pk12 id 24 group 3 {
      
    }
    packet Pk13 group 1 {
      
    }
    packet Pk14 group 2 {
      
    }
    packet Pk15 id 30 group 3 {
      
    }
    packet Pk16 id 32 group 3 {
      
    }
  } omit {
    M.N.i37.ch0
    M.i36.ch3
    M.i36.ch10
    M.i39.ch26
    M.N.i37.ch9
    M.N.i37.ch31
    M.N.i37.ch3
    M.i33.ch30
    M.i36.ch0
    M.N.i37.ch15
    M.i36.ch20
    M.i33.ch20
    M.i36.ch24
    M.i36.ch16
    M.i39.ch27
    M.i39.ch22
    M.i34.ch28
    M.i39.ch10
    M.i33.ch6
    M.i39.ch23
    M.i36.ch8
    M.i36.ch27
    M.i34.ch29
    M.i39.ch2
    M.i34.ch12
    M.N.i37.ch4
    M.i35.ch2
    M.i39.ch9
    M.N.i37.ch17
    M.i39.ch15
    M.i39.ch0
    K.i40.ch0
    M.i33.ch29
    M.N.i37.ch19
    M.i32.ch1
    M.i34.ch18
    M.i39.ch32
    M.N.i37.ch26
    M.i35.ch4
    M.i35.ch3
    M.N.i37.ch21
    M.N.i37.ch23
    M.i36.ch29
    M.i36.ch32
    M.i34.ch10
    M.i39.ch29
    M.N.i37.ch18
    M.N.i37.ch22
    M.i32.ch3
    M.i34.ch14
    M.i33.ch17
    M.i39.ch20
    M.N.i37.ch27
    M.N.i37.ch29
    M.i36.ch11
    M.i36.ch4
    M.i33.ch18
    M.N.i37.ch24
    M.i36.ch15
    M.i34.ch22
    M.i33.ch25
    M.i34.ch2
    M.i39.ch8
    M.i39.ch5
    M.N.i37.ch16
    M.i36.ch12
    M.i32.ch2
    M.i33.ch32
    M.i34.ch0
    M.i39.ch7
    M.i33.ch7
    M.i34.ch7
    M.i36.ch18
    M.N.i37.ch30
    M.i39.ch11
    M.N.i37.ch10
    M.i38.ch1
    M.i33.ch9
    M.i34.ch25
    M.i39.ch12
    M.N.i37.ch12
    M.i34.ch8
    M.i32.ch0
    M.i33.ch19
    M.i34.ch26
    M.i34.ch17
    M.N.i37.ch32
    M.N.i37.ch2
    M.i38.ch0
    M.i32.ch4
    M.N.i37.ch13
    M.i36.ch28
    M.i33.ch21
    M.i39.ch1
    M.i33.ch2
    M.i34.ch11
    M.i39.ch21
    M.i33.ch14
    M.i36.ch6
    M.i33.ch3
    M.i36.ch9
    M.i33.ch22
    M.i33.ch27
    M.N.i37.ch25
    M.i34.ch5
    M.i33.ch26
    M.i34.ch1
    M.i39.ch16
    M.i33.ch4
    M.i36.ch17
    M.i36.ch26
    M.i34.ch13
    M.N.i37.ch1
    M.i39.ch3
    M.i36.ch19
    M.i34.ch24
    M.i34.ch32
    M.i33.ch8
    M.i39.ch24
    M.i33.ch23
    M.N.i37.ch6
    M.i34.ch16
    M.i39.ch25
    M.i34.ch6
    M.i33.ch0
    M.i34.ch19
    M.i34.ch9
    M.i33.ch31
    M.i39.ch30
    M.i36.ch5
    M.i34.ch23
    M.N.i37.ch11
    M.i39.ch18
    M.N.i37.ch7
    M.i36.ch2
    M.i39.ch19
    M.i34.ch15
    M.i34.ch20
    M.i35.ch1
    M.i36.ch13
    M.i39.ch14
    M.i39.ch4
    M.i36.ch31
    M.i33.ch10
    M.i36.ch21
    M.i33.ch1
    M.i36.ch22
    M.i33.ch24
    M.i36.ch30
    M.i39.ch13
    M.i39.ch28
    M.i33.ch12
    M.i33.ch15
    M.i39.ch6
    M.i36.ch23
    M.i36.ch7
    M.i34.ch31
    M.i34.ch4
    M.N.i37.ch5
    M.i36.ch1
    M.i33.ch28
    M.i33.ch13
    M.N.i37.ch20
    M.i35.ch0
    M.N.i37.ch8
    M.i34.ch30
    M.i39.ch31
    M.i39.ch17
    M.i33.ch11
    M.i36.ch25
    M.i36.ch14
    M.i33.ch5
    M.i34.ch27
    M.N.i37.ch28
    M.i34.ch3
    M.i34.ch21
  }
  telemetry packets PS3 {
    packet Pk0 group 0 {
      M.i36.ch13
      M.N.i37.ch29
      M.i33.ch3
      M.i36.ch9
      M.N.i37.ch26
      M.i32.ch2
      M.i33.ch5
      M.i34.ch8
      M.i36.ch29
      M.i32.ch0
      M.i33.ch18
      M.i39.ch23
      M.i33.ch13
      M.i34.ch32
      M.i35.ch4
      M.i34.ch26
      M.i33.ch11
      M.i32.ch3
      M.i36.ch15
      M.N.i37.ch9
      M.N.i37.ch6
      M.i34.ch4
      M.N.i37.ch0
      M.i34.ch27
      M.i34.ch20
    }
    packet Pk1 group 2 {
      M.i33.ch7
      M.N.i37.ch3
      M.i33.ch10
      K.i40.ch1
      M.i34.ch19
      M.i39.ch7
      M.i35.ch1
      M.i36.ch17
      M.i33.ch22
      M.i34.ch14
      M.i36.ch1
      M.i34.ch17
      M.i39.ch31
      M.i36.ch27
      M.i35.ch0
      M.i34.ch6
      M.i39.ch2
      M.i33.ch31
      M.i36.ch28
      M.i39.ch12
      M.i33.ch25
      M.i39.ch25
      M.i36.ch3
      M.i39.ch18
    }
    packet Pk2 group 0 {
      M.i39.ch10
      M.i34.ch11
      M.i32.ch4
      M.N.i37.ch23
      M.i33.ch0
      M.i34.ch0
      M.i34.ch15
      M.i36.ch2
      M.i34.ch24
      M.N.i37.ch28
      M.N.i37.ch21
      M.i39.ch26
      M.N.i37.ch16
      M.i33.ch4
      M.i36.ch32
      M.i33.ch17
      M.N.i37.ch19
      M.i34.ch3
      M.i33.ch26
      M.i33.ch12
      M.i33.ch6
      M.i39.ch22
      M.i33.ch2
      M.N.i37.ch8
    }
    packet Pk3 group 2 {
      M.i36.ch22
      M.i39.ch32
      M.i36.ch0
      M.i39.ch4
      M.i39.ch9
      M.i33.ch8
      M.i34.ch7
      M.i33.ch16
      M.i34.ch25
      M.i39.ch13
      M.i36.ch30
      M.i33.ch19
      M.i35.ch3
      M.i39.ch6
      M.i39.ch0
      M.N.i37.ch14
      M.i33.ch28
      M.i34.ch29
      M.i34.ch12
      M.i33.ch23
      M.i33.ch1
      M.i39.ch14
      M.i39.ch11
      M.N.i37.ch15
    }
  } omit {
    M.i38.ch1
    M.i36.ch7
    M.i36.ch19
    M.N.i37.ch1
    M.i34.ch16
    M.i33.ch24
    M.i36.ch25
    M.i33.ch29
    M.i34.ch1
    M.N.i37.ch13
    M.i34.ch31
    M.i36.ch21
    M.i36.ch8
    M.N.i37.ch17
    M.N.i37.ch31
    M.i34.ch30
    M.i36.ch6
    M.i39.ch16
    M.i39.ch19
    M.i39.ch5
    M.i39.ch28
    M.i36.ch11
    M.i33.ch15
    M.i34.ch28
    M.N.i37.ch30
    M.i39.ch15
    M.i39.ch30
    M.N.i37.ch5
    M.N.i37.ch32
    M.N.i37.ch22
    M.i39.ch24
    M.i34.ch13
    M.N.i37.ch4
    M.N.i37.ch27
    M.N.i37.ch2
    M.i32.ch1
    M.i38.ch0
    M.i36.ch10
    M.i33.ch32
    M.N.i37.ch12
    M.i36.ch12
    M.i39.ch8
    M.i39.ch3
    M.i33.ch14
    M.N.i37.ch18
    M.i39.ch21
    M.N.i37.ch25
    M.i34.ch5
    M.i34.ch9
    M.i39.ch17
    M.i36.ch26
    M.N.i37.ch24
    M.i39.ch29
    M.i39.ch27
    M.i36.ch16
    M.i34.ch21
    M.i33.ch30
    M.i33.ch21
    M.N.i37.ch10
    M.i34.ch22
    K.i40.ch0
    M.N.i37.ch20
    M.N.i37.ch11
    M.i39.ch1
    M.i36.ch5
    M.i35.ch2
    M.i36.ch18
    M.i36.ch14
    M.i33.ch9
    M.i34.ch23
    M.i33.ch20
    M.i39.ch20
    M.i36.ch24
    M.i36.ch4
    M.i34.ch2
    M.i36.ch20
    M.N.i37.ch7
    M.i34.ch18
    M.i36.ch23
    M.i34.ch10
    M.i33.ch27
    M.i36.ch31
  }
  telemetry packets PS4 {
    packet Pk0 group 1 {
      M.i39.ch16
      M.i33.ch1
      M.i34.ch6
      M.i39.ch14
      M.i33.ch1
    }
    packet Pk1 id 2 group 3 {
      M.N.i37.ch15
      M.N.i37.ch18
      M.i33.ch12
      M.i39.ch24
    }
    packet Pk2 group 2 {
      M.i34.ch16
      M.i39.ch1
      M.i32.ch4
      M.i33.ch27
    }
    packet Pk3 id 6 group 2 {
      M.i39.ch17
      M.i36.ch16
      M.i34.ch7
      M.i33.ch0
    }
    packet Pk4 group 0 {
      M.i39.ch27
      M.N.i37.ch22
      M.i34.ch28
      M.i32.ch0
    }
    packet Pk5 group 0 {
      M.N.i37.ch16
      M.i36.ch4
      M.i35.ch4
      M.N.i37.ch21
    }
    packet Pk6 group 1 {
      M.i39.ch29
      M.i33.ch18
      M.i36.ch17
      M.i36.ch14
    }
    packet Pk7 id 14 group 2 {
      M.i34.ch18
      M.N.i37.ch32
      M.i39.ch4
      M.i39.ch31
    }
    packet Pk8 id 16 group 1 {
      M.i35.ch0
      M.i39.ch10
      M.i33.ch2
      M.N.i37.ch8
    }
    packet Pk9 group 1 {
      M.i39.ch21
      M.i34.ch20
      M.i32.ch1
      M.i36.ch20
    }
    packet Pk10 group 1 {
      M.i36.ch13
      M.i33.ch5
      M.i36.ch12
    }
    packet Pk11 id 22 group 3 {
      M.N.i37.ch30
      M.i36.ch6
      M.i34.ch19
    }
    packet Pk12 group 0 {
      M.i36.ch3
      M.i39.ch23
      M.i34.ch24
    }
    packet Pk13 id 26 group 2 {
      M.i34.ch23
      M.N.i37.ch3
      M.N.i37.ch23
    }
    packet Pk14 group 1 {
      M.i36.ch22
      M.i33.ch31
      M.i34.ch0
    }
    packet Pk15 group 3 {
      M.i33.ch4
      M.i39.ch18
      M.i36.ch21
    }
    packet Pk16 group 0 {
      M.i33.ch25
      M.N.i37.ch14
      M.N.i37.ch4
    }
    packet Pk17 id 34 group 1 {
      M.i39.ch12
      M.i34.ch10
      M.i33.ch3
    }
    packet Pk18 group 3 {
      M.N.i37.ch11
      M.N.i37.ch13
      M.i36.ch10
    }
    packet Pk19 id 38 group 0 {
      M.i38.ch1
      M.i32.ch2
      M.i32.ch3
    }
    packet Pk20 group 2 {
      M.i33.ch15
      M.i33.ch32
      M.i36.ch30
    }
    packet Pk21 group 1 {
      M.i34.ch2
      M.i36.ch23
      M.i36.ch5
    }
    packet Pk22 group 2 {
      M.i33.ch26
      M.i33.ch6
      M.N.i37.ch9
    }
    packet Pk23 id 46 group 0 {
      M.i33.ch21
      M.i34.ch12
      M.i34.ch1
    }
    packet Pk24 id 48 group 2 {
      M.i36.ch19
      M.N.i37.ch24
      M.i34.ch3
    }
    packet Pk25 group 2 {
      M.i36.ch9
      M.i35.ch1
      M.N.i37.ch29
    }
    packet Pk26 id 52 group 1 {
      M.i39.ch7
      M.i34.ch32
      M.i39.ch3
    }
    packet Pk27 group 3 {
      M.N.i37.ch26
      M.i36.ch11
      M.i36.ch1
    }
    packet Pk28 group 3 {
      M.i39.ch19
      M.i34.ch22
      M.i36.ch2
    }
    packet Pk29 group 0 {
      M.i33.ch13
      M.i34.ch14
      M.i33.ch29
    }
    packet Pk30 id 60 group 0 {
      M.i35.ch3
      M.i36.ch32
      K.i40.ch0
    }
    packet Pk31 group 2 {
      M.i39.ch22
      M.i36.ch28
      M.i36.ch18
      M.i39.ch22
    }
    packet Pk32 id 64 group 3 {
      M.i34.ch8
      M.i34.ch30
      M.N.i37.ch5
    }
  } omit {
    M.i33.ch11
    M.i36.ch25
    M.i36.ch29
    M.i34.ch27
    M.N.i37.ch10
    M.N.i37.ch25
    M.i39.ch9
    M.i34.ch25
    M.i39.ch13
    M.N.i37.ch27
    M.i39.ch20
    M.N.i37.ch7
    M.i33.ch10
    M.i33.ch16
    M.i36.ch7
    M.i33.ch7
    M.i36.ch26
    M.i33.ch22
    M.i39.ch6
    M.N.i37.ch12
    M.i34.ch11
    M.i36.ch0
    M.i36.ch8
    M.i36.ch15
    M.i34.ch17
    M.i36.ch31
    M.i34.ch26
    M.i34.ch21
    M.i34.ch31
    M.N.i37.ch20
    M.N.i37.ch17
    M.i39.ch26
    M.i39.ch25
    M.i39.ch5
    M.i33.ch24
    M.i33.ch23
    M.N.i37.ch19
    M.i39.ch28
    M.i39.ch32
    M.i33.ch20
    M.i33.ch30
    M.i34.ch5
    M.i33.ch8
    M.i36.ch24
    M.N.i37.ch28
    M.N.i37.ch6
    M.N.i37.ch2
    M.i34.ch4
    M.i39.ch2
    M.i33.ch17
    M.i39.ch15
    M.i36.ch27
    M.N.i37.ch1
    M.i33.ch14
    M.i33.ch28
    M.i39.ch8
    M.i34.ch29
    M.N.i37.ch0
    M.i33.ch9
    M.i38.ch0
    K.i40.ch1
    M.i39.ch11
    M.i33.ch19
    M.i34.ch15
    M.i35.ch2
    M.i39.ch0
    M.i34.ch9
    M.i34.ch13
    M.N.i37.ch31
    M.i39.ch30
  }
}
}
