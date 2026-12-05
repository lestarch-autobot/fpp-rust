module M {
module N {
dictionary type AaT3 = I32
}
}
dictionary array A4 = [5] M.S2
module M {
struct S6 { f3: I16, f1: U8, f0: A4, f4: I64, f2: I64 }
}
module M {
dictionary type AaT8 = I32
}
module M {
module N {
struct S10 { f5: I16, f1: U32, f3: [3] I64, f4: [2] bool, f2: A4, f0: [2] I64 }
}
}
module M {
struct S19 { f0: M.E18, f3: M.A7, f4: [1] U8, f2: I32, f1: I32 }
}
array A14 = [6] M.N.AaT3
module M {
interface If27 {
  sync input port x1i0: [2] M.P24
  guarded input port x1i1: [3] M.P25
  output port x1o2: [6] M.P25
  output port x1o3: M.P24
  output port x1o4: [6] M.P24
  guarded input port x1i5: [1] M.P25
}
}
module M {
module N {
interface If29 {

}
}
}
module K {
interface If30 {
  output port x4o0: [3] M.P25
  output port x4o1: M.P24
  output port x4o2: [3] M.P25
  sync input port x4i3: [3] M.P25
  output port x4o4: [2] M.P24
  output port x4o5: M.P24
  output port x4o6: [2] M.P24
  output port x4o7: [3] M.P25
  output port x4o8: [2] M.P25
  sync input port x4i9: [3] M.P24
  output port x4o10: [2] M.P24
  sync input port x4i11: M.P25
  output port x4o12: [2] M.P24
  sync input port x4i13: [2] M.P24
  guarded input port x4i14: [2] M.P24
  output port x4o15: M.P24
  output port x4o16: [6] M.P25
  output port x4o17: M.P24
  output port x4o18: [3] M.P24
  guarded input port x4i19: M.P25
  sync input port x4i20: M.P24
  output port x4o21: M.P25
  sync input port x4i22: M.P24
  guarded input port x4i23: [3] M.P25
  output port x4o24: M.P24
  output port x4o25: M.P25
  guarded input port x4i26: [6] M.P24
  sync input port x4i27: [6] M.P25
  output port x4o28: [3] M.P25
  guarded input port x4i29: M.P24
  sync input port x4i30: M.P25
  output port x4o31: M.P24
  output port x4o32: [6] M.P24
  sync input port x4i33: M.P24
  import M.N.If29
}
}
passive component C33 {
  time get port timeGetOut
  command reg port cmdRegOut
  product send port productSendOut
  param get port prmGetOut
  event port eventOut
  product request port productRequestOut
  param set port prmSetOut
  command resp port cmdResponseOut
  product get port productGetOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  text event port textEventOut
  command recv port cmdIn
  guarded command cmd0(a0: I32, a1: M.E16)
  event ev10(a0: I8, a1: bool) severity activity high format "e {} {}"
  event ev15(a0: F32) severity diagnostic format "e {}"
  guarded input port pi32: [2] M.P25
  event ev1() severity warning low format "e"
  output port po15: [3] M.P24
  param prm5: U32 default 1
  event ev29(a0: U8, a1: F32) severity warning low format "e {} {}"
  output port po8: [6] M.P25
  product record rec6: M.E12 array
  event ev20() severity diagnostic format "e"
  event ev21() severity diagnostic format "e"
  sync input port pi19: [6] M.P25
  guarded input port pi27: [2] M.P24
  product container cont3
  product record rec8: S13 array
  product record rec7: M.S6 array
  telemetry ch3: I64
  event ev16(a0: I8, a1: F32) severity activity high format "e {} {}"
  sync input port pi5: [3] M.P25
  product container cont2
  product record rec1: M.S2 array
  product container cont4
  event ev25() severity warning low format "e"
  output port po16: M.P24
  product record rec3: string size 6 array
  product container cont5
  telemetry ch2: I64
  output port po29: M.P25
  event ev7(a0: M.E16, a1: F64) severity diagnostic format "e {} {}"
  output port po14: [2] M.P25
  event ev9(a0: U8) severity diagnostic format "e {}"
  sync input port pi3: [6] M.P25
  guarded input port pi28: [1] M.P24
  param prm1: U16 default 1
  event ev3(a0: M.E18, a1: U8) severity activity high format "e {} {}"
  import M.N.If29
  event ev33() severity activity high format "e"
  output port po24: [6] M.P24
  event ev14(a0: M.A7, a1: M.A5) severity diagnostic format "e {} {}"
  output port po30: [1] M.P24
  event ev18() severity diagnostic format "e"
  output port po17: [1] M.P24
  event ev24() severity activity high format "e"
  event ev11() severity activity high format "e"
  output port po10: [2] M.P25
  event ev22(a0: M.AaT8, a1: M.AaT8) severity warning low format "e {} {}"
  guarded input port pi23: M.P24
  product record rec5: S13
  import If26
  param prm0: F64 default 1
  event ev23() severity activity high format "e"
  event ev27(a0: M.A5, a1: M.E18) severity warning low format "e {} {}"
  guarded input port pi18: M.P24
  sync input port pi9: [3] M.P25
  telemetry ch4: U64
  sync input port pi0: M.P25
  event ev17() severity diagnostic format "e"
  output port po26: [3] M.P24
  event ev5(a0: M.E16, a1: U32) severity diagnostic format "e {} {}"
  event ev6(a0: U32) severity diagnostic format "e {}"
  event ev8() severity diagnostic format "e"
  sync input port pi22: [3] M.P24
  param prm3: I32 default 1
  guarded input port pi2: M.P25
  event ev2() severity diagnostic format "e"
  sync input port pi21: M.P25
  output port po1: [2] M.P25
  sync input port pi25: [6] M.P24
  telemetry ch0: M.S11 update on change
  output port po11: M.P24
  product record rec0: M.S2
  output port po6: M.P25
  product container cont1
  product record rec4: U16 array
  event ev32(a0: I64, a1: I8) severity activity high format "e {} {}"
  telemetry ch5: M.E12 update on change
  output port po4: [6] M.P24
  event ev0() severity activity high format "e"
  sync input port pi12: [3] M.P24
  event ev12(a0: I8, a1: M.N.S1) severity activity high format "e {} {}"
  output port po13: [6] M.P24
  product record rec2: I32 array
  event ev4(a0: M.S19) severity activity high format "e {}"
  sync input port pi7: [6] M.P25
  sync input port pi20: [6] M.P24
  output port po31: [6] M.P24
  event ev30() severity warning low format "e"
  param prm2: I16 default 1
  event ev26(a0: I64, a1: U16) severity activity high format "e {} {}"
  event ev13() severity warning low format "e"
  event ev19() severity diagnostic format "e"
  event ev31() severity warning low format "e"
  product container cont0
  event ev28() severity warning low format "e"
  telemetry ch1: U32 update on change
  param prm4: F64 default 1
}
module M {
module N {
instance i35: C33 base id 0x20000
}
}
module M {
instance i39: C33 base id 0x60000
}
