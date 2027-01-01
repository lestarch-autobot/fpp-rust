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
instance igg: C base id 4 queue size 10 stack size 100 priority 1
instance $in: C base id 6 queue size 10 stack size 100 priority 1
instance irr: C base id 34 queue size 10 stack size 100 priority 1
instance iSs: C base id 2 queue size 10 stack size 100 priority 1
instance iHk: C base id 12 queue size 10 stack size 100 priority 1
instance ic: C base id 26 queue size 10 stack size 100 priority 1
instance ipp: C base id 18 queue size 10 stack size 100 priority 1
instance iBB: C base id 16 queue size 10 stack size 100 priority 1
instance iuu: C base id 9 queue size 10 stack size 100 priority 1
instance iBBBB: C base id 22 queue size 10 stack size 100 priority 1
instance iAaBB: C base id 1 queue size 10 stack size 100 priority 1
instance iLL: C base id 27 queue size 10 stack size 100 priority 1
instance iz: C base id 10 queue size 10 stack size 100 priority 1
instance iEEe: C base id 28 queue size 10 stack size 100 priority 1
instance iEcho9: C base id 11 queue size 10 stack size 100 priority 1
instance ialpha: C base id 39 queue size 10 stack size 100 priority 1
instance ij0: C base id 35 queue size 10 stack size 100 priority 1
instance iww: C base id 23 queue size 10 stack size 100 priority 1
instance iCc: C base id 14 queue size 10 stack size 100 priority 1
instance idd: C base id 32 queue size 10 stack size 100 priority 1
instance iBravo: C base id 30 queue size 10 stack size 100 priority 1
instance it1: C base id 17 queue size 10 stack size 100 priority 1
instance ioO: C base id 3 queue size 10 stack size 100 priority 1
instance imm: C base id 20 queue size 10 stack size 100 priority 1
instance iAaAa: C base id 8 queue size 10 stack size 100 priority 1
instance iff: C base id 38 queue size 10 stack size 100 priority 1
instance iDq: C base id 37 queue size 10 stack size 100 priority 1
instance if_x: C base id 25 queue size 10 stack size 100 priority 1
instance iv: C base id 19 queue size 10 stack size 100 priority 1
instance iBBAa: C base id 33 queue size 10 stack size 100 priority 1
instance iAa: C base id 24 queue size 10 stack size 100 priority 1
instance iyy: C base id 21 queue size 10 stack size 100 priority 1
instance iXx: C base id 31 queue size 10 stack size 100 priority 1
instance ikilo: C base id 7 queue size 10 stack size 100 priority 1
