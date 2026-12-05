module M {
struct S1 { f0: F32 }
}
module M {
module N {
dictionary constant c5 = 4
}
}
module M {
dictionary enum E8: U8 { K0 }
}
module M {
module N {
struct S9 { f3: I64, f6: F32, f0: I8, f1: F32, f5: I32, f4: [3] M.T7, f2: I16 }
}
}
array A10 = [M.N.c5 * 2] M.N.S9
module M {
module N {
type AaT11 = M.N.S2
}
}
module M {
type T13 = U32
}
module M {
dictionary enum E14: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
port AaP15(ref a0: K.S12, a1: M.N.AaS4, a2: F64)
module M {
interface If16 {
  output port x0o0: AaP15
  output port x0o1: [3] AaP15
  guarded input port x0i2: AaP15
  guarded input port x0i3: [3] AaP15
  output port x0o4: AaP15
  sync input port x0i5: [2] AaP15
  output port x0o6: AaP15
  sync input port x0i7: AaP15
  sync input port x0i8: AaP15
  output port x0o9: [3] AaP15
  sync input port x0i10: [3] AaP15
  sync input port x0i11: [3] AaP15
  output port x0o12: [6] AaP15
  output port x0o13: [6] AaP15
  guarded input port x0i14: [6] AaP15
  output port x0o15: [2] AaP15
  output port x0o16: [1] AaP15
  sync input port x0i17: [2] AaP15
  sync input port x0i18: [6] AaP15
  guarded input port x0i19: [1] AaP15
  guarded input port x0i20: AaP15
  sync input port x0i21: [2] AaP15
  output port x0o22: [2] AaP15
  guarded input port x0i23: AaP15
  output port x0o24: [6] AaP15
  sync input port x0i25: AaP15
  output port x0o26: [3] AaP15
  sync input port x0i27: [6] AaP15
  guarded input port x0i28: [6] AaP15
  sync input port x0i29: AaP15
  guarded input port x0i30: [1] AaP15
  sync input port x0i31: [3] AaP15
  guarded input port x0i32: AaP15
  output port x0o33: [2] AaP15
}
}
module M {
queued component C19 {
  sync product recv port productRecvIn
  param get port prmGetOut
  telemetry port tlmOut
  time get port timeGetOut
  product send port productSendOut
  product get port productGetOut
  command reg port cmdRegOut
  product request port productRequestOut
  text event port textEventOut
  command recv port cmdIn
  param set port prmSetOut
  command resp port cmdResponseOut
  event port eventOut
  param prm4: F32 default 1
  product record rec0: U64
  sync input port pi2: [3] AaP15
  event ev4(a0: M.E8, a1: bool) severity diagnostic format "e {} {}"
  import M.If16
  output port po9: [3] AaP15
  output port po10: [2] AaP15
  event ev5(a0: M.S1) severity activity high format "e {}"
  product container cont0
  event ev3() severity warning low format "e"
  internal port ip0(a0: M.N.AaS4)
  product container cont2
  product container cont4
  product container cont1
  telemetry ch0: M.N.S9 update on change
  product record rec1: I16
  output port po3: [2] AaP15
  event ev6(a0: M.E14) severity diagnostic format "e {}"
  param prm0: F32 default 1
  event ev7() severity warning low format "e"
  guarded input port pi11: AaP15
  telemetry ch2: F32
  param prm5: I32 default 1
  param prm2: F64 default 1
  product container cont5
  event ev2() severity activity high format "e"
  sync command cmd0()
  event ev0() severity warning low format "e"
  event ev1() severity warning low format "e"
  event ev8(a0: S6, a1: K.S12) severity diagnostic format "e {} {}"
  param prm1: F64 default 1
  product container cont3
  output port po6: [6] AaP15
  param prm3: I32 default 1
  output port po1: AaP15
  output port po7: [2] AaP15
  telemetry ch1: I32 update on change
  async input port pi4: AaP15
  output port po5: [2] AaP15
  output port po8: [6] AaP15
  product record rec4: U64
  product record rec2: K.S12 array
  product record rec3: S6
  output port po0: AaP15
}
}
module K {
instance i23: BBC18 base id 0x10000 queue size 10
}
