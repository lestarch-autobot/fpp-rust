module K {
constant c4 = 29
}
passive component C23 {
  command reg port cmdRegOut
  product request port productRequestOut
  param set port prmSetOut
  telemetry port tlmOut
  param get port prmGetOut
  text event port textEventOut
  command recv port cmdIn
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  product get port productGetOut
  product send port productSendOut
  event port eventOut
  time get port timeGetOut
  param prm1: U16 default 1
  guarded command cmd7()
  telemetry ch0: E8
  output port po1: [2] P14
  guarded command cmd0()
  output port po5: [6] M.BBP15
  event ev7(a0: M.N.A1, a1: M.N.A1) severity diagnostic format "e {} {}"
  event ev4(a0: U16, a1: I16) severity warning low format "e {} {}"
  param prm5: U8 default 1
  product container cont1
  output port po2: [2] K.P12
  event ev3(a0: M.N.A1, a1: E8) severity diagnostic format "e {} {}"
  product record rec3: K.A7
  sync command cmd2(a0: M.S9)
  sync command cmd8()
  product container cont3
  product container cont0
  sync input port pi4: [3] P14
  guarded input port pi6: M.P11
  param prm3: F32 default 1
  guarded command cmd4()
  sync command cmd5(a0: string)
  product record rec1: U64
  sync command cmd1(a0: M.S9)
  sync input port pi0: K.P12
  product record rec2: F64 array
  output port po7: M.P11
  sync command cmd6()
  param prm4: I32 default 1
  param prm0: I64 default 1
  product container cont2
  output port po8: M.BBP15
  sync input port pi3: [6] M.P11
  product record rec0: string
  param prm2: F64 default 1
  product container cont4
  import M.If19
  event ev8() severity activity high format "e"
  event ev6(a0: string size 33) severity diagnostic format "e {}"
  event ev0() severity diagnostic format "e"
  event ev1(a0: U16) severity activity high format "e {}"
  param prm7: I64 default 1
  guarded command cmd3(a0: M.N.A1)
  event ev5(a0: I8) severity diagnostic format "e {}"
  param prm6: F64 default 1
  param prm8: I16 default 1
  event ev2() severity activity high format "e"
}
