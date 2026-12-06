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

  sync command c0 opcode 1002
  event e0 severity activity low id 2 format "e"
  telemetry t0: U32 id 2
  param p0: U32 default 0 id 2 set opcode 5004 save opcode 5005
  product record r0: U32 id 2
  product container k0 id 2
  sync command c1 opcode 1012
  event e1 severity diagnostic id 12 format "e"
  telemetry t1: U32 id 12
  param p1: U32 default 1 id 12 set opcode 5024 save opcode 5025
  product record r1: U32 id 12
  product container k1 id 12
  sync command c2 opcode 1000
  event e2 severity warning high id 0 format "e"
  telemetry t2: U32 id 0
  param p2: U32 default 2 id 0 set opcode 5000 save opcode 5001
  product record r2: U32 id 0
  product container k2 id 0
  sync command c3 opcode 1026
  event e3 severity warning low id 26 format "e"
  telemetry t3: U32 id 26
  param p3: U32 default 3 id 26 set opcode 5052 save opcode 5053
  product record r3: U32 id 26
  product container k3 id 26
  sync command c4 opcode 1003
  event e4 severity activity high id 3 format "e"
  telemetry t4: U32 id 3
  param p4: U32 default 4 id 3 set opcode 5006 save opcode 5007
  product record r4: U32 id 3
  product container k4 id 3
  sync command c5 opcode 1024
  event e5 severity fatal id 24 format "e"
  telemetry t5: U32 id 24
  param p5: U32 default 5 id 24 set opcode 5048 save opcode 5049
  product record r5: U32 id 24
  product container k5 id 24
  sync command c6 opcode 1031
  event e6 severity activity high id 31 format "e"
  telemetry t6: U32 id 31
  param p6: U32 default 6 id 31 set opcode 5062 save opcode 5063
  product record r6: U32 id 31
  product container k6 id 31
  sync command c7 opcode 1008
  event e7 severity activity high id 8 format "e"
  telemetry t7: U32 id 8
  param p7: U32 default 7 id 8 set opcode 5016 save opcode 5017
  product record r7: U32 id 8
  product container k7 id 8
  sync command c8 opcode 1001
  event e8 severity warning low id 1 format "e"
  telemetry t8: U32 id 1
  param p8: U32 default 8 id 1 set opcode 5002 save opcode 5003
  product record r8: U32 id 1
  product container k8 id 1
}
instance c0: C base id 3700000 queue size 10
instance c1: C base id 1200000 queue size 10
instance c2: C base id 2100000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2 }
