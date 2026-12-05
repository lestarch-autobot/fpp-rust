module M {
module N {
dictionary constant c3 = 33
}
}
constant c6 = { m2 = [1,2], m3 = 2.5, m4 = 2.5, m1 = "s", m0 = [1,2] }
module M {
state machine SM17 {
  action a0
  action a1
  action a2
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter C0
  choice C0 { if g0 enter C1 else enter C1 }
  choice C1 { if g0 enter S0 else enter S2 }
  state S0 { on s2 enter S1
    on s0 if g0 do { a2 } enter S1
    on s4 if g0 enter C1
    on s3 do { a2 } enter S3
    on s1 do { a1 } }
  state S1 { on s4 enter S2
    on s3 enter S1 }
  state S2 { on s2 enter S3
    on s1 enter S4
    on s0 if g0 enter S4
    on s3 enter S1
    initial enter Sub2
    state Sub2 }
  state S3 { on s4 enter S4
    on s0 if g0 enter C0
    on s3 enter C1 }
  state S4 { on s0 enter C0
    on s1 do { a1, a1 } enter S3 }
}
}
module M {
interface If19 {

}
}
module M {
active component C25 {
  telemetry port tlmOut
  param set port prmSetOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  product request port productRequestOut
  command recv port cmdIn
  event port eventOut
  product get port productGetOut
  param get port prmGetOut
  time get port timeGetOut
  command resp port cmdResponseOut
  product send port productSendOut
  text event port textEventOut
  async input port pi0: K.P16
  output port po1: [6] K.P16
  output port po2: [3] K.P16
  output port po3: K.P16
  output port po4: [3] K.P16
  guarded input port pi5: K.P16
  output port po6: [2] K.P16
  async input port pi7: [2] K.P16
  guarded input port pi8: [1] K.P16
  telemetry ch0: M.S11
  telemetry ch1: F32 id 0x3 update on change
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1() severity diagnostic format "e"
  event ev2(a0: string, a1: I16) severity diagnostic id 0x6 format "e {} {}"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4() severity warning low id 0xC format "e"
  event ev5(a0: M.A8, a1: U32) severity activity high id 0xF format "e {} {}"
  event ev6(a0: M.N.A4, a1: M.S12) severity activity high format "e {} {}"
  event ev7() severity activity high id 0x15 format "e"
  event ev8() severity warning low format "e"
  event ev9(a0: U32, a1: M.A1) severity warning low format "e {} {}"
  event ev10(a0: I8) severity diagnostic format "e {}"
  event ev11(a0: I64) severity activity high format "e {}"
  async command cmd0(a0: bool, a1: U8)
  async command cmd1(a0: I64, a1: M.N.A4)
  async command cmd2(a0: M.S11, a1: BBS13)
  sync command cmd3()
  guarded command cmd4(a0: F64)
  guarded command cmd5(a0: string, a1: I32)
  guarded command cmd6(a0: AaS7, a1: I64)
  sync command cmd7(a0: M.S12, a1: M.E15)
  guarded command cmd8()
  param prm0: U16 default 1
  product record rec0: M.T5
  product record rec1: M.N.S10 array
  product record rec2: I32 id 0x6
  product record rec3: U16 array
  product record rec4: U32 id 0xC
  product record rec5: M.A1 id 0xF
  product record rec6: M.N.A4 id 0x12
  product record rec7: U8
  product record rec8: BBS13
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7
  product container cont8
  internal port ip0(a0: BBS13)
  internal port ip1(a0: U16, a1: M.N.S10)
  internal port ip2()
  internal port ip3(a0: BBS13)
  internal port ip4(a0: F32)
  internal port ip5()
  internal port ip6(a0: M.A8)
  internal port ip7(a0: U8)
  internal port ip8(a0: U64, a1: M.T5)
  state machine instance smi0: M.SM17
  state machine instance smi1: M.SM17
  state machine instance smi2: M.SM17
  state machine instance smi3: M.SM17
  state machine instance smi4: M.SM17
}
}
module K {
queued component C26 {
  event port eventOut
  product get port productGetOut
  param get port prmGetOut
  command recv port cmdIn
  product send port productSendOut
  sync product recv port productRecvIn
  command resp port cmdResponseOut
  telemetry port tlmOut
  param set port prmSetOut
  command reg port cmdRegOut
  product request port productRequestOut
  time get port timeGetOut
  text event port textEventOut
  sync command cmd4(a0: F32)
  telemetry ch0: I64
  guarded input port pi1: [3] K.P16
  async command cmd3(a0: M.N.A4, a1: U8)
  output port po0: [3] K.P16
  sync command cmd1()
  event ev5() severity activity high format "e"
  import M.If23
  async command NOP
  sync command cmd0(a0: I16, a1: U16)
  state machine instance smi0: M.SM17
  event ev3(a0: I8, a1: M.E9) severity activity high format "e {} {}"
  product container cont0
  event ev4(a0: I8, a1: M.S12) severity warning low format "e {} {}"
  telemetry ch2: BBS13 update on change
  guarded command cmd2()
  import M.If22
  event ev1(a0: F64) severity activity high format "e {}"
  param prm0: I8 default 1
  product record rec0: M.E15
  telemetry ch1: I32
  sync command cmd6()
  event ev2(a0: M.N.S10, a1: M.E15) severity activity high format "e {} {}"
  event ev0(a0: M.A1, a1: M.S12) severity activity high format "e {} {}"
  product container cont1
  product record rec1: M.A8
  async command cmd5()
}
}
module M {
instance i30: K.C26 base id 0x40000 queue size 10
}
module M {
deployment topology Top34 {
  instance M.i30
  instance M.i29
  instance M.i31
  instance M.i28
  instance i27
  telemetry packets PS0 {
    packet Pk0 group 3 {
      M.i30.ch2
    }
    packet Pk1 id 2 group 2 {
      M.i30.ch2
    }
    packet Pk2 group 1 {
      
    }
    packet Pk3 group 2 {
      
    }
    packet Pk4 id 8 group 0 {
      
    }
    packet Pk5 id 10 group 0 {
      
    }
    packet Pk6 id 12 group 3 {
      
    }
    packet Pk7 id 14 group 0 {
      M.i30.ch2
    }
    packet Pk8 id 16 group 0 {
      
    }
    packet Pk9 id 18 group 0 {
      
    }
    packet Pk10 id 20 group 0 {
      
    }
    packet Pk11 id 22 group 3 {
      
    }
    packet Pk12 group 0 {
      
    }
    packet Pk13 id 26 group 1 {
      
    }
    packet Pk14 id 28 group 2 {
      
    }
    packet Pk15 id 30 group 3 {
      
    }
    packet Pk16 group 2 {
      
    }
  } omit {
    i27.ch2
    M.i31.ch2
    M.i28.ch2
    M.i29.ch3
    M.i29.ch2
    M.i31.ch0
    M.i29.ch1
    i27.ch0
    M.i28.ch0
    M.i28.ch1
    M.i31.ch1
    M.i29.ch0
    M.i30.ch1
    i27.ch1
    M.i30.ch0
    i27.ch3
  }
}
}
