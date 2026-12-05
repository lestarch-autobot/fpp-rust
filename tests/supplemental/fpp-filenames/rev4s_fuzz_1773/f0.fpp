module M {
type T1 = I32
}
module M {
dictionary enum E5: U8 { K0, K1, K2, K3, K4 }
}
module M {
state machine SM14 {
  action a0
  action a1
  guard g0
  signal s0
  signal s1
  initial enter S0
  choice C0 { if g0 enter S0 else enter S6 }
  state S0 { on s1 do { a1, a1 } enter S1 }
  state S1 { on s1 enter S2 }
  state S2 { on s1 do { a0, a0 } enter S3 }
  state S3 { on s1 enter S4
    on s0 do { a0 }
    initial enter Sub3
    state Sub3 }
  state S4 { on s0 enter S5 }
  state S5 { on s0 enter S6
    on s1 do { a1 } }
  state S6 { on s0 enter S7 }
  state S7 { on s1 enter S8 }
  state S8 { on s0 enter S9
    on s1 enter S1 }
  state S9 { on s1 enter S10 }
  state S10 { on s0 enter S11 }
  state S11 { on s1 do { a1 } enter C0
    on s0 do { a1, a0 } enter C0 }
}
}
module K {
interface If18 {
  output port x2o0: K.BBP10
  guarded input port x2i1: [1] K.BBP10
  sync input port x2i2: [3] K.BBP10
  sync input port x2i3: [6] K.BBP10
  output port x2o4: [1] K.BBP10
  output port x2o5: [2] K.BBP10
  guarded input port x2i6: [3] K.BBP10
  output port x2o7: [6] K.BBP10
  output port x2o8: [6] K.BBP10
  sync input port x2i9: K.BBP10
  sync input port x2i10: [2] K.BBP10
  output port x2o11: [3] K.BBP10
}
}
module K {
interface If19 {
  guarded input port x3i0: [2] K.BBP10
  output port x3o1: K.BBP10
  guarded input port x3i2: K.BBP10
  guarded input port x3i3: K.BBP10
  output port x3o4: [1] K.BBP10
  guarded input port x3i5: [2] K.BBP10
  sync input port x3i6: [2] K.BBP10
  sync input port x3i7: [6] K.BBP10
  output port x3o8: K.BBP10
}
}
module M {
queued component BBC21 {
  text event port textEventOut
  param set port prmSetOut
  product get port productGetOut
  command recv port cmdIn
  command resp port cmdResponseOut
  time get port timeGetOut
  telemetry port tlmOut
  product request port productRequestOut
  product send port productSendOut
  sync product recv port productRecvIn
  event port eventOut
  command reg port cmdRegOut
  param get port prmGetOut
  output port po0: [3] K.BBP10
  output port po1: [3] K.BBP10
  output port po2: [6] K.BBP10
  import K.If18
  async command NOP
  telemetry ch0: F32 id 0x0
  telemetry ch1: U32 id 0x3 update on change
  telemetry ch2: I16 id 0x6
  telemetry ch3: I8 id 0x9 update on change
  telemetry ch4: K.S4 update on change
  telemetry ch5: U16 id 0xF update on change
  telemetry ch6: U32 update on change
  telemetry ch7: M.T8
  telemetry ch8: M.T1 update on change
  telemetry ch9: I8 id 0x1B
  telemetry ch10: U16 update on change
  telemetry ch11: M.E6 id 0x21 update on change
  event ev0() severity warning low id 0x0 format "e"
  event ev1(a0: I32, a1: M.E5) severity activity high format "e {} {}"
  event ev2() severity diagnostic id 0x6 format "e"
  event ev3(a0: E2) severity warning low format "e {}"
  event ev4() severity warning low format "e"
  async command cmd0()
  guarded command cmd1(a0: K.T3)
  async command cmd2(a0: I64)
  guarded command cmd3()
  guarded command cmd4()
  param prm0: U64 default 1 id 0x0
  param prm1: F32 default 1 id 0x3
  param prm2: I8 default 1
  param prm3: F32 default 1 id 0x9
  param prm4: I16 default 1
  param prm5: U8 default 1 id 0xF
  param prm6: I16 default 1 id 0x12
  param prm7: I16 default 1
  param prm8: F32 default 1
  param prm9: U32 default 1
  param prm10: U32 default 1 id 0x1E
  param prm11: U64 default 1 id 0x21
  param prm12: U64 default 1
  param prm13: I16 default 1 id 0x27
  param prm14: U16 default 1
  param prm15: U8 default 1 id 0x2D
  param prm16: I8 default 1
  product record rec0: E2 array
  product record rec1: M.E5 array
  product record rec2: F32
  product record rec3: M.T1
  product record rec4: F64
  product record rec5: K.T3 array
  product record rec6: I8
  product record rec7: U32
  product record rec8: M.T1 array
  product record rec9: M.E6
  product record rec10: U8 id 0x1E
  product record rec11: I32 array id 0x21
  product record rec12: I16
  product record rec13: string array
  product record rec14: E2 array
  product record rec15: I8 array id 0x2D
  product record rec16: M.T1 array
  product record rec17: K.T3 array id 0x33
  product record rec18: I16
  product record rec19: I16 array
  product record rec20: M.E5 array
  product record rec21: F64 id 0x3F
  product record rec22: K.T3 id 0x42
  product record rec23: U8 id 0x45
  product record rec24: U16 id 0x48
  product record rec25: F32 array id 0x4B
  product record rec26: M.E6 array
  product record rec27: M.T8 id 0x51
  product record rec28: I64
  product record rec29: K.S4
  product record rec30: bool
  product record rec31: K.S4
  product record rec32: U32
  product record rec33: M.E5 id 0x63
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5
  product container cont6 id 0x12
  product container cont7
  product container cont8 id 0x18
  product container cont9
  product container cont10 id 0x1E
  product container cont11
  internal port ip0(a0: string size 38, a1: M.T1)
  internal port ip1(a0: E2)
  internal port ip2(a0: F64, a1: K.S4)
  internal port ip3()
  internal port ip4(a0: I32)
  internal port ip5(a0: M.E6, a1: string size 28)
  internal port ip6(a0: I8)
  internal port ip7()
  internal port ip8(a0: M.T1)
}
}
module M {
instance i24: M.BBC21 base id 0x30000 queue size 10
}
module M {
instance i25: M.BBC21 base id 0x40000 queue size 10
}
module K {
instance i32: M.BBC21 base id 0xB0000 queue size 10
}
module M {
module N {
deployment topology Top34 {
  instance i31
  instance M.i27
  instance M.N.i22
  instance M.i28
  instance M.i23
}
}
}
module M {
deployment topology Top37 {
  instance M.i30
  instance M.i25
  instance M.i23
  instance M.i27
  instance K.i32
  instance M.i26
  instance M.i29
  connections G0 {
    K.i32.po0 -> M.i30.x2i6[1]
    M.i25.x2o7 -> M.i25.x2i9
    M.i30.x2o5 -> K.i32.x2i9
    M.i29.x2o11 -> M.i29.x2i1[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.i26.ch1
      M.i30.ch9
    }
  } omit {
    M.i23.ch2
    M.i26.ch3
    M.i25.ch9
    K.i32.ch7
    M.i27.ch8
    M.i29.ch3
    K.i32.ch1
    K.i32.ch2
    M.i30.ch10
    M.i30.ch2
    M.i25.ch3
    K.i32.ch4
    M.i26.ch4
    M.i26.ch7
    M.i29.ch8
    M.i27.ch5
    M.i25.ch6
    M.i27.ch4
    M.i27.ch10
    M.i26.ch0
    M.i27.ch2
    M.i25.ch11
    M.i29.ch0
    K.i32.ch11
    M.i29.ch9
    M.i23.ch9
    M.i27.ch7
    M.i29.ch11
    M.i27.ch9
    M.i23.ch7
    M.i25.ch8
    M.i30.ch0
    M.i23.ch8
    M.i29.ch5
    K.i32.ch5
    M.i23.ch11
    M.i25.ch0
    M.i29.ch4
    M.i30.ch6
    M.i29.ch7
    M.i26.ch8
    M.i29.ch6
    M.i23.ch6
    M.i25.ch7
    M.i27.ch1
    M.i29.ch2
    M.i26.ch5
    M.i23.ch0
    M.i27.ch0
    M.i23.ch10
    M.i30.ch7
    M.i25.ch10
    M.i23.ch5
    M.i30.ch3
    K.i32.ch9
    M.i25.ch1
    M.i30.ch5
    M.i26.ch10
    M.i26.ch9
    K.i32.ch10
    M.i29.ch10
    M.i26.ch11
    M.i26.ch6
    K.i32.ch8
    M.i30.ch11
    M.i29.ch1
    M.i30.ch1
    M.i23.ch1
    M.i23.ch3
    M.i30.ch8
    M.i25.ch4
    M.i23.ch4
    M.i25.ch5
    K.i32.ch0
    M.i26.ch2
    M.i27.ch6
    M.i30.ch4
    M.i27.ch11
    K.i32.ch3
    M.i25.ch2
    M.i27.ch3
    K.i32.ch6
  }
}
}
