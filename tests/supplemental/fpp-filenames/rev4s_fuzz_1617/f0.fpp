module K {
struct S13 { f9: F64, f1: [3] U32, f3: M.S8, f7: I64, f2: I32, f10: M.E2, f5: U32, f0: F64, f4: I8, f6: [1] I32, f8: I8, f11: S11 }
}
module M {
constant c5 = { m10 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m0 = [1,2], m6 = [1,2], m11 = true, m12 = 1, m15 = 1, m3 = true, m5 = true, m13 = 2.5, m4 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m9 = 2.5, m7 = 1, m8 = 1, m1 = 1, m16 = "s", m14 = 1, m2 = "s" }
}
module K {
instance i44: M.C38 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module K {
struct S23 { f12: I16, f1: M.BBS12, f16: I64, f10: [2] U16, f9: [1] U16, f15: M.E2, f13: I16, f0: [1] I16, f6: I64, f8: F32, f3: I16, f14: I32, f4: T16, f5: U64, f2: I16, f7: I64, f11: U64 }
}
module M {
instance i66: M.C41 base id 0x190000 queue size 10
}
module K {
state machine SM31 {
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
  choice C0 { if g0 enter C1 else do { a1, a1 } enter C1 }
  choice C1 { if g0 enter S0 else do { a1 } enter S16 }
  state S0 { on s4 do { a0, a1 } enter S1 }
  state S1 { on s13 enter S2
    on s4 do { a1 }
    on s5 if g0 enter C1
    on s11 if g0 do { a0 } enter C0
    on s9 do { a1, a1 } enter C1 }
  state S2 { on s8 enter S3
    on s12 if g0 do { a1 } enter S10 }
  state S3 { on s9 do { a0 } enter S4
    on s14 enter C0
    on s3 enter S7
    on s16 if g0 enter C0
    on s15 do { a0 } }
  state S4 { on s9 enter S5
    on s8 if g0 enter S2
    on s11 do { a1 }
    on s7 if g0 enter S10
    on s10 if g0 enter C0
    on s13 enter C0 }
  state S5 { on s8 enter S6
    on s9 enter C1
    on s3 enter S2
    on s1 enter C0
    initial enter Sub5
    state Sub5 }
  state S6 { on s2 do { a0 } enter S7
    on s6 enter S5
    on s11 enter S11
    on s15 enter C1 }
  state S7 { on s10 enter S8
    on s11 enter S1
    on s9 do { a1 } }
  state S8 { on s0 enter S9 }
  state S9 { on s6 enter S10
    on s2 enter C0
    on s5 if g0 enter S9
    on s7 enter C0
    on s14 enter S11 }
  state S10 { on s8 enter S11
    on s10 if g0 do { a1 } enter S4 }
  state S11 { on s2 do { a0, a1 } enter S12
    initial enter Sub11
    state Sub11 }
  state S12 { on s14 do { a0 } enter S13
    on s15 enter S16
    on s11 if g0 enter C1
    on s4 do { a1 } enter S8
    on s0 do { a1 } }
  state S13 { on s13 do { a0 } enter S14
    on s5 enter S8
    on s16 enter S12
    on s14 enter S16
    on s15 enter S8
    on s0 do { a0 } enter C1 }
  state S14 { on s8 do { a0, a0 } enter S15
    on s10 do { a1, a1 } enter S2 }
  state S15 { on s3 enter S16
    on s13 enter S3
    on s1 enter S2
    on s5 enter S9 }
  state S16 { on s14 enter C0
    on s11 enter C1
    on s4 do { a0, a0 } enter S6 }
}
}
module K {
instance i58: M.C41 base id 0x110000 queue size 10
}
deployment topology Top76 {
  instance K.i42
  instance M.i67
  instance K.i47
  connections G0 {
    unmatched M.i67.po3 -> K.i42.pi2[2]
    K.i47.po3 -> M.i67.pi2
    unmatched K.i42.po7[0] -> K.i47.pi4
    M.i67.po7 -> K.i47.pi4[0]
    K.i42.po8[0] -> M.i67.pi6
    unmatched K.i42.po3 -> K.i47.pi6
    K.i47.po7[0] -> K.i47.pi4[0]
    unmatched K.i42.po3[1] -> M.i67.pi2
    unmatched K.i47.po3[1] -> K.i42.pi6[1]
    K.i42.po8 -> M.i67.pi6[2]
    unmatched M.i67.po3 -> M.i67.pi6
    unmatched M.i67.po8 -> K.i47.pi2[1]
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      K.i42.ch4
      K.i47.ch1
    }
    packet Pk1 group 2 {
      M.i67.ch2
      M.i67.ch4
    }
    packet Pk2 id 4 group 0 {
      K.i42.ch1
      M.i67.ch0
    }
    packet Pk3 group 3 {
      M.i67.ch3
      K.i42.ch2
    }
    packet Pk4 group 3 {
      M.i67.ch1
      M.i67.ch1
    }
    packet Pk5 id 10 group 0 {
      K.i47.ch4
    }
    packet Pk6 group 1 {
      K.i47.ch3
    }
  } omit {
    K.i42.ch3
    K.i42.ch0
    K.i47.ch0
    K.i47.ch2
  }
}
module K {
instance i53: M.C37 base id 0xC0000 queue size 10 stack size 1024 priority 5
}
instance Aai60: M.C37 base id 0x130000 queue size 10 stack size 1024 priority 5
module K {
instance i61: M.C39 base id 0x140000
}
module M {
dictionary struct S8 { f14: F64, f19: U16, f7: U16, f12: F32, f24: [1] F64, f5: F64, f4: M.S7, f20: M.S7, f26: [1] I32, f1: I16, f32: M.S7, f9: M.E6, f28: [1] I32, f21: I8, f11: M.E2, f13: M.S7, f2: I32, f23: F64, f29: M.S7, f27: [1] A3, f3: M.E2, f17: U32, f16: F64, f15: A3, f6: F32, f8: M.S1, f22: F64, f10: F64, f0: U8, f25: [3] I32, f31: U16, f30: F64, f18: [2] M.S7 }
}
module M {
dictionary type T9 = string size 27
}
module M {
dictionary array A10 = [1] F64
}
module K {
state machine SM33 {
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
  initial enter S0
  choice C0 { if g0 enter C1 else enter S2 }
  choice C1 { if g0 enter S0 else do { a0, a1 } enter S2 }
  state S0 { on s2 enter S1
    on s5 do { a0, a0 } enter S0
    on s16 do { a1 }
    on s0 enter S1 }
  state S1 { on s13 enter S2
    on s12 if g1 enter S0 }
  state S2 { on s14 enter C0
    on s11 if g0 enter S2
    on s8 do { a1 } enter S0 }
}
}
module M {
instance i73: M.C38 base id 0x200000 queue size 10 stack size 1024 priority 5
}
module M {
port BBP29(a0: M.S7, a1: I32)
}
module M {
queued component C41 {
  event port eventOut
  telemetry port tlmOut
  product request port productRequestOut
  sync product recv port productRecvIn
  param set port prmSetOut
  command recv port cmdIn
  text event port textEventOut
  product get port productGetOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  product send port productSendOut
  param get port prmGetOut
  time get port timeGetOut
  guarded input port pi0: [6] M.P27
  guarded input port pi1: [1] M.N.P26
  output port po2: [2] M.N.P26
  output port po3: [2] M.N.P26
  sync input port pi4: [3] K.P25
  output port po5: [6] M.P27
  guarded input port pi6: M.P28
  sync input port pi7: [3] M.BBP29
  async input port pi8: M.P28
  guarded input port pi9: [2] M.BBP29
  output port po10: [1] M.P27
  async input port pi11: M.BBP29
  output port po12: M.BBP29
  output port po13: [2] M.P28
  async input port pi14: [2] M.N.P26
  output port po15: M.N.P26
  sync input port pi16: K.P25
  telemetry ch0: F32
  telemetry ch1: I8 id 0x3 update on change
  telemetry ch2: F32 id 0x6
  telemetry ch3: I16 id 0x9 update on change
  telemetry ch4: U8
  telemetry ch5: U32 id 0xF
  telemetry ch6: M.N.A4 id 0x12 update on change
  telemetry ch7: I64 update on change
  telemetry ch8: U16 id 0x18 update on change
  telemetry ch9: I64 id 0x1B update on change
  telemetry ch10: U16
  telemetry ch11: string size 22 id 0x21
  telemetry ch12: U32
  telemetry ch13: F64 id 0x27
  telemetry ch14: T16 id 0x2A
  telemetry ch15: S19 id 0x2D update on change
  telemetry ch16: bool
  event ev0(a0: M.T9, a1: U64) severity activity high format "e {} {}"
  event ev1(a0: M.S1, a1: U8) severity activity high format "e {} {}"
  event ev2(a0: F32) severity activity high id 0x6 format "e {}"
  event ev3(a0: F64, a1: K.S23) severity activity high id 0x9 format "e {} {}"
  event ev4(a0: U8, a1: T16) severity diagnostic id 0xC format "e {} {}"
  event ev5(a0: M.E6, a1: M.N.T24) severity diagnostic id 0xF format "e {} {}"
  event ev6(a0: string, a1: M.E2) severity warning low format "e {} {}"
  event ev7(a0: string) severity diagnostic id 0x15 format "e {}"
  event ev8(a0: S19, a1: M.BBS12) severity diagnostic id 0x18 format "e {} {}"
  event ev9(a0: K.AaA14, a1: M.N.T24) severity diagnostic id 0x1B format "e {} {}"
  event ev10(a0: F64) severity warning low id 0x1E format "e {}"
  event ev11(a0: S11, a1: F64) severity diagnostic format "e {} {}"
  event ev12(a0: A18, a1: U64) severity activity high id 0x24 format "e {} {}"
  event ev13() severity diagnostic format "e"
  event ev14() severity activity high format "e"
  event ev15(a0: S11, a1: M.S8) severity warning low format "e {} {}"
  event ev16(a0: I64, a1: U16) severity warning low format "e {} {}"
  event ev17(a0: A18, a1: M.S8) severity warning low id 0x33 format "e {} {}"
  event ev18() severity activity high id 0x36 format "e"
  event ev19(a0: U64) severity diagnostic id 0x39 format "e {}"
  event ev20() severity activity high format "e"
  event ev21(a0: M.A20, a1: S19) severity diagnostic format "e {} {}"
  event ev22(a0: M.T9) severity activity high id 0x42 format "e {}"
  event ev23(a0: K.S23) severity diagnostic id 0x45 format "e {}"
  event ev24(a0: M.A10) severity warning low id 0x48 format "e {}"
  event ev25() severity diagnostic id 0x4B format "e"
  event ev26(a0: M.E2, a1: U32) severity diagnostic format "e {} {}"
  event ev27(a0: M.S7) severity activity high id 0x51 format "e {}"
  event ev28(a0: M.E22) severity diagnostic format "e {}"
  event ev29(a0: F32) severity activity high format "e {}"
  event ev30(a0: U32) severity diagnostic id 0x5A format "e {}"
  event ev31(a0: M.E22, a1: I8) severity diagnostic format "e {} {}"
  event ev32(a0: M.E2, a1: U16) severity activity high format "e {} {}"
  guarded command cmd0(a0: M.S8, a1: A18)
  async command cmd1()
  guarded command cmd2(a0: F64, a1: string)
  param prm0: U32 default 1 id 0x0
  param prm1: U32 default 1 id 0x3
  param prm2: I16 default 1
  param prm3: I16 default 1
  param prm4: U16 default 1
  param prm5: U16 default 1 id 0xF
  param prm6: I16 default 1
  param prm7: F64 default 1 id 0x15
  param prm8: I64 default 1 id 0x18
  product record rec0: I8 id 0x0
  product record rec1: I16 array id 0x3
  product record rec2: M.A20 array
  product record rec3: bool id 0x9
  product record rec4: string array
  product record rec5: I32 id 0xF
  product record rec6: F64 array
  product record rec7: U32
  product record rec8: A3
  product record rec9: K.AaA14 id 0x1B
  product record rec10: string size 8
  product record rec11: U16 array
  product record rec12: U64
  product record rec13: K.S13 array id 0x27
  product record rec14: F64 array
  product record rec15: bool
  product record rec16: I16 id 0x30
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8
  internal port ip0(a0: U16, a1: M.E2)
}
}
array A3 = [3] M.S1
type T16 = U8
module M {
port P27(a0: K.S13, a1: M.S1)
}
module M {
instance i57: M.C38 base id 0x100000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i75: C40 base id 0x220000
}
}
module K {
interface If36 {
  output port x1o0: [2] M.BBP29
  output port x1o1: [3] K.P25
  sync input port x1i2: [2] M.P27
  output port x1o3: M.P27
  sync input port x1i4: [1] M.P28
  output port x1o5: M.P27
  guarded input port x1i6: M.BBP29
  sync input port x1i7: M.P28
  guarded input port x1i8: [2] M.N.P26
  sync input port x1i9: [2] M.BBP29
  sync input port x1i10: [3] M.BBP29
  sync input port x1i11: [6] M.BBP29
}
}
module M {
instance i74: M.C39 base id 0x210000
}
module M {
dictionary enum E22: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
instance i50: C40 base id 0x90000
include "inc.fppi"
module K {
instance i52: M.C39 base id 0xB0000
}
