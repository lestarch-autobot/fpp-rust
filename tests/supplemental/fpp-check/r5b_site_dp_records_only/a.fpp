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
 product request port pr
 product recv port prv
 product send port psd
 product record R: U32 }
