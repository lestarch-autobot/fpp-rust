module M {
dictionary struct S1 { f1: I32, f3: F32, f4: F64, f2: I16, f0: I32 }
}
struct S2 { f1: [3] I32, f4: [2] F32, f8: M.S1, f3: I8, f2: I16, f7: U64, f0: M.S1, f5: U16, f6: [1] M.S1 }
module M {
struct S9 { f0: U64 } default { f0 = 3 }
}
module M {
struct S11 { f1: I32, f0: U8 } default { f0 = 2 }
}
module K {
array A13 = [1] bool
}
module M {
struct S14 { f1: M.S11, f8: U32, f7: F32, f5: U64, f6: [3] K.A13, f9: I16, f11: [1] K.A12, f0: I16, f10: F64, f3: I32, f4: I32, f2: S10 }
}
include "inc.fppi"
module M {
constant c20 = 5
}
module M {
port BBP22()
}
module M {
interface If26 {
  output port x0o0: [1] M.BBP22
  sync input port x0i1: M.P24
  output port x0o2: [6] M.P23
  sync input port x0i3: M.P24
  output port x0o4: [3] M.P23
  output port x0o5: M.P24
  output port x0o6: [3] M.P23
  output port x0o7: [2] M.BBP22
  output port x0o8: K.P25
  output port x0o9: [1] M.P24
  sync input port x0i10: M.BBP22
  output port x0o11: M.BBP22
}
}
module M {
interface If27 {
  sync input port x1i0: [2] M.P24
  import M.If26
}
}
module M {
interface If28 {
  sync input port x2i0: [3] M.BBP22
  output port x2o1: [1] M.P23
  output port x2o2: [2] M.P24
  guarded input port x2i3: [3] M.BBP22
  sync input port x2i4: [3] M.P23
  guarded input port x2i5: M.BBP22
  sync input port x2i6: [1] K.P25
  sync input port x2i7: M.P24
  guarded input port x2i8: [1] M.BBP22
}
}
module M {
interface If29 {
  sync input port x3i0: [1] M.BBP22
  sync input port x3i1: K.P25
  output port x3o2: [3] M.BBP22
  output port x3o3: [2] K.P25
  output port x3o4: [6] M.BBP22
  guarded input port x3i5: [3] K.P25
  output port x3o6: [6] M.P23
  guarded input port x3i7: K.P25
  sync input port x3i8: M.P23
  import M.If27
}
}
module M {
module N {
interface If30 {
  output port x4o0: M.P23
  output port x4o1: M.P23
  output port x4o2: [6] M.P23
  output port x4o3: M.BBP22
  output port x4o4: [1] M.P23
  output port x4o5: M.BBP22
  guarded input port x4i6: [6] M.P24
  guarded input port x4i7: M.P24
  sync input port x4i8: M.BBP22
}
}
}
module M {
passive component C32 {
  product send port productSendOut
  command resp port cmdResponseOut
  param get port prmGetOut
  event port eventOut
  product get port productGetOut
  time get port timeGetOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  param set port prmSetOut
  telemetry port tlmOut
  text event port textEventOut
  product request port productRequestOut
  command recv port cmdIn
  output port po0: [6] K.P25
  guarded input port pi1: K.P25
  output port po2: [2] M.BBP22
  output port po3: [6] M.P24
  telemetry ch0: M.S9 update on change
  event ev0() severity warning low format "e"
  event ev1(a0: M.S18, a1: S10) severity warning low id 0x3 format "e {} {}"
  event ev2(a0: bool, a1: K.A13) severity diagnostic id 0x6 format "e {} {}"
  event ev3(a0: M.E16) severity activity high format "e {}"
  event ev4(a0: U64) severity activity high id 0xC format "e {}"
  event ev5(a0: U32, a1: U32) severity warning low id 0xF format "e {} {}"
  event ev6(a0: M.S3, a1: A17) severity warning low format "e {} {}"
  event ev7() severity warning low id 0x15 format "e"
  event ev8(a0: A17, a1: A17) severity diagnostic id 0x18 format "e {} {}"
  event ev9(a0: M.N.S8) severity activity high format "e {}"
  event ev10() severity activity high id 0x1E format "e"
  event ev11() severity warning low format "e"
  event ev12(a0: M.S18, a1: M.N.S8) severity diagnostic id 0x24 format "e {} {}"
  event ev13(a0: M.E16) severity activity high format "e {}"
  event ev14(a0: I32) severity activity high format "e {}"
  event ev15(a0: M.S18) severity activity high id 0x2D format "e {}"
  event ev16(a0: I8) severity warning low format "e {}"
  sync command cmd0()
  guarded command cmd1()
  param prm0: I32 default 1
  param prm1: F64 default 1
  param prm2: U16 default 1
  param prm3: U64 default 1
  param prm4: U8 default 1
  param prm5: U16 default 1 id 0xF
  param prm6: I32 default 1
  param prm7: I16 default 1
  param prm8: U8 default 1 id 0x18
  product record rec0: M.S3 array id 0x0
  product record rec1: U32 id 0x3
  product record rec2: U32 array id 0x6
  product record rec3: S10 array id 0x9
  product record rec4: F32 array id 0xC
  product record rec5: U64
  product record rec6: M.S14 id 0x12
  product record rec7: M.S9
  product record rec8: K.A12 id 0x18
  product record rec9: K.A12 id 0x1B
  product record rec10: I32
  product record rec11: U32 array id 0x21
  product record rec12: I64 id 0x24
  product record rec13: M.S18
  product record rec14: K.A12 id 0x2A
  product record rec15: I16 array
  product record rec16: I64 id 0x30
  product record rec17: K.A13
  product record rec18: U32 id 0x36
  product record rec19: M.S7 id 0x39
  product record rec20: I8 array
  product record rec21: M.S7
  product record rec22: I8 array id 0x42
  product record rec23: I64
  product record rec24: M.S3 array id 0x48
  product record rec25: I64 array
  product record rec26: K.A13
  product record rec27: M.S11
  product record rec28: S10 array id 0x54
  product record rec29: M.S9
  product record rec30: U16
  product record rec31: M.N.S8 id 0x5D
  product record rec32: U64 id 0x60
  product record rec33: K.A5 id 0x63
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
}
}
module M {
instance i35: M.C31 base id 0x30000 queue size 10
}
