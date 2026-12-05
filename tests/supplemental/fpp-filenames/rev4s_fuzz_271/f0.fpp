module M {
array A5 = [c2 + 1] S4
}
module M {
module N {
instance i56: M.C34 base id 0x140000
}
}
instance i45: M.N.C32 base id 0x90000 queue size 10 stack size 1024 priority 5
module M {
instance i67: M.C34 base id 0x1F0000
}
module M {
queued component C35 {
  command reg port cmdRegOut
  time get port timeGetOut
  param get port prmGetOut
  command resp port cmdResponseOut
  product request port productRequestOut
  telemetry port tlmOut
  event port eventOut
  product send port productSendOut
  text event port textEventOut
  product get port productGetOut
  param set port prmSetOut
  sync product recv port productRecvIn
  command recv port cmdIn
  guarded input port pi0: [3] M.N.P24
  async command NOP
  telemetry ch0: U64 id 0x0
  telemetry ch1: M.N.T19 update on change
  telemetry ch2: F32 id 0x6 update on change
  telemetry ch3: bool
  telemetry ch4: I8 id 0xC
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1(a0: M.A9, a1: U16) severity activity high format "e {} {}"
  event ev2(a0: string) severity warning low format "e {}"
  event ev3(a0: S4) severity warning low format "e {}"
  event ev4(a0: K.A18, a1: U64) severity activity high format "e {} {}"
  event ev5(a0: I8) severity activity high format "e {}"
  event ev6(a0: M.E1) severity warning low format "e {}"
  event ev7() severity activity high format "e"
  event ev8(a0: U64) severity warning low id 0x18 format "e {}"
  event ev9(a0: U16) severity activity high format "e {}"
  event ev10(a0: M.S14, a1: F64) severity diagnostic id 0x1E format "e {} {}"
  event ev11(a0: K.A18, a1: M.A9) severity activity high id 0x21 format "e {} {}"
  event ev12(a0: F64) severity diagnostic format "e {}"
  event ev13() severity warning low id 0x27 format "e"
  event ev14() severity activity high id 0x2A format "e"
  event ev15(a0: M.N.S16, a1: U8) severity activity high id 0x2D format "e {} {}"
  event ev16(a0: M.N.S11) severity warning low id 0x30 format "e {}"
  sync command cmd0()
  sync command cmd1(a0: K.A18, a1: M.E13)
  guarded command cmd2(a0: M.S14)
  guarded command cmd3()
  guarded command cmd4(a0: I16)
  sync command cmd5(a0: M.N.T19, a1: M.A9)
  sync command cmd6()
  guarded command cmd7()
  guarded command cmd8()
  sync command cmd9(a0: M.A15, a1: M.S7)
  guarded command cmd10()
  sync command cmd11()
  guarded command cmd12(a0: M.A15, a1: M.S23)
  guarded command cmd13()
  sync command cmd14(a0: M.A8)
  guarded command cmd15()
  guarded command cmd16(a0: F64)
  param prm0: F64 default 1 id 0x0
  param prm1: I16 default 1 id 0x3
  param prm2: F32 default 1 id 0x6
  param prm3: F64 default 1 id 0x9
  param prm4: U16 default 1
  param prm5: F64 default 1
  param prm6: U64 default 1 id 0x12
  param prm7: I32 default 1 id 0x15
  param prm8: F64 default 1 id 0x18
  product record rec0: bool id 0x0
  product record rec1: K.A18 array id 0x3
  product record rec2: M.E13 array
  product record rec3: M.T3 id 0x9
  product record rec4: M.S23 array id 0xC
  product record rec5: M.E1
  product record rec6: M.A8
  product record rec7: U32
  product record rec8: I64 id 0x18
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  internal port ip0(a0: K.T10)
  internal port ip1(a0: K.T10)
  internal port ip2()
  internal port ip3()
  internal port ip4(a0: U32, a1: I64)
  state machine instance smi0: M.AaSM28
  state machine instance smi1: M.SM29
}
}
module M {
array A8 = [c2] I16
}
module M {
instance i57: M.C36 base id 0x150000 queue size 10
}
module M {
instance i52: M.C35 base id 0x100000 queue size 10
}
module M {
instance BBi59: M.C33 base id 0x170000
}
module M {
instance i51: M.C34 base id 0xF0000
}
module M {
instance i39: M.C33 base id 0x30000
}
module M {
instance i64: M.C35 base id 0x1C0000 queue size 10
}
module M {
instance i46: M.C36 base id 0xA0000 queue size 10
}
