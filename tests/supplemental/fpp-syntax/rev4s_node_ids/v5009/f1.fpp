module M {
dictionary struct S4 { f1: [1] F64, f0: bool }
}
module M {
passive component C18 {
  product get port productGetOut
  command recv port cmdIn
  text event port textEventOut
  product request port productRequestOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  event port eventOut
  param set port prmSetOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  time get port timeGetOut
  param get port prmGetOut
  product send port productSendOut
  sync input port pi0: P14
  output port po1: P14
  guarded input port pi2: [6] P14
  sync input port pi3: [2] P14
  guarded input port pi4: [2] P14
  output port po5: [2] P14
  output port po6: [6] P14
  output port po7: [6] P14
  sync input port pi8: P14
  guarded input port pi9: [3] P14
  guarded input port pi10: [1] P14
  output port po11: [3] P14
  output port po12: P14
  output port po13: [6] P14
  guarded input port pi14: [3] P14
  output port po15: [2] P14
  guarded input port pi16: [3] P14
  guarded input port pi17: P14
  sync input port pi18: [2] P14
  guarded input port pi19: P14
  guarded input port pi20: [2] P14
  output port po21: [3] P14
  guarded input port pi22: [3] P14
  sync input port pi23: P14
  sync input port pi24: [3] P14
  sync input port pi25: [6] P14
  output port po26: [1] P14
  output port po27: [3] P14
  guarded input port pi28: [6] P14
  output port po29: [6] P14
  output port po30: [1] P14
  output port po31: [3] P14
  sync input port pi32: [1] P14
  import If16
  telemetry ch0: I16
  telemetry ch1: M.S1 id 0x3 update on change
  telemetry ch2: M.S4 id 0x6 update on change
  telemetry ch3: U8
  telemetry ch4: M.S4 update on change
  telemetry ch5: S13 id 0xF
  telemetry ch6: U16 id 0x12
  telemetry ch7: U16 update on change
  telemetry ch8: F32 id 0x18
  telemetry ch9: M.N.T11 update on change
  telemetry ch10: I8 id 0x1E
  telemetry ch11: F32 id 0x21
  telemetry ch12: M.N.T8 update on change
  telemetry ch13: M.E6 id 0x27
  telemetry ch14: F64
  telemetry ch15: I8
  telemetry ch16: U16 id 0x30 update on change
  telemetry ch17: I16 id 0x33
  telemetry ch18: F32 id 0x36
  telemetry ch19: I16 id 0x39
  telemetry ch20: U8 id 0x3C
  telemetry ch21: bool id 0x3F
  telemetry ch22: M.S4
  telemetry ch23: U16 update on change
  telemetry ch24: I8 id 0x48 update on change
  telemetry ch25: bool id 0x4B
  telemetry ch26: I32 update on change
  telemetry ch27: I16
  telemetry ch28: S13 id 0x54
  telemetry ch29: U16 id 0x57
  telemetry ch30: U32 update on change
  telemetry ch31: U32 id 0x5D update on change
  telemetry ch32: U32
  event ev0(a0: F32) severity activity high format "e {}"
  event ev1() severity warning low id 0x3 format "e"
  event ev2(a0: M.N.T8) severity activity high id 0x6 format "e {}"
  sync command cmd0(a0: I32)
  sync command cmd1(a0: U16, a1: M.A5)
  guarded command cmd2()
  guarded command cmd3()
  guarded command cmd4(a0: M.S4, a1: M.S4)
  sync command cmd5(a0: M.S4)
  param prm0: U64 default 1
  param prm1: U32 default 1 id 0x3
  param prm2: U8 default 1
  product record rec0: S13 id 0x0
  product record rec1: I16
  product container cont0
  product container cont1
  product container cont2
  product container cont3
  product container cont4
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8
  product container cont9 id 0x1B
  product container cont10
  product container cont11
  product container cont12 id 0x24
  product container cont13 id 0x27
  product container cont14 id 0x2A
  product container cont15
  product container cont16 id 0x30
  product container cont17
  product container cont18
  product container cont19 id 0x39
  product container cont20 id 0x3C
  product container cont21
  product container cont22 id 0x42
  product container cont23
  product container cont24
  product container cont25
  product container cont26 id 0x4E
  product container cont27 id 0x51
  product container cont28
  product container cont29 id 0x57
  product container cont30 id 0x5A
  product container cont31
  product container cont32 id 0x60
}
}
module M {
module N {
constant c3 = 41
}
}
module M {
dictionary array A10 = [6] M.N.T8
}
module M {
module N {
dictionary type T11 = M.A10
}
}
