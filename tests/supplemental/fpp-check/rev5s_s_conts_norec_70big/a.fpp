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
 product container palpha33 id 9223372036854775807
 product container pomi36 id 2147483649
 product container peta91 id 9223372036854775805
 product container pchi81 id 3000014
 product container pchi76 id 4000017
 product container ppi55 id 2147483653
 product container pdelta33 id 18446744073709551622
 product container ptheta60 id 9223372036854775815
 product container ppsi45 id 8000029
 product container pdelta37 id 4294967305
 product container ppsi8 id 2147483658
 product container pmu4 id 9223372036854775819
 product container peps66 id 9223372036854775795
 product container pomi12 id 13000044
 product container pdelta19 id 2147483662
 product container pdelta10 id 4294967311
 product container pxi90 id 9223372036854775824
 product container prho47 id 9223372036854775790
 product container piota48 id 18446744073709551634
 product container pdelta34 id 4294967315
 product container pchi52 id 18446744073709551636
 product container pgamma10 id 21000068
 product container piota69 id 9223372036854775785
 product container pnu96 id 23000074
 product container peps45 id 24000077
 product container peps8 id 9223372036854775782
 product container peta32 id 2147483674
 product container peps86 id 18446744073709551643
 product container pxi30 id 9223372036854775779
 product container pchi77 id 18446744073709551645
 product container plam98 id 2147483678
 product container pomi17 id 2147483679
 product container pomega9 id 18446744073709551648
 product container peps93 id 2147483681
 product container pomi96 id 2147483682
 product container ppi44 id 9223372036854775843
 product container pbeta85 id 4294967332
 product container plam65 id 9223372036854775770
 product container pgamma64 id 9223372036854775846
 product container pups45 id 4294967335
 product container pups10 id 9223372036854775848
 product container pgamma94 id 2147483689
 product container pchi33 id 2147483690
 product container pbeta73 id 43000134
 product container pnu83 id 18446744073709551660
 product container pkappa17 id 45000140
 product container pdelta63 id 18446744073709551662
 product container pgamma4 id 9223372036854775855
 product container psig29 id 9223372036854775759
 product container pbeta98 id 9223372036854775758
 product container pups65 id 50000155
 product container peps74 id 18446744073709551667
 product container pdelta69 id 2147483700
 product container ptau6 id 18446744073709551669
 product container psig84 id 18446744073709551670
 product container ppsi58 id 4294967351
 product container pkappa18 id 18446744073709551672
 product container pomi7 id 4294967353
 product container pkappa50 id 4294967354
 product container peta51 id 2147483707
 product container pdelta25 id 9223372036854775868
 product container plam53 id 18446744073709551677
 product container pnu30 id 62000191
 product container pbeta66 id 9223372036854775871
 product container pomega95 id 2147483712
 product container pbeta2 id 18446744073709551681
 product container plam13 id 4294967362
 product container pgamma93 id 9223372036854775875
 product container pzeta75 id 9223372036854775876
 product container pomega84 id 18446744073709551685
}
