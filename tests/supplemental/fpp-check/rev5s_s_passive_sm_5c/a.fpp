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
state machine S
passive component C {
 state machine instance pBBBB: S
 state machine instance ptau10: S
 state machine instance pAaAa: S
 state machine instance pAaBB: S
 state machine instance pBBAa: S
}
