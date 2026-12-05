module M {
enum E2: U8 { K0, K1, K2, K3, K4, K5 }
}
struct S12 { f1: [2] M.S3, f0: bool, f3: F64, f2: F32 }
module K {
interface If19 {
  output port x0o0: [6] M.P15
  output port x0o1: [3] M.P15
  output port x0o2: M.P15
  output port x0o3: [1] M.P15
  sync input port x0i4: M.P15
  output port x0o5: [3] M.P16
  guarded input port x0i6: [2] M.P15
  guarded input port x0i7: M.P16
  output port x0o8: [3] M.P16
  sync input port x0i9: [1] M.P16
  guarded input port x0i10: [2] M.P16
  sync input port x0i11: [2] M.P16
  output port x0o12: [3] M.P15
  guarded input port x0i13: M.P16
  output port x0o14: [3] M.P16
  output port x0o15: [6] M.P15
  guarded input port x0i16: M.P15
}
}
module M {
module N {
interface If22 {
  output port x3o0: [1] M.P15
  output port x3o1: M.P15
  sync input port x3i2: [2] M.P15
  sync input port x3i3: M.P16
  output port x3o4: [2] M.P16
  output port x3o5: M.P15
}
}
}
module K {
interface If23 {
  output port x4o0: [2] M.P15
  output port x4o1: M.P15
  output port x4o2: M.P16
  output port x4o3: [2] M.P16
  output port x4o4: [2] M.P15
  output port x4o5: [1] M.P16
  output port x4o6: [2] M.P16
  guarded input port x4i7: [3] M.P15
  output port x4o8: M.P16
  output port x4o9: [2] M.P16
  output port x4o10: [1] M.P16
  guarded input port x4i11: [6] M.P15
  sync input port x4i12: [6] M.P16
  guarded input port x4i13: M.P15
  guarded input port x4i14: [1] M.P15
  guarded input port x4i15: [2] M.P15
  output port x4o16: [6] M.P16
  output port x4o17: [2] M.P15
  output port x4o18: [2] M.P16
  output port x4o19: M.P15
  sync input port x4i20: [2] M.P16
  sync input port x4i21: M.P16
  guarded input port x4i22: M.P15
  guarded input port x4i23: [6] M.P16
  output port x4o24: [3] M.P16
  output port x4o25: [6] M.P15
  output port x4o26: [1] M.P15
  output port x4o27: [6] M.P16
  guarded input port x4i28: M.P16
  output port x4o29: M.P15
  guarded input port x4i30: [6] M.P16
  sync input port x4i31: [2] M.P15
  sync input port x4i32: M.P15
}
}
module M {
passive component C27 {
  sync product recv port productRecvIn
  command recv port cmdIn
  event port eventOut
  telemetry port tlmOut
  time get port timeGetOut
  text event port textEventOut
  product request port productRequestOut
  param get port prmGetOut
  command reg port cmdRegOut
  product send port productSendOut
  param set port prmSetOut
  command resp port cmdResponseOut
  product get port productGetOut
  sync input port pi0: [3] M.P16
  output port po1: [6] M.P15
  output port po2: [3] M.P15
  sync input port pi3: [3] M.P15
  sync input port pi4: M.P16
  output port po5: [2] M.P16
  sync input port pi6: M.P16
  import K.If19
  import K.If23
  telemetry ch0: I16 update on change
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1(a0: U8) severity activity high id 0x3 format "e {}"
  event ev2() severity activity high format "e"
  event ev3(a0: M.N.A8, a1: S12) severity activity high format "e {} {}"
  event ev4(a0: M.S3, a1: S1) severity warning low format "e {} {}"
  event ev5(a0: S1, a1: S1) severity activity high format "e {} {}"
  guarded command cmd0()
  sync command cmd1(a0: M.S3)
  sync command cmd2(a0: M.S9, a1: S1)
  sync command cmd3()
  guarded command cmd4(a0: U16, a1: M.E11)
  sync command cmd5()
  param prm0: F64 default 1
  param prm1: U8 default 1 id 0x3
  param prm2: U16 default 1 id 0x6
  param prm3: I8 default 1 id 0x9
  param prm4: I64 default 1
  param prm5: I16 default 1
  param prm6: U8 default 1 id 0x12
  param prm7: U8 default 1
  param prm8: I16 default 1 id 0x18
  param prm9: U8 default 1 id 0x1B
  param prm10: U32 default 1 id 0x1E
  param prm11: U16 default 1
  param prm12: I16 default 1 id 0x24
  param prm13: U16 default 1 id 0x27
  param prm14: I32 default 1
  param prm15: U16 default 1 id 0x2D
  param prm16: U8 default 1 id 0x30
  param prm17: I64 default 1 id 0x33
  param prm18: F64 default 1
  param prm19: U16 default 1
  param prm20: U64 default 1
  param prm21: I32 default 1
  param prm22: I32 default 1 id 0x42
  param prm23: I8 default 1 id 0x45
  param prm24: F64 default 1 id 0x48
  param prm25: I32 default 1
  param prm26: I8 default 1
  param prm27: U32 default 1 id 0x51
  param prm28: U64 default 1
  param prm29: I8 default 1
  param prm30: I16 default 1
  param prm31: I64 default 1
  param prm32: U64 default 1 id 0x60
  product record rec0: M.S9 id 0x0
  product record rec1: I16 array id 0x3
  product record rec2: M.E5 id 0x6
  product record rec3: U16
  product record rec4: U32
  product record rec5: bool array
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6
}
}
module M {
module N {
instance Aai28: M.C25 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i29: M.C25 base id 0x20000 queue size 10 stack size 1024 priority 5
}
module K {
instance i42: M.C27 base id 0xF0000
}
module M {
instance i43: M.C25 base id 0x100000 queue size 10 stack size 1024 priority 5
}
instance i50: M.C25 base id 0x170000 queue size 10 stack size 1024 priority 5
module M {
module N {
instance i51: C26 base id 0x180000 queue size 10 stack size 1024 priority 5
}
}
module M {
module N {
instance i53: M.C25 base id 0x1A0000 queue size 10 stack size 1024 priority 5
}
}
module K {
instance i61: M.C25 base id 0x220000 queue size 10 stack size 1024 priority 5
}
module K {
topology Top62 {
  instance K.i60
  instance K.i38
  instance M.i41
  instance M.i47
  instance M.i29
  instance M.i39
  instance M.i48
  connections G0 {
    M.i47.x2o0[0] -> K.i60.pi3[0]
    M.i41.po4[0] -> K.i60.x4i15
    M.i39.x0o15 -> M.i47.x4i31
    M.i39.x4o18 -> M.i48.pi6
    M.i48.x4o3[0] -> M.i48.x4i30[4]
    M.i41.po5 -> M.i47.x4i21
    M.i48.x4o8[0] -> M.i48.pi0[1]
  }
  connections G1 {
    K.i38.po4 -> M.i48.x4i15[1]
    M.i39.x4o8[0] -> K.i60.x5i1[0]
    K.i38.po4 -> M.i29.x2i2
    K.i60.x4o3[0] -> M.i48.x0i9[0]
    K.i60.po7 -> M.i47.x2i1[0]
    M.i47.x4o25 -> K.i60.x4i13[0]
  }
  connections G2 {
    M.i39.po1 -> K.i60.x4i7
    M.i41.po4[1] -> M.i47.x2i7[0]
    K.i60.x2o5 -> M.i39.pi6[0]
    M.i48.x4o27[0] -> M.i48.pi0
    M.i29.x2o13 -> M.i29.x4i13
    M.i48.x0o14[0] -> M.i39.pi0
    M.i48.x0o15 -> M.i29.x4i22[0]
    M.i41.po5 -> M.i48.pi6
    K.i38.po5 -> M.i47.pi3[0]
  }
  connections G3 {
    K.i38.po0 -> M.i48.x4i30
    M.i47.x4o3 -> M.i29.pi1[2]
    K.i38.po5[1] -> M.i48.pi0
    M.i48.po2 -> M.i48.x0i16
    M.i29.x4o25 -> K.i60.x2i2[0]
  }
  connections G4 {
    M.i39.x0o5 -> M.i47.pi1
    M.i39.x4o1 -> K.i38.pi6
    K.i60.x4o25 -> K.i60.x4i32
  }
}
}
