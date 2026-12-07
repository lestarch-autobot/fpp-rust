type FwSizeStoreType = U16
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwOpcodeType = U32
type FwChanIdType = U32
type FwEventIdType = U32
type FwPrmIdType = U32
type FwTlmPacketizeIdType = U16
type FwSizeType = U64
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwPacketDescriptorType = U16
type FwEnumStoreType = I32
type FwIdType = U32
type FwTraceIdType = U32
type FwIndexType = I32
type FwSignedSizeType = I64
type FwAssertArgType = I32
port P(a: U32)
port Q(a: U32) -> U32
module Fw {
  port Cmd
  port CmdReg
  port CmdResponse
  port Log
  port LogText
  port Tlm
  port Time
  port PrmGet
  port PrmSet
  port DpRequest
  port DpResponse
  port DpSend
  port DpGet
  port BufferSend
  port Buffer
}
