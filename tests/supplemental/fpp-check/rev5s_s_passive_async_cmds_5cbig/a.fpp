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
passive component C {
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
 sync product recv port productRecvIn
 product send port productSendOut
 async command pBBBB opcode 9223372036854775807
 async command ptau10 opcode 9223372036854775809
 async command pAaAa opcode 2000006
 async command pAaBB opcode 1
 async command pBBAa opcode 1180591620717411303428
}
