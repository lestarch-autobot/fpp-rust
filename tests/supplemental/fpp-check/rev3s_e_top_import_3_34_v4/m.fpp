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
instance igg: C base id 1000 queue size 10 stack size 100 priority 1
instance $in: C base id 2000 queue size 10 stack size 100 priority 1
instance irr: C base id 3000 queue size 10 stack size 100 priority 1
instance iSs: C base id 4000 queue size 10 stack size 100 priority 1
instance iHk: C base id 5000 queue size 10 stack size 100 priority 1
instance ic: C base id 6000 queue size 10 stack size 100 priority 1
instance ipp: C base id 7000 queue size 10 stack size 100 priority 1
instance iBB: C base id 8000 queue size 10 stack size 100 priority 1
instance iuu: C base id 9000 queue size 10 stack size 100 priority 1
instance iBBBB: C base id 10000 queue size 10 stack size 100 priority 1
instance iAaBB: C base id 11000 queue size 10 stack size 100 priority 1
instance iLL: C base id 12000 queue size 10 stack size 100 priority 1
instance iz: C base id 13000 queue size 10 stack size 100 priority 1
instance iEEe: C base id 14000 queue size 10 stack size 100 priority 1
instance iEcho9: C base id 15000 queue size 10 stack size 100 priority 1
instance ialpha: C base id 16000 queue size 10 stack size 100 priority 1
instance ij0: C base id 17000 queue size 10 stack size 100 priority 1
instance iww: C base id 18000 queue size 10 stack size 100 priority 1
instance iCc: C base id 19000 queue size 10 stack size 100 priority 1
instance idd: C base id 20000 queue size 10 stack size 100 priority 1
instance iBravo: C base id 21000 queue size 10 stack size 100 priority 1
instance it1: C base id 22000 queue size 10 stack size 100 priority 1
instance ioO: C base id 23000 queue size 10 stack size 100 priority 1
instance imm: C base id 24000 queue size 10 stack size 100 priority 1
instance iAaAa: C base id 25000 queue size 10 stack size 100 priority 1
instance iff: C base id 26000 queue size 10 stack size 100 priority 1
instance iDq: C base id 27000 queue size 10 stack size 100 priority 1
instance if_x: C base id 28000 queue size 10 stack size 100 priority 1
instance iv: C base id 29000 queue size 10 stack size 100 priority 1
instance iBBAa: C base id 30000 queue size 10 stack size 100 priority 1
instance iAa: C base id 31000 queue size 10 stack size 100 priority 1
instance iyy: C base id 32000 queue size 10 stack size 100 priority 1
instance iXx: C base id 33000 queue size 10 stack size 100 priority 1
instance ikilo: C base id 34000 queue size 10 stack size 100 priority 1
topology Sub0 {
  instance ipp
  instance irr
  instance iz
  instance iDq
  instance iCc
  
}
topology Sub1 {
  instance iBBBB
  instance irr
  instance it1
  instance iAaBB
  instance iLL
  instance iHk
  instance if_x
  instance iz
  instance iDq
  instance iEcho9
  instance ij0
  instance iff
  instance iBravo
  instance idd
  instance iww
  instance iSs
  instance imm
  
}
topology Sub2 {
  instance if_x
  instance ialpha
  instance idd
  instance iEEe
  instance iuu
  instance ij0
  instance iBBBB
  instance iww
  instance iAaBB
  instance igg
  instance iAa
  instance iCc
  instance iff
  instance iAaAa
  instance iz
  instance ioO
  instance iHk
  instance $in
  
}
topology Sub3 {
  instance iBBAa
  instance ioO
  instance iXx
  instance idd
  instance iyy
  instance iuu
  instance imm
  instance ialpha
  instance igg
  instance iCc
  instance $in
  instance it1
  instance iff
  instance iLL
  instance iv
  instance iEcho9
  instance iBBBB
  instance iAaBB
  instance ic
  instance iDq
  instance irr
  instance iAaAa
  
}
topology Sub4 {
  instance ij0
  instance idd
  instance iAaAa
  instance iSs
  instance iyy
  instance iDq
  instance igg
  instance iCc
  instance it1
  instance imm
  instance iHk
  instance iBBBB
  instance ikilo
  instance iBB
  instance iuu
  instance iBravo
  instance iAaBB
  instance ic
  instance iEEe
  instance iww
  instance iLL
  instance $in
  instance iz
  instance ioO
  
}
topology Sub5 {
  instance it1
  instance iEcho9
  instance iv
  instance iff
  instance if_x
  instance ic
  instance irr
  instance iAaBB
  instance imm
  instance iBravo
  instance ipp
  instance iCc
  instance iXx
  instance iuu
  instance iBB
  instance iSs
  instance $in
  instance ij0
  instance iAa
  instance iyy
  instance iz
  
}
topology Sub6 {
  instance iww
  instance it1
  instance ic
  instance iff
  instance idd
  instance iLL
  instance iCc
  instance iHk
  instance iEEe
  instance iBBBB
  instance ij0
  instance iuu
  
}
topology Sub7 {
  instance ioO
  instance iDq
  instance iCc
  instance iEEe
  instance iyy
  instance iAa
  instance $in
  instance iv
  instance iHk
  instance ipp
  instance igg
  instance ialpha
  instance idd
  instance ij0
  instance iXx
  instance iww
  instance iBB
  instance if_x
  instance iEcho9
  instance it1
  instance iz
  instance iAaBB
  instance iLL
  instance iuu
  instance iff
  instance ikilo
  instance ic
  instance iBravo
  instance imm
  instance iBBBB
  
}
topology Sub8 {
  instance iBB
  instance ialpha
  instance irr
  instance $in
  instance iv
  instance iff
  instance ioO
  instance ij0
  instance ipp
  instance iEEe
  instance iCc
  instance iAa
  instance igg
  instance iXx
  instance iSs
  instance ic
  instance iDq
  instance iBBBB
  instance ikilo
  
}
topology Sub9 {
  instance ikilo
  instance iDq
  
}
topology Sub10 {
  instance iBB
  instance it1
  instance iuu
  instance ij0
  
}
topology Sub11 {
  instance iSs
  instance ioO
  instance iEcho9
  instance ipp
  instance ikilo
  instance iww
  instance iDq
  instance iBBAa
  instance ic
  instance iBB
  instance iuu
  instance iHk
  instance igg
  instance ialpha
  instance iCc
  instance iz
  instance $in
  instance imm
  instance iAaAa
  instance iXx
  instance iBBBB
  instance ij0
  instance idd
  instance iAa
  instance it1
  instance iBravo
  instance iff
  instance iAaBB
  instance iEEe
  instance iLL
  instance iv
  
}
topology Sub12 {
  instance iBB
  instance iSs
  instance iHk
  
}
topology Sub13 {
  instance irr
  instance ic
  instance iyy
  instance iAaBB
  instance iXx
  instance iAa
  instance ikilo
  instance iLL
  instance iz
  instance iBravo
  instance iff
  instance iCc
  instance iBBBB
  instance iDq
  instance iuu
  instance ipp
  instance iv
  instance iEEe
  instance iSs
  instance if_x
  instance idd
  instance igg
  instance iAaAa
  instance ioO
  instance $in
  instance iEcho9
  instance imm
  instance ij0
  instance ialpha
  instance iHk
  instance iBBAa
  
}
topology Sub14 {
  instance if_x
  instance iSs
  instance imm
  
}
topology Sub15 {
  instance iBravo
  instance iDq
  instance iXx
  instance iEcho9
  instance igg
  instance iBB
  instance ipp
  instance iww
  instance iuu
  instance ioO
  instance iCc
  instance irr
  instance iEEe
  instance iv
  instance it1
  instance iHk
  instance iBBAa
  instance iAaBB
  instance iLL
  instance iAa
  instance iff
  instance iz
  instance imm
  instance $in
  instance ikilo
  instance ij0
  instance if_x
  instance ic
  instance iyy
  instance iAaAa
  instance iBBBB
  instance ialpha
  
}
topology Sub16 {
  instance iAa
  
}
topology Sub17 {
  instance ialpha
  instance iAaAa
  instance irr
  instance ij0
  instance iyy
  instance iCc
  instance iSs
  instance it1
  instance iz
  instance ic
  
}
topology Sub18 {
  instance it1
  instance iBB
  
}
topology Sub19 {
  instance iBB
  instance iAa
  
}
topology Sub20 {
  instance idd
  instance ic
  instance irr
  instance iAaAa
  instance iCc
  instance ij0
  instance iv
  instance ioO
  instance iBB
  instance iSs
  instance iww
  instance iAa
  instance imm
  instance $in
  instance it1
  instance iAaBB
  instance iXx
  instance iyy
  instance iff
  
}
topology Sub21 {
  instance ialpha
  instance iBBAa
  instance iff
  instance iuu
  instance iLL
  instance idd
  instance iz
  instance iXx
  instance iww
  instance iEEe
  instance irr
  instance if_x
  
}
topology Sub22 {
  instance ialpha
  instance iDq
  instance iAaBB
  instance iEEe
  instance ioO
  instance iCc
  instance iAaAa
  instance iv
  instance it1
  instance ij0
  instance iff
  instance ikilo
  instance iHk
  instance iBravo
  instance iz
  instance imm
  instance ic
  instance iSs
  instance iBBAa
  instance iLL
  instance iBB
  instance iEcho9
  instance iuu
  instance iAa
  instance iBBBB
  instance irr
  instance idd
  instance iyy
  instance $in
  instance iww
  instance ipp
  instance igg
  instance iXx
  
}
topology Sub23 {
  instance iww
  instance iEEe
  instance idd
  instance igg
  instance iuu
  instance ialpha
  instance iff
  instance iz
  instance ipp
  instance ic
  instance iCc
  instance iLL
  instance iBB
  instance iAaBB
  instance iv
  instance iHk
  instance iXx
  instance iyy
  instance if_x
  instance it1
  instance iBBBB
  instance iBravo
  instance iBBAa
  instance iAa
  instance iEcho9
  instance $in
  instance ij0
  
}
topology Sub24 {
  instance iBBAa
  instance iEcho9
  instance ialpha
  
}
topology Sub25 {
  instance iEEe
  instance ij0
  instance ialpha
  instance iz
  instance iuu
  
}
topology Sub26 {
  instance irr
  instance ij0
  instance iAaBB
  instance if_x
  instance $in
  instance iyy
  instance ic
  instance iEEe
  instance ikilo
  instance imm
  instance iff
  instance iSs
  
}
topology Sub27 {
  instance ij0
  instance iCc
  instance irr
  instance iLL
  instance iEcho9
  instance iXx
  
}
topology Sub28 {
  instance igg
  instance $in
  instance it1
  instance iAaBB
  instance iEEe
  instance iz
  instance ialpha
  instance irr
  instance ipp
  instance iBravo
  instance iCc
  instance if_x
  instance iv
  instance iHk
  instance iww
  instance iAa
  instance iSs
  instance iuu
  instance iDq
  instance imm
  instance iff
  instance iXx
  
}
topology Sub29 {
  instance ikilo
  instance ij0
  instance ipp
  instance iXx
  instance ioO
  instance iLL
  instance it1
  instance iAaAa
  instance iv
  instance iDq
  instance iEcho9
  instance iBBBB
  instance if_x
  instance iBravo
  instance iuu
  instance iSs
  instance iAaBB
  instance iAa
  instance iCc
  instance iww
  instance iBB
  instance idd
  instance ic
  instance igg
  instance iHk
  instance irr
  instance iz
  instance $in
  instance iEEe
  
}
topology Sub30 {
  instance iBB
  instance ipp
  instance iBBBB
  instance iBBAa
  instance iAaBB
  instance iBravo
  instance imm
  instance iv
  instance idd
  instance iEEe
  instance iww
  instance iyy
  instance iDq
  instance ic
  instance iEcho9
  instance ialpha
  instance ioO
  instance it1
  instance irr
  instance $in
  instance iLL
  instance iCc
  instance iuu
  instance iAaAa
  instance if_x
  instance iXx
  instance ij0
  instance igg
  instance iz
  instance ikilo
  
}
topology Sub31 {
  instance iSs
  instance iuu
  instance irr
  instance ialpha
  instance ij0
  instance iXx
  instance iBB
  instance ioO
  instance iAaAa
  instance iBBAa
  instance iLL
  instance iAaBB
  instance iz
  instance iEcho9
  instance iww
  instance iyy
  instance imm
  instance iAa
  instance ikilo
  instance iCc
  instance iHk
  instance iBBBB
  instance $in
  instance iDq
  instance idd
  
}
topology Sub32 {
  instance iLL
  instance iz
  instance iDq
  instance it1
  instance imm
  instance iXx
  instance iyy
  instance iBBAa
  
}
topology Sub33 {
  instance iBBBB
  instance iff
  instance iz
  instance iww
  instance ij0
  instance ic
  instance iCc
  instance iv
  instance ipp
  
}
topology T {
  import Sub5
  import Sub2
  import Sub28
  import Sub6
  import Sub8
  import Sub4
  import Sub27
  import Sub7
  import Sub29
  import Sub1
  import Sub22
  import Sub24
  import Sub11
  import Sub3
  import Sub32
  import Sub30
  import Sub19
  import Sub21
  import Sub33
  import Sub15
  import Sub20
  import Sub9
  import Sub31
  import Sub17
  import Sub10
  import Sub12
  import Sub13
  import Sub14
  import Sub25
  import Sub26
  import Sub0
  import Sub18
  import Sub23
  import Sub16
  instance irr
  instance iXx
}
