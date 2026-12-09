module Fw { port Time
 port Tlm
 port Log
 port LogText
 port Cmd
 port CmdReg
 port CmdResponse
 port PrmGet
 port PrmSet
 port DpRequest
 port DpResponse
 port DpSend
 port DpGet }
passive component C { time get port t
 telemetry port tlm
 telemetry X: U32 id 0xFFFFFFFFFFFFFFFFFFFFFFFF }
instance c: C base id 1
instance d: C base id 2
topology T { instance c
 instance d }
