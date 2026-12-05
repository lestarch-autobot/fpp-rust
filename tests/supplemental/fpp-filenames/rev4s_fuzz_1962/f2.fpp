module M {
enum E1 { K0, K1, K2, K3, K4, K5 }
}
module M {
dictionary enum E2: U8 { K0, K1, K2, K3, K4, K5, K6 }
}
module M {
dictionary struct S3 { f3: M.E2, f1: F32, f2: M.E2, f5: U16, f0: U32, f4: F64 }
}
array A4 = [8] M.E1
port P8(ref a0: A4)
module K {
interface If10 {
  output port x0o0: [6] P8
  guarded input port x0i1: P8
  sync input port x0i2: [1] P7
  guarded input port x0i3: [2] P8
  sync input port x0i4: [3] P8
  output port x0o5: [2] P8
}
}
module M {
interface If11 {
  output port x1o0: [1] P8
  output port x1o1: [3] P8
  guarded input port x1i2: [3] P7
  guarded input port x1i3: P7
  guarded input port x1i4: [3] P8
  output port x1o5: P7
}
}
module M {
interface If12 {
  sync input port x2i0: [6] P7
  output port x2o1: P8
  sync input port x2i2: [3] P8
  output port x2o3: [3] P7
  sync input port x2i4: [6] P7
  guarded input port x2i5: [2] P8
  import M.If11
}
}
module M {
passive component C16 {
  product request port productRequestOut
  time get port timeGetOut
  param get port prmGetOut
  command resp port cmdResponseOut
  text event port textEventOut
  command reg port cmdRegOut
  param set port prmSetOut
  product get port productGetOut
  telemetry port tlmOut
  event port eventOut
  command recv port cmdIn
  product send port productSendOut
  sync product recv port productRecvIn
  guarded command cmd30(a0: M.S3, a1: M.E2)
  event ev5(a0: M.E1, a1: M.S3) severity diagnostic format "e {} {}"
  guarded command cmd0(a0: I64, a1: M.E2)
  sync input port pi4: [2] P8
  sync command cmd12(a0: A4, a1: M.N.A6)
  guarded command cmd2()
  import M.If11
  sync command cmd16(a0: U32, a1: M.E2)
  guarded command cmd24()
  guarded command cmd15(a0: I8)
  guarded command cmd13(a0: M.E1)
  event ev2(a0: M.N.A6) severity diagnostic format "e {}"
  sync command cmd26(a0: M.E2)
  sync command cmd31(a0: F64, a1: M.N.A6)
  sync command cmd22()
  sync command cmd17(a0: M.N.A6, a1: U64)
  product container cont0
  sync input port pi1: [1] P7
  event ev1() severity diagnostic format "e"
  event ev0(a0: F32) severity diagnostic format "e {}"
  guarded command cmd14()
  guarded command cmd10(a0: M.E1, a1: M.S3)
  guarded command cmd9(a0: M.E1)
  event ev4(a0: M.S3, a1: M.E1) severity warning low format "e {} {}"
  guarded command cmd8(a0: M.N.A6)
  param prm3: I8 default 1
  product record rec0: M.N.A6
  sync command cmd19(a0: U32, a1: bool)
  sync command cmd20()
  guarded command cmd6(a0: F64)
  product record rec1: U32
  output port po2: [2] P8
  sync command cmd32(a0: M.N.A6, a1: bool)
  param prm1: I32 default 1
  product record rec6: A4 array
  sync input port pi0: [3] P7
  product record rec3: U8
  guarded command cmd27(a0: U32)
  sync command cmd23(a0: M.N.A6)
  guarded command cmd25(a0: U8)
  guarded command cmd21(a0: M.E1)
  event ev3(a0: bool) severity activity high format "e {}"
  sync command cmd5(a0: M.S3)
  product record rec2: string
  sync command cmd3(a0: M.N.A6)
  sync command cmd4(a0: A4)
  sync command cmd11()
  output port po3: [6] P7
  sync command cmd18(a0: U32)
  sync command cmd28(a0: U16, a1: A4)
  product record rec4: M.S3
  sync command cmd29()
  param prm0: I64 default 1
  sync command cmd7()
  sync command cmd1(a0: string size 37)
  param prm2: F64 default 1
  product record rec5: A4
}
}
module M {
instance i17: M.C16 base id 0x10000
}
module K {
instance i18: M.C16 base id 0x20000
}
module M {
topology BBTop25 {
  instance M.i17
  instance M.N.i22
  instance K.i18
  instance i19
  instance M.i20
  instance K.i21
  connections G0 {
    M.i20.po3[0] -> K.i21.x1i2[0]
    K.i18.po3 -> M.i17.pi0
  }
}
}
