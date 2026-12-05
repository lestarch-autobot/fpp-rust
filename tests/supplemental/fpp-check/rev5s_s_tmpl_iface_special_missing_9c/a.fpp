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
 event port logOut
 text event port logTextOut
 product request port productRequestOut
 product get port productGetOut
 telemetry port tlmOut
 command recv port cmdIn
 command reg port cmdRegOut
 param set port prmSetOut
 product send port productSendOut
 time get port timeGetOut
 param get port prmGetOut
 sync product recv port productRecvIn
 command resp port cmdResponseOut
}
passive component C {
 telemetry port tlmOut
 command recv port cmdIn
 command reg port cmdRegOut
 param set port prmSetOut
 time get port timeGetOut
 param get port prmGetOut
 command resp port cmdResponseOut
}
instance c: C base id 0x100
module template T(instance i: I) { topology Top { instance i } }
module M { expand T(instance c) }
