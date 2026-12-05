module K {
dictionary enum E1: I32 { K0, K1, K2, K3, K4, K5 }
}
include "inc.fppi"
enum E5: I32 { K0 }
module M {
module N {
dictionary enum E8: I32 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
}
module M {
struct S10 { f4: [3] M.A4, f3: I32, f1: K.E1, f5: M.N.E8, f0: I16, f2: U16 }
}
module M {
dictionary type T11 = K.A2
}
module M {
struct S12 { f0: E5, f3: U32, f1: U32, f2: I16, f4: I64, f5: I64 }
}
module M {
dictionary array A13 = [8] M.N.E8
}
module M {
constant c14 = M.c7
}
module M {
dictionary struct S15 { f0: U16 }
}
module M {
module N {
state machine SM19 {
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  initial enter S0
  choice C0 { if g0 enter C1 else enter S3 }
  choice C1 { if g0 enter C2 else enter C4 }
  choice C2 { if g0 enter C3 else enter S2 }
  choice C3 { if g0 enter C4 else enter C5 }
  choice C4 { if g0 enter C5 else enter C5 }
  choice C5 { if g0 enter S0 else enter S3 }
  state S0 { on s2 enter S1
    on s1 enter C3
    on s3 enter S4
    on s0 enter C5
    on s4 enter S0 }
  state S1 { on s3 enter S2
    initial enter Sub1
    state Sub1 }
  state S2 { on s2 enter S3 }
  state S3 { on s3 enter S4 }
  state S4 { on s4 enter C0
    on s3 enter C1
    on s1 enter S3 }
}
}
}
passive component C24 {
  product get port productGetOut
  event port eventOut
  product request port productRequestOut
  text event port textEventOut
  param get port prmGetOut
  time get port timeGetOut
  param set port prmSetOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  command recv port cmdIn
  product send port productSendOut
  guarded input port pi0: [2] M.P16
  output port po1: [3] M.P16
  output port po2: M.P16
  guarded input port pi3: M.P18
  guarded input port pi4: [2] M.P18
  guarded input port pi5: [6] M.P18
  telemetry ch0: I16
  telemetry ch1: F32
  telemetry ch2: I32 id 0x6
  telemetry ch3: M.A13 id 0x9 update on change
  telemetry ch4: I32 update on change
  telemetry ch5: I64
  event ev0() severity activity high format "e"
  guarded command cmd0(a0: U32)
  sync command cmd1(a0: I32, a1: M.S12)
  sync command cmd2()
  guarded command cmd3(a0: M.A13, a1: string)
  sync command cmd4(a0: I8)
  sync command cmd5(a0: bool, a1: string size 17)
  param prm0: I8 default 1 id 0x0
  param prm1: I16 default 1 id 0x3
  param prm2: F64 default 1 id 0x6
  param prm3: U32 default 1
  param prm4: F64 default 1
  param prm5: F64 default 1
  param prm6: F32 default 1 id 0x12
  param prm7: U32 default 1 id 0x15
  param prm8: I8 default 1
  product record rec0: I32 id 0x0
  product record rec1: F64 id 0x3
  product record rec2: U32 id 0x6
  product record rec3: M.N.E8 id 0x9
  product record rec4: U16 array id 0xC
  product record rec5: string size 2 id 0xF
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4
  product container cont5 id 0xF
}
module M {
instance i26: K.C22 base id 0x20000 queue size 10
}
module M {
instance i29: K.C22 base id 0x50000 queue size 10
}
