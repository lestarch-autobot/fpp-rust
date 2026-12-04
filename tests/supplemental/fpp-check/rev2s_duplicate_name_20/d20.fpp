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
  telemetry T0: U32 id 186
  telemetry T1: U32 id 176
  telemetry T2: U32 id 197
  telemetry T3: U32 id 39
  telemetry T4: U32 id 67
}
instance c: C base id 0x100
deployment topology T {
  instance c
  telemetry packets P {
    packet N0 id 186 group 0 { c.T0 }
    packet N1 id 176 group 0 { c.T1 }
    packet N0 id 197 group 0 { c.T2 }
    packet N3 id 39 group 0 { c.T3 }
    packet N4 id 67 group 0 { c.T4 }
  }
}
