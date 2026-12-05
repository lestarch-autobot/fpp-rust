passive component C {
  command recv port cmdIn
  command reg port cmdReg
  command resp port cmdResp
  param get port prmGetOut
  param set port prmSetOut
  param P1: U32 set opcode 1
  sync command X
  sync command Y
}
