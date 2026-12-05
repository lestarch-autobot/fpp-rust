module M {
struct S3 { f5: [3] U8, f1: U32, f7: S1, f8: I16, f0: F32, f3: S1, f4: U8, f6: M.E2, f2: F32 }
}
module M {
port P15(a0: U32, a1: M.N.A8, a2: K.T4)
}
module M {
state machine AaSM18 {
  action a0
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
  initial enter S0
  state S0 { on s0 do { a0, a0 } enter S1 }
  state S1 { on s5 do { a0, a0 } enter S2 }
  state S2 { on s6 enter S3
    initial enter Sub2
    state Sub2 }
  state S3 { on s4 enter S4
    on s5 enter S4
    on s1 if g0 enter S0 }
  state S4 { on s3 enter S5
    on s6 do { a0 }
    on s2 if g0 do { a0 } enter S3
    on s1 if g0 enter S0
    on s5 do { a0, a0 } enter S2 }
  state S5 { on s5 if g0 enter S5
    on s0 enter S3
    initial enter Sub5
    state Sub5 }
}
}
module M {
module N {
interface If24 {
  output port x5o0: [3] M.P15
  guarded input port x5i1: M.P16
  guarded input port x5i2: M.P15
  sync input port x5i3: M.P15
  output port x5o4: [2] M.P16
  guarded input port x5i5: [2] M.P15
  sync input port x5i6: [6] M.P16
  output port x5o7: [2] M.P16
  output port x5o8: [3] M.P16
  sync input port x5i9: [2] M.P16
  sync input port x5i10: M.P16
  sync input port x5i11: [2] M.P15
  import If21
}
}
}
module M {
active component C25 {
  product get port productGetOut
  telemetry port tlmOut
  text event port textEventOut
  param get port prmGetOut
  param set port prmSetOut
  command recv port cmdIn
  time get port timeGetOut
  command reg port cmdRegOut
  product send port productSendOut
  sync product recv port productRecvIn
  event port eventOut
  command resp port cmdResponseOut
  product request port productRequestOut
  async input port pi0: M.P15
  async input port pi1: [3] M.P16
  output port po2: [2] M.P16
  guarded input port pi3: M.P16
  guarded input port pi4: M.P15
  guarded input port pi5: M.P16
  output port po6: [6] M.P16
  output port po7: M.P15
  sync input port pi8: [2] M.P16
  import M.N.If24
  import K.If23
  telemetry ch0: I64
  telemetry ch1: M.E11 id 0x3
  telemetry ch2: U32
  telemetry ch3: I32 id 0x9 update on change
  telemetry ch4: I8 update on change
  telemetry ch5: M.N.A8 update on change
  event ev0(a0: U16) severity activity high format "e {}"
  event ev1(a0: K.T4) severity activity high id 0x3 format "e {}"
  event ev2() severity warning low format "e"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4(a0: U32) severity warning low format "e {}"
  event ev5(a0: M.A14, a1: M.E11) severity diagnostic id 0xF format "e {} {}"
  guarded command cmd0()
  sync command cmd1()
  async command cmd2(a0: F32, a1: U64)
  guarded command cmd3()
  async command cmd4()
  async command cmd5(a0: M.S9, a1: M.E2)
  param prm0: I32 default 1
  param prm1: U16 default 1
  param prm2: U64 default 1 id 0x6
  param prm3: I64 default 1 id 0x9
  param prm4: I8 default 1 id 0xC
  param prm5: U8 default 1 id 0xF
  product record rec0: M.T10 array
  product record rec1: M.S9 id 0x3
  product record rec2: K.T4
  product record rec3: M.S3 id 0x9
  product record rec4: I8 id 0xC
  product record rec5: M.E11 array
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5
}
}
instance BBi30: C26 base id 0x30000 queue size 10 stack size 1024 priority 5
module M {
instance i33: M.C25 base id 0x60000 queue size 10 stack size 1024 priority 5
}
module K {
instance i37: C26 base id 0xA0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i40: M.C27 base id 0xD0000
}
module M {
instance i56: M.C25 base id 0x1D0000 queue size 10 stack size 1024 priority 5
}
