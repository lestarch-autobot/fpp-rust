module M {
module N {
queued component C23 {
  command recv port cmdIn
  text event port textEventOut
  time get port timeGetOut
  command reg port cmdRegOut
  param set port prmSetOut
  sync product recv port productRecvIn
  event port eventOut
  param get port prmGetOut
  command resp port cmdResponseOut
  product send port productSendOut
  product request port productRequestOut
  telemetry port tlmOut
  product get port productGetOut
  product container cont2
  sync command cmd9(a0: T2, a1: M.S7)
  event ev0(a0: U64, a1: S9) severity activity high format "e {} {}"
  param prm8: U32 default 1
  param prm4: U32 default 1
  product record rec2: S9
  param prm7: I32 default 1
  async command cmd8(a0: M.T8)
  guarded command cmd4(a0: U16)
  event ev3() severity warning low format "e"
  product record rec1: T2
  async command cmd10(a0: M.T8, a1: S9)
  async command NOP
  param prm5: U8 default 1
  output port po3: [2] M.N.P11
  sync input port pi2: [1] M.P14
  product container cont4
  param prm1: U8 default 1
  param prm2: U32 default 1
  sync command cmd3()
  product container cont3
  sync command cmd0()
  guarded command cmd5(a0: M.T8)
  product container cont1
  sync command cmd1(a0: U64, a1: F32)
  sync input port pi0: M.P14
  sync command cmd7()
  guarded command cmd6()
  product container cont0
  guarded command cmd2()
  event ev2(a0: I16, a1: M.T8) severity warning low format "e {} {}"
  product record rec0: M.T8
  param prm3: I32 default 1
  sync command cmd11()
  event ev1(a0: U8, a1: F32) severity activity high format "e {} {}"
  output port po1: [3] M.P10
  output port po4: [2] M.N.P11
  param prm0: I16 default 1
  param prm6: U32 default 1
}
}
}
module M {
struct S7 { f4: F32, f1: [1] F32, f0: U8, f2: F64, f3: I8 }
}
instance i30: M.N.C28 base id 0x20000
module M {
module N {
state machine SM18 {
  action a0
  action a1
  guard g0
  signal s0
  initial do { a0 } enter C0
  choice C0 { if g0 enter C1 else do { a0 } enter S1 }
  choice C1 { if g0 enter S0 else enter S3 }
  state S0 { on s0 enter S1 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter C0 }
}
}
}
module M {
instance BBi31: M.N.C27 base id 0x30000 queue size 10 stack size 1024 priority 5
}
module K {
constant c6 = 7
}
struct S9 { f0: U8, f3: T2, f1: U8, f4: F32, f2: U32 }
module M {
instance i29: C25 base id 0x10000 queue size 10 stack size 1024 priority 5
}
module K {
topology Top35 {
  instance M.i32
  import M.Top34
  instance M.BBi31
  instance M.i29
  instance M.Aai33
  instance i30
  connections G0 {
    M.BBi31.po1 -> M.BBi31.pi3
    M.i32.po1 -> M.BBi31.pi0
    M.i32.po2[0] -> M.BBi31.pi3
  }
  connections G1 {
    M.i29.po0 -> M.i29.pi4[0]
    M.i32.po3[0] -> M.BBi31.pi8
    M.i29.x0o3 -> i30.pi1[1]
    M.i32.po1 -> M.i29.pi4[0]
    M.i32.po3 -> M.i29.x1i4[0]
  }
}
}
module M {
array A3 = [1] K.AaE1
}
module M {
state machine SM19 {
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  initial enter S0
  state S0 { on s5 enter S1
    on s0 enter S1
    on s3 enter S3 }
  state S1 { on s2 enter S2
    on s4 enter S4
    on s5 if g0 enter S3 }
  state S2 { on s6 enter S3
    on s1 enter S2
    on s2 enter S4
    on s0 enter S3
    on s3 enter S4 }
  state S3 { on s0 enter S4
    on s3 enter S4
    on s2 enter S1
    on s6 if g0 enter S2 }
  state S4 { on s3 enter S3
    on s2 enter S1
    on s5 if g0 enter S3
    on s4 enter S4
    on s6 enter S2 }
}
}
module M {
port P10()
}
module M {
module N {
port P12(a0: U8, a1: K.AaE1, ref a2: M.S7)
}
}
module K {
state machine SM20 {
  action a0
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 enter C1 else enter S0 }
  choice C1 { if g1 do { a0, a0 } enter C2 else enter S1 }
  choice C2 { if g0 enter C3 else enter S2 }
  choice C3 { if g0 enter C4 else do { a0 } enter C4 }
  choice C4 { if g0 do { a0 } enter S0 else enter S3 }
  state S0 { on s4 do { a0, a0 } enter S1
    on s0 do { a0 }
    on s2 do { a0 }
    on s3 enter C0 }
  state S1 { on s4 do { a0 } enter S2 }
  state S2 { on s2 do { a0, a0 } enter S3
    on s0 if g1 do { a0 } enter S2
    on s3 do { a0 }
    on s4 if g0 enter S0 }
  state S3 { on s2 enter S4
    on s3 enter S2
    on s4 enter C0
    on s1 enter C3 }
  state S4 { on s1 enter C0
    on s2 do { a0 } }
}
}
module M {
interface If22 {
  sync input port x1i0: M.P10
  guarded input port x1i1: M.P10
  output port x1o2: [6] M.P14
  output port x1o3: [3] K.P15
  sync input port x1i4: M.N.P12
  output port x1o5: [1] M.P13
  guarded input port x1i6: [3] M.N.P12
  import M.If21
}
}
module M {
module N {
active component C27 {
  text event port textEventOut
  param get port prmGetOut
  time get port timeGetOut
  command recv port cmdIn
  param set port prmSetOut
  sync product recv port productRecvIn
  product send port productSendOut
  product request port productRequestOut
  product get port productGetOut
  event port eventOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  guarded input port pi0: [6] M.P13
  output port po1: [2] M.P14
  async input port pi2: [6] K.P15
  guarded input port pi3: [6] M.P14
  async input port pi4: [2] M.P10
  output port po5: M.P10
  guarded input port pi6: M.P14
  output port po7: [2] M.N.P12
  sync input port pi8: [3] M.N.P12
  telemetry ch0: I32
  telemetry ch1: U64 update on change
  telemetry ch2: I32
  telemetry ch3: K.AaE1 id 0x9 update on change
  telemetry ch4: I8 update on change
  telemetry ch5: I16 id 0xF update on change
  telemetry ch6: K.AaE1 update on change
  telemetry ch7: F64 update on change
  telemetry ch8: T2 id 0x18
  event ev0(a0: I64) severity diagnostic id 0x0 format "e {}"
  sync command cmd0() opcode 0x1
  async command cmd1(a0: T2) opcode 0x4
  async command cmd2(a0: I32, a1: T2)
  guarded command cmd3(a0: M.A3) opcode 0xA
  async command cmd4() opcode 0xD
  param prm0: I64 default 1
  param prm1: U32 default 1
  param prm2: I64 default 1 id 0x6
  product record rec0: U8 id 0x0
  product record rec1: M.T8 id 0x3
  product record rec2: T2 array
  product record rec3: M.T8 id 0x9
  product record rec4: K.AaE1 id 0xC
  product record rec5: T2 id 0xF
  product record rec6: K.AaE1
  product container cont0
  product container cont1
  product container cont2
  product container cont3
  product container cont4 id 0xC
  internal port ip0(a0: M.AaE4)
  internal port ip1()
  internal port ip2(a0: M.T8)
  internal port ip3(a0: U64)
  internal port ip4(a0: I16, a1: M.T8)
}
}
}
module M {
dictionary enum AaE4: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module M {
dictionary type T8 = K.AaE1
}
module M {
interface If21 {
  output port x0o0: [6] K.P15
  guarded input port x0i1: [2] M.N.P12
  output port x0o2: M.P13
  output port x0o3: M.N.P11
  output port x0o4: [6] M.N.P12
  output port x0o5: [6] M.P14
  sync input port x0i6: M.P10
  sync input port x0i7: [3] M.N.P12
  output port x0o8: [6] K.P15
}
}
module M {
instance i32: C26 base id 0x40000
}
module K {
deployment topology Top37 {
  instance M.Aai33
  import K.Top35
  instance M.i32
  instance M.BBi31
  import M.Top34
  instance i30
  instance M.i29
  import M.N.AaTop36
}
}
type T2 = I64
