module M {
dictionary enum E1 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11 }
}
module M {
dictionary constant c2 = 3
}
dictionary struct S3 { f21: M.E1, f0: F32, f8: U8, f24: U8, f15: I64, f14: string, f9: F32, f3: I8, f20: F32, f23: M.E1, f11: [2] I64, f32: U16, f29: U8, f19: [3] M.E1, f10: I64, f12: I32, f30: U32, f5: F64, f4: U32, f7: bool, f16: [2] I16, f28: U16, f18: bool, f6: [3] I64, f17: F32, f25: M.E1, f27: I16, f31: bool, f13: M.E1, f1: [1] F32, f22: F64, f26: [3] I64, f2: U16 }
type T4 = S3
module K {
dictionary enum E5: I32 { K0, K1, K2, K3, K4, K5, K6 }
}
module K {
dictionary array A6 = [M.c2] S3
}
module K {
constant c7 = K.E5.K4
}
struct S8 { f2: [2] F64, f1: I64, f0: I16 }
module M {
dictionary struct S9 { f0: M.E1 }
}
module K {
dictionary struct S10 { f3: U32, f2: [1] U64, f1: F64, f0: [1] F32, f4: F64 }
}
module M {
constant c11 = { m0 = 2.5, m1 = "s", m3 = true, m5 = [1,2], m2 = "s", m8 = [1,2], m6 = true, m4 = "s", m7 = true }
}
module M {
constant c12 = M.E1.K6
}
module M {
enum E13: U8 { K0 }
}
module M {
module N {
port P14(a0: F64, a1: T4)
}
}
module M {
port P15(a0: U16, ref a1: M.E1, a2: I32)
}
module M {
port P16(a0: string size 7, a1: F32, a2: K.A6)
}
module M {
module N {
state machine SM17 {
  guard g0
  signal s0
  initial enter S0
  choice C0 { if g0 enter C1 else enter C2 }
  choice C1 { if g0 enter C2 else enter C2 }
  choice C2 { if g0 enter C3 else enter S5 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 enter S0 else enter S1 }
  state S0 { on s0 enter S1
    initial enter Sub0
    state Sub0 }
  state S1 { on s0 enter S2 }
  state S2 { on s0 enter S3 }
  state S3 { on s0 enter S4 }
  state S4 { on s0 enter S5 }
  state S5 { on s0 enter C0 }
}
}
}
module K {
interface BBIf18 {
  guarded input port x0i0: [2] M.N.P14
  output port x0o1: [2] M.P16
  guarded input port x0i2: M.N.P14
  sync input port x0i3: [6] M.P15
  output port x0o4: [6] M.N.P14
}
}
module M {
interface If19 {
  output port x1o0: [3] M.N.P14
  sync input port x1i1: [3] M.P15
  output port x1o2: [3] M.P15
  output port x1o3: [6] M.P15
  guarded input port x1i4: M.P16
  output port x1o5: [6] M.N.P14
  import K.BBIf18
}
}
module K {
interface If20 {
  sync input port x2i0: [6] M.N.P14
  sync input port x2i1: [3] M.N.P14
  sync input port x2i2: [2] M.N.P14
  guarded input port x2i3: [2] M.N.P14
  guarded input port x2i4: [6] M.P16
  guarded input port x2i5: M.P15
  guarded input port x2i6: [3] M.N.P14
  output port x2o7: M.P16
  output port x2o8: [6] M.P16
  output port x2o9: M.N.P14
  guarded input port x2i10: [2] M.N.P14
  sync input port x2i11: [3] M.N.P14
  guarded input port x2i12: M.P16
  output port x2o13: [3] M.P15
  output port x2o14: [6] M.N.P14
  output port x2o15: [3] M.P15
  output port x2o16: [2] M.P16
}
}
module K {
interface AaIf21 {
  guarded input port x3i0: [2] M.P16
  output port x3o1: [2] M.P15
  guarded input port x3i2: [6] M.P16
  output port x3o3: [3] M.N.P14
  import K.BBIf18
}
}
module M {
interface If22 {
  sync input port x4i0: [3] M.N.P14
  output port x4o1: M.N.P14
  sync input port x4i2: [6] M.P15
  output port x4o3: [3] M.P16
  sync input port x4i4: [2] M.P15
  output port x4o5: [3] M.N.P14
}
}
module M {
active component BBC23 {
  telemetry port tlmOut
  product request port productRequestOut
  text event port textEventOut
  product send port productSendOut
  param set port prmSetOut
  command resp port cmdResponseOut
  time get port timeGetOut
  product get port productGetOut
  param get port prmGetOut
  event port eventOut
  command recv port cmdIn
  sync product recv port productRecvIn
  command reg port cmdRegOut
  output port po22: M.N.P14
  output port po12: M.P15
  output port po31: [3] M.P16
  output port po13: [3] M.N.P14
  internal port ip0()
  output port po17: [2] M.P15
  sync input port pi11: M.P15
  event ev5(a0: T4) severity warning low format "e {}"
  product record rec1: S3
  output port po23: [6] M.P15
  async input port pi15: M.N.P14
  guarded command cmd9(a0: F64, a1: I64)
  event ev1() severity activity high format "e"
  async command cmd11()
  guarded command cmd2(a0: S3, a1: M.E1)
  output port po28: M.P16
  async input port pi27: [2] M.P15
  output port po6: [3] M.N.P14
  sync command cmd0(a0: I16)
  event ev0(a0: F32, a1: M.S9) severity diagnostic format "e {} {}"
  param prm2: U64 default 1
  sync input port pi30: [3] M.P15
  async input port pi29: [6] M.P15
  async command cmd5(a0: M.E1)
  event ev4() severity diagnostic format "e"
  telemetry ch3: M.E13 update on change
  sync input port pi25: [2] M.N.P14
  output port po5: [3] M.P16
  async input port pi21: [3] M.N.P14
  output port po8: [6] M.P16
  async input port pi33: [6] M.P16
  internal port ip3(a0: I64)
  guarded input port pi24: [3] M.P15
  async command cmd1(a0: M.E1)
  sync input port pi26: [3] M.N.P14
  product container cont1
  param prm4: U32 default 1
  telemetry ch2: U8 update on change
  output port po14: [2] M.P15
  sync input port pi7: [3] M.P16
  telemetry ch1: U8 update on change
  event ev2() severity warning low format "e"
  sync command cmd8(a0: S3, a1: K.E5)
  product container cont2
  sync input port pi4: M.N.P14
  output port po3: [3] M.P15
  product record rec0: S3
  internal port ip2(a0: M.E13)
  state machine instance smi0: M.N.SM17
  telemetry ch0: U8
  product container cont3
  output port po32: M.P16
  param prm5: U32 default 1
  product container cont5
  product container cont0
  sync input port pi18: M.N.P14
  sync command cmd10(a0: I8)
  guarded input port pi1: [3] M.P15
  sync command cmd4()
  param prm0: U8 default 1
  output port po16: [2] M.P15
  sync input port pi0: M.N.P14
  event ev3(a0: K.A6, a1: K.E5) severity activity high format "e {} {}"
  internal port ip1()
  sync command cmd7()
  param prm3: I8 default 1
  internal port ip4(a0: K.E5)
  param prm1: U64 default 1
  async input port pi10: M.P15
  guarded input port pi2: [6] M.N.P14
  guarded command cmd6()
  output port po9: M.P16
  output port po20: [6] M.P16
  async command cmd3()
  guarded input port pi19: [3] M.N.P14
  product container cont4
  import K.If20
}
}
module M {
instance Aai24: M.BBC23 base id 0x10000 queue size 10 stack size 1024 priority 5
}
module K {
instance i25: M.BBC23 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance i26: M.BBC23 base id 0x30000 queue size 10 stack size 1024 priority 5
}
}
module M {
deployment topology BBTop27 {
  instance M.N.i26
  instance K.i25
  instance M.Aai24
  connections G0 {

  }
  connections G1 {
    M.N.i26.x2o7 -> M.N.i26.pi7
    M.Aai24.x2o14 -> K.i25.x2i2[1]
    M.Aai24.po31 -> M.N.i26.x2i4
    M.N.i26.x2o16 -> M.Aai24.pi7
    K.i25.po17 -> M.Aai24.pi24
    M.Aai24.po20 -> M.N.i26.x2i4
  }
  connections G2 {
    M.N.i26.po22[0] -> K.i25.x2i11
    M.Aai24.x2o15 -> M.N.i26.pi24
    M.Aai24.po22[0] -> M.N.i26.x2i0
    M.N.i26.po16 -> K.i25.pi10
  }
  connections G3 {
    M.N.i26.po13 -> M.N.i26.pi4[0]
    M.N.i26.po5[0] -> M.N.i26.pi33
    M.Aai24.po23 -> K.i25.pi24
    K.i25.po16 -> M.Aai24.pi1[2]
    M.Aai24.po32 -> M.Aai24.pi7
    M.Aai24.x2o16 -> K.i25.pi33
  }
  connections G4 {
    K.i25.po17 -> M.N.i26.pi27[1]
  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 0 {
      M.N.i26.ch1
      M.Aai24.ch2
    }
    packet Pk1 group 0 {
      M.Aai24.ch1
      K.i25.ch1
    }
    packet Pk2 group 1 {
      M.N.i26.ch0
      M.Aai24.ch0
    }
    packet Pk3 id 6 group 0 {
      M.N.i26.ch2
    }
    packet Pk4 group 0 {
      K.i25.ch3
    }
    packet Pk5 id 10 group 3 {
      K.i25.ch2
      K.i25.ch2
    }
  } omit {
    K.i25.ch0
    M.N.i26.ch3
    M.Aai24.ch3
  }
}
}
