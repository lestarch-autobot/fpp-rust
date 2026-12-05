dictionary struct S1 { f4: I8, f0: I8, f3: U8, f2: I16, f5: I64, f1: I32 } default { f2 = 3, f3 = 3, f0 = 1, f4 = 3, f1 = 4 }
module M {
dictionary type T2 = I16
}
module M {
dictionary array A3 = [7] M.T2
}
module K {
dictionary enum E4 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
dictionary enum E6 { K0, K1, K2, K3, K4, K5 }
}
dictionary type T8 = I32
module M {
module N {
struct S9 { f5: F32, f3: U32, f1: I64, f2: I16, f0: I32, f4: [2] S1 }
}
}
module M {
constant Aac10 = K.E4.K1
}
dictionary enum E11: I32 { K0, K1, K2, K3, K4, K5 }
module M {
enum E12: U8 { K0, K1, K2, K3 }
}
module M {
constant c13 = 6
}
module M {
constant c14 = M.c13 + 1
}
module K {
struct S15 { f1: M.N.A5, f2: M.N.S9, f0: U16 }
}
module K {
dictionary constant c16 = M.c13
}
module M {
constant c18 = K.E4.K5
}
module M {
module N {
array A21 = [M.c17 * 2] U16
}
}
module M {
constant c22 = [0, 1, 2, 3, 4]
}
type T24 = M.N.A5
module M {
module N {
port P25()
}
}
port P26(ref a0: M.S20, a1: T8)
state machine SM28 {
  action a0
  action a1
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  initial enter S0
  choice C0 { if g0 do { a1 } enter S0 else enter S8 }
  state S0 { on s2 do { a0, a0 } enter S1 }
  state S1 { on s5 enter S2
    on s3 enter S5
    on s0 if g0 do { a0, a0 } enter S20
    on s2 enter S20 }
  state S2 { on s0 enter S3
    on s4 enter S30
    on s2 if g0 enter S3
    on s1 if g0 enter C0
    on s5 do { a0 }
    on s3 enter C0 }
  state S3 { on s5 enter S4
    on s3 if g0 enter C0
    on s2 if g0 do { a1, a1 } enter S27
    on s1 do { a1 }
    on s4 do { a0 } }
  state S4 { on s0 do { a0, a1 } enter S5
    on s1 do { a1, a0 } enter C0
    on s2 if g0 do { a1 } enter S4 }
  state S5 { on s3 enter S6 }
  state S6 { on s2 do { a1 } enter S7
    on s0 do { a0, a1 } enter C0
    on s1 do { a1 }
    on s3 do { a0, a1 } enter S0
    on s5 if g0 enter C0 }
  state S7 { on s1 do { a0 } enter S8 }
  state S8 { on s4 enter S9 }
  state S9 { on s3 enter S10
    on s0 enter C0
    on s1 if g0 enter S5
    on s2 enter S32
    on s4 if g0 enter S15
    on s5 do { a0 } enter S2 }
  state S10 { on s2 enter S11
    on s1 do { a1 }
    on s4 do { a1 }
    on s3 do { a1 } }
  state S11 { on s1 enter S12
    on s3 do { a0, a1 } enter S25
    on s2 do { a0 } enter C0
    on s5 enter S8
    on s0 enter C0
    on s4 enter S21 }
  state S12 { on s2 enter S13
    on s3 enter C0 }
  state S13 { on s5 enter S14
    on s1 enter C0
    on s3 enter C0
    initial enter Sub13
    state Sub13 }
  state S14 { on s0 enter S15
    on s1 if g0 enter S18
    on s5 enter S22
    on s2 do { a1 } enter S1
    on s4 enter S18 }
  state S15 { on s3 enter S16
    on s0 do { a0 }
    on s1 enter C0
    on s2 enter C0
    on s5 if g0 do { a0 } enter S28
    on s4 enter S28 }
  state S16 { on s1 enter S17
    on s3 enter S0
    on s0 enter C0 }
  state S17 { on s1 enter S18
    on s5 if g0 do { a1, a1 } enter C0
    on s3 if g0 enter S17
    on s4 enter S8
    on s0 if g0 enter S2
    initial enter Sub17
    state Sub17 }
  state S18 { on s3 enter S19 }
  state S19 { on s1 enter S20
    on s2 if g0 enter C0 }
  state S20 { on s5 enter S21 }
  state S21 { on s2 enter S22
    on s0 if g0 enter C0
    on s1 do { a1 } enter C0
    on s3 enter C0
    on s4 if g0 enter S30
    on s5 enter S17 }
  state S22 { on s4 do { a0 } enter S23
    on s2 do { a1, a1 } enter S5
    on s5 do { a1 }
    on s3 do { a0 }
    on s1 enter C0 }
  state S23 { on s3 enter S24
    on s4 do { a1 } }
  state S24 { on s1 enter S25
    on s2 do { a1 } enter S20
    on s0 do { a0 } }
  state S25 { on s5 enter S26 }
  state S26 { on s1 enter S27
    on s4 enter C0
    on s5 enter S18 }
  state S27 { on s2 enter S28
    on s3 do { a0 } }
  state S28 { on s1 enter S29
    on s4 do { a1 }
    on s2 if g0 enter C0
    on s3 if g0 do { a0 } enter S25 }
  state S29 { on s3 do { a1 } enter S30 }
  state S30 { on s4 do { a1, a1 } enter S31 }
  state S31 { on s2 enter S32
    on s5 enter S25
    on s3 if g0 enter C0
    on s0 do { a0 } enter C0
    on s1 if g0 enter S10 }
  state S32 { on s3 enter C0
    on s4 if g0 do { a1, a1 } enter S6 }
}
module M {
state machine SM29 {
  action a0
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
  initial do { a0 } enter S0
  state S0 { on s4 do { a0, a0 } enter S1
    on s13 enter S8
    on s14 if g0 do { a0, a0 } enter S0 }
  state S1 { on s14 enter S2 }
  state S2 { on s2 enter S3
    on s7 if g1 enter S5
    on s3 enter S5 }
  state S3 { on s7 enter S4
    on s10 do { a0 }
    on s6 enter S2
    on s9 enter S3
    on s2 if g0 enter S5
    initial enter Sub3
    state Sub3 }
  state S4 { on s12 enter S5 }
  state S5 { on s12 enter S6
    on s6 enter S5
    on s5 if g0 do { a0, a0 } enter S2
    on s0 if g1 do { a0 } enter S3 }
  state S6 { on s0 enter S7
    initial enter Sub6
    state Sub6 }
  state S7 { on s6 do { a0 } enter S8
    on s8 enter S1
    on s3 do { a0 } enter S7
    on s14 enter S5 }
  state S8 { on s9 do { a0 } }
}
}
module M {
module N {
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
  initial do { a1 } enter S0
  state S0 { on s4 enter S1
    on s1 do { a0 }
    on s2 if g0 enter S2
    on s0 do { a1 }
    on s5 do { a1 } }
  state S1 { on s0 enter S2 }
  state S2 { on s0 do { a0 } enter S3
    on s2 do { a0 }
    on s4 if g0 enter S4
    on s1 enter S1 }
  state S3 { on s0 enter S4
    on s3 if g0 enter S6 }
  state S4 { on s0 do { a0 } enter S5
    on s2 enter S0
    on s4 enter S3 }
  state S5 { on s1 enter S6
    on s0 do { a1 }
    on s4 enter S6
    on s2 if g0 do { a0, a1 } enter S2 }
  state S6 { on s1 if g0 enter S0
    on s3 do { a1 }
    on s2 if g0 enter S4
    initial enter Sub6
    state Sub6 }
}
}
}
module M {
active component C34 {
  text event port textEventOut
  product request port productRequestOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  command recv port cmdIn
  param get port prmGetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  product get port productGetOut
  product send port productSendOut
  time get port timeGetOut
  event port eventOut
  param set port prmSetOut
  product container cont31
  product container cont23
  state machine instance smi7: K.SM27
  param prm0: I32 default 1
  state machine instance smi8: M.SM30
  telemetry ch10: F32
  param prm2: I8 default 1
  product container cont4
  product container cont24
  guarded command cmd8(a0: I32)
  output port po2: [6] P26
  telemetry ch0: U64
  event ev4() severity warning low format "e"
  product container cont7
  state machine instance smi2: M.SM30
  product container cont20
  telemetry ch2: U16 update on change
  product container cont14
  state machine instance smi6: M.SM30
  product container cont0
  sync command cmd7()
  telemetry ch11: M.E12
  guarded command cmd0(a0: K.S19)
  async command cmd4()
  product container cont17
  product container cont26
  state machine instance smi1: M.N.SM31
  output port po5: [2] M.N.P25
  event ev3(a0: K.S19, a1: bool) severity warning low format "e {} {}"
  telemetry ch7: T8 update on change
  sync input port pi0: [3] P26
  product container cont8
  param prm3: U64 default 1
  product container cont3
  guarded input port pi4: [2] P26
  telemetry ch1: U32
  product container cont27
  product container cont2
  guarded command cmd3(a0: M.N.S7, a1: U32)
  product container cont12
  product container cont25
  product record rec0: S1
  event ev0(a0: F64) severity warning low format "e {}"
  state machine instance smi4: SM28
  product container cont29
  product container cont21
  telemetry ch3: I32 update on change
  sync command cmd2()
  product container cont5
  telemetry ch4: U8 update on change
  product container cont11
  param prm1: U16 default 1
  state machine instance smi5: M.SM29
  param prm4: I64 default 1
  product container cont19
  async input port pi3: [6] M.N.P25
  output port po1: M.N.P25
  telemetry ch5: I32
  telemetry ch6: F32
  product container cont13
  product container cont22
  guarded command cmd6()
  telemetry ch8: U16 update on change
  guarded command cmd1(a0: K.S19, a1: F32)
  event ev2(a0: T8, a1: K.S19) severity warning low format "e {} {}"
  product container cont15
  product container cont16
  event ev1() severity activity high format "e"
  product container cont9
  param prm5: U16 default 1
  state machine instance smi0: M.SM30
  product container cont30
  guarded command cmd5(a0: M.N.A5, a1: U16)
  product container cont18
  product container cont10
  event ev5(a0: U64) severity diagnostic format "e {}"
  state machine instance smi3: K.SM27
  product container cont32
  telemetry ch9: U64
  product container cont1
  product container cont6
  product container cont28
  product record rec1: F32
}
}
module M {
queued component BBC36 {
  product get port productGetOut
  time get port timeGetOut
  param set port prmSetOut
  command recv port cmdIn
  param get port prmGetOut
  sync product recv port productRecvIn
  text event port textEventOut
  command reg port cmdRegOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  product request port productRequestOut
  event port eventOut
  product send port productSendOut
  output port po0: P26
  sync input port pi1: [2] M.N.P25
  output port po2: M.N.P25
  output port po3: [3] M.N.P25
  output port po4: P26
  sync input port pi5: [6] M.N.P25
  sync input port pi6: M.N.P25
  output port po7: [6] M.N.P25
  output port po8: M.N.P25
  import M.If32
  async command NOP
  telemetry ch0: M.N.A21 update on change
  telemetry ch1: U8 id 0x3
  telemetry ch2: I8 id 0x6 update on change
  telemetry ch3: U8 id 0x9
  telemetry ch4: F64 update on change
  event ev0() severity activity high format "e"
  event ev1(a0: M.N.S7, a1: I64) severity warning low id 0x3 format "e {} {}"
  event ev2(a0: T8, a1: I16) severity activity high id 0x6 format "e {} {}"
  event ev3() severity activity high id 0x9 format "e"
  event ev4() severity activity high format "e"
  event ev5(a0: F64, a1: M.N.A21) severity warning low format "e {} {}"
  guarded command cmd0(a0: M.E12, a1: E11)
  guarded command cmd1(a0: E11)
  async command cmd2()
  async command cmd3(a0: T24, a1: I32)
  guarded command cmd4(a0: K.E4)
  param prm0: I32 default 1
  param prm1: F32 default 1 id 0x3
  param prm2: U32 default 1 id 0x6
  param prm3: F32 default 1
  param prm4: U32 default 1 id 0xC
  param prm5: I64 default 1 id 0xF
  param prm6: I16 default 1
  param prm7: F32 default 1
  param prm8: F32 default 1
  product record rec0: I8
  product record rec1: I8 id 0x3
  product record rec2: M.S20 array
  product container cont0
  product container cont1 id 0x3
  product container cont2
  state machine instance smi0: SM28
  state machine instance smi1: K.SM27
  state machine instance smi2: M.N.SM31
  state machine instance smi3: M.N.SM31
  state machine instance smi4: M.SM29
  match po0 with x0i2
  match po7 with x0i4
  match po8 with x0i2
  match x0o1 with x0i2
  match x0o5 with pi5
  match x0o6 with pi6
}
}
module M {
instance i38: M.C35 base id 0x10000
}
module M {
module N {
instance i40: M.C34 base id 0x30000 queue size 10 stack size 1024 priority 5
}
}
module M {
module N {
instance Aai41: M.BBC36 base id 0x40000 queue size 10
}
}
module M {
instance i42: M.N.AaC37 base id 0x50000 queue size 10
}
module M {
instance i44: M.C34 base id 0x70000 queue size 10 stack size 1024 priority 5
}
module M {
instance i45: C33 base id 0x80000 queue size 10 stack size 1024 priority 5
}
module M {
instance BBi46: C33 base id 0x90000 queue size 10 stack size 1024 priority 5
}
module K {
instance i47: M.C35 base id 0xA0000
}
module M {
instance i48: M.BBC36 base id 0xB0000 queue size 10
}
instance i49: M.C34 base id 0xC0000 queue size 10 stack size 1024 priority 5
module K {
instance i50: M.N.AaC37 base id 0xD0000 queue size 10
}
module K {
instance i51: M.BBC36 base id 0xE0000 queue size 10
}
module M {
module N {
instance i52: M.N.AaC37 base id 0xF0000 queue size 10
}
}
module K {
instance i57: M.C34 base id 0x140000 queue size 10 stack size 1024 priority 5
}
instance i59: M.C35 base id 0x160000
instance BBi61: M.C34 base id 0x180000 queue size 10 stack size 1024 priority 5
module M {
module N {
instance i63: M.N.AaC37 base id 0x1A0000 queue size 10
}
}
module M {
instance i64: M.C35 base id 0x1B0000
}
module M {
instance BBi65: C33 base id 0x1C0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i66: C33 base id 0x1D0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i67: M.C35 base id 0x1E0000
}
module M {
instance i68: M.BBC36 base id 0x1F0000 queue size 10
}
module M {
instance i69: M.N.AaC37 base id 0x200000 queue size 10
}
module M {
module N {
deployment topology BBTop72 {
  instance M.i38
  instance K.i50
  instance M.i67
  instance M.i44
  instance M.i53
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb { K.i50, M.i53, M.i44, M.i67, M.i38 }
  text event connections instance Fx.txtLog { M.i44, M.i53, M.i38, M.i67, K.i50 }
  command connections instance Fx.cmdDisp
  telemetry connections instance Fx.tlmDb
  connections G0 {
    K.i50.po1[0] -> M.i67.pi1[3]
    M.i38.po8 -> M.i53.pi5
    M.i38.po0 -> M.i38.pi2
    M.i38.po6 -> M.i53.pi6
    M.i53.po2[0] -> M.i53.pi6[0]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      M.i38.ch1
    }
    packet Pk1 group 3 {
      M.i67.ch1
    }
    packet Pk2 group 0 {
      M.i44.ch11
    }
    packet Pk3 group 0 {
      M.i53.ch4
    }
    packet Pk4 id 8 group 2 {
      M.i38.ch0
    }
    packet Pk5 group 2 {
      M.i44.ch5
    }
    packet Pk6 group 0 {
      K.i50.ch0
    }
    packet Pk7 id 14 group 2 {
      
    }
    packet Pk8 group 1 {
      
    }
    packet Pk9 id 18 group 3 {
      
    }
    packet Pk10 group 2 {
      
    }
    packet Pk11 group 2 {
      
    }
    packet Pk12 group 3 {
      
    }
    packet Pk13 group 0 {
      M.i67.ch1
    }
    packet Pk14 id 28 group 2 {
      
    }
    packet Pk15 group 3 {
      
    }
    packet Pk16 id 32 group 1 {
      
    }
    packet Pk17 id 34 group 3 {
      
    }
    packet Pk18 group 0 {
      
    }
    packet Pk19 group 0 {
      
    }
    packet Pk20 group 3 {
      K.i50.ch0
    }
    packet Pk21 id 42 group 1 {
      
    }
    packet Pk22 group 1 {
      
    }
    packet Pk23 group 0 {
      
    }
    packet Pk24 id 48 group 2 {
      M.i44.ch5
    }
    packet Pk25 id 50 group 2 {
      
    }
    packet Pk26 group 0 {
      
    }
    packet Pk27 group 2 {
      
    }
    packet Pk28 group 1 {
      
    }
    packet Pk29 id 58 group 1 {
      
    }
    packet Pk30 id 60 group 3 {
      
    }
    packet Pk31 group 3 {
      M.i38.ch1
    }
    packet Pk32 group 3 {
      
    }
  } omit {
    M.i44.ch4
    K.i50.ch2
    K.i50.ch3
    M.i44.ch9
    M.i44.ch6
    M.i44.ch0
    M.i44.ch2
    K.i50.ch5
    M.i44.ch1
    K.i50.ch4
    M.i53.ch3
    K.i50.ch1
    M.i53.ch2
    M.i67.ch0
    M.i44.ch7
    M.i44.ch8
    M.i53.ch1
    M.i44.ch3
    M.i53.ch0
    M.i44.ch10
  }
}
}
}
