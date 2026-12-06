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
passive component C {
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
 sync product recv port productRecvIn
 product send port productSendOut
 async command prho84 opcode 2147483648
 async command pchi31 opcode 4294967297
 async command plam36 opcode 9223372036854775805
 async command pxi35 opcode 1180591620717411303427
 async command pomega46 opcode 4000012
 async command palpha45 opcode 5000015
 async command plam98 opcode 2147483648
 async command pdelta4 opcode 7000021
 async command piota40 opcode 9223372036854775816
 async command pkappa71 opcode 9000027
 async command pzeta87 opcode 1180591620717411303434
 async command peta8 opcode 1180591620717411303435
 async command pkappa86 opcode 9223372036854775795
 async command pphi78 opcode 7
 async command plam71 opcode 9223372036854775793
 async command pomega86 opcode 18446744073709551631
 async command pomega77 opcode 9223372036854775791
 async command pkappa66 opcode 17000051
 async command pdelta7 opcode 1180591620717411303442
 async command prho41 opcode 1
 async command pkappa52 opcode 18446744073709551636
 async command ppi56 opcode 9223372036854775786
 async command ppi6 opcode 9223372036854775830
 async command pphi29 opcode 23000069
 async command ptau21 opcode 4294967320
 async command pphi9 opcode 7
 async command ptheta65 opcode 1
 async command pphi68 opcode 9223372036854775835
 async command pnu49 opcode 9223372036854775779
 async command prho23 opcode 4294967325
 async command piota61 opcode 7
 async command pchi67 opcode 9223372036854775839
 async command pdelta83 opcode 7
}
