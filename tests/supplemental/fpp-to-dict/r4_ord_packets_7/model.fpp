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

  sync command c0 opcode 1008
  event e0 severity fatal id 8 format "e"
  telemetry t0: U32 id 8
  param p0: U32 default 0 id 8 set opcode 5016 save opcode 5017
  product record r0: U32 id 8
  product container k0 id 8
  sync command c1 opcode 1018
  event e1 severity warning low id 18 format "e"
  telemetry t1: U32 id 18
  param p1: U32 default 1 id 18 set opcode 5036 save opcode 5037
  product record r1: U32 id 18
  product container k1 id 18
  sync command c2 opcode 1026
  event e2 severity warning high id 26 format "e"
  telemetry t2: U32 id 26
  param p2: U32 default 2 id 26 set opcode 5052 save opcode 5053
  product record r2: U32 id 26
  product container k2 id 26
  sync command c3 opcode 1009
  event e3 severity activity low id 9 format "e"
  telemetry t3: U32 id 9
  param p3: U32 default 3 id 9 set opcode 5018 save opcode 5019
  product record r3: U32 id 9
  product container k3 id 9
  sync command c4 opcode 1007
  event e4 severity activity high id 7 format "e"
  telemetry t4: U32 id 7
  param p4: U32 default 4 id 7 set opcode 5014 save opcode 5015
  product record r4: U32 id 7
  product container k4 id 7
  sync command c5 opcode 1034
  event e5 severity fatal id 34 format "e"
  telemetry t5: U32 id 34
  param p5: U32 default 5 id 34 set opcode 5068 save opcode 5069
  product record r5: U32 id 34
  product container k5 id 34
  sync command c6 opcode 1032
  event e6 severity fatal id 32 format "e"
  telemetry t6: U32 id 32
  param p6: U32 default 6 id 32 set opcode 5064 save opcode 5065
  product record r6: U32 id 32
  product container k6 id 32
}
instance c0: C base id 4000000 queue size 10
instance c1: C base id 1200000 queue size 10
instance c2: C base id 2300000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets N {
    packet W id 64895 group 0 { c1.t5
 c2.t6 
 c1.t5 }
    packet jF id 45020 group 2 { c2.t6
 c2.t0 
 c2.t6 }
    packet cQ id 58829 group 3 { c0.t0
 c2.t1 
 c0.t0 }
    packet KY_ id 37740 group 0 { c0.t4
 c2.t6 
 c0.t4 }
    packet vS id 9594 group 0 { c1.t6
 c2.t0 
 c1.t6 }
    packet MF id 15475 group 2 { c2.t5
 c2.t1 
 c2.t5 }
    packet ZDe id 54804 group 4 { c2.t4
 c2.t6 
 c2.t4 }
  } omit {
    c1.t4
    c1.t2
    c1.t0
    c0.t5
    c2.t2
    c1.t1
    c1.t3
    c0.t6
    c0.t1
    c0.t2
    c2.t3
    c0.t3
  }
  telemetry packets WPHpr {
    packet W id 64895 group 0 { c1.t5
 c2.t6 
 c1.t5 }
    packet jF id 45020 group 2 { c2.t6
 c2.t0 
 c2.t6 }
    packet cQ id 58829 group 3 { c0.t0
 c2.t1 
 c0.t0 }
    packet KY_ id 37740 group 0 { c0.t4
 c2.t6 
 c0.t4 }
    packet vS id 9594 group 0 { c1.t6
 c2.t0 
 c1.t6 }
    packet MF id 15475 group 2 { c2.t5
 c2.t1 
 c2.t5 }
    packet ZDe id 54804 group 4 { c2.t4
 c2.t6 
 c2.t4 }
  } omit {
    c1.t4
    c1.t2
    c1.t0
    c0.t5
    c2.t2
    c1.t1
    c1.t3
    c0.t6
    c0.t1
    c0.t2
    c2.t3
    c0.t3
  }
  telemetry packets qsUeQ {
    packet W id 64895 group 0 { c1.t5
 c2.t6 
 c1.t5 }
    packet jF id 45020 group 2 { c2.t6
 c2.t0 
 c2.t6 }
    packet cQ id 58829 group 3 { c0.t0
 c2.t1 
 c0.t0 }
    packet KY_ id 37740 group 0 { c0.t4
 c2.t6 
 c0.t4 }
    packet vS id 9594 group 0 { c1.t6
 c2.t0 
 c1.t6 }
    packet MF id 15475 group 2 { c2.t5
 c2.t1 
 c2.t5 }
    packet ZDe id 54804 group 4 { c2.t4
 c2.t6 
 c2.t4 }
  } omit {
    c1.t4
    c1.t2
    c1.t0
    c0.t5
    c2.t2
    c1.t1
    c1.t3
    c0.t6
    c0.t1
    c0.t2
    c2.t3
    c0.t3
  }
  telemetry packets tD {
    packet W id 64895 group 0 { c1.t5
 c2.t6 
 c1.t5 }
    packet jF id 45020 group 2 { c2.t6
 c2.t0 
 c2.t6 }
    packet cQ id 58829 group 3 { c0.t0
 c2.t1 
 c0.t0 }
    packet KY_ id 37740 group 0 { c0.t4
 c2.t6 
 c0.t4 }
    packet vS id 9594 group 0 { c1.t6
 c2.t0 
 c1.t6 }
    packet MF id 15475 group 2 { c2.t5
 c2.t1 
 c2.t5 }
    packet ZDe id 54804 group 4 { c2.t4
 c2.t6 
 c2.t4 }
  } omit {
    c1.t4
    c1.t2
    c1.t0
    c0.t5
    c2.t2
    c1.t1
    c1.t3
    c0.t6
    c0.t1
    c0.t2
    c2.t3
    c0.t3
  }
  telemetry packets zzXhq {
    packet W id 64895 group 0 { c1.t5
 c2.t6 
 c1.t5 }
    packet jF id 45020 group 2 { c2.t6
 c2.t0 
 c2.t6 }
    packet cQ id 58829 group 3 { c0.t0
 c2.t1 
 c0.t0 }
    packet KY_ id 37740 group 0 { c0.t4
 c2.t6 
 c0.t4 }
    packet vS id 9594 group 0 { c1.t6
 c2.t0 
 c1.t6 }
    packet MF id 15475 group 2 { c2.t5
 c2.t1 
 c2.t5 }
    packet ZDe id 54804 group 4 { c2.t4
 c2.t6 
 c2.t4 }
  } omit {
    c1.t4
    c1.t2
    c1.t0
    c0.t5
    c2.t2
    c1.t1
    c1.t3
    c0.t6
    c0.t1
    c0.t2
    c2.t3
    c0.t3
  }
  telemetry packets u {
    packet W id 64895 group 0 { c1.t5
 c2.t6 
 c1.t5 }
    packet jF id 45020 group 2 { c2.t6
 c2.t0 
 c2.t6 }
    packet cQ id 58829 group 3 { c0.t0
 c2.t1 
 c0.t0 }
    packet KY_ id 37740 group 0 { c0.t4
 c2.t6 
 c0.t4 }
    packet vS id 9594 group 0 { c1.t6
 c2.t0 
 c1.t6 }
    packet MF id 15475 group 2 { c2.t5
 c2.t1 
 c2.t5 }
    packet ZDe id 54804 group 4 { c2.t4
 c2.t6 
 c2.t4 }
  } omit {
    c1.t4
    c1.t2
    c1.t0
    c0.t5
    c2.t2
    c1.t1
    c1.t3
    c0.t6
    c0.t1
    c0.t2
    c2.t3
    c0.t3
  }
  telemetry packets Zq {
    packet W id 64895 group 0 { c1.t5
 c2.t6 
 c1.t5 }
    packet jF id 45020 group 2 { c2.t6
 c2.t0 
 c2.t6 }
    packet cQ id 58829 group 3 { c0.t0
 c2.t1 
 c0.t0 }
    packet KY_ id 37740 group 0 { c0.t4
 c2.t6 
 c0.t4 }
    packet vS id 9594 group 0 { c1.t6
 c2.t0 
 c1.t6 }
    packet MF id 15475 group 2 { c2.t5
 c2.t1 
 c2.t5 }
    packet ZDe id 54804 group 4 { c2.t4
 c2.t6 
 c2.t4 }
  } omit {
    c1.t4
    c1.t2
    c1.t0
    c0.t5
    c2.t2
    c1.t1
    c1.t3
    c0.t6
    c0.t1
    c0.t2
    c2.t3
    c0.t3
  }
}
