type FwOpcodeType = U32
type FwEventIdType = U32
type FwChanIdType = U32
type FwPrmIdType = U32
type FwSizeType = U64
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwPacketDescriptorType = U16
type FwTlmPacketizeIdType = U16
type FwSizeStoreType = U16
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwIdType = U32
type FwIndexType = I32
type FwSignedSizeType = I64
type FwAssertArgType = I32
type FwEnumStoreType = I32
type FwTaskPriorityType = U8
type FwQueuePriorityType = U8
type FwTaskIdType = U64
constant FW_FIXED_LENGTH_STRING_SIZE = 256
module Fw {
  port Cmd(opCode: FwOpcodeType, cmdSeq: U32, ref args: CmdArgBuffer)
  port CmdReg(opCode: FwOpcodeType)
  port CmdResponse(opCode: FwOpcodeType, cmdSeq: U32, response: CmdResponse)
  port Log($id: FwEventIdType, ref timeTag: Fw.Time, $severity: Fw.LogSeverity, ref args: LogBuffer)
  port LogText($id: FwEventIdType, ref timeTag: Fw.Time, $severity: Fw.LogSeverity, ref $text: string size 100)
  port Tlm($id: FwChanIdType, ref timeTag: Fw.Time, ref val: TlmBuffer)
  port Time(ref $time: Fw.Time)
  port PrmGet($id: FwPrmIdType, ref val: ParamBuffer) -> ParamValid
  port PrmSet($id: FwPrmIdType, ref val: ParamBuffer)
  type CmdArgBuffer
  type LogBuffer
  type TlmBuffer
  type ParamBuffer
  type Time
  enum CmdResponse { OK, ERR }
  enum ParamValid { INVALID, VALID }
  enum LogSeverity { FATAL, WARNING_HI, WARNING_LO, COMMAND, ACTIVITY_HI, ACTIVITY_LO, DIAGNOSTIC }
  enum DeserialStatus { OK, BAD }
  enum Enabled { DISABLED, ENABLED }
}
