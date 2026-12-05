module M {
queued component C15 {
  telemetry port tlmOut
  product send port productSendOut
  command reg port cmdRegOut
  product get port productGetOut
  command resp port cmdResponseOut
  sync product recv port productRecvIn
  param get port prmGetOut
  param set port prmSetOut
  text event port textEventOut
  event port eventOut
  time get port timeGetOut
  command recv port cmdIn
  product request port productRequestOut
  async command cmd2(a0: I64)
  telemetry ch2: F64
  sync command cmd16(a0: I16, a1: M.S1)
  output port po4: M.P5
  internal port ip3(a0: U16, a1: F32)
  product record rec4: A3
  async input port pi32: M.P5
  product record rec2: M.A2 array
  output port po28: M.P5
  internal port ip2()
  telemetry ch0: M.S1
  event ev2() severity warning low format "e"
  async input port pi21: [6] M.P5
  output port po12: [6] M.P5
  guarded command cmd26()
  output port po31: [3] M.P5
  product container cont0
  output port po9: M.P5
  async command cmd12()
  async command cmd18(a0: A3)
  sync command cmd28(a0: A3)
  async input port pi11: M.P5
  sync input port pi30: [6] M.P5
  sync command cmd7()
  async command cmd31(a0: U64, a1: I8)
  sync command cmd29()
  guarded input port pi1: [2] M.P5
  internal port ip0(a0: M.A2, a1: U32)
  guarded input port pi17: [3] M.P5
  param prm1: F32 default 1
  guarded command cmd17(a0: M.S1, a1: F32)
  sync input port pi14: [3] M.P5
  sync input port pi24: M.P5
  output port po3: [6] M.P5
  guarded input port pi18: [1] M.P5
  telemetry ch4: U8 update on change
  async command cmd5()
  guarded command cmd13(a0: A3)
  sync command cmd30(a0: I8, a1: U8)
  guarded command cmd11()
  output port po22: M.P5
  async command cmd9(a0: A3, a1: M.S1)
  guarded input port pi26: [6] M.P5
  guarded input port pi19: [2] M.P5
  async command cmd24()
  param prm6: F64 default 1
  output port po2: M.P5
  output port po7: [2] M.P5
  guarded input port pi6: [3] M.P5
  guarded command cmd19()
  param prm2: I64 default 1
  output port po8: M.P5
  telemetry ch7: A3 update on change
  param prm0: I64 default 1
  param prm3: I32 default 1
  async command cmd10(a0: M.A2, a1: M.S1)
  guarded command cmd1(a0: A3)
  sync command cmd8(a0: I64, a1: U32)
  async input port pi0: M.P5
  sync input port pi20: M.P5
  product record rec1: A3
  guarded command cmd20(a0: F32, a1: A3)
  async input port pi25: [2] M.P5
  async input port pi5: [6] M.P5
  output port po23: [1] M.P5
  param prm7: U8 default 1
  async command cmd27()
  internal port ip4()
  telemetry ch8: U8
  telemetry ch3: I8
  output port po27: [1] M.P5
  guarded command cmd6()
  async input port pi16: [6] M.P5
  telemetry ch5: F32
  async command cmd0(a0: I16, a1: M.S1)
  async input port pi13: [2] M.P5
  output port po10: M.P5
  guarded command cmd32(a0: M.S1, a1: A3)
  sync command cmd23(a0: A3)
  guarded command cmd25()
  sync command cmd22(a0: F64)
  sync command cmd15()
  product record rec3: A3
  telemetry ch1: bool update on change
  product record rec0: F32 array
  param prm4: U32 default 1
  telemetry ch6: M.S1
  sync input port pi29: M.P5
  internal port ip1(a0: M.S1)
  guarded command cmd3(a0: M.S1)
  event ev0(a0: A3, a1: F32) severity activity high format "e {} {}"
  async command cmd33()
  param prm8: U64 default 1
  sync input port pi15: [2] M.P5
  event ev1(a0: M.S1) severity diagnostic format "e {}"
  guarded command cmd21()
  async command cmd4(a0: I8)
  param prm5: I16 default 1
  sync command cmd14(a0: M.S1, a1: F32)
}
}
