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
  product record N0: U32 id 116
  product record N1: U32 id 144
  product record N2: U32 id 120
  product record N3: U32 id 131
  product record N4: U32 id 151
  product record N7: U32 id 49
  product record N6: U32 id 48
  product record N7: U32 id 132
  product container K
}
