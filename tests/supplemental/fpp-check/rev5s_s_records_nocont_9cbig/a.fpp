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
 product record ptau1: U32 id 18446744073709551616
 product record pBBBB: U32 id 2147483649
 product record pxi61: U32 id 9223372036854775805
 product record peta59: U32 id 18446744073709551619
 product record ppi35: U32 id 18446744073709551620
 product record pBBAa: U32 id 5000020
 product record ptau4: U32 id 2147483654
 product record pAaAa: U32 id 7000026
 product record pAaBB: U32 id 9223372036854775816
}
