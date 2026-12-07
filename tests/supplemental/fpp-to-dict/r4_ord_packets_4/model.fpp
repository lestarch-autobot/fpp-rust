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

  sync command c0 opcode 1016
  event e0 severity warning low id 16 format "e"
  telemetry t0: U32 id 16
  param p0: U32 default 0 id 16 set opcode 5032 save opcode 5033
  product record r0: U32 id 16
  product container k0 id 16
  sync command c1 opcode 1017
  event e1 severity activity low id 17 format "e"
  telemetry t1: U32 id 17
  param p1: U32 default 1 id 17 set opcode 5034 save opcode 5035
  product record r1: U32 id 17
  product container k1 id 17
  sync command c2 opcode 1011
  event e2 severity warning low id 11 format "e"
  telemetry t2: U32 id 11
  param p2: U32 default 2 id 11 set opcode 5022 save opcode 5023
  product record r2: U32 id 11
  product container k2 id 11
  sync command c3 opcode 1008
  event e3 severity activity high id 8 format "e"
  telemetry t3: U32 id 8
  param p3: U32 default 3 id 8 set opcode 5016 save opcode 5017
  product record r3: U32 id 8
  product container k3 id 8
}
instance c0: C base id 1600000 queue size 10
instance c1: C base id 1300000 queue size 10
instance c2: C base id 100000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets JX {
    packet rf id 50847 group 2 { c2.t0
 c0.t1 
 c2.t0 }
    packet JtasKTtWGmAB id 32620 group 2 { c0.t1
 c0.t3 
 c0.t1 }
    packet sBC id 23303 group 0 { c2.t1
 c0.t0 
 c2.t1 }
    packet o id 32417 group 0 { c0.t0
 c1.t0 
 c0.t0 }
  } omit {
    c1.t1
    c1.t2
    c1.t3
    c0.t2
    c2.t3
    c2.t2
  }
  telemetry packets CG {
    packet rf id 50847 group 2 { c2.t0
 c0.t1 
 c2.t0 }
    packet JtasKTtWGmAB id 32620 group 2 { c0.t1
 c0.t3 
 c0.t1 }
    packet sBC id 23303 group 0 { c2.t1
 c0.t0 
 c2.t1 }
    packet o id 32417 group 0 { c0.t0
 c1.t0 
 c0.t0 }
  } omit {
    c1.t1
    c1.t2
    c1.t3
    c0.t2
    c2.t3
    c2.t2
  }
  telemetry packets LmlZGEONYlgC {
    packet rf id 50847 group 2 { c2.t0
 c0.t1 
 c2.t0 }
    packet JtasKTtWGmAB id 32620 group 2 { c0.t1
 c0.t3 
 c0.t1 }
    packet sBC id 23303 group 0 { c2.t1
 c0.t0 
 c2.t1 }
    packet o id 32417 group 0 { c0.t0
 c1.t0 
 c0.t0 }
  } omit {
    c1.t1
    c1.t2
    c1.t3
    c0.t2
    c2.t3
    c2.t2
  }
  telemetry packets jf {
    packet rf id 50847 group 2 { c2.t0
 c0.t1 
 c2.t0 }
    packet JtasKTtWGmAB id 32620 group 2 { c0.t1
 c0.t3 
 c0.t1 }
    packet sBC id 23303 group 0 { c2.t1
 c0.t0 
 c2.t1 }
    packet o id 32417 group 0 { c0.t0
 c1.t0 
 c0.t0 }
  } omit {
    c1.t1
    c1.t2
    c1.t3
    c0.t2
    c2.t3
    c2.t2
  }
}
