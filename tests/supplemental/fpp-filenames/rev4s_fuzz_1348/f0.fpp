module M {
module N {
dictionary constant c1 = 4
}
}
module M {
module N {
enum E2: U8 { K0 }
}
}
module M {
passive component C12 {
  command resp port cmdResponseOut
  command recv port cmdIn
  product request port productRequestOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  product send port productSendOut
  event port eventOut
  command reg port cmdRegOut
  param set port prmSetOut
  text event port textEventOut
  time get port timeGetOut
  product get port productGetOut
  param get port prmGetOut
  param prm4: I8 default 1
  telemetry ch11: M.N.E2
  param prm5: I64 default 1
  event ev1(a0: M.E4, a1: I32) severity activity high format "e {} {}"
  guarded input port pi7: [6] M.P8
  product container cont29
  product container cont20
  guarded command cmd1(a0: M.E4, a1: K.S7)
  product container cont16
  product container cont1
  product container cont18
  event ev4(a0: I8) severity diagnostic format "e {}"
  guarded command cmd5(a0: I8)
  event ev10() severity activity high format "e"
  param prm0: U16 default 1
  telemetry ch4: bool
  product container cont27
  telemetry ch8: U16 update on change
  product container cont23
  product container cont17
  telemetry ch10: I64
  product container cont15
  event ev5() severity diagnostic format "e"
  telemetry ch2: F32 update on change
  telemetry ch1: I32 update on change
  product container cont33
  output port po8: M.P8
  event ev8(a0: U32) severity warning low format "e {}"
  telemetry ch6: U32 update on change
  output port po6: M.P8
  product container cont0
  telemetry ch0: U64
  telemetry ch7: I64 update on change
  event ev9(a0: I32, a1: M.N.E2) severity warning low format "e {} {}"
  product record rec0: U64
  param prm2: I16 default 1
  product container cont3
  output port po2: [3] M.P8
  telemetry ch3: I8 update on change
  product container cont32
  sync input port pi5: [2] M.P8
  param prm11: U16 default 1
  product container cont21
  product container cont28
  product container cont13
  param prm15: I32 default 1
  event ev7(a0: K.S7) severity diagnostic format "e {}"
  output port po4: [3] M.P8
  param prm9: U8 default 1
  event ev11(a0: K.S7, a1: F64) severity activity high format "e {} {}"
  product container cont11
  sync command cmd0()
  param prm12: U8 default 1
  product record rec1: K.S7 array
  param prm13: I64 default 1
  param prm10: U8 default 1
  telemetry ch5: I32 update on change
  output port po0: M.P8
  param prm14: F64 default 1
  guarded input port pi10: [6] M.P8
  product container cont12
  param prm3: I16 default 1
  guarded command cmd2(a0: K.S7, a1: U64)
  product container cont7
  product container cont19
  product container cont9
  guarded command cmd6(a0: F32)
  sync command cmd4()
  param prm6: I16 default 1
  output port po1: [2] M.P8
  product container cont2
  param prm7: I64 default 1
  param prm8: I32 default 1
  event ev0(a0: F32) severity warning low format "e {}"
  param prm16: I8 default 1
  guarded input port pi3: M.P8
  product container cont14
  product container cont8
  product container cont22
  product container cont25
  guarded input port pi9: [2] M.P8
  product container cont26
  sync input port pi11: [3] M.P8
  product container cont31
  event ev6() severity activity high format "e"
  product container cont6
  telemetry ch9: U8
  product container cont10
  event ev2(a0: F32) severity diagnostic format "e {}"
  param prm1: U16 default 1
  sync command cmd3(a0: M.E4)
  product container cont5
  event ev3(a0: F64, a1: I8) severity warning low format "e {} {}"
  product container cont4
  product container cont30
  product container cont24
}
}
module M {
instance BBi20: M.C13 base id 0x70000
}
module M {
constant c3 = 4
}
module M {
module N {
instance i34: M.C13 base id 0x150000
}
}
module M {
module N {
constant c5 = "x"
}
}
module M {
instance i24: M.C13 base id 0xB0000
}
module M {
instance i27: M.C12 base id 0xE0000
}
instance i29: M.C12 base id 0x100000
module K {
instance i25: M.C12 base id 0xC0000
}
module M {
instance i23: M.C13 base id 0xA0000
}
module M {
interface If10 {
  guarded input port x0i0: M.P8
  guarded input port x0i1: M.P8
  output port x0o2: [2] M.P8
  sync input port x0i3: [6] M.P8
  guarded input port x0i4: [3] M.P8
  guarded input port x0i5: [3] M.P8
  guarded input port x0i6: M.P8
  sync input port x0i7: [1] M.P8
  sync input port x0i8: M.P8
  guarded input port x0i9: M.P8
  sync input port x0i10: M.P8
  guarded input port x0i11: [3] M.P8
}
}
