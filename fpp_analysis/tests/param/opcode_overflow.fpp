# The reference narrows the default opcode to 32 bits (`toInt`) before it
# derives the set and save opcodes of a parameter: after the 127-bit opcode
# 0x7FF...FE of command A they are -1 and 0.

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

  sync command A opcode 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFE

  param P: U32

}
