active component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  param get port prmGetOut
  param set port prmSetOut
  telemetry port tlmOut
  text event port textEventOut
  time get port timeGetOut
  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut
  async command K opcode 0
  async command L opcode 50
}
instance ikilo: C base id 17 queue size 10 stack size 100 priority 1
instance iBB: C base id 2 queue size 10 stack size 100 priority 1
instance iz: C base id 1 queue size 10 stack size 100 priority 1
instance iCc: C base id 23 queue size 10 stack size 100 priority 1
instance iXx: C base id 29 queue size 10 stack size 100 priority 1
instance irr: C base id 20 queue size 10 stack size 100 priority 1
instance iBBBB: C base id 24 queue size 10 stack size 100 priority 1
instance ioO: C base id 27 queue size 10 stack size 100 priority 1
instance iq: C base id 10 queue size 10 stack size 100 priority 1
