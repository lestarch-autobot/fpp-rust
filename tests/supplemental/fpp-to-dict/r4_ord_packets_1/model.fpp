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

  sync command c0 opcode 1001
  event e0 severity diagnostic id 1 format "e"
  telemetry t0: U32 id 1
  param p0: U32 default 0 id 1 set opcode 5002 save opcode 5003
  product record r0: U32 id 1
  product container k0 id 1
}
instance c0: C base id 4800000 queue size 10
instance c1: C base id 2800000 queue size 10
instance c2: C base id 3000000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets x {
    packet F id 27519 group 0 { c0.t0
 c1.t0 
 c0.t0 }
  } omit {
    c2.t0
  }
}
