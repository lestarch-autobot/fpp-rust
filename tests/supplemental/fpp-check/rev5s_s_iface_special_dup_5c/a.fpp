module Fw { port Cmd
 port CmdReg
 port CmdResponse
 port PrmGet
 port PrmSet
 port Log
 port LogText
 port Time
 port Tlm
 port DpGet
 port DpSet
 port DpRequest
 port DpResponse
 port DpSend
 type Success }
port P
port Q(x: U32)
interface I {
 product get port productGetOut
 command resp port cmdResponseOut
 product request port productRequestOut
 product send port productSendOut
 command recv port cmdIn
 sync product recv port productRecvIn
 text event port logTextOut
 command reg port cmdRegOut
 param set port prmSetOut
 time get port timeGetOut
 event port logOut
 param get port prmGetOut
 telemetry port tlmOut
}
passive component C {
 event port zz0
 time get port zz1
 param set port zz2
 command reg port zz3
 import I
}
