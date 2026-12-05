module M {
module N {
instance i65: M.C41 base id 0x180000 queue size 10
}
}
module K {
instance i55: M.C39 base id 0xE0000
}
module M {
instance i48: M.C41 base id 0x70000 queue size 10
}
module M {
instance i45: M.C38 base id 0x40000 queue size 10 stack size 1024 priority 5
}
module M {
port P28()
}
module M {
module N {
constant c15 = 5
}
}
module M {
instance i51: M.C38 base id 0xA0000 queue size 10 stack size 1024 priority 5
}
module M {
state machine SM34 {
  action a0
  action a1
  guard g0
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
  initial enter S0
  choice C0 { if g0 enter S0 else do { a0, a1 } enter S13 }
  state S0 { on s13 enter S1
    on s3 enter S12 }
  state S1 { on s5 do { a1 } enter S2
    on s4 if g0 enter S7 }
  state S2 { on s10 do { a0 } enter S3
    on s2 if g0 enter C0
    on s7 if g0 do { a1, a1 } enter S5
    on s9 if g0 enter S8
    on s13 enter S11 }
  state S3 { on s8 do { a1 } enter S4
    on s11 enter S16
    on s9 enter S1
    on s6 enter S6 }
  state S4 { on s7 do { a1 } enter S5 }
  state S5 { on s13 enter S6
    on s2 enter S3 }
  state S6 { on s15 enter S7 }
  state S7 { on s6 enter S8
    on s7 enter S2
    on s10 do { a1 } enter C0 }
  state S8 { on s8 enter S9
    on s6 enter S5
    on s13 enter C0
    on s9 do { a0, a0 } enter S0
    on s16 enter C0
    on s2 do { a1, a1 } enter S0 }
  state S9 { on s5 enter S10
    on s6 do { a1, a0 } enter S16
    on s3 enter C0
    on s11 do { a1 }
    on s16 do { a0 } enter S2 }
  state S10 { on s6 enter S11
    on s4 if g0 do { a0 } enter C0
    initial enter Sub10
    state Sub10 }
  state S11 { on s10 do { a0 } enter S12
    on s7 do { a1 }
    on s14 enter S11
    on s4 enter C0 }
  state S12 { on s2 enter S13 }
  state S13 { on s12 enter S14 }
  state S14 { on s9 enter S15
    on s13 do { a1, a1 } enter C0
    on s15 if g0 do { a0, a0 } enter S3 }
  state S15 { on s7 enter S16
    on s4 enter C0
    on s2 do { a0 }
    initial enter Sub15
    state Sub15 }
  state S16 { on s4 enter C0
    on s2 enter S15
    on s12 do { a1 } enter C0
    on s8 enter S7 }
}
}
instance i59: M.C41 base id 0x120000 queue size 10
module M {
active component C37 {
  param set port prmSetOut
  param get port prmGetOut
  time get port timeGetOut
  product request port productRequestOut
  product send port productSendOut
  event port eventOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  command recv port cmdIn
  telemetry port tlmOut
  command resp port cmdResponseOut
  text event port textEventOut
  product get port productGetOut
  output port po0: M.N.P26
  sync input port pi1: [6] M.BBP29
  async input port pi2: [3] M.P27
  output port po3: [2] M.P27
  guarded input port pi4: K.P25
  async input port pi5: [3] M.BBP29
  guarded input port pi6: [3] M.P27
  output port po7: K.P25
  output port po8: [2] M.P27
  telemetry ch0: I16 update on change
  telemetry ch1: M.S1
  telemetry ch2: U8
  telemetry ch3: A3 update on change
  telemetry ch4: F64
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1(a0: M.BBS12) severity activity high format "e {}"
  event ev2(a0: U64, a1: M.T9) severity activity high id 0x6 format "e {} {}"
  event ev3(a0: I16) severity diagnostic id 0x9 format "e {}"
  event ev4() severity activity high format "e"
  event ev5(a0: I16) severity diagnostic format "e {}"
  event ev6() severity activity high id 0x12 format "e"
  event ev7() severity activity high format "e"
  event ev8(a0: bool, a1: F32) severity activity high format "e {} {}"
  event ev9(a0: M.A10) severity activity high id 0x1B format "e {}"
  event ev10(a0: U64, a1: M.N.A4) severity diagnostic format "e {} {}"
  event ev11() severity warning low id 0x21 format "e"
  event ev12(a0: K.S23, a1: M.S1) severity diagnostic id 0x24 format "e {} {}"
  event ev13() severity activity high format "e"
  event ev14(a0: F64, a1: bool) severity warning low id 0x2A format "e {} {}"
  event ev15(a0: string size 38) severity diagnostic format "e {}"
  event ev16() severity activity high id 0x30 format "e"
  async command cmd0(a0: T16)
  guarded command cmd1(a0: M.T9, a1: T16)
  sync command cmd2(a0: U64, a1: M.S7)
  guarded command cmd3(a0: K.AaA14)
  sync command cmd5(a0: M.N.T24, a1: S11)
  param prm0: I32 default 1
  param prm1: F32 default 1
  param prm2: U8 default 1 id 0x6
  product record rec0: A3 array id 0x0
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
  product container cont6
  product container cont7 id 0x15
  product container cont8 id 0x18
  internal port ip0(a0: K.S23)
  internal port ip1()
  internal port ip2()
  internal port ip3(a0: I8)
  internal port ip4(a0: I32, a1: M.E6)
  internal port ip5(a0: S11)
  internal port ip6(a0: I8)
  internal port ip7()
  internal port ip8(a0: M.T9, a1: F32)
  state machine instance smi0: M.SM30
}
}
module K {
array AaA14 = [2] I16
}
module M {
struct S7 { f3: [1] I64, f7: U32, f8: F64, f13: U64, f1: A3, f28: U16, f32: I8, f16: I8, f4: M.S1, f19: A3, f21: I32, f23: I16, f22: I16, f10: [1] I8, f25: string size 8, f6: U16, f26: M.N.A4, f30: bool, f15: A3, f24: M.S1, f17: U8, f0: M.S1, f18: F32, f20: I16, f14: U16, f29: U32, f9: [1] I32, f5: U16, f11: [2] U32, f31: A3, f2: M.E6, f27: [2] I8, f12: U8 }
}
module M {
active component C38 {
  product get port productGetOut
  time get port timeGetOut
  param get port prmGetOut
  product send port productSendOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  command recv port cmdIn
  param set port prmSetOut
  event port eventOut
  product request port productRequestOut
  sync product recv port productRecvIn
  text event port textEventOut
  telemetry port tlmOut
  output port po0: [2] M.P27
  sync input port pi1: [3] M.P27
  guarded input port pi2: [1] M.N.P26
  sync input port pi3: [3] M.P28
  output port po4: [3] M.P28
  import M.If35
  import K.If36
  async command NOP
  telemetry ch0: I32 update on change
  telemetry ch1: U64
  telemetry ch2: U8 update on change
  telemetry ch3: F64 update on change
  telemetry ch4: F64 id 0xC update on change
  telemetry ch5: A18 id 0xF update on change
  telemetry ch6: M.T9 update on change
  telemetry ch7: K.AaA14 id 0x15
  telemetry ch8: U32 id 0x18 update on change
  telemetry ch9: I16
  telemetry ch10: I8 update on change
  telemetry ch11: M.S7 update on change
  telemetry ch12: I64 id 0x24 update on change
  telemetry ch13: U64 id 0x27 update on change
  telemetry ch14: A18 id 0x2A update on change
  telemetry ch15: U8
  telemetry ch16: I32
  event ev0(a0: string size 7) severity activity high id 0x0 format "e {}"
  event ev1() severity activity high id 0x3 format "e"
  event ev2(a0: A18, a1: M.E22) severity warning low id 0x6 format "e {} {}"
  guarded command cmd0(a0: A3)
  sync command cmd1()
  sync command cmd2(a0: F32, a1: A18)
  async command cmd3(a0: M.BBS12, a1: A3)
  guarded command cmd4(a0: U16)
  async command cmd5(a0: I8, a1: M.N.A4)
  guarded command cmd6()
  sync command cmd7()
  async command cmd8(a0: M.S8)
  param prm0: I32 default 1
  param prm1: U32 default 1
  param prm2: F32 default 1
  param prm3: U32 default 1
  param prm4: I64 default 1 id 0xC
  param prm5: U16 default 1 id 0xF
  product record rec0: A3 array id 0x0
  product record rec1: U8 array
  product container cont0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  internal port ip0()
  internal port ip1(a0: A3)
  internal port ip2(a0: K.S13)
  internal port ip3(a0: string)
  internal port ip4(a0: U64, a1: I8)
  internal port ip5(a0: M.S1, a1: F32)
  internal port ip6()
  internal port ip7(a0: A3, a1: string size 18)
  internal port ip8()
  state machine instance smi0: M.SM34
  state machine instance smi1: M.N.AaSM32
  state machine instance smi2: M.N.AaSM32
  state machine instance smi3: M.SM34
  state machine instance smi4: M.SM30
  state machine instance smi5: M.SM30
}
}
module M {
enum E6: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
}
module M {
module N {
port P26(ref a0: A18)
}
}
module M {
dictionary struct BBS12 { f7: U64, f1: F64, f11: I8, f9: [2] F32, f10: U16, f2: M.E2, f3: I64, f6: I8, f0: A3, f8: I16, f5: M.S1, f4: F32 }
}
module M {
module N {
state machine AaSM32 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  signal s1
  initial do { a0 } enter S0
  choice C0 { if g0 enter C1 else enter S0 }
  choice C1 { if g0 enter C2 else enter S0 }
  choice C2 { if g0 do { a0, a1 } enter C3 else enter C3 }
  choice C3 { if g0 do { a1, a0 } enter C4 else enter C4 }
  choice C4 { if g1 enter S0 else enter S0 }
  state S0 { on s1 enter C0 }
}
}
}
module M {
module N {
type T24 = F64
}
}
module M {
passive component C39 {
  product request port productRequestOut
  command recv port cmdIn
  time get port timeGetOut
  param set port prmSetOut
  product send port productSendOut
  event port eventOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  product get port productGetOut
  command resp port cmdResponseOut
  text event port textEventOut
  command reg port cmdRegOut
  param get port prmGetOut
  guarded command cmd0(a0: I8)
  product container cont1
  event ev3() severity activity high format "e"
  telemetry ch4: M.BBS12
  output port po4: [6] M.P27
  event ev0() severity warning low format "e"
  sync input port pi15: [2] M.BBP29
  event ev4() severity activity high format "e"
  product container cont12
  product container cont10
  telemetry ch5: U64 update on change
  product record rec0: U16
  match po8 with x1i4
  event ev2(a0: M.N.T24) severity diagnostic format "e {}"
  match po3 with x1i6
  product container cont6
  product container cont7
  param prm7: I64 default 1
  output port po14: [2] M.N.P26
  output port po9: M.BBP29
  telemetry ch0: I8 update on change
  output port po16: [2] K.P25
  guarded input port pi5: M.P28
  output port po0: [3] M.P27
  telemetry ch3: U32
  param prm6: I8 default 1
  telemetry ch2: I32 update on change
  import K.If36
  product container cont9
  match x1o5 with pi5
  output port po2: M.P28
  product container cont3
  product record rec2: T16 array
  param prm8: U32 default 1
  output port po6: [2] M.BBP29
  param prm1: F32 default 1
  output port po10: [2] K.P25
  product record rec3: M.S1
  match x1o3 with x1i4
  import M.If35
  output port po12: [3] K.P25
  product container cont14
  product container cont2
  param prm4: U32 default 1
  param prm0: U64 default 1
  match po1 with x1i10
  product container cont0
  telemetry ch1: T16 update on change
  event ev1(a0: M.S7) severity activity high format "e {}"
  match po0 with x1i10
  output port po1: [3] M.N.P26
  param prm5: U32 default 1
  output port po3: [1] K.P25
  product container cont15
  product container cont8
  product container cont4
  sync input port pi7: M.BBP29
  match x1o0 with pi15
  output port po8: K.P25
  product container cont5
  param prm3: U8 default 1
  product container cont16
  product container cont11
  guarded command cmd2()
  output port po11: M.P27
  product container cont13
  guarded command cmd3(a0: U64)
  product record rec1: A3
  product record rec4: M.S7
  guarded input port pi13: [3] M.N.P26
  sync command cmd1(a0: M.T9)
  param prm2: U8 default 1
}
}
module M {
instance i64: M.C37 base id 0x170000 queue size 10 stack size 1024 priority 5
}
instance i71: M.C41 base id 0x1E0000 queue size 10
module K {
instance i46: M.C41 base id 0x50000 queue size 10
}
module M {
instance BBi63: M.C39 base id 0x160000
}
module M {
dictionary array A20 = [M.N.c15] S11
}
module K {
port P25(a0: M.N.T24)
}
module M {
instance i67: M.C37 base id 0x1A0000 queue size 10 stack size 1024 priority 5
}
module M {
interface If35 {

}
}
module M {
module N {
instance i49: M.C41 base id 0x80000 queue size 10
}
}
module M {
struct S1 { f0: U32, f8: I16, f2: I64, f4: F32, f1: I64, f6: U32, f7: U16, f5: F64, f3: [3] U8 }
}
module M {
instance i56: C40 base id 0xF0000
}
module M {
module N {
dictionary array A4 = [3] M.S1
}
}
instance i54: M.C41 base id 0xD0000 queue size 10
module M {
dictionary enum E2: I32 { K0 }
}
module K {
instance i72: M.C39 base id 0x1F0000
}
module M {
instance BBi68: M.C37 base id 0x1B0000 queue size 10 stack size 1024 priority 5
}
passive component C40 {
  product send port productSendOut
  time get port timeGetOut
  param set port prmSetOut
  param get port prmGetOut
  product get port productGetOut
  text event port textEventOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  event port eventOut
  command recv port cmdIn
  product request port productRequestOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  guarded input port pi0: [3] M.P27
  output port po1: [1] K.P25
  output port po2: [1] K.P25
  output port po3: M.P27
  output port po4: [1] M.P28
  telemetry ch0: I16 id 0x0
  telemetry ch1: A18 id 0x3
  telemetry ch2: F64 update on change
  telemetry ch3: K.S13 update on change
  telemetry ch4: F32 id 0xC
  telemetry ch5: I8 id 0xF
  telemetry ch6: I8 update on change
  telemetry ch7: F32 update on change
  telemetry ch8: bool
  telemetry ch9: I32
  telemetry ch10: M.A10 id 0x1E
  telemetry ch11: M.S8 update on change
  telemetry ch12: U32 update on change
  telemetry ch13: K.AaA14 id 0x27
  telemetry ch14: U16
  telemetry ch15: T16 id 0x2D
  telemetry ch16: string size 35 id 0x30 update on change
  event ev0() severity warning low id 0x0 format "e"
  event ev1(a0: M.T9) severity warning low format "e {}"
  event ev2(a0: M.E6) severity warning low id 0x6 format "e {}"
  event ev3(a0: F64) severity warning low format "e {}"
  event ev4(a0: I64, a1: bool) severity diagnostic format "e {} {}"
  guarded command cmd0(a0: M.N.T24)
  guarded command cmd1(a0: U16)
  guarded command cmd2()
  guarded command cmd3()
  sync command cmd4(a0: M.BBS12, a1: M.E6)
  guarded command cmd5()
  sync command cmd6()
  sync command cmd7()
  guarded command cmd8(a0: U16)
  param prm0: U8 default 1 id 0x0
  param prm1: U64 default 1 id 0x3
  param prm2: U8 default 1
  param prm3: U32 default 1
  param prm4: U32 default 1 id 0xC
  param prm5: F64 default 1
  param prm6: I16 default 1 id 0x12
  param prm7: U16 default 1
  param prm8: F32 default 1 id 0x18
  product record rec0: I16
  product record rec1: I32 id 0x3
  product record rec2: M.A10
  product record rec3: M.E22
  product record rec4: U16
  product container cont0
  product container cont1
  product container cont2
  product container cont3
  product container cont4
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8
  product container cont9
  product container cont10 id 0x1E
  product container cont11
  product container cont12
  product container cont13
  product container cont14
  product container cont15 id 0x2D
  product container cont16 id 0x30
}
module M {
instance i62: M.C41 base id 0x150000 queue size 10
}
module M {
module N {
dictionary constant c21 = 8
}
}
struct S19 { f3: I32, f1: U8, f0: M.S7, f2: U32, f4: S11 }
module M {
deployment topology Top77 {
  instance K.i58
  instance K.i53
  instance i59
  instance Aai70
  instance M.BBi68
  instance i69
  instance M.i64
  instance M.i51
  instance M.i67
  instance M.Aai43
  instance M.i48
  instance M.i45
  connections G0 {

  }
  connections G1 {
    K.i58.po2 -> M.i51.pi2
    M.i45.x1o5 -> K.i53.pi6[1]
    M.BBi68.po8 -> K.i53.pi6
    M.i48.po15 -> K.i58.pi14
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      K.i58.ch11
      Aai70.ch1
      M.i67.ch2
      M.i67.ch4
      M.i51.ch4
      M.Aai43.ch3
      M.i51.ch13
      M.Aai43.ch0
      K.i53.ch0
      M.Aai43.ch6
      K.i58.ch0
      i59.ch0
      Aai70.ch4
      i59.ch11
      M.BBi68.ch4
    }
    packet Pk1 id 2 group 3 {
      M.Aai43.ch7
      M.i45.ch0
      M.i48.ch14
      K.i58.ch13
      i59.ch13
      i59.ch3
      M.i51.ch2
      M.i48.ch9
      i59.ch6
      M.Aai43.ch5
      M.i51.ch8
      M.i64.ch1
      M.i51.ch1
      i59.ch9
      M.i51.ch16
    }
    packet Pk2 id 4 group 0 {
      i59.ch10
      M.i48.ch13
      M.i45.ch3
      i69.ch4
      M.i64.ch0
      K.i58.ch2
      M.Aai43.ch9
      M.Aai43.ch1
      i59.ch4
      M.i48.ch15
      K.i53.ch3
      K.i53.ch1
      K.i58.ch4
      Aai70.ch0
      i69.ch2
    }
    packet Pk3 id 6 group 0 {
      M.BBi68.ch1
      M.i67.ch0
      M.i51.ch0
      K.i58.ch16
      M.i67.ch3
      M.i48.ch12
      M.i51.ch5
      K.i58.ch14
      M.i48.ch2
      M.i48.ch8
      K.i53.ch4
      M.i45.ch5
      K.i53.ch2
      K.i58.ch7
    }
    packet Pk4 id 8 group 1 {
      M.Aai43.ch12
      M.Aai43.ch14
      M.i45.ch12
      M.i64.ch2
      i59.ch14
      i59.ch12
      M.Aai43.ch13
      i69.ch0
      i59.ch1
      K.i58.ch5
      M.Aai43.ch8
      M.i45.ch14
      M.i45.ch6
      M.Aai43.ch15
    }
  } omit {
    Aai70.ch3
    K.i58.ch10
    M.i51.ch3
    M.i45.ch8
    K.i58.ch3
    M.BBi68.ch2
    i59.ch7
    M.i51.ch9
    M.i45.ch9
    i59.ch2
    M.i45.ch2
    M.i67.ch1
    i69.ch3
    i59.ch8
    M.i48.ch0
    M.i45.ch13
    K.i58.ch6
    M.i51.ch14
    M.BBi68.ch0
    i69.ch1
    i59.ch5
    M.i51.ch10
    Aai70.ch2
    M.i45.ch11
    K.i58.ch8
    M.Aai43.ch16
    M.i45.ch1
    M.i51.ch12
    M.i51.ch6
    K.i58.ch9
    i59.ch15
    M.i48.ch11
    K.i58.ch12
    M.i48.ch10
    M.i51.ch15
    M.i48.ch1
    M.i51.ch7
    i59.ch16
    K.i58.ch1
    M.i48.ch3
    M.Aai43.ch2
    M.i45.ch16
    M.Aai43.ch10
    M.i48.ch5
    M.i64.ch4
    M.i48.ch4
    M.Aai43.ch4
    M.Aai43.ch11
    M.BBi68.ch3
    M.i45.ch15
    M.i45.ch7
    M.i64.ch3
    M.i51.ch11
    M.i45.ch10
    M.i48.ch6
    M.i48.ch16
    K.i58.ch15
    M.i48.ch7
    M.i45.ch4
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      i59.ch1
      i59.ch4
      K.i53.ch3
      M.i67.ch2
      M.i67.ch1
      K.i53.ch4
      M.i48.ch11
    }
    packet Pk1 id 2 group 0 {
      M.i45.ch14
      i59.ch13
      M.BBi68.ch2
      i59.ch11
      M.i48.ch12
      M.i51.ch2
    }
    packet Pk2 group 3 {
      i59.ch8
      K.i58.ch16
      i59.ch14
      M.i48.ch1
      M.i45.ch7
      i59.ch5
    }
    packet Pk3 id 6 group 2 {
      M.i45.ch2
      M.i48.ch8
      K.i58.ch8
      K.i58.ch5
      i69.ch0
      M.Aai43.ch1
    }
    packet Pk4 group 3 {
      M.i51.ch5
      K.i58.ch15
      M.i45.ch0
      i59.ch0
      M.i51.ch0
      M.Aai43.ch10
    }
    packet Pk5 group 3 {
      M.Aai43.ch0
      K.i58.ch14
      i59.ch10
      i69.ch1
      Aai70.ch3
      M.Aai43.ch7
    }
    packet Pk6 group 1 {
      M.i45.ch1
      K.i58.ch13
      M.i67.ch4
      i59.ch3
      M.BBi68.ch3
      M.i48.ch16
    }
    packet Pk7 group 0 {
      Aai70.ch4
      K.i58.ch2
      K.i58.ch11
      M.Aai43.ch12
      Aai70.ch0
      M.Aai43.ch16
    }
    packet Pk8 id 16 group 3 {
      M.i48.ch4
      M.i48.ch7
      M.i48.ch3
      M.i45.ch12
      K.i58.ch9
      M.i48.ch5
    }
    packet Pk9 id 18 group 3 {
      M.i48.ch10
      M.i48.ch0
      M.i45.ch13
      i59.ch9
      K.i58.ch0
      M.Aai43.ch3
    }
    packet Pk10 group 3 {
      M.Aai43.ch2
      M.i51.ch13
      M.Aai43.ch8
      M.i48.ch15
      M.Aai43.ch14
      K.i58.ch7
    }
    packet Pk11 id 22 group 2 {
      i69.ch2
      M.i51.ch9
      M.i45.ch15
      M.Aai43.ch9
      M.i45.ch10
      M.i51.ch12
    }
    packet Pk12 group 1 {
      M.i64.ch4
      M.i51.ch7
      M.i48.ch2
      M.i51.ch10
      M.i45.ch11
      M.BBi68.ch1
    }
    packet Pk13 group 0 {
      M.i67.ch3
      M.i45.ch6
      i59.ch6
      M.Aai43.ch15
      i69.ch3
      M.BBi68.ch4
    }
    packet Pk14 group 0 {
      M.i51.ch14
      i59.ch12
      M.i48.ch14
      K.i58.ch3
      K.i53.ch2
      K.i53.ch1
    }
    packet Pk15 group 2 {
      M.i45.ch16
      M.i45.ch9
      K.i58.ch4
      M.i51.ch6
      M.i51.ch16
      M.i48.ch6
    }
    packet Pk16 group 3 {
      M.i64.ch0
      M.BBi68.ch0
      M.Aai43.ch11
      K.i53.ch0
      M.Aai43.ch4
      M.i48.ch9
    }
  } omit {
    K.i58.ch10
    M.i45.ch3
    Aai70.ch1
    i59.ch16
    M.i51.ch4
    M.i48.ch13
    M.i51.ch8
    M.i51.ch11
    K.i58.ch1
    M.i45.ch5
    K.i58.ch12
    M.i64.ch1
    K.i58.ch6
    i59.ch15
    Aai70.ch2
    M.i51.ch3
    M.i45.ch8
    M.Aai43.ch6
    M.i51.ch15
    M.Aai43.ch5
    i59.ch2
    i69.ch4
    M.Aai43.ch13
    M.i67.ch0
    M.i64.ch3
    M.i64.ch2
    M.i51.ch1
    M.i45.ch4
    i59.ch7
  }
}
}
module M {
state machine SM30 {
  action a0
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 do { a0 } enter C1 else enter C6 }
  choice C1 { if g0 enter C2 else enter C6 }
  choice C2 { if g0 enter C3 else enter S2 }
  choice C3 { if g0 do { a0 } enter C4 else enter C8 }
  choice C4 { if g0 do { a0, a0 } enter C5 else enter S3 }
  choice C5 { if g0 enter C6 else do { a0, a0 } enter C6 }
  choice C6 { if g0 enter C7 else enter C8 }
  choice C7 { if g0 enter C8 else do { a0, a0 } enter S0 }
  choice C8 { if g0 enter S0 else enter S2 }
  state S0 { on s0 enter S1
    on s3 do { a0 }
    on s2 do { a0 }
    on s1 do { a0 } enter C5
    on s4 if g0 enter S2 }
  state S1 { on s1 enter S2
    on s4 do { a0 }
    on s0 enter C7 }
  state S2 { on s2 enter S3 }
  state S3 { on s4 enter S4 }
  state S4 { on s2 enter S5 }
  state S5 { on s3 enter C0
    on s1 do { a0, a0 } enter S4
    on s2 enter C6
    initial enter Sub5
    state Sub5 }
}
}
module M {
instance Aai43: M.C38 base id 0x20000 queue size 10 stack size 1024 priority 5
}
instance Aai70: M.C37 base id 0x1D0000 queue size 10 stack size 1024 priority 5
module K {
instance i42: M.C37 base id 0x10000 queue size 10 stack size 1024 priority 5
}
instance i69: M.C37 base id 0x1C0000 queue size 10 stack size 1024 priority 5
module K {
constant c17 = { m0 = 2.5 }
}
struct S11 { f0: U32, f3: I16, f1: I16, f4: I8, f5: U32, f2: F64 }
module K {
instance i47: M.C37 base id 0x60000 queue size 10 stack size 1024 priority 5
}
