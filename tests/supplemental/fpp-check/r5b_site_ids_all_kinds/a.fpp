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
active component C { time get port t
 telemetry port tlm
 event port e
 text event port te
 command recv port cr
 command reg port creg
 command resp port cresp
 param get port pg
 param set port ps
 telemetry X: U32 id 0xFFFFFFFF
 event E severity activity low id 0xFFFFFFFF format "x"
 async command K opcode 0xFFFFFFFF
 param Q: U32 id 0xFFFFFFFF }
instance c: C base id 1 queue size 1 stack size 1 priority 1
instance d: C base id 2 queue size 1 stack size 1 priority 1
topology T { instance c
 instance d }
