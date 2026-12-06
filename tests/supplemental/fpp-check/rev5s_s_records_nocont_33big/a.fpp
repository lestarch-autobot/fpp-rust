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
 product record prho84: U32 id 5
 product record pchi31: U32 id 9223372036854775806
 product record plam36: U32 id 4294967298
 product record pxi35: U32 id 18446744073709551619
 product record pomega46: U32 id 9223372036854775803
 product record palpha45: U32 id 9223372036854775802
 product record plam98: U32 id 2147483654
 product record pdelta4: U32 id 9223372036854775800
 product record piota40: U32 id 18446744073709551624
 product record pkappa71: U32 id 9000032
 product record pzeta87: U32 id 9223372036854775797
 product record peta8: U32 id 18446744073709551627
 product record pkappa86: U32 id 9223372036854775820
 product record pphi78: U32 id 9223372036854775821
 product record plam71: U32 id 4294967310
 product record pomega86: U32 id 15000050
 product record pomega77: U32 id 2147483664
 product record pkappa66: U32 id 2147483665
 product record pdelta7: U32 id 9223372036854775789
 product record prho41: U32 id 19000062
 product record pkappa52: U32 id 20000065
 product record ppi56: U32 id 21000068
 product record ppi6: U32 id 18446744073709551638
 product record pphi29: U32 id 2147483671
 product record ptau21: U32 id 2147483672
 product record pphi9: U32 id 4294967321
 product record ptheta65: U32 id 2147483674
 product record pphi68: U32 id 2147483675
 product record pnu49: U32 id 9223372036854775779
 product record prho23: U32 id 2147483677
 product record piota61: U32 id 2147483678
 product record pchi67: U32 id 9223372036854775839
 product record pdelta83: U32 id 9223372036854775775
}
