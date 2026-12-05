module M {
enum E1: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 }
}
module M {
dictionary type BBT3 = AaS2
}
module M {
constant c12 = "x"
}
module M {
port P22()
}
module M {
state machine SM26 {
  action a0
  action a1
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter C0
  choice C0 { if g0 enter C1 else do { a1, a1 } enter S4 }
  choice C1 { if g0 enter C2 else enter S0 }
  choice C2 { if g1 enter C3 else enter C5 }
  choice C3 { if g1 enter C4 else do { a0, a0 } enter S3 }
  choice C4 { if g1 enter C5 else enter S0 }
  choice C5 { if g0 enter S0 else enter S1 }
  state S0 { on s4 enter S1
    on s3 enter C3 }
  state S1 { on s0 enter S2
    on s3 enter C5
    on s4 enter C5
    on s2 do { a1 }
    on s1 do { a1 } }
  state S2 { on s3 enter S3
    on s0 enter S4
    on s4 enter C4
    on s1 enter S4
    initial enter Sub2
    state Sub2 }
  state S3 { on s0 enter S4
    on s1 enter S2
    on s3 enter C1
    on s4 if g0 enter C4
    on s2 enter C0 }
  state S4 { on s2 do { a0 } enter C0 }
}
}
module M {
interface If27 {
  guarded input port x0i0: [3] M.P21
}
}
module M {
queued component C34 {
  product get port productGetOut
  command resp port cmdResponseOut
  product request port productRequestOut
  param set port prmSetOut
  sync product recv port productRecvIn
  command recv port cmdIn
  product send port productSendOut
  param get port prmGetOut
  event port eventOut
  telemetry port tlmOut
  time get port timeGetOut
  command reg port cmdRegOut
  text event port textEventOut
  sync input port pi0: [2] M.P21
  async input port pi1: [3] M.P21
  output port po2: M.P21
  guarded input port pi3: [3] M.P21
  output port po4: [3] M.P20
  output port po5: M.P25
  async input port pi6: M.P20
  output port po7: [3] M.P23
  sync input port pi8: M.P25
  telemetry ch0: U64 id 0x0
  telemetry ch1: U64 id 0x3 update on change
  telemetry ch2: I64 update on change
  telemetry ch3: I8 update on change
  telemetry ch4: F32
  telemetry ch5: M.S19 id 0xF update on change
  telemetry ch6: AaS9 update on change
  telemetry ch7: I8 id 0x15 update on change
  telemetry ch8: U16 update on change
  telemetry ch9: U8
  telemetry ch10: I16 id 0x1E update on change
  telemetry ch11: M.E13 id 0x21
  telemetry ch12: M.A10 update on change
  telemetry ch13: U64
  telemetry ch14: F64 update on change
  telemetry ch15: F32 id 0x2D
  telemetry ch16: I32 update on change
  telemetry ch17: U64 id 0x33 update on change
  telemetry ch18: AaS9 id 0x36 update on change
  telemetry ch19: I32
  telemetry ch20: M.E1
  telemetry ch21: U32 id 0x3F
  telemetry ch22: U64 update on change
  telemetry ch23: F32 id 0x45 update on change
  telemetry ch24: S7 id 0x48
  telemetry ch25: F64 id 0x4B
  telemetry ch26: M.A10 update on change
  telemetry ch27: I32 id 0x51
  telemetry ch28: M.A10
  telemetry ch29: AaS2
  telemetry ch30: AaS9 id 0x5A
  telemetry ch31: U32 id 0x5D
  telemetry ch32: M.E1 update on change
  telemetry ch33: M.N.S15
  event ev0() severity activity high format "e"
  event ev1(a0: I32) severity activity high id 0x3 format "e {}"
  event ev2(a0: I8) severity warning low id 0x6 format "e {}"
  event ev3(a0: I64) severity warning low id 0x9 format "e {}"
  event ev4(a0: U64) severity diagnostic id 0xC format "e {}"
  guarded command cmd0(a0: U64)
  sync command cmd1(a0: U8, a1: string)
  guarded command cmd2(a0: K.E4)
  async command cmd3(a0: M.E13)
  async command cmd4(a0: U8)
  guarded command cmd5(a0: AaS2)
  async command cmd6()
  async command cmd7(a0: F32)
  guarded command cmd8(a0: I32, a1: M.S19)
  sync command cmd9()
  async command cmd10()
  sync command cmd11(a0: AaS2)
  guarded command cmd12(a0: U64)
  guarded command cmd13(a0: I8, a1: U64)
  guarded command cmd14(a0: F64)
  async command cmd15(a0: U8)
  sync command cmd16()
  async command cmd17(a0: F32, a1: M.E13)
  guarded command cmd18(a0: bool, a1: M.A10)
  async command cmd19(a0: AaS2, a1: U64)
  sync command cmd20(a0: M.E5, a1: F32)
  async command cmd21(a0: U32, a1: AaS9)
  guarded command cmd22()
  guarded command cmd23()
  guarded command cmd24()
  sync command cmd25(a0: M.S19, a1: AaS9)
  sync command cmd26(a0: K.E4)
  sync command cmd27()
  guarded command cmd28(a0: string size 11, a1: U64)
  async command cmd29(a0: M.E13)
  async command cmd30(a0: M.N.S15)
  sync command cmd31(a0: F32)
  guarded command cmd32()
  param prm0: U8 default 1 id 0x0
  param prm1: U32 default 1 id 0x3
  param prm2: I64 default 1
  param prm3: I16 default 1 id 0x9
  param prm4: U32 default 1
  product record rec0: I32 id 0x0
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4
  internal port ip0()
  internal port ip1(a0: M.BBT3, a1: U16)
  internal port ip2(a0: F64)
  internal port ip3()
  internal port ip4(a0: U16, a1: I8)
  internal port ip5(a0: M.E5, a1: M.S19)
  internal port ip6()
  internal port ip7()
  internal port ip8(a0: M.E1)
}
}
module M {
instance Aai37: M.C30 base id 0x30000 queue size 10
}
module M {
instance i38: M.C31 base id 0x40000 queue size 10 stack size 1024 priority 5
}
