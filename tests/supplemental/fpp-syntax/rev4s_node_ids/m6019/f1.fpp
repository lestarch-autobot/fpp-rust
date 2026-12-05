module K {
enum E1 { K0, K1, K2, K3, K4, K5, K6 }
}
module K {
struct BBS7 { f3: U32, f4: I64, f0: F64, f5: K.E1, f8: M.T3, f2: I8, f7: U64, f1: I32, f6: U16 }
}
module M {
dictionary constant c12 = 2
}
module K {
dictionary struct S14 { f4: M.T3, f1: [2] F64, f3: I64, f2: AaS13, f0: F64 }
}
module M {
dictionary constant c16 = 1
}
module M {
module N {
dictionary array A17 = [M.c16 * 2] K.BBS7
}
}
module M {
module N {
struct S18 { f4: F64, f2: F32, f5: U8, f6: [2] U16, f3: [2] I8, f1: [2] U8, f0: I32 }
}
}
module M {
dictionary struct S19 { f8: I16, f0: I32, f6: I8, f12: U8, f5: F64, f11: F64, f9: M.N.A17, f3: U32, f13: I16, f2: I64, f1: I64, f14: bool, f16: I16, f4: U16, f7: [3] U16, f15: U16, f10: U8 }
}
module M {
module N {
constant c20 = 70
}
}
module M {
port P21()
}
module M {
passive component C26 {
  telemetry port tlmOut
  product request port productRequestOut
  product get port productGetOut
  text event port textEventOut
  param set port prmSetOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  time get port timeGetOut
  command recv port cmdIn
  event port eventOut
  product send port productSendOut
  sync product recv port productRecvIn
  param get port prmGetOut
  guarded input port pi0: [3] M.P21
  output port po1: M.P22
  sync input port pi2: [6] M.P22
  output port po3: [2] M.P22
  output port po4: M.P21
  output port po5: [3] M.P22
  output port po6: [6] M.P22
  output port po7: M.P21
  guarded input port pi8: [3] M.P21
  import M.If24
  telemetry ch0: string size 11 id 0x0 update on change
  telemetry ch1: K.BBS7 id 0x3 update on change
  telemetry ch2: S8 id 0x6 update on change
  telemetry ch3: S9
  telemetry ch4: M.N.S15 id 0xC update on change
  event ev0(a0: bool) severity warning low format "e {}"
  event ev1(a0: bool) severity diagnostic id 0x3 format "e {}"
  event ev2() severity diagnostic format "e"
  event ev3() severity activity high format "e"
  event ev4() severity diagnostic format "e"
  event ev5(a0: AaS13, a1: K.BBS7) severity warning low format "e {} {}"
  event ev6(a0: U32, a1: K.BBS7) severity warning low format "e {} {}"
  event ev7(a0: I8) severity activity high format "e {}"
  event ev8() severity diagnostic id 0x18 format "e"
  event ev9(a0: K.E1, a1: M.T6) severity warning low id 0x1B format "e {} {}"
  event ev10() severity warning low id 0x1E format "e"
  event ev11(a0: I8) severity warning low format "e {}"
  event ev12(a0: F64) severity warning low id 0x24 format "e {}"
  event ev13() severity activity high id 0x27 format "e"
  event ev14() severity diagnostic format "e"
  event ev15(a0: AaS13) severity warning low id 0x2D format "e {}"
  event ev16() severity warning low format "e"
  event ev17(a0: U32, a1: M.N.S15) severity activity high id 0x33 format "e {} {}"
  event ev18(a0: I8, a1: bool) severity warning low id 0x36 format "e {} {}"
  event ev19(a0: S9) severity diagnostic id 0x39 format "e {}"
  event ev20(a0: U8) severity warning low id 0x3C format "e {}"
  event ev21(a0: F32) severity activity high format "e {}"
  event ev22(a0: K.S14) severity diagnostic format "e {}"
  event ev23(a0: M.N.S15, a1: AaS13) severity warning low id 0x45 format "e {} {}"
  event ev24() severity warning low id 0x48 format "e"
  event ev25(a0: I64, a1: I32) severity diagnostic format "e {} {}"
  event ev26(a0: U8) severity diagnostic id 0x4E format "e {}"
  event ev27(a0: bool, a1: U64) severity diagnostic id 0x51 format "e {} {}"
  event ev28(a0: M.AaS5) severity warning low format "e {}"
  event ev29(a0: F64) severity diagnostic format "e {}"
  event ev30() severity diagnostic format "e"
  event ev31() severity warning low id 0x5D format "e"
  event ev32(a0: U32) severity diagnostic id 0x60 format "e {}"
  guarded command cmd0(a0: bool, a1: U32)
  guarded command cmd1(a0: K.BBS7)
  sync command cmd2()
  sync command cmd3(a0: I16, a1: F64)
  sync command cmd4(a0: string size 14, a1: I32)
  sync command cmd5(a0: bool)
  guarded command cmd6()
  sync command cmd7()
  sync command cmd8(a0: I64, a1: U8)
  guarded command cmd9()
  guarded command cmd10(a0: bool)
  sync command cmd11()
  sync command cmd12()
  sync command cmd13(a0: M.N.A17, a1: I32)
  guarded command cmd14(a0: AaS13, a1: U16)
  guarded command cmd15(a0: M.N.S11)
  guarded command cmd16(a0: M.T3, a1: AaS13)
  param prm0: F32 default 1
  product record rec0: M.S19 id 0x0
  product record rec1: M.S19 array
  product record rec2: I64
  product container cont0 id 0x0
  product container cont1
  product container cont2
  product container cont3
  product container cont4
}
}
module M {
deployment topology Top29 {
  instance K.i28
  connections G0 {

  }
  connections G1 {
    K.i28.po0 -> K.i28.pi8
    K.i28.po7[0] -> K.i28.x1i4
    K.i28.x1o0 -> K.i28.x1i3
    K.i28.po3 -> K.i28.pi6
    K.i28.po7 -> K.i28.pi8
    K.i28.po7 -> K.i28.x1i4[0]
    K.i28.po9[0] -> K.i28.pi6
    K.i28.po9 -> K.i28.pi5[0]
    K.i28.po2 -> K.i28.x1i5[0]
    K.i28.x1o2[0] -> K.i28.pi8[1]
    K.i28.po0[1] -> K.i28.pi8
    K.i28.x1o2 -> K.i28.pi10[3]
    K.i28.po7 -> K.i28.x1i4[0]
    K.i28.po3 -> K.i28.pi6[0]
    K.i28.po4 -> K.i28.x1i5
    K.i28.po1[0] -> K.i28.pi5
    K.i28.po2 -> K.i28.pi11
    K.i28.po3[2] -> K.i28.x1i5
    K.i28.x1o2[2] -> K.i28.x1i4[0]
    K.i28.x1o2 -> K.i28.x1i1[0]
    K.i28.po3[3] -> K.i28.x1i3
    K.i28.x1o2 -> K.i28.x1i4
    K.i28.po2[2] -> K.i28.x1i3
    K.i28.po2[3] -> K.i28.x1i5[0]
    K.i28.po0 -> K.i28.pi8[4]
    K.i28.x1o2 -> K.i28.pi10
  }
}
}
include "inc.fppi"

