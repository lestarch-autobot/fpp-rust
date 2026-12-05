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
 async input port pBBBB: P
 async input port ptau10: P
 async input port pAaAa: P
 async input port pAaBB: P
 async input port pBBAa: P
}
