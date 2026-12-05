module K {
struct S1 { f2: F32, f1: I16, f3: string, f4: U16, f5: string size 7, f0: string size 15 }
}
module M {
dictionary constant c12 = M.c6 * 2
}
module K {
state machine SM17 {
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
  signal s9
  signal s10
  signal s11
  initial enter S0
  choice C0 { if g0 enter C1 else enter C1 }
  choice C1 { if g0 do { a0, a0 } enter C2 else enter C5 }
  choice C2 { if g0 do { a0, a0 } enter C3 else do { a0 } enter C3 }
  choice C3 { if g0 enter C4 else enter C5 }
  choice C4 { if g0 do { a0, a0 } enter C5 else enter C5 }
  choice C5 { if g0 enter S0 else do { a0, a0 } enter S8 }
  state S0 { on s0 enter S1 }
  state S1 { on s10 enter S2
    on s9 enter S0 }
  state S2 { on s0 enter S3
    on s5 do { a0 }
    on s10 enter S6
    on s3 if g0 enter S7
    initial enter Sub2
    state Sub2 }
  state S3 { on s9 enter S4
    on s3 do { a0 } enter S2
    on s0 do { a0 } }
  state S4 { on s11 do { a0 } enter S5 }
  state S5 { on s8 enter S6
    on s4 if g0 enter C1 }
  state S6 { on s0 enter S7 }
  state S7 { on s10 enter S8 }
  state S8 { on s11 do { a0, a0 } enter C0
    on s10 if g0 enter S0
    on s9 do { a0 } enter C3
    on s6 do { a0 }
    on s4 do { a0 }
    on s5 enter S3 }
}
}
module M {
interface If22 {
  guarded input port x1i0: [2] P14
  guarded input port x1i1: [3] M.P13
  output port x1o2: P14
  output port x1o3: [3] M.P15
  output port x1o4: [6] M.P13
  output port x1o5: [6] M.P15
  output port x1o6: [6] P14
  output port x1o7: [6] P14
  guarded input port x1i8: [3] M.P15
  import K.If21
}
}
module M {
module N {
active component C26 {
  param set port prmSetOut
  time get port timeGetOut
  sync product recv port productRecvIn
  product request port productRequestOut
  param get port prmGetOut
  product get port productGetOut
  command resp port cmdResponseOut
  text event port textEventOut
  command reg port cmdRegOut
  product send port productSendOut
  event port eventOut
  command recv port cmdIn
  telemetry port tlmOut
  sync input port pi0: [3] M.P13
  output port po1: [3] M.P15
  guarded input port pi2: M.P15
  guarded input port pi3: [2] M.P15
  output port po4: [2] M.P13
  guarded input port pi5: [2] M.P15
  output port po6: P14
  output port po7: M.P13
  async input port pi8: [3] P14
  output port po9: [2] P14
  sync input port pi10: [6] M.P15
  sync input port pi11: [6] M.P13
  output port po12: M.P15
  sync input port pi13: [1] M.P15
  output port po14: [6] M.P13
  sync input port pi15: [2] M.P15
  output port po16: [3] M.P13
  async input port pi17: [6] P14
  guarded input port pi18: [2] P14
  output port po19: [2] P14
  output port po20: M.P15
  output port po21: [6] P14
  output port po22: [3] M.P13
  guarded input port pi23: M.P15
  async input port pi24: [2] P14
  sync input port pi25: M.P15
  async input port pi26: [2] M.P13
  output port po27: M.P13
  output port po28: [3] M.P15
  async input port pi29: [3] P14
  output port po30: [1] P14
  output port po31: M.P13
  output port po32: [1] M.P15
  import M.If22
  import K.If23
  telemetry ch0: M.S8 id 0x0 update on change
  telemetry ch1: bool id 0x3 update on change
  telemetry ch2: F32
  telemetry ch3: F64 id 0x9 update on change
  event ev0(a0: M.S8, a1: bool) severity diagnostic id 0x0 format "e {} {}"
  event ev1() severity activity high format "e"
  event ev2() severity activity high format "e"
  event ev3(a0: M.E9) severity activity high id 0x9 format "e {}"
  event ev4() severity diagnostic id 0xC format "e"
  event ev5() severity warning low format "e"
  event ev6() severity diagnostic id 0x12 format "e"
  event ev7(a0: E11, a1: U32) severity diagnostic id 0x15 format "e {} {}"
  event ev8(a0: M.N.E3) severity warning low format "e {}"
  async command cmd0(a0: M.A7, a1: I32)
  sync command cmd1()
  sync command cmd2(a0: M.AaA4)
  sync command cmd3()
  async command cmd4(a0: F32, a1: E11)
  guarded command cmd5()
  guarded command cmd6(a0: F32, a1: K.S1)
  async command cmd7()
  async command cmd8(a0: U64)
  guarded command cmd9(a0: M.A7, a1: U32)
  async command cmd10(a0: U8)
  sync command cmd11(a0: F32)
  async command cmd12(a0: M.E9)
  sync command cmd13()
  sync command cmd14(a0: E11)
  guarded command cmd15(a0: K.S10)
  guarded command cmd16(a0: K.S10)
  guarded command cmd17()
  guarded command cmd18()
  async command cmd19()
  guarded command cmd20(a0: U16)
  sync command cmd21(a0: M.A7, a1: bool)
  sync command cmd22()
  guarded command cmd23()
  sync command cmd24()
  sync command cmd25()
  guarded command cmd26()
  sync command cmd27()
  async command cmd28()
  async command cmd29(a0: M.E9)
  async command cmd30(a0: M.S5, a1: E11)
  async command cmd31()
  sync command cmd32(a0: E11)
  guarded command cmd33(a0: F64, a1: K.E2)
  param prm0: U32 default 1
  param prm1: U8 default 1 id 0x3
  param prm2: I8 default 1 id 0x6
  param prm3: I64 default 1 id 0x9
  param prm4: I64 default 1
  param prm5: U32 default 1 id 0xF
  product record rec0: I64 array id 0x0
  product record rec1: M.N.E3 array id 0x3
  product record rec2: M.S8
  product record rec3: I64 array id 0x9
  product record rec4: I64 array
  product record rec5: I8 id 0xF
  product container cont0 id 0x0
  product container cont1 id 0x3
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
  product container cont12
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16
  internal port ip0(a0: M.N.E3)
}
}
}
module M {
topology Top33 {
  instance M.i29
  instance i30
  instance K.i31
  instance M.N.Aai32
  instance M.N.i28
  connections G0 {
    M.i29.po21[0] -> M.i29.pi24
    i30.po14 -> M.N.i28.x2i2[2]
    M.N.Aai32.po0 -> i30.pi26
    K.i31.po14 -> M.N.i28.x2i5
    M.N.Aai32.po4[0] -> M.N.i28.x2i2[0]
    M.N.i28.po7 -> M.i29.x1i1
    K.i31.po4 -> i30.x2i2
    M.N.i28.po28 -> K.i31.x0i1[0]
    i30.po14 -> M.i29.x1i1
    M.N.Aai32.x0o0 -> M.i29.x0i2
    M.N.i28.po32 -> i30.pi25
    M.i29.x2o1[0] -> M.i29.pi26
    i30.po16[0] -> M.N.i28.x0i2[0]
    M.N.i28.po16[0] -> M.i29.pi11[0]
    M.N.i28.po20 -> K.i31.x1i8
    i30.po31 -> M.i29.pi26
    M.i29.x1o3 -> M.N.i28.pi3
    M.i29.po7 -> i30.pi26
    K.i31.x1o6 -> M.N.i28.x2i8[0]
    K.i31.x1o3[0] -> i30.pi5[1]
    M.i29.po6[0] -> M.N.i28.pi18
    M.i29.po16 -> K.i31.x1i1[2]
    M.i29.x1o2 -> M.N.i28.x2i8[0]
    K.i31.po1[0] -> K.i31.x2i7
    M.i29.po31 -> M.N.i28.x0i2[0]
    M.N.i28.x1o5 -> M.i29.pi2[0]
    i30.po1 -> K.i31.x2i7
    i30.po9 -> M.N.i28.pi18
  }
  connections G1 {
    K.i31.x1o6 -> M.i29.pi8
    K.i31.po20[0] -> M.i29.pi5
    M.i29.po20 -> M.N.Aai32.pi1
    K.i31.x1o2 -> M.N.i28.x2i8
  }
}
}
