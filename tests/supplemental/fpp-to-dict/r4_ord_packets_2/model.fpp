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

  sync command c0 opcode 1011
  event e0 severity diagnostic id 11 format "e"
  telemetry t0: U32 id 11
  param p0: U32 default 0 id 11 set opcode 5022 save opcode 5023
  product record r0: U32 id 11
  product container k0 id 11
  sync command c1 opcode 1008
  event e1 severity fatal id 8 format "e"
  telemetry t1: U32 id 8
  param p1: U32 default 1 id 8 set opcode 5016 save opcode 5017
  product record r1: U32 id 8
  product container k1 id 8
}
instance c0: C base id 1700000 queue size 10
instance c1: C base id 200000 queue size 10
instance c2: C base id 100000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets Nx {
    packet o id 21559 group 2 { c0.t0
 c2.t0 
 c0.t0 }
    packet l id 23256 group 1 { c2.t0
 c0.t1 
 c2.t0 }
  } omit {
    c2.t1
    c1.t1
    c1.t0
  }
  telemetry packets il {
    packet o id 21559 group 2 { c0.t0
 c2.t0 
 c0.t0 }
    packet l id 23256 group 1 { c2.t0
 c0.t1 
 c2.t0 }
  } omit {
    c2.t1
    c1.t1
    c1.t0
  }
}
