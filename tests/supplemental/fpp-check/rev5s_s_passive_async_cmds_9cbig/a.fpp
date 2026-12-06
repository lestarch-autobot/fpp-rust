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
 async command ptau1 opcode 1180591620717411303424
 async command pBBBB opcode 9223372036854775809
 async command pxi61 opcode 9223372036854775805
 async command peta59 opcode 2147483648
 async command ppi35 opcode 2147483648
 async command pBBAa opcode 1
 async command ptau4 opcode 9223372036854775814
 async command pAaAa opcode 7000021
 async command pAaBB opcode 1180591620717411303432
}
