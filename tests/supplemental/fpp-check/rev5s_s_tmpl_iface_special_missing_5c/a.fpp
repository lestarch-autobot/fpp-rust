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
 command recv port cmdIn
 text event port logTextOut
 command reg port cmdRegOut
 param set port prmSetOut
 time get port timeGetOut
 event port logOut
 param get port prmGetOut
 telemetry port tlmOut
}
instance c: C base id 0x100
module template T(instance i: I) { topology Top { instance i } }
module M { expand T(instance c) }
