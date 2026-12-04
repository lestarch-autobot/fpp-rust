module Fw { port Time; port Tlm; port Log; port LogText; port Cmd; port CmdReg; port CmdResponse; port PrmGet; port PrmSet; port DpRequest; port DpResponse; port DpSend; port DpGet }
passive component C {
  time get port timeGetOut
  telemetry port tlmOut
  event port eventOut
  text event port textEventOut
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdRespOut
  param get port prmGetOut
  param set port prmSetOut
  product request port productRequestOut
  sync product recv port productRecvIn
  product send port productSendOut
  sync command N0 opcode 75
  sync command N5 opcode 22
  sync command N2 opcode 5
  sync command N3 opcode 152
  sync command N4 opcode 79
  sync command N5 opcode 109
  sync command N6 opcode 98
  sync command N7 opcode 136
}
