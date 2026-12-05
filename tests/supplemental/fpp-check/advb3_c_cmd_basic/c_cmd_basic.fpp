port CmdP
port CmdRegP
port CmdRespP
active component C {
  command recv port cmdIn
  command reg port cmdReg
  command resp port cmdResp
  async command A(a: U8, b: string size 3) opcode 0x10 priority 3 drop
  sync command B opcode 0x10
}
