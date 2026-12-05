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
  param Xkilo: U32 id 7 set opcode 14 save opcode 15
  param XBB: U32 id 11 set opcode 22 save opcode 23
  async command XBBBB_PRM_SAVE opcode 1047
  param Xz: U32 id 5 set opcode 10 save opcode 11
  param XBBBB: U32 id 47 set opcode 94 save opcode 95
  async command XOO_PRM_SAVE opcode 1051
  async command XKILO_PRM_SET opcode 1007
  async command XQ_PRM_SAVE opcode 1042
  async command XXX_PRM_SAVE opcode 1053
  async command XZ_PRM_SET opcode 1005
  param XXx: U32 id 53 set opcode 106 save opcode 107
  param XoO: U32 id 51 set opcode 102 save opcode 103
  param XCc: U32 id 23 set opcode 46 save opcode 47
  param Xq: U32 id 42 set opcode 84 save opcode 85
  async command XBB_PRM_SAVE opcode 1011
  async command XRR_PRM_SAVE opcode 1010
  async command XCC_PRM_SAVE opcode 1023
  param Xrr: U32 id 10 set opcode 20 save opcode 21
}
