module Fw {
  port Cmd
  port CmdReg
  port CmdResponse
  port PrmGet
  port PrmSet
}

passive component C {

  command recv port cmdIn

  command reg port cmdRegOut

  command resp port cmdResponseOut

  param get port prmGetOut

  param set port prmSetOut

  sync command A opcode 0

  param Q: U32 save opcode 0x7FFFFFFF

  param P: U32

}
