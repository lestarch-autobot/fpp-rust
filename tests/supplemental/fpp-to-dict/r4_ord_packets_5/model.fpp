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

  sync command c0 opcode 1024
  event e0 severity fatal id 24 format "e"
  telemetry t0: U32 id 24
  param p0: U32 default 0 id 24 set opcode 5048 save opcode 5049
  product record r0: U32 id 24
  product container k0 id 24
  sync command c1 opcode 1025
  event e1 severity diagnostic id 25 format "e"
  telemetry t1: U32 id 25
  param p1: U32 default 1 id 25 set opcode 5050 save opcode 5051
  product record r1: U32 id 25
  product container k1 id 25
  sync command c2 opcode 1002
  event e2 severity activity low id 2 format "e"
  telemetry t2: U32 id 2
  param p2: U32 default 2 id 2 set opcode 5004 save opcode 5005
  product record r2: U32 id 2
  product container k2 id 2
  sync command c3 opcode 1004
  event e3 severity activity low id 4 format "e"
  telemetry t3: U32 id 4
  param p3: U32 default 3 id 4 set opcode 5008 save opcode 5009
  product record r3: U32 id 4
  product container k3 id 4
  sync command c4 opcode 1019
  event e4 severity activity high id 19 format "e"
  telemetry t4: U32 id 19
  param p4: U32 default 4 id 19 set opcode 5038 save opcode 5039
  product record r4: U32 id 19
  product container k4 id 19
}
instance c0: C base id 0 queue size 10
instance c1: C base id 1300000 queue size 10
instance c2: C base id 4900000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets rQ {
    packet v id 47341 group 3 { c2.t2
 c0.t0 
 c2.t2 }
    packet aMR id 54382 group 1 { c0.t0
 c1.t3 
 c0.t0 }
    packet vetw_ id 21752 group 0 { c2.t1
 c2.t2 
 c2.t1 }
    packet ES id 19097 group 2 { c1.t2
 c1.t4 
 c1.t2 }
    packet lE id 34578 group 0 { c1.t1
 c0.t3 
 c1.t1 }
  } omit {
    c2.t0
    c0.t1
    c2.t4
    c1.t0
    c0.t4
    c2.t3
    c0.t2
  }
  telemetry packets Qwj {
    packet v id 47341 group 3 { c2.t2
 c0.t0 
 c2.t2 }
    packet aMR id 54382 group 1 { c0.t0
 c1.t3 
 c0.t0 }
    packet vetw_ id 21752 group 0 { c2.t1
 c2.t2 
 c2.t1 }
    packet ES id 19097 group 2 { c1.t2
 c1.t4 
 c1.t2 }
    packet lE id 34578 group 0 { c1.t1
 c0.t3 
 c1.t1 }
  } omit {
    c2.t0
    c0.t1
    c2.t4
    c1.t0
    c0.t4
    c2.t3
    c0.t2
  }
  telemetry packets ax {
    packet v id 47341 group 3 { c2.t2
 c0.t0 
 c2.t2 }
    packet aMR id 54382 group 1 { c0.t0
 c1.t3 
 c0.t0 }
    packet vetw_ id 21752 group 0 { c2.t1
 c2.t2 
 c2.t1 }
    packet ES id 19097 group 2 { c1.t2
 c1.t4 
 c1.t2 }
    packet lE id 34578 group 0 { c1.t1
 c0.t3 
 c1.t1 }
  } omit {
    c2.t0
    c0.t1
    c2.t4
    c1.t0
    c0.t4
    c2.t3
    c0.t2
  }
  telemetry packets rP {
    packet v id 47341 group 3 { c2.t2
 c0.t0 
 c2.t2 }
    packet aMR id 54382 group 1 { c0.t0
 c1.t3 
 c0.t0 }
    packet vetw_ id 21752 group 0 { c2.t1
 c2.t2 
 c2.t1 }
    packet ES id 19097 group 2 { c1.t2
 c1.t4 
 c1.t2 }
    packet lE id 34578 group 0 { c1.t1
 c0.t3 
 c1.t1 }
  } omit {
    c2.t0
    c0.t1
    c2.t4
    c1.t0
    c0.t4
    c2.t3
    c0.t2
  }
  telemetry packets DSMoJaQNjCxk {
    packet v id 47341 group 3 { c2.t2
 c0.t0 
 c2.t2 }
    packet aMR id 54382 group 1 { c0.t0
 c1.t3 
 c0.t0 }
    packet vetw_ id 21752 group 0 { c2.t1
 c2.t2 
 c2.t1 }
    packet ES id 19097 group 2 { c1.t2
 c1.t4 
 c1.t2 }
    packet lE id 34578 group 0 { c1.t1
 c0.t3 
 c1.t1 }
  } omit {
    c2.t0
    c0.t1
    c2.t4
    c1.t0
    c0.t4
    c2.t3
    c0.t2
  }
}
