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
active component C {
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
 async product recv port productRecvIn
 product send port productSendOut
 product container ptau1 id 18446744073709551616
 product container pBBBB id 2147483649
 product container pxi61 id 9223372036854775805
 product container peta59 id 18446744073709551619
 product container ppi35 id 18446744073709551620
 product container pBBAa id 5000020
 product container ptau4 id 2147483654
 product container pAaAa id 7000026
 product container pAaBB id 9223372036854775816
}
