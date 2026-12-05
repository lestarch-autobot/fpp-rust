module M {
instance i66: M.C42 base id 0x180000
}
module K {
constant c14 = [0, 1, 2, 3, 4]
}
module M {
module N {
array AaA8 = [7] M.A4
}
}
instance i69: C40 base id 0x1B0000
module K {
interface If33 {
  output port x1o0: [2] M.P26
  output port x1o1: [6] P25
  sync input port x1i2: M.P26
  output port x1o3: [6] M.P26
  sync input port x1i4: [2] K.P28
  sync input port x1i5: [1] M.P27
  guarded input port x1i6: [3] M.P26
  guarded input port x1i7: [2] M.P24
  sync input port x1i8: M.P26
  import M.If32
}
}
module K {
instance BBi73: M.C39 base id 0x1F0000
}
module M {
instance i53: M.C41 base id 0xB0000
}
instance i75: M.C39 base id 0x210000
module M {
module N {
type T5 = M.A4
}
}
instance i60: M.C41 base id 0x120000
module M {
interface If35 {
  output port x3o0: [3] K.P28
  guarded input port x3i1: [3] K.P28
  output port x3o2: [3] M.P27
  guarded input port x3i3: M.P24
  output port x3o4: [2] M.P24
  output port x3o5: [2] M.P29
  guarded input port x3i6: [6] K.P28
  sync input port x3i7: K.P28
  sync input port x3i8: [2] M.P24
}
}
module M {
port P26(ref a0: string)
}
dictionary type T16 = M.E3
module M {
instance i65: M.C41 base id 0x170000
}
module M {
instance i52: M.C42 base id 0xA0000
}
instance i51: M.C41 base id 0x90000
module M {
instance i56: M.C39 base id 0xE0000
}
module M {
instance i55: M.C39 base id 0xD0000
}
module M {
port P27(a0: bool, ref a1: M.E12, a2: M.A4)
}
module M {
passive component C41 {
  product get port productGetOut
  sync product recv port productRecvIn
  product send port productSendOut
  time get port timeGetOut
  param set port prmSetOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  command reg port cmdRegOut
  param get port prmGetOut
  event port eventOut
  product request port productRequestOut
  text event port textEventOut
  command recv port cmdIn
  guarded input port pi0: [6] M.P24
  sync input port pi1: [1] P25
  guarded input port pi2: [3] M.P29
  sync input port pi3: [6] M.P27
  sync input port pi4: [6] P25
  telemetry ch0: U32 update on change
  event ev0(a0: U64) severity warning low id 0x0 format "e {}"
  event ev1() severity warning low id 0x3 format "e"
  event ev2(a0: E20, a1: M.E21) severity diagnostic format "e {} {}"
  event ev3(a0: M.A4) severity diagnostic format "e {}"
  event ev4(a0: T16) severity diagnostic format "e {}"
  event ev5(a0: I16, a1: M.T13) severity activity high id 0xF format "e {} {}"
  event ev6() severity warning low id 0x12 format "e"
  event ev7() severity activity high id 0x15 format "e"
  event ev8(a0: I32, a1: U16) severity activity high format "e {} {}"
  event ev9(a0: E20, a1: I16) severity activity high format "e {} {}"
  event ev10() severity diagnostic id 0x1E format "e"
  event ev11(a0: M.N.T9) severity activity high format "e {}"
  event ev12() severity diagnostic format "e"
  event ev13() severity warning low id 0x27 format "e"
  event ev14() severity activity high id 0x2A format "e"
  event ev15(a0: U64, a1: T23) severity activity high id 0x2D format "e {} {}"
  event ev16(a0: M.A4, a1: M.AaE6) severity diagnostic format "e {} {}"
  event ev17() severity activity high id 0x33 format "e"
  event ev18(a0: bool) severity warning low id 0x36 format "e {}"
  event ev19(a0: F64, a1: I8) severity diagnostic format "e {} {}"
  event ev20(a0: T16) severity activity high format "e {}"
  event ev21(a0: M.N.T5) severity warning low id 0x3F format "e {}"
  event ev22() severity warning low format "e"
  event ev23() severity diagnostic format "e"
  event ev24(a0: M.S15, a1: I32) severity warning low format "e {} {}"
  event ev25(a0: M.N.S22) severity warning low id 0x4B format "e {}"
  event ev26(a0: M.N.T9, a1: I16) severity activity high format "e {} {}"
  event ev27(a0: M.E12, a1: M.N.AaA8) severity warning low id 0x51 format "e {} {}"
  event ev28() severity activity high id 0x54 format "e"
  event ev29() severity warning low format "e"
  event ev30(a0: F32) severity diagnostic id 0x5A format "e {}"
  event ev31() severity warning low id 0x5D format "e"
  event ev32() severity warning low format "e"
  event ev33() severity activity high format "e"
  guarded command cmd0(a0: T16)
  guarded command cmd1()
  guarded command cmd2(a0: U8)
  guarded command cmd3()
  guarded command cmd4()
  guarded command cmd5(a0: M.N.S22, a1: T16)
  sync command cmd6(a0: M.N.AaA7, a1: M.N.T9)
  sync command cmd7()
  sync command cmd8(a0: U64)
  sync command cmd9(a0: M.S15, a1: I64)
  guarded command cmd10(a0: I8)
  sync command cmd11(a0: M.N.AaA7)
  sync command cmd12(a0: string size 20, a1: I16)
  guarded command cmd13(a0: bool, a1: M.E3)
  sync command cmd14()
  sync command cmd15(a0: M.E3, a1: U8)
  sync command cmd16()
  sync command cmd17()
  guarded command cmd18(a0: M.N.T9, a1: U16)
  sync command cmd19(a0: I8)
  sync command cmd20(a0: M.N.T9, a1: I8)
  sync command cmd21(a0: M.AaE6, a1: M.N.AaA7)
  sync command cmd22(a0: M.N.S22, a1: M.E21)
  guarded command cmd23(a0: U64)
  sync command cmd24(a0: E20)
  sync command cmd25(a0: F32)
  sync command cmd26(a0: I32, a1: T16)
  guarded command cmd27()
  guarded command cmd28(a0: I64)
  guarded command cmd29(a0: bool, a1: M.AaE6)
  guarded command cmd30()
  sync command cmd31(a0: E20, a1: bool)
  sync command cmd32()
  param prm0: I8 default 1 id 0x0
  param prm1: I64 default 1 id 0x3
  param prm2: F64 default 1
  param prm3: I32 default 1
  param prm4: I16 default 1
  param prm5: U16 default 1
  param prm6: F32 default 1
  param prm7: U16 default 1 id 0x15
  param prm8: U8 default 1
  param prm9: U16 default 1 id 0x1B
  param prm10: F64 default 1 id 0x1E
  param prm11: I64 default 1
  product record rec0: S18 id 0x0
  product record rec1: F32 array id 0x3
  product record rec2: M.N.AaA8 array
  product record rec3: T23 array id 0x9
  product record rec4: M.AaE6 array id 0xC
  product record rec5: I8 id 0xF
  product record rec6: M.N.AaA7 id 0x12
  product record rec7: F32 id 0x15
  product record rec8: M.A4 array id 0x18
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7
  product container cont8
}
}
module M {
port P24(ref a0: U8, a1: M.A4, a2: M.AaE6)
}
module M {
enum E12: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module M {
instance i44: M.C39 base id 0x20000
}
