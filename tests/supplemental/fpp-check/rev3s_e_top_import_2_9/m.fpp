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
}
instance ikilo: C base id 1000 queue size 10 stack size 100 priority 1
instance iBB: C base id 2000 queue size 10 stack size 100 priority 1
instance iz: C base id 3000 queue size 10 stack size 100 priority 1
instance iCc: C base id 4000 queue size 10 stack size 100 priority 1
instance iXx: C base id 5000 queue size 10 stack size 100 priority 1
instance irr: C base id 6000 queue size 10 stack size 100 priority 1
instance iBBBB: C base id 7000 queue size 10 stack size 100 priority 1
instance ioO: C base id 8000 queue size 10 stack size 100 priority 1
instance iq: C base id 9000 queue size 10 stack size 100 priority 1
topology Sub0 {
  instance ikilo
  instance iq
  instance iz
  instance iCc
  instance iBBBB
  
}
topology Sub1 {
  instance iBBBB
  instance iz
  instance iXx
  instance iBB
  instance irr
  instance iq
  instance ikilo
  
}
topology Sub2 {
  instance irr
  instance iz
  instance iBB
  
}
topology Sub3 {
  instance iq
  instance irr
  instance iXx
  instance ioO
  instance iBBBB
  instance iBB
  instance iCc
  instance iz
  instance ikilo
  
}
topology Sub4 {
  instance irr
  instance ioO
  instance iBB
  instance iCc
  instance iq
  instance iBBBB
  
}
topology Sub5 {
  instance iXx
  instance ioO
  instance iq
  instance iBBBB
  instance iz
  instance iCc
  instance iBB
  instance irr
  
}
topology Sub6 {
  instance ioO
  instance iq
  instance irr
  instance iBB
  instance iz
  instance iBBBB
  instance iXx
  instance iCc
  instance ikilo
  
}
topology Sub7 {
  instance iXx
  instance iBBBB
  instance iz
  instance irr
  instance iBB
  
}
topology Sub8 {
  instance iq
  instance irr
  instance ioO
  instance iXx
  instance ikilo
  instance iz
  instance iCc
  instance iBBBB
  
}
topology T {
  import Sub7
  import Sub5
  import Sub8
  import Sub2
  import Sub6
  import Sub4
  import Sub0
  import Sub1
  import Sub3
  instance iBB
  instance iz
}
