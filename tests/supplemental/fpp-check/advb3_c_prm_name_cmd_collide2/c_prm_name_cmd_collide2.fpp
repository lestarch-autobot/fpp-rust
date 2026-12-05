passive component C {
  command recv port cmdIn
  command reg port cmdReg
  command resp port cmdResp
  param get port prmGetOut
  param set port prmSetOut
  sync command P1_PRM_SAVE
  param P1: U8
}
