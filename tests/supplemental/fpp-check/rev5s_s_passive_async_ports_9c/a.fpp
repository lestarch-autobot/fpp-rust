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
 async input port ptau1: P
 async input port pBBBB: P
 async input port pxi61: P
 async input port peta59: P
 async input port ppi35: P
 async input port pBBAa: P
 async input port ptau4: P
 async input port pAaAa: P
 async input port pAaBB: P
}
