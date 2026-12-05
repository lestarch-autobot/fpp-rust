module M {
dictionary constant c3 = 91
}
module M {
module N {
struct S5 { f6: U64, f3: K.S1, f8: K.S1, f9: F32, f4: F32, f5: K.S1, f1: U32, f10: I32, f2: U32, f0: U32, f7: F64, f11: I32 }
}
}
module M {
dictionary struct BBS9 { f1: [3] F32, f3: I32, f0: F64, f2: I64, f4: [2] F32 }
}
module M {
struct S10 { f0: I16 } default { f0 = 3 }
}
module M {
dictionary constant c12 = 45
}
module M {
dictionary constant c13 = M.N.c4
}
module K {
array A15 = [7] K.S1
}
module M {
dictionary array A18 = [M.c13 * 2] U64
}
dictionary struct S20 { f4: F64, f2: F64, f1: U16, f0: F32, f3: F64, f5: I8 }
module M {
module N {
array A21 = [M.N.c4] U8
}
}
interface If25 {
  output port x0o0: [3] P23
  output port x0o1: [2] M.P22
  guarded input port x0i2: [3] M.P22
  output port x0o3: [1] P23
}
module M {
interface If26 {
  guarded input port x1i0: [6] P23
  output port x1o1: [2] M.P22
  guarded input port x1i2: P23
  sync input port x1i3: [2] M.P22
  output port x1o4: [2] P23
  import If25
}
}
module K {
interface If27 {
  sync input port x2i0: [3] P23
  sync input port x2i1: [3] P23
  sync input port x2i2: [3] M.P22
  output port x2o3: M.P22
  output port x2o4: [6] M.P22
  import If25
}
}
passive component C30 {
  param set port prmSetOut
  telemetry port tlmOut
  command reg port cmdRegOut
  product send port productSendOut
  param get port prmGetOut
  time get port timeGetOut
  command recv port cmdIn
  product request port productRequestOut
  text event port textEventOut
  command resp port cmdResponseOut
  product get port productGetOut
  sync product recv port productRecvIn
  event port eventOut
  param prm2: U32 default 1
  product record rec7: S20
  param prm1: U16 default 1
  guarded command cmd0(a0: F32)
  telemetry ch2: M.S19
  sync input port pi8: [3] P23
  product record rec1: F64
  event ev10() severity activity high format "e"
  param prm0: I32 default 1
  guarded input port pi12: M.P22
  output port po0: M.P22
  param prm8: U64 default 1
  event ev0(a0: M.A7) severity diagnostic format "e {}"
  guarded command cmd10(a0: M.A7)
  product container cont8
  param prm4: U32 default 1
  product record rec3: I16
  telemetry ch1: I16 update on change
  product container cont12
  product container cont13
  sync command cmd15(a0: K.S16, a1: U8)
  product container cont16
  guarded command cmd12(a0: I8)
  output port po10: M.P22
  telemetry ch6: U64
  guarded command cmd8(a0: U8)
  output port po7: M.P22
  event ev13(a0: F32, a1: F32) severity activity high format "e {} {}"
  guarded command cmd4()
  output port po13: [2] M.P22
  param prm11: I64 default 1
  param prm15: I32 default 1
  product container cont14
  sync command cmd2(a0: M.S10, a1: K.A15)
  import If25
  sync command cmd5(a0: I16)
  event ev12(a0: K.S16) severity activity high format "e {}"
  product container cont15
  event ev11(a0: U64, a1: I8) severity activity high format "e {} {}"
  guarded input port pi1: [3] P23
  output port po11: [3] M.P22
  telemetry ch0: U16 update on change
  event ev15(a0: M.BBS11, a1: M.N.A21) severity warning low format "e {} {}"
  event ev2(a0: U32, a1: K.S1) severity diagnostic format "e {} {}"
  product record rec6: string size 30
  product record rec2: bool array
  output port po9: [2] M.P22
  sync command cmd3(a0: F32, a1: bool)
  param prm9: I32 default 1
  product container cont3
  output port po14: [2] P23
  product container cont7
  param prm12: I32 default 1
  telemetry ch5: M.N.S14
  product container cont0
  sync command cmd9(a0: bool)
  sync command cmd11(a0: K.S16)
  param prm16: U64 default 1
  param prm3: U8 default 1
  event ev3(a0: I32, a1: I8) severity warning low format "e {} {}"
  product record rec5: M.A18
  param prm10: U32 default 1
  param prm5: I16 default 1
  param prm7: I8 default 1
  product record rec0: M.N.S14 array
  telemetry ch4: U16 update on change
  product record rec8: M.A6
  param prm13: I16 default 1
  event ev5() severity diagnostic format "e"
  guarded command cmd7(a0: K.A15)
  product container cont11
  sync command cmd1(a0: K.S16)
  param prm6: U16 default 1
  product container cont4
  sync input port pi5: [3] P23
  product container cont5
  event ev1() severity activity high format "e"
  output port po6: [2] P23
  sync command cmd16(a0: string)
  product record rec4: F32 array
  event ev14() severity warning low format "e"
  sync command cmd14()
  output port po3: [2] M.P22
  telemetry ch3: K.A15
  output port po15: [6] M.P22
  event ev7(a0: K.S16, a1: K.S1) severity diagnostic format "e {} {}"
  product container cont1
  event ev8() severity warning low format "e"
  event ev9(a0: K.S16) severity activity high format "e {}"
  output port po4: [3] M.P22
  sync command cmd13()
  output port po2: P23
  event ev6() severity diagnostic format "e"
  product container cont2
  product container cont10
  sync command cmd6(a0: U16, a1: S17)
  event ev16(a0: M.A7) severity diagnostic format "e {}"
  param prm14: F32 default 1
  product container cont9
  event ev4(a0: M.S19, a1: I8) severity warning low format "e {} {}"
  output port po16: [3] M.P22
  product container cont6
}
module M {
module N {
queued component C31 {
  product request port productRequestOut
  sync product recv port productRecvIn
  time get port timeGetOut
  text event port textEventOut
  command resp port cmdResponseOut
  product send port productSendOut
  param get port prmGetOut
  command recv port cmdIn
  param set port prmSetOut
  telemetry port tlmOut
  command reg port cmdRegOut
  product get port productGetOut
  event port eventOut
  state machine instance smi2: K.SM24
  guarded command cmd0(a0: U8)
  product record rec1: U8
  param prm7: I64 default 1
  telemetry ch12: U32 update on change
  guarded input port pi3: [1] P23
  telemetry ch1: F32
  output port po2: [3] M.P22
  telemetry ch4: U16
  output port po1: M.P22
  param prm3: I32 default 1
  event ev2() severity diagnostic format "e"
  param prm8: U64 default 1
  product record rec0: M.N.S5
  telemetry ch2: I64 update on change
  telemetry ch9: I8 update on change
  state machine instance smi3: K.SM24
  product record rec4: I32
  output port po8: P23
  event ev3() severity activity high format "e"
  event ev6() severity warning low format "e"
  param prm4: U16 default 1
  telemetry ch13: M.BBS9 update on change
  product record rec3: I8
  event ev1() severity activity high format "e"
  state machine instance smi1: K.SM24
  telemetry ch0: I32
  param prm6: I16 default 1
  internal port ip2(a0: F64)
  telemetry ch14: K.S1
  param prm1: I64 default 1
  async input port pi6: P23
  telemetry ch7: bool
  output port po4: [1] P23
  telemetry ch6: F32 update on change
  async input port pi0: [2] P23
  param prm0: I16 default 1
  event ev4(a0: K.S1) severity warning low format "e {}"
  internal port ip0()
  telemetry ch5: I16
  internal port ip3(a0: I64, a1: M.S10)
  telemetry ch16: F64 update on change
  state machine instance smi4: K.SM24
  product container cont2
  telemetry ch3: S17 update on change
  output port po7: [3] P23
  telemetry ch8: I16
  event ev0(a0: I8) severity warning low format "e {}"
  telemetry ch15: M.BBS9 update on change
  async command cmd1()
  internal port ip4(a0: I16, a1: M.A6)
  internal port ip1(a0: I64, a1: M.S10)
  product container cont1
  state machine instance smi0: K.SM24
  product container cont3
  product record rec2: U32
  event ev5() severity warning low format "e"
  param prm2: U32 default 1
  guarded input port pi5: M.P22
  product container cont0
  param prm5: F32 default 1
  telemetry ch10: U64
  telemetry ch11: M.N.A21
}
}
}
module K {
active component C32 {
  time get port timeGetOut
  product get port productGetOut
  param set port prmSetOut
  event port eventOut
  product request port productRequestOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  param get port prmGetOut
  command resp port cmdResponseOut
  command recv port cmdIn
  product send port productSendOut
  command reg port cmdRegOut
  text event port textEventOut
  sync input port pi0: [6] P23
  guarded input port pi1: [3] P23
  output port po2: [6] M.P22
  sync input port pi3: [2] P23
  async input port pi4: [6] M.P22
  guarded input port pi5: [1] M.P22
  output port po6: [3] P23
  output port po7: P23
  output port po8: M.P22
  output port po9: [2] P23
  output port po10: [3] P23
  output port po11: [3] M.P22
  async input port pi12: [6] P23
  output port po13: [2] P23
  guarded input port pi14: M.P22
  output port po15: [6] M.P22
  output port po16: M.P22
  output port po17: M.P22
  output port po18: M.P22
  output port po19: M.P22
  async input port pi20: M.P22
  output port po21: [3] M.P22
  guarded input port pi22: [6] P23
  output port po23: M.P22
  guarded input port pi24: M.P22
  output port po25: P23
  async input port pi26: [6] M.P22
  async input port pi27: [3] M.P22
  output port po28: [2] M.P22
  guarded input port pi29: P23
  output port po30: [1] M.P22
  async input port pi31: [1] P23
  async input port pi32: [6] M.P22
  sync input port pi33: [1] P23
  import If25
  telemetry ch0: M.A7 id 0x0 update on change
  telemetry ch1: I16 update on change
  telemetry ch2: M.S10 id 0x6
  telemetry ch3: K.S16 id 0x9 update on change
  telemetry ch4: U16 id 0xC update on change
  telemetry ch5: I8 id 0xF update on change
  telemetry ch6: U64
  telemetry ch7: I32
  telemetry ch8: U16 id 0x18 update on change
  telemetry ch9: I32
  telemetry ch10: U16 update on change
  telemetry ch11: F64 id 0x21
  telemetry ch12: I32 id 0x24 update on change
  telemetry ch13: string id 0x27
  telemetry ch14: M.N.A21
  telemetry ch15: I32 id 0x2D
  telemetry ch16: U8 id 0x30
  event ev0() severity activity high id 0x0 format "e"
  event ev1(a0: M.BBS9, a1: M.S19) severity activity high format "e {} {}"
  event ev2(a0: M.S19, a1: F64) severity diagnostic format "e {} {}"
  async command cmd0()
  sync command cmd1(a0: M.A6)
  guarded command cmd2(a0: I64, a1: M.BBS9)
  sync command cmd3(a0: K.A15)
  sync command cmd4(a0: M.N.A21, a1: K.S1)
  guarded command cmd5(a0: S17, a1: S20)
  guarded command cmd6(a0: K.A15, a1: M.S19)
  guarded command cmd7(a0: S20)
  async command cmd8(a0: M.BBS9, a1: M.BBS11)
  guarded command cmd9()
  async command cmd10(a0: bool, a1: M.S19)
  sync command cmd11(a0: M.A6, a1: M.N.A21)
  param prm0: U32 default 1 id 0x0
  param prm1: I32 default 1
  param prm2: U32 default 1
  param prm3: I64 default 1
  param prm4: I32 default 1 id 0xC
  param prm5: U16 default 1 id 0xF
  param prm6: I64 default 1 id 0x12
  param prm7: I64 default 1 id 0x15
  param prm8: U16 default 1
  param prm9: U64 default 1 id 0x1B
  param prm10: U32 default 1
  param prm11: I16 default 1 id 0x21
  param prm12: U8 default 1
  param prm13: I16 default 1
  param prm14: F32 default 1 id 0x2A
  param prm15: I16 default 1
  param prm16: F32 default 1 id 0x30
  product record rec0: M.BBS11 array
  product record rec1: I64 id 0x3
  product record rec2: K.S16 id 0x6
  product record rec3: M.A18 array id 0x9
  product record rec4: U64 id 0xC
  product record rec5: U32 array id 0xF
  product record rec6: M.BBS11
  product record rec7: S17 array id 0x15
  product record rec8: bool
  product record rec9: M.S10
  product record rec10: M.A7 id 0x1E
  product record rec11: U16
  product record rec12: F64
  product record rec13: I8
  product record rec14: M.A7 id 0x2A
  product record rec15: M.BBS9
  product record rec16: U8
  product container cont0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4
  product container cont5 id 0xF
  product container cont6
  product container cont7 id 0x15
  product container cont8
  product container cont9
  product container cont10
  product container cont11
  product container cont12 id 0x24
  product container cont13
  product container cont14
  product container cont15
  product container cont16
  internal port ip0()
  state machine instance smi0: K.SM24
  match po2 with pi22
  match po6 with pi27
  match po7 with pi33
  match po8 with pi24
  match po10 with pi27
  match po11 with pi1
  match po13 with pi3
  match po19 with pi31
  match po21 with pi27
  match po23 with pi20
  match x0o0 with pi1
}
}
active component C33 {
  sync product recv port productRecvIn
  command recv port cmdIn
  time get port timeGetOut
  text event port textEventOut
  command reg port cmdRegOut
  param get port prmGetOut
  product request port productRequestOut
  event port eventOut
  param set port prmSetOut
  product get port productGetOut
  command resp port cmdResponseOut
  telemetry port tlmOut
  product send port productSendOut
  product container cont0
  param prm10: I8 default 1
  state machine instance smi2: K.SM24
  product record rec2: M.A6 array
  product container cont2
  param prm1: F64 default 1
  sync input port pi10: [6] P23
  product container cont3
  param prm0: U8 default 1
  param prm8: U8 default 1
  param prm11: U8 default 1
  param prm13: U8 default 1
  product record rec5: S17 array
  output port po9: [2] M.P22
  param prm3: I16 default 1
  product container cont1
  product record rec4: M.BBS9
  output port po3: [1] P23
  event ev5(a0: M.N.S5) severity diagnostic format "e {}"
  param prm14: U32 default 1
  output port po1: [2] M.P22
  import K.If27
  state machine instance smi1: K.SM24
  param prm6: U64 default 1
  output port po0: M.P22
  state machine instance smi0: K.SM24
  event ev3(a0: U32, a1: M.N.S14) severity diagnostic format "e {} {}"
  event ev0(a0: M.A18, a1: M.BBS11) severity activity high format "e {} {}"
  output port po2: [2] P23
  param prm5: U32 default 1
  guarded input port pi7: [1] P23
  output port po12: M.P22
  output port po8: [2] P23
  event ev2(a0: I16, a1: I8) severity activity high format "e {} {}"
  sync command cmd3(a0: string size 25)
  telemetry ch0: F64 update on change
  product record rec7: U16 array
  telemetry ch2: I16
  product record rec3: I64 array
  product record rec8: M.BBS9
  sync command cmd1()
  param prm7: U8 default 1
  product record rec6: S17
  param prm15: U32 default 1
  output port po4: [2] P23
  param prm9: U16 default 1
  param prm16: U64 default 1
  event ev4(a0: M.N.A21, a1: M.A6) severity activity high format "e {} {}"
  sync input port pi13: [1] P23
  guarded command cmd0(a0: M.N.S14)
  sync input port pi11: [2] M.P22
  async input port pi16: [2] P23
  param prm2: F32 default 1
  event ev1() severity diagnostic format "e"
  param prm12: I32 default 1
  async input port pi15: [6] M.P22
  output port po14: [2] P23
  internal port ip0(a0: I64)
  param prm4: F32 default 1
  product record rec1: K.S16
  product record rec0: M.A6 array
  telemetry ch1: F64
  product container cont4
  sync input port pi5: M.P22
  state machine instance smi4: K.SM24
  output port po6: P23
  sync command cmd2(a0: M.A6, a1: K.A15)
  state machine instance smi3: K.SM24
}
module M {
queued component BBC34 {
  telemetry port tlmOut
  param get port prmGetOut
  product request port productRequestOut
  command reg port cmdRegOut
  product get port productGetOut
  command resp port cmdResponseOut
  product send port productSendOut
  event port eventOut
  text event port textEventOut
  sync product recv port productRecvIn
  time get port timeGetOut
  param set port prmSetOut
  command recv port cmdIn
  async input port pi0: [3] M.P22
  async input port pi1: [6] P23
  output port po2: M.P22
  guarded input port pi3: P23
  output port po4: P23
  telemetry ch0: I16 id 0x0 update on change
  telemetry ch1: I64 id 0x3 update on change
  telemetry ch2: U32 id 0x6 update on change
  telemetry ch3: U16 update on change
  telemetry ch4: U16 id 0xC
  event ev0() severity activity high format "e"
  event ev1(a0: I32, a1: K.A15) severity activity high id 0x3 format "e {} {}"
  event ev2(a0: I64, a1: K.S1) severity diagnostic id 0x6 format "e {} {}"
  event ev3() severity warning low id 0x9 format "e"
  guarded command cmd0()
  async command cmd1(a0: M.N.A21, a1: U64)
  guarded command cmd2(a0: K.A15)
  guarded command cmd3(a0: bool, a1: F32)
  guarded command cmd4()
  sync command cmd5()
  async command cmd6(a0: M.N.S14, a1: M.A6)
  async command cmd7(a0: bool)
  guarded command cmd8(a0: bool)
  sync command cmd9(a0: S20)
  async command cmd10(a0: S20)
  guarded command cmd11()
  sync command cmd12(a0: I16)
  async command cmd13()
  sync command cmd14(a0: M.N.A21)
  async command cmd15(a0: U16)
  guarded command cmd16()
  async command cmd17()
  sync command cmd18()
  async command cmd19(a0: M.BBS11)
  sync command cmd20(a0: S17, a1: M.BBS11)
  guarded command cmd21(a0: S20, a1: M.S19)
  async command cmd22(a0: U64, a1: M.A6)
  async command cmd23(a0: M.A6)
  async command cmd24()
  async command cmd25(a0: M.N.S14, a1: M.S19)
  async command cmd26(a0: U8, a1: I16)
  sync command cmd27(a0: M.N.A21, a1: I8)
  guarded command cmd28()
  sync command cmd29()
  async command cmd30()
  async command cmd31()
  guarded command cmd32(a0: F64, a1: M.BBS9)
  async command cmd33()
  param prm0: U32 default 1 id 0x0
  param prm1: F64 default 1
  param prm2: F64 default 1
  param prm3: U16 default 1
  param prm4: U64 default 1
  param prm5: I16 default 1
  param prm6: U32 default 1
  param prm7: U8 default 1
  param prm8: I16 default 1
  param prm9: U32 default 1 id 0x1B
  param prm10: U64 default 1
  param prm11: U16 default 1 id 0x21
  param prm12: F64 default 1 id 0x24
  param prm13: U32 default 1 id 0x27
  param prm14: F32 default 1 id 0x2A
  param prm15: I32 default 1
  param prm16: I32 default 1
  product record rec0: I16 id 0x0
  product container cont0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10 id 0x1E
  product container cont11
  product container cont12 id 0x24
  product container cont13
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16
  internal port ip0(a0: U64, a1: U64)
  internal port ip1(a0: S20, a1: M.BBS9)
  internal port ip2()
  internal port ip3(a0: K.A15, a1: M.N.A21)
  internal port ip4()
  state machine instance smi0: K.SM24
  state machine instance smi1: K.SM24
  state machine instance smi2: K.SM24
  state machine instance smi3: K.SM24
  state machine instance smi4: K.SM24
  state machine instance smi5: K.SM24
  state machine instance smi6: K.SM24
  state machine instance smi7: K.SM24
  state machine instance smi8: K.SM24
}
}
module M {
module N {
passive component C35 {
  product request port productRequestOut
  sync product recv port productRecvIn
  param get port prmGetOut
  time get port timeGetOut
  text event port textEventOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  param set port prmSetOut
  product send port productSendOut
  command reg port cmdRegOut
  event port eventOut
  command recv port cmdIn
  product get port productGetOut
  output port po0: [1] M.P22
  sync input port pi1: P23
  output port po2: [2] P23
  output port po3: [2] P23
  guarded input port pi4: [3] P23
  output port po5: [6] P23
  output port po6: M.P22
  output port po7: M.P22
  output port po8: [2] P23
  output port po9: [2] M.P22
  sync input port pi10: [3] M.P22
  output port po11: [6] M.P22
  sync input port pi12: P23
  output port po13: P23
  output port po14: [2] M.P22
  output port po15: [6] P23
  sync input port pi16: [6] M.P22
  import M.If26
  telemetry ch0: S17 update on change
  telemetry ch1: S20 id 0x3
  telemetry ch2: I16 id 0x6
  telemetry ch3: F32 update on change
  telemetry ch4: M.S10 id 0xC update on change
  telemetry ch5: I16
  telemetry ch6: I32 id 0x12 update on change
  telemetry ch7: U32 update on change
  telemetry ch8: string id 0x18 update on change
  telemetry ch9: F64 update on change
  telemetry ch10: bool update on change
  telemetry ch11: M.A18 id 0x21 update on change
  telemetry ch12: K.S1 id 0x24
  telemetry ch13: F64 id 0x27
  telemetry ch14: I64
  telemetry ch15: M.BBS11 id 0x2D
  telemetry ch16: F32 id 0x30
  event ev0() severity warning low id 0x0 format "e"
  event ev1() severity activity high id 0x3 format "e"
  event ev2() severity diagnostic id 0x6 format "e"
  event ev3() severity diagnostic id 0x9 format "e"
  event ev4(a0: U64, a1: U64) severity diagnostic format "e {} {}"
  event ev5(a0: F64, a1: F64) severity activity high format "e {} {}"
  event ev6(a0: I32) severity warning low format "e {}"
  event ev7(a0: M.A18, a1: S20) severity activity high id 0x15 format "e {} {}"
  event ev8(a0: I32) severity activity high id 0x18 format "e {}"
  event ev9(a0: M.S19) severity activity high id 0x1B format "e {}"
  event ev10(a0: S17) severity activity high format "e {}"
  event ev11() severity activity high id 0x21 format "e"
  event ev12() severity warning low format "e"
  event ev13() severity warning low format "e"
  event ev14(a0: S20, a1: F64) severity warning low id 0x2A format "e {} {}"
  event ev15(a0: M.A6, a1: M.N.S5) severity diagnostic id 0x2D format "e {} {}"
  event ev16(a0: M.A18, a1: M.N.A21) severity warning low format "e {} {}"
  sync command cmd0(a0: bool)
  guarded command cmd1(a0: K.A15, a1: I8)
  sync command cmd2(a0: S17)
  guarded command cmd3(a0: bool)
  guarded command cmd4(a0: bool)
  guarded command cmd5(a0: K.S1)
  param prm0: I16 default 1
  param prm1: F32 default 1 id 0x3
  param prm2: F32 default 1 id 0x6
  param prm3: I8 default 1
  param prm4: I32 default 1 id 0xC
  param prm5: U64 default 1 id 0xF
  param prm6: I64 default 1 id 0x12
  param prm7: U8 default 1
  param prm8: I32 default 1
  param prm9: F64 default 1 id 0x1B
  param prm10: U8 default 1
  param prm11: I16 default 1
  param prm12: U32 default 1
  param prm13: F64 default 1
  param prm14: U64 default 1
  param prm15: I32 default 1 id 0x2D
  param prm16: I64 default 1
  product record rec0: I16
  product record rec1: U32 id 0x3
  product record rec2: I8
  product record rec3: K.S16
  product record rec4: I16 array
  product container cont0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8
  product container cont9
  product container cont10 id 0x1E
  product container cont11 id 0x21
  product container cont12
  product container cont13
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16 id 0x30
}
}
}
module M {
instance i37: M.BBC34 base id 0x20000 queue size 10
}
module M {
module N {
instance i38: K.C32 base id 0x30000 queue size 10 stack size 1024 priority 5
}
}
instance i39: K.C32 base id 0x40000 queue size 10 stack size 1024 priority 5
module M {
instance i40: M.BBC34 base id 0x50000 queue size 10
}
module M {
instance i41: C33 base id 0x60000 queue size 10 stack size 1024 priority 5
}
module M {
instance i43: M.N.C35 base id 0x80000
}
module M {
module N {
deployment topology Top47 {
  instance i42
  import M.Top46
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  connections G0 {
    i42.x0o1[0] -> i42.pi11
    i42.po14 -> i42.pi7
    i42.x2o3 -> i42.x0i2[2]
  }
  connections G1 {
    i42.x2o4 -> i42.pi15[3]
    i42.x0o0[0] -> i42.pi13[0]
    i42.po12 -> i42.pi5[0]
    i42.po14 -> i42.pi13[0]
    i42.po9[0] -> i42.x0i2
    i42.x2o4[1] -> i42.pi5
  }
}
}
}
module M {
module N {
deployment topology Top48 {
  instance i39
  instance M.i36
  instance M.i40
  instance M.i43
  instance M.N.i38
  import M.Top46
  instance i42
  instance M.i41
  instance M.i37
  instance M.N.i44
  telemetry packets PS0 {
    packet Pk0 id 0 group 3 {
      M.N.i38.ch11
      i39.ch9
      M.N.i38.ch13
      M.i43.ch8
      M.i43.ch16
      M.i37.ch3
      M.i43.ch3
      i39.ch8
      M.N.i38.ch12
      M.i41.ch1
      M.N.i44.ch13
      M.N.i38.ch10
      i39.ch13
      M.N.i38.ch14
      M.i36.ch3
      i39.ch15
      M.i40.ch3
      M.i43.ch9
      i39.ch2
      M.i37.ch4
      M.i43.ch6
      M.i36.ch10
      M.i43.ch2
    }
    packet Pk1 group 3 {
      M.N.i38.ch7
      M.N.i44.ch0
      M.N.i44.ch9
      M.N.i44.ch4
      i39.ch16
      M.N.i38.ch3
      M.N.i44.ch15
      M.i36.ch14
      M.N.i44.ch16
      M.i43.ch1
      M.N.i44.ch7
      M.N.i44.ch10
      i39.ch14
      i42.ch2
      M.i43.ch12
      i39.ch11
      M.N.i44.ch6
      M.i43.ch14
      M.N.i38.ch5
      M.i36.ch12
      M.i43.ch10
      M.N.i38.ch16
      M.N.i38.ch6
      M.N.i38.ch3
    }
    packet Pk2 group 2 {
      M.i43.ch0
      M.N.i38.ch4
      M.i36.ch11
      M.i36.ch1
      M.N.i44.ch12
      i42.ch0
      i39.ch12
      M.i37.ch1
      M.N.i38.ch0
      M.i37.ch2
      M.i36.ch6
      i39.ch3
      M.i37.ch0
      M.N.i44.ch2
      M.N.i44.ch14
      M.N.i38.ch1
      i42.ch1
      M.i36.ch2
      M.i43.ch5
      M.i40.ch0
      M.N.i44.ch3
      i39.ch7
      M.i40.ch1
    }
    packet Pk3 group 1 {
      M.i36.ch4
      M.i36.ch13
      M.N.i44.ch11
      M.i43.ch4
      i39.ch0
      M.i43.ch15
      M.N.i44.ch5
      M.i36.ch5
      M.i41.ch2
      i39.ch6
      M.i41.ch0
      i39.ch5
      M.i36.ch15
      i39.ch10
      M.N.i38.ch8
      M.i40.ch2
      M.i36.ch8
      M.i43.ch7
      M.N.i38.ch9
      M.i40.ch4
      M.i43.ch11
      i39.ch1
    }
  } omit {
    M.N.i44.ch8
    M.N.i38.ch2
    M.N.i44.ch1
    M.i36.ch7
    M.i36.ch9
    M.N.i38.ch15
    M.i43.ch13
    i39.ch4
    M.i36.ch0
    M.i36.ch16
  }
}
}
}
