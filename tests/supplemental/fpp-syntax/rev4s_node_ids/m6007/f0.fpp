module M {
dictionary struct S1 { f5: U16, f4: [1] U8, f3: F64, f1: F64, f7: U64, f0: F32, f2: U8, f6: F32, f8: [3] I16 }
}
dictionary struct BBS2 { f0: U16 }
include "inc.fppi"
module M {
module N {
dictionary array A10 = [M.c6] string
}
}
module M {
dictionary type T12 = F32
}
module M {
port P14()
}
module M {
module N {
state machine SM23 {
  guard g0
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  signal s7
  signal s8
  initial enter S0
  choice C0 { if g0 enter C1 else enter C3 }
  choice C1 { if g0 enter C2 else enter C4 }
  choice C2 { if g0 enter C3 else enter C4 }
  choice C3 { if g0 enter C4 else enter C4 }
  choice C4 { if g0 enter S0 else enter S0 }
  state S0 { on s4 enter S1
    on s3 enter C3
    on s5 if g0 enter C4
    on s2 enter S4 }
  state S1 { on s4 enter S2
    on s5 enter S0
    on s1 if g0 enter C4
    on s6 enter C2
    on s0 enter S1 }
  state S2 { on s6 enter S3 }
  state S3 { on s0 enter S4
    on s2 if g0 enter S3
    on s1 enter S0
    on s4 enter S0
    on s3 enter C1
    on s7 enter S0 }
  state S4 { on s2 enter C0
    on s3 enter C2 }
}
}
}
module M {
module N {
interface If25 {
  sync input port x1i0: [6] M.P14
  import K.If24
}
}
}
module M {
interface If26 {
  output port x2o0: M.P16
  sync input port x2i1: M.P14
  sync input port x2i2: [1] M.P13
  output port x2o3: [3] M.P14
  output port x2o4: [6] M.P13
  output port x2o5: [2] K.BBP18
  sync input port x2i6: [3] M.P16
  sync input port x2i7: [3] M.P17
  output port x2o8: [2] M.P16
}
}
module M {
interface AaIf28 {

}
}
module M {
passive component AaC32 {
  product request port productRequestOut
  time get port timeGetOut
  param get port prmGetOut
  param set port prmSetOut
  event port eventOut
  text event port textEventOut
  product send port productSendOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  command recv port cmdIn
  product get port productGetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  output port po0: K.BBP18
  output port po1: [2] K.BBP18
  output port po2: [6] M.P16
  guarded input port pi3: [2] M.P17
  guarded input port pi4: [3] K.BBP18
  output port po5: M.N.P15
  output port po6: M.P14
  output port po7: [2] K.BBP18
  output port po8: [2] M.P13
  import M.N.If27
  telemetry ch0: string update on change
  telemetry ch1: I32
  telemetry ch2: U8 id 0x6 update on change
  telemetry ch3: U16 id 0x9 update on change
  telemetry ch4: I32 id 0xC
  telemetry ch5: K.A4 id 0xF
  telemetry ch6: F32
  telemetry ch7: F64 update on change
  telemetry ch8: I16 id 0x18
  telemetry ch9: F64
  telemetry ch10: U16
  telemetry ch11: U64
  telemetry ch12: K.A4
  telemetry ch13: bool id 0x27 update on change
  telemetry ch14: string
  telemetry ch15: M.S1 update on change
  telemetry ch16: bool
  event ev0() severity activity high id 0x0 format "e"
  event ev1() severity warning low id 0x3 format "e"
  event ev2() severity diagnostic format "e"
  event ev3(a0: I32, a1: M.T12) severity warning low format "e {} {}"
  event ev4() severity warning low id 0xC format "e"
  event ev5() severity activity high format "e"
  event ev6(a0: M.N.A10) severity activity high format "e {}"
  event ev7(a0: I64, a1: M.S8) severity warning low format "e {} {}"
  event ev8(a0: M.A5) severity warning low format "e {}"
  event ev9() severity diagnostic id 0x1B format "e"
  event ev10(a0: K.E7) severity warning low id 0x1E format "e {}"
  event ev11(a0: M.A11) severity warning low id 0x21 format "e {}"
  event ev12() severity warning low format "e"
  event ev13(a0: I8, a1: M.S8) severity activity high format "e {} {}"
  event ev14() severity activity high format "e"
  event ev15(a0: I64) severity activity high format "e {}"
  event ev16(a0: string size 1, a1: F32) severity diagnostic format "e {} {}"
  event ev17() severity diagnostic id 0x33 format "e"
  event ev18(a0: K.E7, a1: U8) severity diagnostic format "e {} {}"
  event ev19(a0: U8) severity warning low format "e {}"
  event ev20() severity activity high id 0x3C format "e"
  event ev21(a0: K.E7) severity activity high format "e {}"
  event ev22() severity activity high format "e"
  event ev23(a0: string size 25, a1: M.S9) severity warning low format "e {} {}"
  event ev24() severity diagnostic format "e"
  event ev25(a0: I16) severity diagnostic format "e {}"
  event ev26(a0: K.A4, a1: U32) severity diagnostic format "e {} {}"
  event ev27(a0: I64, a1: M.N.A10) severity activity high format "e {} {}"
  event ev28(a0: U64, a1: U64) severity warning low format "e {} {}"
  event ev29(a0: I8, a1: K.A4) severity activity high id 0x57 format "e {} {}"
  event ev30() severity warning low format "e"
  event ev31(a0: string size 28, a1: U64) severity warning low id 0x5D format "e {} {}"
  event ev32(a0: M.S9, a1: I64) severity warning low id 0x60 format "e {} {}"
  sync command cmd0(a0: M.T12)
  guarded command cmd1(a0: BBS2, a1: U16)
  sync command cmd2(a0: M.S1)
  guarded command cmd3(a0: K.E7)
  sync command cmd4(a0: K.E7)
  sync command cmd5(a0: U64)
  guarded command cmd6()
  guarded command cmd7(a0: M.A11, a1: U64)
  sync command cmd8()
  param prm0: I64 default 1
  param prm1: U32 default 1
  param prm2: U16 default 1
  param prm3: I32 default 1
  param prm4: I8 default 1 id 0xC
  param prm5: U8 default 1
  param prm6: U64 default 1 id 0x12
  param prm7: U8 default 1 id 0x15
  param prm8: U8 default 1 id 0x18
  product record rec0: bool id 0x0
  product record rec1: I32 array id 0x3
  product record rec2: U64
  product record rec3: M.A11 id 0x9
  product record rec4: M.S8
  product record rec5: I32
  product record rec6: M.A5 id 0x12
  product record rec7: bool
  product record rec8: M.N.A10 array
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3
  product container cont4
  product container cont5 id 0xF
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
}
}
module M {
instance i39: M.BBC29 base id 0x60000
}
module M {
module N {
instance i40: M.C33 base id 0x70000
}
}
module M {
instance i41: M.BBC29 base id 0x80000
}
module K {
topology Top45 {
  instance M.i36
  instance K.i42
  instance M.i39
  instance i37
  instance M.N.i40
  instance i38
  instance M.i41
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog
  time connections instance Fx.timeSrc { i38 }
  param connections instance Fx.prmDb
  telemetry connections instance Fx.tlmDb { K.i42, M.i41 }
  command connections instance Fx.cmdDisp
  connections G0 {

  }
}
}
