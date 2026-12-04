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
  product container N0 id 160
  product container N1 id 66
  product container N2 id 190
  product container N3 id 92
  product container N4 id 177
  product container N5 id 167
  product container N7 id 136
  product container N7 id 8
  product record R: U32
}
