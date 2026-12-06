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
 state machine instance ptau1: S
 state machine instance pBBBB: S
 state machine instance pxi61: S
 state machine instance peta59: S
 state machine instance ppi35: S
 state machine instance pBBAa: S
 state machine instance ptau4: S
 state machine instance pAaAa: S
 state machine instance pAaBB: S
}
