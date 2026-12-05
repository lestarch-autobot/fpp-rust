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
  event N0 severity activity high id 28 format "x"
  event N4 severity activity high id 158 format "x"
  event N2 severity activity high id 180 format "x"
  event N3 severity activity high id 194 format "x"
  event N4 severity activity high id 167 format "x"
}
