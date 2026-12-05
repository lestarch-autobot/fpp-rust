passive component C {
  command recv port cmdIn
  command reg port cmdReg
  command resp port cmdResp
  param get port prmGetOut
  param set port prmSetOut
  sync command X opcode 1
  param P1: U32
  param P2: U32
}
