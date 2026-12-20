module Fw {
  type Time
  type CmdArgBuffer
  type TlmBuffer
  type ParamBuffer
  enum CmdResponse { OK }
  enum ParamValid { VALID }
  port Cmd(opCode: U32, cmdSeq: U32, ref args: CmdArgBuffer)
  port CmdReg(opCode: U32)
  port CmdResponse(opCode: U32, cmdSeq: U32, response: CmdResponse)
  port Time(ref $time: Fw.Time)
  port Tlm($id: U32, ref timeTag: Fw.Time, ref val: TlmBuffer)
  port PrmGet($id: U32, ref val: ParamBuffer) -> ParamValid
  port PrmSet($id: U32, ref val: ParamBuffer)
}
