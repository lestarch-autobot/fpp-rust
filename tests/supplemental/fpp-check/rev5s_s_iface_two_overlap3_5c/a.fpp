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
 sync input port pBBBB: P
 sync input port ptau10: P
 sync input port pAaAa: P
 sync input port pAaBB: P
 sync input port pBBAa: P
}
interface J {
 sync input port pBBAa: P
 sync input port pAaBB: P
 sync input port pAaAa: P
 sync input port ptau10: P
 sync input port pBBBB: P
}
passive component C {
 import I
 import J
}
