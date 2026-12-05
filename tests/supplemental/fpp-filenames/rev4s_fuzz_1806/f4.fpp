dictionary struct AaS2 { f3: F32, f4: M.E1, f2: [2] F32, f1: [3] I64, f0: [3] I8 }
module M {
dictionary enum E5: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16, K17, K18, K19, K20, K21, K22, K23, K24, K25, K26, K27, K28, K29, K30, K31, K32, K33 }
}
module M {
constant c6 = 47
}
module M {
array A10 = [7] F32
}
module M {
constant c17 = [0]
}
module M {
port P21(a0: M.E5)
}
module M {
port P23(a0: U16, a1: M.E5)
}
module M {
interface If28 {
  sync input port x1i0: [6] M.P21
  output port x1o1: M.P21
  output port x1o2: [6] M.P20
  output port x1o3: [6] M.P25
  guarded input port x1i4: M.P21
  import M.If27
}
}
module M {
active component C32 {
  telemetry port tlmOut
  param get port prmGetOut
  product request port productRequestOut
  command resp port cmdResponseOut
  text event port textEventOut
  param set port prmSetOut
  sync product recv port productRecvIn
  event port eventOut
  product get port productGetOut
  command reg port cmdRegOut
  product send port productSendOut
  command recv port cmdIn
  time get port timeGetOut
  output port po0: [3] M.P23
  output port po1: [2] M.P22
  import M.If27
  async command NOP
  telemetry ch0: U64 update on change
  telemetry ch1: I32 id 0x3
  telemetry ch2: F32
  telemetry ch3: M.A10 update on change
  telemetry ch4: I64 update on change
  event ev0(a0: M.N.S15, a1: I16) severity activity high format "e {} {}"
  event ev1() severity diagnostic id 0x3 format "e"
  event ev2(a0: M.E13, a1: I8) severity warning low format "e {} {}"
  event ev3(a0: M.E1, a1: M.E1) severity warning low format "e {} {}"
  event ev4(a0: F32, a1: M.E1) severity diagnostic id 0xC format "e {} {}"
  event ev5() severity diagnostic format "e"
  event ev6(a0: string, a1: K.E4) severity diagnostic id 0x12 format "e {} {}"
  event ev7(a0: string, a1: F64) severity diagnostic id 0x15 format "e {} {}"
  event ev8() severity diagnostic format "e"
  event ev9(a0: F32, a1: U64) severity diagnostic id 0x1B format "e {} {}"
  event ev10() severity warning low id 0x1E format "e"
  event ev11() severity activity high id 0x21 format "e"
  event ev12(a0: bool, a1: S7) severity activity high id 0x24 format "e {} {}"
  event ev13(a0: AaS9) severity activity high format "e {}"
  event ev14() severity diagnostic id 0x2A format "e"
  event ev15() severity warning low format "e"
  event ev16(a0: K.E4) severity activity high id 0x30 format "e {}"
  async command cmd0()
  param prm0: U64 default 1 id 0x0
  param prm1: U16 default 1
  param prm2: U64 default 1
  product record rec0: S7 array
  product record rec1: U8
  product record rec2: M.E13
  product record rec3: M.A10
  product record rec4: M.E1 array id 0xC
  product container cont0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8 id 0x18
  product container cont9
  product container cont10 id 0x1E
  product container cont11
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15 id 0x2D
  product container cont16 id 0x30
  product container cont17 id 0x33
  product container cont18
  product container cont19 id 0x39
  product container cont20 id 0x3C
  product container cont21
  product container cont22 id 0x42
  product container cont23 id 0x45
  product container cont24
  product container cont25
  product container cont26
  product container cont27 id 0x51
  product container cont28 id 0x54
  product container cont29 id 0x57
  product container cont30
  product container cont31
  product container cont32
  internal port ip0(a0: I16)
  internal port ip1()
  internal port ip2()
  internal port ip3(a0: K.E4, a1: M.E5)
  internal port ip4()
}
}
module M {
instance i41: K.C33 base id 0x70000 queue size 10 stack size 1024 priority 5
}
