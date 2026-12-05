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
active component C {
command recv port cmdIn
 command reg port cmdRegOut
 command resp port cmdResponseOut
 event port logOut
 text event port logTextOut
 telemetry port tlmOut
 time get port timeGetOut
 param get port prmGetOut
 param set port prmSetOut
 product get port productGetOut
 product request port productRequestOut
 async product recv port productRecvIn
 product send port productSendOut
 product container pBBBB id 4294967296
 product container ptau10 id 1000008
 product container pAaAa id 2147483650
 product container pAaBB id 4294967299
 product container pBBAa id 2147483652
}
