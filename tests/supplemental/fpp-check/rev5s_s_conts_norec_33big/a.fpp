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
 product container prho84 id 5
 product container pchi31 id 9223372036854775806
 product container plam36 id 4294967298
 product container pxi35 id 18446744073709551619
 product container pomega46 id 9223372036854775803
 product container palpha45 id 9223372036854775802
 product container plam98 id 2147483654
 product container pdelta4 id 9223372036854775800
 product container piota40 id 18446744073709551624
 product container pkappa71 id 9000032
 product container pzeta87 id 9223372036854775797
 product container peta8 id 18446744073709551627
 product container pkappa86 id 9223372036854775820
 product container pphi78 id 9223372036854775821
 product container plam71 id 4294967310
 product container pomega86 id 15000050
 product container pomega77 id 2147483664
 product container pkappa66 id 2147483665
 product container pdelta7 id 9223372036854775789
 product container prho41 id 19000062
 product container pkappa52 id 20000065
 product container ppi56 id 21000068
 product container ppi6 id 18446744073709551638
 product container pphi29 id 2147483671
 product container ptau21 id 2147483672
 product container pphi9 id 4294967321
 product container ptheta65 id 2147483674
 product container pphi68 id 2147483675
 product container pnu49 id 9223372036854775779
 product container prho23 id 2147483677
 product container piota61 id 2147483678
 product container pchi67 id 9223372036854775839
 product container pdelta83 id 9223372036854775775
}
