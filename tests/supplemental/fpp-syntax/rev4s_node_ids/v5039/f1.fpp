module M {
module N {
dictionary struct S3 { f4: F64, f2: U8, f5: I16, f6: U8, f0: I16, f3: M.T2, f1: U16 }
}
}
port P5()
module M {
port P7(ref a0: I64, ref a1: M.T2)
}
port P9(a0: M.N.S3, a1: M.N.S3)
interface BBIf10 {
  guarded input port x0i0: [3] K.P6
  output port x0o1: [2] K.P8
  output port x0o2: [6] K.P6
  guarded input port x0i3: [6] K.P6
  output port x0o4: M.P7
}
module K {
passive component C12 {
  text event port textEventOut
  param get port prmGetOut
  time get port timeGetOut
  command recv port cmdIn
  sync product recv port productRecvIn
  event port eventOut
  product send port productSendOut
  product request port productRequestOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  param set port prmSetOut
  command reg port cmdRegOut
  product get port productGetOut
  output port po1: [2] K.P6
  output port po0: [2] M.P7
  event ev6() severity activity high format "e"
  guarded command cmd3()
  output port po6: [3] M.P7
  product record rec4: string
  product record rec5: U32
  output port po2: [3] P5
  product record rec21: M.N.S3
  event ev2(a0: U64) severity activity high format "e {}"
  telemetry ch3: M.N.S3
  telemetry ch0: M.N.S3
  event ev4() severity diagnostic format "e"
  event ev5(a0: M.T2, a1: M.N.S3) severity activity high format "e {} {}"
  product record rec3: U32
  event ev8(a0: bool, a1: F32) severity warning low format "e {} {}"
  product record rec24: M.N.S3
  product record rec18: U16 array
  product record rec27: M.T2
  product record rec10: M.N.S3
  product record rec20: U64 array
  guarded command cmd0(a0: U32, a1: F32)
  event ev1(a0: F32) severity activity high format "e {}"
  product record rec26: I8 array
  product container cont0
  guarded input port pi5: K.P6
  product record rec19: M.N.S3 array
  telemetry ch6: I32 update on change
  product record rec23: bool
  product record rec9: F64
  sync command cmd4(a0: M.N.S3)
  product record rec12: string
  product record rec32: U16 array
  output port po4: [2] K.P6
  product record rec0: U64
  product record rec8: I8
  product record rec30: U8
  product record rec11: M.T2 array
  product record rec13: U8
  product record rec7: M.N.S3
  product record rec1: S4
  product record rec15: I8
  product record rec14: I8
  param prm1: I32 default 1
  product record rec6: bool
  product record rec29: M.T2
  sync command cmd2(a0: I32, a1: U16)
  telemetry ch1: U16
  product container cont1
  telemetry ch4: S4 update on change
  output port po7: [2] P5
  product record rec31: U8
  event ev7(a0: M.T2) severity activity high format "e {}"
  product container cont2
  product record rec2: M.N.S3
  product record rec28: M.T2 array
  event ev0(a0: U16) severity warning low format "e {}"
  product record rec25: M.T2
  param prm0: I32 default 1
  event ev3() severity activity high format "e"
  product record rec22: F32 array
  telemetry ch5: F32
  product record rec17: F32 array
  guarded command cmd1(a0: M.N.S3)
  output port po3: [3] P9
  output port po8: [2] K.P6
  product record rec16: S4
  telemetry ch2: I64 update on change
}
}
module K {
passive component C13 {
  param set port prmSetOut
  param get port prmGetOut
  text event port textEventOut
  command reg port cmdRegOut
  telemetry port tlmOut
  time get port timeGetOut
  product get port productGetOut
  product request port productRequestOut
  sync product recv port productRecvIn
  event port eventOut
  product send port productSendOut
  command resp port cmdResponseOut
  command recv port cmdIn
  output port po0: [3] P5
  sync input port pi1: [3] K.P8
  sync input port pi2: [2] K.P8
  output port po3: [6] M.P7
  sync input port pi4: [1] K.P6
  guarded input port pi5: [2] K.P8
  guarded input port pi6: K.P6
  output port po7: P9
  sync input port pi8: K.P6
  sync input port pi9: P5
  output port po10: P5
  guarded input port pi11: [6] K.P6
  guarded input port pi12: P5
  output port po13: [3] K.P8
  output port po14: K.P6
  guarded input port pi15: P9
  output port po16: [2] P5
  output port po17: [3] K.P6
  output port po18: [3] P9
  sync input port pi19: [3] P5
  sync input port pi20: [3] K.P6
  guarded input port pi21: P9
  sync input port pi22: [6] K.P8
  output port po23: [2] P5
  guarded input port pi24: [6] M.P7
  sync input port pi25: [2] K.P6
  output port po26: K.P6
  guarded input port pi27: K.P8
  output port po28: [3] P9
  output port po29: [3] K.P6
  output port po30: [6] P5
  sync input port pi31: [1] M.P7
  guarded input port pi32: [6] K.P6
  telemetry ch0: I16
  telemetry ch1: U32 id 0x3 update on change
  telemetry ch2: I32 id 0x6 update on change
  telemetry ch3: U8 id 0x9 update on change
  telemetry ch4: U16
  event ev0(a0: U32) severity diagnostic format "e {}"
  event ev1(a0: M.N.S3, a1: S4) severity warning low id 0x3 format "e {} {}"
  event ev2(a0: U16) severity activity high format "e {}"
  sync command cmd0()
  sync command cmd1()
  guarded command cmd2()
  guarded command cmd3()
  guarded command cmd4(a0: M.T2)
  guarded command cmd5(a0: M.T2)
  sync command cmd6()
  guarded command cmd7()
  sync command cmd8(a0: M.N.S3)
  sync command cmd9()
  sync command cmd10(a0: M.N.S3, a1: M.N.S3)
  guarded command cmd11()
  guarded command cmd12(a0: M.N.S3)
  guarded command cmd13()
  guarded command cmd14(a0: M.T2)
  guarded command cmd15(a0: string, a1: M.N.S3)
  guarded command cmd16(a0: U16, a1: I16)
  sync command cmd17(a0: M.T2, a1: M.N.S3)
  guarded command cmd18(a0: I8, a1: M.T2)
  guarded command cmd19()
  guarded command cmd20()
  sync command cmd21(a0: U32, a1: M.T2)
  sync command cmd22()
  guarded command cmd23()
  guarded command cmd24(a0: F64)
  sync command cmd25(a0: M.T2, a1: S4)
  guarded command cmd26(a0: U64)
  guarded command cmd27(a0: U32, a1: M.T2)
  sync command cmd28()
  sync command cmd29(a0: M.T2)
  sync command cmd30(a0: M.T2, a1: I64)
  sync command cmd31(a0: S4)
  guarded command cmd32()
  guarded command cmd33()
  product record rec0: S4 id 0x0
  product record rec1: S4
  product record rec2: I32 array id 0x6
  product record rec3: M.T2 array
  product record rec4: M.T2
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
}
}
module M {
instance i15: M.C11 base id 0x20000 queue size 10
}
module M {
instance i16: K.C12 base id 0x30000
}
module M {
instance i19: K.C13 base id 0x60000
}
module M {
instance i22: K.C12 base id 0x90000
}
instance Aai24: K.C13 base id 0xB0000
instance i28: K.C12 base id 0xF0000
module M {
instance i29: K.C13 base id 0x100000
}
module M {
instance i35: M.C11 base id 0x160000 queue size 10
}
module M {
module N {
instance i36: K.C12 base id 0x170000
}
}
module M {
instance i37: K.C13 base id 0x180000
}
module M {
instance i39: M.C11 base id 0x1A0000 queue size 10
}
module M {
instance i40: K.C13 base id 0x1B0000
}
module M {
instance Aai43: M.C11 base id 0x1E0000 queue size 10
}
module M {
module N {
instance i44: K.C12 base id 0x1F0000
}
}
module M {
instance i46: K.C12 base id 0x210000
}
