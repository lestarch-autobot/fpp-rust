module M {
struct S11 { f1: I16, f0: I32 }
}
constant c20 = 87
module M {
module N {
dictionary type T17 = U16
}
}
module K {
interface If28 {
  output port x2o0: [6] M.P24
  guarded input port x2i1: [3] M.P24
  sync input port x2i2: M.P25
  output port x2o3: [6] M.P25
  guarded input port x2i4: [6] M.P24
  import If26
}
}
module M {
passive component C31 {
  param set port prmSetOut
  command recv port cmdIn
  product send port productSendOut
  telemetry port tlmOut
  event port eventOut
  time get port timeGetOut
  product request port productRequestOut
  sync product recv port productRecvIn
  param get port prmGetOut
  command reg port cmdRegOut
  text event port textEventOut
  command resp port cmdResponseOut
  product get port productGetOut
  guarded input port pi0: [2] M.P25
  sync input port pi1: M.P25
  output port po2: [6] M.P24
  guarded input port pi3: [3] M.P24
  output port po4: M.P25
  sync input port pi5: [1] M.P25
  output port po6: [6] M.P24
  import K.If28
  import M.N.If29
  telemetry ch0: I16 update on change
  telemetry ch1: string update on change
  telemetry ch2: I64 update on change
  telemetry ch3: F32 id 0x9
  telemetry ch4: U8 id 0xC update on change
  telemetry ch5: M.E22 update on change
  event ev0(a0: S13) severity warning low format "e {}"
  event ev1(a0: M.T23) severity warning low id 0x3 format "e {}"
  event ev2(a0: bool, a1: S13) severity diagnostic id 0x6 format "e {} {}"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4(a0: M.N.S10) severity warning low id 0xC format "e {}"
  event ev5(a0: F64) severity diagnostic format "e {}"
  guarded command cmd0(a0: U8, a1: M.T21)
  sync command cmd1()
  guarded command cmd2(a0: bool, a1: M.AaT8)
  guarded command cmd3(a0: U64)
  guarded command cmd4()
  guarded command cmd5(a0: A4, a1: S13)
  param prm0: F64 default 1 id 0x0
  param prm1: U64 default 1 id 0x3
  param prm2: I16 default 1 id 0x6
  param prm3: F64 default 1
  param prm4: F32 default 1
  product record rec0: M.T21
  product record rec1: M.A5 id 0x3
  product record rec2: M.N.T17 id 0x6
  product record rec3: U32
  product record rec4: M.E12
  product record rec5: U16 id 0xF
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4
  product container cont5 id 0xF
}
}
