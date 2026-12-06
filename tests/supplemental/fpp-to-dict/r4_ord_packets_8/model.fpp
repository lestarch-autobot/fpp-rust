active component C {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut

  sync command c0 opcode 1021
  event e0 severity fatal id 21 format "e"
  telemetry t0: U32 id 21
  param p0: U32 default 0 id 21 set opcode 5042 save opcode 5043
  product record r0: U32 id 21
  product container k0 id 21
  sync command c1 opcode 1015
  event e1 severity activity high id 15 format "e"
  telemetry t1: U32 id 15
  param p1: U32 default 1 id 15 set opcode 5030 save opcode 5031
  product record r1: U32 id 15
  product container k1 id 15
  sync command c2 opcode 1005
  event e2 severity diagnostic id 5 format "e"
  telemetry t2: U32 id 5
  param p2: U32 default 2 id 5 set opcode 5010 save opcode 5011
  product record r2: U32 id 5
  product container k2 id 5
  sync command c3 opcode 1031
  event e3 severity warning high id 31 format "e"
  telemetry t3: U32 id 31
  param p3: U32 default 3 id 31 set opcode 5062 save opcode 5063
  product record r3: U32 id 31
  product container k3 id 31
  sync command c4 opcode 1033
  event e4 severity activity low id 33 format "e"
  telemetry t4: U32 id 33
  param p4: U32 default 4 id 33 set opcode 5066 save opcode 5067
  product record r4: U32 id 33
  product container k4 id 33
  sync command c5 opcode 1013
  event e5 severity activity low id 13 format "e"
  telemetry t5: U32 id 13
  param p5: U32 default 5 id 13 set opcode 5026 save opcode 5027
  product record r5: U32 id 13
  product container k5 id 13
  sync command c6 opcode 1009
  event e6 severity warning low id 9 format "e"
  telemetry t6: U32 id 9
  param p6: U32 default 6 id 9 set opcode 5018 save opcode 5019
  product record r6: U32 id 9
  product container k6 id 9
  sync command c7 opcode 1004
  event e7 severity fatal id 4 format "e"
  telemetry t7: U32 id 4
  param p7: U32 default 7 id 4 set opcode 5008 save opcode 5009
  product record r7: U32 id 4
  product container k7 id 4
}
instance c0: C base id 2900000 queue size 10
instance c1: C base id 4600000 queue size 10
instance c2: C base id 3700000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets a {
    packet B id 28829 group 4 { c0.t6
 c0.t0 
 c0.t6 }
    packet yt id 45115 group 4 { c0.t0
 c2.t0 
 c0.t0 }
    packet TAlQzhkQbmXk id 31966 group 2 { c1.t4
 c1.t2 
 c1.t4 }
    packet ha id 1561 group 1 { c2.t3
 c1.t1 
 c2.t3 }
    packet WyvkKBoiAKCA id 38758 group 4 { c2.t7
 c0.t2 
 c2.t7 }
    packet fL id 44988 group 3 { c0.t2
 c1.t7 
 c0.t2 }
    packet s id 28808 group 1 { c0.t1
 c1.t5 
 c0.t1 }
    packet gcfQg id 34975 group 4 { c2.t2
 c1.t4 
 c2.t2 }
  } omit {
    c2.t6
    c1.t0
    c0.t7
    c2.t5
    c2.t4
    c0.t3
    c0.t5
    c0.t4
    c1.t3
    c2.t1
    c1.t6
  }
  telemetry packets Vck {
    packet B id 28829 group 4 { c0.t6
 c0.t0 
 c0.t6 }
    packet yt id 45115 group 4 { c0.t0
 c2.t0 
 c0.t0 }
    packet TAlQzhkQbmXk id 31966 group 2 { c1.t4
 c1.t2 
 c1.t4 }
    packet ha id 1561 group 1 { c2.t3
 c1.t1 
 c2.t3 }
    packet WyvkKBoiAKCA id 38758 group 4 { c2.t7
 c0.t2 
 c2.t7 }
    packet fL id 44988 group 3 { c0.t2
 c1.t7 
 c0.t2 }
    packet s id 28808 group 1 { c0.t1
 c1.t5 
 c0.t1 }
    packet gcfQg id 34975 group 4 { c2.t2
 c1.t4 
 c2.t2 }
  } omit {
    c2.t6
    c1.t0
    c0.t7
    c2.t5
    c2.t4
    c0.t3
    c0.t5
    c0.t4
    c1.t3
    c2.t1
    c1.t6
  }
  telemetry packets b {
    packet B id 28829 group 4 { c0.t6
 c0.t0 
 c0.t6 }
    packet yt id 45115 group 4 { c0.t0
 c2.t0 
 c0.t0 }
    packet TAlQzhkQbmXk id 31966 group 2 { c1.t4
 c1.t2 
 c1.t4 }
    packet ha id 1561 group 1 { c2.t3
 c1.t1 
 c2.t3 }
    packet WyvkKBoiAKCA id 38758 group 4 { c2.t7
 c0.t2 
 c2.t7 }
    packet fL id 44988 group 3 { c0.t2
 c1.t7 
 c0.t2 }
    packet s id 28808 group 1 { c0.t1
 c1.t5 
 c0.t1 }
    packet gcfQg id 34975 group 4 { c2.t2
 c1.t4 
 c2.t2 }
  } omit {
    c2.t6
    c1.t0
    c0.t7
    c2.t5
    c2.t4
    c0.t3
    c0.t5
    c0.t4
    c1.t3
    c2.t1
    c1.t6
  }
  telemetry packets Z {
    packet B id 28829 group 4 { c0.t6
 c0.t0 
 c0.t6 }
    packet yt id 45115 group 4 { c0.t0
 c2.t0 
 c0.t0 }
    packet TAlQzhkQbmXk id 31966 group 2 { c1.t4
 c1.t2 
 c1.t4 }
    packet ha id 1561 group 1 { c2.t3
 c1.t1 
 c2.t3 }
    packet WyvkKBoiAKCA id 38758 group 4 { c2.t7
 c0.t2 
 c2.t7 }
    packet fL id 44988 group 3 { c0.t2
 c1.t7 
 c0.t2 }
    packet s id 28808 group 1 { c0.t1
 c1.t5 
 c0.t1 }
    packet gcfQg id 34975 group 4 { c2.t2
 c1.t4 
 c2.t2 }
  } omit {
    c2.t6
    c1.t0
    c0.t7
    c2.t5
    c2.t4
    c0.t3
    c0.t5
    c0.t4
    c1.t3
    c2.t1
    c1.t6
  }
  telemetry packets jSxph {
    packet B id 28829 group 4 { c0.t6
 c0.t0 
 c0.t6 }
    packet yt id 45115 group 4 { c0.t0
 c2.t0 
 c0.t0 }
    packet TAlQzhkQbmXk id 31966 group 2 { c1.t4
 c1.t2 
 c1.t4 }
    packet ha id 1561 group 1 { c2.t3
 c1.t1 
 c2.t3 }
    packet WyvkKBoiAKCA id 38758 group 4 { c2.t7
 c0.t2 
 c2.t7 }
    packet fL id 44988 group 3 { c0.t2
 c1.t7 
 c0.t2 }
    packet s id 28808 group 1 { c0.t1
 c1.t5 
 c0.t1 }
    packet gcfQg id 34975 group 4 { c2.t2
 c1.t4 
 c2.t2 }
  } omit {
    c2.t6
    c1.t0
    c0.t7
    c2.t5
    c2.t4
    c0.t3
    c0.t5
    c0.t4
    c1.t3
    c2.t1
    c1.t6
  }
  telemetry packets DT {
    packet B id 28829 group 4 { c0.t6
 c0.t0 
 c0.t6 }
    packet yt id 45115 group 4 { c0.t0
 c2.t0 
 c0.t0 }
    packet TAlQzhkQbmXk id 31966 group 2 { c1.t4
 c1.t2 
 c1.t4 }
    packet ha id 1561 group 1 { c2.t3
 c1.t1 
 c2.t3 }
    packet WyvkKBoiAKCA id 38758 group 4 { c2.t7
 c0.t2 
 c2.t7 }
    packet fL id 44988 group 3 { c0.t2
 c1.t7 
 c0.t2 }
    packet s id 28808 group 1 { c0.t1
 c1.t5 
 c0.t1 }
    packet gcfQg id 34975 group 4 { c2.t2
 c1.t4 
 c2.t2 }
  } omit {
    c2.t6
    c1.t0
    c0.t7
    c2.t5
    c2.t4
    c0.t3
    c0.t5
    c0.t4
    c1.t3
    c2.t1
    c1.t6
  }
  telemetry packets rz {
    packet B id 28829 group 4 { c0.t6
 c0.t0 
 c0.t6 }
    packet yt id 45115 group 4 { c0.t0
 c2.t0 
 c0.t0 }
    packet TAlQzhkQbmXk id 31966 group 2 { c1.t4
 c1.t2 
 c1.t4 }
    packet ha id 1561 group 1 { c2.t3
 c1.t1 
 c2.t3 }
    packet WyvkKBoiAKCA id 38758 group 4 { c2.t7
 c0.t2 
 c2.t7 }
    packet fL id 44988 group 3 { c0.t2
 c1.t7 
 c0.t2 }
    packet s id 28808 group 1 { c0.t1
 c1.t5 
 c0.t1 }
    packet gcfQg id 34975 group 4 { c2.t2
 c1.t4 
 c2.t2 }
  } omit {
    c2.t6
    c1.t0
    c0.t7
    c2.t5
    c2.t4
    c0.t3
    c0.t5
    c0.t4
    c1.t3
    c2.t1
    c1.t6
  }
  telemetry packets wo {
    packet B id 28829 group 4 { c0.t6
 c0.t0 
 c0.t6 }
    packet yt id 45115 group 4 { c0.t0
 c2.t0 
 c0.t0 }
    packet TAlQzhkQbmXk id 31966 group 2 { c1.t4
 c1.t2 
 c1.t4 }
    packet ha id 1561 group 1 { c2.t3
 c1.t1 
 c2.t3 }
    packet WyvkKBoiAKCA id 38758 group 4 { c2.t7
 c0.t2 
 c2.t7 }
    packet fL id 44988 group 3 { c0.t2
 c1.t7 
 c0.t2 }
    packet s id 28808 group 1 { c0.t1
 c1.t5 
 c0.t1 }
    packet gcfQg id 34975 group 4 { c2.t2
 c1.t4 
 c2.t2 }
  } omit {
    c2.t6
    c1.t0
    c0.t7
    c2.t5
    c2.t4
    c0.t3
    c0.t5
    c0.t4
    c1.t3
    c2.t1
    c1.t6
  }
}
