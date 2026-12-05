constant Aac2 = 22
module M {
constant c3 = 57
}
module M {
module N {
constant c4 = 7
}
}
module M {
dictionary type BBT10 = K.T6
}
module M {
dictionary constant c11 = 6
}
module M {
module N {
dictionary struct S12 { f3: I64, f0: U16, f2: M.BBT10, f1: [1] U32, f4: [2] S8 }
}
}
module M {
interface If17 {
  output port x1o0: [2] P14
  output port x1o1: [6] P13
  guarded input port x1i2: [3] P14
  guarded input port x1i3: [6] P13
  guarded input port x1i4: P14
}
}
passive component C19 {
  time get port timeGetOut
  command resp port cmdResponseOut
  product request port productRequestOut
  command reg port cmdRegOut
  event port eventOut
  param set port prmSetOut
  text event port textEventOut
  product send port productSendOut
  telemetry port tlmOut
  sync product recv port productRecvIn
  command recv port cmdIn
  param get port prmGetOut
  product get port productGetOut
  telemetry ch7: F32
  product container cont5
  event ev4(a0: U32, a1: F32) severity warning low format "e {} {}"
  telemetry ch11: U64 update on change
  sync command cmd6(a0: U32, a1: T7)
  telemetry ch5: I8 update on change
  product record rec2: M.N.S12
  param prm4: U8 default 1
  output port po7: [6] P14
  output port po0: [3] P14
  telemetry ch3: F64
  product container cont4
  telemetry ch16: U16 update on change
  param prm0: F32 default 1
  telemetry ch8: I16
  event ev3() severity diagnostic format "e"
  product record rec0: M.N.S12
  event ev1(a0: I32) severity activity high format "e {}"
  product container cont6
  sync command cmd3(a0: S8, a1: T7)
  sync command cmd7(a0: M.BBT10, a1: M.BBT10)
  telemetry ch10: U16
  product container cont2
  telemetry ch12: U16 update on change
  output port po14: P13
  telemetry ch6: I32 update on change
  telemetry ch2: I8
  param prm1: F32 default 1
  telemetry ch4: F64 update on change
  guarded command cmd5()
  output port po16: [6] P14
  telemetry ch1: I64 update on change
  guarded input port pi15: [1] P13
  product record rec3: K.T6
  output port po11: [6] P14
  guarded input port pi1: [2] P14
  output port po13: [3] P14
  telemetry ch15: I32 update on change
  sync input port pi3: [2] P13
  event ev0() severity warning low format "e"
  telemetry ch0: U16
  guarded command cmd0()
  telemetry ch14: I64
  guarded input port pi10: P13
  output port po5: [3] P13
  output port po8: P13
  product container cont3
  sync input port pi12: P13
  sync command cmd2(a0: T7)
  product container cont0
  product record rec1: F64 array
  sync input port pi9: [6] P14
  event ev2(a0: S8) severity warning low format "e {}"
  product container cont8
  product container cont1
  guarded input port pi6: [3] P13
  sync command cmd4()
  telemetry ch13: I64
  product container cont7
  param prm2: F32 default 1
  sync command cmd8(a0: T7, a1: I8)
  output port po2: [3] P13
  guarded command cmd1(a0: I32, a1: U8)
  telemetry ch9: T7
  guarded input port pi4: P13
  param prm3: U8 default 1
  product record rec4: U8 array
}
module K {
instance i21: M.N.C18 base id 0x20000
}
instance i22: M.N.C18 base id 0x30000
instance i24: M.N.C18 base id 0x50000
