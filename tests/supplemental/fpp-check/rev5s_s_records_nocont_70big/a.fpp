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
 product record palpha33: U32 id 9223372036854775807
 product record pomi36: U32 id 2147483649
 product record peta91: U32 id 9223372036854775805
 product record pchi81: U32 id 3000014
 product record pchi76: U32 id 4000017
 product record ppi55: U32 id 2147483653
 product record pdelta33: U32 id 18446744073709551622
 product record ptheta60: U32 id 9223372036854775815
 product record ppsi45: U32 id 8000029
 product record pdelta37: U32 id 4294967305
 product record ppsi8: U32 id 2147483658
 product record pmu4: U32 id 9223372036854775819
 product record peps66: U32 id 9223372036854775795
 product record pomi12: U32 id 13000044
 product record pdelta19: U32 id 2147483662
 product record pdelta10: U32 id 4294967311
 product record pxi90: U32 id 9223372036854775824
 product record prho47: U32 id 9223372036854775790
 product record piota48: U32 id 18446744073709551634
 product record pdelta34: U32 id 4294967315
 product record pchi52: U32 id 18446744073709551636
 product record pgamma10: U32 id 21000068
 product record piota69: U32 id 9223372036854775785
 product record pnu96: U32 id 23000074
 product record peps45: U32 id 24000077
 product record peps8: U32 id 9223372036854775782
 product record peta32: U32 id 2147483674
 product record peps86: U32 id 18446744073709551643
 product record pxi30: U32 id 9223372036854775779
 product record pchi77: U32 id 18446744073709551645
 product record plam98: U32 id 2147483678
 product record pomi17: U32 id 2147483679
 product record pomega9: U32 id 18446744073709551648
 product record peps93: U32 id 2147483681
 product record pomi96: U32 id 2147483682
 product record ppi44: U32 id 9223372036854775843
 product record pbeta85: U32 id 4294967332
 product record plam65: U32 id 9223372036854775770
 product record pgamma64: U32 id 9223372036854775846
 product record pups45: U32 id 4294967335
 product record pups10: U32 id 9223372036854775848
 product record pgamma94: U32 id 2147483689
 product record pchi33: U32 id 2147483690
 product record pbeta73: U32 id 43000134
 product record pnu83: U32 id 18446744073709551660
 product record pkappa17: U32 id 45000140
 product record pdelta63: U32 id 18446744073709551662
 product record pgamma4: U32 id 9223372036854775855
 product record psig29: U32 id 9223372036854775759
 product record pbeta98: U32 id 9223372036854775758
 product record pups65: U32 id 50000155
 product record peps74: U32 id 18446744073709551667
 product record pdelta69: U32 id 2147483700
 product record ptau6: U32 id 18446744073709551669
 product record psig84: U32 id 18446744073709551670
 product record ppsi58: U32 id 4294967351
 product record pkappa18: U32 id 18446744073709551672
 product record pomi7: U32 id 4294967353
 product record pkappa50: U32 id 4294967354
 product record peta51: U32 id 2147483707
 product record pdelta25: U32 id 9223372036854775868
 product record plam53: U32 id 18446744073709551677
 product record pnu30: U32 id 62000191
 product record pbeta66: U32 id 9223372036854775871
 product record pomega95: U32 id 2147483712
 product record pbeta2: U32 id 18446744073709551681
 product record plam13: U32 id 4294967362
 product record pgamma93: U32 id 9223372036854775875
 product record pzeta75: U32 id 9223372036854775876
 product record pomega84: U32 id 18446744073709551685
}
