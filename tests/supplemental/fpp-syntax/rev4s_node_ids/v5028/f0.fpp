module K {
dictionary array A2 = [M.c1] U8
}
module M {
module N {
dictionary struct S4 { f2: I64, f3: BBS3, f0: I32, f4: U32, f1: K.A2 }
}
}
module M {
dictionary type T5 = I8
}
module M {
array A6 = [3] U8
}
module M {
struct S7 { f0: [2] U16 }
}
module M {
module N {
type T9 = U16
}
}
module M {
dictionary struct S12 { f0: M.N.T9, f2: I32, f3: I32, f4: U8, f1: I64 }
}
module K {
constant c14 = K.E11.K2
}
port P15(a0: U8, a1: K.A2)
module K {
interface If20 {
  guarded input port x1i0: [3] P15
  sync input port x1i1: AaP16
  guarded input port x1i2: [3] M.P18
  output port x1o3: [3] K.P17
  guarded input port x1i4: [1] AaP16
  output port x1o5: [6] M.P18
}
}
module M {
interface If21 {
  output port x2o0: P15
  sync input port x2i1: K.P17
  output port x2o2: P15
  output port x2o3: [3] M.P18
  sync input port x2i4: [1] K.P17
  sync input port x2i5: [2] P15
  guarded input port x2i6: AaP16
  sync input port x2i7: K.P17
  guarded input port x2i8: [1] P15
  import K.If20
}
}
module M {
module N {
interface If22 {
  output port x3o0: AaP16
  output port x3o1: [2] K.P17
  sync input port x3i2: [3] AaP16
  guarded input port x3i3: K.P17
  guarded input port x3i4: P15
}
}
}
interface If24 {
  guarded input port x5i0: [6] K.P17
  output port x5o1: [1] P15
}
module M {
active component C26 {
  command reg port cmdRegOut
  time get port timeGetOut
  product request port productRequestOut
  event port eventOut
  product get port productGetOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  param set port prmSetOut
  param get port prmGetOut
  text event port textEventOut
  command recv port cmdIn
  product send port productSendOut
  sync product recv port productRecvIn
  product container cont3
  param prm3: I16 default 1
  param prm2: U32 default 1
  param prm0: U16 default 1
  async command cmd0(a0: M.S7)
  product container cont0
  telemetry ch4: U32 update on change
  telemetry ch2: M.N.T9 update on change
  telemetry ch3: I16
  param prm8: U8 default 1
  async input port pi0: [6] K.P17
  product record rec1: K.A2
  product record rec3: A8 array
  product record rec2: A8 array
  param prm5: I32 default 1
  param prm1: F32 default 1
  param prm7: I8 default 1
  async command cmd2()
  param prm4: I32 default 1
  guarded input port pi2: [6] P15
  product record rec0: M.S12
  output port po3: [2] K.P17
  product container cont2
  guarded input port pi1: [3] P15
  product record rec4: BBS3
  product container cont4
  param prm6: I64 default 1
  sync command cmd1(a0: I8, a1: F32)
  telemetry ch1: K.E11
  output port po4: AaP16
  product container cont1
  telemetry ch0: U16 update on change
}
}
module K {
instance i31: M.C25 base id 0x50000 queue size 10
}
module M {
instance i32: M.C25 base id 0x60000 queue size 10
}
