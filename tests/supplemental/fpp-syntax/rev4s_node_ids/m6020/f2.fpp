module M {
dictionary struct BBS1 { f6: U16, f9: I64, f7: U32, f10: I64, f3: I32, f0: F32, f5: F64, f2: U8, f11: I16, f4: I64, f8: I32, f1: U8 }
}
module M {
module N {
dictionary struct S3 { f4: bool, f3: U64, f5: I64, f0: I64, f1: [2] F32, f2: I32 }
}
}
module M {
constant BBc5 = [0]
}
module M {
array A6 = [4] M.A4
}
module M {
dictionary array BBA8 = [5] U8
}
module M {
port P11(a0: U32)
}
module M {
port P12(ref a0: M.BBA8)
}
module M {
state machine SM13 {
  action a0
  action a1
  action a2
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  initial enter S0
  state S0 { on s2 enter S1 }
  state S1 { on s1 enter S2 }
  state S2 { on s5 enter S3 }
  state S3 { on s1 enter S4
    on s3 do { a2, a2 } enter S3
    on s6 enter S6
    on s5 enter S6
    on s0 if g0 do { a2, a0 } enter S5
    on s4 if g1 enter S3 }
  state S4 { on s6 enter S5
    on s4 enter S6
    on s3 if g0 enter S0 }
  state S5 { on s6 enter S6
    on s2 do { a1, a1 } enter S5
    on s5 enter S7
    on s1 if g0 enter S3
    on s4 do { a2 }
    on s0 do { a2 } enter S1
    initial enter Sub5
    state Sub5 }
  state S6 { on s6 enter S7 }
  state S7 { on s4 enter S8
    on s3 if g1 do { a2, a1 } enter S5
    on s6 enter S3
    on s2 if g1 enter S4
    on s1 do { a1, a1 } enter S2
    on s0 enter S0 }
  state S8
}
}
module K {
active component C17 {
  telemetry port tlmOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  event port eventOut
  param get port prmGetOut
  product get port productGetOut
  param set port prmSetOut
  text event port textEventOut
  time get port timeGetOut
  command recv port cmdIn
  product send port productSendOut
  command resp port cmdResponseOut
  product request port productRequestOut
  output port po0: [3] M.P12
  output port po1: M.P10
  output port po2: M.P10
  guarded input port pi3: [3] M.P11
  output port po4: [2] M.P10
  sync input port pi5: [3] M.P11
  async command NOP
  telemetry ch0: F64
  telemetry ch1: U16 id 0x3
  event ev0(a0: M.A4) severity activity high id 0x0 format "e {}"
  event ev1(a0: M.N.S3) severity activity high format "e {}"
  event ev2() severity diagnostic format "e"
  event ev3(a0: M.A6, a1: I64) severity warning low id 0x9 format "e {} {}"
  event ev4(a0: M.BBS1) severity diagnostic format "e {}"
  event ev5(a0: M.BBA8, a1: U64) severity activity high id 0xF format "e {} {}"
  guarded command cmd0(a0: M.BBS1)
  sync command cmd1(a0: I32, a1: M.N.S3)
  async command cmd2(a0: M.BBS1, a1: I32)
  sync command cmd3(a0: I64)
  sync command cmd4()
  sync command cmd5(a0: I8, a1: M.N.S3)
  param prm0: I8 default 1
  param prm1: I64 default 1 id 0x3
  param prm2: U8 default 1 id 0x6
  param prm3: I16 default 1 id 0x9
  param prm4: U8 default 1 id 0xC
  product record rec0: M.A4
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  state machine instance smi0: M.SM13
  state machine instance smi1: M.SM13
}
}
module M {
module N {
deployment topology Top24 {
  instance M.N.i22
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  telemetry connections instance Fx.tlmDb { M.N.i22 }
  connections G0 {

  }
  connections G1 {

  }
  connections G2 {

  }
  connections G3 {

  }
  connections G4 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.N.i22.ch2
      M.N.i22.ch0
    }
    packet Pk1 id 2 group 3 {
      M.N.i22.ch3
    }
  } omit {
    M.N.i22.ch4
    M.N.i22.ch8
    M.N.i22.ch1
    M.N.i22.ch5
    M.N.i22.ch6
    M.N.i22.ch7
  }
}
}
}
