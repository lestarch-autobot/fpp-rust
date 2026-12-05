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
 sync command palpha33 opcode 7
 sync command pomi36 opcode 9223372036854775806
 sync command peta91 opcode 1180591620717411303426
 sync command pchi81 opcode 1180591620717411303427
 sync command pchi76 opcode 2147483648
 sync command ppi55 opcode 9223372036854775813
 sync command pdelta33 opcode 7
 sync command ptheta60 opcode 2147483648
 sync command ppsi45 opcode 4294967304
 sync command pdelta37 opcode 18446744073709551625
 sync command ppsi8 opcode 18446744073709551626
 sync command pmu4 opcode 4294967307
 sync command peps66 opcode 18446744073709551628
 sync command pomi12 opcode 7
 sync command pdelta19 opcode 14000042
 sync command pdelta10 opcode 9223372036854775823
 sync command pxi90 opcode 9223372036854775791
 sync command prho47 opcode 18446744073709551633
 sync command piota48 opcode 1180591620717411303442
 sync command pdelta34 opcode 7
 sync command pchi52 opcode 7
 sync command pgamma10 opcode 1
 sync command piota69 opcode 1180591620717411303446
 sync command pnu96 opcode 9223372036854775831
 sync command peps45 opcode 9223372036854775783
 sync command peps8 opcode 2147483648
 sync command peta32 opcode 1
 sync command peps86 opcode 9223372036854775780
 sync command pxi30 opcode 1180591620717411303452
 sync command pchi77 opcode 7
 sync command plam98 opcode 1180591620717411303454
 sync command pomi17 opcode 7
 sync command pomega9 opcode 2147483648
 sync command peps93 opcode 9223372036854775841
 sync command pomi96 opcode 34000102
 async command ppi44 opcode 4294967331
 sync command pbeta85 opcode 7
 sync command plam65 opcode 1
 sync command pgamma64 opcode 38000114
 sync command pups45 opcode 18446744073709551655
 sync command pups10 opcode 1
 sync command pgamma94 opcode 9223372036854775766
 sync command pchi33 opcode 2147483648
 sync command pbeta73 opcode 9223372036854775851
 sync command pnu83 opcode 7
 sync command pkappa17 opcode 4294967341
 sync command pdelta63 opcode 2147483648
 sync command pgamma4 opcode 47000141
 sync command psig29 opcode 7
 sync command pbeta98 opcode 9223372036854775758
 sync command pups65 opcode 18446744073709551666
 sync command peps74 opcode 7
 sync command pdelta69 opcode 2147483648
 sync command ptau6 opcode 1180591620717411303477
 sync command psig84 opcode 18446744073709551670
 sync command ppsi58 opcode 9223372036854775752
 sync command pkappa18 opcode 56000168
 sync command pomi7 opcode 57000171
 sync command pkappa50 opcode 2147483648
 sync command peta51 opcode 7
 sync command pdelta25 opcode 9223372036854775747
 sync command plam53 opcode 9223372036854775869
 sync command pnu30 opcode 7
 sync command pbeta66 opcode 2147483648
 sync command pomega95 opcode 7
 sync command pbeta2 opcode 7
 sync command plam13 opcode 1180591620717411303490
 sync command pgamma93 opcode 1
 sync command pzeta75 opcode 1
 async command pomega84 opcode 4294967365
}
