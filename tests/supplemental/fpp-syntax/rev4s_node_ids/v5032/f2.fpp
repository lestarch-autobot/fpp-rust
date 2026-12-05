module K {
passive component C20 {
  sync product recv port productRecvIn
  param set port prmSetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  product get port productGetOut
  event port eventOut
  param get port prmGetOut
  text event port textEventOut
  product send port productSendOut
  time get port timeGetOut
  command recv port cmdIn
  product request port productRequestOut
  telemetry port tlmOut
  guarded input port pi0: M.P17
  output port po1: [1] M.P17
  output port po2: M.P18
  output port po3: M.P16
  output port po4: [1] M.P18
  guarded input port pi5: [6] M.P16
  guarded input port pi6: M.P18
  output port po7: [3] M.P18
  guarded input port pi8: [1] M.N.P19
  telemetry ch0: U16 id 0x0
  telemetry ch1: U32 id 0x3
  telemetry ch2: F64 id 0x6 update on change
  telemetry ch3: I16 update on change
  telemetry ch4: I16 id 0xC
  telemetry ch5: U16
  telemetry ch6: I64 id 0x12 update on change
  event ev0() severity warning low id 0x0 format "e"
  event ev1(a0: U64) severity diagnostic id 0x3 format "e {}"
  event ev2() severity diagnostic format "e"
  event ev3(a0: I32, a1: bool) severity activity high format "e {} {}"
  event ev4(a0: F64, a1: M.E15) severity diagnostic id 0xC format "e {} {}"
  event ev5(a0: T5) severity warning low id 0xF format "e {}"
  sync command cmd0(a0: K.S1, a1: U32)
  sync command cmd1(a0: M.A7, a1: bool)
  guarded command cmd2(a0: I64)
  sync command cmd3(a0: string)
  guarded command cmd4(a0: M.S13, a1: U64)
  guarded command cmd5()
  guarded command cmd6(a0: M.A11)
  param prm0: U64 default 1
  param prm1: I64 default 1 id 0x3
  param prm2: I8 default 1 id 0x6
  param prm3: U8 default 1
  product record rec0: I32 array
  product record rec1: K.S1 array id 0x3
  product record rec2: bool array id 0x6
  product record rec3: I32 id 0x9
  product record rec4: M.A11 id 0xC
  product record rec5: M.A11 id 0xF
  product record rec6: K.S1
  product container cont0 id 0x0
  product container cont1
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5 id 0xF
  product container cont6
}
}
module M {
module N {
port P19()
}
}
dictionary array A14 = [K.c4 + 1] E2
