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
  event e0 severity activity low id 8 format "e"
  telemetry t0: U32 id 8
  param p0: U32 default 0 id 8 set opcode 5016 save opcode 5017
  product record r0: U32 id 8
  product container k0 id 8
  sync command c1 opcode 1017
  event e1 severity warning high id 17 format "e"
  telemetry t1: U32 id 17
  param p1: U32 default 1 id 17 set opcode 5034 save opcode 5035
  product record r1: U32 id 17
  product container k1 id 17
  sync command c2 opcode 1007
  event e2 severity diagnostic id 7 format "e"
  telemetry t2: U32 id 7
  param p2: U32 default 2 id 7 set opcode 5014 save opcode 5015
  product record r2: U32 id 7
  product container k2 id 7
}
instance c0: C base id 3400000 queue size 10
instance c1: C base id 3500000 queue size 10
instance c2: C base id 3000000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2 }
