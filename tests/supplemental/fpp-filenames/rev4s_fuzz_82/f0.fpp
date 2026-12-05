struct BBS4 { f0: U64 }
module M {
dictionary type BBT5 = A3
}
module K {
dictionary constant c9 = 3
}
module M {
module N {
struct S11 { f1: [2] U16, f2: F64, f3: [2] string size 7, f4: U64, f0: [1] BBS4 }
}
}
module M {
type T17 = M.T13
}
module M {
module N {
active component C22 {
  event port eventOut
  product send port productSendOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  product request port productRequestOut
  telemetry port tlmOut
  product get port productGetOut
  param get port prmGetOut
  time get port timeGetOut
  text event port textEventOut
  param set port prmSetOut
  command recv port cmdIn
  command resp port cmdResponseOut
  product record rec2: U16 array
  product container cont8
  telemetry ch4: U16
  async input port pi6: [2] K.P19
  internal port ip6()
  internal port ip5()
  internal port ip4()
  telemetry ch3: K.S12
  param prm2: F32 default 1
  output port po10: [2] K.P20
  product container cont9
  telemetry ch1: I8 update on change
  product container cont3
  sync input port pi11: [2] K.P19
  output port po2: K.P20
  product container cont1
  async input port pi9: [2] K.P20
  param prm5: I8 default 1
  product record rec0: F32
  product record rec4: M.E15
  sync input port pi7: [3] K.P20
  internal port ip2(a0: K.S12, a1: K.S12)
  internal port ip1(a0: I32)
  event ev0(a0: U16) severity diagnostic format "e {}"
  event ev4(a0: F32) severity warning low format "e {}"
  guarded command cmd2(a0: F64)
  product container cont11
  product container cont5
  product container cont4
  event ev3(a0: F64) severity diagnostic format "e {}"
  param prm4: F64 default 1
  telemetry ch2: M.AaS16
  guarded command cmd1(a0: M.S1)
  event ev1() severity activity high format "e"
  async input port pi8: [2] K.P20
  product record rec3: M.AaS16 array
  internal port ip8()
  internal port ip3(a0: K.S12)
  telemetry ch0: U32 update on change
  event ev2(a0: U8) severity activity high format "e {}"
  internal port ip7()
  guarded command cmd0(a0: U64, a1: I32)
  output port po4: [6] K.P20
  product container cont6
  output port po0: [6] K.P20
  product container cont0
  output port po3: [6] K.P20
  product container cont2
  guarded input port pi5: [3] K.P19
  param prm0: F64 default 1
  product container cont7
  param prm1: U64 default 1
  internal port ip0()
  param prm3: U32 default 1
  product container cont10
  product record rec5: bool
  output port po1: [6] K.P20
  product record rec1: BBS4
}
}
}
module M {
queued component C24 {
  command reg port cmdRegOut
  product get port productGetOut
  command resp port cmdResponseOut
  text event port textEventOut
  param set port prmSetOut
  time get port timeGetOut
  command recv port cmdIn
  event port eventOut
  sync product recv port productRecvIn
  param get port prmGetOut
  product request port productRequestOut
  product send port productSendOut
  telemetry port tlmOut
  async input port pi0: [2] K.P19
  guarded input port pi1: K.P19
  output port po2: [6] K.P20
  output port po3: [3] K.P19
  output port po4: K.P19
  telemetry ch0: I32
  telemetry ch1: I64 update on change
  telemetry ch2: I32 id 0x6 update on change
  telemetry ch3: BBS4 update on change
  event ev0() severity diagnostic format "e"
  event ev1(a0: U32) severity activity high id 0x3 format "e {}"
  event ev2(a0: F64) severity diagnostic id 0x6 format "e {}"
  event ev3() severity activity high id 0x9 format "e"
  event ev4(a0: F64) severity activity high format "e {}"
  event ev5() severity warning low format "e"
  event ev6() severity warning low id 0x12 format "e"
  async command cmd0()
  sync command cmd1(a0: M.T14)
  async command cmd2()
  param prm0: I32 default 1
  param prm1: I16 default 1 id 0x3
  param prm2: F64 default 1 id 0x6
  param prm3: F64 default 1
  product record rec0: M.S6 id 0x0
  product record rec1: M.E15 id 0x3
  product record rec2: I32 array id 0x6
  product record rec3: U32 id 0x9
  product record rec4: M.S6 id 0xC
  product record rec5: F64 id 0xF
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
}
}
instance Aai30: M.C23 base id 0x40000
module M {
instance i31: C26 base id 0x50000 queue size 10 stack size 1024 priority 5
}
instance i34: M.C25 base id 0x80000 queue size 10
module M {
instance BBi36: C26 base id 0xA0000 queue size 10 stack size 1024 priority 5
}
module M {
instance Aai38: C26 base id 0xC0000 queue size 10 stack size 1024 priority 5
}
