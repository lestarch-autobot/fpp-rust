port P
passive component A {
  command recv port cmdIn
  command reg port cmdReg
  command resp port cmdResp
  sync command X
}
passive component D {
  sync input port regIn: [2] Fw.CmdReg
  output port cmd: [2] Fw.Cmd
  sync input port respIn: Fw.CmdResponse
}
module Fw {
port CmdReg(opCode: U32)
port Cmd(opCode: U32, cmdSeq: U32, ref args: U8)
port CmdResponse(opCode: U32, cmdSeq: U32, response: U8) }
instance a1: A base id 0x100
instance a2: A base id 0x200
instance d: D base id 0x300
topology T {
  instance a1
  instance a2
  instance d
  command connections instance d
}
