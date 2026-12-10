module Fw {
  port Cmd
  port CmdReg
  port CmdResponse
  port PrmGet
  port PrmSet
}

@ The commands of the parameter pin are PIN_PRM_SET and PIN_PRM_SAVE, or
@ have a dotted I where the language of the locale has one
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  param get port prmGetOut
  param set port prmSetOut
  param pin: U32
  sync command PIN_PRM_SET
}
