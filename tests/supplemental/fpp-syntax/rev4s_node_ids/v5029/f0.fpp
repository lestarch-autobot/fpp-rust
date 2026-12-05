module M {
interface If20 {
  output port x0o0: [3] M.N.P19
  output port x0o1: [2] M.N.P19
  guarded input port x0i2: [2] M.N.P19
  output port x0o3: [2] M.N.P19
  output port x0o4: M.N.P19
  output port x0o5: [3] M.N.P19
  sync input port x0i6: [3] M.N.P19
  sync input port x0i7: [6] M.N.P19
  guarded input port x0i8: M.N.P19
  output port x0o9: M.N.P19
  sync input port x0i10: M.N.P19
  guarded input port x0i11: [2] M.N.P19
  output port x0o12: M.N.P19
  guarded input port x0i13: [2] M.N.P19
  sync input port x0i14: [2] M.N.P19
  output port x0o15: [6] M.N.P19
  output port x0o16: [6] M.N.P19
  guarded input port x0i17: M.N.P19
  output port x0o18: [3] M.N.P19
  sync input port x0i19: [2] M.N.P19
  output port x0o20: [3] M.N.P19
  output port x0o21: [3] M.N.P19
  output port x0o22: [6] M.N.P19
  output port x0o23: M.N.P19
  output port x0o24: [2] M.N.P19
  output port x0o25: [2] M.N.P19
  output port x0o26: [2] M.N.P19
  guarded input port x0i27: [2] M.N.P19
  output port x0o28: [3] M.N.P19
  output port x0o29: [6] M.N.P19
  sync input port x0i30: [2] M.N.P19
  sync input port x0i31: [6] M.N.P19
  sync input port x0i32: [2] M.N.P19
}
}
module K {
enum E16: I32 { K0, K1, K2, K3 }
}
dictionary array AaA11 = [7] I64
module M {
module N {
struct S6 { f0: U32, f2: I16, f5: I32, f14: M.N.S2, f9: F32, f1: I8, f4: K.T5, f28: F64, f16: [2] K.BBA3, f26: U32, f8: I16, f10: K.T5, f30: U8, f17: M.A1, f20: I32, f24: I8, f13: U8, f11: U16, f32: I8, f25: M.A1, f19: U16, f31: [2] I64, f27: U8, f33: I64, f7: I8, f21: U64, f18: I16, f15: U64, f3: U16, f12: F64, f29: [3] I64, f6: [1] U16, f23: I64, f22: U64 }
}
}
module K {
instance i23: M.C21 base id 0x20000 queue size 10
}
module M {
dictionary struct S8 { f1: [3] M.N.S2, f0: U16, f4: M.A1, f2: I8, f3: K.T5 }
}
module M {
constant c7 = 5
}
module M {
module N {
struct S12 { f4: U16, f0: U8, f2: [3] U64, f3: [3] U16, f1: U16 }
}
}
module M {
deployment topology Top32 {
  instance M.i22
  instance M.i25
  instance M.i24
  import K.Top29
  instance M.i27
  instance K.i23
  instance i26
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb { K.i23, M.i24, M.i27, M.i22, M.i25, i26 }
  time connections instance Fx.timeSrc { i26, M.i27, M.i24, M.i25, M.i22, K.i23 }
  telemetry connections instance Fx.tlmDb
  connections G0 {
    M.i24.x0o24 -> i26.x0i10[0]
    M.i24.po10 -> i26.pi11
    M.i22.x0o24 -> M.i22.x0i27[1]
    M.i22.x0o9[0] -> M.i27.pi3[0]
    M.i27.x0o4 -> M.i25.pi4
    i26.x0o24 -> M.i25.x0i14[0]
    K.i23.po7[0] -> M.i25.x0i30
    i26.x0o1 -> M.i24.x0i2
    M.i25.x0o22 -> K.i23.x0i32[1]
  }
  connections G1 {
    M.i24.x0o25 -> i26.pi9[1]
    M.i27.x0o23 -> i26.pi2[3]
    M.i22.x0o0[0] -> M.i27.x0i8
    i26.x0o29 -> M.i25.pi5
    M.i24.x0o20 -> M.i27.x0i2
  }
  connections G2 {
    M.i24.x0o22[0] -> M.i27.pi1[0]
    M.i25.x0o18 -> M.i22.pi5
    K.i23.x0o1 -> i26.pi1[0]
    M.i25.x0o28[0] -> M.i24.pi8[1]
    M.i24.po7 -> M.i25.pi9
    K.i23.x0o0[0] -> M.i25.x0i6
    K.i23.x0o15[0] -> M.i27.pi0[2]
  }
  connections G3 {
    K.i23.x0o16[0] -> M.i24.x0i2
    M.i24.x0o9 -> M.i22.pi11[3]
    i26.x0o24[1] -> M.i24.x0i10
    i26.x0o0 -> i26.x0i8[0]
    M.i22.x0o29 -> M.i27.x0i14[1]
    M.i22.x0o0 -> M.i24.pi5[5]
    i26.x0o4 -> M.i24.pi9[0]
  }
  connections G4 {
    K.i23.x0o28 -> i26.pi8
    M.i27.po10 -> K.i23.x0i27[0]
    K.i23.x0o9 -> M.i25.x0i6[2]
    M.i25.po7[0] -> M.i24.pi2[3]
    i26.x0o28 -> M.i22.pi9
    i26.x0o9 -> M.i22.pi11
  }
  telemetry packets PS0 {
    packet Pk0 group 3 {
      K.i23.ch4
      M.i25.ch3
      M.i24.ch4
      M.i22.ch5
      M.i24.ch0
      i26.ch0
      M.i27.ch0
      M.i24.ch1
      K.i23.ch1
    }
    packet Pk1 group 3 {
      i26.ch1
      M.i25.ch4
      i26.ch5
      M.i25.ch5
      K.i23.ch0
      M.i27.ch5
      M.i27.ch1
      i26.ch3
      K.i23.ch3
    }
    packet Pk2 id 4 group 3 {
      K.i23.ch2
      M.i24.ch5
      M.i27.ch4
      M.i22.ch1
      M.i27.ch3
      K.i23.ch5
      M.i22.ch0
      M.i22.ch3
      M.i24.ch2
    }
    packet Pk3 group 3 {
      M.i24.ch3
      i26.ch4
      i26.ch2
      M.i27.ch2
      M.i25.ch2
      M.i25.ch0
      M.i25.ch1
      M.i22.ch4
    }
  } omit {
    M.i22.ch2
  }
}
}
module M {
queued component C21 {
  command reg port cmdRegOut
  product get port productGetOut
  param set port prmSetOut
  command recv port cmdIn
  telemetry port tlmOut
  sync product recv port productRecvIn
  time get port timeGetOut
  command resp port cmdResponseOut
  product send port productSendOut
  product request port productRequestOut
  event port eventOut
  param get port prmGetOut
  text event port textEventOut
  async command cmd2()
  product container cont2
  internal port ip0()
  event ev0(a0: K.BBA3, a1: I32) severity diagnostic format "e {} {}"
  event ev3() severity activity high format "e"
  async input port pi8: [2] M.N.P19
  product container cont5
  event ev1() severity diagnostic format "e"
  product record rec1: M.N.S2
  product container cont4
  telemetry ch0: I8 update on change
  async command cmd4(a0: string size 22, a1: M.A13)
  sync command cmd3()
  async command cmd0(a0: I32)
  product container cont3
  product container cont0
  internal port ip2(a0: string size 33, a1: AaA11)
  async command cmd5()
  internal port ip1(a0: AaA11)
  guarded input port pi5: [6] M.N.P19
  product record rec0: bool
  event ev5(a0: M.S8) severity warning low format "e {}"
  telemetry ch1: M.N.S6
  product container cont1
  telemetry ch4: bool update on change
  param prm0: I16 default 1
  event ev4(a0: I32) severity diagnostic format "e {}"
  sync input port pi1: [3] M.N.P19
  guarded command cmd1(a0: M.S18)
  guarded input port pi4: [6] M.N.P19
  telemetry ch3: I64 update on change
  event ev2(a0: U32, a1: bool) severity activity high format "e {} {}"
  async input port pi9: [2] M.N.P19
  telemetry ch2: I64 update on change
  internal port ip4(a0: M.S8, a1: M.N.S2)
  output port po10: [2] M.N.P19
  sync input port pi2: [6] M.N.P19
  output port po7: M.N.P19
  import M.If20
  internal port ip3()
  async input port pi11: [6] M.N.P19
  telemetry ch5: U32 update on change
  sync input port pi3: [6] M.N.P19
  output port po6: [1] M.N.P19
  async input port pi0: [3] M.N.P19
}
}
module M {
module N {
dictionary constant c9 = M.c4 + 1
}
}
module M {
enum E17: U8 { K0, K1, K2, K3, K4 }
}
module M {
constant c4 = 1
}
module M {
module N {
dictionary struct S2 { f0: M.A1 }
}
}
module M {
instance i22: M.C21 base id 0x10000 queue size 10
}
module K {
dictionary type T5 = U64
}
module M {
array A1 = [5] I16
}
module M {
module N {
deployment topology Top28 {
  instance M.i27
  instance M.i25
  instance K.i23
  instance M.i22
  instance M.i24
  instance i26
  telemetry packets PS0 {
    packet Pk0 group 0 {
      M.i27.ch2
      M.i25.ch0
      i26.ch0
      M.i22.ch4
      i26.ch4
    }
    packet Pk1 id 2 group 2 {
      M.i24.ch0
      K.i23.ch4
      M.i27.ch5
      K.i23.ch2
      i26.ch2
    }
    packet Pk2 id 4 group 3 {
      M.i22.ch3
      M.i27.ch1
      i26.ch5
      M.i27.ch0
      i26.ch3
    }
    packet Pk3 id 6 group 2 {
      M.i24.ch2
      M.i27.ch4
      M.i22.ch0
      M.i25.ch2
    }
    packet Pk4 id 8 group 2 {
      K.i23.ch3
      M.i22.ch1
      K.i23.ch5
      M.i22.ch5
    }
  } omit {
    i26.ch1
    M.i24.ch4
    M.i27.ch3
    M.i24.ch5
    M.i25.ch3
    M.i25.ch1
    K.i23.ch0
    M.i24.ch1
    M.i25.ch4
    M.i24.ch3
    M.i25.ch5
    K.i23.ch1
    M.i22.ch2
  }
}
}
}
