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
 async command palpha33 opcode 7
 async command pomi36 opcode 9223372036854775806
 async command peta91 opcode 1180591620717411303426
 async command pchi81 opcode 1180591620717411303427
 async command pchi76 opcode 2147483648
 async command ppi55 opcode 9223372036854775813
 async command pdelta33 opcode 7
 async command ptheta60 opcode 2147483648
 async command ppsi45 opcode 4294967304
 async command pdelta37 opcode 18446744073709551625
 async command ppsi8 opcode 18446744073709551626
 async command pmu4 opcode 4294967307
 async command peps66 opcode 18446744073709551628
 async command pomi12 opcode 7
 async command pdelta19 opcode 14000042
 async command pdelta10 opcode 9223372036854775823
 async command pxi90 opcode 9223372036854775791
 async command prho47 opcode 18446744073709551633
 async command piota48 opcode 1180591620717411303442
 async command pdelta34 opcode 7
 async command pchi52 opcode 7
 async command pgamma10 opcode 1
 async command piota69 opcode 1180591620717411303446
 async command pnu96 opcode 9223372036854775831
 async command peps45 opcode 9223372036854775783
 async command peps8 opcode 2147483648
 async command peta32 opcode 1
 async command peps86 opcode 9223372036854775780
 async command pxi30 opcode 1180591620717411303452
 async command pchi77 opcode 7
 async command plam98 opcode 1180591620717411303454
 async command pomi17 opcode 7
 async command pomega9 opcode 2147483648
 async command peps93 opcode 9223372036854775841
 async command pomi96 opcode 34000102
 async command ppi44 opcode 4294967331
 async command pbeta85 opcode 7
 async command plam65 opcode 1
 async command pgamma64 opcode 38000114
 async command pups45 opcode 18446744073709551655
 async command pups10 opcode 1
 async command pgamma94 opcode 9223372036854775766
 async command pchi33 opcode 2147483648
 async command pbeta73 opcode 9223372036854775851
 async command pnu83 opcode 7
 async command pkappa17 opcode 4294967341
 async command pdelta63 opcode 2147483648
 async command pgamma4 opcode 47000141
 async command psig29 opcode 7
 async command pbeta98 opcode 9223372036854775758
 async command pups65 opcode 18446744073709551666
 async command peps74 opcode 7
 async command pdelta69 opcode 2147483648
 async command ptau6 opcode 1180591620717411303477
 async command psig84 opcode 18446744073709551670
 async command ppsi58 opcode 9223372036854775752
 async command pkappa18 opcode 56000168
 async command pomi7 opcode 57000171
 async command pkappa50 opcode 2147483648
 async command peta51 opcode 7
 async command pdelta25 opcode 9223372036854775747
 async command plam53 opcode 9223372036854775869
 async command pnu30 opcode 7
 async command pbeta66 opcode 2147483648
 async command pomega95 opcode 7
 async command pbeta2 opcode 7
 async command plam13 opcode 1180591620717411303490
 async command pgamma93 opcode 1
 async command pzeta75 opcode 1
 async command pomega84 opcode 4294967365
}
