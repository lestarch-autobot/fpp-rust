module M {
dictionary struct S2 { f5: I64, f4: I32, f3: U64, f1: I32, f11: I16, f8: U64, f9: [3] F64, f6: bool, f7: [3] U8, f10: F32, f0: [2] U16, f2: I32 }
}
module M {
enum E5: U8 { K0, K1, K2, K3, K4 }
}
module M {
port P8(a0: M.S2)
}
module M {
passive component C15 {
  param get port prmGetOut
  time get port timeGetOut
  param set port prmSetOut
  command reg port cmdRegOut
  telemetry port tlmOut
  product request port productRequestOut
  text event port textEventOut
  command resp port cmdResponseOut
  product send port productSendOut
  event port eventOut
  command recv port cmdIn
  sync product recv port productRecvIn
  product get port productGetOut
  product container cont5
  product container cont3
  guarded command cmd0(a0: M.S2, a1: M.E5)
  sync command cmd3(a0: M.S2)
  product container cont1
  telemetry ch2: A4
  product record rec1: A4
  product record rec0: A4 array
  sync input port pi1: M.P8
  sync command cmd2(a0: M.S2)
  sync input port pi2: [6] M.P8
  product container cont0
  telemetry ch1: A4 update on change
  param prm2: I32 default 1
  param prm0: I8 default 1
  guarded command cmd4(a0: I16)
  guarded command cmd1()
  param prm1: I64 default 1
  product container cont6
  event ev0() severity diagnostic format "e"
  telemetry ch4: M.S2 update on change
  product container cont4
  guarded input port pi0: [3] M.P8
  product container cont2
  product record rec2: A4 array
  telemetry ch3: M.S2 update on change
  telemetry ch0: M.N.S3 update on change
}
}
module M {
instance i16: M.C15 base id 0x10000
}
instance i18: M.C15 base id 0x30000
instance i22: M.C15 base id 0x70000
module M {
instance i32: M.C15 base id 0x110000
}
module M {
instance i34: M.C15 base id 0x130000
}
module M {
instance i37: M.C15 base id 0x160000
}
module M {
instance i41: M.C15 base id 0x1A0000
}
