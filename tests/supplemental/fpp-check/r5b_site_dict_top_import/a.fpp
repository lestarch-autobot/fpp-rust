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
 telemetry X: U32 }
instance c: C base id 1
instance d: C base id 100
topology S { instance c }
topology T { import S
 instance d
 telemetry packets P { packet A id 0 group 0 { c.X } } omit { d.X } }
