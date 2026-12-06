module Fw { port Cmd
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
 port DpGet }
type FwSizeStoreType = U16
type FwEnumStoreType = I32
type FwOpcodeType = U32
type FwChanIdType = U32
type FwEventIdType = U32
type FwPrmIdType = U32
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwSizeType = U32
type FwTlmPacketizeIdType = U16
type FwIndexType = I32
type FwQueuePriorityType = U32
type FwTaskPriorityType = U32
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwPacketDescriptorType = U32
type FwIdType = U32
constant FW_FIXED_LENGTH_STRING_SIZE = 256
state machine M
passive component C {
  state machine instance mAaBBBBAa: M
  state machine instance mAaBBAaBB: M
  state machine instance mAaBBAaAa: M
  state machine instance mAaBBBBBB: M
  state machine instance mAaAaBBBB: M
  state machine instance mAaAaBBAa: M
  state machine instance mBBAaAaAa: M
  state machine instance mAaAaAaAa: M
  state machine instance mAaAaAaBB: M
}
