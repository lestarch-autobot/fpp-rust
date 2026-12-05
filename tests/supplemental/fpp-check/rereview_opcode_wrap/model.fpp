# The reference truncates the default opcode to a signed 32-bit integer when
# it passes it to a parameter. Command B has opcode 0xFFFFFFFF, so the next
# default opcode 0x100000000 becomes 0, the set opcode of the parameter, which
# command A already has.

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

  sync command B opcode 0xFFFFFFFF

  param P: U32

}
